import Foundation
import MCP

@testable import VariorumMCP

// THE CATALOG'S ARMS for `restore_note` (`notes/plans/vx-1168-execution-plan.md`,
// A-1168-10): the notes the walk deleted earlier put back — `mover` and the new
// Studio note — then `mover` again, live now (not in the Trash); a note of the
// Interleaved book, held at read once back (the rung's words, no ask); and the
// one not-shared shape on notes in the Trash beyond reach once back — an
// ungranted Home note, a Private Studio note, a Studio note a hidden Private
// book takes back, a note of the hidden wing — and on a hidden live note. Each
// answer byte-identical with and without the hidden things: a hidden book the
// put back revives a membership in is never named. Walked last.

private func s(_ string: String) -> Value { .string(string) }

extension MCPTwoStoreCatalogServerTests {
    static let restoreArms: [CatalogArm] = [
        CatalogArm(label: "restore_note · mover", tool: "restore_note") { w, _ in ["note_id": s(w.mover)] },
        CatalogArm(label: "restore_note · mover again (live: not in the Trash)", tool: "restore_note") { w, _ in
            ["note_id": s(w.mover)] },
        CatalogArm(label: "restore_note · the new studio note", tool: "restore_note") { _, c in
            ["note_id": s(c["studioNew"] ?? "")] },
        CatalogArm(label: "restore_note · a note held at read once back", tool: "restore_note") { w, _ in
            ["note_id": s(w.trashedRead)] },
        CatalogArm(label: "restore_note · a hidden Home note in the Trash", tool: "restore_note") { w, _ in
            ["note_id": s(w.trashedSecret)] },
        CatalogArm(label: "restore_note · a Private note in the Trash", tool: "restore_note") { w, _ in
            ["note_id": s(w.trashedPrivate)] },
        CatalogArm(label: "restore_note · a note a hidden Private book takes back", tool: "restore_note") { w, _ in
            ["note_id": s(w.trashedInDiary)] },
        CatalogArm(label: "restore_note · a hidden wing's note in the Trash", tool: "restore_note") { w, _ in
            ["note_id": s(w.trashedAttic)] },
        CatalogArm(label: "restore_note · a hidden live note", tool: "restore_note") { w, _ in
            ["note_id": s(w.secretNote)] },
    ]
}
