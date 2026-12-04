//
//  PaneEditsSinceSuspicionTests.swift
//  VariorumTests
//
//  The outside-write confirmation's fourth condition (A-982-5): it confirms
//  only if the live pane has taken no keystroke since the suspicion was
//  handed over. The count is `PaneTextAuthority.liveEdits`; the confirmation
//  (`OutsideWriteConfirmation.endRing`) captures it in the suspicion's own
//  turn and hands it back as `editsAtSuspicion`. The race this closes is
//  pinned end to end in `OutsideWriteConfirmationRaceTests`; this is the
//  rule's own truth table, driven on the authority directly.
//

import Testing
@testable import Variorum

@MainActor
@Suite("The confirmation declines once she has typed since the suspicion")
struct PaneEditsSinceSuspicionTests {
    private let pane = PaneTextAuthority.PaneKey(columnID: "c", blockID: "b", variantID: "v")
    private let nothingPending: (String) -> Bool = { _ in false }

    @Test func theCountRunsForTheLivePanesTakeAndNeverResets() {
        var authority = PaneTextAuthority()
        #expect(authority.liveEdits == 0)
        authority.bufferEdited(variantID: "v", text: "typed with no live pane")
        #expect(authority.liveEdits == 0, "no live pane: nothing counts")
        authority.focus(pane, showing: "held")
        authority.bufferEdited(variantID: "v", text: "held, typed")
        authority.bufferEdited(variantID: "v", text: "held, typed on")
        #expect(authority.liveEdits == 2, "each keystroke on the live pane's take")
        authority.bufferEdited(variantID: "other", text: "another take's buffer")
        #expect(authority.liveEdits == 2, "another take's edit is not the live pane's")
        authority.blur()
        authority.focus(pane, showing: "held, typed on")
        #expect(authority.liveEdits == 2, "a blur or a refocus never resets it")
        authority.bufferEdited(variantID: "v", text: "held, typed on, and on")
        #expect(authority.liveEdits == 3)
    }

    @Test func aSuspicionWithNoKeystrokeSinceConfirmsAsBefore() {
        var authority = PaneTextAuthority()
        authority.focus(pane, showing: "Hers.")
        let suspect = authority.settle(isPending: nothingPending, liveIncoming: "Written from outside.")
        #expect(suspect == pane)
        let captured = authority.liveEdits
        #expect(authority.confirmsOutsideWrite(
            pane, storedText: "Written from outside.", isPending: nothingPending,
            editsAtSuspicion: captured), "an outside write stands and she has not typed: the ring ends")
        #expect(!authority.confirmsOutsideWrite(
            pane, storedText: "Hers.", isPending: nothingPending, editsAtSuspicion: captured),
            "the fresh read dispels it: the row holds what the pane holds")
    }

    @Test func aKeystrokeAfterTheSuspicionDeclinesEvenAgainstAnOlderPhotograph() {
        var authority = PaneTextAuthority()
        authority.focus(pane, showing: "Hers.")
        _ = authority.settle(isPending: nothingPending, liveIncoming: "Written from outside.")
        let captured = authority.liveEdits
        authority.bufferEdited(variantID: "v", text: "Hers. And more.")
        // Her write has landed (nothing pending) and the read's photograph is
        // still the outside words: the other three conditions all hold.
        #expect(authority.confirmsOutsideWrite(
            pane, storedText: "Written from outside.", isPending: nothingPending),
            "without the count (nil): the three conditions confirm — the corner")
        #expect(!authority.confirmsOutsideWrite(
            pane, storedText: "Written from outside.", isPending: nothingPending,
            editsAtSuspicion: captured), "she typed since the suspicion: declined")
    }

    @Test func aLaterOutsideWriteBringsItsOwnSuspicionAndEndsTheRing() {
        var authority = PaneTextAuthority()
        authority.focus(pane, showing: "Hers.")
        _ = authority.settle(isPending: nothingPending, liveIncoming: "Written from outside.")
        let first = authority.liveEdits
        authority.bufferEdited(variantID: "v", text: "Hers. And more.")
        #expect(!authority.confirmsOutsideWrite(
            pane, storedText: "Written from outside.", isPending: nothingPending,
            editsAtSuspicion: first))
        // A second outside write after hers landed: its own delivery, its own
        // suspicion, its own count.
        let second = authority.settle(isPending: nothingPending, liveIncoming: "Written again from outside.")
        #expect(second == pane)
        #expect(authority.confirmsOutsideWrite(
            pane, storedText: "Written again from outside.", isPending: nothingPending,
            editsAtSuspicion: authority.liveEdits), "the later write is judged afresh: the ring ends")
    }

    @Test func theOtherThreeConditionsStillDecline() {
        var authority = PaneTextAuthority()
        authority.focus(pane, showing: "Hers.")
        _ = authority.settle(isPending: nothingPending, liveIncoming: "Written from outside.")
        let captured = authority.liveEdits
        #expect(!authority.confirmsOutsideWrite(
            pane, storedText: "Written from outside.", isPending: { $0 == "v" },
            editsAtSuspicion: captured), "something of hers unlanded")
        let other = PaneTextAuthority.PaneKey(columnID: "c", blockID: "b2", variantID: "v2")
        #expect(!authority.confirmsOutsideWrite(
            other, storedText: "Written from outside.", isPending: nothingPending,
            editsAtSuspicion: captured), "not the live pane")
        authority.blur()
        #expect(!authority.confirmsOutsideWrite(
            pane, storedText: "Written from outside.", isPending: nothingPending,
            editsAtSuspicion: captured), "the ring already ended")
    }
}
