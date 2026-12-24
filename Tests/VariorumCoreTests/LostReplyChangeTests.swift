import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// VX-1334 — a change made right after an upload whose reply was lost stands.
/// The upload lands on the server, whose version of the row rises; the device
/// never hears so (its row keeps its old version, still queued); she then
/// changes the row again. The device's next sync meets its own landed row
/// above its local version — in the download, or as the current row that
/// answers a refused upload — and knows it for its own by what it wrote down
/// before the call (`SentRows`, `SyncEngine.meetServerRow`): her change
/// stands, uploads, and both devices end on it. For a take's words, no
/// conflict take is minted against herself.
///
/// The first two pins are a NEW row's first upload (its local version is 0).
/// The pins after them are rows both devices have held for a while, on the
/// wire-shaped road (`WireShapedTransport`), met by either half of a sync
/// (`NextSync`).
///
/// One shape is HELD, each of its assertions a known issue: her delete's
/// reply lost, then a put-back. The delete wins, by D-4's condition 4, which
/// P-1334-1 decides.
@Suite("VX-1334 — a change made right after an upload whose reply was lost")
struct LostReplyChangeTests {
    /// The tag-colour road by hand (the randomized test's seed 131): B mints
    /// `monday` and wears it on a note; B's push dies at the `post_tag`
    /// boundary after the tag's row landed; B colours the tag; B's next pull.
    @Test func aColourLaidOnATagWhoseUploadReplyWasLostSurvivesTheNextSync() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let bTransport = FaultInjectingTransport(server: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: bTransport, clockOffset: 1000, seed: 2)
        let note = try a.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        try await productionQuiescence([a, b], server: server)
        let tag = try b.with { ops, _ in
            let tag = try ops.createTag(name: "monday")
            _ = try ops.applyTag(tag.id, toPost: note)
            return tag.id
        }
        await bTransport.armFailNextPush(afterRows: try outboxRowsAhead(of: "post_tag", in: b))
        await #expect(throws: InjectedNetworkFault.self) { try await b.push() }
        #expect(await server.currentRow(table: "tag", rowID: tag)?.syncVersion == 1, "the tag's row landed")
        #expect(try b.db.fetchInt("SELECT sync_version FROM tag WHERE id = ?", [tag]) == 0,
                "B never heard that it landed")
        try b.with { ops, _ in try ops.setTagColor(tag, .token(.clay)) }

        let pulled = try await b.pull()
        #expect(pulled.ownUploadsKept == 1, "B met its own landed tag row and knew it")
        #expect(try tagColour(b, tag) == "clay", "her colour survives B's next pull")
        #expect(try b.outboxContains("tag", tag), "and is still waiting to upload")
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try liveWearings(client, note: note) == [tag], "\(client.name)")
            #expect(try tagColour(client, tag) == "clay", "\(client.name): her colour")
        }
    }

    /// The same road for one detail of another table, a note's title: B makes
    /// a note; the whole upload lands but its reply is lost; B retitles the
    /// note before its next sync. The road is every row's, not the tag
    /// colour's alone.
    @Test func aTitleSetOnANoteWhoseUploadReplyWasLostSurvivesTheNextSync() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let bTransport = FaultInjectingTransport(server: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: bTransport, clockOffset: 1000, seed: 2)
        try await productionQuiescence([a, b], server: server)
        let note = try b.with { ops, _ in try ops.createPost(title: "draft", profile: .generic).id }
        await bTransport.armDropAckOnNextPush()
        await #expect(throws: InjectedNetworkFault.self) { try await b.push() }
        #expect(await server.currentRow(table: "container", rowID: note)?.syncVersion == 1, "the note's row landed")
        #expect(try b.db.fetchInt("SELECT sync_version FROM container WHERE id = ?", [note]) == 0,
                "B never heard that it landed")
        try b.with { ops, _ in try ops.renameContainer(note, title: "final") }

        let pulled = try await b.pull()
        #expect(pulled.ownUploadsKept == 1, "B met its own landed note row and knew it")
        #expect(try b.db.fetchString("SELECT title FROM container WHERE id = ?", [note]) == "final",
                "her title survives B's next pull")
        #expect(try b.outboxContains("container", note), "and is still waiting to upload")
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try client.db.fetchString("SELECT title FROM container WHERE id = ?", [note]) == "final",
                    "\(client.name): her title")
        }
    }

    // MARK: - Rows both devices have held for a while

    /// A note is retitled, that upload's reply is lost, and she retitles it
    /// again.
    @Test(arguments: NextSync.allCases)
    func aSecondTitleOnALongSyncedNoteSurvivesTheNextSync(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let note = try world.b.with { ops, _ in RowRef.note(try ops.createPost(title: "draft", profile: .generic).id) }
        try await world.settle()
        try world.b.with { ops, _ in try ops.renameContainer(note.id, title: "first") }
        try await world.upload(landing: [note])
        try world.b.with { ops, _ in try ops.renameContainer(note.id, title: "second") }

        #expect(try await world.sync(next, meeting: note) > 0, "B knew its own upload")
        #expect(try world.value("title", of: note, on: world.b) == .text("second"), "her title after B's next sync")
        #expect(try await world.isOnItsWay(note, "title", .text("second")), "her title waits or has uploaded")
        try await world.settle()
        for client in world.both {
            #expect(try world.value("title", of: note, on: client) == .text("second"), "\(client.name): her title")
        }
    }

    /// She types in a note, and the typing stamps and queues the note's own
    /// row; that upload's reply is lost; she retitles the note.
    ///
    /// The typing is five characters, so the row's churn counter is a whole
    /// number at the lost upload. B holds it as a REAL and the server answers
    /// with an integer: the same row, spelled two ways, so a rule that asks
    /// whether the server's row is the one B sent has to compare numbers by
    /// value to pass this pin.
    @Test(arguments: [NextSync.download, .upload])
    func aTitleSetAfterTypingInALongSyncedNoteSurvivesTheNextSync(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let (note, take) = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "draft", profile: .generic)
            let minted = try ops.newBlock(in: post.id, text: "One two three four five.", at: .end)
            return (RowRef.note(post.id), RowRef.take(minted.variant.id))
        }
        try await world.settle()
        try world.b.with { ops, _ in
            try ops.autosave(take.id, text: "One two three four five. Six.", charDelta: 5)
        }
        try await world.upload(landing: [note, take])
        #expect(try world.value("churn_accumulator", of: note, on: world.b) == .real(5))
        #expect(await world.server.currentRow(table: note.table, rowID: note.id)?
            .columns["churn_accumulator"] == .integer(5), "one number, two spellings")
        try world.b.with { ops, _ in try ops.renameContainer(note.id, title: "final") }

        #expect(try await world.sync(next, meeting: note) > 0, "B knew its own upload")
        #expect(try world.value("title", of: note, on: world.b) == .text("final"), "her title after B's next sync")
        #expect(try await world.isOnItsWay(note, "title", .text("final")), "her title waits or has uploaded")
        try await world.settle()
        for client in world.both {
            #expect(try world.value("title", of: note, on: client) == .text("final"), "\(client.name): her title")
            #expect(try world.value("working_text", of: take, on: client) == .text("One two three four five. Six."),
                    "\(client.name): the words she typed, which nothing changed since")
            #expect(try world.conflictTakes(on: client) == 0, "\(client.name)")
        }
    }

    /// She types in a take, that upload's reply is lost, and she types on.
    /// Her newer words are the take's, and no conflict take is minted
    /// against herself.
    @Test(arguments: NextSync.allCases)
    func wordsTypedOnInALongSyncedTakeSurviveTheNextSync(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let take = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "journal", profile: .journal)
            return RowRef.take(try ops.newBlock(in: post.id, text: "One.", at: .end).variant.id)
        }
        try await world.settle()
        try world.b.with { ops, _ in try ops.autosave(take.id, text: "One. Two.", charDelta: 5) }
        try await world.upload(landing: [take])
        try world.b.with { ops, _ in try ops.autosave(take.id, text: "One. Two. Three.", charDelta: 7) }

        let newest = SyncValue.text("One. Two. Three.")
        #expect(try await world.sync(next, meeting: take) > 0, "B knew its own upload")
        #expect(try world.value("working_text", of: take, on: world.b) == newest, "her words after B's next sync")
        #expect(try await world.isOnItsWay(take, "working_text", newest), "her words wait or have uploaded")
        #expect(try world.conflictTakes(on: world.b) == 0, "conflict takes after B's next sync")
        try await world.settle()
        for client in world.both {
            #expect(try world.value("working_text", of: take, on: client) == newest, "\(client.name): her words")
            #expect(try world.conflictTakes(on: client) == 0, "\(client.name): conflict takes")
        }
    }

    /// She locks a take right after a lost upload that carried it: another
    /// kind of detail, on the table whose text has a rule of its own.
    @Test(arguments: [NextSync.download, .upload])
    func aLockPutOnATakeWhoseUploadReplyWasLostSurvivesTheNextSync(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let take = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "journal", profile: .journal)
            return RowRef.take(try ops.newBlock(in: post.id, text: "One.", at: .end).variant.id)
        }
        try await world.settle()
        try world.b.with { ops, _ in try ops.autosave(take.id, text: "One. Two.", charDelta: 5) }
        try await world.upload(landing: [take])
        try world.b.with { ops, _ in try ops.lockVariant(take.id) }

        #expect(try await world.sync(next, meeting: take) > 0, "B knew its own upload")
        #expect(try world.value("locked", of: take, on: world.b) == .integer(1), "her lock after B's next sync")
        #expect(try await world.isOnItsWay(take, "locked", .integer(1)), "her lock waits or has uploaded")
        try await world.settle()
        for client in world.both {
            #expect(try world.value("locked", of: take, on: client) == .integer(1), "\(client.name): her lock")
            #expect(try world.value("working_text", of: take, on: client) == .text("One. Two."), "\(client.name)")
            #expect(try world.conflictTakes(on: client) == 0, "\(client.name)")
        }
    }

    // MARK: - More than one lost upload, and a half-landed one

    /// Two uploads in a row go unanswered, with a change after each, and the
    /// server ends up holding a different one of the two for each note.
    ///
    /// Note one: the first upload lands, so the second carries it at a version
    /// the server has moved past and the server refuses it, unheard. What the
    /// server holds is the FIRST row B sent, not the last. Note two: the first
    /// upload dies before reaching it and the second lands it, so what the
    /// server holds is the LAST row B sent. A mend that remembers only one of
    /// the two sendings loses one of these notes.
    @Test func changesMadeAfterTwoLostRepliesInARowSurviveTheNextRound() async throws {
        let world = try LostReplyWorld(.round)
        let (one, two) = try world.b.with { ops, _ in
            (RowRef.note(try ops.createPost(title: "one", profile: .generic).id),
             RowRef.note(try ops.createPost(title: "two", profile: .generic).id))
        }
        #expect(one.id < two.id, "one table's rows go up in id order")
        try await world.settle()
        try world.b.with { ops, _ in
            try ops.renameContainer(one.id, title: "one, first")
            try ops.renameContainer(two.id, title: "two, first")
        }
        try await world.upload(dyingAfterRows: 1, landing: [one], leaving: [two])
        try world.b.with { ops, _ in
            try ops.renameContainer(one.id, title: "one, second")
            try ops.renameContainer(two.id, title: "two, second")
        }
        try await world.upload(landing: [two], leaving: [one])
        #expect(try await world.serverText(of: one, "title") == "one, first", "the first row sent")
        #expect(try await world.serverText(of: two, "title") == "two, second", "the last row sent")
        try world.b.with { ops, _ in
            try ops.renameContainer(one.id, title: "one, third")
            try ops.renameContainer(two.id, title: "two, third")
        }

        #expect(try await world.sync(.round, meeting: two) == 2, "B knew each note's upload, an earlier sending and the last")
        for (note, newest) in [(one, SyncValue.text("one, third")), (two, .text("two, third"))] {
            #expect(try world.value("title", of: note, on: world.b) == newest, "her title after B's next round")
            #expect(try await world.isOnItsWay(note, "title", newest), "her title waits or has uploaded")
        }
        try await world.settle()
        for client in world.both {
            #expect(try world.value("title", of: one, on: client) == .text("one, third"), "\(client.name): note one")
            #expect(try world.value("title", of: two, on: client) == .text("two, third"), "\(client.name): note two")
        }
    }

    /// The connection dies inside an upload, after its first row. The row
    /// that landed keeps the change she makes next; the row that did not land
    /// simply uploads again.
    @Test func afterAHalfLandedUploadTheLandedRowKeepsHerChangeAndTheOtherUploadsAgain() async throws {
        let world = try LostReplyWorld(.round)
        let (landed, stranded) = try world.b.with { ops, _ in
            (RowRef.note(try ops.createPost(title: "one", profile: .generic).id),
             RowRef.note(try ops.createPost(title: "two", profile: .generic).id))
        }
        #expect(landed.id < stranded.id, "one table's rows go up in id order")
        try await world.settle()
        try world.b.with { ops, _ in
            try ops.renameContainer(landed.id, title: "one, first")
            try ops.renameContainer(stranded.id, title: "two, first")
        }
        try await world.upload(dyingAfterRows: 1, landing: [landed], leaving: [stranded])
        try world.b.with { ops, _ in try ops.renameContainer(landed.id, title: "one, second") }

        #expect(try await world.sync(.round, meeting: landed) == 1, "B knew the row that landed")
        #expect(try world.value("title", of: landed, on: world.b) == .text("one, second"),
                "her title after the round")
        #expect(try await world.isOnItsWay(landed, "title", .text("one, second")), "her title waits or has uploaded")
        #expect(try await world.serverText(of: stranded, "title") == "two, first", "the stranded row uploaded")
        try await world.settle()
        for client in world.both {
            #expect(try world.value("title", of: landed, on: client) == .text("one, second"), "\(client.name)")
            #expect(try world.value("title", of: stranded, on: client) == .text("two, first"), "\(client.name)")
        }
    }

    // MARK: - A delete whose reply was lost, then a put-back

    /// She deletes a note, that upload lands and its reply is lost, and she
    /// puts the note back before the next sync. The note, its block, its take
    /// and its placement each went up dead and come back to a device where
    /// they live again: the server's delete wins each row, and the note is
    /// back in the Trash on both devices, whole, where one Put back returns
    /// it. HELD, one assertion to a known issue: P-1334-1 decides whether the
    /// put-back should stand instead (`isOwnDeleteMeetingAPutBack`).
    @Test(arguments: NextSync.allCases)
    func aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let (note, family) = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "kept", profile: .generic)
            let minted = try ops.newBlock(in: post.id, text: "Its words.", at: .end)
            let note = RowRef.note(post.id)
            return (note, [
                note, RowRef(table: "block", id: minted.block.id), RowRef.take(minted.variant.id),
                RowRef(table: "container_block", id: minted.placement.id),
            ])
        }
        try await world.settle()
        try world.b.with { ops, _ in try ops.deleteContainer(note.id) }
        try await world.upload(landing: family)
        for row in family {
            #expect(await world.server.currentRow(table: row.table, rowID: row.id)?.isTombstoned == true,
                    "\(row.table): it went up dead")
        }
        try world.b.with { ops, _ in try ops.restoreContainer(note.id) }
        for row in family {
            #expect(try world.value("deleted_at", of: row, on: world.b) == .null, "\(row.table): put back")
        }

        try await world.sync(next, meeting: note)
        for row in family {
            held(try world.value("deleted_at", of: row, on: world.b), is: .null, "\(row.table) after B's next sync")
        }
        try await world.settle()
        for client in world.both {
            for row in family {
                held(try world.value("deleted_at", of: row, on: client), is: .null, "\(client.name): \(row.table)")
            }
        }
    }
}

