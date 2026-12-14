import Foundation
import MCP

@testable import VariorumMCP

// THE CATALOG'S ARMS for a deleted tag's term (VX-1327, VX-1295;
// notes/plans/vx-1323/design.md D-8) — the two-store rule on its read and on
// its taking back. Every store holds Studio's deleted `walk` under "Walk book"
// (`walk or garden`), "Gone book" (`walk` alone) and the gathering "Walk lanes"
// (laned on walk and garden), so `list_books`' first arms already read each
// `deleted_tag` term and `collecting: false` with and without the hidden
// things. Here: the rule sent back as read (a no-op), a rule changed around the
// leftover (it lands; the path it adds names no note in any store), a deleted
// tag only a hidden Private book's rule holds and a hidden wing's LIVE tag sent
// as `deleted_tag` (in A real ids, in B and C strings naming nothing — one
// sentence either way), the stopped book's facts, the lanes sent back as read
// and with a hidden book's deleted tag, and `create_gathering`'s parse refusal.
// Walked last: no answer here carries a count of notes the earlier arms forked
// between the stores.

private func s(_ string: String) -> Value { .string(string) }

/// A deleted tag's term as a client sends it back.
private func deleted(_ id: String, _ name: String?) -> Value {
    var term: [String: Value] = ["id": s(id)]
    if let name { term["name"] = s(name) }
    return .object(["deleted_tag": .object(term)])
}

extension MCPTwoStoreCatalogServerTests {
    static let deletedTagArms: [CatalogArm] = [
        CatalogArm(label: "set_book_rule · a deleted tag's term sent back as read", tool: "set_book_rule") { w, _ in
            ["book_id": s(w.walkBook),
             "rule": .object(["or": .array([deleted(w.deadWalk, "walk"), .object(["tag": s("garden")])])])] },
        CatalogArm(label: "set_book_rule · a rule changed around a deleted tag's term", tool: "set_book_rule") { w, _ in
            ["book_id": s(w.walkBook),
             "rule": .object(["or": .array([deleted(w.deadWalk, "walk"), .object(["tag": s("garden")]),
                                            .object(["tag": s("hill")])])])] },
        CatalogArm(label: "set_book_rule · a deleted tag only a hidden Private book's rule holds", tool: "set_book_rule") { w, _ in
            ["book_id": s(w.walkBook),
             "rule": .object(["or": .array([deleted(w.hiddenDeadTag, nil), .object(["tag": s("garden")])])])] },
        CatalogArm(label: "set_book_rule · a hidden wing's live tag sent as a deleted tag", tool: "set_book_rule") { w, _ in
            ["book_id": s(w.walkBook), "rule": deleted(w.atticTopic, "attic-topic")] },
        CatalogArm(label: "set_book_rule · the book whose rule names only a deleted tag (its facts)",
                   tool: "set_book_rule") { w, _ in ["book_id": s(w.goneBook), "new_matches": s("join")] },
        CatalogArm(label: "set_gathering_lanes · a deleted tag's lane sent back as read", tool: "set_gathering_lanes") { w, _ in
            ["book_id": s(w.walkLanes),
             "lanes": .array([.object(["rule": deleted(w.deadWalk, "walk")]),
                              .object(["name": s("Beds"), "rule": .object(["tag": s("garden")])])])] },
        CatalogArm(label: "set_gathering_lanes · a deleted tag only a hidden Private book's rule holds",
                   tool: "set_gathering_lanes") { w, _ in
            ["book_id": s(w.walkLanes), "lanes": .array([.object(["rule": deleted(w.hiddenDeadTag, nil)])])] },
        CatalogArm(label: "create_gathering · a deleted tag's term", tool: "create_gathering") { w, _ in
            ["name": s("Revived"), "wing_id": s(w.studio), "rule": deleted(w.deadWalk, "walk")] },
        CatalogArm(label: "set_book_rule · a deleted tag's term not shaped as read", tool: "set_book_rule") { w, _ in
            ["book_id": s(w.walkBook),
             "rule": .object(["deleted_tag": .object(["id": s(w.hiddenDeadTag), "path": s("hike")])])] },
        CatalogArm(label: "set_book_rule · a tag path that is only #", tool: "set_book_rule") { w, _ in
            ["book_id": s(w.walkBook), "rule": .object(["tag": s("#")])] },
    ]
}
