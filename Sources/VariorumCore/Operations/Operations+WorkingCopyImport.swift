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
// part of the writing (a commit's, a comment's, a Lens's, a link's, the day a
// block left the note, the day a Version was saved) are the file's; every other
// date is the import's.
extension Operations {
    /// What importing one working copy minted.
    public struct WorkingCopyImport: Equatable, Sendable {
        public let post: Container
        /// What the note reads, in note order.
        public let blockIDs: [String]
        /// In the file's order.
        public let archivedBlockIDs: [String]
        public let leftBehindBlockIDs: [String]
        public let lensIDs: [String]
        public let versionIDs: [String]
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
        let (result, blockIDs) = try database.write { db in
            try requireLiveWing(db, wingId)
            return try mintWorkingCopy(db, note, wingId: wingId, now: date.now)
        }
        registerWorkingCopyEntry(WorkingCopyMint(
            postID: result.post.id, versionIDs: result.versionIDs, blockIDs: blockIDs))
        return result
    }

    private func mintWorkingCopy(
        _ db: Database, _ note: VariorumFile.Note, wingId: String, now: Date
    ) throws -> (WorkingCopyImport, everyBlock: [String]) {
        var post = try insertPost(
            db, title: VariorumFile.name(note.title), profile: note.profile, entryDate: note.entryDate,
            wingId: wingId)

        var landing = Landing(tags: TagAdoption(wing: wingId), now: now)
        let formers = zip(idsInOrder(of: note.archivedBlocks.map(\.left)), note.archivedBlocks)
            .map { Former(id: $0, former: $1, archived: true) }
            + zip(idsInOrder(of: note.leftBehindBlocks.map(\.left)), note.leftBehindBlocks)
            .map { Former(id: $0, former: $1, archived: false) }
        let renderedLength = try landBlocks(db, note.blocks, leaving: formers, in: post.id, &landing)
        let versionIDs = idsInOrder(of: note.versions.map(\.saved))
        for (id, version) in zip(versionIDs, note.versions) {
            try landVersion(db, version, id: id, wingId: wingId, &landing)
        }

        let lensIDs = idsInOrder(of: note.lenses.map(\.made))
        for (id, lens) in zip(lensIDs, note.lenses) {
            try Lens(
                id: id, ownerId: currentOwnerID(), containerId: post.id, name: StoredText.stripped(lens.name),
                createdAt: lens.made, updatedAt: now
            ).insert(db)
            for (block, take) in lens.picks.sorted(by: { $0.key < $1.key }) {
                guard let blockID = landing.blocks[block], let takeID = landing.takes[take] else { continue }
                try LensChoice(
                    id: newID(), lensId: id, blockId: blockID, variantId: takeID, createdAt: now, updatedAt: now
                ).insert(db)
            }
        }

        try insertReferences(db, note.references, on: post.id, now: now)
        try insertLinks(db, note.lineage, landing)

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
        func landed(_ blocks: [VariorumFile.Block]) -> [String] { blocks.compactMap { landing.blocks[$0.id] } }
        let result = WorkingCopyImport(
            post: post, blockIDs: landed(note.blocks), archivedBlockIDs: landed(note.archivedBlocks.map(\.block)),
            leftBehindBlockIDs: landed(note.leftBehindBlocks.map(\.block)), lensIDs: lensIDs,
            versionIDs: versionIDs, tagIDs: worn.map(\.id), tagPaths: worn.map(\.path))
        return (result, landing.blocks.values.sorted())
    }

    /// What one import has minted so far: file ids → the rows they became.
    private struct Landing {
        var tags: TagAdoption
        let now: Date
        var blocks: [String: String] = [:]
        var takes: [String: String] = [:]
    }

    /// A block that has left the note, under the id it lands with.
    private struct Former {
        let id: String
        let former: VariorumFile.FormerBlock
        let archived: Bool
    }

    /// The blocks of a note or a Version, in order, and among them the ones
    /// that left it. Returns the length of what it reads.
    private func landBlocks(
        _ db: Database, _ blocks: [VariorumFile.Block], leaving formers: [Former] = [], in containerID: String,
        _ landing: inout Landing
    ) throws -> Int {
        // One run of positions for both, so Put back lands an archived block
        // where it stood.
        let formersByPlace = Dictionary(grouping: formers, by: \.former.place)
        var position: String?
        func nextPosition() -> String {
            let slot = FractionalIndex.between(position, nil)
            position = slot
            return slot
        }
        var renderedLength = 0
        for place in 0...blocks.count {
            for leaver in formersByPlace[place] ?? [] {
                let block = leaver.former.block, left = leaver.former.left
                try mintFileBlock(
                    db, block, id: leaver.id, &landing,
                    leaving: (note: containerID, archived: leaver.archived ? left : nil))
                // The slot released when the block left. Its stamp is what Put
                // back finds it by (`unarchiveBlock`) and the day the note's
                // tray shows; the row itself is what says the block was this
                // note's (`Queries.versionHistoryPredicate`).
                try insertSlot(db, block, in: containerID, at: nextPosition(), landing, left: left)
            }
            guard place < blocks.count else { continue }
            try mintFileBlock(db, blocks[place], id: newID(), &landing)
            try insertSlot(db, blocks[place], in: containerID, at: nextPosition(), landing)
            renderedLength += StoredText.stripped(blocks[place].shownTake?.text ?? "").count
        }
        return renderedLength
    }