/// What the standing rules decide beside VX-1334's road, each written as the
/// tree decides it: a server row that is NOT one this device sent keeps
/// winning, whatever mends the lost reply. An upload whose reply was lost
/// with no change after it is `FaultInjectionSyncTests`'
/// (`aLostAckReconvergesWithNoDuplicateApplicationAndNoTextLoss`,
/// `theLostAckEchoMintsNoSpuriousConflictVariant`): an empty outbox and no
/// conflict take.
@Suite("VX-1334 — what a lost reply does not change")
struct LostReplyStandingRuleTests {
    /// Another device changed the same row in the gap: A downloads the row B
    /// landed and never heard about, dates the note and uploads; B retitles
    /// it. The row B meets is A's, so the server's row wins whole and B's
    /// title is dropped. That is the standing rule for two devices changing
    /// one row, and the ticket that changes it is VX-1279.
    @Test func anotherDevicesChangeInTheGapStillWinsTheRowWhole() async throws {
        let world = try LostReplyWorld()
        let note = try world.b.with { ops, _ in RowRef.note(try ops.createPost(title: "draft", profile: .generic).id) }
        try await world.settle()
        try world.b.with { ops, _ in try ops.renameContainer(note.id, title: "first") }
        try await world.upload(landing: [note])
        _ = try await world.a.pull()
        #expect(try world.value("title", of: note, on: world.a) == .text("first"), "A holds the row B landed")
        try world.a.with { ops, _ in try ops.setEntryDate(note.id, entryDate: "2026-07-04") }
        _ = try await world.a.push()
        #expect(try world.a.outboxCount() == 0, "A's date landed")
        try world.b.with { ops, _ in try ops.renameContainer(note.id, title: "second") }

        try await world.sync(.round, meeting: note)
        #expect(try world.value("title", of: note, on: world.b) == .text("first"))
        #expect(try world.value("entry_date", of: note, on: world.b) == .text("2026-07-04"))
        #expect(try !world.b.outboxContains(note.table, note.id), "nothing of B's change is left to upload")
        try await world.settle()
        for client in world.both {
            #expect(try world.value("title", of: note, on: client) == .text("first"), "\(client.name)")
            #expect(try world.value("entry_date", of: note, on: client) == .text("2026-07-04"), "\(client.name)")
        }
    }

