import Foundation
import GRDB

// **IS A TAG STILL WORN? — THE ONE BRAIN** (VX-825, the VX-809 run, batch 1 —
// A-809-9; shared with VX-840's Settings ▸ Tags unused-tag sweep, built in
// VX-828's run: both doors consume THIS predicate, never a twin).
//
// A tag is WORN while it — or any live tag under it (its subtree, by the
// materialized path: `deleteTag` deletes the subtree, so a tag whose child is
// worn is never "unused") — has a live application on a wearer the SCOPE
// counts:
// - a NOTE wears it through a live `post_tag` row on a live post;
// - a BLOCK wears it through a live `block_tag` row on a live block; on the
//   wire a block counts only through the live note that places it (a snippet
//   — a pool's block — or an unplaced block is reachable by no client).
//
// The SCOPE decides which wearers count:
// - `.library` — her own surface: every live wearer in the library, snippets
//   included. `countingTrashRevivable` (VX-840's Trash judgment — A-809-1's
//   lean, TRANSFERRED with VX-840 to VX-828, theirs to pass): also count an
//   application a restore would bring back — a tombstoned row on the exact
//   stamp of its tombstoned (not purged) wearer, the cascade victims
//   `restoreContainer` / `restoreBlock` revive;
// - `.reach` — the MCP door (her R-825: an answer is a pure function of the
//   client's reachable state): only wearers whose NOTE `readable` admits. The
//   closure takes candidate note ids in batches and answers the ones the
//   client can read; nothing else about the library enters the answer, so a
//   tag worn only by notes the client can't reach is "unused" to it exactly as
//   in a store where those notes do not exist. Trashed notes are reachable by
//   no client (the Trash is not the wire's), so `.reach` never counts them.
//
// P1: ∝ the subtree's applications, read in pages; `.reach` stops at the
// first readable wearer.
extension Queries {
    /// Which wearers of a tag count (see the file's head).
    public enum TagWearerScope {
        /// Her surface — every live wearer; optionally the Trash's revivable ones.
        case library(countingTrashRevivable: Bool)
        /// The wire — only wearers whose note the closure admits (batches of
        /// candidate note ids in, the readable ones out).
        case reach(readable: ([String]) throws -> Set<String>)
    }

    /// **Is `tagID` — or any live tag under it — worn by a wearer `scope`
    /// counts?** A missing or tombstoned tag is worn by nothing (false).
    public static func tagSubtreeIsWorn(
        _ db: Database, tagID: String, scope: TagWearerScope
    ) throws -> Bool {
        let subtree = try tagSubtree(db, rootID: tagID).map(\.id)
        guard !subtree.isEmpty else { return false }
        let tags = try json(subtree)
        switch scope {
        case .library(let countingTrashRevivable):
            let live = try Bool.fetchOne(db, sql: """
                SELECT EXISTS (
                    SELECT 1 FROM json_each(?) j
                    JOIN post_tag pt ON pt.tag_id = j.value AND pt.deleted_at IS NULL
                    JOIN container c ON c.id = pt.post_id AND c.deleted_at IS NULL
                ) OR EXISTS (
                    SELECT 1 FROM json_each(?) j
                    JOIN block_tag bt ON bt.tag_id = j.value AND bt.deleted_at IS NULL
                    JOIN block b ON b.id = bt.block_id AND b.deleted_at IS NULL
                )
                """, arguments: [tags, tags]) ?? false
            guard !live, countingTrashRevivable else { return live }
            return try Bool.fetchOne(db, sql: """
                SELECT EXISTS (
                    SELECT 1 FROM json_each(?) j
                    JOIN post_tag pt ON pt.tag_id = j.value AND pt.deleted_at IS NOT NULL
                    JOIN container c ON c.id = pt.post_id AND c.deleted_at = pt.deleted_at
                ) OR EXISTS (
                    SELECT 1 FROM json_each(?) j
                    JOIN block_tag bt ON bt.tag_id = j.value AND bt.deleted_at IS NOT NULL
                    JOIN block b ON b.id = bt.block_id AND b.deleted_at = bt.deleted_at
                )
                """, arguments: [tags, tags]) ?? false
        case .reach(let readable):
            // Every live note wearing a tag of the subtree, itself or through
            // a block it places — keyset-paged on the note id, each page asked
            // of the closure; the first readable wearer answers.
            var after = ""
            while true {
                let page = try String.fetchAll(db, sql: """
                    SELECT wearers.id FROM (\(Self.tagWearersSQL)) wearers
                    JOIN container c ON c.id = wearers.id AND c.deleted_at IS NULL AND c.kind = 'post'
                    WHERE wearers.id > :after
                    ORDER BY wearers.id
                    LIMIT \(Self.tagWearerPage)
                    """, arguments: ["tags": tags, "after": after])
                guard let last = page.last else { return false }
                if try !readable(page).isEmpty { return true }
                after = last
            }
        }
    }

