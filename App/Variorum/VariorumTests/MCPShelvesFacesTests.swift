//
//  MCPShelvesFacesTests.swift
//  VariorumTests
//
//  THE BOOKCASE'S FURNITURE on the wire, in the app's voice
//  (`notes/plans/vx-1168-execution-plan.md`): each act's receipt and undo
//  label — every one is ONE client-named entry, so each receipt says "⌥⌘Z
//  undoes" — the receipt keeping what it did past the bar's budget, and
//  Activity in words for the landed, the counted and the refused row
//  (W-UX-13's id rule is `MCPWingFacesTests`' walk of the whole catalog).
//

import Foundation
import Testing
import VariorumCore
import VariorumMCP
@testable import Variorum

private func receipt(
    _ act: Operations.MCPWriteAct, title: String? = "Workshop", detail: String? = nil
) -> MCPWriteReceipt {
    MCPWriteReceipt(clientName: "claude-code", act: act, targetID: "w1", targetTitle: title, detail: detail)
}

private func line(_ tool: String, allowed: Bool, kind: String, title: String? = "a letter", count: Int = 1) -> String {
    MCPPaneCopy.activityLine(MCPActivityFace.Line(
        id: 1, clientName: "a-client", act: tool, targetKind: kind, targetID: "x",
        targetTitle: title, allowed: allowed, count: count, at: "2026-12-03T00:00:00.000Z"))
}

private let undoes = " \u{00B7} \u{2325}\u{2318}Z undoes"

@Suite("VX-1168 — the Bookcase's furniture: receipts, undo labels and Activity words")
struct MCPShelvesFacesTests {
    @Test func eachActIsOneClientNamedUndo() {
        #expect(Operations.MCPWriteAct.wingRename.undoLabel(client: "claude-code") == "claude-code's wing rename")
        #expect(Operations.MCPWriteAct.wingRename.isUndoable)
    }

    /// The wing as it now reads and its old name; a run of renames counted;
    /// past the budget the names go and the act stays (never "made a change").
    @Test func aWingRenamesReceiptNamesBothNamesOrKeepsTheActWithoutThem() {
        #expect(MCPReceiptCopy.line([receipt(.wingRename, detail: "Studio")])
                == "claude-code renamed the wing \u{201C}Studio\u{201D} to \u{201C}Workshop\u{201D}" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.wingRename, detail: "Studio"), receipt(.wingRename, detail: "Workshop")])
                == "claude-code renamed a wing 2 times" + undoes)
        let long = String(repeating: "a", count: 400)
        #expect(MCPReceiptCopy.line([receipt(.wingRename, title: long, detail: long)])
                == "claude-code renamed a wing" + undoes)
        #expect(MCPReceiptCopy.actPhrase(receipt(.wingRename, detail: "Studio"))
                == "renamed the wing \u{201C}Studio\u{201D} to \u{201C}Workshop\u{201D}", "the trail's details popover")
    }

    @Test func activitySaysTheRenameInWordsOnEachSide() {
        #expect(line("rename_wing", allowed: true, kind: "wing") == "a-client renamed a wing to \u{201C}a letter\u{201D}")
        #expect(line("rename_wing", allowed: true, kind: "wing", count: 2)
                == "a-client renamed a wing to \u{201C}a letter\u{201D} (2 times)")
        #expect(line("rename_wing", allowed: false, kind: "wing")
                == "a-client was refused renaming \u{201C}a letter\u{201D}")
        // A refused row on an id naming nothing has no title: the wing's noun.
        #expect(line("rename_wing", allowed: false, kind: "wing", title: nil) == "a-client was refused renaming a wing")
    }

    @Test func eachToolSitsOnTheEditRungOnItsWing() {
        #expect(MCPToolFacts.rung(of: "rename_wing") == .edit)
        #expect(MCPToolFacts.scopes(of: "rename_wing") == [.wing], "decided on the wing, so only a wing grant lists it")
    }
}
