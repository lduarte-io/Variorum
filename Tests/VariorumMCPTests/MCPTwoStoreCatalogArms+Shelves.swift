import Foundation
import MCP

@testable import VariorumMCP

// THE CATALOG'S ARMS for the Bookcase's furniture (`notes/plans/vx-1168-execution-plan.md`)
// — the two-store rule on `set_book_shelf`: Traveler (in Studio by now) onto
// Studio's shelf, where a hidden Private book sits in A, then the same shelf,
// off it again; a readable Home book onto Home's shelf (another hidden Private
// book there in A) under its book grant; the gathering onto Studio's shelf; ONE
// sentence for Home's shelf (another wing's), a hidden wing's shelf and an id
// naming nothing; the one not-shared shape on a hidden book, a hidden Private
// book, a hidden wing's book (on its wing's shelf in A) and the daily Journal.
// (No `list_books` arm: by the walk's end its counts read rows the enumerated
// exceptions forked between the stores; the shelf read is pinned in
// `MCPShelvesServerTests`.) The shelf family: Studio's shelves listed (a hidden
// Private book on one in A), a shelf made there, renamed, its glyph cleared,
// moved, and Studio's shelf deleted (its hidden book included) — each landed
// arm, its no-op and her rules' refusals answering the same in every store;
// the one not-shared shape on Home (no Home wing grant), the hidden wing and
// its shelf, a deleted shelf and an id naming nothing; `move_shelf`'s one
// sentence for an anchor of the hidden wing, of Home and naming nothing. And
// on `rename_wing`: Studio (the client's edit wing, which
// in A holds hidden Private books) renamed, the same name again, the name of a
// wing hidden in A (duplicate names are legal: nothing is checked or said);
// the one not-shared shape on a hidden wing, on Home without a Home wing grant,
// and on an id naming nothing — each answer byte-identical with and without the
// hidden things. Walked LAST: the rename changes the wing name every later
// answer would carry. (No `list_wings` arm here: by the walk's end its counts
// read rows the enumerated exceptions forked between the stores.)

private func s(_ string: String) -> Value { .string(string) }