    /// The `.reach` walk's page size.
    static let tagWearerPage = 200

    /// **THE ONE WEARER RULE's SQL** (the `.reach` walk above and
    /// `notesWearingTag` below read this one text — VX-827 U2 hoisted it, byte
    /// for byte, so the listing and the usage fact can never drift): the note
    /// id, as `id`, of every live application of a tag in `:tags` (a JSON
    /// array of tag ids) — a live `post_tag` row, or a live `block_tag` row on
    /// a live block through its live placement. The caller joins the live
    /// POST (a pool's block — a snippet — and an unplaced block wear nothing
    /// a note does).
    static let tagWearersSQL = """
        SELECT pt.post_id AS id FROM json_each(:tags) j
        JOIN post_tag pt ON pt.tag_id = j.value AND pt.deleted_at IS NULL
        UNION
        SELECT cb.container_id AS id FROM json_each(:tags) j
        JOIN block_tag bt ON bt.tag_id = j.value AND bt.deleted_at IS NULL
        JOIN block b ON b.id = bt.block_id AND b.deleted_at IS NULL
        JOIN container_block cb ON cb.block_id = b.id AND cb.deleted_at IS NULL
        """

    /// **The NOTES wearing the tag at a PATH, or a tag under it** (VX-827 U2 —
    /// VX-810, `list_notes`' `tag`): the live tags at exactly `path`
    /// (`liveTagIDs` — in one wing as surfaces read it, or `wingID` nil in
    /// every wing), each one's subtree exactly as the rule grammar matches a
    /// tag term (`tagSubtree` — the root and its OWN wing's tags under its
    /// path; another wing's same-path twin is another root), and every live
    /// POST wearing a tag of those subtrees by THE ONE wearer rule
    /// (`tagWearersSQL` — on the note itself or on a live block it places).
    /// A path no live tag holds lists nothing. Reach-blind (the wire's rule
    /// goes on top), distinct, ordered by note id.
    ///
    /// P1: ∝ the wings probed (shelf-scale), the subtrees (the vocabulary —
    /// author-scale metadata, `allTags`' posture) and THEIR applications
    /// (`idx_post_tag_tag`, `idx_block_tag_tag`, `uq_cblock_ownership`) —
    /// never the notes, blocks or other tags' applications of the library.
    public static func notesWearingTag(_ db: Database, path: String, wingID: String?) throws -> [String] {
        var subtree: [String] = []
        for root in try liveTagIDs(db, path: path, wingID: wingID) {
            subtree += try tagSubtree(db, rootID: root).map(\.id)
        }
        guard !subtree.isEmpty else { return [] }
        // CROSS JOIN (the VX-654 lesson): the WEARERS drive and each is probed
        // in `container` by its primary key. A plain JOIN lets SQLite walk every
        // post through `idx_container_kind` — a SEARCH that is a corpus scan —
        // probing an automatic index on the wearers (pinned: the library-growth
        // pin is red on the plain JOIN).
        return try String.fetchAll(db, sql: """
            SELECT wearers.id FROM (\(Self.tagWearersSQL)) wearers
            CROSS JOIN container c ON c.id = wearers.id AND c.deleted_at IS NULL AND c.kind = 'post'
            ORDER BY wearers.id
            """, arguments: ["tags": try json(Array(Set(subtree)).sorted())])
    }

