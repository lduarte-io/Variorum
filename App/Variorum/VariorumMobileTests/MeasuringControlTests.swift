//
//  MeasuringControlTests.swift
//  VariorumMobileTests
//
//  VM-297 — the two controls: the editor's script twelve times with no recorder in the
//  process at all, and twelve times with a recorder in the third play alone.
//
//  Each is one test in a suite of its own, so that it can be run ALONE in a fresh
//  process, where nothing has recorded before it. Both play the script of
//  `MeasuringEditorActsTests`. The app's own record is there, as in every launch, with
//  no note in its table, so it makes no recorder whether Record is on or off.
//
//  What is looked for is whether the storage's final report of the first letter is
//  equally long in every play. Where it moves in the first control, it moves without a
//  recorder. Where it is equally long throughout, that says nothing about a later
//  process. A length that moves is told of and is no failure
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, R-B34).
//

import Foundation
import Testing
@testable import VariorumMobile

@MainActor
@Suite("VM-297 — the control: the script with no recorder in the process", .serialized)
struct MeasuringControlTests {
    @Test func theScriptTwelveTimesWithNoRecorder() async throws {
        try await playTheScriptTwelveTimes("control")
    }
}

@MainActor
@Suite("VM-297 — the second control: the script with a recorder in its third play alone", .serialized)
struct MeasuringOneRecordedPlayTests {
    @Test func theScriptTwelveTimesRecordedInTheThirdAlone() async throws {
        try await playTheScriptTwelveTimes("control, the third recorded", recorded: 3)
    }
}

/// Plays the script twelve times, holds each play against the first, and tells how long the final report of each play's
/// first letter was. `recorded`: the one play with Record on; nil for none.
@MainActor
private func playTheScriptTwelveTimes(_ name: String, recorded: Int? = nil) async throws {
    #expect(MeasuringRecord.inATest == nil && MeasuringRecord.shared.seeds.notes.isEmpty, "no recorder but the test's own")
    let plays = 12
    var first: EditorReading?
    var widths: [String] = []
    // Every recorder of a typed change makes at least one tick, so the count says whether anything has recorded yet.
    var ticks = 0
    for play in 1...plays {
        #expect(MeasuringFrameTick.made == ticks, "before play \(play) nothing recorded that was not to")
        let one: EditorReading
        if play == recorded {
            let own = try MeasuringTestRecord()
            defer { own.discard() }
            one = try await played(own)
            #expect(own.lines.contains { $0.contains(" · missed 0 of ") }, "the recorder was there, and heard everything")
            #expect(MeasuringFrameTick.made > ticks)
            ticks = MeasuringFrameTick.made
        } else {
            one = try await played()
        }

        let reports = one.lines(of: "reports")
        let letter = reports.prefix(2)
        widths.append(letter.last ?? "none")
        let finals = reports.filter { $0.hasPrefix("final ") }.count
        let longer = zip(reports, reports.dropFirst()).filter { pair in
            pair.0.hasPrefix("first ") && pair.1.hasPrefix("final ") && pair.0.dropFirst(6) != pair.1.dropFirst(6)
        }.count
        let how = play == recorded ? "RECORDED" : "not recorded"
        print("\(name), play \(play), \(how): the first letter: \(letter.joined(separator: " · "))"
            + " · in the whole play \(longer) of \(finals) final reports are longer than their first")
        guard let first else {
            first = one
            continue
        }
        switch one.difference(from: first) {
        case .none: print("\(name), play \(play): the same as the first play in everything")
        case .width(let what): print("\(name), play \(play): the length of a final report alone differs: \(what)")
        case .real(let what): Issue.record("\(name), play \(play), \(how), differs from the first play: \(what)")
        }
    }
    #expect(MeasuringFrameTick.made == ticks)
    #expect(widths.count == plays)
    #expect(widths.allSatisfy { $0.hasPrefix("final (5,") && $0.hasSuffix(") change 1, characters") }, "\(widths)")
    let moves = (1..<widths.count).filter { widths[$0] != widths[$0 - 1] }
        .map { "at play \($0 + 1), from \(widths[$0 - 1]) to \(widths[$0])" }
    print("\(name): the first letter's final report "
        + (moves.isEmpty ? "is equally long in all \(plays) plays" : "MOVED: \(moves.joined(separator: "; "))"))
}
