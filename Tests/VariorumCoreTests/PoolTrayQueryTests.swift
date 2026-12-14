import Foundation
import GRDB
import Testing
@testable import VariorumCore

@Suite("Pool, tray & unplaced queries (Phase 4, Step 4)")
struct PoolTrayQueryTests {
    // MARK: - Pool listing

    @Test func poolsListsLivePoolsOldestFirst() throws {
        // Phase 10 (additive): the shell's pool section finds THE pool.
        try withOperations { ops, db in
            let first = try ops.createPool(title: "inspiration")
            let second = try ops.createPool(title: "later")
            let dead = try ops.createPool(title: "gone")
            try ops.deleteContainer(dead.id)
            _ = try ops.createPost(title: "not a pool")
            let pools = try db.read { try Queries.pools($0) }
            #expect(pools.map(\.id) == [first.id, second.id])
        }
    }

    @Test func poolListingRendersScrapsWithTheirTags() throws {
        try withOperations { ops, db in
            let pool = try ops.createPool()
            let idea = try ops.newBlock(in: pool.id, text: "a loose idea")
            let plain = try ops.newBlock(in: pool.id, text: "an untagged scrap")
            let theme = try ops.createTag(name: "theme")
            let sub = try ops.createTag(parent: theme.id, name: "sub")
            try ops.applyTag(theme.id, toBlock: idea.block.id)
            try ops.applyTag(sub.id, toBlock: idea.block.id)

            let listing = try db.read { try Queries.poolListing($0, poolID: pool.id) }
            #expect(listing.map(\.block.blockID) == [idea.block.id, plain.block.id])
            #expect(listing[0].block.text == "a loose idea")
            #expect(listing[0].tagPaths == ["theme", "theme/sub"])
            #expect(listing[1].tagPaths.isEmpty)
        }
    }

    @Test func poolListingIgnoresTombstonedTagsAndApplications() throws {
        try withOperations { ops, db in
            let pool = try ops.createPool()
            let scrap = try ops.newBlock(in: pool.id, text: "scrap")
            let kept = try ops.createTag(name: "kept")
            let removed = try ops.createTag(name: "removed")
            let deadTag = try ops.createTag(name: "dead")
            try ops.applyTag(kept.id, toBlock: scrap.block.id)
            try ops.applyTag(removed.id, toBlock: scrap.block.id)
            try ops.applyTag(deadTag.id, toBlock: scrap.block.id)
            try ops.removeTag(removed.id, fromBlock: scrap.block.id)
            try ops.deleteTag(deadTag.id, removing: .empty)
            let listing = try db.read { try Queries.poolListing($0, poolID: pool.id) }
            #expect(listing[0].tagPaths == ["kept"])
        }
    }

    // MARK: - The per-post tray (owns the KnownIssues "tray semantics" entry)

    @Test func trayListsExactlyTheIndividuallyDeleted() throws {
        try withOperations { ops, db in
            let post = try ops.createPost()
            let otherPost = try ops.createPost()
            let deletedHere = try ops.newBlock(in: post.id, text: "deleted from post")
            let stillLive = try ops.newBlock(in: post.id, text: "alive")
            let deletedElsewhere = try ops.newBlock(in: otherPost.id, text: "other tray")
            try ops.deleteBlock(deletedHere.block.id)
            try ops.deleteBlock(deletedElsewhere.block.id)

            let tray = try db.read { try Queries.trayBlocks($0, postID: post.id, now: harnessNow) }
            #expect(tray.map(\.blockID) == [deletedHere.block.id])
            #expect(tray[0].text == "deleted from post")
            let otherTray = try db.read { try Queries.trayBlocks($0, postID: otherPost.id, now: harnessNow) }
            #expect(otherTray.map(\.blockID) == [deletedElsewhere.block.id])
            _ = stillLive
        }
    }