    /// One note and one tag it wears.
    public struct TagWearing: Equatable, Hashable, Sendable {
        public let noteID: String
        public let tagID: String
    }

    /// **Which tags each of these notes wears** (`list_tags`): THE ONE wearer rule
    /// read from the NOTE's side — a live application on the note itself, or on a
    /// live block it places — each pair once, however many of its blocks wear the tag.
    /// The rule's own text (`tagWearersSQL`) starts from the tags, so it would read
    /// every application of every tag to answer about a few notes; this one starts
    /// from the notes asked, and a pin holds the two equal over every state.
    ///
    /// A tag counts only where it belongs to the note's OWN wing, each read as surfaces
    /// read it (`effectiveWingSQL`): `applyTag(_:toBlock:)` takes any wing's tag, and
    /// saying one here would name its wing to a client that reaches nothing there
    /// (A-1169-11, `notes/plans/vx-1169-execution-plan.md`). Reach-blind; a retired or
    /// deleted tag is worn by nothing.
    ///
    /// P1: ∝ the notes asked, their applications and the blocks they place — each note
    /// a primary-key seek, then `idx_post_tag_post`, `idx_cblock_order` and
    /// `idx_block_tag_block` — never the library's applications.
    public static func tagsWorn(_ db: Database, byNotes noteIDs: [String]) throws -> [TagWearing] {
        guard !noteIDs.isEmpty else { return [] }
        return try Row.fetchAll(db, sql: tagsWornByNotesSQL, arguments: ["notes": try json(noteIDs)])
            .map { TagWearing(noteID: $0["note_id"], tagID: $0["tag_id"]) }
    }

    /// `:notes` is a JSON array of note ids. CROSS JOIN keeps the notes driving, as in
    /// `notesWearingTag`.
    static let tagsWornByNotesSQL = """
        SELECT worn.note_id, worn.tag_id FROM (
            SELECT c.id AS note_id, c.wing_id AS wing_id, pt.tag_id AS tag_id FROM json_each(:notes) j
            CROSS JOIN container c ON c.id = j.value AND c.deleted_at IS NULL AND c.kind = 'post'
            CROSS JOIN post_tag pt ON pt.post_id = c.id AND pt.deleted_at IS NULL
            UNION
            SELECT c.id, c.wing_id, bt.tag_id FROM json_each(:notes) j
            CROSS JOIN container c ON c.id = j.value AND c.deleted_at IS NULL AND c.kind = 'post'
            CROSS JOIN container_block cb ON cb.container_id = c.id AND cb.deleted_at IS NULL
            CROSS JOIN block_tag bt ON bt.block_id = cb.block_id AND bt.deleted_at IS NULL
            CROSS JOIN block b ON b.id = bt.block_id AND b.deleted_at IS NULL
        ) worn
        CROSS JOIN tag t ON t.id = worn.tag_id AND t.deleted_at IS NULL
        WHERE \(effectiveWingSQL("t.wing_id")) = \(effectiveWingSQL("worn.wing_id"))
        """

    /// A live tag's path and its wing as surfaces read it (a dangling pointer is Home's).
    public struct TagPlace: Equatable, Sendable {
        public let id: String
        public let path: String
        public let wingID: String
    }

    /// **Live tags by id, each with its path and its wing, by path then id.** Missing
    /// and deleted ids are absent. ∝ the ids named.
    public static func tagPlaces(_ db: Database, ids: [String]) throws -> [TagPlace] {
        guard !ids.isEmpty else { return [] }
        return try Row.fetchAll(db, sql: """
            SELECT t.id, t.path, \(effectiveWingSQL("t.wing_id")) AS wing FROM json_each(?) j
            CROSS JOIN tag t ON t.id = j.value AND t.deleted_at IS NULL
            ORDER BY t.path, t.id
            """, arguments: [try json(ids)])
            .map { TagPlace(id: $0["id"], path: $0["path"], wingID: $0["wing"]) }
    }

    private static func json(_ ids: [String]) throws -> String {
        String(decoding: try JSONEncoder().encode(ids), as: UTF8.self)
    }
}
