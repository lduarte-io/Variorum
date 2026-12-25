import Foundation
import GRDB
import Testing
@testable import VariorumCore

// The edges of VX-1334's rule (`SyncEngine.meetServerRow`;
// `notes/plans/fixes/vx-1334-lost-reply-change.md` §3.6), on the wire-shaped
// road: what each of its conditions holds back, and what the rule gives
// across another device's edit, a closed store and a copied library.

/// The rows the rule does NOT keep over: content that came back by another
/// device's hand, a row still as it was sent, her delete of a note, a book or
/// a tag (with the order its family is judged in), and every edit another
/// device made in the gap. Beside them, a note she deleted AGAIN after putting
/// it back: her second delete is kept over the first, which leaves her where a
/// reply that came would have.
extension LostReplyStandingRuleTests {
    /// Content identical to a sending is not proof: another device changed the
    /// setting B set and changed it back, so the row stands two versions past
    /// where B's upload could have landed. Its value wins on both devices, as
    /// for any two devices changing one row (VX-1279).
    @Test(arguments: [NextSync.download, .upload])
    func aSettingChangedAndChangedBackElsewhereStillWins(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let setting = RowRef(table: "setting", id: "receipt_style")
        try world.b.with { ops, _ in try ops.setReceiptStyle(.quiet) }
        try await world.settle()
        try world.b.with { ops, _ in try ops.setReceiptStyle(.toast) }
        try await world.upload(landing: [setting])
        let sent = try #require(try world.b.syncRow(setting.table, setting.id))

        _ = try await world.a.pull()
        for style in [ReceiptStyle.off, .toast] {
            try world.a.with { ops, _ in try ops.setReceiptStyle(style) }
            _ = try await world.a.push()
        }
        #expect(await world.server.currentRow(table: setting.table, rowID: setting.id)?.contentDigest
            == sent.contentDigest, "the server holds the very bytes B sent, by A's hand")
        try world.b.with { ops, _ in try ops.setReceiptStyle(.quiet) }