    @Test func releasedThenDeletedBlocksTrayInTheirLastHome() throws {
        // divide-W/merge release stamps last_container_id (Phase 3 review
        // fix) — a released block deleted later trays home.
        try withOperations { ops, db in
            let post = try ops.createPost()
            let first = try ops.newBlock(in: post.id, text: "First piece.")
            let second = try ops.newBlock(in: post.id, text: "Second piece.")
            let merged = try ops.merge(first.block.id, second.block.id)
            _ = merged
            // Both sources are now live-unplaced lineage; delete one.
            try ops.deleteBlock(first.block.id)
            let tray = try db.read { try Queries.trayBlocks($0, postID: post.id, now: harnessNow) }
            #expect(tray.map(\.blockID) == [first.block.id])
        }
    }

    @Test func containerCascadeVictimsAreNotTrayItems() throws {
        // A block whose stale last_container_id points at a post it once
        // trayed in, later taken down by THAT post's own deletion cascade:
        // restoreContainer's business, never the tray's.
        try withOperations { ops, db in
            let post = try ops.createPost()
            let block = try ops.newBlock(in: post.id, text: "cycles through")
            // Individually delete + restore: last_container_id now = post.
            try ops.deleteBlock(block.block.id)
            try ops.restoreBlock(block.block.id)
            // The whole post goes: the cascade tombstones the block with the
            // post's exact stamp.
            try ops.deleteContainer(post.id)
            let tray = try db.read { try Queries.trayBlocks($0, postID: post.id, now: harnessNow) }
            #expect(tray.isEmpty)
            // And restoreContainer brings it back — the tray stays empty.
            try ops.restoreContainer(post.id)
            let after = try db.read { try Queries.trayBlocks($0, postID: post.id, now: harnessNow) }
            #expect(after.isEmpty)
            let rendered = try db.read { try Queries.renderPost($0, containerID: post.id) }
            #expect(rendered.map(\.blockID) == [block.block.id])
        }
    }

    @Test func trayOrdersNewestDeletionFirst() throws {
        try withOperations { ops, db in
            let post = try ops.createPost()
            let older = try ops.newBlock(in: post.id, text: "older")
            let newer = try ops.newBlock(in: post.id, text: "newer")
            try ops.deleteBlock(older.block.id)
            try ops.deleteBlock(newer.block.id)
            let tray = try db.read { try Queries.trayBlocks($0, postID: post.id, now: harnessNow) }
            #expect(tray.map(\.blockID) == [newer.block.id, older.block.id])
        }
    }

