import CryptoKit
import Foundation

/// Phase 14b — the E2EE payload seam's key side (rulings R-6/R-8, THE
/// DESIGN's "Sync gating"). The engine takes a `SyncKeyProviding` and asks
/// it once per round half; everything the engine pushes or applies flows
/// through `SyncPayloadCrypto` built from the answer.
///
/// **Post-14b there is NO plaintext mode**: E2EE is mandatory from birth
/// (release-strategy §4). Keys absent or locked is not an error state to
/// work around — the round REFUSES visibly (outbox intact, cursor unmoved,
/// `SyncError.encryptionKeysUnavailable` naming the fix), exactly the
/// SyncSpec §12 lockstep-refusal grammar. Stalling is free; guessing —
/// pushing plaintext, or applying unverified bytes — is the one forbidden
/// move.

/// The key material one sync round seals/opens with. It carries the CORPUS
/// class key only (R-8): every synced table's encrypted columns are corpus
/// class; the dormant journal-bridge class key never enters the row-sync
/// engine.
public struct SyncEncryptionKeys: Sendable {
    /// The corpus-class key (unwrapped — the protection core's sync-keys
    /// custody in the app; a fixed test key in the harness).
    public let corpusKey: SymmetricKey
    /// The corpus key's vault key id — bound into every ciphertext's AAD
    /// (`PayloadCipher.Binding`), so a value can never be silently
    /// re-attributed to a different key.
    public let corpusKeyID: String
    /// pre-13x (decision 12): THE KEY PROOF — since 13y UNIT B the
    /// MATERIAL (`KeyProofMaterial`: kp1's wire form for the enroll road +
    /// kp2, the per-request MAC key, both derived from M), computed on
    /// demand by the holder of the master key. The round's
    /// `SyncChallengeSigner` turns it into one single-use proof per RPC
    /// call. REQUIRED here (no default — every composition site decides):
    /// a round without it is refused by the server with
    /// `SyncError.keyProofRefused`.
    public let keyProof: KeyProofMaterial
    /// A rotation in progress — the previous corpus key and the rotation
    /// seq that `SyncPayloadCrypto.keyMaterial(forServerSeq:)` reads. No
    /// production road sets it: the app's one provider passes nil, and the
    /// deployed server retired every rotation arm (artifact 17), so every
    /// row opens under the current key or `earlierKeys`.
    public let rotation: RotationInProgress?
    /// The account's EARLIER row keys, by id (CastleRules rule 15): rows
    /// written before a key change stay under their day's key. Nothing
    /// stored with a row names its key, so a sealed value the current key
    /// does not open is tried under each of these in sorted id order, and
    /// only the key it was sealed under authenticates (`SyncPayloadCrypto
    /// .decryptFromWire`). The app's provider fills it from custody; empty
    /// means every row is under the current key.
    public let earlierKeys: [String: SymmetricKey]

    public init(
        corpusKey: SymmetricKey, corpusKeyID: String, keyProof: KeyProofMaterial,
        rotation: RotationInProgress? = nil, earlierKeys: [String: SymmetricKey] = [:]
    ) {
        self.corpusKey = corpusKey
        self.corpusKeyID = corpusKeyID
        self.keyProof = keyProof
        self.rotation = rotation
        self.earlierKeys = earlierKeys
    }
}

/// A rotation in progress, as the seam's seq rule reads it: the previous
/// corpus key with its OWN id (a pre-rotation row's AAD binds it) and the
/// rotation seq. No production road builds one (`SyncEncryptionKeys
/// .rotation`).
public struct RotationInProgress: Sendable {
    public let previousCorpusKey: SymmetricKey
    public let previousCorpusKeyID: String
    public let startedSeq: Int64

    public init(previousCorpusKey: SymmetricKey, previousCorpusKeyID: String, startedSeq: Int64) {
        self.previousCorpusKey = previousCorpusKey
        self.previousCorpusKeyID = previousCorpusKeyID
        self.startedSeq = startedSeq
    }
}

/// The engine's key seam. The app's one provider reads the protection
/// core's sync-keys custody (`NewRoadSyncKeyProvider`); tests bind a fixed
/// provider so the whole convergence suite runs over ciphertext.
public protocol SyncKeyProviding: Sendable {
    /// The round's key material. Throw ANYTHING to signal absent/locked —
    /// the engine maps every throw to `SyncError.encryptionKeysUnavailable`
    /// and refuses the round before any network contact.
    func currentKeys() throws -> SyncEncryptionKeys

