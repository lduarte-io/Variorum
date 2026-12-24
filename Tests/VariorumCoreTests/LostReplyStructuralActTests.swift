import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// A structural act is several rows, and its undo or redo turns all of them
/// round at once. When the upload that carried it lost its reply, each of
/// those rows comes back as this device sent it, some of them dead, and she
/// has turned the act round since. The rule keeps every one of them as she
/// left it (`SyncEngine.meetServerRow`): kept for one row and dropped for
/// another, the act would end in a state that never existed, with words no
/// surface shows. A placement a merge released is not a deleted note.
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
        /// its FIRST upload is the undo's delete: a refused upload puts it off
        /// (`refusalMustWait`) and the next download meets it.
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
}
