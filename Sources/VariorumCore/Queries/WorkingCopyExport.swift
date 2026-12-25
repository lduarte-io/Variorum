import Foundation
import GRDB

// A note as a value, for a working copy's file (`Domain/VariorumFile.swift`)
// and for publishing (`Domain/Publishing.swift`). Reads only: no export path
// writes a row. It asks the app's own reads for the fan, the commits, the
// comments, the tags, the Lenses, the tray's kept blocks, the saved Versions and
// the references, so the value holds what the note shows and nothing deleted.
// Cost ∝ the note with its own history.
extension Queries {
    /// **A note as the value a working copy holds**, with the writer's two
    /// choices about what else goes along. Nil when `postID` names no live note.
    ///
    /// File ids are numbered over what is in the file, after `contents` has
    /// left things out, so nothing in the numbering says that something was.
    public static func workingCopy(
        _ db: Database, postID: String, contents: VariorumFile.Contents = .everything
    ) throws -> VariorumFile.Note? {
        guard let post = try liveNote(db, postID) else { return nil }
        var reader = WorkingCopyReader(db: db, contents: contents, givesEveryBlockALiveTake: true)
        return try reader.note(post)
    }

    /// **A note as publishing is given it.** Nil when `postID` names no live
    /// note.
    ///
    /// Everything is in it, comments and history too, for the list of what is
    /// left out counts them. It is `workingCopy` with everything in it, save
    /// that every take keeps the archive status the library stores. A working
    /// copy gives a block whose every take is archived a live one, since the
    /// library that opens the file needs it. Publishing offers every live take,
    /// so a take made live on the way would be offered, ticked and sent.
    ///
    /// Such a block is here with its takes as they are, for publishing to name.
    /// So the value is not a working copy: where it holds one, the working
    /// copy's own check refuses it (`blockWithoutActiveTake`) and
    /// `VariorumFile.data(for:)` writes nothing.
    public static func noteForPublishing(_ db: Database, postID: String) throws -> VariorumFile.Note? {
        try noteAndKeyForPublishing(db, postID: postID)?.note
    }

    /// The read the publish sheet calls: `noteForPublishing`'s note with its
    /// key, which library take and which library Lens each of its ids is. One
    /// read makes both, so the key fits this value and no other: the ids are
    /// numbered again at the next read.
    public static func noteAndKeyForPublishing(
        _ db: Database, postID: String
    ) throws -> (note: VariorumFile.Note, key: Publishing.Key)? {
        guard let post = try liveNote(db, postID) else { return nil }
        var reader = WorkingCopyReader(db: db, contents: .everything, givesEveryBlockALiveTake: false)
        let note = try reader.note(post)
        return (note, reader.key)
    }

    private static func liveNote(_ db: Database, _ postID: String) throws -> Container? {
        guard let post = try Container.fetchOne(db, key: postID), post.deletedAt == nil, post.kind == .post
        else { return nil }
        return post
    }
}

/// One read: what is in the value so far, under the ids the file gives it.
private struct WorkingCopyReader {
    let db: Database
    let contents: VariorumFile.Contents
    /// Whether a block whose every take is archived is given a live one. A file
    /// needs it; publishing must never see it.
    let givesEveryBlockALiveTake: Bool
    /// `b1`, `b2`, `t1` …: one count per kind of thing, in document order.
    private var counts: [String: Int] = [:]
    /// Library block id → its file id, and its takes' library ids → theirs.
    private var written: [String: (id: String, takes: [String: String])] = [:]
    /// The same the other way round: the library's take and Lens under each file id.
    private(set) var key = Publishing.Key()

    init(db: Database, contents: VariorumFile.Contents, givesEveryBlockALiveTake: Bool) {
        self.db = db
        self.contents = contents
        self.givesEveryBlockALiveTake = givesEveryBlockALiveTake
    }

    private mutating func nextID(_ prefix: String) -> String {
        counts[prefix, default: 0] += 1
        return prefix + String(counts[prefix, default: 0])
    }

    // MARK: - The note

