import Foundation
import Testing

@testable import VariorumCore

/// A mutex a synthetic body takes before every unit of its work, and a thread that holds it for long
/// stretches while the contention is on. The body then runs only in the holder's short gaps, so its
/// wall time stretches by about the same factor whatever its size: the test thread given a fraction
/// of the machine — the shape VX-942's trace found (`notes/plans/fixes/vx-984-test-hygiene-flakes.md`)
/// — forced inside this process, and costing no CPU (the holder sleeps while it holds).
private final class Contention: @unchecked Sendable {
    let gate = NSLock()
    private let state = NSCondition()
    private var active = false
    private var holding = false
    private var stopped = false
    private let hold: useconds_t
    private let gap: useconds_t

    init(holdMicroseconds: useconds_t = 1_000, gapMicroseconds: useconds_t = 150) {
        hold = holdMicroseconds
        gap = gapMicroseconds
        let thread = Thread { [self] in run() }
        thread.start()
    }

    private func run() {
        while true {
            state.lock()
            while !active && !stopped { state.wait() }
            if stopped {
                state.unlock()
                return
            }
            state.unlock()
            gate.lock()
            state.lock()
            holding = true
            state.broadcast()
            state.unlock()
            usleep(hold)
            gate.unlock()
            // The gap is spun, not slept: a slept gap overshoots on a loaded machine, and a long gap
            // lets a whole sample through untouched.
            let reopens = ContinuousClock.now + .microseconds(Int(gap))
            while ContinuousClock.now < reopens {}
        }
    }

    /// Turns the contention on and returns once the holder holds the mutex.
    func start() {
        state.lock()
        active = true
        state.broadcast()
        while !holding { state.wait() }
        state.unlock()
    }

    func stop() {
        state.lock()
        stopped = true
        active = false
        state.broadcast()
        state.unlock()
    }
}

/// A body of `units` equal units of plain CPU work, each behind the contention's mutex.
private struct Work {
    let units: Int
    let gate: NSLock

    func run() {
        var x: UInt64 = 0x9E37_79B9_7F4A_7C15
        for _ in 0..<units {
            gate.lock()
            gate.unlock()
            for i in 0..<100 { x = x &* 6_364_136_223_846_793_005 &+ UInt64(i) }
        }
        sink(x)
    }
}

@inline(never) private func sink(_ value: UInt64) {
    if value == 1 { print("unreachable") }
}

/// The weather: the contention arrives halfway through the MEASURED samples, in the order the sampler
/// takes them, and stays. Each body's first call is its warm-up and is never counted. Laid over
/// consecutive halves it covers exactly the whole large half; laid over interleaved pairs it falls on
/// the later pairs, both of their samples alike — the same weather, as a function of time rather than
/// of which corpus is being read.
private final class Weather: @unchecked Sendable {
    let contention = Contention()
    private let lock = NSLock()
    private var measured = 0
    private var warmed: Set<String> = []
    private let arrivesAt: Int
    private(set) var clean: [Duration] = []
    private(set) var contended: [Duration] = []

    init(arrivesAt: Int) { self.arrivesAt = arrivesAt }

    func body(_ name: String, _ work: Work) -> () -> Void {
        {
            let isWarmUp = self.lock.withLock { self.warmed.insert(name).inserted }
            if isWarmUp {
                work.run()
                return
            }
            let index = self.lock.withLock { () -> Int in
                defer { self.measured += 1 }
                return self.measured
            }
            if index == self.arrivesAt { self.contention.start() }
            let took = ContinuousClock().measure { work.run() }
            self.lock.withLock {
                if index >= self.arrivesAt { self.contended.append(took) } else { self.clean.append(took) }
            }
        }
    }

    /// How much the contention stretched a sample: the median contended sample over the median clean one.
    var stretch: Double {
        func median(_ values: [Duration]) -> Double { P1Measurement.seconds(values.sorted()[values.count / 2]) }
        return median(contended) / median(clean)
    }
}

