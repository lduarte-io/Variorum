import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// A working copy, out of one library and into another: the export read
/// (`Queries.workingCopy`), the import operation
/// (`Operations.importWorkingCopy`), and what holds between them.
@Suite("A working copy: export and import")
struct WorkingCopyTests {
    private typealias File = VariorumFile

    private func texts(_ db: AppDatabase, _ postID: String, through lens: String? = nil) throws -> [String?] {
        try db.read { try Queries.renderPost($0, containerID: postID, throughLens: lens).map(\.text) }
    }

    private func count(_ db: AppDatabase, _ table: String) throws -> Int {
        try db.fetchInt("SELECT COUNT(*) FROM \(table)") ?? -1
    }

    // MARK: - The round trip

    @Test(arguments: [
        File.Contents(), File.Contents(comments: false), File.Contents(history: false),
        File.Contents(comments: false, history: false),
    ])
    func exportImportExportGivesTheSameBytes(contents: VariorumFile.Contents) throws {
        try withLibrary(seed: 1) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            let data = try db.workingCopy(poem.post, contents)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(try db.workingCopy(copy.post.id, contents) == data)
            // What was left out did not come back as something else.
            if contents.history { #expect(try db.workingCopy(copy.post.id) == data) }
            #expect(try db.workingCopy(poem.post, contents) == data)
        }
    }

