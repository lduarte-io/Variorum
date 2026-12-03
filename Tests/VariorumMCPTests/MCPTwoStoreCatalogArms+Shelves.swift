import Foundation
import MCP

@testable import VariorumMCP

// THE CATALOG'S ARMS for the Bookcase's furniture (`notes/plans/vx-1168-execution-plan.md`)
// — the two-store rule on `rename_wing`: Studio (the client's edit wing, which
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
