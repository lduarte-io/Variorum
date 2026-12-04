//
//  MCPRestoreFacesTests.swift
//  VariorumTests
//
//  A NOTE PUT BACK FROM THE TRASH on the wire, in the app's voice
//  (`notes/plans/vx-1168-execution-plan.md`, A-1168-10): the act's receipt —
//  keyed on the note, opening it — within the bar's budget (the title dropped
//  past it, never the act), its one client-named undo, and Activity in words
//  landed and refused (W-UX-13's id rule is `MCPWingFacesTests`' walk of the
//  whole catalog).
//

import Foundation
import Testing
import VariorumCore
import VariorumMCP
@testable import Variorum

private func receipt(_ title: String?) -> MCPWriteReceipt {
    MCPWriteReceipt(clientName: "claude-code", act: .noteRestore, targetID: "note", targetTitle: title)
}

private func line(_ allowed: Bool, title: String?, count: Int = 1) -> String {
    MCPPaneCopy.activityLine(MCPActivityFace.Line(
        id: 1, clientName: "a-client", act: "restore_note", targetKind: "note", targetID: "x",
        targetTitle: title, allowed: allowed, count: count, at: "2026-12-03T00:00:00.000Z"))
}

private let undoes = " \u{00B7} \u{2325}\u{2318}Z undoes"