    mutating func note(_ post: Container) throws -> VariorumFile.Note {
        // A stored date no day answers to is no date, as every day reader has it.
        let storedDate = post.entryDate.flatMap { JournalDay.isValid($0) ? $0 : nil }
        let (blocks, slots) = try placedBlocks(of: post.id)
        var note = VariorumFile.Note(
            title: VariorumFile.name(post.title),
            tagPaths: distinctPaths(try Queries.postTags(db, postID: post.id)),
            entryDate: DuplicateDay.entryDate(
                title: post.title, entryDate: storedDate, profile: post.profile, createdAt: post.createdAt),
            profile: post.profile,
            segmentation: post.segmentationDefault,
            wordTarget: post.wordTarget.flatMap { $0 > 0 ? $0 : nil },
            sealed: post.locked,
            floatingNotes: contents.comments ? VariorumFile.name(post.floatingNotes) : nil,
            blocks: blocks,
            references: try references(of: post.id))
        if contents.history {
            note.archivedBlocks = try formerBlocks(try archived(from: post.id), of: post.id, among: slots)
            note.leftBehindBlocks = try formerBlocks(try leftBehind(by: post.id), of: post.id, among: slots)
        }
        note.lenses = try lenses(of: post.id)
        if contents.history {
            try addVersions(of: post.id, to: &note)
            note.lineage = try lineage(of: note)
        }
        return note
    }

    /// The blocks a note or a Version reads, in order, and the slot of each.
    private mutating func placedBlocks(
        of containerID: String
    ) throws -> (blocks: [VariorumFile.Block], slots: [(position: String, id: String)]) {
        var blocks: [VariorumFile.Block] = []
        var slots: [(position: String, id: String)] = []
        for placement in try ContainerBlock
            .filter(Column("container_id") == containerID && Column("deleted_at") == nil)
            .order(Column("position"), Column("id"))
            .fetchAll(db) {
            guard let block = try block(placement.blockId, chosen: placement.chosenVariantId) else { continue }
            blocks.append(block)
            slots.append((placement.position, placement.id))
        }
        return (blocks, slots)
    }

    /// One block with everything it carries. Nil for a block that is gone, and
    /// for one with no take at all: that slot is a gap (SyncSpec §5), which
    /// shows nothing and writes nothing.
    private mutating func block(_ blockID: String, chosen: String?) throws -> VariorumFile.Block? {
        guard let block = try Block.fetchOne(db, key: blockID), block.deletedAt == nil else { return nil }
        let takes = travellingTakes(try Queries.blockFan(db, blockID: block.id), default: block.defaultVariantId)
        let living = takes.filter { $0.status == .active }
        // `standIn` is the default when the stored one is not in the file: a
        // live take, or the first of a block that has none.
        guard let standIn = living.first(where: { $0.id == chosen }) ?? living.first ?? takes.first else { return nil }

        let id = nextID("b")
        let takeIDs = Dictionary(uniqueKeysWithValues: takes.map { ($0.id, nextID("t")) })
        func fileID(_ takeID: String?) -> String? { takeID.flatMap { takeIDs[$0] } }
        written[block.id] = (id, takeIDs)
        for (take, fileID) in takeIDs { key.takes[fileID] = take }
        return VariorumFile.Block(
            id: id, name: VariorumFile.name(block.name), callout: VariorumFile.frame(block.blockPresentation),
            tagPaths: distinctPaths(try Queries.blockTags(db, blockID: block.id)),
            chosenTake: fileID(chosen),
            defaultTake: fileID(block.defaultVariantId) ?? takeIDs[standIn.id]!,
            takes: try takes.map { take in
                VariorumFile.Take(
                    id: takeIDs[take.id]!, text: take.workingText, label: VariorumFile.name(take.label),
                    locked: take.locked, archived: take.status == .archived,
                    parent: fileID(take.parentVariantId),
                    commits: contents.history ? try commits(of: take.id) : [])
            },
            comments: contents.comments ? try comments(on: block.id) : [])
    }

    /// The takes of a block that go in the file, in fan order.
    private func travellingTakes(_ fan: [Variant], default defaultID: String?) -> [Variant] {
        if !givesEveryBlockALiveTake || fan.contains(where: { $0.status == .active }) {
            return contents.history ? fan : fan.filter { $0.status == .active }
        }
        // Every take archived is a state sync repairs (SyncSpec §7). The take
        // the block shows goes as a live one, as the repair would have it, so
        // the words the note reads are never the part left behind.
        guard let shown = fan.first(where: { $0.id == defaultID }) ?? fan.first else { return [] }
        return (contents.history ? fan : [shown]).map { take in
            var take = take
            if take.id == shown.id { take.status = .active }
            return take
        }
    }

