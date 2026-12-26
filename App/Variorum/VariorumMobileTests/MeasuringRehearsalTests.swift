//
//  MeasuringRehearsalTests.swift
//  VariorumMobileTests
//
//  VM-297 — the acts a simulator's launch names, as they are read from its argument
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, D-62's piece 7 and D-67). What the
//  acts do is shown by such a launch and by no test: a test runner's host asks for none.
//

#if targetEnvironment(simulator)

import Testing
@testable import VariorumMobile

@Suite("VM-297 — the acts a launch asks for")
struct MeasuringRehearsalTests {
    private typealias Asked = MeasuringRehearsal.Asked

    @Test func theActsAreReadInTheirOrder() {
        let read = MeasuringRehearsal.acts(in: "screen,start,wait,open:warm-up,away,leave,open:1c · 4 spare,leave")
        #expect(read.strange.isEmpty)
        #expect(read.acts == [
            Asked(act: .screen), Asked(act: .start), Asked(act: .wait), Asked(act: .open, title: "warm-up"),
            Asked(act: .away), Asked(act: .leave), Asked(act: .open, title: "1c · 4 spare"), Asked(act: .leave),
        ])
    }

    /// Each is told, and none is taken for the act it resembles: an `open` that names no note, a title on an act that takes
    /// none, a space after the comma, and a launch that names no act at all.
    @Test(arguments: ["protection", "open", "open:", "make:warm-up", " make", ""])
    func aWordThatIsNoActIsTold(_ word: String) {
        #expect(MeasuringRehearsal.acts(in: word).acts.isEmpty)
        let read = MeasuringRehearsal.acts(in: "make,\(word),export")
        #expect(read.strange == [word])
        #expect(read.acts == [Asked(act: .make), Asked(act: .export)])
    }

    /// A launch that makes a note or does acts gives its own word, or none; one that never said that a library stands is no
    /// test runner's.
    @Test func whichLaunchIsForTheSittingsNotes() {
        let runners = ["app", "-VariorumMeasuringRecord", "YES", "-VariorumMobileEditTraceArmed", "YES"]
        #expect(MeasuringRehearsal.isForTheSittingsNotes(runners + ["-MeasuringLibraryStands"]))
        #expect(!MeasuringRehearsal.isForTheSittingsNotes(runners))
        for other in [["-MeasuringTyped", "a note"], ["-MeasuringDo", "make"], ["-MeasuringNote"]] {
            #expect(!MeasuringRehearsal.isForTheSittingsNotes(runners + other + ["-MeasuringLibraryStands"]))
        }
    }
}

#endif