@Suite("VX-1168 — put a note back from the Trash: the receipt, the undo label and Activity words")
struct MCPRestoreFacesTests {
    @Test func theActIsOneClientNamedUndo() {
        #expect(Operations.MCPWriteAct.noteRestore.undoLabel(client: "claude-code")
                == "claude-code's put back from the Trash")
        #expect(Operations.MCPWriteAct.noteRestore.isUndoable)
    }

    @Test func theReceiptNamesTheNoteThatCameBack() {
        #expect(MCPReceiptCopy.line([receipt("letter")])
                == "claude-code put back \u{201C}letter\u{201D} from the Trash" + undoes)
        #expect(MCPReceiptCopy.actPhrase(receipt("letter")) == "put back \u{201C}letter\u{201D} from the Trash")
        #expect(MCPReceiptCopy.line([receipt("a"), receipt("b")])
                == "claude-code put back 2 notes from the Trash" + undoes, "a run of two, counted")
    }

    /// **Past the bar's budget ONE put back keeps the act**, its title dropped
    /// (Open › opens the note), never the generic "made a change". The oracle:
    /// the exact boundary, measured with "claude-code" and the bar's tail — a
    /// title of 21 is the longest that fits at 72, and 22 takes the next form.
    @Test func aPutBackTooLongForTheBarKeepsTheActNeverTheCount() {
        let fits = MCPReceiptCopy.line([receipt(String(repeating: "a", count: 21))])
        #expect(fits == "claude-code put back \u{201C}\(String(repeating: "a", count: 21))\u{201D} from the Trash" + undoes)
        #expect(fits.count == MCPReceiptCopy.budget, "the boundary is exact: \(fits.count)")
        let titleFree = MCPReceiptCopy.line([receipt(String(repeating: "a", count: 22))])
        #expect(titleFree == "claude-code put back a note from the Trash" + undoes)
        #expect(titleFree.count <= MCPReceiptCopy.budget)
    }

    @Test func activitySaysTheActInWords() {
        #expect(line(true, title: "a letter") == "a-client put back \u{201C}a letter\u{201D} from the Trash")
        #expect(line(true, title: "a letter", count: 2) == "a-client put back \u{201C}a letter\u{201D} from the Trash (2 times)")
        #expect(line(false, title: nil) == "a-client was refused putting back a note from the Trash",
                "a refused dead id logs no title")
        #expect(line(false, title: "a letter") == "a-client was refused putting back \u{201C}a letter\u{201D} from the Trash")
    }

    @Test func theToolSitsOnTheEditRungUnderEveryScope() {
        #expect(MCPToolFacts.rung(of: "restore_note") == .edit)
        #expect(MCPToolFacts.scopes(of: "restore_note") == [.note, .book, .gathering, .wing], "delete_note's scopes")
    }

    // MARK: - A book or a gathering put back, a chapter restored

    private func bookReceipt(_ title: String?, notes: Int) -> MCPWriteReceipt {
        MCPWriteReceipt(clientName: "claude-code", act: .bookRestore, targetID: "book", targetTitle: title, count: notes)
    }

    private func bookLine(_ act: String, _ allowed: Bool, title: String?, kind: String = "book", count: Int = 1) -> String {
        MCPPaneCopy.activityLine(MCPActivityFace.Line(
            id: 1, clientName: "a-client", act: act, targetKind: kind, targetID: "x",
            targetTitle: title, allowed: allowed, count: count, at: "2026-12-03T00:00:00.000Z"))
    }

    @Test func eachIsOneClientNamedUndo() {
        #expect(Operations.MCPWriteAct.bookRestore.undoLabel(client: "claude-code")
                == "claude-code's book put back from the Trash")
        #expect(Operations.MCPWriteAct.gatheringRestore.undoLabel(client: "claude-code")
                == "claude-code's gathering put back from the Trash")
        #expect(Operations.MCPWriteAct.chapterRestore.undoLabel(client: "claude-code") == "claude-code's chapter restore")
        #expect(Operations.MCPWriteAct.bookRestore.isUndoable && Operations.MCPWriteAct.gatheringRestore.isUndoable
                && Operations.MCPWriteAct.chapterRestore.isUndoable)
    }

    /// Her receipt counts EVERY note that came back with a book — hidden ones
    /// included — where the client's answer lists only what it can read.
    @Test func aBooksReceiptCountsEveryNoteThatCameBack() {
        #expect(MCPReceiptCopy.actPhrase(bookReceipt("Letters", notes: 2))
                == "put back the book \u{201C}Letters\u{201D} from the Trash with its 2 notes")
        #expect(MCPReceiptCopy.actPhrase(bookReceipt("Letters", notes: 1))
                == "put back the book \u{201C}Letters\u{201D} from the Trash with its 1 note")
        #expect(MCPReceiptCopy.line([bookReceipt("Letters", notes: 0)])
                == "claude-code put back the book \u{201C}Letters\u{201D} from the Trash" + undoes, "a book alone")
        #expect(MCPReceiptCopy.line([bookReceipt("a", notes: 0), bookReceipt("b", notes: 0)])
                == "claude-code put back 2 books from the Trash" + undoes)
        let gathering = MCPWriteReceipt(clientName: "claude-code", act: .gatheringRestore, targetID: "g",
                                        targetTitle: "Ideas", count: 0)
        #expect(MCPReceiptCopy.line([gathering])
                == "claude-code put back the gathering \u{201C}Ideas\u{201D} from the Trash" + undoes)
        let chapter = MCPWriteReceipt(clientName: "claude-code", act: .chapterRestore, targetID: "book",
                                      targetTitle: "Letters", detail: "Part one")
        #expect(MCPReceiptCopy.line([chapter]) == "claude-code restored the chapter \u{201C}Part one\u{201D}" + undoes)
    }

    /// **Past the bar's budget ONE put back keeps the act — and a book's
    /// count — its titles dropped.** The oracle: measured with "claude-code"
    /// and the bar's tail, a book's count of up to 9 notes keeps "from the
    /// Trash" at exactly 72; ten or more drops it, never the count.
    @Test func aPutBackTooLongForTheBarKeepsTheActAndTheCount() {
        let nine = MCPReceiptCopy.line([bookReceipt("Letters", notes: 9)])
        #expect(nine == "claude-code put back a book from the Trash with its 9 notes" + undoes)
        #expect(nine.count == MCPReceiptCopy.budget, "the boundary is exact: \(nine.count)")
        #expect(MCPReceiptCopy.line([bookReceipt("Letters", notes: 12)])
                == "claude-code put back a book with its 12 notes" + undoes)
        let long = String(repeating: "a", count: 60)
        #expect(MCPReceiptCopy.line([bookReceipt(long, notes: 0)])
                == "claude-code put back a book from the Trash" + undoes)
        #expect(MCPReceiptCopy.line([MCPWriteReceipt(clientName: "claude-code", act: .gatheringRestore,
                                                     targetID: "g", targetTitle: long, count: 0)])
                == "claude-code put back a gathering from the Trash" + undoes)
        #expect(MCPReceiptCopy.line([MCPWriteReceipt(clientName: "claude-code", act: .chapterRestore,
                                                     targetID: "book", targetTitle: "Letters", detail: long)])
                == "claude-code restored a chapter" + undoes)
    }

    @Test func activitySaysTheBookAndChapterActsInWords() {
        #expect(bookLine("restore_book", true, title: "Letters") == "a-client put back \u{201C}Letters\u{201D} from the Trash")
        #expect(bookLine("restore_book", false, title: nil) == "a-client was refused putting back a book from the Trash",
                "a refused dead id logs no title")
        #expect(bookLine("restore_book", false, title: "Ideas", kind: "gathering")
                == "a-client was refused putting back \u{201C}Ideas\u{201D} from the Trash")
        #expect(bookLine("restore_chapter", true, title: "Letters") == "a-client restored a chapter of \u{201C}Letters\u{201D}")
        #expect(bookLine("restore_chapter", true, title: "Letters", count: 2)
                == "a-client restored 2 chapters of \u{201C}Letters\u{201D}")
        #expect(bookLine("restore_chapter", false, title: nil) == "a-client was refused restoring a chapter of a book")
    }

    @Test func theBookAndChapterToolsSitOnTheEditRung() {
        #expect(MCPToolFacts.rung(of: "restore_book") == .edit)
        #expect(MCPToolFacts.scopes(of: "restore_book") == [.book, .wing, .gathering], "delete_book's scopes")
        #expect(MCPToolFacts.rung(of: "restore_chapter") == .edit)
        #expect(MCPToolFacts.scopes(of: "restore_chapter") == [.book, .wing], "delete_chapter's scopes")
    }
}
