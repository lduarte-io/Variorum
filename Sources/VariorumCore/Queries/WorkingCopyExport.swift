import Foundation
import GRDB

// The export half of a working copy (`Domain/VariorumFile.swift`). Reads only:
// no export path writes a row. It asks the app's own reads for the fan, the
// commits, the comments, the tags and the Lenses, so a file holds what the note
// shows and nothing deleted. Cost ∝ the note.
extension Queries {
    /// **A note as the value a working copy holds**, with the writer's two
    /// choices about what else goes along. Nil when `postID` names no live note.
    ///
    /// File ids are numbered over what is in the file, after `contents` has
    /// left things out, so nothing in the numbering says that something was.
    public static func workingCopy(
        _ db: Database, postID: String, contents: VariorumFile.Contents = .everything
    ) throws -> VariorumFile.Note? {
        guard let post = try Container.fetchOne(db, key: postID),
              post.deletedAt == nil, post.kind == .post
        else { return nil }

        var ids = FileIDs()
        var blocks: [VariorumFile.Block] = []
        /// Library block id → its file id, and its takes' library ids → theirs.
        var written: [String: (block: String, takes: [String: String])] = [:]
        let placements = try ContainerBlock
            .filter(Column("container_id") == postID && Column("deleted_at") == nil)
            .order(Column("position"), Column("id"))
            .fetchAll(db)
        for placement in placements {
            guard let block = try Block.fetchOne(db, key: placement.blockId), block.deletedAt == nil
            else { continue }
            let takes = travellingTakes(
                try blockFan(db, blockID: block.id), default: block.defaultVariantId, history: contents.history)
            let living = takes.filter { $0.status == .active }
            // `standIn` is the default when the stored one is not in the file.
            // A slot with no take at all is a gap (SyncSpec §5): it shows
            // nothing and writes nothing.
            guard let standIn = living.first(where: { $0.id == placement.chosenVariantId }) ?? living.first
            else { continue }

            let blockID = ids.next("b")
            let takeIDs = Dictionary(uniqueKeysWithValues: takes.map { ($0.id, ids.next("t")) })
            func fileID(_ takeID: String?) -> String? { takeID.flatMap { takeIDs[$0] } }
            written[block.id] = (blockID, takeIDs)
            blocks.append(VariorumFile.Block(
                id: blockID, name: VariorumFile.name(block.name), callout: block.blockPresentation,
                tagPaths: distinctPaths(try blockTags(db, blockID: block.id)),
                chosenTake: fileID(placement.chosenVariantId),
                defaultTake: fileID(block.defaultVariantId) ?? takeIDs[standIn.id]!,
                takes: try takes.map { take in
                    VariorumFile.Take(
                        id: takeIDs[take.id]!, text: take.workingText, label: VariorumFile.name(take.label),
                        locked: take.locked, archived: take.status == .archived,
                        parent: fileID(take.parentVariantId),
                        commits: contents.history ? try commits(db, of: take.id, &ids) : [])
                },
                comments: contents.comments ? try comments(db, on: block.id, &ids) : []))
        }

        // A stored date no day answers to is no date, as every day reader has it.
        let storedDate = post.entryDate.flatMap { JournalDay.isValid($0) ? $0 : nil }
        return VariorumFile.Note(
            title: VariorumFile.name(post.title),
            tagPaths: distinctPaths(try postTags(db, postID: postID)),
            entryDate: DuplicateDay.entryDate(
                title: post.title, entryDate: storedDate, profile: post.profile, createdAt: post.createdAt),
            profile: post.profile,
            segmentation: post.segmentationDefault,
            wordTarget: post.wordTarget.flatMap { $0 > 0 ? $0 : nil },
            sealed: post.locked,
            floatingNotes: contents.comments ? VariorumFile.name(post.floatingNotes) : nil,
            blocks: blocks,
            lenses: try lenses(db, post: postID).map { lens in
                // Picks as stored, an archived take's included. A pick of a
                // take or a block that is not in the file reads as no pick.
                var picks: [String: String] = [:]
                for (blockID, takeID) in try lensChoices(db, lens: lens.id) {
                    guard let block = written[blockID], let take = block.takes[takeID] else { continue }
                    picks[block.block] = take
                }
                return VariorumFile.Lens(id: ids.next("l"), name: lens.name, made: lens.createdAt, picks: picks)
            })
    }

    private static func commits(
        _ db: Database, of takeID: String, _ ids: inout FileIDs
    ) throws -> [VariorumFile.Commit] {
        try commitHistory(db, variantID: takeID).reversed().map {
            VariorumFile.Commit(
                id: ids.next("c"), text: $0.text, kind: $0.kind, name: VariorumFile.name($0.message),
                made: $0.createdAt)
        }
    }

    private static func comments(
        _ db: Database, on blockID: String, _ ids: inout FileIDs
    ) throws -> [VariorumFile.Comment] {
        try blockComments(db, blockID: blockID).map {
            VariorumFile.Comment(
                id: ids.next("m"), text: $0.text, written: $0.createdAt,
                edited: $0.updatedAt == $0.createdAt ? nil : $0.updatedAt)
        }
    }

    /// The takes of a block that go in the file, in fan order.
    private static func travellingTakes(
        _ fan: [Variant], default defaultID: String?, history: Bool
    ) -> [Variant] {
        if fan.contains(where: { $0.status == .active }) {
            return history ? fan : fan.filter { $0.status == .active }
        }
        // Every take archived is a state sync repairs (SyncSpec §7). The take
        // the block shows goes as a live one, as the repair would have it, so
        // the words the note reads are never the part left behind.
        guard let shown = fan.first(where: { $0.id == defaultID }) ?? fan.first else { return [] }
        return (history ? fan : [shown]).map { take in
            var take = take
            if take.id == shown.id { take.status = .active }
            return take
        }
    }

    /// The tags' paths, each once, in the order given (by path).
    private static func distinctPaths(_ tags: [Tag]) -> [String] {
        var seen: Set<String> = []
        return tags.map(\.path).filter { seen.insert($0).inserted }
    }
}

/// `b1`, `b2`, `t1` …: one count per kind of thing, in document order.
private struct FileIDs {
    private var counts: [String: Int] = [:]

    mutating func next(_ prefix: String) -> String {
        counts[prefix, default: 0] += 1
        return prefix + String(counts[prefix, default: 0])
    }
}
