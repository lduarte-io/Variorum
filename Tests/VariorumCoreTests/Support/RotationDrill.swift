import CryptoKit
import Foundation
@testable import VariorumCore

/// Begins a rotation on the fake's vault row for the seq-rule pins
/// (`KeyProofGateTests`): the pre-17 `key_vault_update` arm that sets a
/// previous corpus key and takes the rotation seq, and the follower's keys
/// carrying that previous key as a `RotationInProgress`. The deployed server
/// retired every rotation arm (artifact 17); the client-side seq rule these
/// pins exercise is `SyncPayloadCrypto.keyMaterial(forServerSeq:)`.
enum RotationDrill {
    enum DrillError: Error { case noRotationInProgress }

    /// Every rotation in the drills: the NEW key world beside the OLD, with
    /// the server-assigned seq between them.
    struct RotatedWorld {
        let newMaster: SymmetricKey
        let newCorpusKey: SymmetricKey
        let newCorpusKeyID: String
        let rotationStartedSeq: Int64
        /// The follower's keys: the current world + the previous key under
        /// the seq rule.
        let keys: SyncEncryptionKeys
        var keyProof: KeyProofMaterial { keys.keyProof }
    }

    /// Begin a rotation on the fake's vault row (the `key_vault_update`
    /// twin, authorized by the OLD proof): a fresh master + corpus key, the
    /// new proof hash installed, the previous corpus key carried as its id
    /// + a bare wrap (the wrap's content is opaque to the server; any base64
    /// serves the fake).
    static func beginRotation(
        on server: FakeSyncServer, as userID: String = FakeSyncServer.defaultUserID,
        previous: SyncEncryptionKeys, oldProof: KeyProofMaterial, expectedRevision: Int = 1
    ) async throws -> RotatedWorld {
        let newMaster = SymmetricKey(size: .bits256)
        let newCorpus = SymmetricKey(size: .bits256)
        let newID = "test-corpus-key-ROTATED-" + UUID().uuidString.lowercased().prefix(8)
        // 13y UNIT B: the write rides ONE challenge-bound proof under the
        // OLD material, and carries the SUCCESSOR (the new hash is
        // SHA-256(kp2') beside kp2' itself — they land together).
        let successor = KeyProofMaterial(master: newMaster)
        let receipt = try await server.keyVaultUpdate(
            as: userID, expectedRevision: expectedRevision,
            keyProof: server.mintProof(rpc: "key_vault_update", for: userID, material: oldProof),
            newCorpusKeyID: newID, newKeyProofHash: KeyProof.macHash(master: newMaster),
            newKeyProofMac: successor.macKeyWire,
            previousCorpusKeyID: previous.corpusKeyID,
            previousCorpusKey: Data(repeating: 0x11, count: 40).base64EncodedString())
        guard let seq = receipt.rotationStartedSeq else { throw DrillError.noRotationInProgress }
        let keys = SyncEncryptionKeys(
            corpusKey: newCorpus, corpusKeyID: newID,
            keyProof: successor,
            rotation: RotationInProgress(
                previousCorpusKey: previous.corpusKey,
                previousCorpusKeyID: previous.corpusKeyID,
                startedSeq: seq))
        return RotatedWorld(
            newMaster: newMaster, newCorpusKey: newCorpus, newCorpusKeyID: newID,
            rotationStartedSeq: seq, keys: keys)
    }
}
