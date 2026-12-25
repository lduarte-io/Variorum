import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// One paragraph deleted, its delete's reply lost, and the paragraph put back
/// before the next sync, by the real undo entry, on the wire-shaped road. The
/// block is one row of a family (its take, its placement), and its own death
/// takes them; the rule keeps her put-back over each of her own deletes, row
/// by row (`SyncEngine.meetServerRow`).
///
/// What another device did to that family in the gap is where the family and
/// the row part, and each pin says where the words can still be read
/// (`Surface`). The two shapes that cost something are HELD for VX-1436: words
/// the other device had not uploaded, and a delete cut between two upload
/// calls. Holding a block's own delete back instead would lose the second half
/// of a cut she made again (`LostReplyStructuralActTests`).
///
/// The extension below carries the same reading past one paragraph and one
/// put-back: the whole NOTE deleted and put back, the paragraph deleted a
/// second time, and the paragraph's note deleted elsewhere. Each is HELD, under
/// the ticket its comment names.
@Suite("VX-1334 — a paragraph put back after an upload whose reply was lost")
struct LostReplyParagraphTests {
    /// Somewhere a device can show a paragraph's words.
    enum Surface: String, Comparable, Sendable {
        case theNote, aTakeOfTheNotes, itsDeletedTakes, itsDeletedBlocks, itsPreservedOriginals, theTrash

        static func < (lhs: Surface, rhs: Surface) -> Bool { lhs.rawValue < rhs.rawValue }
    }

    /// Every surface on which this device can show exactly these words.
    private func surfaces(showing words: String, of note: String, on client: SyncClient) throws -> [Surface] {
        let now = Date(timeIntervalSince1970: 1_782_864_000 + 10_000)
        return try client.db.read { db in
            var found: Set<Surface> = []
            if try Queries.renderPost(db, containerID: note).contains(where: { $0.text == words }) {
                found.insert(.theNote)
            }
            if try Bool.fetchOne(db, sql: """
                SELECT EXISTS (SELECT 1 FROM variant v
                JOIN block b ON b.id = v.block_id AND b.deleted_at IS NULL
                JOIN container_block cb ON cb.block_id = b.id AND cb.deleted_at IS NULL
                JOIN container c ON c.id = cb.container_id AND c.deleted_at IS NULL
                WHERE c.id = ? AND v.deleted_at IS NULL AND v.working_text = ?)
                """, arguments: [note, words]) == true {
                found.insert(.aTakeOfTheNotes)
            }
            if try Queries.trayTakes(db, postID: note, now: now).contains(where: { $0.text == words }) {
                found.insert(.itsDeletedTakes)
            }
            if try Queries.trayBlocks(db, postID: note, now: now).contains(where: { $0.text == words }) {
                found.insert(.itsDeletedBlocks)
            }
            if try Queries.preservedOriginals(db, postID: note).contains(where: { $0.text == words }) {
                found.insert(.itsPreservedOriginals)
            }
            if try Queries.trash(db, now: now).contains(where: { $0.text == words }) {
                found.insert(.theTrash)
            }
            return found.sorted()
        }
    }

    private func paragraphs(of note: String, on client: SyncClient) throws -> [String] {
        try client.db.read { db in
            try Queries.renderPost(db, containerID: note).map { $0.text ?? "(nothing to show)" }
        }
    }