    /// The reload (`resyncReinitialize`): B's last upload of a note and its
    /// take landed with its reply lost, A changed both since, and B reloads.
    /// B then holds older details of both rows at version 0, all queued, and
    /// A's rows stand on both devices.
    @Test func aReloadingDeviceTakesTheOtherDevicesNewerRows() async throws {
        let world = try LostReplyWorld()
        let (note, take) = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "draft", profile: .generic)
            return (RowRef.note(post.id),
                    RowRef.take(try ops.newBlock(in: post.id, text: "One.", at: .end).variant.id))
        }
        try await world.settle()
        try world.b.with { ops, _ in
            try ops.renameContainer(note.id, title: "B's title")
            try ops.setTakeLabel(take.id, label: "B's label")
        }
        try await world.upload(landing: [note, take])
        _ = try await world.a.pull()
        try world.a.with { ops, _ in
            try ops.renameContainer(note.id, title: "A's title")
            try ops.setTakeLabel(take.id, label: "A's label")
        }
        _ = try await world.a.push()
        #expect(try world.a.outboxCount() == 0, "A's changes landed")

        try await world.b.withAsync { _ in try await world.b.engine().resyncReinitialize() }
        #expect(try world.value("title", of: note, on: world.b) == .text("B's title"), "B still holds its older title")
        #expect(try world.b.syncRow(note.table, note.id)?.syncVersion == 0)
        #expect(try world.b.outboxContains(note.table, note.id))
        try await world.settle()
        for client in world.both {
            #expect(try world.value("title", of: note, on: client) == .text("A's title"), "\(client.name)")
            #expect(try world.value("label", of: take, on: client) == .text("A's label"), "\(client.name)")
            #expect(try world.conflictTakes(on: client) == 0, "\(client.name)")
        }
    }

    /// The server emptied and filled again: both devices start over against
    /// it, A uploads first, and B holds an older title. The server's row is
    /// then at its FIRST version while B's is at 0 — the versions a new row
    /// has when its first upload's reply is lost — and the row is A's, not
    /// one B sent. A's title stands on both devices.
    @Test func afterTheServerIsEmptiedTheDeviceThatRefillsItFirstStands() async throws {
        let world = try LostReplyWorld()
        let note = try world.b.with { ops, _ in RowRef.note(try ops.createPost(title: "older", profile: .generic).id) }
        try await world.settle()
        try world.a.with { ops, _ in try ops.renameContainer(note.id, title: "newer") }

        await world.server.wipe()
        for client in world.both {
            try await client.withAsync { _ in try await client.engine().resyncReinitialize() }
        }
        _ = try await world.a.push()
        #expect(try world.a.outboxCount() == 0, "A refilled the server")
        #expect(await world.server.currentRow(table: note.table, rowID: note.id)?.syncVersion == 1)
        let held = try #require(try world.b.syncRow(note.table, note.id))
        #expect(held.syncVersion == 0 && held.columns["title"] == .text("older"), "B holds the older title at 0")

        try await world.sync(.round, meeting: note)
        #expect(try world.value("title", of: note, on: world.b) == .text("newer"))
        try await world.settle()
        for client in world.both {
            #expect(try world.value("title", of: note, on: client) == .text("newer"), "\(client.name)")
        }
    }
}