extension MCPTwoStoreCatalogServerTests {
    static let shelvesArms: [CatalogArm] = [
        CatalogArm(label: "set_book_shelf · Traveler onto Studio's shelf (a hidden Private book on it)",
                   tool: "set_book_shelf") { w, _ in ["book_id": s(w.traveler), "shelf_id": s(w.studioShelf)] },
        CatalogArm(label: "set_book_shelf · Traveler, the same shelf", tool: "set_book_shelf") { w, _ in
            ["book_id": s(w.traveler), "shelf_id": s(w.studioShelf)] },
        CatalogArm(label: "set_book_shelf · Traveler onto Home's shelf (another wing's)", tool: "set_book_shelf") { w, _ in
            ["book_id": s(w.traveler), "shelf_id": s(w.homeShelf)] },
        CatalogArm(label: "set_book_shelf · Traveler onto a hidden wing's shelf", tool: "set_book_shelf") { w, _ in
            ["book_id": s(w.traveler), "shelf_id": s(w.atticShelf)] },
        CatalogArm(label: "set_book_shelf · Traveler onto an id naming nothing", tool: "set_book_shelf") { w, _ in
            ["book_id": s(w.traveler), "shelf_id": s("00000000-0000-4000-8000-00000000dead")] },
        CatalogArm(label: "set_book_shelf · Traveler off its shelf", tool: "set_book_shelf") { w, _ in
            ["book_id": s(w.traveler), "shelf_id": .null] },
        CatalogArm(label: "set_book_shelf · Shared onto Home's shelf (a hidden Private book on it)",
                   tool: "set_book_shelf") { w, _ in ["book_id": s(w.shared), "shelf_id": s(w.homeShelf)] },
        CatalogArm(label: "set_book_shelf · the gathering onto Studio's shelf", tool: "set_book_shelf") { w, _ in
            ["book_id": s(w.gathering), "shelf_id": s(w.studioShelf)] },
        CatalogArm(label: "set_book_shelf · a hidden book", tool: "set_book_shelf") { w, _ in
            ["book_id": s(w.vault), "shelf_id": s(w.homeShelf)] },
        CatalogArm(label: "set_book_shelf · a hidden Private book", tool: "set_book_shelf") { w, _ in
            ["book_id": s(w.diary), "shelf_id": .null] },
        CatalogArm(label: "set_book_shelf · a hidden wing's book", tool: "set_book_shelf") { w, _ in
            ["book_id": s(w.atticBook), "shelf_id": s(w.atticShelf)] },
        CatalogArm(label: "set_book_shelf · the daily Journal", tool: "set_book_shelf") { w, _ in
            ["book_id": s(w.journalBook), "shelf_id": s(w.homeShelf)] },
        // The shelf family.
        CatalogArm(label: "list_shelves · Studio (a hidden Private book on its shelf)", tool: "list_shelves") { w, _ in
            ["wing_id": s(w.studio)] },
        CatalogArm(label: "list_shelves · Home (no Home wing grant)", tool: "list_shelves") { _, _ in ["wing_id": s("")] },
        CatalogArm(label: "list_shelves · a hidden wing", tool: "list_shelves") { w, _ in ["wing_id": s(w.attic)] },
        CatalogArm(label: "list_shelves · an id naming nothing", tool: "list_shelves") { _, _ in
            ["wing_id": s("00000000-0000-4000-8000-00000000dead")] },
        CatalogArm(label: "create_shelf · Studio, with a glyph", tool: "create_shelf",
                   args: { w, _ in ["wing_id": s(w.studio), "name": s("New shelf"), "glyph": s("\u{263E}")] },
                   capture: { ["newShelf": $0["shelf_id"] as? String ?? ""] }),
        CatalogArm(label: "create_shelf · Studio, an emoji glyph", tool: "create_shelf") { w, _ in
            ["wing_id": s(w.studio), "name": s("Picture shelf"), "glyph": s("\u{1F600}")] },
        CatalogArm(label: "create_shelf · Home (no Home wing grant)", tool: "create_shelf") { _, _ in
            ["wing_id": s(""), "name": s("Home shelf two")] },
        CatalogArm(label: "create_shelf · a hidden wing", tool: "create_shelf") { w, _ in
            ["wing_id": s(w.attic), "name": s("Loft shelf")] },
        CatalogArm(label: "rename_shelf · the new shelf", tool: "rename_shelf") { _, c in
            ["shelf_id": s(c["newShelf"] ?? ""), "name": s("Renamed shelf")] },
        CatalogArm(label: "rename_shelf · the new shelf, the same name", tool: "rename_shelf") { _, c in
            ["shelf_id": s(c["newShelf"] ?? ""), "name": s("Renamed shelf")] },
        CatalogArm(label: "rename_shelf · Studio's shelf, a hidden wing's shelf's name", tool: "rename_shelf") { w, _ in
            ["shelf_id": s(w.studioShelf), "name": s("Attic shelf")] },
        CatalogArm(label: "rename_shelf · Home's shelf (no Home wing grant; a hidden Private book on it)",
                   tool: "rename_shelf") { w, _ in ["shelf_id": s(w.homeShelf), "name": s("Lobby")] },
        CatalogArm(label: "rename_shelf · a hidden wing's shelf", tool: "rename_shelf") { w, _ in
            ["shelf_id": s(w.atticShelf), "name": s("Lobby")] },
        CatalogArm(label: "rename_shelf · an id naming nothing", tool: "rename_shelf") { _, _ in
            ["shelf_id": s("00000000-0000-4000-8000-00000000dead"), "name": s("Lobby")] },
        CatalogArm(label: "set_shelf_glyph · the new shelf, cleared", tool: "set_shelf_glyph") { _, c in
            ["shelf_id": s(c["newShelf"] ?? ""), "glyph": .null] },
        CatalogArm(label: "set_shelf_glyph · the new shelf, cleared again", tool: "set_shelf_glyph") { _, c in
            ["shelf_id": s(c["newShelf"] ?? ""), "glyph": .null] },
        CatalogArm(label: "set_shelf_glyph · Studio's shelf, two characters", tool: "set_shelf_glyph") { w, _ in
            ["shelf_id": s(w.studioShelf), "glyph": s("ab")] },
        CatalogArm(label: "set_shelf_glyph · a hidden wing's shelf", tool: "set_shelf_glyph") { w, _ in
            ["shelf_id": s(w.atticShelf), "glyph": s("\u{25C6}")] },
        CatalogArm(label: "move_shelf · the new shelf to the start", tool: "move_shelf") { _, c in
            ["shelf_id": s(c["newShelf"] ?? ""), "at": s("start")] },
        CatalogArm(label: "move_shelf · the new shelf to the start again", tool: "move_shelf") { _, c in
            ["shelf_id": s(c["newShelf"] ?? ""), "at": s("start")] },
        CatalogArm(label: "move_shelf · after a hidden wing's shelf", tool: "move_shelf") { w, c in
            ["shelf_id": s(c["newShelf"] ?? ""), "after_shelf_id": s(w.atticShelf)] },
        CatalogArm(label: "move_shelf · before Home's shelf (another wing)", tool: "move_shelf") { w, c in
            ["shelf_id": s(c["newShelf"] ?? ""), "before_shelf_id": s(w.homeShelf)] },
        CatalogArm(label: "move_shelf · after an id naming nothing", tool: "move_shelf") { _, c in
            ["shelf_id": s(c["newShelf"] ?? ""), "after_shelf_id": s("00000000-0000-4000-8000-00000000dead")] },
        CatalogArm(label: "move_shelf · a hidden wing's shelf", tool: "move_shelf") { w, _ in
            ["shelf_id": s(w.atticShelf), "at": s("end")] },
        CatalogArm(label: "delete_shelf · Home's shelf (no Home wing grant)", tool: "delete_shelf") { w, _ in
            ["shelf_id": s(w.homeShelf)] },
        CatalogArm(label: "delete_shelf · a hidden wing's shelf", tool: "delete_shelf") { w, _ in
            ["shelf_id": s(w.atticShelf)] },
        CatalogArm(label: "delete_shelf · an id naming nothing", tool: "delete_shelf") { _, _ in
            ["shelf_id": s("00000000-0000-4000-8000-00000000dead")] },
        CatalogArm(label: "delete_shelf · Studio's shelf (a hidden Private book on it)", tool: "delete_shelf") { w, _ in
            ["shelf_id": s(w.studioShelf)] },
        CatalogArm(label: "delete_shelf · Studio's shelf again (deleted)", tool: "delete_shelf") { w, _ in
            ["shelf_id": s(w.studioShelf)] },
        CatalogArm(label: "list_shelves · Studio after the family", tool: "list_shelves") { w, _ in
            ["wing_id": s(w.studio)] },
        CatalogArm(label: "rename_wing · a hidden wing", tool: "rename_wing") { w, _ in
            ["wing_id": s(w.attic), "name": s("Loft")] },
        CatalogArm(label: "rename_wing · Home (no Home wing grant)", tool: "rename_wing") { _, _ in
            ["wing_id": s(""), "name": s("Lobby")] },
        CatalogArm(label: "rename_wing · an id naming nothing", tool: "rename_wing") { _, _ in
            ["wing_id": s("00000000-0000-4000-8000-00000000dead"), "name": s("Loft")] },
        CatalogArm(label: "rename_wing · Studio (hidden Private books inside)", tool: "rename_wing") { w, _ in
            ["wing_id": s(w.studio), "name": s("Workshop")] },
        CatalogArm(label: "rename_wing · Studio, the same name", tool: "rename_wing") { w, _ in
            ["wing_id": s(w.studio), "name": s("Workshop")] },
        CatalogArm(label: "rename_wing · Studio, a hidden wing's name", tool: "rename_wing") { w, _ in
            ["wing_id": s(w.studio), "name": s("Attic")] },
    ]
}
