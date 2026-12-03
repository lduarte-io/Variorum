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
// `MCPShelvesServerTests`.) And on `rename_wing`: Studio (the client's edit wing, which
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