// MARK: - The world the pins above play in

/// How B's next sync meets the row its lost upload landed.
enum NextSync: CaseIterable, Sendable {
    /// The download alone.
    case download
    /// The upload alone: the server refuses it and answers with the row.
    case upload
    /// The scheduler's round, download first: the download meets the row.
    case round
    /// The scheduler's round inside the two seconds in which a download does
    /// not serve a row just written (SyncSpec §5): the download brings
    /// nothing, and the upload meets the row.
    case roundInsideTheHiddenWindow
}

/// One synced row, by table and id.
struct RowRef: Hashable, Sendable {
    let table: String
    let id: String

    static func note(_ id: String) -> RowRef { RowRef(table: "container", id: id) }
    static func take(_ id: String) -> RowRef { RowRef(table: "variant", id: id) }
}

/// Two devices on the wire-shaped road; B's uploads can lose their replies.
struct LostReplyWorld {
    let server: FakeSyncServer
    let faults: FaultInjectingTransport
    let a: SyncClient
    let b: SyncClient
    private let hidesNewRows: Bool

    var both: [SyncClient] { [a, b] }

    /// `clocksAheadBy`: how far each device's clock runs ahead, for a pin
    /// that needs B's row the earlier-made. `storesIn`: on-disk stores in that
    /// scratch folder instead of in-memory ones.
    init(
        _ next: NextSync = .round, clocksAheadBy: (a: TimeInterval, b: TimeInterval) = (0, 1000),
        storesIn scratch: RestoreScratch? = nil
    ) throws {
        hidesNewRows = next == .roundInsideTheHiddenWindow
        server = FakeSyncServer(visibilityHorizon: hidesNewRows ? 2 : 0)
        faults = FaultInjectingTransport(server: server)
        a = try SyncClient(
            name: "A", prefix: "AA", transport: WireShapedTransport(server), clockOffset: clocksAheadBy.a,
            storeURL: scratch.map(Self.storeOfA))
        b = try SyncClient(
            name: "B", prefix: "BB", transport: WireShapedTransport(faults), clockOffset: clocksAheadBy.b, seed: 2,
            storeURL: scratch.map(Self.storeOfB))
    }

