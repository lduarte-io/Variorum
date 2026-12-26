//
//  MeasuringControlTests.swift
//  VariorumMobileTests
//
//  VM-297 — the control: the editor's script with no recorder in the process at all.
//
//  One test in a suite of its own, so that it can be run ALONE in a fresh process, where
//  nothing has recorded before it. It plays the script of
//  `MeasuringEditorActsTests` five times. The app's own record is there, as in every
//  launch, with no note in its table, so it makes no recorder whether Record is on or off.
//
//  What is looked for is whether the storage's final report of the first letter is
//  equally long in every run. If it is not, the length moves without a recorder. If it
//  is, that says nothing about a later process.
//

import Foundation
import Testing
@testable import VariorumMobile

@MainActor
@Suite("VM-297 — the control: the script with no recorder in the process", .serialized)
struct MeasuringControlTests {
    @Test func theScriptFiveTimesWithNoRecorder() async throws {
        #expect(MeasuringRecord.inATest == nil && MeasuringRecord.shared.seeds.notes.isEmpty, "no recorder can be made here")
        #expect(MeasuringFrameTick.made == 0, "run alone in a fresh process: nothing has recorded in it before")

        var first: EditorReading?
        var widths: [String] = []
        for run in 1...5 {
            let one = try await played()
            let letter = one.lines(of: "reports").prefix(2)
            widths.append(letter.last ?? "none")
            print("control, run \(run): the first letter: \(letter.joined(separator: " · "))")
            guard let first else {
                first = one
                continue
            }
            switch one.difference(from: first) {
            case .none: print("control, run \(run): the same as the first run in everything")
            case .width(let what): print("control, run \(run): the length of a final report alone differs: \(what)")
            case .real(let what): Issue.record("run \(run) differs with no recorder in the process: \(what)")
            }
        }
        #expect(widths.allSatisfy { $0.hasPrefix("final (5,") && $0.hasSuffix(") change 1, characters") }, "\(widths)")
        print("control: the first letter's final report "
            + (Set(widths).count == 1 ? "is equally long in all five runs" : "is NOT equally long in the five runs"))
        #expect(MeasuringFrameTick.made == 0)
    }
}