    @Test func aSealedNoteRoundTripsAndLandsSealed() throws {
        try withLibrary(seed: 2) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            try ops.lockPost(poem.post)
            let data = try db.workingCopy(poem.post)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(copy.post.locked)
            #expect(copy.post.lockedAt != nil)
            #expect(try db.workingCopy(copy.post.id) == data)
            let shown = try #require(try db.read { try Queries.renderedVariantID($0, blockID: copy.blockIDs[0]) })
            #expect(throws: OperationError.lockedPost(id: copy.post.id)) {
                try ops.autosave(shown, text: "x", charDelta: 1)
            }
        }
    }

    @Test func wordsThatLandUnderASealOrALockHaveASavepointToReturnTo() throws {
        // A file without history brings no commits. Unsealed and typed over,
        // words with no savepoint would have no road back.
        try withLibrary(seed: 24) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            func land(sealed: Bool) throws -> [(text: String, commits: [CommitPoint])] {
                if sealed { try ops.lockPost(poem.post) }
                let data = try db.workingCopy(poem.post, .init(history: false))
                let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
                #expect(copy.post.locked == sealed)
                #expect(try db.workingCopy(copy.post.id, .init(history: false)) == data)
                return try db.read { db in
                    try copy.blockIDs.flatMap { try Queries.blockFan(db, blockID: $0) }
                        .map { ($0.workingText, try Queries.commitHistory(db, variantID: $0.id)) }
                }
            }
            // Open: only the locked take is insured.
            let open = try land(sealed: false)
            #expect(open.filter { !$0.commits.isEmpty }.map(\.text) == ["I am late."])
            // Sealed: every take with words, once, quietly; the blank has none to lose.
            for take in try land(sealed: true) {
                #expect(take.commits.map(\.text) == (take.text.isEmpty ? [] : [take.text]))
                #expect(take.commits.allSatisfy { $0.kind == .auto })
            }
        }
    }

    @Test func rowsOfOneDateKeepTheirOrder() throws {
        // The store reads commits, comments and Lenses back by date, then id,
        // and ids are random, so equal dates would shuffle on the way in.
        let day = try #require(DateFormatter.variorumISO8601.date(from: "2026-06-01T08:00:00.250Z"))
        let note = File.Note(
            title: "Ties",
            blocks: [
                File.Block(
                    id: "b1", chosenTake: "t1", defaultTake: "t1",
                    takes: [File.Take(
                        id: "t1", text: "x",
                        commits: (1...12).map { File.Commit(id: "c\($0)", text: "\($0)", kind: .manual, made: day) })],
                    comments: (1...12).map { File.Comment(id: "m\($0)", text: "\($0)", written: day) }),
            ],
            lenses: (1...12).map { File.Lens(id: "l\($0)", name: "\($0)", made: day) })
        for seed in 1...5 {
            try withLibrary(seed: UInt64(seed)) { ops, db, _ in
                let copy = try ops.importWorkingCopy(note)
                #expect(try db.read { try Queries.workingCopy($0, postID: copy.post.id) } == note)
            }
        }
    }

    // MARK: - Twice beside its source

    @Test func twoCopiesAndTheirSourceShareNoRowAndDoNotMoveEachOther() throws {
        try withLibrary(seed: 3) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            let sourceText = try db.read { try Queries.variorumDocumentText($0, postID: poem.post) }
            let source = try db.rows(ofNote: poem.post)
            let note = try File.workingCopy(from: try db.workingCopy(poem.post))
            let one = try ops.importWorkingCopy(note)
            let two = try ops.importWorkingCopy(note)

            let first = try db.rows(ofNote: one.post.id), second = try db.rows(ofNote: two.post.id)
            #expect(first.ids.isDisjoint(with: source.ids))
            #expect(second.ids.isDisjoint(with: source.ids))
            #expect(first.ids.isDisjoint(with: second.ids))
            #expect(first["edge"]?.isEmpty == true, "a copy is an independent note: no link back")

            // The first copy is worked on: a take rewritten and committed, a
            // Lens re-pointed, a take added, a block deleted.
            let fan = try db.read { try Queries.blockFan($0, blockID: one.blockIDs[0]) }
            try ops.autosave(fan[0].id, text: "A moth sleeps on the timetable.", charDelta: 6)
            try ops.commit(fan[0].id)
            try ops.setLensChoice(lens: one.lensIDs[0], block: one.blockIDs[0], variant: fan[1].id)
            _ = try ops.newBlankVariant(one.blockIDs[1])
            try ops.deleteBlock(one.blockIDs[2])

            #expect(try db.rows(ofNote: one.post.id) != first)
            #expect(try db.rows(ofNote: two.post.id) == second)
            #expect(try db.rows(ofNote: poem.post) == source)
            #expect(try db.read { try Queries.variorumDocumentText($0, postID: poem.post) } == sourceText)
            #expect(try db.workingCopy(two.post.id) == File.data(for: note))
        }
    }

    // MARK: - Into a library that never held the source

    @Test func everyRelationshipReadsBackFromTheImportedRowsAlone() throws {
        let (data, sourceIDs) = try withLibrary(seed: 4) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            return (try db.workingCopy(poem.post), try db.rows(ofNote: poem.post).ids)
        }
        let bytes = String(decoding: data, as: UTF8.self)
        #expect(!sourceIDs.contains { bytes.localizedCaseInsensitiveContains($0) }, "a library id is in the file")

        try withLibrary(seed: 5) { ops, db, _ in
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            let id = copy.post.id

            // The note's own fields. It stands in no book, unstarred, unmarked.
            let post = try #require(try db.read { try Container.fetchOne($0, key: id) })
            #expect(post == copy.post)
            #expect(post.title == "Platform" && post.entryDate == "2026-06-20" && post.profile == .blog)
            #expect(post.segmentationDefault == .oneBlock && post.wordTarget == 40)
            #expect(post.floatingNotes == "Read it aloud.")
            #expect(!post.locked && post.archivedAt == nil && post.wingId == "")
            #expect(post.lastTouchedAt != nil && post.churnAccumulator == 0 && post.lastMajorRevisionAt == nil)
            #expect(try count(db, "reading_post") == 0)
            #expect(try count(db, "reading") == 0)
            #expect(try db.fetchString("SELECT ai_private_at FROM container WHERE id = ?", [id]) == nil)
            #expect(try db.read { try Queries.starredNoteIDs($0) } == [])
            #expect(try count(db, "container") == 1, "the other note stayed behind")

            // The blocks in order, the two paragraphs still one block.
            let shown = try texts(db, id)
            #expect(shown == [
                "A moth rests on the timetable.", "The porter has gone home.\n\nOne blue lamp remains.",
                "Your train is early.",
            ])
            #expect(post.baselineLength == shown.reduce(0) { $0 + ($1?.count ?? 0) })
            let blocks = try db.read { db in try copy.blockIDs.map { try #require(try Block.fetchOne(db, key: $0)) } }
            #expect(blocks.map(\.name) == ["opening", nil, nil])
            #expect(blocks.map(\.blockPresentation) == [nil, BlockPresentation(color: "blue", emoji: "💡"), nil])

            // The ending's fan: order, labels, the blank that is a take, the
            // archived one in its place, the lock, the branches.
            let opening = try db.read { try Queries.blockFan($0, blockID: copy.blockIDs[0]) }
            #expect(opening.map(\.workingText) == ["A moth rests on the timetable.", "The timetable flutters."])
            let ending = try db.read { try Queries.blockFan($0, blockID: copy.blockIDs[2]) }
            #expect(ending.map(\.workingText) == [
                PlatformPoem.setAside, "Your train is early.", PlatformPoem.archivedEnding, "I am late.", "",
            ])
            #expect(ending.map(\.label) == [nil, nil, nil, "night", nil])
            #expect(ending.map(\.status) == [.active, .active, .archived, .active, .active])
            #expect(ending.map(\.locked) == [false, false, false, true, false])
            #expect(ending.map(\.parentVariantId) == [nil, ending[0].id, ending[1].id, ending[2].id, nil])

            // The chosen take is not the default, and each is itself.
            #expect(blocks[2].defaultVariantId == ending[0].id)
            #expect(try db.fetchString(
                "SELECT chosen_variant_id FROM container_block WHERE block_id = ?", [blocks[2].id]) == ending[1].id)

            // Night changes the ending alone; Old's pick of the archived take
            // still names it, and still reads as no pick.
            let lenses = try db.read { try Queries.lenses($0, post: id) }
            #expect(lenses.map(\.name) == ["Night", "Old"])
            #expect(lenses.map(\.id) == copy.lensIDs)
            #expect(try db.read { try Queries.lensChoices($0, lens: lenses[0].id) } == [blocks[2].id: ending[3].id])
            #expect(try texts(db, id, through: lenses[0].id) == [shown[0], shown[1], "I am late."])
            #expect(try db.read { try Queries.lensChoices($0, lens: lenses[1].id) }
                == [blocks[0].id: opening[1].id, blocks[2].id: ending[2].id])
            #expect(try texts(db, id, through: lenses[1].id) == ["The timetable flutters.", shown[1], shown[2]])
            #expect(try db.read { try Queries.danglingLensPicks($0, lens: lenses[1].id) }
                == [blocks[2].id: .init(variantID: ending[2].id, state: .archived)])

            // The commits, oldest last as the app lists them.
            let commits = try db.read { try Queries.commitHistory($0, variantID: opening[0].id) }
            #expect(commits.map(\.text) == ["A moth rests on the timetable.", PlatformPoem.earlier])
            #expect(commits.map(\.message) == [nil, "first try"])
            #expect(commits.map(\.kind) == [.manual, .manual])
            #expect(try db.read { try Queries.commitHistory($0, variantID: ending[3].id) }.map(\.kind) == [.auto])

            // The tags, minted here by path.
            #expect(copy.tagPaths == ["poems", "poems/night"])
            #expect(try db.read { try Queries.postTags($0, postID: id).map(\.path) } == copy.tagPaths)
            #expect(try db.read { try Queries.blockTags($0, blockID: blocks[2].id).map(\.path) } == ["image"])
            #expect(try count(db, "tag") == 3)
        }
    }

    @Test func theDatesThatAreTheWritingsOwnAreKeptAndNoOthers() throws {
        try withLibrary(seed: 6) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            func dates(_ postID: String, _ ending: String) throws -> [[String]] {
                try db.read { db in
                    [
                        try String.fetchAll(db, sql: """
                            SELECT cp.created_at FROM commit_point cp
                            JOIN variant v ON v.id = cp.variant_id
                            JOIN container_block cb ON cb.block_id = v.block_id
                            WHERE cb.container_id = ? AND v.deleted_at IS NULL ORDER BY cp.created_at
                            """, arguments: [postID]),
                        try Queries.blockComments(db, blockID: ending).flatMap { [$0.createdAt, $0.updatedAt] }
                            .map { DateFormatter.variorumISO8601.string(from: $0) },
                        try Queries.lenses(db, post: postID)
                            .map { DateFormatter.variorumISO8601.string(from: $0.createdAt) },
                    ]
                }
            }
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: try db.workingCopy(poem.post)))
            let source = try dates(poem.post, poem.ending)
            #expect(try dates(copy.post.id, copy.blockIDs[2]) == source)
            #expect(source.map(\.count) == [3, 4, 2])
            #expect(source[1][0] != source[1][1], "the first comment was edited after it was written")
            // The note itself is as new as the import.
            let post = try #require(try db.read { try Container.fetchOne($0, key: poem.post) })
            #expect(copy.post.createdAt > post.createdAt)
        }
    }

    // MARK: - The two choices

    @Test func commentsOffLeavesOutEveryNoteToSelf() throws {
        try withLibrary(seed: 7) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            let data = try db.workingCopy(poem.post, .init(comments: false))
            let bytes = String(decoding: data, as: UTF8.self)
            #expect(!bytes.contains(PlatformPoem.comment))
            #expect(!bytes.contains("Read it aloud."))
            #expect(bytes.contains(PlatformPoem.earlier) && bytes.contains(PlatformPoem.archivedEnding))
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(copy.post.floatingNotes == nil)
            #expect(try db.rows(ofNote: copy.post.id)["block_comment"]?.isEmpty == true)
        }
    }

    @Test func historyOffLeavesOutCommitsAndArchivedTakesAndThePickThatNamedOne() throws {
        try withLibrary(seed: 8) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            let data = try db.workingCopy(poem.post, .init(history: false))
            let bytes = String(decoding: data, as: UTF8.self)
            #expect(!bytes.contains(PlatformPoem.earlier))
            #expect(!bytes.contains(PlatformPoem.archivedEnding))
            #expect(bytes.contains(PlatformPoem.comment))
            let note = try File.workingCopy(from: data)
            // The numbering does not say that anything is missing.
            #expect(note.blocks.flatMap(\.takes).map(\.id) == (1...7).map { "t\($0)" })
            // D was branched from the archived take, which is not in the file.
            #expect(note.blocks[2].takes.map(\.parent) == [nil, "t4", nil, nil])

            let copy = try ops.importWorkingCopy(note)
            let rows = try db.rows(ofNote: copy.post.id)
            // The one savepoint is the landing's own, for the locked take.
            let savepoints = try #require(rows["commit_point"])
            #expect(savepoints.count == 1)
            #expect(savepoints.values.first?["text"] == "I am late.".databaseValue)
            #expect(savepoints.values.first?["kind"] == "auto".databaseValue)
            #expect(rows["variant"]?.count == 7)
            let old = copy.lensIDs[1]
            #expect(try db.read { try Queries.lensChoices($0, lens: old) }.count == 1)
            // It reads as the source reads through the same Lens.
            #expect(try texts(db, copy.post.id, through: old) == texts(db, poem.post, through: poem.old))
        }
    }

    @Test func nothingDeletedAndNothingAroundTheNoteIsInTheFile() throws {
        try withLibrary(seed: 9) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            let bytes = String(decoding: try db.workingCopy(poem.post), as: UTF8.self)
            for gone in [
                PlatformPoem.deletedTake, PlatformPoem.deletedComment, PlatformPoem.deletedBlock,
                PlatformPoem.deletedLens, "Platform Poems", "Signal", "The signal holds at amber.",
            ] { #expect(!bytes.contains(gone), "\(gone) is in the file") }
        }
    }

    // MARK: - Tags and the books that hear them

    @Test func aTagIsAdoptedByPathWhereTheLibraryHasIt() throws {
        let data = try withLibrary(seed: 10) { ops, db, _ in try db.workingCopy(try PlatformPoem(ops).post) }
        try withLibrary(seed: 11) { ops, db, _ in
            let poems = try ops.createTag(name: "poems")
            let image = try ops.createTag(name: "image")
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(copy.tagIDs.first == poems.id)
            #expect(try db.read { try Queries.blockTags($0, blockID: copy.blockIDs[2]).map(\.id) } == [image.id])
            #expect(try count(db, "tag") == 3, "poems and image adopted, poems/night minted under poems")
            #expect(try db.fetchString("SELECT parent_id FROM tag WHERE path = 'poems/night'") == poems.id)
        }
    }

    @Test func aLivingBookHearsTheImport() throws {
        let data = try withLibrary(seed: 12) { ops, db, _ in try db.workingCopy(try PlatformPoem(ops).post) }
        try withLibrary(seed: 13) { ops, db, _ in
            let rule = try RuleGrammar.encode(.tag(try ops.createTag(name: "poems").id))
            let joins = try ops.createReading(name: "Joins", kind: .book, querySpec: rule, intakeSeating: .auto)
            let bells = try ops.createReading(name: "Bells", kind: .book, querySpec: rule, intakeSeating: .arrivals)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            func status(_ book: Reading) throws -> String? {
                try db.fetchString(
                    "SELECT status FROM reading_post WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL",
                    [book.id, copy.post.id])
            }
            #expect(try status(joins) == "member")
            #expect(try status(bells) == "arrival")
        }
    }

    @Test func itLandsInTheWingItIsGivenWithThatWingsTags() throws {
        try withLibrary(seed: 14) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            let note = try File.workingCopy(from: try db.workingCopy(poem.post))
            let wing = try ops.createWing(name: "Elsewhere")
            let copy = try ops.importWorkingCopy(note, wingId: wing.id)
            #expect(copy.post.wingId == wing.id)
            #expect(try db.fetchInt(
                "SELECT COUNT(*) FROM tag WHERE wing_id = ? AND deleted_at IS NULL", [wing.id]) == 3)

            let before = try count(db, "container")
            #expect(throws: OperationError.wingNotFound(id: "gone")) {
                try ops.importWorkingCopy(note, wingId: "gone")
            }
            #expect(try count(db, "container") == before)
        }
    }

    // MARK: - One act, one undo

    @Test func undoTakesBackExactlyTheImportAndRedoReturnsTheSameRows() throws {
        try withLibrary(seed: 15) { ops, db, stack in
            let poem = try PlatformPoem(ops)
            let data = try db.workingCopy(poem.post)
            let source = try db.rows(ofNote: poem.post)
            let depth = stack.depth
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(stack.depth == depth + 1)
            #expect(stack.topLabel == "Import")
            let landed = try db.rows(ofNote: copy.post.id)

            for _ in 0..<2 {
                #expect(try stack.undo(with: ops) == "Import")
                let undone = try db.rows(ofNote: copy.post.id)
                // One stamp, on every row that can carry one, and no row added.
                let stamps = Set(undone.filter { $0.key != "commit_point" }.values.flatMap(\.values)
                    .map { $0["deleted_at"] ?? .null })
                #expect(stamps.count == 1 && stamps != [.null])
                #expect(undone.ids == landed.ids)
                #expect(try db.rows(ofNote: poem.post) == source)

                #expect(try stack.redo(with: ops) == "Import")
                #expect(try db.rows(ofNote: copy.post.id).dropping(["updated_at"]) == landed.dropping(["updated_at"]))
            }
            #expect(try texts(db, copy.post.id) == texts(db, poem.post))
        }
    }

    // MARK: - Refused whole, written not at all

    @Test func anInvalidValueWritesNothing() throws {
        try withLibrary(seed: 16) { ops, db, stack in
            var note = try File.workingCopy(from: try db.workingCopy(try PlatformPoem(ops).post))
            note.lenses[0].picks["b3"] = "t99"
            let depth = stack.depth
            try db.clearOutbox()
            #expect(throws: File.Failure.lensPickNotInFile(lens: "l1", block: "b3", take: "t99")) {
                try ops.importWorkingCopy(note)
            }
            #expect(try count(db, "sync_outbox") == 0)
            #expect(stack.depth == depth)
        }
    }

    @Test func exportWritesNoRow() throws {
        try withLibrary(seed: 17) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            let before = try db.rows(ofNote: poem.post)
            try db.clearOutbox()
            let changes = try db.fetchInt("SELECT total_changes()")
            for contents in [File.Contents(), .init(comments: false, history: false)] {
                _ = try db.workingCopy(poem.post, contents)
            }
            #expect(try count(db, "sync_outbox") == 0)
            #expect(try db.fetchInt("SELECT total_changes()") == changes)
            #expect(try db.rows(ofNote: poem.post) == before)
        }
    }

    @Test func onlyALiveNoteHasAWorkingCopy() throws {
        try withLibrary(seed: 18) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            let pool = try ops.createPool(title: "Snippets")
            func copy(_ id: String) throws -> File.Note? { try db.read { try Queries.workingCopy($0, postID: id) } }
            #expect(try copy(pool.id) == nil)
            #expect(try copy("no such note") == nil)
            #expect(try copy(poem.post) != nil)
            try ops.deleteContainer(poem.post)
            #expect(try copy(poem.post) == nil)
        }
    }

    // MARK: - The note's day

    @Test func aNoteWithNoNameAndNoDateCarriesTheDayItIsNamedFor() throws {
        try withLibrary(seed: 19) { ops, db, _ in
            let bare = try ops.createPost()
            try ops.newBlock(in: bare.id, text: "No name.")
            let named = try ops.createPost(title: "Named")
            let day = JournalDay.dayString(from: bare.createdAt, calendar: JournalDay.storeCalendar)
            func carried(_ id: String) throws -> String? {
                try db.read { try Queries.workingCopy($0, postID: id) }?.entryDate
            }
            #expect(try carried(bare.id) == day)
            #expect(try carried(named.id) == nil)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: try db.workingCopy(bare.id)))
            #expect(copy.post.title == nil && copy.post.entryDate == day)
        }
    }

    // MARK: - States a library can hold that a file cannot

    @Test func aChoiceOfADeletedTakeTravelsAsNoChoice() throws {
        try withLibrary(seed: 20) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            // A sync race's state: the slot still names a take that is gone.
            try db.write {
                try $0.execute(
                    sql: "UPDATE container_block SET chosen_variant_id = ? WHERE block_id = ?",
                    arguments: [
                        try String.fetchOne($0, sql: "SELECT id FROM variant WHERE working_text = ?",
                                            arguments: [PlatformPoem.deletedTake]), poem.opening,
                    ])
            }
            let note = try File.workingCopy(from: try db.workingCopy(poem.post))
            #expect(note.blocks[0].chosenTake == nil)
            #expect(try texts(db, try ops.importWorkingCopy(note).post.id) == texts(db, poem.post))
        }
    }

    @Test func aChoiceOfAnArchivedTakeKeepsNamingItAndReadsTheDefault() throws {
        try withLibrary(seed: 21) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            try ops.archiveVariant(poem.c)
            for contents in [File.Contents(), .init(history: false)] {
                let note = try File.workingCopy(from: try db.workingCopy(poem.post, contents))
                #expect((note.blocks[2].chosenTake == nil) == !contents.history)
                #expect(note.blocks[2].shownTake?.text == PlatformPoem.setAside)
                #expect(try texts(db, try ops.importWorkingCopy(note).post.id) == texts(db, poem.post))
            }
        }
    }

    @Test(arguments: [true, false])
    func aBlockWhoseEveryTakeIsArchivedGoesWithTheTakeItShows(history: Bool) throws {
        try withLibrary(seed: 22) { ops, db, _ in
            let poem = try PlatformPoem(ops)
            // Two devices archiving two different last takes, before the repair.
            try db.write {
                try $0.execute(sql: "UPDATE variant SET status = 'archived' WHERE block_id = ?", arguments: [poem.ending])
            }
            let note = try File.workingCopy(from: try db.workingCopy(poem.post, .init(history: history)))
            #expect(note.blocks[2].takes.filter { !$0.archived }.map(\.text) == [PlatformPoem.setAside])
            #expect(note.blocks[2].takes.count == (history ? 5 : 1))
            #expect(try texts(db, try ops.importWorkingCopy(note).post.id) == texts(db, poem.post))
        }
    }

    @Test func aNullCharacterInAFileIsDroppedAndNothingElse() throws {
        try withLibrary(seed: 23) { ops, db, _ in
            let note = File.Note(title: "a\u{0}b", blocks: [
                File.Block(
                    id: "b1", chosenTake: "t1", defaultTake: "t1",
                    takes: [File.Take(id: "t1", text: "before\u{0}after", label: "\u{0}")]),
            ])
            let copy = try ops.importWorkingCopy(note)
            #expect(copy.post.title == "ab")
            #expect(copy.post.baselineLength == "beforeafter".count)
            let take = try #require(try db.read { try Queries.blockFan($0, blockID: copy.blockIDs[0]) }.first)
            #expect(take.workingText == "beforeafter" && take.label == nil)
        }
    }
}
