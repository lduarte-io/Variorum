import Foundation

/// One P1 probe measured on a small and a large corpus: the samples in PAIR order — `small[i]` and
/// `large[i]` were taken back to back.
struct P1Measurement {
    let small: [Duration]
    let large: [Duration]

    var smallMedian: Duration { Self.median(small) }
    var largeMedian: Duration { Self.median(large) }

    /// The ratio as the pairs read it: the median of each pair's own `large / small`.
    var pairedRatio: Double {
        Self.median(zip(small, large).map { pair in
            let s = Self.seconds(pair.0)
            return s > 0 ? Self.seconds(pair.1) / s : .infinity
        })
    }

    static func seconds(_ d: Duration) -> Double {
        Double(d.components.seconds) + Double(d.components.attoseconds) * 1e-18
    }

    private static func median<T: Comparable>(_ values: [T]) -> T {
        values.sorted()[values.count / 2]
    }

    /// The P1 assertion with its two bounds: `pairedRatio ≤ factor`, or `largeMedian ≤ budget`.
    /// `line` is the run-log line, with every field earlier runs printed so their numbers compare: the
    /// two medians, their ratio, and the medians' larger allowance (`small × factor` or the budget, and
    /// its value) — a reference figure that neither clause compares against — then the paired ratio
    /// the ratio clause decides on.
    func verdict(factor: Double, budget: Duration, label: String) -> P1Verdict {
        let s = Self.seconds(smallMedian)
        let l = Self.seconds(largeMedian)
        let paired = pairedRatio
        let budgetSeconds = Self.seconds(budget)
        let ratioAllowance = s * factor
        let allowance = max(ratioAllowance, budgetSeconds)
        let largerTerm = ratioAllowance >= budgetSeconds
            ? String(format: "RATIO ×%.1f", factor)
            : String(format: "BUDGET %.1fms", budgetSeconds * 1000)
        let passes = paired <= factor || l <= budgetSeconds
        let line = String(
            format: "P1 %@ — small: %.3fms, big: %.3fms (%.2f×) — larger allowance %@ at %.3fms · paired ×%.2f over %ld pairs",
            label, s * 1000, l * 1000, s > 0 ? l / s : 0, largerTerm, allowance * 1000, paired, small.count)
        let failure = """
            \(label): small=\(s * 1000)ms large=\(l * 1000)ms paired=\(paired)× \
            — over ×\(factor) and over the \(budgetSeconds * 1000)ms budget (\(largerTerm) is the larger allowance)
            """
        return P1Verdict(passes: passes, line: line, failure: failure)
    }
}

struct P1Verdict {
    let passes: Bool
    let line: String
    let failure: String
}

/// How every P1 benchmark (`PerfBenchmarkTests`) samples a probe.
///
/// **The halves are taken in interleaved pairs, never as two consecutive runs.** Consecutive runs sit in
/// two windows tens of milliseconds apart, and a loaded machine changes between them: inside a
/// whole-package run the scheduler can move the test thread onto the efficiency cores (where these
/// queries take over twice the CPU time) for one window and not the other, and a probe well inside
/// its bound then reads past it. A pair is taken back to back, so both of its samples meet the same
/// placement and the same load; the median of the pairs' own ratios cannot be moved by a change
/// between pairs, while a cost that really grows with the corpus is in every pair's ratio. The order
/// alternates inside the pairs, so neither half always runs second. The measurements are in
/// `notes/plans/fixes/vx-984-test-hygiene-flakes.md`, VX-942's trace.
enum P1Sampler {
    static func measure(
        iterations: Int = 20, small: () throws -> Void, large: () throws -> Void
    ) rethrows -> P1Measurement {
        let clock = ContinuousClock()
        // One warm-up of each outside the samples (statement compilation, page cache).
        try small()
        try large()
        var smallSamples: [Duration] = []
        var largeSamples: [Duration] = []
        for index in 0..<iterations {
            if index.isMultiple(of: 2) {
                smallSamples.append(try clock.measure(small))
                largeSamples.append(try clock.measure(large))
            } else {
                largeSamples.append(try clock.measure(large))
                smallSamples.append(try clock.measure(small))
            }
        }
        return P1Measurement(small: smallSamples, large: largeSamples)
    }
}