    /// A note of two synced paragraphs, and the first one's rows in the order
    /// they go up: the block, its take, its placement.
    private func noteOfTwoParagraphs(in world: LostReplyWorld) async throws -> (note: String, first: [RowRef]) {
        let made = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "n", profile: .generic).id
            let first = try ops.newBlock(in: post, text: "One.", at: .end)
            _ = try ops.newBlock(in: post, text: "Two.", at: .end)
            return (post, [
                RowRef(table: "block", id: first.block.id), RowRef.take(first.variant.id),
                RowRef(table: "container_block", id: first.placement.id),
            ])
        }
        try await world.settle()
        return made
    }

    /// Deletes the block by her door, its undo on `undo`.
    private func delete(_ block: RowRef, on client: SyncClient, _ undo: UndoStack) throws {
        try client.with { _, _ in try Operations(undoStack: undo).deleteBlock(block.id) }
    }

    /// ⌥⌘Z, and the paragraph stands in the note again on this device.
    private func putBack(_ note: String, on client: SyncClient, _ undo: UndoStack) throws {
        #expect(try client.with { ops, _ in try undo.undoReporting(with: ops)?.changed } == true)
        #expect(try paragraphs(of: note, on: client) == ["One.", "Two."], "put back")
    }

    private func expectAtRest(_ world: LostReplyWorld) throws {
        for client in world.both {
            #expect(try client.outboxCount() == 0, "\(client.name): an empty outbox")
            #expect(try client.sentRows().isEmpty, "\(client.name): nothing sent is still unheard")
        }
    }

    /// No other device in it: the paragraph stands where it stood, on both.
    @Test(arguments: [NextSync.download, .upload])
    func aParagraphPutBackAfterItsDeleteWentUnheardStands(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let undo = UndoStack()
        let (note, first) = try await noteOfTwoParagraphs(in: world)
        try delete(first[0], on: world.b, undo)
        try await world.upload(landing: first)
        try putBack(note, on: world.b, undo)

        #expect(try await world.sync(next, meeting: first[0]) == 3, "B knew its three deletes")
        #expect(try paragraphs(of: note, on: world.b) == ["One.", "Two."], "after B's next sync")
        try await world.settle()
        for client in world.both {
            #expect(try paragraphs(of: note, on: client) == ["One.", "Two."], "\(client.name)")
            #expect(try world.conflictTakes(on: client) == 0, "\(client.name)")
        }
        try expectAtRest(world)
    }

    /// A has typed in the paragraph and not yet uploaded when it downloads
    /// B's delete: A's words ride down with the take. B then puts the
    /// paragraph back and its rows go up live. A meets a live take with its
    /// own copy dead: the delete A honoured stands on the take, B's words are
    /// rescued into a conflict take and A's own are overwritten on the one row
    /// that held them. The paragraph stands on both devices, reading B's.
    ///
    /// HELD for VX-1436, with the delete's reply lost and with it heard alike:
    /// the pairing is the merge's (a dead local take holding words nobody else
    /// has, against a live server one), and a lost reply is one road to it.
    @Test(arguments: [true, false], [NextSync.round, .upload])
    func wordsTypedElsewhereInAParagraphDeletedAndPutBack(replyHeard: Bool, next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let undo = UndoStack()
        let (note, first) = try await noteOfTwoParagraphs(in: world)
        let take = first[1]
        try world.a.with { ops, _ in try ops.autosave(take.id, text: "One. A's.", charDelta: 5) }
        try delete(first[0], on: world.b, undo)
        if replyHeard {
            #expect(try await world.b.push().accepted == 3)
        } else {
            try await world.upload(landing: first)
        }
        _ = try await world.a.pull()
        #expect(try world.a.db.deletedAt(take.table, take.id) != nil, "A honoured the delete")
        #expect(try world.value("working_text", of: take, on: world.a) == .text("One. A's."), "its words on the dead row")
        #expect(try world.a.outboxContains(take.table, take.id), "and not yet uploaded")
        try putBack(note, on: world.b, undo)

        if replyHeard {
            _ = next == .upload ? try await world.b.push() : try await productionRound(world.b).push
        } else {
            #expect(try await world.sync(next, meeting: first[0]) == 3, "B knew its three deletes")
        }
        #expect(await world.server.currentRow(table: take.table, rowID: take.id)?.isTombstoned == false,
                "the put-back went up before A's words did")
        try await world.settle()
        for client in world.both {
            #expect(try paragraphs(of: note, on: client) == ["One.", "Two."], "\(client.name): the paragraph stands")
            let found = try surfaces(showing: "One. A's.", of: note, on: client)
            withKnownIssue("VX-1436: words typed elsewhere are overwritten when the paragraph's put-back meets them") {
                #expect(!found.isEmpty, "\(client.name): A's words can be read")
            }
        }
        try expectAtRest(world)
    }

    /// The same with A's WHOLE round in the gap: its words go up on the dead
    /// take ahead of the put-back. B's take is dead by A's hand then, so B's
    /// words are rescued into a conflict take, which the note reads, and A's
    /// stay on the take it deleted, where the note's tray and the Trash list
    /// them.
    @Test(arguments: [NextSync.download, .upload])
    func wordsUploadedElsewhereFromAParagraphDeletedAndPutBack(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let undo = UndoStack()
        let (note, first) = try await noteOfTwoParagraphs(in: world)
        let take = first[1]
        try world.a.with { ops, _ in try ops.autosave(take.id, text: "One. A's.", charDelta: 5) }
        try delete(first[0], on: world.b, undo)
        try await world.upload(landing: first)
        _ = try await productionRound(world.a)
        #expect(try world.a.outboxCount() == 0, "A's words went up")
        try putBack(note, on: world.b, undo)

        #expect(try await world.sync(next, meeting: first[0]) == 2, "B's own: the block and the placement, not the take")
        try await world.settle()
        for client in world.both {
            #expect(try paragraphs(of: note, on: client) == ["One.", "Two."], "\(client.name): the paragraph stands")
            #expect(try surfaces(showing: "One. A's.", of: note, on: client) == [.itsDeletedTakes, .theTrash],
                    "\(client.name): A's words")
        }
        try expectAtRest(world)
    }

    /// The delete is cut between two upload calls: the block's own row is the
    /// last of a call that lands with its reply lost, so its take's and its
    /// placement's deletes are never sent. A honours the block's delete, its
    /// cascade takes the other two, and A uploads both dead. B puts the
    /// paragraph back. B's block stands over its own delete; its take and its
    /// placement meet A's deletes, which are not B's, and die. The block is
    /// left alive with no take, so the take is brought back (I10), and with no
    /// place: the paragraph is out of the note.
    ///
    /// HELD for VX-1436. Its words are not lost: they are among the note's
    /// preserved originals, whose Put back places the block again.
    @Test(arguments: [NextSync.download, .upload])
    func aParagraphWhoseDeleteWasCutBetweenTwoUploadCallsAndPutBack(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let undo = UndoStack()
        let (note, first) = try await noteOfTwoParagraphs(in: world)
        try delete(first[0], on: world.b, undo)
        // One row a call: the server applies a call whole or not at all, so
        // the cut can only fall between calls, and the rows of a call never
        // made are not remembered as sent.
        await world.faults.armDropAckOnNextPush()
        await #expect(throws: InjectedNetworkFault.self) { try await world.b.push(batchSize: 1) }
        for (row, version) in zip(first, [2, 1, 1]) {
            #expect(await world.server.currentRow(table: row.table, rowID: row.id)?.syncVersion == version,
                    "\(row.table): only the block's delete landed")
        }
        #expect(try Set(world.b.sentRows().map { $0[1] }) == [first[0].id], "and only it was sent")
        _ = try await productionRound(world.a)
        for row in first.dropFirst() {
            #expect(await world.server.currentRow(table: row.table, rowID: row.id)?.isTombstoned == true,
                    "\(row.table): dead by A's hand")
        }
        try putBack(note, on: world.b, undo)

        #expect(try await world.sync(next, meeting: first[0]) == 1, "B knew the one delete it sent")
        try await world.settle()
        for client in world.both {
            let (found, reads) = (try surfaces(showing: "One.", of: note, on: client), try paragraphs(of: note, on: client))
            #expect(!found.isEmpty, "\(client.name): the words can be read")
            withKnownIssue("VX-1436: a paragraph whose delete was half sent is out of its note after the put-back") {
                #expect(reads == ["One.", "Two."], "\(client.name): the paragraph is in the note, not on \(found)")
            }
        }
        try expectAtRest(world)
    }
}

