//
//  MobileStoreMoments.swift
//  VariorumMobileTests
//
//  **The moment an absence check reads at.** A check that says "nothing
//  more arrived" passes over nothing when it reads while the thing could
//  still be on its way. These are the three waits that bring a check to the
//  point after which it cannot be: an event waited for by name, and the two
//  hops that put a check behind work the store and the main actor already
//  hold. The mechanisms are traced in
//  `notes/plans/vx-1324/unit-2-phone-absences.md` (PIECE 1, its three facts).
//

import Foundation
import Testing
import VariorumCore

@MainActor
enum StoreMoment {
    /// The one generous bound. An event not seen within it fails by name at
    /// the wait, never at the claim that follows it.
    nonisolated static let bound: Duration = .seconds(10)

    /// Waits for `event` — `predicate` read on the main actor every 10 ms, the
    /// run loop running between looks — and fails BY NAME at the call site
    /// when it has not come within `bound`; the test then ends there.
    static func until(
        _ event: String,
        within bound: Duration = StoreMoment.bound,
        sourceLocation: SourceLocation = #_sourceLocation,
        _ predicate: @MainActor () -> Bool
    ) async throws {
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: bound)
        while !predicate() {
            if clock.now >= deadline {
                let seen = predicate()
                try #require(
                    seen, "WAIT EXPIRED — \(event): not seen within \(bound)",
                    sourceLocation: sourceLocation)
                return
            }
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    /// **Behind the store.** One no-op read. GRDB's async access hops the
    /// caller onto the writer's serial queue and back, re-enqueuing a
    /// main-actor caller on the main queue from inside that queue's job; both
    /// queues are serial and FIFO. So this returns only after every store job
    /// enqueued before it has run AND after every main-actor continuation those
    /// jobs resumed has run. It orders STORE work and what that work resumes —
    /// never an observation's delivery, which crosses an observer queue and a
    /// scheduler task of its own (only a later value on the SAME observation
    /// orders that).
    static func behindTheStore(_ db: AppDatabase) async throws {
        _ = try await db.read { _ in 0 }
    }

    /// **Behind the main actor.** One hop: a main-actor Task spawned by a job
    /// that ran before this call is already queued ahead of it, so it runs to
    /// its first suspension first.
    static func behindTheMainActor() async {
        await Task.yield()
    }
}