    /// THIS DEVICE'S IDENTITY for this library's sync — the `device_id` the
    /// pull's `for_device` carries (the server's `device_cursor`, the purge
    /// horizon's substrate). It is the ID of this device's section in the
    /// protection record, chosen by what this device remembers for the
    /// library (DeviceMemory, rule 21; `DeviceFacts.thisMacsSection`) —
    /// never by the store's bytes alone: a copy opened where the library is
    /// not remembered gets a new device ID, except that a plan beside the
    /// library naming a section with an act in flight is adopted until the
    /// settle (`Executor`; `takeFreshDeviceIDAfterTheSettle`). Throw to
    /// signal no identity (the engine refuses the round exactly as for
    /// absent keys).
    func deviceIdentity() throws -> String
}

/// The post-14b default: a device with no enrollment wired refuses every
/// round. This is the DESIGNED behavior, not a stub — the app target keeps
/// compiling through the defaulted engine parameter, and its rounds refuse
/// visibly until the enrollment flow installs a real provider.
public struct UnenrolledKeyProvider: SyncKeyProviding {
    public init() {}
    public func currentKeys() throws -> SyncEncryptionKeys {
        throw SyncKeyProviderError.notEnrolled
    }
    public func deviceIdentity() throws -> String {
        throw SyncKeyProviderError.notEnrolled
    }
}

public enum SyncKeyProviderError: Error, Equatable, Sendable {
    /// No key material is available on this device (never enrolled, or the
    /// Keychain item is inaccessible/locked).
    case notEnrolled
}

/// THE SEAM (`notes/plans/phase-14b-suite-e2ee.md`, THE DESIGN's "What
/// encrypts, where"): rows leave the store as plaintext (plain inside the
/// open local database, whose file is encrypted at rest with SQLCipher;
/// the E2EE boundary is the network/server), are SEALED here on
/// the way to the transport, and are OPENED here the moment they arrive —
/// the pull window AND the push-reject's `current` row alike — so the
/// engine inland (`Merge.swift`, `Repairs.swift`, CAS bookkeeping, FK
/// checks) operates on plaintext and never sees ciphertext.
///
/// Which columns seal is the registry's truth (`SyncTable.encryptedColumns`
/// — the completeness walk forces every column to take a side). NULL passes
/// (presence/absence is disclosed structure); a non-text value in an
/// encrypted-classified column is impossible through Operations and
/// refuses loudly rather than inventing an encoding.
struct SyncPayloadCrypto: Sendable {
    let keys: SyncEncryptionKeys

    /// Plaintext local row → wire payload: every encrypted-classified text
    /// value sealed under the corpus key, AAD-bound to
    /// `table:rowID:column:keyID`.
    func encryptForWire(_ row: SyncRow) throws -> SyncRow {
        guard let table = SyncSchema.table(named: row.table) else {
            throw SyncError.unknownTable(row.table)
        }
        guard !table.encryptedColumns.isEmpty else { return row }
        var sealed = row
        for column in table.encryptedColumns {
            guard let value = row.columns[column] else { continue }
            switch value {
            case .null:
                continue
            case .text(let plaintext):
                do {
                    sealed.columns[column] = .text(try PayloadCipher.seal(
                        plaintext, key: keys.corpusKey,
                        binding: binding(row, column: column)))
                } catch {
                    throw SyncError.payloadCryptoFailure(
                        table: row.table, rowID: row.rowID, column: column,
                        detail: String(describing: error))
                }
            case .integer, .real:
                // SQLite's flexible typing could smuggle a number into a
                // TEXT column; no Operation writes one, and an encrypted-
                // classified value has no non-text form — refuse, never
                // invent an encoding (the blobInPayload doctrine).
                throw SyncError.payloadCryptoFailure(
                    table: row.table, rowID: row.rowID, column: column,
                    detail: "non-text value in an encrypted-classified column")
            }
        }
        return sealed
    }