extension LostReplyParagraphTests {
    /// Whether a savepoint on this device holds exactly these words: the one
    /// place words can be read that `Surface` leaves out.
    private func aSavepointHolds(_ words: String, on client: SyncClient) throws -> Bool {
        try client.db.fetchInt("SELECT COUNT(*) FROM commit_point WHERE text = ?", [words]) != 0
    }

    /// ⇧⌥⌘Z, and the paragraph is out of the note again on this device.
    private func deleteAgain(_ note: String, on client: SyncClient, _ undo: UndoStack) throws {
        #expect(try client.with { ops, _ in try undo.redoReporting(with: ops)?.changed } == true)
        #expect(try paragraphs(of: note, on: client) == ["Two."], "deleted again")
    }

    /// A types in a paragraph both devices hold while B deletes the whole NOTE,
    /// and A's round uploads its words on the take the delete took down, before
    /// B puts the note back.
    ///
    /// With the delete's reply LOST the delete wins on B too
    /// (`isOwnDeleteMeetingAPutBack`). The note's cascade puts B's take down on
    /// the same stamp, and then A's row, which is not B's own, meets it dead
    /// against dead: the text is their only difference, so B's OLDER words ride
    /// (`merge`) and go up over A's. One Put back returns the note without the
    /// words A typed, on both devices. HELD for VX-1440.
    ///
    /// With the reply HEARD the put-back stands: B's take is live when A's row
    /// arrives, so B's words become a conflict take and A's stay on the deleted
    /// one, where the note's tray and the Trash list them.
    @Test(arguments: [true, false], [NextSync.download, .upload])
    func wordsUploadedElsewhereFromANoteDeletedAndPutBack(replyHeard: Bool, next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let (note, family) = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "kept", profile: .generic)
            let minted = try ops.newBlock(in: post.id, text: "One.", at: .end)
            return (RowRef.note(post.id), [
                RowRef.note(post.id), RowRef(table: "block", id: minted.block.id),
                RowRef.take(minted.variant.id), RowRef(table: "container_block", id: minted.placement.id),
            ])
        }
        let take = family[2]
        try await world.settle()
        try world.a.with { ops, _ in try ops.autosave(take.id, text: "One. A's.", charDelta: 5) }
        try world.b.with { ops, _ in try ops.deleteContainer(note.id) }
        if replyHeard {
            #expect(try await world.b.push().accepted == family.count)
        } else {
            try await world.upload(landing: family)
        }
        _ = try await productionRound(world.a)
        #expect(try world.a.outboxCount() == 0, "A's words went up")
        #expect(try await world.serverText(of: take, "working_text") == "One. A's.", "on the take the delete took down")
        try world.b.with { ops, _ in try ops.restoreContainer(note.id) }

        #expect(try await world.sync(next, meeting: note) == (replyHeard ? 0 : 2),
                "with the reply lost, B's own: the block and the placement; never the note, nor A's take")
        try await world.settle()
        for client in world.both {
            #expect(try (client.db.deletedAt("container", note.id) == nil) == replyHeard,
                    "\(client.name): the put-back stands only over a delete whose reply came")
        }
        if !replyHeard {
            try world.b.with { ops, _ in try ops.restoreContainer(note.id) }
            try await world.settle()
        }
        for client in world.both {
            #expect(try client.db.deletedAt("container", note.id) == nil, "\(client.name): the note stands")
            let found = try surfaces(showing: "One. A's.", of: note.id, on: client)
            if replyHeard {
                #expect(found == [.itsDeletedTakes, .theTrash], "\(client.name): A's words")
            } else {
                let saved = try aSavepointHolds("One. A's.", on: client)
                let reads = try paragraphs(of: note.id, on: client)
                withKnownIssue("VX-1440: words uploaded elsewhere are overwritten when their note's put-back gives way") {
                    #expect(!found.isEmpty || saved,
                            "\(client.name): A's words can be read after one Put back; the note reads \(reads)")
                }
            }
        }
        try expectAtRest(world)
    }

    /// One paragraph deleted, put back and deleted AGAIN before B's next sync,
    /// A having typed in it and uploaded in between. B's first deletes of the
    /// block and the placement come back as its own, so her second delete
    /// stands on both; the take comes back by A's hand and lands on the FIRST
    /// delete's stamp. The next ⌥⌘Z revives what lies on the second: a live
    /// block, in its place, with no live take, until a later download brings
    /// its take back (I10).
    ///
    /// HELD for VX-1436.
    @Test(arguments: [NextSync.download, .upload])
    func aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let undo = UndoStack()
        let (note, first) = try await noteOfTwoParagraphs(in: world)
        let (block, take) = (first[0], first[1])
        try world.a.with { ops, _ in try ops.autosave(take.id, text: "One. A's.", charDelta: 5) }
        try delete(block, on: world.b, undo)
        try await world.upload(landing: first)
        _ = try await productionRound(world.a)
        #expect(try world.a.outboxCount() == 0, "A's words went up")
        try putBack(note, on: world.b, undo)
        try deleteAgain(note, on: world.b, undo)

        #expect(try await world.sync(next, meeting: block) == 2, "B's own: the block and the placement, not the take")
        try await world.settle()
        #expect(try world.b.with { ops, _ in try undo.undoReporting(with: ops)?.changed } == true)
        #expect(try world.b.db.deletedAt(block.table, block.id) == nil, "the block is back")
        let liveTakes = try world.b.db.fetchInt(
            "SELECT COUNT(*) FROM variant WHERE block_id = ? AND deleted_at IS NULL AND status = 'active'", [block.id])
        let reads = try paragraphs(of: note, on: world.b)
        withKnownIssue("VX-1436: a paragraph deleted twice comes back from ⌥⌘Z as a live block with no live take") {
            #expect(liveTakes == 1, "the block has its take at once; the note reads \(reads)")
        }
        try await world.settle()
        for client in world.both {
            #expect(try paragraphs(of: note, on: client) == ["One.", "Two."], "\(client.name): once a download has run")
        }
        try expectAtRest(world)
    }

    /// B puts a paragraph back while A deletes the whole NOTE, and B UPLOADS
    /// first. The note's own row is not in that upload (deleting and restoring
    /// a paragraph does not stamp it), so there is no parent to put off
    /// (`refusalMustWait`): the paragraph's three rows are known for B's own
    /// and go up live. The next download lands the note's delete, whose cascade
    /// takes them, and their own live echoes behind it bring the block and the
    /// take back, alive on no surface under a note in the Trash; the placement
    /// joins its note's stamp.
    ///
    /// HELD for VX-1437, on the two rows that end alive. One Put back of the
    /// note shows both paragraphs.
    @Test func aParagraphPutBackWhileItsNoteWasDeletedElsewhere() async throws {
        let world = try LostReplyWorld(.upload)
        let undo = UndoStack()
        let (note, first) = try await noteOfTwoParagraphs(in: world)
        try delete(first[0], on: world.b, undo)
        try await world.upload(landing: first)
        try putBack(note, on: world.b, undo)
        try world.a.with { ops, _ in try ops.deleteContainer(note) }
        _ = try await productionRound(world.a)
        #expect(try world.a.outboxCount() == 0, "the note's delete went up")
        let stamp = try #require(try world.a.db.deletedAt("container", note))

        #expect(try await world.sync(.upload, meeting: first[0]) == 3, "B knew its three deletes")
        for row in first {
            #expect(await world.server.currentRow(table: row.table, rowID: row.id)?.isTombstoned == false,
                    "\(row.table): it went up live, ahead of the note's delete")
        }
        try await world.settle()
        for client in world.both {
            for row in [RowRef.note(note), first[2]] {
                #expect(try client.db.deletedAt(row.table, row.id) == stamp, "\(client.name): \(row.table), with its note")
            }
            for row in first.prefix(2) {
                let deletedAt = try client.db.deletedAt(row.table, row.id)
                withKnownIssue("VX-1437: a paragraph put back lives on no surface under a note deleted elsewhere") {
                    #expect(deletedAt == stamp, "\(client.name): the paragraph's \(row.table), with its note")
                }
            }
        }
        try world.b.with { ops, _ in try ops.restoreContainer(note) }
        try await world.settle()
        for client in world.both {
            #expect(try paragraphs(of: note, on: client) == ["One.", "Two."], "\(client.name): one Put back")
        }
        try expectAtRest(world)
    }
}
