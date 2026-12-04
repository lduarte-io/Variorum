//
//  MCPDuplicateBookFacesTests.swift
//  VariorumTests
//
//  HER DUPLICATE BOOK… on the wire, in the app's voice
//  (`notes/plans/vx-1168-execution-plan.md`, A-1168-8, R-1168-2): the two
//  acts' receipts — keyed on the new book, naming the book it came from, and
//  with copies counting the notes left out — within the bar's budget (the
//  source's name dropped first, then the new book's, never the count), the
//  client-named undo labels, and Activity in words on each side the two-sided
//  act logs, with her own line for a duplicate with copies (W-UX-13's id rule
//  is `MCPWingFacesTests`' walk of the whole catalog).
//

import Foundation
import Testing
import VariorumCore
import VariorumMCP
@testable import Variorum

private func receipt(
    _ act: Operations.MCPWriteAct, _ title: String?, from source: String?, leftOut: Int = 1,
    client: String = "claude-code"
) -> MCPWriteReceipt {
    MCPWriteReceipt(clientName: client, act: act, targetID: "new", targetTitle: title, detail: source, count: leftOut)
}

private func line(_ act: String, allowed: Bool = true, kind: String, title: String?, count: Int = 1) -> String {
    MCPPaneCopy.activityLine(MCPActivityFace.Line(
        id: 1, clientName: "a-client", act: act, targetKind: kind, targetID: "x",
        targetTitle: title, allowed: allowed, count: count, at: "2026-12-03T00:00:00.000Z"))
}

private let undoes = " \u{00B7} \u{2325}\u{2318}Z undoes"
private let open = "\u{201C}"
private let close = "\u{201D}"

private func t(_ n: Int, _ c: Character) -> String { String(repeating: c, count: n) }

