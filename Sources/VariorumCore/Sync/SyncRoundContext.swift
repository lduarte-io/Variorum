import Foundation

/// **VX-1110 B2 — ONE ROUND'S SHARED PREFLIGHT** (`notes/plans/vx-1110/batch-b.md`): the keys read first, ONE
/// `sync_schema_version` check, ONE challenge signer — made by the SCHEDULER alone, once at the start of a round
/// (`SyncEngine.makeRoundContext`), and handed to the round's halves: the ledger pre-pass, the pull, the push and the
/// sweep. Given one, a half skips its own schema check and signs with the round's signer; given none (every other
/// caller — `pullToHead`, the re-onboard road, the heal, every standalone entry point), a half runs its own preflight
/// exactly as before. Each half still reads its own keys, and every check that is not the schema version or the
/// challenge stays in its half (the account binding, the pull stage's header, the purge floor).
///
/// Why one is enough: the schema marker and the signer were re-made by every half of one round — thirteen calls an
/// idle round where five carry the work (T3 Q1d). A mirror deploy landing mid-round is now caught by the next round's
/// check (the §12 grammar holds per round: a mismatch refuses the whole round, outbox intact, cursor unmoved). A stale
/// or spent challenge keeps its one fresh retry: the signer is the same type, only shared. The signer is built on the
/// engine's transport; the composition passes one transport to the engine and the janitor (`SyncSession.configure`).
struct SyncRoundContext: Sendable {
    /// The corpus key id the round's signer was made with.
    let keyID: String
    let signer: SyncChallengeSigner

    /// A half's own key read must agree with the round's: a disagreement (the keys changed under the round — a
    /// passphrase follow landing mid-round) refuses the round rather than run one half on a mix of keys. The next
    /// round makes a fresh context from the keys as they then stand, which is what the refusal's sentence says
    /// ("it retries on the next sync"). PROVISIONAL (batch-b.md, B2).
    func admit(keyID: String) throws {
        guard keyID == self.keyID else { throw SyncError.keyProofChallengeStale }
    }
}
