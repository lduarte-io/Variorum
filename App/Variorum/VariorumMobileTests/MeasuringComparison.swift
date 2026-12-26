//
//  MeasuringComparison.swift
//  VariorumMobileTests
//
//  VM-297 — how a run of the script with the recorder on is held against runs with it
//  off.
//
//  How far iOS says a change reached is its own to settle: attribute fixing can widen
//  the storage's final report to the end of the paragraph, and whether it does is not
//  stable inside one process (`notes/TEXTKIT2_NOTES.md`, section 3). So a run with the
//  recorder on is held against the run with it off BEFORE it and the one AFTER it.
//  Where those two agree in everything, the one between has to agree with them in
//  everything, that width among it. Where they differ in that width alone, nothing can
//  be said of the one between, and another is played.
//

import Foundation
import Testing
@testable import VariorumMobile

/// What two runs of one script come to when they are held against each other. The words tell the first difference.
enum EditorDifference: Equatable {
    case none
    /// Nothing but how long some of the storage's final reports are, and what the edit trace says of that same length.
    case width(String)
    case real(String)
}

extension EditorReading {
    /// Every line of every part is held against the other's.
    func difference(from other: EditorReading) -> EditorDifference {
        guard let first = firstDifference(from: other) else { return .none }
        if let more = leavingTheWidthsOut.firstDifference(from: other.leavingTheWidthsOut) { return .real(more) }
        // The trace has the length from the report: where no report differs, a line of the trace that does is no width.
        guard lines(of: "reports") != other.lines(of: "reports") else { return .real(first) }
        return .width(first)
    }

    func lines(of part: String) -> [String] { parts.first { $0.name == part }?.lines ?? [] }

    /// The reading without the length of the final reports, for telling the two kinds of difference apart and for nothing
    /// else. The first report of each pass has where the change was and how long, and stays whole.
    private var leavingTheWidthsOut: EditorReading {
        var reading = self
        for at in reading.parts.indices {
            switch reading.parts[at].name {
            case "reports":
                reading.parts[at].lines = reading.parts[at].lines.map { line in
                    line.replacing(/^final \((\d+),\d+\)/) { "final (\($0.1), a length)" }
                }
            case "trace":
                reading.parts[at].lines = reading.parts[at].lines.map { line in
                    line.replacing(/^(#\d+ (?:EDIT|prog)  at \d+) len \d+/) { "\($0.1) a length" }
                        .replacing(#/  ⚠ widened — changed at \d+ len \d+$/#, with: "")
                        .replacing(#/widened — changed at \d+ len \d+ · /#, with: "")
                        .replacing(#/ · widened — changed at \d+ len \d+/#, with: "")
                        .replacing(/^  widened +\d+/, with: "  widened, a count")
                }
            default: break
            }
        }
        return reading
    }
}

/// Plays the script with the recorder off, on, off, on and so on, until two runs with it on were compared, of six at most.
@MainActor
func expectTheRecorderChangesNothing(
    _ name: String, sourceLocation: SourceLocation = #_sourceLocation, off: @MainActor () async throws -> EditorReading,
    on: @MainActor (_ turn: Int) async throws -> EditorReading
) async throws {
    var before = try await off()
    for part in before.parts { for line in part.lines { print("\(name), off: \(part.name): \(line)") } }
    var compared = 0
    for turn in 1...6 where compared < 2 {
        let one = try await on(turn)
        let after = try await off()
        switch after.difference(from: before) {
        case .none:
            compared += 1
            let difference = one.firstDifference(from: before)
            print("\(name), on, turn \(turn): \(difference ?? "the same as the run before it and the one after it")")
            #expect(difference == nil, "the recorder changes something", sourceLocation: sourceLocation)
        case .width(let what):
            print("\(name), on, turn \(turn): NOT COMPARABLE, the run before it and the one after it differ: \(what)")
        case .real(let what):
            Issue.record("two runs with the recorder off differ: \(what)", sourceLocation: sourceLocation)
            return
        }
        before = after
    }
    #expect(compared == 2, "two runs with the recorder on are compared, of six at most", sourceLocation: sourceLocation)
}