    private mutating func commits(of takeID: String) throws -> [VariorumFile.Commit] {
        try Queries.commitHistory(db, variantID: takeID).reversed().map {
            VariorumFile.Commit(
                id: nextID("c"), text: $0.text, kind: $0.kind, name: VariorumFile.name($0.message),
                made: $0.createdAt)
        }
    }

    private mutating func comments(on blockID: String) throws -> [VariorumFile.Comment] {
        try Queries.blockComments(db, blockID: blockID).map {
            VariorumFile.Comment(
                id: nextID("m"), text: $0.text, written: $0.createdAt,
                edited: $0.updatedAt == $0.createdAt ? nil : $0.updatedAt)
        }
    }

    /// The tags' paths, each once, in the order given (by path).
    private func distinctPaths(_ tags: [Tag]) -> [String] {
        var seen: Set<String> = []
        return tags.map(\.path).filter { seen.insert($0).inserted }
    }

    private func references(of postID: String) throws -> [VariorumFile.Reference] {
        try Queries.references(db, containerID: postID).compactMap { reference in
            guard reference.kind == .url, let address = VariorumFile.address(reference.url) else { return nil }
            return VariorumFile.Reference(name: VariorumFile.name(reference.name), address: address)
        }
    }

    private mutating func lenses(of postID: String) throws -> [VariorumFile.Lens] {
        try Queries.lenses(db, post: postID).map { lens in
            // Picks as stored: an archived take's, and those on a block that
            // has left the note, which read again once it is put back. A pick
            // of a take or a block that is not in the file reads as no pick.
            var picks: [String: String] = [:]
            for (blockID, takeID) in try Queries.lensChoices(db, lens: lens.id) {
                guard let block = written[blockID], let take = block.takes[takeID] else { continue }
                picks[block.id] = take
            }
            let id = nextID("l")
            key.lenses[id] = lens.id
            return VariorumFile.Lens(id: id, name: lens.name, made: lens.createdAt, picks: picks)
        }
    }

    // MARK: - What has left the note

    /// The blocks set aside from this note, with when.
    private func archived(from postID: String) throws -> [(blockID: String, left: String?)] {
        try Queries.archivedBlocks(db, postID: postID).map { ($0.blockID, $0.deletedAt) }
    }

    /// The blocks a merge or a divide released from this note, as its tray
    /// keeps them, with when.
    ///
    /// One whose every descendant is deleted is not among them. The tray moves
    /// it to what is leaving, on its family's clock, so to the writer it went
    /// with the block she deleted, and nothing deleted is in a file. The
    /// answer is the same at any hour, so which `now` is asked does not matter.
    private func leftBehind(by postID: String) throws -> [(blockID: String, left: String?)] {
        let leaving = try Queries.originFamilyClocks(db, postID: postID, now: Date(timeIntervalSince1970: 0))
        return try Queries.preservedOriginals(db, postID: postID)
            .filter { leaving[$0.blockID] == nil }
            .map { ($0.blockID, $0.releasedAt) }
    }

    /// Blocks that have left the note, in the order they stood. The row that
    /// says where is the placement released at the moment the block left; Put
    /// back revives that same row (`unarchiveBlock`). A block with none (it was
    /// set aside when it had already left) stands at the end, where Put back
    /// lands it.
    private mutating func formerBlocks(
        _ blocks: [(blockID: String, left: String?)], of postID: String,
        among slots: [(position: String, id: String)]
    ) throws -> [VariorumFile.FormerBlock] {
        let released = try blocks.map { block in
            (block.blockID, left: block.left, row: try ContainerBlock.fetchOne(
                db,
                sql: """
                    SELECT * FROM container_block
                    WHERE block_id = ? AND container_id = ? AND deleted_at = ?
                    ORDER BY id LIMIT 1
                    """,
                arguments: [block.blockID, postID, block.left]))
        }.sorted { one, other in
            switch (one.row, other.row) {
            case (let one?, let other?): (one.position, one.id) < (other.position, other.id)
            case (nil, nil): (one.left ?? "", one.0) < (other.left ?? "", other.0)
            case (let row, nil): row != nil
            case (nil, _): false
            }
        }
        var formers: [VariorumFile.FormerBlock] = []
        for (blockID, left, row) in released {
            guard let block = try block(blockID, chosen: row?.chosenVariantId) else { continue }
            formers.append(VariorumFile.FormerBlock(
                block: block, left: try leftDate(left, of: blockID),
                place: row.map { row in slots.count { $0 < (row.position, row.id) } } ?? slots.count))
        }
        return formers
    }

