import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// A working copy with the note's whole history in it: the blocks set aside,
/// the ones a merge or a divide left behind and the links that say so, the
/// saved Versions, and the links to the web. `WorkedPoem` is the note; `WorkingCopyTests` holds what a
/// working copy does without a history.
@Suite("A working copy: the note's history")
struct WorkingCopyHistoryTests {
    private typealias File = VariorumFile

    private func texts(_ db: AppDatabase, _ postID: String, through lens: String? = nil) throws -> [String?] {
        try db.read { try Queries.renderPost($0, containerID: postID, throughLens: lens).map(\.text) }
    }

    /// The text a block shows by itself: its default take's.
    private func text(_ db: AppDatabase, _ blockID: String) throws -> String? {
        try db.fetchString(
            "SELECT v.working_text FROM block b JOIN variant v ON v.id = b.default_variant_id WHERE b.id = ?",
            [blockID])
    }

    private func bytes(_ note: File.Note) throws -> String {
        String(decoding: try File.data(for: note), as: UTF8.self)
    }

    /// The poem worked on in one library, as the file another library gets.
    private func sentPoem(
        seed: UInt64, _ contents: File.Contents = .everything
    ) throws -> Data {
        try withLibrary(seed: seed) { ops, db, _ in try db.workingCopy(try WorkedPoem(ops).post, contents) }
    }

    // MARK: - The round trip

