//
//  MCPDivergeFacesTests.swift
//  VariorumTests
//
//  HER DIVERGE FOR THIS BOOK on the wire, in the app's voice
//  (`notes/plans/vx-1168-execution-plan.md`, A-1168-9): the act's receipt —
//  keyed on the copy, naming the book that holds it — within the bar's budget
//  (the book kept past a long title, then dropped, never the act), its one
//  client-named undo, and Activity in words on each side the two-sided act
//  logs (W-UX-13's id rule is `MCPWingFacesTests`' walk of the whole catalog).
//

import Foundation
import Testing
import VariorumCore
import VariorumMCP
@testable import Variorum

private func receipt(_ title: String?, book: String?) -> MCPWriteReceipt {
    MCPWriteReceipt(clientName: "claude-code", act: .diverge, targetID: "copy", targetTitle: title, detail: book)
}

private func line(_ allowed: Bool, kind: String, count: Int = 1) -> String {
    MCPPaneCopy.activityLine(MCPActivityFace.Line(
        id: 1, clientName: "a-client", act: "diverge_note_for_book", targetKind: kind, targetID: "x",
        targetTitle: "a letter", allowed: allowed, count: count, at: "2026-12-03T00:00:00.000Z"))
}

private let undoes = " \u{00B7} \u{2325}\u{2318}Z undoes"

@Suite("VX-1168 — diverge a note for one book: the receipt, the undo label and Activity words")
struct MCPDivergeFacesTests {
    @Test func theActIsOneClientNamedUndo() {
        #expect(Operations.MCPWriteAct.diverge.undoLabel(client: "claude-code") == "claude-code's diverge for a book")
        #expect(Operations.MCPWriteAct.diverge.isUndoable)
    }

    @Test func theReceiptNamesTheNoteAndTheBookThatHoldsTheCopy() {
        #expect(MCPReceiptCopy.line([receipt("chapter 1", book: "Orbit")])
                == "claude-code diverged \u{201C}chapter 1\u{201D} for \u{201C}Orbit\u{201D}" + undoes)
        // The trail's details popover says the titled sentence (no budget).
        #expect(MCPReceiptCopy.actPhrase(receipt("chapter 1", book: "Orbit"))
                == "diverged \u{201C}chapter 1\u{201D} for \u{201C}Orbit\u{201D}")
        #expect(MCPReceiptCopy.line([receipt("a", book: "Orbit"), receipt("b", book: "Orbit")])
                == "claude-code diverged 2 notes" + undoes, "a run of two, counted")
    }

    /// **Past the bar's budget ONE diverge keeps what it did** — first the
    /// book that holds the copy (the filed duplicate's rule), then the act
    /// alone — never the generic "made a change". The oracle: the exact
    /// boundaries, measured with "claude-code" and the bar's tail, each the
    /// longest that fits at 72 and one character more taking the next form.
    @Test func aDivergeTooLongForTheBarKeepsTheBookThenTheActNeverTheCount() {
        func t(_ n: Int, _ c: Character) -> String { String(repeating: c, count: n) }
        // Titled: the note's and the book's titles totalling 29 fit (43 + 29 = 72).
        let fits = MCPReceiptCopy.line([receipt(t(14, "a"), book: t(15, "b"))])
        #expect(fits == "claude-code diverged \u{201C}\(t(14, "a"))\u{201D} for \u{201C}\(t(15, "b"))\u{201D}" + undoes)
        #expect(fits.count == MCPReceiptCopy.budget, "the boundary is exact: \(fits.count)")
        // One more: the note's title goes, the book stays.
        #expect(MCPReceiptCopy.line([receipt(t(15, "a"), book: t(15, "b"))])
                == "claude-code diverged a note for \u{201C}\(t(15, "b"))\u{201D}" + undoes)
        // The book's name of 25 fits that form (47 + 25 = 72); 26 does not.
        let bookFits = MCPReceiptCopy.line([receipt(t(400, "a"), book: t(25, "b"))])
        #expect(bookFits == "claude-code diverged a note for \u{201C}\(t(25, "b"))\u{201D}" + undoes)
        #expect(bookFits.count == MCPReceiptCopy.budget)
        let titleFree = MCPReceiptCopy.line([receipt(t(400, "a"), book: t(26, "b"))])
        #expect(titleFree == "claude-code diverged a note for a book" + undoes)
        #expect(titleFree.count <= MCPReceiptCopy.budget)
        #expect(MCPReceiptCopy.line([receipt(t(400, "a"), book: nil)])
                == "claude-code diverged a note for a book" + undoes, "a receipt without the book's name")
    }

    @Test func activitySaysTheActInWordsOnEachSide() {
        #expect(line(true, kind: "book") == "a-client diverged a note for \u{201C}a letter\u{201D}")
        #expect(line(true, kind: "book", count: 3) == "a-client diverged 3 notes for \u{201C}a letter\u{201D}")
        #expect(line(false, kind: "book") == "a-client was refused diverging a note for \u{201C}a letter\u{201D}")
        #expect(line(false, kind: "note") == "a-client was refused diverging \u{201C}a letter\u{201D} for a book")
    }

    @Test func theToolSitsOnTheEditRungUnderABookOrAWing() {
        #expect(MCPToolFacts.rung(of: "diverge_note_for_book") == .edit)
        #expect(MCPToolFacts.scopes(of: "diverge_note_for_book") == [.book, .wing], "remove_note_from_book's scopes")
    }
}