@Suite("VX-1168 — duplicate a book: the receipts, the undo labels and Activity words")
struct MCPDuplicateBookFacesTests {
    @Test func eachFormIsOneClientNamedUndo() {
        #expect(Operations.MCPWriteAct.bookDuplicate.undoLabel(client: "claude-code") == "claude-code's book duplicate")
        #expect(Operations.MCPWriteAct.bookDuplicateWithCopies.undoLabel(client: "claude-code")
                == "claude-code's book duplicate with copies")
        #expect(Operations.MCPWriteAct.bookDuplicate.isUndoable && Operations.MCPWriteAct.bookDuplicateWithCopies.isUndoable)
    }

    @Test func thePlainReceiptNamesBothBooks() {
        #expect(MCPReceiptCopy.line([receipt(.bookDuplicate, "Orbit again", from: "Orbit")])
                == "claude-code duplicated \(open)Orbit\(close) as \(open)Orbit again\(close)" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.bookDuplicate, "a", from: "Orbit"), receipt(.bookDuplicate, "b", from: "Orbit")])
                == "claude-code duplicated 2 books" + undoes, "a run of two, counted")
    }

    /// The trail's details popover says the whole sentence (no budget): with
    /// copies, how many notes stayed out whenever any did, and nothing about
    /// it when none did.
    @Test func theWithCopiesSentenceSaysHowManyNotesWereLeftOut() {
        #expect(MCPReceiptCopy.actPhrase(receipt(.bookDuplicateWithCopies, "Orbit copy", from: "Orbit", leftOut: 2))
                == "duplicated \(open)Orbit\(close) with copies as \(open)Orbit copy\(close) \u{2014} 2 notes left out")
        #expect(MCPReceiptCopy.actPhrase(receipt(.bookDuplicateWithCopies, "Orbit copy", from: "Orbit", leftOut: 1))
                == "duplicated \(open)Orbit\(close) with copies as \(open)Orbit copy\(close) \u{2014} 1 note left out")
        #expect(MCPReceiptCopy.line([receipt(.bookDuplicateWithCopies, "Orb 2", from: "Orb", leftOut: 0)])
                == "claude-code duplicated \(open)Orb\(close) with copies as \(open)Orb 2\(close)" + undoes,
                "none left out: nothing said about it")
    }

    /// **Past the bar's budget ONE plain duplicate keeps what it did** — the
    /// new book's name, then the act alone. The oracle: the exact boundaries,
    /// measured with "claude-code" and the bar's tail.
    @Test func aPlainDuplicateTooLongForTheBarKeepsTheNewNameThenTheAct() {
        // Titled: the two names totalling 28 fit (44 + 28 = 72).
        let fits = MCPReceiptCopy.line([receipt(.bookDuplicate, t(14, "b"), from: t(14, "a"))])
        #expect(fits == "claude-code duplicated \(open)\(t(14, "a"))\(close) as \(open)\(t(14, "b"))\(close)" + undoes)
        #expect(fits.count == MCPReceiptCopy.budget, "the boundary is exact: \(fits.count)")
        // One more: the source's name goes; a new name of 24 fits that form (48 + 24 = 72).
        let named = MCPReceiptCopy.line([receipt(.bookDuplicate, t(24, "b"), from: t(15, "a"))])
        #expect(named == "claude-code duplicated a book as \(open)\(t(24, "b"))\(close)" + undoes)
        #expect(named.count == MCPReceiptCopy.budget)
        #expect(MCPReceiptCopy.line([receipt(.bookDuplicate, t(25, "b"), from: t(15, "a"))])
                == "claude-code duplicated a book" + undoes)
    }

    /// **Past the budget ONE duplicate with copies never drops the count** —
    /// the act's words shorten around it: "with copies" kept with the count's
    /// short spelling, then the count in full with "with copies" gone, then
    /// both short. The oracle: each form at the client name's length where it
    /// is the longest that fits.
    @Test func aDuplicateWithCopiesTooLongForTheBarKeepsTheCount() {
        // With "claude-code", the long forms never fit (56 + the names + 19 > 72);
        // "with copies" and the short count do (12 + 29 + 13 + 13 = 67).
        #expect(MCPReceiptCopy.line([receipt(.bookDuplicateWithCopies, "Orbit copy", from: "Orbit", leftOut: 2)])
                == "claude-code duplicated a book with copies \u{2014} 2 left out" + undoes)
        // A client name of 16 (+ its space: 17 + 29 + 13 + 13 = 72) still says "with copies"…
        let sixteen = MCPReceiptCopy.line([receipt(.bookDuplicateWithCopies, "c", from: "s", leftOut: 2,
                                                   client: t(16, "x"))])
        #expect(sixteen == "\(t(16, "x")) duplicated a book with copies \u{2014} 2 left out" + undoes)
        #expect(sixteen.count == MCPReceiptCopy.budget)
        // …one more and the count is said in full without it (18 + 17 + 19 + 13 = 67).
        #expect(MCPReceiptCopy.line([receipt(.bookDuplicateWithCopies, "c", from: "s", leftOut: 2, client: t(17, "x"))])
                == "\(t(17, "x")) duplicated a book \u{2014} 2 notes left out" + undoes)
        // A name of 22 (23 + 17 + 19 + 13 = 72) is that form's last; 23 takes the short count.
        let full = MCPReceiptCopy.line([receipt(.bookDuplicateWithCopies, "c", from: "s", leftOut: 2, client: t(22, "x"))])
        #expect(full == "\(t(22, "x")) duplicated a book \u{2014} 2 notes left out" + undoes)
        #expect(full.count == MCPReceiptCopy.budget)
        #expect(MCPReceiptCopy.line([receipt(.bookDuplicateWithCopies, "c", from: "s", leftOut: 2, client: t(23, "x"))])
                == "\(t(23, "x")) duplicated a book \u{2014} 2 left out" + undoes)
        // None left out: "with copies" kept, the new book's name first (60 + 12 = 72).
        let none = MCPReceiptCopy.line([receipt(.bookDuplicateWithCopies, t(12, "b"), from: t(40, "a"), leftOut: 0)])
        #expect(none == "claude-code duplicated a book with copies as \(open)\(t(12, "b"))\(close)" + undoes)
        #expect(none.count == MCPReceiptCopy.budget)
        #expect(MCPReceiptCopy.line([receipt(.bookDuplicateWithCopies, t(13, "b"), from: t(40, "a"), leftOut: 0)])
                == "claude-code duplicated a book with copies" + undoes)
    }

    @Test func activitySaysTheActInWordsOnEachSide() {
        #expect(line("duplicate_book", kind: "book", title: "Orbit") == "a-client duplicated \(open)Orbit\(close)")
        #expect(line("duplicate_book", kind: "book", title: "Orbit", count: 2)
                == "a-client duplicated \(open)Orbit\(close) (2 times)")
        #expect(line("duplicate_book", allowed: false, kind: "book", title: "Orbit")
                == "a-client was refused duplicating \(open)Orbit\(close)")
        #expect(line("duplicate_book", allowed: false, kind: "wing", title: "Studio")
                == "a-client was refused duplicating a book in \(open)Studio\(close)")
        #expect(line("duplicate_book", allowed: false, kind: "wing", title: nil)
                == "a-client was refused duplicating a book in a wing")
    }

    /// Her own line for a duplicate with copies — the new book, and how many
    /// notes the client could not copy, whenever any; nothing about it when
    /// none.
    @Test func herLineForADuplicateWithCopiesCountsTheNotesLeftOut() {
        #expect(line(MCPDuplicateBookActivity.copiesAct(leftOut: 0), kind: "book", title: "Orbit copy")
                == "a-client filled \(open)Orbit copy\(close) with copies of the notes")
        #expect(line(MCPDuplicateBookActivity.copiesAct(leftOut: 1), kind: "book", title: "Orbit copy")
                == "a-client filled \(open)Orbit copy\(close) with copies of the notes \u{2014} 1 note it may not copy "
                    + "was left out")
        #expect(line(MCPDuplicateBookActivity.copiesAct(leftOut: 3), kind: "book", title: "Orbit copy")
                == "a-client filled \(open)Orbit copy\(close) with copies of the notes \u{2014} 3 notes it may not copy "
                    + "were left out")
        #expect(MCPDuplicateBookActivity.copiesAct(leftOut: 3) == "duplicate_book_copies:3")
        #expect(MCPDuplicateBookActivity.leftOut(inAct: "duplicate_book") == nil)
        #expect(MCPDuplicateBookActivity.leftOut(inAct: "duplicate_book_copies:0") == nil, "never spelled for none")
    }

    @Test func theToolSitsOnTheWriteNewRungUnderABookOrAWing() {
        #expect(MCPToolFacts.rung(of: "duplicate_book") == .writeNew)
        #expect(MCPToolFacts.scopes(of: "duplicate_book") == [.book, .wing], "move_book_to_wing's posture")
    }
}