        #expect(try await world.sync(next, meeting: setting) == 0, "two steps past B's version: not B's upload")
        #expect(try world.value("value", of: setting, on: world.b) == .text("toast"))
        try await world.settle()
        for client in world.both {
            #expect(try world.value("value", of: setting, on: client) == .text("toast"), "\(client.name)")
        }
    }

    /// The same for a pin: B unpins a note in a book, unheard; A pins it and
    /// unpins it again; B pins it. A's unpinned row stands.
    @Test(arguments: [NextSync.download, .upload])
    func aPinPutOnAndTakenOffElsewhereStillWins(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let (note, book, membership) = try world.b.with { ops, _ in
            let note = try ops.createPost(title: "n", profile: .generic).id
            let book = try ops.createReading(name: "book", kind: .book).id
            let membership = try ops.addPostToReading(note, to: book).id
            try ops.setMembershipPinned(note, in: book, pinned: true)
            return (note, book, RowRef(table: "reading_post", id: membership))
        }
        try await world.settle()
        try world.b.with { ops, _ in try ops.setMembershipPinned(note, in: book, pinned: false) }
        try await world.upload(landing: [membership])
        let sent = try #require(try world.b.syncRow(membership.table, membership.id))

        _ = try await world.a.pull()
        for pinned in [true, false] {
            try world.a.with { ops, _ in try ops.setMembershipPinned(note, in: book, pinned: pinned) }
            _ = try await world.a.push()
        }
        #expect(await world.server.currentRow(table: membership.table, rowID: membership.id)?.contentDigest
            == sent.contentDigest, "the server holds the very bytes B sent, by A's hand")
        try world.b.with { ops, _ in try ops.setMembershipPinned(note, in: book, pinned: true) }

        #expect(try await world.sync(next, meeting: membership) == 0, "two steps past B's version: not B's upload")
        #expect(try world.value("pinned_at", of: membership, on: world.b) == .null)
        try await world.settle()
        for client in world.both {
            #expect(try world.value("pinned_at", of: membership, on: client) == .null, "\(client.name)")
        }
    }

    /// A fold's survivor and its retired copy go up together and the reply is
    /// lost; B changes neither. Each comes back as B still holds it, and that
    /// landing is what the fold's colour rule waits for: with the survivor
    /// out of the outbox, the retired copy's colour is spent, so when she
    /// clears the survivor's colour nothing carries it back. Only B's rounds
    /// run in between; the other device is asleep.
    @Test func aFoldWhoseUploadWentUnheardStillSpendsTheRetiredCopysColour() async throws {
        let world = try LostReplyWorld(clocksAheadBy: (a: 1000, b: 0))
        try await world.settle()
        let copy = try world.a.with { ops, _ in
            let tag = try ops.createTag(name: "ideas")
            try ops.setTagColor(tag.id, .token(.moss))
            return RowRef(table: "tag", id: tag.id)
        }
        _ = try await world.a.push()
        let survivor = RowRef(
            table: "tag", id: try world.b.with { ops, _ in try ops.createTag(name: "ideas").id })
        _ = try await world.b.pull()
        #expect(try foldPointer(world.b, copy.id) == survivor.id, "B's copy is the earlier-created: it keeps")
        #expect(try tagColour(world.b, survivor.id) == "moss", "and took the colour")
        try await world.upload(landing: [survivor, copy])

        let round = try await productionRound(world.b)
        #expect(round.pull.merged >= 2, "both came back")
        #expect(round.pull.ownUploadsKept + round.push.ownUploadsKept == 0, "with nothing to keep over them")
        #expect(try tagColour(world.b, copy.id) == nil, "the retired copy's colour is spent")
        try world.b.with { ops, _ in try ops.setTagColor(survivor.id, nil) }
        for _ in 0..<2 { _ = try await productionRound(world.b) }
        #expect(try tagColour(world.b, survivor.id) == nil, "her clearing stands on B's own rounds")
        try await world.settle()
        for client in world.both {
            #expect(try tagColour(client, survivor.id) == nil, "\(client.name): her clearing stands")
            #expect(try tagColour(client, copy.id) == nil, "\(client.name)")
        }
    }

    // MARK: Her delete

    /// Whether a paragraph typed into a note can still be reached: live in the
    /// note, a row of its own in the Trash or the note's tray, or dead
    /// together with the note on one stamp, where the note's Put back
    /// returns it.
    private func canBeReached(_ block: String, in note: String, on client: SyncClient) throws -> Bool {
        let now = Date(timeIntervalSince1970: 1_782_864_000 + 10_000)
        return try client.db.read { db in
            let live = try Bool.fetchOne(db, sql: """
                SELECT EXISTS (SELECT 1 FROM container_block cb
                JOIN block b ON b.id = cb.block_id AND b.deleted_at IS NULL
                JOIN container c ON c.id = cb.container_id AND c.deleted_at IS NULL
                WHERE cb.block_id = ? AND cb.container_id = ? AND cb.deleted_at IS NULL)
                """, arguments: [block, note]) ?? false
            let deadWithTheNote = try Bool.fetchOne(db, sql: """
                SELECT EXISTS (SELECT 1 FROM container_block cb
                JOIN block b ON b.id = cb.block_id
                JOIN container c ON c.id = cb.container_id AND c.deleted_at IS NOT NULL
                WHERE cb.block_id = ? AND cb.container_id = ?
                  AND b.deleted_at = c.deleted_at AND cb.deleted_at = c.deleted_at)
                """, arguments: [block, note]) ?? false
            let ownRow = try Queries.trash(db, now: now).contains { $0.id == block }
            let inTheTray = try Queries.trayBlocks(db, postID: note, now: now).contains { $0.blockID == block }
            return live || deadWithTheNote || ownRow || inTheTray
        }
    }

    /// A types a paragraph into a note, unsynced, while B deletes the note and
    /// puts it back before its next sync; A's round in between honours the
    /// delete, and its cascade takes the paragraph. With the delete's reply
    /// LOST the delete wins on B too (P-1334-1), so the note lies whole in
    /// the Trash with the paragraph in it. With the reply HEARD the put-back
    /// stands and the paragraph is left dead under a live note, on no
    /// surface: that hole is VX-1407's, held here.
    @Test(arguments: [true, false])
    func aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack(replyHeard: Bool) async throws {
        let world = try LostReplyWorld()
        let (note, family) = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "kept", profile: .generic)
            let minted = try ops.newBlock(in: post.id, text: "Its words.", at: .end)
            return (RowRef.note(post.id), [
                RowRef.note(post.id), RowRef(table: "block", id: minted.block.id),
                RowRef.take(minted.variant.id), RowRef(table: "container_block", id: minted.placement.id),
            ])
        }
        try await world.settle()
        let typed = try world.a.with { ops, _ in
            try ops.newBlock(in: note.id, text: "Typed on the other device.", at: .end).block.id
        }
        try world.b.with { ops, _ in try ops.deleteContainer(note.id) }
        if replyHeard {
            #expect(try await world.b.push().accepted == family.count)
        } else {
            try await world.upload(landing: family)
        }
        _ = try await productionRound(world.a)
        #expect(try world.a.db.deletedAt("block", typed) == world.a.db.deletedAt("container", note.id),
                "A honoured the delete, the paragraph with it")
        try world.b.with { ops, _ in try ops.restoreContainer(note.id) }

        try await world.settle()
        for client in world.both {
            #expect(try (client.db.deletedAt("container", note.id) == nil) == replyHeard,
                    "\(client.name): the put-back stands only over a delete whose reply came")
            let reached = try canBeReached(typed, in: note.id, on: client)
            if replyHeard {
                withKnownIssue("VX-1407: a paragraph typed elsewhere is on no surface after a delete and a put-back") {
                    #expect(reached, "\(client.name): the paragraph can be reached")
                }
            } else {
                #expect(reached, "\(client.name): the paragraph can be reached")
            }
        }
    }

    // MARK: Her delete, a put-back, and a second delete

    /// A synced note of one paragraph: its own row, then the block, the take
    /// and the placement, in the order they go up.
    private func aSyncedNote(in world: LostReplyWorld) async throws -> (note: RowRef, family: [RowRef]) {
        let family = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "kept", profile: .generic)
            let minted = try ops.newBlock(in: post.id, text: "Its words.", at: .end)
            return [
                RowRef.note(post.id), RowRef(table: "block", id: minted.block.id),
                RowRef.take(minted.variant.id), RowRef(table: "container_block", id: minted.placement.id),
            ]
        }
        try await world.settle()
        return (family[0], family)
    }

    /// The first script above, its reply lost, with one act more: B deletes
    /// the note AGAIN before its next sync. The local row is dead then, so
    /// `isOwnDeleteMeetingAPutBack` does not see it: B's first delete comes
    /// back as its own upload and the second stands, on its own stamp. A's
    /// paragraph went down with the first and stays on that stamp, so it is on
    /// no surface while the note lies in the Trash, and one Put back of the
    /// note does not return it.
    ///
    /// HELD for VX-1407, whose repair follows a note's past deletes. A reply
    /// that came leaves the same two stamps.
    @Test(arguments: [NextSync.download, .upload])
    func aParagraphTypedElsewhereWhileTheNoteWasDeletedPutBackAndDeletedAgain(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let (note, family) = try await aSyncedNote(in: world)
        let typed = try world.a.with { ops, _ in
            try ops.newBlock(in: note.id, text: "Typed on the other device.", at: .end).block.id
        }
        try world.b.with { ops, _ in try ops.deleteContainer(note.id) }
        try await world.upload(landing: family)
        _ = try await productionRound(world.a)
        #expect(try world.a.db.deletedAt("block", typed) == world.a.db.deletedAt("container", note.id),
                "A honoured the first delete, the paragraph with it")
        try world.b.with { ops, _ in
            try ops.restoreContainer(note.id)
            try ops.deleteContainer(note.id)
        }

        #expect(try await world.sync(next, meeting: note) == family.count, "B knew its first delete, row by row")
        try await world.settle()
        for client in world.both {
            let reached = try canBeReached(typed, in: note.id, on: client)
            withKnownIssue("VX-1407: a paragraph typed elsewhere is on no surface after a second delete of its note") {
                #expect(reached, "\(client.name): the paragraph can be reached")
            }
        }
        try world.b.with { ops, _ in try ops.restoreContainer(note.id) }
        try await world.settle()
        for client in world.both {
            let reads = try paragraphs(of: note, on: client)
            withKnownIssue("VX-1407: one Put back of a note deleted twice leaves another device's paragraph behind") {
                #expect(reads == ["Its words.", "Typed on the other device."], "\(client.name): one Put back")
            }
        }
    }

    /// The same two deletes by B, the first cut after the note's own row: one
    /// row a call, the first call's reply lost, the rest never sent. A honours
    /// the note's delete and uploads its family dead by its own cascade. B's
    /// second delete stands on the note's row alone; the family's rows are A's
    /// writing, not B's, and land on the first stamp. One Put back of the note
    /// returns it EMPTY.
    ///
    /// HELD for VX-1407.
    @Test(arguments: [NextSync.download, .upload])
    func aNoteDeletedAgainAfterOnlyItsOwnRowsDeleteWentUp(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let (note, family) = try await aSyncedNote(in: world)
        try world.b.with { ops, _ in try ops.deleteContainer(note.id) }
        await world.faults.armDropAckOnNextPush()
        await #expect(throws: InjectedNetworkFault.self) { try await world.b.push(batchSize: 1) }
        for row in family {
            #expect(await world.server.currentRow(table: row.table, rowID: row.id)?.isTombstoned == (row == note),
                    "\(row.table): only the note's own delete landed")
        }
        #expect(try Set(world.b.sentRows().map { $0[1] }) == [note.id], "and only it was sent")
        _ = try await productionRound(world.a)
        for row in family.dropFirst() {
            #expect(await world.server.currentRow(table: row.table, rowID: row.id)?.isTombstoned == true,
                    "\(row.table): dead by A's hand")
        }
        try world.b.with { ops, _ in
            try ops.restoreContainer(note.id)
            try ops.deleteContainer(note.id)
        }

        #expect(try await world.sync(next, meeting: note) == 1, "B knew the one delete it sent")
        try await world.settle()
        try world.b.with { ops, _ in try ops.restoreContainer(note.id) }
        try await world.settle()
        for client in world.both {
            #expect(try client.db.deletedAt("container", note.id) == nil, "\(client.name): the note is back")
            let reads = try paragraphs(of: note, on: client)
            withKnownIssue("VX-1407: one Put back of a note whose first delete was half sent returns it empty") {
                #expect(reads == ["Its words."], "\(client.name): the note's own words read in it")
            }
        }
    }

    /// What keeping her second delete protects, no other device in it: she
    /// types a NEW paragraph between the put-back and the second delete. It
    /// was never sent, so it can only be on the second stamp. With the note
    /// kept there too the family is whole in the Trash, and one Put back
    /// returns the paragraph with the rest; moved back to the first stamp, the
    /// note would come back without it.
    @Test(arguments: [NextSync.download, .upload])
    func aParagraphTypedBetweenThePutBackAndASecondDeleteComesBackWithTheNote(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let (note, family) = try await aSyncedNote(in: world)
        try world.b.with { ops, _ in try ops.deleteContainer(note.id) }
        try await world.upload(landing: family)
        let typed = try world.b.with { ops, _ in
            try ops.restoreContainer(note.id)
            let minted = try ops.newBlock(in: note.id, text: "Typed after the put-back.", at: .end)
            try ops.deleteContainer(note.id)
            return [
                RowRef(table: "block", id: minted.block.id), RowRef.take(minted.variant.id),
                RowRef(table: "container_block", id: minted.placement.id),
            ]
        }
        let stamp = try #require(try world.b.db.deletedAt("container", note.id))

        #expect(try await world.sync(next, meeting: note) == family.count, "B knew its first delete, row by row")
        try await world.settle()
        for client in world.both {
            for row in family + typed {
                #expect(try client.db.deletedAt(row.table, row.id) == stamp,
                        "\(client.name): \(row.table), on her second delete's stamp")
            }
        }
        try world.b.with { ops, _ in try ops.restoreContainer(note.id) }
        try await world.settle()
        for client in world.both {
            #expect(try paragraphs(of: note, on: client) == ["Its words.", "Typed after the put-back."],
                    "\(client.name): one Put back")
            #expect(try client.outboxCount() == 0, "\(client.name)")
            #expect(try client.sentRows().isEmpty, "\(client.name)")
        }
    }

    // MARK: Her delete of a note's first upload, of a book and of a tag

    /// A note made and deleted before it was ever synced: its FIRST upload is
    /// its delete, so B holds it at version 0. The reply is lost, she puts the
    /// note back and types on. The download lands the delete; the upload alone
    /// is refused and put off, what was sent still remembered, until a
    /// download lands it. Either way the delete wins, the family is whole in
    /// the Trash on both devices, and one Put back returns it (P-1334-1).
    ///
    /// Only the note's own row takes the merge. Its landing takes the block,
    /// the take and the placement down again on the delete's stamp, so their
    /// own rows then meet local ones that are dead alike and changed since:
    /// those stand, and the words she typed after the put-back go down with
    /// the family and come back with it.
    @Test(arguments: [NextSync.download, .upload])
    func aPutBackOfANoteWhoseFirstUploadWasItsDelete(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        try await world.settle()
        let (note, family) = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "brief", profile: .generic)
            let minted = try ops.newBlock(in: post.id, text: "Its words.", at: .end)
            try ops.deleteContainer(post.id)
            return (RowRef.note(post.id), [
                RowRef.note(post.id), RowRef(table: "block", id: minted.block.id),
                RowRef.take(minted.variant.id), RowRef(table: "container_block", id: minted.placement.id),
            ])
        }
        try await world.upload(landing: family)
        let stamp = try #require(try world.b.db.deletedAt("container", note.id))
        let take = family[2]
        try world.b.with { ops, _ in
            try ops.restoreContainer(note.id)
            try ops.autosave(take.id, text: "Its words, and more.", charDelta: 10)
        }

        let kept = try await world.sync(next, meeting: note)
        #expect(kept == (next == .upload ? 0 : 3), "the block, the take and the placement; never the note")
        if next == .upload {
            #expect(try world.b.db.deletedAt("container", note.id) == nil, "put off: nothing landed")
            #expect(try Set(world.b.sentRows().map { $0[1] }) == Set(family.map(\.id)),
                    "and its outcome is still unknown")
        }
        try await world.settle()
        for client in world.both {
            for row in family {
                #expect(try client.db.deletedAt(row.table, row.id) == stamp, "\(client.name): \(row.table)")
            }
        }
        try world.b.with { ops, _ in try ops.restoreContainer(note.id) }
        try await world.settle()
        for client in world.both {
            for row in family {
                #expect(try client.db.deletedAt(row.table, row.id) == nil, "\(client.name): one Put back, \(row.table)")
            }
            #expect(try world.value("working_text", of: take, on: client) == .text("Its words, and more."),
                    "\(client.name): the words typed after the put-back")
            #expect(try world.conflictTakes(on: client) == 0, "\(client.name)")
        }
    }

    /// The same note by the UPLOAD alone, read where it matters: on the
    /// server, before any download. Every row of the family is refused and put
    /// off (`refusalMustWait`), the block, the take and the placement too,
    /// though each comes back as B sent it: known for B's own, they would go up
    /// live while the note's delete had not landed here, live children under a
    /// note the server still holds dead. A device that downloads in between
    /// meets the note deleted, whole.
    @Test func aPutBackNotesChildrenNeverReachTheServerAheadOfItsOwnDelete() async throws {
        let world = try LostReplyWorld(.upload)
        try await world.settle()
        let (note, family) = try world.b.with { ops, _ in
            let note = RowRef.note(try ops.createPost(title: "brief", profile: .generic).id)
            var family = [note]
            for words in ["One.", "Two."] {
                let minted = try ops.newBlock(in: note.id, text: words, at: .end)
                family += [
                    RowRef(table: "block", id: minted.block.id), RowRef.take(minted.variant.id),
                    RowRef(table: "container_block", id: minted.placement.id),
                ]
            }
            try ops.deleteContainer(note.id)
            return (note, family)
        }
        try await world.upload(landing: family)
        let stamp = try #require(try world.b.db.deletedAt("container", note.id))
        try world.b.with { ops, _ in try ops.restoreContainer(note.id) }

        #expect(try await world.sync(.upload, meeting: note) == 0, "nothing kept, nothing landed: all put off")
        for row in family {
            let held = await world.server.currentRow(table: row.table, rowID: row.id)
            #expect(held?.isTombstoned == true && held?.syncVersion == 1,
                    "\(row.table): the server holds what the unheard upload landed, and nothing since")
            #expect(try world.b.db.deletedAt(row.table, row.id) == nil, "\(row.table): B has it put back")
        }
        _ = try await world.a.pull()
        for row in family {
            #expect(try world.a.db.deletedAt(row.table, row.id) == stamp, "A, in between: \(row.table)")
        }

        try await world.settle()
        for client in world.both {
            for row in family {
                #expect(try client.db.deletedAt(row.table, row.id) == stamp,
                        "\(client.name): \(row.table), in the Trash with its note")
            }
        }
        try world.b.with { ops, _ in try ops.restoreContainer(note.id) }
        try await world.settle()
        for client in world.both {
            for row in family {
                #expect(try client.db.deletedAt(row.table, row.id) == nil, "\(client.name): one Put back, \(row.table)")
            }
        }
    }

    /// The same note once more, and after the put-back she types a NEW
    /// paragraph in it. The note's own row is put off, but the paragraph's
    /// rows were never on the server, so nothing refuses them: they go up live
    /// and leave the queue. The next download lands the note's delete, whose
    /// cascade takes them, and then brings their own live rows back, clean
    /// here, and the block and the take live again on no surface; the
    /// placement joins its note's stamp.
    ///
    /// HELD for VX-1437, on the two rows that end alive. One Put back of the
    /// note shows the paragraph again.
    @Test func aParagraphTypedInAPutBackNoteBeforeItsDeleteHasLanded() async throws {
        let world = try LostReplyWorld(.upload)
        try await world.settle()
        let (note, family) = try world.b.with { ops, _ in
            let note = RowRef.note(try ops.createPost(title: "brief", profile: .generic).id)
            let minted = try ops.newBlock(in: note.id, text: "One.", at: .end)
            try ops.deleteContainer(note.id)
            return (note, [
                note, RowRef(table: "block", id: minted.block.id), RowRef.take(minted.variant.id),
                RowRef(table: "container_block", id: minted.placement.id),
            ])
        }
        try await world.upload(landing: family)
        let stamp = try #require(try world.b.db.deletedAt("container", note.id))
        let (block, take, placement) = try world.b.with { ops, _ in
            try ops.restoreContainer(note.id)
            let minted = try ops.newBlock(in: note.id, text: "New words.", at: .end)
            return (RowRef(table: "block", id: minted.block.id), RowRef.take(minted.variant.id),
                    RowRef(table: "container_block", id: minted.placement.id))
        }

        #expect(try await world.sync(.upload, meeting: note) == 0, "the note and its old paragraph: all put off")
        for row in [block, take, placement] {
            #expect(await world.server.currentRow(table: row.table, rowID: row.id)?.isTombstoned == false,
                    "\(row.table): the new paragraph's row went up live")
        }
        try await world.settle()
        for client in world.both {
            for row in family + [placement] {
                #expect(try client.db.deletedAt(row.table, row.id) == stamp, "\(client.name): \(row.table), with its note")
            }
            for row in [block, take] {
                let deletedAt = try client.db.deletedAt(row.table, row.id)
                withKnownIssue("VX-1437: a paragraph typed after the put-back lives on no surface under a note in the Trash") {
                    #expect(deletedAt == stamp, "\(client.name): the new paragraph's \(row.table), with its note")
                }
            }
        }
        try world.b.with { ops, _ in try ops.restoreContainer(note.id) }
        try await world.settle()
        for client in world.both {
            #expect(try paragraphs(of: note, on: client) == ["One.", "New words."], "\(client.name): one Put back")
        }
    }

    /// The words a note or a snippets group shows, paragraph by paragraph.
    private func paragraphs(of home: RowRef, on client: SyncClient) throws -> [String?] {
        try client.db.read { db in try Queries.renderPost(db, containerID: home.id).map(\.text) }
    }

    /// The same order for a paragraph synced long ago: she makes a note, or a
    /// snippets group, moves the paragraph into it and deletes it, all before
    /// a sync; the reply is lost; she puts it back; the UPLOAD comes first.
    /// The new home's own row is put off at version 0, and that alone holds
    /// back the paragraph's rows, which stand at version 1
    /// (`refusalMustWait`): known for B's own, they would go up live ahead of
    /// the delete, and at rest the block and the take would be alive on no
    /// surface under a home in the Trash.
    @Test(arguments: [ContainerKind.post, .pool])
    func aSyncedParagraphNeverReachesTheServerAheadOfItsNewHomesOwnDelete(kind: ContainerKind) async throws {
        let world = try LostReplyWorld(.upload)
        let (block, paragraph) = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "old", profile: .generic).id
            let minted = try ops.newBlock(in: post, text: "Moved words.", at: .end)
            return (minted.block.id, [
                RowRef(table: "block", id: minted.block.id), RowRef.take(minted.variant.id),
                RowRef(table: "container_block", id: minted.placement.id),
            ])
        }
        try await world.settle()
        let home = try world.b.with { ops, _ in
            let home = switch kind {
            case .post: try ops.createPost(title: "new", profile: .generic).id
            case .pool: try ops.createPool(title: "new").id
            }
            try ops.moveBlock(block, to: home)
            try ops.deleteContainer(home)
            return RowRef.note(home)
        }
        let family = [home] + paragraph
        try await world.upload(landing: family)
        let stamp = try #require(try world.b.db.deletedAt("container", home.id))
        try world.b.with { ops, _ in try ops.restoreContainer(home.id) }

        #expect(try await world.sync(.upload, meeting: home) == 0, "nothing kept, nothing landed: all put off")
        for row in family {
            let held = await world.server.currentRow(table: row.table, rowID: row.id)
            #expect(held?.isTombstoned == true && held?.syncVersion == (row == home ? 1 : 2),
                    "\(row.table): the server holds what the unheard upload landed, and nothing since")
            #expect(try world.b.db.deletedAt(row.table, row.id) == nil, "\(row.table): B has it put back")
        }
        #expect(try Set(world.b.sentRows().map { $0[1] }) == Set(family.map(\.id)), "what was sent still stands")

        try await world.settle()
        for client in world.both {
            for row in family {
                #expect(try client.db.deletedAt(row.table, row.id) == stamp,
                        "\(client.name): \(row.table), in the Trash with its home")
            }
            #expect(try client.outboxCount() == 0, "\(client.name)")
            #expect(try client.sentRows().isEmpty, "\(client.name)")
        }
        try world.b.with { ops, _ in try ops.restoreContainer(home.id) }
        try await world.settle()
        for client in world.both {
            #expect(try paragraphs(of: home, on: client) == ["Moved words."], "\(client.name): one Put back")
        }
    }

    /// What a book shows, by the book's own read.
    private func entries(of book: RowRef, on client: SyncClient) throws -> [Queries.ReadingEntry] {
        try client.db.read { db in try Queries.assembleReading(db, readingID: book.id) }
    }

    /// Her delete of a BOOK, unheard, then a put-back, while A files one more
    /// note into it, not yet uploaded; A's round in between honours the delete
    /// and its cascade takes the new membership. Her delete of the book's own
    /// row wins over the put-back, as a note's does (P-1334-1): the book is
    /// whole in the Trash on one stamp, its chapter and both memberships with
    /// it, and one Put back returns all of it, A's note included. Kept over
    /// instead, the book would stand without the note A filed.
    ///
    /// Only the chapter's row is known for B's own with a change to keep: the
    /// put-back stamped it. The first membership comes back as it was sent.
    @Test(arguments: [NextSync.download, .upload])
    func aBookPutBackAfterItsDeleteWentUnheardIsWholeInTheTrash(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let (first, second, book, chapter, membership) = try world.b.with { ops, _ in
            let first = try ops.createPost(title: "first", profile: .generic).id
            let second = try ops.createPost(title: "second", profile: .generic).id
            let book = try ops.createReading(name: "book", kind: .book).id
            let chapter = try ops.createSection(in: book, name: "One").id
            let membership = try ops.addPostToReading(first, to: book).id
            try ops.assignPostToSection(first, in: book, section: chapter)
            return (first, second, RowRef(table: "reading", id: book), RowRef(table: "reading_section", id: chapter),
                    RowRef(table: "reading_post", id: membership))
        }
        try await world.settle()
        try world.b.with { ops, _ in _ = try ops.deleteReading(book.id) }
        try await world.upload(landing: [book, chapter, membership])
        let stamp = try #require(try world.b.db.deletedAt(book.table, book.id))
        let filed = RowRef(
            table: "reading_post",
            id: try world.a.with { ops, _ in try ops.addPostToReading(second, to: book.id).id })
        _ = try await productionRound(world.a)
        let family = [book, chapter, membership, filed]
        for row in family {
            #expect(try world.a.db.deletedAt(row.table, row.id) == stamp, "A honoured the delete: \(row.table)")
        }
        try world.b.with { ops, _ in try ops.restoreReading(book.id) }

        #expect(try await world.sync(next, meeting: book) == 1, "the chapter; never the book")
        try await world.settle()
        for client in world.both {
            for row in family {
                #expect(try client.db.deletedAt(row.table, row.id) == stamp,
                        "\(client.name): \(row.table) \(row.id), in the Trash with its book")
            }
        }
        try world.b.with { ops, _ in try ops.restoreReading(book.id) }
        try await world.settle()
        for client in world.both {
            for row in family {
                #expect(try client.db.deletedAt(row.table, row.id) == nil, "\(client.name): one Put back, \(row.table)")
            }
            let shown = try entries(of: book, on: client)
            #expect(shown.map(\.postID) == [first, second], "\(client.name): the book holds both notes")
            #expect(shown.map(\.sectionID) == [chapter.id, nil], "\(client.name): the first in its chapter")
        }
    }

    /// Her delete of a tag, unheard, then undone, while A makes its own tag at
    /// the path. B's download brings A's tag ahead of B's own delete: the fold
    /// sees in the batch that B's tag is dead and retires it PROVISIONALLY
    /// into A's (B1), a state its own arriving row overwrites. By the time
    /// that row arrives the local one is therefore dead, but it is the
    /// put-back tag it was, and her delete meets it as one (P-1334-1): the
    /// tag is deleted on both devices, no pointer pushed, and A's stands.
    @Test func herOwnDeleteOverwritesTheProvisionalRetirementOfAPutBackTag() async throws {
        let world = try LostReplyWorld()
        try await world.settle()
        let hers = RowRef(table: "tag", id: try world.b.with { ops, _ in try ops.createTag(name: "ideas").id })
        _ = try await world.b.push()
        let theirs = try world.a.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await world.a.push()
        try world.b.with { ops, _ in try ops.deleteTag(hers.id, removing: .empty) }
        try await world.upload(landing: [hers])
        let stamp = try #require(try world.b.db.deletedAt("tag", hers.id))
        _ = try world.b.with { ops, _ in
            try ops.revertTagDeletion(Operations.TagDeletionPass(tagIDs: [hers.id], stamp: stamp))
        }
        #expect(try world.b.db.deletedAt("tag", hers.id) == nil, "put back")
        let arrivesFirst = try #require(await world.server.currentSeq(table: "tag", rowID: theirs))
        #expect(arrivesFirst < (try #require(await world.server.currentSeq(table: "tag", rowID: hers.id))))

        #expect(try await world.sync(.download, meeting: hers) == 0, "her delete is not kept over")
        #expect(try foldPointer(world.b, hers.id) == nil, "the provisional pointer is gone")
        try await world.settle()
        for client in world.both {
            #expect(try client.db.deletedAt("tag", hers.id) == stamp, "\(client.name): her delete stands")
            #expect(try foldPointer(client, hers.id) == nil, "\(client.name): as a delete, not a fold")
            #expect(try client.db.deletedAt("tag", theirs) == nil, "\(client.name)")
        }
    }

    /// The same with a STALL between A's tag and B's own delete, made by a row
    /// that names a parent still in flight. B's download lands A's tag, retires
    /// B's provisionally into it and stops there: B's own delete, seen dead in
    /// that download, has not landed. When it is met in a later transaction, by
    /// the refused upload or by the next download, nothing says the retirement
    /// was provisional. The local row reads as dead, so her delete is not one
    /// meeting a put-back (`isOwnDeleteMeetingAPutBack`), and the retirement is
    /// kept as any change made since is, and goes up.
    ///
    /// The retired row's pointer is HELD for VX-1440, the accepted corner's
    /// record: her tag ends retired into A's on both devices, on the
    /// retirement's stamp, and the wearing she put back ends live under A's
    /// tag, so the note still wears the name.
    @Test(arguments: [NextSync.download, .upload])
    func aStallLeavesThePutBackTagRetiredIntoTheOtherDevices(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let undo = UndoStack()
        let note = try world.b.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        try await world.settle()
        let (hers, wearing) = try world.b.with { ops, _ in
            let tag = try ops.createTag(name: "ideas").id
            return (RowRef(table: "tag", id: tag),
                    RowRef(table: "post_tag", id: try ops.applyTag(tag, toPost: note).id))
        }
        _ = try await world.b.push()
        let theirs = try world.a.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await world.a.push()
        await world.server.holdNextPush()
        let parent = try world.a.with { ops, _ in try ops.createTag(name: "days").id }
        _ = try await world.a.push()
        try world.a.with { ops, _ in _ = try ops.createTag(parent: parent, name: "z") }
        _ = try await world.a.push()
        try world.b.with { _, _ in _ = try Operations(undoStack: undo).deleteTag(hers.id, removing: .empty) }
        try await world.upload(landing: [hers, wearing])
        let deleted = try #require(try world.b.db.deletedAt("tag", hers.id))
        #expect(try world.b.with { ops, _ in try undo.undoReporting(with: ops)?.changed } == true)
        #expect(try liveWearings(world.b, note: note) == [hers.id], "put back, on the note")

        let first = try await world.b.pull()
        #expect(first.stalled && first.ownUploadsKept == 0, "the child of the held parent stalls it short of her delete")
        #expect(try foldPointer(world.b, hers.id) == theirs, "provisionally retired into A's")
        #expect(try world.b.outboxContains("tag", hers.id), "still queued from the put-back")
        if next == .download { await world.server.commitHeldPushes() }
        #expect(try await world.sync(next, meeting: hers) == 2, "kept over her own delete: the tag and its wearing")
        if next == .upload { await world.server.commitHeldPushes() }
        try await world.settle()
        for client in world.both {
            let (pointer, stamp) = (try foldPointer(client, hers.id), try client.db.deletedAt("tag", hers.id))
            withKnownIssue("VX-1440: after a stall the provisional retirement of a tag she put back goes up") {
                #expect(pointer == nil, "\(client.name): her tag carries no fold pointer")
            }
            #expect(stamp != nil && stamp != deleted, "\(client.name): her tag is retired, not on her delete's stamp")
            #expect(try client.db.deletedAt("tag", theirs) == nil, "\(client.name): A's tag stands")
            #expect(try client.db.deletedAt(wearing.table, wearing.id) == nil, "\(client.name): the wearing she put back")
            #expect(try liveWearings(client, note: note) == [theirs], "\(client.name): under A's tag")
            #expect(try client.outboxCount() == 0, "\(client.name)")
            #expect(try client.sentRows().isEmpty, "\(client.name)")
        }
    }

    // MARK: Text

    /// Another device typed over B's landed words and B typed on: two devices'
    /// texts, so the conflict take is minted and both texts stand on both
    /// devices. The server's row is A's, not one B sent.
    @Test(arguments: [NextSync.download, .upload])
    func twoDevicesTextsStillMintAConflictTake(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let take = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "journal", profile: .journal)
            return RowRef.take(try ops.newBlock(in: post.id, text: "One.", at: .end).variant.id)
        }
        try await world.settle()
        try world.b.with { ops, _ in try ops.autosave(take.id, text: "One. Two.", charDelta: 5) }
        try await world.upload(landing: [take])
        _ = try await world.a.pull()
        try world.a.with { ops, _ in try ops.autosave(take.id, text: "One. Two. A's.", charDelta: 5) }
        _ = try await world.a.push()
        #expect(try world.a.outboxCount() == 0, "A's words landed")
        try world.b.with { ops, _ in try ops.autosave(take.id, text: "One. Two. B's.", charDelta: 5) }

        #expect(try await world.sync(next, meeting: take) == 0, "A's row, not one B sent")
        try await world.settle()
        for client in world.both {
            #expect(try world.value("working_text", of: take, on: client) == .text("One. Two. A's."), "\(client.name)")
            #expect(try world.conflictTakes(on: client) == 1, "\(client.name)")
            #expect(try client.db.fetchString(
                "SELECT working_text FROM variant WHERE label = 'conflict' AND deleted_at IS NULL")
                == "One. Two. B's.", "\(client.name)")
        }
    }
}