/// The P1 sampling policy (`P1Sampler`) driven with synthetic bodies, both directions, under the
/// production bounds (`PerfBenchmarkTests.ratioFactor`, `.queryBudget`).
@Suite("P1 sampling — weather between the halves never reads as cost; cost always does", .serialized, .tags(.perf))
struct P1SamplerTests {
    static let iterations = 20
    /// A flat probe's body: about 1 ms of work on this host, so the ratio term is the larger allowance
    /// (`small × 3` above the 1 ms budget) and a ten-fold body is over the budget too. Calibrated once
    /// from the quickest of five timed runs.
    static let units: Int = {
        let gate = NSLock()
        let probe = Work(units: 20, gate: gate)
        let quickest = (0..<5).map { _ in ContinuousClock().measure { probe.run() } }.min()!
        let perUnit = P1Measurement.seconds(quickest) / 20
        return max(4, Int((0.001 / perUnit).rounded(.up)))
    }()

    private func measure(small: Work, large: Work, weather: Weather?) -> P1Measurement {
        guard let weather else {
            return P1Sampler.measure(iterations: Self.iterations, small: small.run, large: large.run)
        }
        defer { weather.contention.stop() }
        return P1Sampler.measure(
            iterations: Self.iterations,
            small: weather.body("small", small), large: weather.body("large", large))
    }

    private func verdict(_ measured: P1Measurement, _ label: String) -> P1Verdict {
        let verdict = measured.verdict(
            factor: PerfBenchmarkTests.ratioFactor, budget: PerfBenchmarkTests.queryBudget, label: label)
        print(verdict.line)
        return verdict
    }

    /// **Direction 1 — weather is not cost.** Two bodies of the same cost. Contention that arrives
    /// halfway through the samples and stays — on consecutive halves, the whole large half — stretches
    /// every sample it meets by more than the bound's factor (asserted: the premise). The sampler must
    /// still read the probe as flat: the weather fell between the halves, not inside the cost. A
    /// sampler that takes the halves as two consecutive runs reads this probe past its bound.
    @Test func contentionArrivingHalfwayNeverReadsAsCorpusCost() {
        let weather = Weather(arrivesAt: Self.iterations)
        let flat = Work(units: Self.units, gate: weather.contention.gate)
        let measured = measure(small: flat, large: flat, weather: weather)
        let verdict = verdict(measured, "synthetic flat probe, contention arriving halfway")
        print(String(format: "P1-SAMPLER stretch ×%.1f (%ld clean, %ld contended) units %ld clean-median %.3fms",
                     weather.stretch, weather.clean.count, weather.contended.count, Self.units,
                     P1Measurement.seconds(weather.clean.sorted()[weather.clean.count / 2]) * 1000))
        #expect(weather.stretch > PerfBenchmarkTests.ratioFactor,
                "the premise: the contention stretches a sample past the bound's factor")
        #expect(verdict.passes, "\(verdict.failure)")
    }

    /// **Direction 2 — the teeth, without contention.** The large body does ten times the work: a cost
    /// that really grows with the corpus reads as one.
    @Test func aCorpusProportionalCostIsCaughtOnAQuietMachine() {
        let gate = NSLock()
        let measured = measure(
            small: Work(units: Self.units, gate: gate), large: Work(units: Self.units * 10, gate: gate),
            weather: nil)
        let verdict = verdict(measured, "synthetic ×10 probe, no contention")
        #expect(!verdict.passes, "a ten-fold cost must fail the bound")
    }

    /// **Direction 2 — the teeth, under the same contention as direction 1.** Weather that stretches
    /// both halves alike must not hide a ten-fold cost.
    @Test func aCorpusProportionalCostIsCaughtUnderTheSameContention() {
        let weather = Weather(arrivesAt: Self.iterations)
        let gate = weather.contention.gate
        let measured = measure(
            small: Work(units: Self.units, gate: gate), large: Work(units: Self.units * 10, gate: gate),
            weather: weather)
        let verdict = verdict(measured, "synthetic ×10 probe, contention arriving halfway")
        #expect(weather.contended.count == Self.iterations, "the premise: the contention met half the samples")
        #expect(!verdict.passes, "a ten-fold cost must fail the bound under contention too")
    }
}
