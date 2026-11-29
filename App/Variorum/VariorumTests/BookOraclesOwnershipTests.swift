//
//  BookOraclesOwnershipTests.swift
//  VariorumTests
//
//  **The VX-1101 ladder, round 1 — R1-4 (MINOR): this run's new DEBUG oracles
//  keep 18k C4's ownership rule** (`Core/Views/DebugOracleOwnership.swift`:
//  "the registrant names itself, and a teardown clears only what it still
//  owns"). DEBUG machinery, not product — so no product pin; this is the
//  rule's own table over the oracles the round named, headless:
//  `InfoPanelOracle` (the panel's doors and its Close frame), `BookListPanelProbe`
//  (the List's pane and panel) and `BookMastheadProbe`'s VX-1106 slots (the
//  title line, the mode row and its tops). With two owners standing — two
//  windows — the most recent registrant answers, and the second one leaving
//  leaves the first's answer standing. (`BookTagsSwitchProbe` takes the same
//  `OwnedSlot`; it is left out here because its `record` also writes the
//  drawing LOG that R1-9's mounted pin reads.)
//
//  Synchronous on the main actor — no other suite interleaves with it — and
//  it never resets a shared oracle: it releases its own two owners at the
//  end, so whatever another suite's live surface registered answers again.
//

import AppKit
import Foundation
import Testing
@testable import Variorum

@MainActor
@Suite("VX-1101 ladder R1-4 — the run's new DEBUG oracles keep the C4 ownership rule")
struct BookOraclesOwnershipTests {
    private let first = CGRect(x: 11, y: 101, width: 301, height: 41)
    private let second = CGRect(x: 12, y: 202, width: 302, height: 42)

    @Test func theListPanelsFramesAreEachOwnersOwn() {
        let a = UUID(), b = UUID()
        defer {
            BookListPanelProbe.release(owner: a)
            BookListPanelProbe.release(owner: b)
        }
        BookListPanelProbe.record(.panel, first, owner: a)
        BookListPanelProbe.record(.panel, second, owner: b)
        #expect(BookListPanelProbe.panelFrame == second, "the most recent registrant answers")
        BookListPanelProbe.withdraw(.panel, owner: b)
        #expect(BookListPanelProbe.panelFrame == first,
                "the second window's panel leaving leaves the first window's standing (old: the slot cleared)")
        BookListPanelProbe.record(.pane, first, owner: a)
        BookListPanelProbe.release(owner: b)
        #expect(BookListPanelProbe.paneFrame == first && BookListPanelProbe.panelFrame == first,
                "a book leaving releases only its own")
        BookListPanelProbe.release(owner: a)
        #expect(BookListPanelProbe.panelFrame != first && BookListPanelProbe.paneFrame != first,
                "and its own do go")
    }

    @Test func theMastheadsSlotsAreKeyedByBookAndOwnedByTheWritingBook() {
        let a = UUID(), b = UUID()
        let key = "BookOraclesOwnershipTests.\(UUID().uuidString)"
        defer {
            BookMastheadProbe.release(owner: a)
            BookMastheadProbe.release(owner: b)
        }
        BookMastheadProbe.recordTitleLine(key, first, owner: a)
        BookMastheadProbe.recordModeRow(key, first, owner: a)
        BookMastheadProbe.recordTitleLine(key, second, owner: b)
        BookMastheadProbe.recordModeRow(key, second, owner: b)
        BookMastheadProbe.recordModeRow(key, first.offsetBy(dx: 0, dy: 14), owner: a)
        #expect(BookMastheadProbe.modeRowFrames[key] == first.offsetBy(dx: 0, dy: 14))
        #expect(BookMastheadProbe.modeRowTops[key] == [first.minY, first.minY + 14],
                "a book's tops build on its OWN list, never another window's")
        BookMastheadProbe.release(owner: a)
        #expect(BookMastheadProbe.titleLineFrames[key] == second && BookMastheadProbe.modeRowFrames[key] == second,
                "the first window's book leaving leaves the second's standing")
        #expect(BookMastheadProbe.modeRowTops[key] == [second.minY])
        BookMastheadProbe.release(owner: b)
        #expect(BookMastheadProbe.titleLineFrames[key] == nil && BookMastheadProbe.modeRowFrames[key] == nil
                    && BookMastheadProbe.modeRowTops[key] == nil,
                "no owner left: nothing answers for the book")
    }

    @Test func thePanelsDoorsAndCloseFrameAreThePanelsOwn() {
        let a = UUID(), b = UUID()
        defer {
            InfoPanelOracle.release(owner: a)
            InfoPanelOracle.release(owner: b)
        }
        let one = LibraryInfoPanel.Subject.note(id: "BookOraclesOwnershipTests.one", title: "one")
        let two = LibraryInfoPanel.Subject.note(id: "BookOraclesOwnershipTests.two", title: "two")
        InfoPanelOracle.register(one, open: {}, close: {}, owner: a)
        InfoPanelOracle.recordCloseFrame(first, owner: a)
        InfoPanelOracle.register(two, open: {}, close: {}, owner: b)
        InfoPanelOracle.recordCloseFrame(second, owner: b)
        #expect(InfoPanelOracle.shownSubject == two && InfoPanelOracle.closeFrame == second)
        InfoPanelOracle.release(owner: b)
        #expect(InfoPanelOracle.shownSubject == one, "the second panel leaving leaves the first's doors")
        #expect(InfoPanelOracle.closeFrame == first,
                "…and the first's Close frame (old: written with no owner, a departed panel's could stand)")
        #expect(InfoPanelOracle.openDoor != nil && InfoPanelOracle.closeDoor != nil)
        InfoPanelOracle.release(owner: a)
        #expect(InfoPanelOracle.shownSubject != one && InfoPanelOracle.closeFrame != first, "and its own do go")
    }
}