/// One detail, two roads, with and without another device's edit of the same
/// row in the gap; then a store closed in the gap, and a library copied in it.
@Suite("VX-1334 — the lost reply across two devices, a closed store and a copied library")
struct LostReplyAcrossDevicesTests {
    enum Detail: CaseIterable, Sendable { case noteTitle, tagColour, wearing, words }

    struct Cell: Sendable, CustomTestStringConvertible {
        let detail: Detail
        let next: NextSync
        /// Another device changes the same row between the lost upload and
        /// B's next change.
        let otherDevice: Bool
        var testDescription: String {
            "\(detail), \(next) first, \(otherDevice ? "another device's edit in the gap" : "no other device")"
        }
    }

    static let cells: [Cell] = Detail.allCases.flatMap { detail in
        [NextSync.download, .upload].flatMap { next in
            [false, true].map { Cell(detail: detail, next: next, otherDevice: $0) }
        }
    }

    /// Lose the reply, change the detail again, sync; then read BOTH devices,
    /// and read them again after both stores have been closed and reopened.
    /// Without another device both end on her later change. With one, the
    /// server's row is that device's and wins whole, her later change dropped:
    /// the standing rule for two devices changing one row, which VX-1279
    /// changes. Words are the one detail that is never dropped: there the
    /// other device's words are the take's and hers stand in a conflict take
    /// beside them; without another device no conflict take is minted.
    @Test(arguments: cells)
    func herLaterChangeStandsUnlessAnotherDeviceChangedTheRow(cell: Cell) async throws {
        let scratch = try RestoreScratch()
        defer { scratch.cleanUp() }
        let world = try LostReplyWorld(cell.next, storesIn: scratch)
        let (note, tag, take) = try world.b.with { ops, _ in
            let note = RowRef.note(try ops.createPost(title: "draft", profile: .generic).id)
            return (note, RowRef(table: "tag", id: try ops.createTag(name: "ideas").id),
                    RowRef.take(try ops.newBlock(in: note.id, text: "One.", at: .end).variant.id))
        }
        try await world.settle()

        // B's first change, landed unheard.
        let row = try world.b.with { ops, _ -> RowRef in
            switch cell.detail {
            case .noteTitle:
                try ops.renameContainer(note.id, title: "first")
                return note
            case .tagColour:
                try ops.setTagColor(tag.id, .token(.sea))
                return tag
            case .wearing:
                return RowRef(table: "post_tag", id: try ops.applyTag(tag.id, toPost: note.id).id)
            case .words:
                try ops.autosave(take.id, text: "One. Two.", charDelta: 5)
                return take
            }
        }
        try await world.upload(landing: [row])

        // Another device's change of the same row.
        if cell.otherDevice {
            _ = try await world.a.pull()
            try world.a.with { ops, _ in
                switch cell.detail {
                case .noteTitle: try ops.setEntryDate(note.id, entryDate: "2026-07-04")
                case .tagColour: try ops.renameTag(tag.id, newName: "thoughts")
                case .wearing: try ops.removeTag(tag.id, fromPost: note.id)
                case .words: try ops.autosave(take.id, text: "One. Two. A's.", charDelta: 5)
                }
            }
            _ = try await world.a.push()
            #expect(try world.a.outboxCount() == 0, "its change landed")
        }

        // B's later change.
        try world.b.with { ops, _ in
            switch cell.detail {
            case .noteTitle: try ops.renameContainer(note.id, title: "second")
            case .tagColour: try ops.setTagColor(tag.id, .token(.clay))
            case .wearing: try ops.removeTag(tag.id, fromPost: note.id)
            case .words: try ops.autosave(take.id, text: "One. Two. Three.", charDelta: 7)
            }
        }
        let hers = try #require(try world.b.syncRow(row.table, row.id))

        // Typing changes two rows: the take's, and the note's own stamps.
        let known = cell.otherDevice ? 0 : cell.detail == .words ? 2 : 1
        #expect(try await world.sync(cell.next, meeting: row) == known, "B knows its own upload, and only its own")
        try await world.settle()

        let expected = try cell.otherDevice
            ? #require(try world.a.syncRow(row.table, row.id)) : hers
        func conflictTexts(_ client: SyncClient) throws -> [String] {
            try client.db.read { db in
                try String.fetchAll(db, sql: """
                    SELECT working_text FROM variant WHERE label = 'conflict' AND deleted_at IS NULL ORDER BY id
                    """)
            }
        }
        func check(_ clients: [SyncClient], _ when: String) throws {
            for client in clients {
                let held = try #require(try client.syncRow(row.table, row.id))
                #expect(SyncRow.differingColumns(held, expected) == [], "\(client.name), \(when)")
                switch (cell.detail, cell.otherDevice) {
                case (.noteTitle, false): #expect(held.columns["title"] == .text("second"), "\(client.name), \(when)")
                case (.noteTitle, true):
                    #expect(held.columns["title"] == .text("first"), "\(client.name), \(when)")
                    #expect(held.columns["entry_date"] == .text("2026-07-04"), "\(client.name), \(when)")
                case (.tagColour, false): #expect(held.columns["color"] == .text("clay"), "\(client.name), \(when)")
                case (.tagColour, true):
                    #expect(held.columns["color"] == .text("sea"), "\(client.name), \(when)")
                    #expect(held.columns["name"] == .text("thoughts"), "\(client.name), \(when)")
                case (.wearing, _):
                    #expect(held.isTombstoned, "\(client.name), \(when)")
                    #expect(try liveWearings(client, note: note.id) == [], "\(client.name), \(when)")
                case (.words, false):
                    #expect(held.workingText == "One. Two. Three.", "\(client.name), \(when)")
                    #expect(try conflictTexts(client) == [], "\(client.name), \(when)")
                case (.words, true):
                    #expect(held.workingText == "One. Two. A's.", "\(client.name), \(when)")
                    #expect(try conflictTexts(client) == ["One. Two. Three."], "\(client.name), \(when): her words")
                }
                #expect(try client.outboxCount() == 0, "\(client.name), \(when)")
                #expect(try client.sentRows().isEmpty, "\(client.name), \(when)")
            }
        }
        if cell.detail == .wearing, cell.otherDevice {
            #expect(expected.columns["deleted_at"] != hers.columns["deleted_at"], "the other device's stamp stands")
        }
        try check(world.both, "at rest")
        try check(try world.reopenBoth(in: scratch), "closed and reopened")
    }

