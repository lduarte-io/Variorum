import Dependencies
import Foundation
import GRDB

// The import half of a working copy (`Domain/VariorumFile.swift`): a file's
// note lands as a note of this library's own, with its structure whole. It has
// `importDocument`'s shape: one transaction, one undo entry, tags adopted or
// minted by path through the one application road, a touch and no churn.
//
// Every row but an adopted tag is fresh, and no note here is read or changed, so
// the same file imported twice makes two notes that share nothing. The dates that are
// part of the writing (a commit's, a comment's, a Lens's) are the file's; every
// other date is the import's.
extension Operations {
    /// What importing one working copy minted.
    public struct WorkingCopyImport: Equatable, Sendable {
        public let post: Container
        /// In note order.
        public let blockIDs: [String]
        public let lensIDs: [String]
        /// The note's own tags, adopted or minted, in the file's order.
        public let tagIDs: [String]
        public let tagPaths: [String]
    }

    /// A working copy's note → one bookless note in `wingId`. The value is
    /// checked again before anything is written (`VariorumFile.Note.validate`),
    /// so a caller that built it by hand is refused as a bad file is.
    ///
    /// A sealed note lands sealed and a locked take lands locked (PROVISIONAL
    /// P-24-1), through the seal's and the lock's own bodies: words that arrive
    /// with no commit of their own are insured by one quiet savepoint, as any
    /// seal or lock insures them (AppSpec §9).
    @discardableResult
    public func importWorkingCopy(_ note: VariorumFile.Note, wingId: String = "") throws -> WorkingCopyImport {
        try note.validate()
        let result = try database.write { db in
            try requireLiveWing(db, wingId)
            return try mintWorkingCopy(db, note, wingId: wingId, now: date.now)
        }
        registerMintedContainerEntry(label: Self.importUndoLabel, result.post.id)
        return result
    }

    private func mintWorkingCopy(
        _ db: Database, _ note: VariorumFile.Note, wingId: String, now: Date
    ) throws -> WorkingCopyImport {
        var post = try insertPost(
            db, title: VariorumFile.name(note.title), profile: note.profile, entryDate: note.entryDate,
            wingId: wingId)

        var tags = TagAdoption(wing: wingId)
        /// File ids → the rows they became.
        var blockIDs: [String: String] = [:]
        var takeIDs: [String: String] = [:]
        var renderedLength = 0
        var position: String?
        for block in note.blocks {
            let slot = FractionalIndex.between(position, nil)
            position = slot
            let minted = try mintFileBlock(db, block, tags: &tags, now: now)
            blockIDs[block.id] = minted.blockID
            takeIDs.merge(minted.takeIDs) { _, new in new }
            try ContainerBlock(
                id: newID(), containerId: post.id, blockId: minted.blockID, position: slot,
                chosenVariantId: block.chosenTake.flatMap { minted.takeIDs[$0] }, createdAt: now, updatedAt: now
            ).insert(db)
            renderedLength += StoredText.stripped(block.shownTake?.text ?? "").count
        }

        let lensIDs = idsInOrder(of: note.lenses.map(\.made))
        for (id, lens) in zip(lensIDs, note.lenses) {
            try Lens(
                id: id, ownerId: currentOwnerID(), containerId: post.id, name: StoredText.stripped(lens.name),
                createdAt: lens.made, updatedAt: now
            ).insert(db)
            for (block, take) in lens.picks.sorted(by: { $0.key < $1.key }) {
                guard let blockID = blockIDs[block], let takeID = takeIDs[take] else { continue }
                try LensChoice(
                    id: newID(), lensId: id, blockId: blockID, variantId: takeID, createdAt: now, updatedAt: now
                ).insert(db)
            }
        }

        post.segmentationDefault = note.segmentation
        post.wordTarget = note.wordTarget
        post.floatingNotes = VariorumFile.name(note.floatingNotes)
        // Touch, never churn; the note starts clean, its baseline what it reads.
        post.lastTouchedAt = now
        post.baselineLength = renderedLength
        post.updatedAt = now
        try post.update(db)
        if note.sealed {
            try sealPost(db, id: post.id, now: now)
            post = try livePost(db, post.id)
        }

        // Last, so a living book hears a whole note.
        let worn = try applyDocumentTags(db, note.tagPaths, to: post.id, wingId: wingId, now: now)
        return WorkingCopyImport(
            post: post, blockIDs: note.blocks.compactMap { blockIDs[$0.id] }, lensIDs: lensIDs,
            tagIDs: worn.map(\.id), tagPaths: worn.map(\.path))
    }

