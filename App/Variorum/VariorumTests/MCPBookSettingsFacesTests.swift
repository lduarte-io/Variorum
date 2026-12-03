//
//  MCPBookSettingsFacesTests.swift
//  VariorumTests
//
//  A BOOK's SETTINGS AND PINS on the wire, in the app's voice
//  (`notes/plans/vx-1168-execution-plan.md`, batch 1): each act's receipt and
//  undo label — every one is ONE client-named entry, so each receipt says
//  "⌥⌘Z undoes" — and Activity in words for the landed, the counted and the
//  refused row, on each side a two-sided act logs (W-UX-13's id rule is
//  `MCPWingFacesTests`' walk of the whole catalog). PROVISIONAL words, her
//  copy pass.
//

import Foundation
import Testing
import VariorumCore
import VariorumMCP
@testable import Variorum

private func receipt(
    _ act: Operations.MCPWriteAct, title: String? = "Novel", detail: String? = nil
) -> MCPWriteReceipt {
    MCPWriteReceipt(clientName: "claude-code", act: act, targetID: "t1", targetTitle: title, detail: detail)
}

private func line(_ tool: String, allowed: Bool, kind: String, count: Int = 1) -> String {
    MCPPaneCopy.activityLine(MCPActivityFace.Line(
        id: 1, clientName: "a-client", act: tool, targetKind: kind, targetID: "x",
        targetTitle: "a letter", allowed: allowed, count: count, at: "2026-12-03T00:00:00.000Z"))
}

private let undoes = " \u{00B7} \u{2325}\u{2318}Z undoes"

@Suite("VX-1168 batch 1 — a book's settings and pins: receipts, undo labels and Activity words")
struct MCPBookSettingsFacesTests {
    @Test func eachActIsOneClientNamedUndo() {
        let labels: [(Operations.MCPWriteAct, String)] = [
            (.noteWordTarget, "claude-code's word target"), (.bookExtent, "claude-code's book extent"),
            (.pin, "claude-code's pin"), (.unpin, "claude-code's unpin"),
            (.journalSetting, "claude-code's journal setting"),
        ]
        for (act, label) in labels {
            #expect(act.undoLabel(client: "claude-code") == label)
            #expect(act.isUndoable, "\(act) is one undo for her")
        }
    }

    @Test func aWordTargetsReceiptSaysTheTargetOrTheClear() {
        #expect(MCPReceiptCopy.line([receipt(.noteWordTarget, title: "essay", detail: "1200")])
                == "claude-code set a word target of 1,200 words on \u{201C}essay\u{201D}" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.noteWordTarget, title: "essay")])
                == "claude-code cleared the word target of \u{201C}essay\u{201D}" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.noteWordTarget, title: "essay", detail: "5"),
                                      receipt(.noteWordTarget, title: "essay", detail: "6")])
                == "claude-code set the word target of \u{201C}essay\u{201D} 2 times" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.bookExtent)])
                == "claude-code set the length and extent of \u{201C}Novel\u{201D}" + undoes)
    }

    @Test func aPinsReceiptNamesTheNoteAndTheBook() {
        #expect(MCPReceiptCopy.line([receipt(.pin, detail: "preface")])
                == "claude-code pinned \u{201C}preface\u{201D} in \u{201C}Novel\u{201D}" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.unpin, detail: "preface")])
                == "claude-code unpinned \u{201C}preface\u{201D} in \u{201C}Novel\u{201D}" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.pin, detail: "a"), receipt(.pin, detail: "b")])
                == "claude-code pinned 2 notes in \u{201C}Novel\u{201D}" + undoes)
    }

    @Test func theJournalSettingsReceiptSaysWhichWay() {
        #expect(MCPReceiptCopy.line([receipt(.journalSetting, title: "Days", detail: "on")])
                == "claude-code turned date-stamped entries on in \u{201C}Days\u{201D}" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.journalSetting, title: "Days", detail: "off")])
                == "claude-code turned date-stamped entries off in \u{201C}Days\u{201D}" + undoes)
    }

    @Test func activitySaysEachActInWordsOnEachSide() {
        #expect(line("set_word_target", allowed: true, kind: "note")
                == "a-client set the word target of \u{201C}a letter\u{201D}")
        #expect(line("set_word_target", allowed: true, kind: "book", count: 2)
                == "a-client set the length and extent of \u{201C}a letter\u{201D} (2 times)")
        #expect(line("set_word_target", allowed: false, kind: "note")
                == "a-client was refused setting the word target of \u{201C}a letter\u{201D}")
        #expect(line("set_word_target", allowed: false, kind: "book")
                == "a-client was refused setting the length and extent of \u{201C}a letter\u{201D}")
        #expect(line("pin_note_in_book", allowed: true, kind: "book")
                == "a-client pinned or unpinned a note in \u{201C}a letter\u{201D}")
        #expect(line("pin_note_in_book", allowed: true, kind: "book", count: 3)
                == "a-client pinned or unpinned 3 notes in \u{201C}a letter\u{201D}")
        #expect(line("pin_note_in_book", allowed: false, kind: "book")
                == "a-client was refused pinning or unpinning a note in \u{201C}a letter\u{201D}")
        #expect(line("pin_note_in_book", allowed: false, kind: "note")
                == "a-client was refused pinning or unpinning \u{201C}a letter\u{201D} in a book")
    }

    @Test func eachToolSitsOnTheEditRung() {
        for tool in ["set_word_target", "pin_note_in_book"] {
            #expect(MCPToolFacts.rung(of: tool) == .edit, "\(tool)")
        }
        #expect(MCPToolFacts.scopes(of: "pin_note_in_book") == [.book, .wing], "move_note_in_book's scopes")
    }
}