    private static func storeOfA(_ scratch: RestoreScratch) -> URL { scratch.url("a.sqlite") }
    private static func storeOfB(_ scratch: RestoreScratch) -> URL { scratch.url("b.sqlite") }

    /// Closes B's on-disk store and opens it again, on the same faulty road.
    /// A prefix of its own: the id counter starts over with the client.
    func reopenB(in scratch: RestoreScratch) throws -> SyncClient {
        #expect(b.db.asRebindable().binding.lock().closedCleanly, "B's store closed")
        return try SyncClient(
            name: "B", prefix: "BC", transport: WireShapedTransport(faults), clockOffset: 5000, seed: 4,
            storeURL: Self.storeOfB(scratch))
    }

    /// Closes both on-disk stores and opens them again.
    func reopenBoth(in scratch: RestoreScratch) throws -> [SyncClient] {
        #expect(a.db.asRebindable().binding.lock().closedCleanly, "A's store closed")
        let reopenedA = try SyncClient(
            name: "A", prefix: "AC", transport: WireShapedTransport(server), clockOffset: 5000, seed: 3,
            storeURL: Self.storeOfA(scratch))
        return [reopenedA, try reopenB(in: scratch)]
    }

    /// Production rounds until both devices are quiet, then one library on
    /// both.
    func settle() async throws {
        if hidesNewRows {
            await server.advanceClock(by: 2)
            try await roundsPastTheBand(both, server: server)
        }
        try await productionQuiescence(both, server: server)
        try convergedByteIdentical(both)
    }