    /// The store closes with the reply still out. What was sent is on disk, so
    /// the reopened store still knows its own upload.
    @Test(arguments: [NextSync.download, .upload])
    func aChangeMadeAfterTheStoreWasClosedAndReopenedStands(next: NextSync) async throws {
        let scratch = try RestoreScratch()
        defer { scratch.cleanUp() }
        let world = try LostReplyWorld(next, storesIn: scratch)
        let note = try world.b.with { ops, _ in RowRef.note(try ops.createPost(title: "draft", profile: .generic).id) }
        try await world.settle()
        try world.b.with { ops, _ in try ops.renameContainer(note.id, title: "first") }
        try await world.upload(landing: [note])

        let reopened = try world.reopenB(in: scratch)
        try reopened.with { ops, _ in try ops.renameContainer(note.id, title: "second") }
        let kept = switch next {
        case .upload: try await reopened.push().ownUploadsKept
        default: try await reopened.pull().ownUploadsKept
        }
        #expect(kept == 1, "the reopened store knows its own upload")
        try await productionQuiescence([world.a, reopened], server: world.server)
        for client in [world.a, reopened] {
            #expect(try world.value("title", of: note, on: client) == .text("second"), "\(client.name)")
            #expect(try client.sentRows().isEmpty, "\(client.name)")
        }
    }

