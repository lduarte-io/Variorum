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
}
