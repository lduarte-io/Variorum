import Dependencies
import Foundation

/// Waits for `semaphore` on a GCD thread — never a cooperative-pool one — for
/// at most `bound`. An EVENT wait: the bound runs on that thread, so the run's
/// queue cannot eat it; only the caller's own resumption afterwards queues,
/// and nothing is measured across that hop.
func awaitSignal(_ semaphore: DispatchSemaphore, within bound: Duration) async -> Bool {
    let (seconds, attoseconds) = bound.components
    let timeout = DispatchTime.now() + .nanoseconds(Int(seconds * 1_000_000_000 + attoseconds / 1_000_000_000))
    return await withCheckedContinuation { continuation in
        DispatchQueue.global().async {
            continuation.resume(returning: semaphore.wait(timeout: timeout) == .success)
        }
    }
}

/// A forced backlog on the cooperative pool's DEFAULT-priority queue, the
/// runner's queue made in one process: 50 ms blocking slices (`usleep`, not
/// spinning — the pool's threads held, the CPU idle), then ONE probe job,
/// posted last, that records when it started. Never `await` the probe's task:
/// that would escalate it past the very backlog it times.
///
/// Two shapes, because they model different queues:
/// - `.oneShot(seconds:)` — enough slices to hold every pool thread `seconds`
///   in all; it drains by itself. A job enqueued with the probe waits about
///   `seconds`; a job enqueued after the drain does not wait.
/// - `.refilling(hopSeconds:)` — each slice re-posts itself at the back until
///   `stop()` (or four hops), as every running test's next hop does under
///   Swift Testing's unbounded width — so a job waits about `hopSeconds`
///   however LATE it is posted, which a one-shot backlog cannot model (it has
///   drained before a second hop is enqueued).
final class ForcedBacklog: @unchecked Sendable {
    enum Shape {
        case oneShot(seconds: Double)
        case refilling(hopSeconds: Double)
    }

    private let stopped = LockIsolated(false)
    private let probeStart = LockIsolated<ContinuousClock.Instant?>(nil)
    private let probeStarted = DispatchSemaphore(value: 0)
    private let posted: ContinuousClock.Instant

    init(_ shape: Shape) {
        let cores = ProcessInfo.processInfo.activeProcessorCount
        switch shape {
        case .oneShot(let seconds):
            let slice: UInt32 = 50_000
            let slices = Int((seconds / 0.05).rounded(.up)) * cores
            for _ in 0..<slices {
                Task.detached(priority: .medium) { usleep(slice) }
            }
        case .refilling(let hopSeconds):
            let slices = cores * (1 + Int((hopSeconds / 0.05).rounded(.up)))
            let cap = ContinuousClock.now + .seconds(hopSeconds * 4)
            for _ in 0..<slices { Self.post(stopped, until: cap) }
        }
        posted = ContinuousClock.now
        let probeStart = probeStart, probeStarted = probeStarted
        Task.detached(priority: .medium) {
            probeStart.setValue(ContinuousClock.now)
            probeStarted.signal()
        }
    }

    private static func post(_ stopped: LockIsolated<Bool>, until cap: ContinuousClock.Instant) {
        Task.detached(priority: .medium) {
            usleep(50_000)
            if !stopped.value, ContinuousClock.now < cap { post(stopped, until: cap) }
        }
    }

    /// Stops a refilling backlog from re-posting (its slices in flight finish).
    func stop() { stopped.setValue(true) }

    /// Whether the probe has started yet (a read, never a wait).
    var probeHasStarted: Bool { probeStart.value != nil }

    /// How long the probe waited to start — POLLED from the caller's task.
    func probeWait() async throws -> Duration {
        while true {
            if let startedAt = probeStart.value { return startedAt - posted }
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    /// When the probe started and how long it waited — an event wait off the
    /// pool under the harness's one bound.
    func probe() async -> (startedAt: ContinuousClock.Instant, waited: Duration)? {
        guard await awaitSignal(probeStarted, within: harnessEventBound),
              let startedAt = probeStart.value else { return nil }
        return (startedAt, startedAt - posted)
    }
}