    /// The library is copied while the reply is out, and the copy opens as
    /// another device: it carries the queue and what was sent, like the
    /// original. Each then changes the note. Whichever syncs FIRST knows the
    /// upload for its own and lands its change on top; the other then meets a
    /// row two versions up, which it did not send, and takes it. The devices
    /// end alike, on the first one's title: two devices changing one row.
    @Test(arguments: [true, false])
    func aLibraryCopiedWhileTheReplyWasOut(theCopySyncsFirst: Bool) async throws {
        let scratch = try RestoreScratch()
        defer { scratch.cleanUp() }
        let world = try LostReplyWorld(storesIn: scratch)
        let note = try world.b.with { ops, _ in RowRef.note(try ops.createPost(title: "draft", profile: .generic).id) }
        try await world.settle()
        try world.b.with { ops, _ in try ops.renameContainer(note.id, title: "first") }
        try await world.upload(landing: [note])
        let copy = try scratch.restore(
            scratch.snapshot(world.b, as: "copy-source.sqlite"), as: "COPY", prefix: "CC",
            transport: WireShapedTransport(world.server), clockOffset: 2000)
        #expect(try copy.sentRows() == world.b.sentRows() && !copy.sentRows().isEmpty)
        #expect(try copy.outboxContains(note.table, note.id), "the copy carries the queue")

        try world.b.with { ops, _ in try ops.renameContainer(note.id, title: "the original's") }
        try copy.with { ops, _ in try ops.renameContainer(note.id, title: "the copy's") }
        let order = theCopySyncsFirst ? [copy, world.b] : [world.b, copy]
        let first = try await productionRound(order[0])
        #expect(first.pull.ownUploadsKept == 1, "the first knows the upload for its own")
        let second = try await productionRound(order[1])
        #expect(second.pull.ownUploadsKept == 0 && second.pull.merged >= 1, "the second meets a row it did not send")

        let all = [world.a, world.b, copy]
        try await productionQuiescence(all, server: world.server)
        try convergedByteIdentical(all)
        for client in all {
            #expect(try world.value("title", of: note, on: client)
                == .text(theCopySyncsFirst ? "the copy's" : "the original's"), "\(client.name)")
            #expect(try client.sentRows().isEmpty, "\(client.name)")
        }
    }
}