    /// B uploads and never hears the answer: the reply is lost, or (with
    /// `dyingAfterRows`) the connection dies once that many rows are in. What
    /// the pin rests on is asserted here: the server's version of each
    /// `landing` row rose, its version of each `leaving` row did not (refused
    /// in a call whose reply was lost, never reached by a dying connection),
    /// and B's own version of every one of them stands, still queued.
    func upload(
        dyingAfterRows rows: Int? = nil, landing: [RowRef], leaving: [RowRef] = []
    ) async throws {
        var before: [RowRef: (server: Int, local: Int)] = [:]
        for row in landing + leaving { before[row] = try await versions(of: row) }
        if let rows { await faults.armFailNextPush(afterRows: rows) } else { await faults.armDropAckOnNextPush() }
        await #expect(throws: InjectedNetworkFault.self) { try await b.push() }
        for row in landing + leaving {
            let (was, now) = (try #require(before[row]), try await versions(of: row))
            #expect(now.server == was.server + (landing.contains(row) ? 1 : 0), "\(row): what the server did")
            #expect(now.local == was.local, "\(row): B never heard")
            let neverReached = rows != nil && leaving.contains(row)
            #expect(neverReached ? now.local == now.server : now.local < now.server,
                    "\(row): B's version is behind the server's unless the row never got there")
            #expect(try b.outboxContains(row.table, row.id), "\(row): still queued")
        }
    }

