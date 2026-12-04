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
        let labels: [(Operations.MCPWriteAct, String)] = [
            (.wingRename, "claude-code's wing rename"), (.bookShelf, "claude-code's book shelving"),
            (.gatheringShelf, "claude-code's gathering shelving"),
        ]
        for (act, label) in labels {
            #expect(act.undoLabel(client: "claude-code") == label)
            #expect(act.isUndoable, "\(act) is one undo for her")
        }
    }

    /// The reading and the shelf it now sits on, or taken off; a run counted;
    /// past the budget the titles go and the act stays, a book's or a
    /// gathering's (never "made a change").
    @Test func aShelvingsReceiptNamesTheReadingAndTheShelfOrKeepsTheActWithoutThem() {
        for act in [Operations.MCPWriteAct.bookShelf, .gatheringShelf] {
            #expect(MCPReceiptCopy.line([receipt(act, title: "Novel", detail: "Fiction")])
                    == "claude-code moved \u{201C}Novel\u{201D} to the shelf \u{201C}Fiction\u{201D}" + undoes)
            #expect(MCPReceiptCopy.line([receipt(act, title: "Novel")])
                    == "claude-code took \u{201C}Novel\u{201D} off its shelf" + undoes)
            #expect(MCPReceiptCopy.line([receipt(act, title: "Novel", detail: "Fiction"), receipt(act, title: "Novel")])
                    == "claude-code changed the shelf of \u{201C}Novel\u{201D} 2 times" + undoes)
        }
        let long = String(repeating: "a", count: 400)
        #expect(MCPReceiptCopy.line([receipt(.bookShelf, title: long, detail: long)])
                == "claude-code moved a book to a shelf" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.gatheringShelf, title: long)])
                == "claude-code took a gathering off its shelf" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.gatheringShelf, title: long, detail: "x"), receipt(.gatheringShelf, title: long)])
                == "claude-code changed a gathering's shelf 2 times" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.bookShelf, title: long), receipt(.bookShelf, title: long)])
                == "claude-code changed a book's shelf 2 times" + undoes)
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

    @Test func activitySaysTheShelvingInWordsOnEachSide() {
        for kind in ["book", "gathering"] {
            #expect(line("set_book_shelf", allowed: true, kind: kind)
                    == "a-client changed the shelf of \u{201C}a letter\u{201D}")
            #expect(line("set_book_shelf", allowed: true, kind: kind, count: 3)
                    == "a-client changed the shelf of \u{201C}a letter\u{201D} (3 times)")
            #expect(line("set_book_shelf", allowed: false, kind: kind)
                    == "a-client was refused changing the shelf of \u{201C}a letter\u{201D}")
        }
        #expect(line("set_book_shelf", allowed: false, kind: "book", title: nil)
                == "a-client was refused changing the shelf of a book")
    }

    @Test func eachToolSitsOnTheEditRung() {
        #expect(MCPToolFacts.rung(of: "rename_wing") == .edit)
        #expect(MCPToolFacts.scopes(of: "rename_wing") == [.wing], "decided on the wing, so only a wing grant lists it")
        #expect(MCPToolFacts.rung(of: "set_book_shelf") == .edit)
        #expect(MCPToolFacts.scopes(of: "set_book_shelf") == [.book, .wing, .gathering],
                "a book's own grant, a gathering's own grant, or its wing's")
    }

    // MARK: - The shelf family

    @Test func eachShelfActIsOneClientNamedUndo() {
        let labels: [(Operations.MCPWriteAct, String)] = [
            (.shelf, "claude-code's shelf"), (.shelfRename, "claude-code's shelf rename"),
            (.shelfGlyph, "claude-code's shelf glyph"), (.shelfMove, "claude-code's shelf move"),
            (.shelfDelete, "claude-code's shelf deletion"),
        ]
        for (act, label) in labels {
            #expect(act.undoLabel(client: "claude-code") == label)
            #expect(act.isUndoable, "\(act) is one undo for her")
        }
    }

    /// Each act names the shelf (a rename both names, a glyph the glyph, a
    /// delete how many books it left unshelved — every one, her door's count);
    /// a run counted; the trail's popover reads the same words.
    @Test func eachShelfActsReceiptNamesTheShelf() {
        #expect(MCPReceiptCopy.line([receipt(.shelf, title: "Desk")])
                == "claude-code made the shelf \u{201C}Desk\u{201D}" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.shelfRename, title: "Study", detail: "Desk")])
                == "claude-code renamed the shelf \u{201C}Desk\u{201D} to \u{201C}Study\u{201D}" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.shelfRename, title: "Study", detail: "Desk"),
                                     receipt(.shelfRename, title: "Den", detail: "Study")])
                == "claude-code renamed a shelf 2 times" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.shelfGlyph, title: "Desk", detail: "\u{263E}")])
                == "claude-code set the glyph of \u{201C}Desk\u{201D} to \u{263E}" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.shelfGlyph, title: "Desk")])
                == "claude-code cleared the glyph of \u{201C}Desk\u{201D}" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.shelfGlyph, title: "Desk"), receipt(.shelfGlyph, title: "Desk")])
                == "claude-code changed the glyph of \u{201C}Desk\u{201D} 2 times" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.shelfMove, title: "Desk")])
                == "claude-code moved the shelf \u{201C}Desk\u{201D}" + undoes)
        #expect(MCPReceiptCopy.line([receipt(.shelfMove, title: "Desk"), receipt(.shelfMove, title: "Desk")])
                == "claude-code moved the shelf \u{201C}Desk\u{201D} 2 times" + undoes)
        #expect(MCPReceiptCopy.line([deleted("Desk", books: 0)]) == "claude-code deleted the shelf \u{201C}Desk\u{201D}" + undoes)
        #expect(MCPReceiptCopy.line([deleted("Desk", books: 1)])
                == "claude-code deleted the shelf \u{201C}Desk\u{201D} \u{2014} 1 book unshelved" + undoes)
        #expect(MCPReceiptCopy.line([deleted("Desk", books: 3)])
                == "claude-code deleted the shelf \u{201C}Desk\u{201D} \u{2014} 3 books unshelved" + undoes)
        #expect(MCPReceiptCopy.actPhrase(deleted("Desk", books: 3))
                == "deleted the shelf \u{201C}Desk\u{201D} \u{2014} 3 books unshelved", "the trail's details popover")
        // A shelf made, then renamed, in one run: two acts past the budget keep
        // the count fallback (the title-free arm is for a run of ONE act).
        #expect(MCPReceiptCopy.line([receipt(.shelf, title: "Desk"), receipt(.shelfRename, title: "Study", detail: "Desk")])
                == "claude-code made 2 changes" + undoes)
    }

    /// Past the bar's budget every shelf act keeps what it did, its titles
    /// gone — the delete keeping how many books it left unshelved — never
    /// "made a change"; every line within the budget.
    @Test func aShelfActTooLongForTheBarKeepsWhatItDidWithoutTheTitles() {
        let long = String(repeating: "a", count: 400)
        let lines: [([MCPWriteReceipt], String)] = [
            ([receipt(.shelf, title: long)], "claude-code made a shelf"),
            ([receipt(.shelfRename, title: long, detail: long)], "claude-code renamed a shelf"),
            ([receipt(.shelfGlyph, title: long, detail: "\u{263E}")], "claude-code set a shelf's glyph to \u{263E}"),
            ([receipt(.shelfGlyph, title: long)], "claude-code cleared a shelf's glyph"),
            ([receipt(.shelfGlyph, title: long), receipt(.shelfGlyph, title: long)],
             "claude-code changed a shelf's glyph 2 times"),
            ([receipt(.shelfMove, title: long)], "claude-code moved a shelf"),
            ([receipt(.shelfMove, title: long), receipt(.shelfMove, title: long)], "claude-code moved a shelf 2 times"),
            ([deleted(long, books: 0)], "claude-code deleted a shelf"),
            ([deleted(long, books: 1000)], "claude-code deleted a shelf \u{2014} 1000 books unshelved"),
        ]
        for (run, said) in lines {
            let line = MCPReceiptCopy.line(run)
            #expect(line == said + undoes, "\(run.map(\.act)): \(line)")
            #expect(line.count <= MCPReceiptCopy.budget)
        }
        // The boundary: a delete's titled line fits at a short name, and one
        // character past the budget takes the twin.
        let fits = MCPReceiptCopy.line([deleted("aaaaaaa", books: 3)])
        #expect(fits.count == MCPReceiptCopy.budget && fits.contains("\u{201C}aaaaaaa\u{201D}"), "\(fits.count)")
        #expect(MCPReceiptCopy.line([deleted("aaaaaaaa", books: 3)])
                == "claude-code deleted a shelf \u{2014} 3 books unshelved" + undoes)
    }

    @Test func activitySaysTheShelfFamilyInWordsOnEachSide() {
        #expect(line("list_shelves", allowed: true, kind: "wing", title: nil) == "a-client listed a wing\u{2019}s shelves")
        #expect(line("list_shelves", allowed: true, kind: "wing", title: nil, count: 2)
                == "a-client listed a wing\u{2019}s shelves (2 times)")
        #expect(line("list_shelves", allowed: false, kind: "wing", title: nil)
                == "a-client was refused listing a wing\u{2019}s shelves")
        #expect(line("create_shelf", allowed: true, kind: "wing") == "a-client made the shelf \u{201C}a letter\u{201D}")
        #expect(line("create_shelf", allowed: true, kind: "wing", count: 3) == "a-client made 3 shelves")
        #expect(line("create_shelf", allowed: false, kind: "wing")
                == "a-client was refused making a shelf in \u{201C}a letter\u{201D}")
        #expect(line("create_shelf", allowed: false, kind: "wing", title: nil) == "a-client was refused making a shelf in a wing")
        #expect(line("rename_shelf", allowed: true, kind: "shelf") == "a-client renamed a shelf to \u{201C}a letter\u{201D}")
        #expect(line("rename_shelf", allowed: true, kind: "shelf", count: 2)
                == "a-client renamed a shelf to \u{201C}a letter\u{201D} (2 times)")
        let acts: [(String, String, String)] = [
            ("rename_shelf", "", "renaming"),
            ("set_shelf_glyph", "changed the glyph of", "setting the glyph of"),
            ("move_shelf", "moved", "moving"),
            ("delete_shelf", "deleted", "deleting"),
        ]
        for (tool, landed, refused) in acts {
            if !landed.isEmpty {
                #expect(line(tool, allowed: true, kind: "shelf")
                        == "a-client \(landed) the shelf \u{201C}a letter\u{201D}")
                #expect(line(tool, allowed: true, kind: "shelf", count: 3)
                        == "a-client \(landed) the shelf \u{201C}a letter\u{201D} (3 times)")
            }
            #expect(line(tool, allowed: false, kind: "shelf")
                    == "a-client was refused \(refused) the shelf \u{201C}a letter\u{201D}")
            // A refused row on an id naming nothing has no title.
            #expect(line(tool, allowed: false, kind: "shelf", title: nil) == "a-client was refused \(refused) a shelf")
        }
    }

    @Test func theShelfFamilySitsOnItsRungsDecidedOnTheWing() {
        #expect(MCPToolFacts.rung(of: "list_shelves") == .read)
        #expect(MCPToolFacts.scopes(of: "list_shelves") == [.wing], "read on the wing, as list_notes(wing_id:)")
        for tool in ["create_shelf", "rename_shelf", "set_shelf_glyph", "move_shelf", "delete_shelf"] {
            #expect(MCPToolFacts.rung(of: tool) == .edit, "\(tool)")
            #expect(MCPToolFacts.scopes(of: tool) == [.wing], "\(tool): a shelf is its wing's furniture")
        }
    }
}

private func deleted(_ title: String, books: Int) -> MCPWriteReceipt {
    MCPWriteReceipt(clientName: "claude-code", act: .shelfDelete, targetID: "s1", targetTitle: title, count: books)
}