    /// A saved Version, as `mintNoteVersion` leaves one: archived the instant
    /// it was made, which is how the store tells a Version from a note that
    /// was set aside, and sealed on that same instant. The instant is the one
    /// it was saved at. It carries no day, so it claims none in the Journal.
    private func landVersion(
        _ db: Database, _ version: VariorumFile.Version, id: String, wingId: String, _ landing: inout Landing
    ) throws {
        var row = Container(
            id: id, ownerId: currentOwnerID(), kind: .post, title: VariorumFile.name(version.title),
            profile: version.profile, floatingNotes: VariorumFile.name(version.floatingNotes),
            segmentationDefault: version.segmentation, lastTouchedAt: version.saved, wingId: wingId,
            createdAt: version.saved, updatedAt: version.saved, archivedAt: version.saved)
        try row.insert(db)
        row.baselineLength = try landBlocks(db, version.blocks, in: id, &landing)
        try row.update(db)
        try sealPost(db, id: id, now: version.saved)
    }

    /// One block with its takes, commits, comments and tags. It is not placed:
    /// the caller owns where it stands. `leaving` is for a block that has left
    /// `note`: the note stays its home, which is what lists it in that note's
    /// tray, and `archived` is the day it was set aside, if it was.
    private func mintFileBlock(
        _ db: Database, _ block: VariorumFile.Block, id: String, _ landing: inout Landing,
        leaving: (note: String, archived: Date?)? = nil
    ) throws {
        let now = landing.now
        var row = Block(
            id: id, ownerId: currentOwnerID(), lastContainerId: leaving?.note, name: VariorumFile.name(block.name),
            presentation: try block.callout?.encodedJSON(), createdAt: now, updatedAt: now,
            archivedAt: leaving?.archived)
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
            guard let tag = try adoptPath(db, TagPath.segments(path).joined(separator: "/"), &landing.tags),
                  try liveApplication(
                    db, table: "block_tag", tagID: tag.id, targetColumn: "block_id", targetID: row.id) == nil
            else { continue }
            try BlockTag(id: newID(), tagId: tag.id, blockId: row.id, createdAt: now).insert(db)
        }
        landing.blocks[block.id] = row.id
        landing.takes.merge(takeIDs) { _, new in new }
    }

    /// A landed block's slot, with the take it shows there. `left` makes it the
    /// released slot of a block that is out of the note.
    private func insertSlot(
        _ db: Database, _ block: VariorumFile.Block, in containerID: String, at position: String,
        _ landing: Landing, left: Date? = nil
    ) throws {
        guard let blockID = landing.blocks[block.id] else { return }
        try ContainerBlock(
            id: newID(), containerId: containerID, blockId: blockID, position: position,
            chosenVariantId: block.chosenTake.flatMap { landing.takes[$0] },
            createdAt: landing.now, updatedAt: landing.now, deletedAt: left
        ).insert(db)
    }

    private func insertReferences(
        _ db: Database, _ references: [VariorumFile.Reference], on postID: String, now: Date
    ) throws {
        var position: String?
        for reference in references {
            let slot = FractionalIndex.between(position, nil)
            position = slot
            try Reference(
                id: newID(), ownerId: currentOwnerID(), containerId: postID, kind: .url,
                name: VariorumFile.name(reference.name), url: VariorumFile.address(reference.address),
                position: slot, createdAt: now, updatedAt: now
            ).insert(db)
        }
    }

    /// The links between landed blocks, each with its own date. An undirected
    /// one is stored by its smaller id, as every device stores it (AppSpec §7).
    private func insertLinks(_ db: Database, _ links: [VariorumFile.Link], _ landing: Landing) throws {
        for link in links {
            guard let block = landing.blocks[link.block], let from = landing.blocks[link.from] else { continue }
            let act = VariorumFile.name(link.act)
            switch link.kind {
            case .derived:
                try Edge(
                    id: newID(), sourceBlockId: block, targetBlockId: from, type: .derivedFrom, originOp: act,
                    createdAt: link.made
                ).insert(db)
            case .version:
                try Edge(
                    id: newID(), sourceBlockId: min(block, from), targetBlockId: max(block, from),
                    type: .versionOf, originOp: act, createdAt: link.made
                ).insert(db)
            }
        }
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