    /// The stamp as a date. A released block with no released row in this note
    /// is on record as leaving when its row last changed.
    private func leftDate(_ stamp: String?, of blockID: String) throws -> Date {
        if let stamp, let date = DateFormatter.variorumISO8601.date(from: stamp) { return date }
        return try Block.fetchOne(db, key: blockID)?.updatedAt ?? Date(timeIntervalSince1970: 0)
    }

    // MARK: - The Versions and the links

    /// The note's saved Versions, oldest first, each with the blocks it holds.
    ///
    /// A Version hangs on a block of its note (I8). When the note has none left
    /// it gains the block a note's first Return would make, as marking a blank
    /// note as a version does (`markPostsAsVersions`).
    private mutating func addVersions(of postID: String, to note: inout VariorumFile.Note) throws {
        let saved = try Queries.noteVersionStamps(db, of: postID).reversed()
        if !saved.isEmpty, note.ownBlocks.isEmpty {
            let take = VariorumFile.Take(id: nextID("t"), text: "")
            note.blocks = [VariorumFile.Block(
                id: nextID("b"), chosenTake: take.id, defaultTake: take.id, takes: [take])]
        }
        for stamp in saved {
            // Its date is the row's own, read as every date in the file is: a
            // date the listing hands over can differ within the millisecond,
            // and links are put in order by theirs.
            guard let version = try Container.fetchOne(db, key: stamp.postID) else { continue }
            let blocks = try placedBlocks(of: version.id).blocks
            guard !blocks.isEmpty else { continue }
            note.versions.append(VariorumFile.Version(
                id: nextID("v"), saved: version.createdAt, title: VariorumFile.name(version.title),
                profile: version.profile, segmentation: version.segmentationDefault,
                floatingNotes: contents.comments ? VariorumFile.name(version.floatingNotes) : nil,
                blocks: blocks))
        }
    }

    /// Every live link between two blocks in the file, by date and then by
    /// where its ends stand in the file, so the order says nothing of the
    /// library's ids.
    private func lineage(of note: VariorumFile.Note) throws -> [VariorumFile.Link] {
        let blocks = note.ownBlocks.map(\.id) + note.versions.flatMap { $0.blocks.map(\.id) }
        let order = Dictionary(uniqueKeysWithValues: blocks.enumerated().map { ($1, $0) })
        var links: [VariorumFile.Link] = []
        for blockID in written.keys {
            for edge in try Edge
                .filter(Column("source_block_id") == blockID && Column("deleted_at") == nil)
                .fetchAll(db) {
                guard var block = written[edge.sourceBlockId]?.id, var from = written[edge.targetBlockId]?.id,
                      block != from
                else { continue }
                // The store keeps an undirected link by its smaller id.
                if edge.type == .versionOf, order[block]! < order[from]! { swap(&block, &from) }
                links.append(VariorumFile.Link(
                    block: block, from: from, kind: edge.type == .versionOf ? .version : .derived,
                    act: VariorumFile.name(edge.originOp), made: edge.createdAt))
            }
        }

        // The block a Version hung on may be deleted. The store still knows
        // the Version by the link that died with it; a file holds nothing
        // deleted, so the Version hangs on the note's first block instead.
        let own = Set(note.ownBlocks.map(\.id))
        for version in note.versions {
            let its = Set(version.blocks.map(\.id))
            let tied = links.contains {
                $0.kind == .version && its.contains($0.block) && own.contains($0.from)
            }
            if !tied {
                links.append(VariorumFile.Link(
                    block: version.blocks[0].id, from: note.ownBlocks[0].id, kind: .version, act: "manual",
                    made: version.saved))
            }
        }
        return links.sorted {
            ($0.made, order[$0.block]!, order[$0.from]!, $0.kind.rawValue)
                < ($1.made, order[$1.block]!, order[$1.from]!, $1.kind.rawValue)
        }
    }
}