    /// One block with its takes, commits, comments and tags. It is not placed:
    /// the caller owns where it stands.
    private func mintFileBlock(
        _ db: Database, _ block: VariorumFile.Block, tags: inout TagAdoption, now: Date
    ) throws -> (blockID: String, takeIDs: [String: String]) {
        var row = Block(
            id: newID(), ownerId: currentOwnerID(), name: VariorumFile.name(block.name),
            presentation: try block.callout?.encodedJSON(), createdAt: now, updatedAt: now)
        try row.insert(db)

        // The one fan-copy machine takes the file's ids as the source's: fresh
        // ids, statuses and labels kept, a parent anywhere in the fan.
        var fanPosition: String?
        let fan = block.takes.map { take in
            let slot = FractionalIndex.between(fanPosition, nil)
            fanPosition = slot
            return Variant(
                id: take.id, blockId: row.id, parentVariantId: take.parent,
                workingText: StoredText.stripped(take.text), status: take.archived ? .archived : .active,
                label: VariorumFile.name(take.label), fanPosition: slot, createdAt: now, updatedAt: now)
        }
        let (variants, takeIDs) = try copyFan(db, takes: fan, toBlock: row.id, now: now)
        for (variant, take) in zip(variants, block.takes) {
            for (id, commit) in zip(idsInOrder(of: take.commits.map(\.made)), take.commits) {
                try CommitPoint(
                    id: id, variantId: variant.id, text: StoredText.stripped(commit.text), kind: commit.kind,
                    message: VariorumFile.name(commit.name), createdAt: commit.made
                ).insert(db)
            }
            if take.locked { _ = try setVariantLockRows(db, variant.id, locked: true) }
        }
        row.defaultVariantId = takeIDs[block.defaultTake]
        try row.update(db)

        for (id, comment) in zip(idsInOrder(of: block.comments.map(\.written)), block.comments) {
            try BlockComment(
                id: id, ownerId: currentOwnerID(), blockId: row.id, text: StoredText.stripped(comment.text),
                createdAt: comment.written, updatedAt: comment.edited ?? comment.written
            ).insert(db)
        }
        for path in block.tagPaths {
            guard let tag = try adoptPath(db, TagPath.segments(path).joined(separator: "/"), &tags),
                  try liveApplication(
                    db, table: "block_tag", tagID: tag.id, targetColumn: "block_id", targetID: row.id) == nil
            else { continue }
            try BlockTag(id: newID(), tagId: tag.id, blockId: row.id, createdAt: now).insert(db)
        }
        return (row.id, takeIDs)
    }

    /// Fresh ids for rows the store reads back by `(created_at, id)`: among
    /// rows of one date the ids ascend, so rows given in order read in order
    /// even when they were written in the same millisecond.
    private func idsInOrder(of dates: [Date]) -> [String] {
        var ids = dates.map { _ in newID() }
        let sameDate = Dictionary(grouping: dates.indices) { DateFormatter.variorumISO8601.string(from: dates[$0]) }
        for places in sameDate.values where places.count > 1 {
            for (place, id) in zip(places, places.map { ids[$0] }.sorted()) { ids[place] = id }
        }
        return ids
    }
}