    @Test(arguments: [
        File.Contents(), File.Contents(comments: false), File.Contents(history: false),
        File.Contents(comments: false, history: false),
    ])
    func exportImportExportGivesTheSameBytes(contents: VariorumFile.Contents) throws {
        try withLibrary(seed: 1) { ops, db, _ in
            let worked = try WorkedPoem(ops)
            let data = try db.workingCopy(worked.post, contents)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(try db.workingCopy(copy.post.id, contents) == data)
            if contents.history { #expect(try db.workingCopy(copy.post.id) == data) }
            #expect(try db.workingCopy(worked.post, contents) == data)
            #expect(try texts(db, copy.post.id) == texts(db, worked.post))
        }
    }

    @Test func twoCopiesWithTheirHistoriesShareNothingWithTheSourceOrEachOther() throws {
        try withLibrary(seed: 15) { ops, db, _ in
            let worked = try WorkedPoem(ops)
            let family = [worked.post, worked.early, worked.late]
            let source = try db.rows(ofFamily: family)
            let data = try db.workingCopy(worked.post)
            let bytes = String(decoding: data, as: UTF8.self)
            #expect(!source.ids.contains { bytes.localizedCaseInsensitiveContains($0) }, "a library id is in the file")

            let one = try ops.importWorkingCopy(try File.workingCopy(from: data))
            let two = try ops.importWorkingCopy(try File.workingCopy(from: data))
            let ones = [one.post.id] + one.versionIDs, twos = [two.post.id] + two.versionIDs
            let first = try db.rows(ofFamily: ones), second = try db.rows(ofFamily: twos)
            #expect(first.ids.isDisjoint(with: source.ids) && second.ids.isDisjoint(with: source.ids))
            #expect(first.ids.isDisjoint(with: second.ids))
            // Every link of a copy joins two blocks of that copy.
            for rows in [first, second] {
                let blocks = Set(try #require(rows["block"]).keys)
                for edge in try #require(rows["edge"]).values {
                    #expect(blocks.contains(try #require(String.fromDatabaseValue(edge["source_block_id"] ?? .null))))
                    #expect(blocks.contains(try #require(String.fromDatabaseValue(edge["target_block_id"] ?? .null))))
                }
            }

            // The first copy's past is worked on: a block put back, an original
            // brought into the line made of it, a Version restored, another
            // deleted, a link to the web removed.
            try ops.unarchiveBlock(one.archivedBlockIDs[0])
            try ops.placeBlock(one.leftBehindBlockIDs[0], in: one.post.id)
            try ops.restoreNoteVersion(one.post.id, from: one.versionIDs[0])
            try ops.deleteContainer(one.versionIDs[1])
            let link = try #require(try db.read { try Queries.references($0, containerID: one.post.id) }.first)
            try ops.removeReference(link.id)

            #expect(try db.rows(ofFamily: ones) != first)
            #expect(try db.rows(ofFamily: twos) == second)
            #expect(try db.rows(ofFamily: family) == source)
            #expect(try db.workingCopy(two.post.id) == data)
            #expect(try db.workingCopy(worked.post) == data)
        }
    }

    // MARK: - The blocks set aside

    @Test func anArchivedBlockIsListedArchivedAndPutBackReturnsItToItsOldPlace() throws {
        let sent = try withLibrary(seed: 2) { ops, db, _ in
            let worked = try WorkedPoem(ops)
            let kept = try db.read { try Queries.archivedBlocks($0, postID: worked.post) }
            return (data: try db.workingCopy(worked.post), kept: kept.map { [$0.text, $0.deletedAt] })
        }
        try withLibrary(seed: 3) { ops, db, _ in
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: sent.data))
            let id = copy.post.id
            // The tray lists them as it did, each with the day it was set
            // aside, and the note does not show them.
            #expect(try db.read { try Queries.archivedBlocks($0, postID: id) }.map { [$0.text, $0.deletedAt] } == sent.kept)
            #expect(try copy.archivedBlockIDs.map { try text(db, $0) } == ["Mind the step.", "A bench.", "The tannoy coughs."])
            let before = try texts(db, id)
            #expect(before.prefix(2) == ["A moth rests on the timetable.", "The porter has gone home.\n\nOne blue lamp remains."])

            // One by one, back to where each stood, showing what it showed.
            let (sign, bench, tannoy) = (copy.archivedBlockIDs[0], copy.archivedBlockIDs[1], copy.archivedBlockIDs[2])
            #expect(try ops.unarchiveBlock(tannoy) == .itsOldPlace(home: .post))
            #expect(try texts(db, id) == [before[0], "The tannoy coughs."] + before.dropFirst())
            #expect(try ops.unarchiveBlock(bench) == .itsOldPlace(home: .post))
            #expect(try texts(db, id) == [before[0], "A cold bench.", "The tannoy coughs."] + before.dropFirst())
            #expect(try ops.unarchiveBlock(sign) == .itsOldPlace(home: .post))
            #expect(try texts(db, id) == ["Mind the step.", before[0], "A cold bench.", "The tannoy coughs."] + before.dropFirst())
            // The Lens's pick on the bench waited with it.
            #expect(try texts(db, id, through: copy.lensIDs[0])[2] == "A bench.")
            #expect(try db.read { try Queries.archivedBlocks($0, postID: id) }.isEmpty)
        }
    }

    @Test func aBlockSetAsideAfterItHadLeftReturnsToTheEnd() throws {
        try withLibrary(seed: 4) { ops, db, _ in
            let worked = try WorkedPoem(ops)
            // Its slot was released by the merge, not by the archive.
            try ops.archiveBlock(worked.gull)
            let data = try db.workingCopy(worked.post)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(try db.workingCopy(copy.post.id) == data)
            #expect(try text(db, copy.archivedBlockIDs[3]) == "A gull walks the edge.")
            let landing = try ops.unarchiveBlock(copy.archivedBlockIDs[3])
            #expect(landing.home == .post)
            #expect(try texts(db, copy.post.id).last == "A gull walks the edge.")
            try ops.unarchiveBlock(worked.gull)
            #expect(try texts(db, worked.post) == texts(db, copy.post.id))
        }
    }

    // MARK: - The blocks a merge or a divide left behind

    @Test func aBlockLeftBehindIsReachedFromWhatWasMadeOfIt() throws {
        let sent = try withLibrary(seed: 5) { ops, db, _ in
            let worked = try WorkedPoem(ops)
            let kept = try db.read { try Queries.preservedOriginals($0, postID: worked.post) }
            return (data: try db.workingCopy(worked.post), kept: Set(kept.map { [$0.text, $0.releasedAt] }))
        }
        try withLibrary(seed: 6) { ops, db, _ in
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: sent.data))
            let id = copy.post.id
            let behind = Dictionary(uniqueKeysWithValues: try copy.leftBehindBlockIDs.map { (try text(db, $0), $0) })
            let joined = "A gull walks the edge.\nThe rails shine."
            #expect(Set(behind.keys) == [
                "The lamp hums. It always has.", "It always has.", "A gull walks the edge.", "The rails shine.", joined,
            ])
            // The tray lists them with the days they left, except what is
            // leaving with a deleted block.
            let kept = try db.read { try Queries.preservedOriginals($0, postID: id) }
            #expect(Set(kept.map { [$0.text, $0.releasedAt] })
                == sent.kept.filter { $0[0] != WorkedPoem.leavingAsh && $0[0] != WorkedPoem.leavingSoot })

            // The joined line names both blocks it came from, by a merge.
            let line = try #require(copy.blockIDs.last)
            #expect(try text(db, line) == "It always has.\n" + joined)
            let origins = try db.read { try Queries.unplacedOrigins($0, ofBlock: line) }
            #expect(Set(origins.map(\.blockID)) == [try #require(behind["It always has."]), try #require(behind[joined])])
            #expect(origins.allSatisfy { $0.originOp == "merge" })
            // And through them, everything further back.
            let family = try db.read { try Queries.ancestors($0, of: line) }
            #expect(Set(try family.map { try text(db, $0.blockID) }) == Set(behind.keys))

            // Their words come back as takes of what was made from them.
            let gull = try #require(behind["A gull walks the edge."])
            let gullTake = try #require(try db.read { try Queries.blockFan($0, blockID: gull) }.first)
            let brought = try ops.bringBackFromLineage(.take(gullTake.id), onto: line)
            #expect(brought.workingText == "A gull walks the edge.")
            let draft = try #require(try db.read { try Queries.commitHistory($0, variantID: gullTake.id) }.first)
            #expect(try ops.bringBackFromLineage(.commit(draft.id), onto: line).workingText == "A gull.")

            // The fanned block is whole behind its halves: takes, name, comment.
            let lamp = try #require(behind["The lamp hums. It always has."])
            #expect(try db.read { try Queries.blockFan($0, blockID: lamp) }.map(\.workingText)
                == ["The lamp hums. It always has.", "A lamp. Humming."])
            #expect(try db.read { try Queries.blockFan($0, blockID: lamp) }.map(\.label) == [nil, "short"])
            #expect(try db.fetchString("SELECT name FROM block WHERE id = ?", [lamp]) == "the lamp")
            #expect(try db.read { try Queries.blockComments($0, blockID: lamp) }.map(\.text) == ["Keep the hum."])
        }
    }

    @Test func aCommitIsOlderThanTheSplitHereExactlyWhereItWasThere() throws {
        /// Each block's commits with what the split warning says of them.
        func warnings(_ db: AppDatabase, _ blockIDs: [String]) throws -> [[String: Bool]] {
            try db.read { db in
                try blockIDs.map { blockID in
                    let splits = try Queries.splitDates(db, blockID: blockID)
                    return Dictionary(uniqueKeysWithValues: try Queries.blockFan(db, blockID: blockID)
                        .flatMap { try Queries.commitHistory(db, variantID: $0.id) }
                        .map { ($0.text, Queries.commitPredatesSplit(commitDate: $0.createdAt, splitDates: splits)) })
                }
            }
        }
        let sent = try withLibrary(seed: 7) { ops, db, _ in
            let worked = try WorkedPoem(ops)
            #expect(try warnings(db, [worked.clock]) == [
                ["The clock is slow. Nobody minds.": true, "The clock is slow tonight.": false],
            ])
            let shown = try db.read { try Queries.renderPost($0, containerID: worked.post).map(\.blockID) }
            return (data: try db.workingCopy(worked.post), warnings: try warnings(db, shown))
        }
        try withLibrary(seed: 8) { ops, db, _ in
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: sent.data))
            #expect(try warnings(db, copy.blockIDs) == sent.warnings)
        }
    }

    // MARK: - The saved Versions

    /// What Note ▸ Versions lists, as text.
    private func listed(_ db: AppDatabase, _ postID: String) throws -> [[String]] {
        try db.read { try Queries.noteVersions($0, of: postID) }.map {
            [DateFormatter.variorumISO8601.string(from: $0.savedAt), String($0.blockCount), $0.preview ?? ""]
        }
    }

    @Test func eachVersionIsListedWithTheDateItWasSavedAndNowhereElse() throws {
        let sent = try withLibrary(seed: 20) { ops, db, _ in
            let worked = try WorkedPoem(ops)
            return (data: try db.workingCopy(worked.post), listed: try listed(db, worked.post),
                    early: try texts(db, worked.early), late: try texts(db, worked.late))
        }
        #expect(sent.listed.count == 2)
        try withLibrary(seed: 21) { ops, db, _ in
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: sent.data))
            let id = copy.post.id
            #expect(try listed(db, id) == sent.listed)
            #expect(try copy.versionIDs.map { try texts(db, $0) } == [sent.early, sent.late])
            // Oldest first in the file, newest first in the pane.
            #expect(try db.read { try Queries.noteVersions($0, of: id) }.map(\.postID) == copy.versionIDs.reversed())

            for version in copy.versionIDs {
                let row = try #require(try db.read { try Container.fetchOne($0, key: version) })
                #expect(row.archivedAt == row.createdAt && row.lockedAt == row.createdAt && row.locked)
                #expect(row.entryDate == nil && row.title == "Platform" && row.profile == .blog)
                #expect(row.floatingNotes == "Read it aloud.")
                #expect(try db.read { try Queries.isVersionOfAnyLiveNote($0, version) })
                #expect(try db.read { try Queries.postTags($0, postID: version) }.isEmpty)
                let block = try #require(try db.read { try Queries.renderPost($0, containerID: version).first })
                #expect(throws: OperationError.lockedPost(id: version)) {
                    try ops.autosave(try #require(block.variantID), text: "x", charDelta: 1)
                }
            }
            // The Library and Archived hold the note, and none of its Versions.
            #expect(try db.read { try Queries.timelinePage($0, order: .lastTouched).map(\.postID) } == [id])
            #expect(try db.read { try Queries.archivedPosts($0) }.isEmpty)

            // Its blocks are tied to the note's, one to one, as Save a Version ties them.
            let peers = try db.read { try Queries.versionPeerPosts($0, of: id) }
            #expect(Set(peers) == Set(copy.versionIDs))
            let opening = try db.read { try Queries.descendants($0, of: copy.blockIDs[0]) }
            #expect(opening.count == 2)
        }
    }

    @Test func restoreAndPromoteWorkOnAVersionThatCameInAFile() throws {
        try withLibrary(seed: 22) { ops, db, _ in
            let worked = try WorkedPoem(ops)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: try db.workingCopy(worked.post)))
            let id = copy.post.id, (early, late) = (copy.versionIDs[0], copy.versionIDs[1])
            let now = try texts(db, id), then = try texts(db, early)
            #expect(now != then)

            // Restore: the note reads as it did, and nothing is lost by it.
            let restored = try ops.restoreNoteVersion(id, from: early)
            #expect(try texts(db, id) == then)
            let saved = try #require(restored.savedVersionID)
            #expect(try texts(db, saved) == now)
            #expect(try db.read { try Queries.noteVersions($0, of: id) }.map(\.postID) == [saved, late, early])
            try ops.restoreNoteVersion(id, from: saved)
            #expect(try texts(db, id) == now)

            // Promote: the Version becomes a note of its own, tagged as the note is.
            try ops.promoteNoteVersion(late, of: id)
            let note = try #require(try db.read { try Container.fetchOne($0, key: late) })
            #expect(note.archivedAt == nil && !note.locked)
            #expect(try !db.read { try Queries.noteVersions($0, of: id) }.map(\.postID).contains(late))
            #expect(try db.read { try Queries.postTags($0, postID: late).map(\.path) } == copy.tagPaths)
            let first = try #require(try db.read { try Queries.renderPost($0, containerID: late).first?.variantID })
            try ops.autosave(first, text: "A moth sleeps.", charDelta: 4)
            #expect(try texts(db, late).first == "A moth sleeps.")
            // The source and its Versions are where they were.
            #expect(try texts(db, worked.post) == now)
            #expect(try listed(db, worked.post).count == 2)
        }
    }

    @Test func aNoteRestoredFromAVersionRoundTrips() throws {
        try withLibrary(seed: 23) { ops, db, _ in
            let worked = try WorkedPoem(ops)
            try ops.restoreNoteVersion(worked.post, from: worked.early)
            let data = try db.workingCopy(worked.post)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(try db.workingCopy(copy.post.id) == data)
            #expect(try listed(db, copy.post.id) == listed(db, worked.post))
            #expect(copy.versionIDs.count == 3)
            // What the restore replaced went the Delete Now road, and what it
            // had left behind went with it. What was set aside did not.
            #expect(try File.workingCopy(from: data).archivedBlocks.count == 3)
        }
    }

    @Test(arguments: ["joined into another", "set aside", "deleted", "deleted with every other"])
    func aVersionStaysTheNotesWhateverBecameOfTheBlockItHungOn(fate: String) throws {
        try withLibrary(seed: 24) { ops, db, _ in
            let post = try ops.createPost(title: "Hung").id
            let first = try ops.newBlock(in: post, text: "First.").block.id
            let second = try ops.newBlock(in: post, text: "Second.").block.id
            try ops.saveNoteVersion(post)
            switch fate {
            case "joined into another": try ops.merge(first, second)
            case "set aside": try ops.archiveBlock(first)
            case "deleted": try ops.deleteBlock(first)
            default: for block in [first, second] { try ops.deleteBlock(block) }
            }
            #expect(try listed(db, post).count == 1)
            let data = try db.workingCopy(post)
            let note = try File.workingCopy(from: data)
            #expect(note.lineage.filter { $0.kind == .version }.count == 1)
            let copy = try ops.importWorkingCopy(note)
            #expect(try db.workingCopy(copy.post.id) == data)
            #expect(try listed(db, copy.post.id) == listed(db, post))
            // A note with nothing left in it holds the Version by an empty
            // block, the one its first Return would have made.
            let shown = try texts(db, post)
            #expect(try texts(db, copy.post.id) == (shown.isEmpty ? [""] : shown))
            try ops.restoreNoteVersion(copy.post.id, from: copy.versionIDs[0])
            #expect(try texts(db, copy.post.id) == ["First.", "Second."])
        }
    }

    @Test func aVersionHungOnAnotherBlockKeepsItsLinkInPlace() throws {
        // The link the export supplies has the date of the links saved with
        // it, to the millisecond, so it sorts among them and not beside them.
        try withLibrary(seed: 26) { ops, db, _ in
            let post = try ops.createPost(title: "Hung").id
            let first = try ops.newBlock(in: post, text: "First.").block.id
            try ops.newBlock(in: post, text: "Second.")
            for _ in 1...40 { try ops.saveNoteVersion(post) }
            try ops.deleteBlock(first)
            let data = try db.workingCopy(post)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(try db.workingCopy(copy.post.id) == data)
        }
    }

    @Test func aVersionOfAJournalEntryClaimsNoDay() throws {
        try withLibrary(seed: 25) { ops, db, _ in
            let entry = try ops.createPost(title: nil, profile: .journal, entryDate: "2026-06-20")
            try ops.newBlock(in: entry.id, text: "Rain.")
            try ops.saveNoteVersion(entry.id)
            let data = try db.workingCopy(entry.id)
            try ops.deleteContainer(entry.id)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            let version = try #require(try db.read { try Container.fetchOne($0, key: copy.versionIDs[0]) })
            #expect(version.profile == .journal && version.entryDate == nil)
            #expect(try db.read { try Queries.canonicalJournalEntry($0, day: "2026-06-20") }?.id == copy.post.id)
        }
    }

    @Test func versionsSavedInOneInstantKeepTheirOrder() throws {
        let day = try #require(DateFormatter.variorumISO8601.date(from: "2026-06-01T08:00:00.250Z"))
        func block(_ n: Int) -> File.Block {
            File.Block(id: "b\(n)", chosenTake: "t\(n)", defaultTake: "t\(n)", takes: [
                File.Take(id: "t\(n)", text: "\(n)", commits: [
                    File.Commit(id: "c\(n)", text: "\(n)", kind: .auto, made: day),
                ]),
            ])
        }
        func former(_ n: Int) -> File.FormerBlock { File.FormerBlock(block: block(n), left: day, place: n % 2) }
        let note = File.Note(
            title: "Ties", blocks: [block(1)],
            archivedBlocks: [former(2), former(4), former(3), former(5)],
            leftBehindBlocks: [former(6), former(8), former(7), former(9)],
            lineage: (10...15).map { File.Link(block: "b\($0)", from: "b1", kind: .version, made: day) },
            versions: (10...15).map { File.Version(id: "v\($0 - 9)", saved: day, blocks: [block($0)]) })
        for seed in 30...34 {
            try withLibrary(seed: UInt64(seed)) { ops, db, _ in
                let copy = try ops.importWorkingCopy(note)
                let again = try #require(try db.read { try Queries.workingCopy($0, postID: copy.post.id) })
                #expect(again.versions.map { $0.blocks[0].takes[0].text } == (10...15).map(String.init))
                #expect(again.archivedBlocks.map { $0.block.takes[0].text } == ["2", "4", "3", "5"])
                #expect(again.leftBehindBlocks.map { $0.block.takes[0].text } == ["6", "8", "7", "9"])
                #expect(again.archivedBlocks.map(\.place) == [0, 0, 1, 1])
                let kept = try db.read { try Queries.archivedBlocks($0, postID: copy.post.id) }
                #expect(kept.map(\.text) == ["2", "4", "3", "5"])
            }
        }
    }

    // MARK: - Links to the web

    @Test func linksToTheWebAreListedInOrderAndAFileOnTheMacStaysBehind() throws {
        for contents in [File.Contents(), .init(comments: false, history: false)] {
            let data = try sentPoem(seed: 9, contents)
            #expect(!String(decoding: data, as: UTF8.self).contains("timetable.pdf"))
            try withLibrary(seed: 10) { ops, db, _ in
                let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
                let listed = try db.read { try Queries.references($0, containerID: copy.post.id) }
                #expect(listed.map(\.name) == [nil, "The line"])
                #expect(listed.map(\.url) == ["https://example.org", "https://example.com/line?a=1&b=2"])
                #expect(listed.allSatisfy { $0.kind == .url && $0.fileBookmark == nil })
            }
        }
    }

    // MARK: - One act, one undo

    /// What stands in `rows` and what died on its own day before: each row's
    /// `deleted_at`, for the tables that have one.
    private func deletions(
        _ rows: [String: [String: [String: DatabaseValue]]]
    ) -> [String: DatabaseValue] {
        Dictionary(uniqueKeysWithValues: rows.filter { $0.key != "commit_point" }.values.flatMap { table in
            table.map { ($0.key, $0.value["deleted_at"] ?? .null) }
        })
    }

    /// The note as a file without its comments: reviving a comment moves its
    /// stored edit date, which the file would say.
    private func uncommented(_ db: AppDatabase, _ postID: String) throws -> Data {
        try db.workingCopy(postID, .init(comments: false))
    }

    @Test func undoTakesTheNoteAndItsVersionsAndRedoReturnsTheSameRows() throws {
        try withLibrary(seed: 40) { ops, db, stack in
            let worked = try WorkedPoem(ops)
            let data = try db.workingCopy(worked.post)
            let family = [worked.post, worked.early, worked.late]
            let source = try db.rows(ofFamily: family)
            let everyBlock = try db.fetchInt("SELECT COUNT(*) FROM block WHERE deleted_at IS NULL")
            let depth = stack.depth
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(stack.depth == depth + 1)
            let ids = [copy.post.id] + copy.versionIDs
            let landed = try db.rows(ofFamily: ids)
            // What hangs on the blocks that had left the note stays, as it does
            // behind any note that is deleted.
            let left = Set(copy.archivedBlockIDs + copy.leftBehindBlockIDs)
            let staying = landed.live(hangingOnlyOn: left).ids
            #expect(left.count == 8 && staying.isSuperset(of: left))

            for _ in 0..<2 {
                #expect(try stack.undo(with: ops) == "Import")
                let undone = try db.rows(ofFamily: ids)
                #expect(undone.ids == landed.ids)
                // One stamp on every other row that was live. A slot released
                // before the note was sent keeps the day it was released.
                let before = deletions(landed), after = deletions(undone)
                let died = Set(before.filter { $0.value == .null }.keys).subtracting(staying)
                let stamps = Set(died.compactMap { after[$0] })
                #expect(stamps.count == 1 && stamps != [.null])
                #expect(before.filter { !died.contains($0.key) }.allSatisfy { after[$0.key] == $0.value })
                #expect(
                    try db.fetchInt("SELECT COUNT(*) FROM block WHERE deleted_at IS NULL")
                        == (everyBlock ?? 0) + left.count)
                #expect(try db.rows(ofFamily: family) == source)

                #expect(try stack.redo(with: ops) == "Import")
                #expect(try db.rows(ofFamily: ids).dropping(["updated_at"]) == landed.dropping(["updated_at"]))
            }
            #expect(try uncommented(db, copy.post.id) == uncommented(db, worked.post))
            #expect(try listed(db, copy.post.id) == listed(db, worked.post))
        }
    }

    @Test func whatAnUndoTookBackIsInTheTrash() throws {
        try withLibrary(seed: 43) { ops, db, stack in
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: try db.workingCopy(try WorkedPoem(ops).post)))
            func trash() throws -> [Queries.TrashItem] {
                try db.read { try Queries.trash($0, now: copy.post.createdAt.addingTimeInterval(3600)) }
            }
            let before = Set(try trash().map(\.id))
            #expect(try stack.undo(with: ops) == "Import")
            let took = try trash().filter { !before.contains($0.id) }
            // One row for the note, and its Versions under it. The eight blocks
            // that had left it are not in the Trash: the undo does not take them.
            #expect(took.filter { !$0.isVersion }.map(\.id) == [copy.post.id])
            #expect(Set(took.filter(\.isVersion).map(\.id)) == Set(copy.versionIDs))
            #expect(took.allSatisfy { $0.kind == .note } && took.count == 3)
            // The redo takes them all out of it again.
            #expect(try stack.redo(with: ops) == "Import")
            #expect(Set(try trash().map(\.id)) == before)
        }
    }

    @Test func undoReachesWhatTheWriterHasMovedSinceAndLeavesWhatIsNoLongerTheNotes() throws {
        try withLibrary(seed: 41) { ops, db, stack in
            let data = try db.workingCopy(try WorkedPoem(ops).post)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            let landedOn = stack.depth
            func isLive(_ table: String, _ id: String) throws -> Bool { try db.deletedAt(table, id) == nil }

            // A Version made a note of its own; one saved since; a block set
            // aside put back; one left behind given to another note.
            try ops.promoteNoteVersion(copy.versionIDs[0], of: copy.post.id)
            let other = try ops.createPost(title: "Elsewhere").id
            let (bench, gull) = (copy.archivedBlockIDs[1], try #require(try copy.leftBehindBlockIDs.first {
                try text(db, $0) == "A gull walks the edge."
            }))
            try ops.placeBlock(gull, in: other)
            _ = try ops.unarchiveBlock(bench)
            #expect(try stack.undo(with: ops) == "Unarchive Block")
            _ = try ops.unarchiveBlock(bench)
            let since = try ops.saveNoteVersion(copy.post.id).post.id
            while stack.depth > landedOn { _ = try stack.undo(with: ops) }
            #expect(stack.topLabel == "Import")
            _ = try ops.placeBlock(bench, in: copy.post.id)

            let (promoted, saved) = (copy.versionIDs[0], copy.versionIDs[1])
            let own = try texts(db, promoted)

            // The note goes with the Version it still has and the block put
            // back into it. The Version she made a note of its own is not the
            // note's any more, and stands (P-24-B1b-6).
            #expect(try stack.undo(with: ops) == "Import")
            for id in [copy.post.id, since, saved] { #expect(try !isLive("container", id)) }
            #expect(try isLive("container", promoted))
            #expect(try texts(db, promoted) == own && !own.isEmpty)
            for id in copy.blockIDs + [bench] { #expect(try !isLive("block", id)) }
            for id in Set(copy.archivedBlockIDs + copy.leftBehindBlockIDs).subtracting([bench]) {
                #expect(try isLive("block", id))
            }
            #expect(try texts(db, other) == ["A gull walks the edge."])

            #expect(try stack.redo(with: ops) == "Import")
            for id in [copy.post.id] + copy.versionIDs { #expect(try isLive("container", id)) }
            for id in copy.blockIDs + copy.archivedBlockIDs + copy.leftBehindBlockIDs {
                #expect(try isLive("block", id))
            }
            #expect(try texts(db, other) == ["A gull walks the edge."])
        }
    }

    @Test func undoAndRedoStandAsideWhereTheWriterHasActedSince() throws {
        try withLibrary(seed: 42) { ops, db, stack in
            let source = try WorkedPoem(ops).post
            let data = try db.workingCopy(source)
            // Deleted by hand first: nothing is left for the undo to take back.
            let deleted = try ops.importWorkingCopy(try File.workingCopy(from: data))
            try ops.deleteContainer(deleted.post.id)
            let gone = try db.rows(ofFamily: [deleted.post.id] + deleted.versionIDs)
            _ = try stack.undo(with: ops)
            #expect(try db.rows(ofFamily: [deleted.post.id] + deleted.versionIDs) == gone)

            // Put back from the Trash between the undo and the redo: the note
            // is hers and whole, and the redo finds nothing left to do.
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(try stack.undo(with: ops) == "Import")
            try ops.restoreContainer(copy.post.id)
            #expect(try uncommented(db, copy.post.id) == uncommented(db, source))
            #expect(try stack.redoReporting(with: ops) == .init(label: "Import", changed: false))
            #expect(try uncommented(db, copy.post.id) == uncommented(db, source))

            // Put back, then deleted on another device: a deletion that arrives
            // clears no redo, and the redo does not revive that note, which did
            // not die on the undo.
            let last = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(try stack.undo(with: ops) == "Import")
            try ops.restoreContainer(last.post.id)
            let elsewhere = "2026-07-20T08:00:00.000Z"
            try db.write {
                try $0.execute(
                    sql: "UPDATE container SET deleted_at = ? WHERE id = ?", arguments: [elsewhere, last.post.id])
            }
            #expect(try stack.redoReporting(with: ops) == .init(label: "Import", changed: false))
            #expect(try db.deletedAt("container", last.post.id) == elsewhere)
            for id in last.blockIDs { #expect(try db.deletedAt("block", id) == elsewhere) }
        }
    }

    // MARK: - What is not in the file

    @Test func historyOffLeavesOutEverythingThatLeftTheNote() throws {
        let note = try File.workingCopy(from: try sentPoem(seed: 11, .init(history: false)))
        #expect(note.archivedBlocks.isEmpty && note.leftBehindBlocks.isEmpty)
        #expect(note.lineage.isEmpty && note.versions.isEmpty)
        #expect(note.references.count == 2)
        let bytes = try bytes(note)
        for left in ["Mind the step.", "A cold bench.", "The tannoy coughs.", "Humming."] {
            #expect(!bytes.contains(left), "\(left) is in the file")
        }
        // Night's pick on the bench went with the bench.
        #expect(note.lenses.map(\.picks.count) == [1, 1])
        // The numbering does not say that anything is missing.
        #expect(note.blocks.map(\.id) == (1...note.blocks.count).map { "b\($0)" })
    }

    @Test func commentsOffLeavesThemOutOfTheVersionsAndOfWhatLeftToo() throws {
        let bytes = String(decoding: try sentPoem(seed: 14, .init(comments: false)), as: UTF8.self)
        for note in [PlatformPoem.comment, "A second thought.", "Keep the hum.", "Read it aloud."] {
            #expect(!bytes.contains(note), "\(note) is in the file")
        }
        let note = try File.workingCopy(from: Data(bytes.utf8))
        #expect(note.versions.count == 2 && note.leftBehindBlocks.count == 5)
    }

    @Test func nothingDeletedIsInTheFileNorWhatIsLeavingWithIt() throws {
        let bytes = String(decoding: try sentPoem(seed: 12), as: UTF8.self)
        for gone in [
            WorkedPoem.leavingAsh, WorkedPoem.leavingSoot, WorkedPoem.deletedAside, WorkedPoem.removedLink,
            WorkedPoem.deletedVersion, PlatformPoem.deletedTake, PlatformPoem.deletedComment,
            PlatformPoem.deletedBlock, PlatformPoem.deletedLens,
        ] { #expect(!bytes.contains(gone), "\(gone) is in the file") }
    }

    @Test func aLinkToABlockOfAnotherNoteDoesNotTravel() throws {
        try withLibrary(seed: 13) { ops, db, _ in
            let worked = try WorkedPoem(ops)
            let before = try #require(try db.read { try Queries.workingCopy($0, postID: worked.post) })
            // A copy of the note, linked block by block; and a scrap dragged in.
            _ = try ops.duplicateAsVersion(worked.post)
            #expect(try db.read { try Queries.workingCopy($0, postID: worked.post) } == before)
            let pool = try ops.createPool(title: "Snippets")
            let scrap = try ops.newBlock(in: pool.id, text: "A scrap.").block.id
            _ = try ops.poolDragCopy(scrap, to: worked.post)
            let after = try #require(try db.read { try Queries.workingCopy($0, postID: worked.post) })
            #expect(after.blocks.count == before.blocks.count + 1)
            #expect(after.lineage.count == before.lineage.count)
            // The second half of a block cut in place, given to another note.
            func isCut(_ note: File.Note) -> Bool {
                note.lineage.contains { $0.act == "divide" && $0.from == note.blocks[3].id }
            }
            #expect(isCut(after))
            try ops.moveBlock(worked.minds, to: try ops.createPost(title: "Elsewhere").id)
            let parted = try #require(try db.read { try Queries.workingCopy($0, postID: worked.post) })
            #expect(!isCut(parted))
            #expect(parted.blocks[3].takes[0].text == "The clock is slow tonight.")
        }
    }
}