    /// Wire payload → plaintext row, BEFORE any inland logic sees it.
    /// Tests only: both engine call sites pass a `SyncPulledRow` (the pull
    /// window and a push-reject's `current`) and open through the overload
    /// below. The policy (no plaintext mode): a non-`e1:` value arriving
    /// in an encrypted-classified column refuses the whole round with a
    /// typed error naming table/row — wipe-and-repush (R-2) guarantees this
    /// never fires in practice, so firing signals a real fault: fail
    /// visible, never pass through silently. Wrong-key/tamper/foreign-
    /// version failures refuse the same way (nothing unauthenticated is
    /// ever applied).
    func decryptFromWire(_ row: SyncRow) throws -> SyncRow {
        do {
            return try decryptFromWire(row, key: keys.corpusKey, keyID: keys.corpusKeyID)
        } catch let primary as SyncError {
            // CastleRules rule 15: a row written before a key change is
            // under an earlier key — the same fallback as the pulled-row
            // overload.
            guard case .payloadCryptoFailure = primary, !keys.earlierKeys.isEmpty else { throw primary }
            for id in keys.earlierKeys.keys.sorted() {
                guard let key = keys.earlierKeys[id] else { continue }
                if let opened = try? decryptFromWire(row, key: key, keyID: id) { return opened }
            }
            throw primary
        }
    }

    /// THE SEQ RULE: a row whose `server_seq` is BELOW the rotation seq is
    /// under the PREVIOUS corpus key (and its AAD names that key's id);
    /// every other row is under the current one. With no rotation — always,
    /// in production (`SyncEncryptionKeys.rotation`) — it answers the
    /// current key.
    func keyMaterial(forServerSeq seq: Int64) -> (key: SymmetricKey, keyID: String) {
        if let rotation = keys.rotation, seq < rotation.startedSeq {
            return (rotation.previousCorpusKey, rotation.previousCorpusKeyID)
        }
        return (keys.corpusKey, keys.corpusKeyID)
    }

    private func decryptFromWire(_ row: SyncRow, key: SymmetricKey, keyID: String) throws -> SyncRow {
        guard let table = SyncSchema.table(named: row.table) else {
            throw SyncError.unknownTable(row.table)
        }
        guard !table.encryptedColumns.isEmpty else { return row }
        var opened = row
        for column in table.encryptedColumns {
            guard let value = row.columns[column] else { continue }
            switch value {
            case .null:
                continue
            case .text(let encoded):
                do {
                    opened.columns[column] = .text(try PayloadCipher.open(
                        encoded, key: key,
                        binding: binding(row, column: column, keyID: keyID)))
                } catch PayloadCipherError.notEncrypted {
                    throw SyncError.unencryptedValueInEncryptedColumn(
                        table: row.table, rowID: row.rowID, column: column)
                } catch {
                    throw SyncError.payloadCryptoFailure(
                        table: row.table, rowID: row.rowID, column: column,
                        detail: String(describing: error))
                }
            case .integer, .real:
                // A number where ciphertext must stand is the same policy
                // class as bare plaintext: an unencrypted value.
                throw SyncError.unencryptedValueInEncryptedColumn(
                    table: row.table, rowID: row.rowID, column: column)
            }
        }
        return opened
    }

    func decryptFromWire(_ pulled: SyncPulledRow) throws -> SyncPulledRow {
        let material = keyMaterial(forServerSeq: pulled.serverSeq)
        do {
            return SyncPulledRow(
                row: try decryptFromWire(pulled.row, key: material.key, keyID: material.keyID),
                serverSeq: pulled.serverSeq)
        } catch let primary as SyncError {
            // CastleRules rule 15: a row from before a key change is under
            // an earlier key — the AAD binds the key id, so exactly one
            // (key, id) pair opens it; the tries are deterministic (sorted
            // ids).
            guard case .payloadCryptoFailure = primary, !keys.earlierKeys.isEmpty else { throw primary }
            for id in keys.earlierKeys.keys.sorted() {
                guard let key = keys.earlierKeys[id] else { continue }
                if let opened = try? decryptFromWire(pulled.row, key: key, keyID: id) {
                    return SyncPulledRow(row: opened, serverSeq: pulled.serverSeq)
                }
            }
            throw primary
        }
    }

    private func binding(_ row: SyncRow, column: String) -> PayloadCipher.Binding {
        binding(row, column: column, keyID: keys.corpusKeyID)
    }

    private func binding(_ row: SyncRow, column: String, keyID: String) -> PayloadCipher.Binding {
        PayloadCipher.Binding(
            table: row.table, rowID: row.rowID, column: column, keyID: keyID)
    }
}