    /// 13j ladder A round 1, finding A6: the tray listing is bounded IN SQL
    /// — a held observation passes `window + 1`, so its cost is the window,
    /// never the note's whole deletion history. Newest-first survives the
    /// limit (the LIMIT rides the same ORDER BY).
    @Test func trayBlocksHonoursItsLimit() throws {
        try withOperations { ops, db in
            let post = try ops.createPost()
            var ids: [String] = []
            for i in 0..<4 {
                let made = try ops.newBlock(in: post.id, text: "scrap \(i)")
                ids.append(made.block.id)
            }
            for id in ids { try ops.deleteBlock(id) }
            let bounded = try db.read { try Queries.trayBlocks($0, postID: post.id, now: harnessNow, limit: 2) }
            #expect(bounded.map(\.blockID) == [ids[3], ids[2]],
                    "the two newest deletions, and only those")
            let unbounded = try db.read { try Queries.trayBlocks($0, postID: post.id, now: harnessNow) }
            #expect(unbounded.count == 4, "nil limit keeps the one-shot callers whole")
        }
    }

    @Test func trayPreviewShowsOnlyWhatRestoreWouldRevive() throws {
        // restoreBlock revives children by exact-stamp match; a default
        // variant that died independently under a different stamp stays
        // dead, so it must not preview either (review finding).
        try withOperations { ops, db in
            let post = try ops.createPost()
            let block = try ops.newBlock(in: post.id, text: "cascade text")
            try ops.deleteBlock(block.block.id)
            let cascade = try db.read { try Queries.trayBlocks($0, postID: post.id, now: harnessNow) }
            #expect(cascade[0].text == "cascade text")  // same-stamp victim previews

            // Re-stamp the default variant as an independent deletion.
            try db.write { db in
                try db.execute(
                    sql: "UPDATE variant SET deleted_at = '2026-07-06T23:59:59.000Z' WHERE id = ?",
                    arguments: [block.variant.id])
            }
            let foreign = try db.read { try Queries.trayBlocks($0, postID: post.id, now: harnessNow) }
            #expect(foreign[0].blockID == block.block.id)
            #expect(foreign[0].text == nil)  // restore wouldn't bring it back
        }
    }

    // MARK: - Preserved originals + the tray's counts (13j J2)

    @Test func preservedOriginalsAreThisNotesReleasedBlocks() throws {
        // A divide-W preserves A whole and releases it; the release stamps
        // `last_container_id`, which is exactly what makes the per-note
        // read possible (the round-2 ruling's mechanism).
        try withOperations { ops, db in
            let post = try ops.createPost()
            let other = try ops.createPost()
            let fanned = try ops.newBlock(in: post.id, text: "Alpha one. Beta one.")
            let take2 = try ops.branchVariant(fanned.block.id, from: fanned.variant.id)
            try ops.autosave(take2.id, text: "Alpha two. Beta two.", charDelta: 0)
            let w = try ops.divideW(
                fanned.block.id, cuts: [fanned.variant.id: 10, take2.id: 10])

            // A releases from THIS note…
            let here = try db.read {
                try Queries.preservedOriginals($0, postID: post.id)
            }
            #expect(here.map(\.blockID) == [fanned.block.id])
            #expect(here[0].text == "Alpha one. Beta one.")
            #expect(here[0].releasedAt != nil, "the release stamp is the placement tombstone")
            // …and lands back after its LAST live successor (C), never at
            // the note's end by default.
            #expect(here[0].landAfterBlockID == w.second.block.id)

            // …and never appears in another note's tray.
            #expect(try db.read {
                try Queries.preservedOriginals($0, postID: other.id)
            }.isEmpty)
        }
    }

    @Test func aPlacedOrDeletedBlockIsNotAPreservedOriginal() throws {
        try withOperations { ops, db in
            let post = try ops.createPost()
            let live = try ops.newBlock(in: post.id, text: "still here")
            let deleted = try ops.newBlock(in: post.id, text: "gone")
            try ops.deleteBlock(deleted.block.id)
            let originals = try db.read {
                try Queries.preservedOriginals($0, postID: post.id)
            }
            #expect(originals.isEmpty, "placed blocks and tombstones are the OTHER two states")
            _ = live

            // And putting a released original back removes it from the
            // section — the placement is the whole condition.
            let fanned = try ops.newBlock(in: post.id, text: "Alpha one. Beta one.")
            let take2 = try ops.branchVariant(fanned.block.id, from: fanned.variant.id)
            try ops.autosave(take2.id, text: "Alpha two. Beta two.", charDelta: 0)
            _ = try ops.divideW(
                fanned.block.id, cuts: [fanned.variant.id: 10, take2.id: 10])
            #expect(try db.read {
                try Queries.preservedOriginals($0, postID: post.id)
            }.count == 1)
            _ = try ops.placeBlock(fanned.block.id, in: post.id, at: .end)
            #expect(try db.read {
                try Queries.preservedOriginals($0, postID: post.id)
            }.isEmpty)
        }
    }

    @Test func anOriginalWhoseSuccessorsAllDiedStillListsAndLandsAtTheEnd() throws {
        // Round 2's named case — the one thing the global listing served
        // uniquely, and the reason this read is note-scoped rather than a
        // walk from the successors.
        try withOperations { ops, db in
            let post = try ops.createPost()
            let fanned = try ops.newBlock(in: post.id, text: "Alpha one. Beta one.")
            let take2 = try ops.branchVariant(fanned.block.id, from: fanned.variant.id)
            try ops.autosave(take2.id, text: "Alpha two. Beta two.", charDelta: 0)
            let w = try ops.divideW(
                fanned.block.id, cuts: [fanned.variant.id: 10, take2.id: 10])
            try ops.deleteBlock(w.first.block.id)
            try ops.deleteBlock(w.second.block.id)

            let originals = try db.read {
                try Queries.preservedOriginals($0, postID: post.id)
            }
            #expect(originals.map(\.blockID) == [fanned.block.id])
            #expect(originals[0].landAfterBlockID == nil, "no live successor ⇒ the note's end")
        }
    }

    @Test func trayCountsSplitDeletedFromPreserved() throws {
        try withOperations { ops, db in
            let post = try ops.createPost()
            #expect(try db.read { try Queries.trayCounts($0, postID: post.id, now: harnessNow) }.isEmpty)

            let gone = try ops.newBlock(in: post.id, text: "gone")
            try ops.deleteBlock(gone.block.id)
            let fanned = try ops.newBlock(in: post.id, text: "Alpha one. Beta one.")
            let take2 = try ops.branchVariant(fanned.block.id, from: fanned.variant.id)
            try ops.autosave(take2.id, text: "Alpha two. Beta two.", charDelta: 0)
            _ = try ops.divideW(
                fanned.block.id, cuts: [fanned.variant.id: 10, take2.id: 10])

            let counts = try db.read { try Queries.trayCounts($0, postID: post.id, now: harnessNow) }
            #expect(counts.deleted == 1)
            #expect(counts.preservedOriginals == 1)
            #expect(!counts.isEmpty)
            // The two counts agree with the two listings they describe.
            #expect(try db.read { try Queries.trayBlocks($0, postID: post.id, now: harnessNow) }.count
                == counts.deleted)
            #expect(try db.read { try Queries.preservedOriginals($0, postID: post.id) }.count
                == counts.preservedOriginals)
        }
    }

    @Test func trayCountsExcludeContainerCascadeVictimsLikeTheListingDoes() throws {
        // The badge must not light up on a note that was deleted whole —
        // those blocks belong to `restoreContainer`, not the tray (the
        // Phase-4 tray-semantics rule, held by the count query too).
        try withOperations { ops, db in
            let post = try ops.createPost()
            _ = try ops.newBlock(in: post.id, text: "with the note")
            try ops.deleteContainer(post.id)
            let counts = try db.read { try Queries.trayCounts($0, postID: post.id, now: harnessNow) }
            #expect(counts.deleted == 0)
            #expect(counts.isEmpty)
        }
    }

    // MARK: - Unplaced blocks (the safety net)

    @Test func unplacedPopulatesAfterDivideWAndMerge() throws {
        try withOperations { ops, db in
            let post = try ops.createPost()
            let fanned = try ops.newBlock(in: post.id, text: "Alpha one. Beta one.")
            let take2 = try ops.branchVariant(fanned.block.id, from: fanned.variant.id)
            try ops.autosave(take2.id, text: "Alpha two. Beta two.", charDelta: 0)
            _ = try ops.divideW(
                fanned.block.id,
                cuts: [fanned.variant.id: 10, take2.id: 10])
            // A is preserved whole, released live-unplaced.
            let afterW = try db.read { try Queries.unplacedBlocks($0) }
            #expect(afterW.map(\.blockID) == [fanned.block.id])
            #expect(afterW[0].text == "Alpha one. Beta one.")

            // Merge releases both sources.
            let other = try ops.createPost()
            let b = try ops.newBlock(in: other.id, text: "Left half.")
            let c = try ops.newBlock(in: other.id, text: "Right half.")
            _ = try ops.merge(b.block.id, c.block.id)
            let afterMerge = try db.read { try Queries.unplacedBlocks($0) }
            #expect(Set(afterMerge.map(\.blockID)) == [fanned.block.id, b.block.id, c.block.id])

            // placeBlock (W-reversibility) removes it from the population.
            try ops.placeBlock(fanned.block.id, in: post.id, at: .end)
            let afterRestore = try db.read { try Queries.unplacedBlocks($0) }
            #expect(Set(afterRestore.map(\.blockID)) == [b.block.id, c.block.id])
        }
    }

    @Test func unplacedIgnoresPlacedAndDeletedBlocks() throws {
        try withOperations { ops, db in
            let post = try ops.createPost()
            let placed = try ops.newBlock(in: post.id, text: "placed")
            let deleted = try ops.newBlock(in: post.id, text: "deleted")
            try ops.deleteBlock(deleted.block.id)  // tombstoned ≠ unplaced
            let unplaced = try db.read { try Queries.unplacedBlocks($0) }
            #expect(unplaced.isEmpty)
            _ = placed
        }
    }
}
