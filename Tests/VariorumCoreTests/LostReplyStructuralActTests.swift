import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// A structural act is several rows, and its undo or redo turns all of them
/// round at once. When the upload that carried it lost its reply, each of
/// those rows comes back as this device sent it, some of them dead, and she
/// has turned the act round since. The rule keeps them as she left them
/// (`SyncEngine.meetServerRow`): kept for one row and dropped for another, the
/// act would end in a state that never existed, with words no surface shows. A
/// placement a merge released is not a deleted note.
///
/// One row of an act is the exception: a note's own
/// (`SyncEngine.ownDeleteStandsOverAPutBack`). An act that made a note, undone
/// and made again, ends with that note back in the Trash and its other rows as
/// she left them, which is the last pin here, HELD under P-1334-1.
///
/// The undo and the redo are the real ones (`UndoStack`), on the wire-shaped
/// road.
@Suite("VX-1334 — a structural act turned round after an upload whose reply was lost")
struct LostReplyStructuralActTests {
    /// The note as it reads: its paragraphs' words, in order.
    private func paragraphs(of note: String, on client: SyncClient) throws -> [String] {
        try client.db.read { db in
            try Queries.renderPost(db, containerID: note).map { $0.text ?? "(nothing to show)" }
        }
    }

    /// At rest: nothing waits to upload, and nothing sent is still unheard.
    private func expectAtRest(_ client: SyncClient) throws {
        #expect(try client.outboxCount() == 0, "\(client.name): an empty outbox")
        #expect(try client.sentRows().isEmpty, "\(client.name): nothing sent is still unheard")
    }

    // MARK: A cut, undone, then redone

    /// The two acts that cut a block's words and mint the rest as a block of
    /// its own.
    enum Cut: CaseIterable, Sendable { case divide, extract }

    struct RedoneCut: Sendable, CustomTestStringConvertible {
        let cut: Cut
        let next: NextSync
        /// Whether the minted block had been synced before the undo. If not,
        /// its FIRST upload is the undo's delete, and it comes back at base 0.
        let mintedBlockWasSynced: Bool
        var testDescription: String {
            "\(cut), \(next) first, the minted block \(mintedBlockWasSynced ? "synced before the undo" : "never synced")"
        }
    }

    static let redoneCuts: [RedoneCut] = Cut.allCases.flatMap { cut in
        [NextSync.download, .upload].flatMap { next in
            [false, true].map { RedoneCut(cut: cut, next: next, mintedBlockWasSynced: $0) }
        }
    }