    /// B's next sync, and the proof that it met `row` by the road named.
    /// Returns how many of its own uploads it knew and kept its rows over.
    @discardableResult
    func sync(_ next: NextSync, meeting row: RowRef) async throws -> Int {
        let landed = try #require(await server.currentSeq(table: row.table, rowID: row.id))
        let uploadsBefore = await faults.pushCalls
        switch next {
        case .download:
            let pulled = try await b.pull()
            #expect(try b.cursor() >= landed, "the download reached the row")
            return pulled.ownUploadsKept
        case .round:
            let round = try await productionRound(b)
            #expect(try b.cursor() >= landed, "the round's download reached the row")
            return round.pull.ownUploadsKept + round.push.ownUploadsKept
        case .upload:
            let pushed = try await b.push()
            #expect(try b.cursor() < landed, "no download had met the row")
            #expect(await faults.pushCalls > uploadsBefore, "the upload ran")
            return pushed.ownUploadsKept
        case .roundInsideTheHiddenWindow:
            let round = try await productionRound(b)
            #expect(round.pull.applied + round.pull.merged == 0, "the download brought nothing")
            #expect(try b.cursor() < landed, "no download had met the row")
            #expect(await faults.pushCalls > uploadsBefore, "the upload ran")
            return round.pull.ownUploadsKept + round.push.ownUploadsKept
        }
    }

    /// The server's version of a row and B's own.
    private func versions(of row: RowRef) async throws -> (server: Int, local: Int) {
        (await server.currentRow(table: row.table, rowID: row.id)?.syncVersion ?? 0,
         try b.syncRow(row.table, row.id)?.syncVersion ?? 0)
    }

    func value(_ column: String, of row: RowRef, on client: SyncClient) throws -> SyncValue? {
        try client.syncRow(row.table, row.id)?.columns[column]
    }

    func serverText(of row: RowRef, _ column: String) async throws -> String? {
        try SyncTestKeys.openedText(await server.currentRow(table: row.table, rowID: row.id), column: column)
    }

    /// Whether B's change of `column` to `value` is still going somewhere:
    /// its row waits in the outbox, or the server already holds the value.
    func isOnItsWay(_ row: RowRef, _ column: String, _ value: SyncValue) async throws -> Bool {
        if try b.outboxContains(row.table, row.id) { return true }
        if SyncSchema.table(named: row.table)?.encryptedColumns.contains(column) == true {
            return try await serverText(of: row, column).map(SyncValue.text) == value
        }
        return await server.currentRow(table: row.table, rowID: row.id)?.columns[column] == value
    }

    /// Every conflict take a device holds, the deleted ones included.
    func conflictTakes(on client: SyncClient) throws -> Int {
        try client.db.fetchInt("SELECT COUNT(*) FROM variant WHERE label = 'conflict'") ?? 0
    }
}

/// One red assertion, held in a known issue of its own. The value is read
/// before the issue opens, so an error in the reading is never taken for the
/// defect.
private func held<Value: Equatable>(
    _ actual: Value, is expected: Value, _ what: Comment, sourceLocation: SourceLocation = #_sourceLocation
) {
    withKnownIssue("VX-1334: \(what)", sourceLocation: sourceLocation) {
        #expect(actual == expected, what, sourceLocation: sourceLocation)
    }
}