    /// She cuts a paragraph in two and takes the cut back; that upload's reply
    /// is lost; she makes the cut again. The server holds the paragraph whole
    /// and the second half dead, both by her own hand, and the device holds
    /// the paragraph cut and the second half alive. Both halves stand in the
    /// note on both devices, and no conflict take is minted.
    @Test(arguments: redoneCuts)
    func aCutMadeAgainAfterItsUndoWentUnheardKeepsBothHalves(cell: RedoneCut) async throws {
        let world = try LostReplyWorld(cell.next)
        let undo = UndoStack()
        let (note, block, take) = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "n", profile: .generic)
            let minted = try ops.newBlock(in: post.id, text: "One. Two.", at: .end)
            return (post.id, minted.block.id, RowRef.take(minted.variant.id))
        }
        try await world.settle()
        let half = try world.b.with { _, _ -> [RowRef] in
            let ops = Operations(undoStack: undo)
            func rows(_ block: Block, _ take: Variant, _ placement: ContainerBlock, _ edge: Edge) -> [RowRef] {
                [RowRef(table: "block", id: block.id), RowRef.take(take.id),
                 RowRef(table: "container_block", id: placement.id), RowRef(table: "edge", id: edge.id)]
            }
            switch cell.cut {
            case .divide:
                let made = try ops.divide(block, cut: 5)
                return rows(made.block, made.variant, made.placement, made.edge)
            case .extract:
                let made = try ops.extract(block, span: 5..<9)
                return rows(made.block, made.variant, made.placement, made.edge)
            }
        }
        let cut = ["One.", "Two."]
        #expect(try paragraphs(of: note, on: world.b) == cut)
        if cell.mintedBlockWasSynced { try await world.settle() }

        #expect(try world.b.with { ops, _ in try undo.undoReporting(with: ops)?.changed } == true)
        #expect(try paragraphs(of: note, on: world.b) == ["One. Two."], "taken back")
        try await world.upload(landing: [take] + half)
        for row in half {
            #expect(await world.server.currentRow(table: row.table, rowID: row.id)?.isTombstoned == true,
                    "\(row.table): it went up dead")
        }
        #expect(try world.b.with { ops, _ in try undo.redoReporting(with: ops)?.changed } == true)
        #expect(try paragraphs(of: note, on: world.b) == cut, "made again")

        #expect(try await world.sync(cell.next, meeting: take) > 0, "B knew its own upload")
        #expect(try paragraphs(of: note, on: world.b) == cut, "both halves after B's next sync")
        try await world.settle()
        for client in world.both {
            #expect(try paragraphs(of: note, on: client) == cut, "\(client.name): both halves")
            for row in half {
                #expect(try client.db.deletedAt(row.table, row.id) == nil, "\(client.name): \(row.table)")
            }
            #expect(try world.conflictTakes(on: client) == 0, "\(client.name): conflict takes")
            try expectAtRest(client)
        }
    }

    // MARK: An act, undone

    /// The acts that release a row of the note's or the book's and mint
    /// another in its place.
    enum Act: CaseIterable, Sendable {
        /// Two paragraphs into one: both placements released.
        case merge
        /// A paragraph with two takes, divided: its placement released, two
        /// blocks minted.
        case fannedDivide
        /// A book's own copy of a note: the original's membership released,
        /// the copy and its membership minted.
        case bookGetsItsOwnCopy
    }

    /// She makes the act, its upload's reply is lost, and she takes the act
    /// back. What the act released stands again and what it minted is gone,
    /// on both devices: the note reads as before it, and the book holds the
    /// note it held.
    @Test(arguments: Act.allCases, [NextSync.download, .upload])
    func anActTakenBackAfterItsUploadWentUnheardIsTakenBackWhole(act: Act, next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let undo = UndoStack()
        let (note, book, first, spare, second) = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "n", profile: .generic).id
            let first = try ops.newBlock(in: post, text: "One. Two.", at: .end)
            let spare = try ops.branchVariant(first.block.id, from: first.variant.id)
            let second = try ops.newBlock(in: post, text: "Three.", at: .end)
            let book = try ops.createReading(name: "book", kind: .book).id
            _ = try ops.addPostToReading(post, to: book)
            return (post, book, first, spare, second)
        }
        try await world.settle()
        func bookHolds(_ client: SyncClient) throws -> [String] {
            try client.db.read { db in
                try String.fetchAll(db, sql: """
                    SELECT rp.post_id FROM reading_post rp
                    JOIN container c ON c.id = rp.post_id AND c.deleted_at IS NULL
                    WHERE rp.reading_id = ? AND rp.deleted_at IS NULL AND rp.status = 'member' ORDER BY rp.id
                    """, arguments: [book])
            }
        }
        let before = ["One. Two.", "Three."]
        #expect(try paragraphs(of: note, on: world.b) == before)

        let (released, minted) = try world.b.with { _, _ -> ([RowRef], [RowRef]) in
            let ops = Operations(undoStack: undo)
            switch act {
            case .merge:
                let made = try ops.merge(first.block.id, second.block.id)
                return ([made.releasedFirstPlacementID, made.releasedSecondPlacementID]
                            .map { RowRef(table: "container_block", id: $0) },
                        [RowRef(table: "block", id: made.block.id)])
            case .fannedDivide:
                let made = try ops.divideW(first.block.id, cuts: [first.variant.id: 5, spare.id: 9])
                return ([RowRef(table: "container_block", id: made.releasedPlacementID)],
                        [made.first, made.second].map { RowRef(table: "block", id: $0.block.id) })
            case .bookGetsItsOwnCopy:
                let made = try ops.divergePostForReading(note, in: book)
                return ([RowRef(table: "reading_post", id: made.originalMembershipID)],
                        [RowRef.note(made.copy.post.id), RowRef(table: "reading_post", id: made.copyMembershipID)])
            }
        }
        try await world.upload(landing: released + minted)
        for row in released {
            #expect(await world.server.currentRow(table: row.table, rowID: row.id)?.isTombstoned == true,
                    "\(row.table): the row it released went up dead")
        }
        #expect(try world.b.with { ops, _ in try undo.undoReporting(with: ops)?.changed } == true)

        func check(_ client: SyncClient, _ when: String) throws {
            #expect(try paragraphs(of: note, on: client) == before, "\(client.name), \(when): the note reads as before")
            #expect(try bookHolds(client) == [note], "\(client.name), \(when): the book holds the note")
            for row in released {
                #expect(try client.db.deletedAt(row.table, row.id) == nil, "\(client.name), \(when): \(row.table) stands")
            }
            for row in minted {
                #expect(try client.db.deletedAt(row.table, row.id) != nil, "\(client.name), \(when): \(row.table) is gone")
            }
        }
        try check(world.b, "taken back")
        #expect(try await world.sync(next, meeting: released[0]) > 0, "B knew its own upload")
        try check(world.b, "after B's next sync")
        try await world.settle()
        for client in world.both {
            try check(client, "at rest")
            #expect(try world.conflictTakes(on: client) == 0, "\(client.name): conflict takes")
            try expectAtRest(client)
        }
    }

    // MARK: An act made again, its piece never synced

    /// The acts whose minted piece this pin leaves unsynced: its first upload
    /// is the undo's delete.
    enum Remade: CaseIterable, Sendable { case merge, divide }

    /// She makes the act and takes it back before any sync; that upload's
    /// reply is lost; she makes the act again and this device UPLOADS, no
    /// download first. The act goes up whole, the minted piece with the rows
    /// it replaces, so another device that downloads next reads it whole.
    /// Held back alone, the piece would leave that device a note with both
    /// merged paragraphs gone, or the cut paragraph's first half by itself,
    /// until this device's next round.
    @Test(arguments: Remade.allCases)
    func anActMadeAgainReachesAnotherDeviceWholeInOneUpload(act: Remade) async throws {
        let world = try LostReplyWorld(.upload)
        let undo = UndoStack()
        let (note, first, second) = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "n", profile: .generic).id
            return (post, try ops.newBlock(in: post, text: "One. Two.", at: .end),
                    try ops.newBlock(in: post, text: "Three.", at: .end))
        }
        try await world.settle()
        let (piece, synced) = try world.b.with { _, _ -> ([RowRef], RowRef) in
            let ops = Operations(undoStack: undo)
            switch act {
            case .merge:
                let made = try ops.merge(first.block.id, second.block.id)
                return ([RowRef(table: "block", id: made.block.id), RowRef.take(made.variant.id),
                         RowRef(table: "container_block", id: made.placement.id)],
                        RowRef(table: "container_block", id: made.releasedFirstPlacementID))
            case .divide:
                let made = try ops.divide(first.block.id, cut: 5)
                return ([RowRef(table: "block", id: made.block.id), RowRef.take(made.variant.id),
                         RowRef(table: "container_block", id: made.placement.id)],
                        RowRef.take(first.variant.id))
            }
        }
        let made = switch act {
        case .merge: ["One. Two.\nThree."]
        case .divide: ["One.", "Two.", "Three."]
        }
        #expect(try paragraphs(of: note, on: world.b) == made)
        #expect(try world.b.with { ops, _ in try undo.undoReporting(with: ops)?.changed } == true)
        try await world.upload(landing: piece + [synced])
        for row in piece {
            let held = await world.server.currentRow(table: row.table, rowID: row.id)
            #expect(held?.isTombstoned == true && held?.syncVersion == 1, "\(row.table): its first upload is its delete")
        }
        #expect(try world.b.with { ops, _ in try undo.redoReporting(with: ops)?.changed } == true)
        #expect(try paragraphs(of: note, on: world.b) == made, "made again")

        #expect(try await world.sync(.upload, meeting: synced) > 0, "B knew its own upload")
        let waiting = try world.b.outboxCount()
        #expect(waiting == 0, "all of the act went up in that one upload")
        _ = try await world.a.pull()
        let between = try paragraphs(of: note, on: world.a)
        #expect(between == made, "A, before B's next round")
        try await world.settle()
        for client in world.both {
            #expect(try paragraphs(of: note, on: client) == made, "\(client.name)")
            #expect(try world.conflictTakes(on: client) == 0, "\(client.name): conflict takes")
            try expectAtRest(client)
        }
    }

    // MARK: An act that made a note, undone, then redone

    /// The notes a book shows, by the book's own read.
    private func notes(in book: String, on client: SyncClient) throws -> [String] {
        try client.db.read { db in try Queries.assembleReading(db, readingID: book).map(\.postID) }
    }

    /// "Diverge for This Book" made and synced, taken back with that upload's
    /// reply lost, and made again. The copy's own row is a note's, so her
    /// delete of it (the undo) wins over her redo and the copy goes back to
    /// the Trash (`isOwnDeleteMeetingAPutBack`), while the original's
    /// membership stays out as the redo left it: the book holds neither. HELD
    /// under P-1334-1, which decides whether a note's own delete should win.
    /// One Put back of the copy returns it to the slot it had.
    @Test(arguments: [NextSync.download, .upload])
    func aBooksOwnCopyMadeAgainAfterItsUndoWentUnheard(next: NextSync) async throws {
        let world = try LostReplyWorld(next)
        let undo = UndoStack()
        let (book, original) = try world.b.with { ops, _ in
            let post = try ops.createPost(title: "n", profile: .generic).id
            _ = try ops.newBlock(in: post, text: "One.", at: .end)
            let book = try ops.createReading(name: "book", kind: .book).id
            _ = try ops.addPostToReading(post, to: book)
            return (book, post)
        }
        try await world.settle()
        let made = try world.b.with { _, _ in
            try Operations(undoStack: undo).divergePostForReading(original, in: book)
        }
        let copy = made.copy.post.id
        try await world.settle()
        #expect(try notes(in: book, on: world.a) == [copy], "both devices hold the copy in the book")
        #expect(try world.b.with { ops, _ in try undo.undoReporting(with: ops)?.changed } == true)
        #expect(try notes(in: book, on: world.b) == [original], "taken back")
        try await world.upload(landing: [
            RowRef.note(copy), RowRef(table: "reading_post", id: made.copyMembershipID),
            RowRef(table: "reading_post", id: made.originalMembershipID),
        ])
        #expect(try world.b.with { ops, _ in try undo.redoReporting(with: ops)?.changed } == true)
        #expect(try notes(in: book, on: world.b) == [copy], "made again")

        try await world.sync(next, meeting: RowRef.note(copy))
        try await world.settle()
        for client in world.both {
            let held = try notes(in: book, on: client)
            withKnownIssue("VX-1334, P-1334-1: a note's own delete wins over the redo that brought the note back") {
                #expect(held == [copy], "\(client.name): the book holds the copy")
            }
        }
        try world.b.with { ops, _ in try ops.restoreContainer(copy) }
        try await world.settle()
        for client in world.both {
            #expect(try notes(in: book, on: client) == [copy], "\(client.name): one Put back")
            #expect(try paragraphs(of: copy, on: client) == ["One."], "\(client.name): with its words")
            try expectAtRest(client)
        }
    }
}
