//
//  BookcaseGatheringCountTests.swift
//  VariorumTests
//
//  VX-610 (the VX-1085 run, batch 4 — a rider, Suspected, seen once in the
//  VX-548 walk): a GATHERING's Bookcase row count lagged a wire mint behind
//  its own page.
//
//  The traced mechanism (batch 4's record): the board holds two tiers. The
//  HELD snapshot (`ShelfViewModel.start` → `Queries.bookcase`) reads
//  `reading`, `reading_post`, `reading_section`, `shelf` and the star list in
//  `setting` — and, since VX-231, a held delivery whose BOOKS moved re-reads
//  the ONE-SHOT half (`refreshAggregates`), where a gathering's count lives
//  (`bookcaseAggregates.gatheringCounts` — its assembly's size). A gathering
//  holds no rows: a note minted into it (her door's `newPostInGathering`, the
//  wire's `create_note` into a gathering) writes `container`, its blocks and
//  `post_tag` — none of the held region's tables but `setting` for a star —
//  so the held snapshot never moves, nothing re-reads the one-shot, and the
//  row keeps the count from before the mint until the board's next
//  appearance or act.
//
//  `aNoteMintedIntoAGatheringFromOutsideTheBoardMovesItsCount` is the
//  confirm (written on the pre-fix tree, alone — red there by the trace);
//  `typingInAGatheringsNoteNeverReReadsTheOneShot` guards the fix's P1 letter
//  (green on both trees by nature: the old board never re-read at all).
//

import Dependencies
import Foundation
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withGatheringBookcase<T>(
    _ body: @MainActor (AppSession, AppDatabase, UserDefaults) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    // Never the Debug app's `.standard` — a scratch suite (R1-7's lesson).
    let suite = "bookcase-gathering-count-\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    return try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 61))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db, defaults)
    }
}

@MainActor
@Suite("Bookcase gathering count after an outside mint (VX-610)", .serialized)
struct BookcaseGatheringCountTests {
    private func settle(_ until: () -> Bool) async {
        for _ in 0..<300 where !until() { try? await Task.sleep(for: .milliseconds(10)) }
    }

    /// A gathering on `#errand` holding one note, made through the operations.
    private func gathering(_ session: AppSession) throws -> (id: String, firstNote: String) {
        let ops = session.operations
        let tag = try ops.createTag(name: "errand")
        let reading = try ops.createReading(
            name: "errands", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
        let note = try ops.createPost(title: "post the parcel")
        _ = try ops.applyTag(tag.id, toPost: note.id)
        return (reading.id, note.id)
    }

    /// **VX-610's sighting, the shape exactly.** The board is up (its held
    /// snapshot running, its one-shot read on appearance) and shows the
    /// gathering's one note; a note is then minted INTO the gathering through
    /// the operations alone — what a client's `create_note` into a gathering
    /// does (the mint wears the rule's tag), with no board door anywhere. The
    /// store's own count moves to 2; the row's must follow it. RED on the
    /// pre-fix tree: the row stays at 1 (nothing woke the one-shot).
    @Test func aNoteMintedIntoAGatheringFromOutsideTheBoardMovesItsCount() async throws {
        try await withGatheringBookcase { session, db, defaults in
            let (gatheringID, _) = try gathering(session)

            let model = ShelfViewModel(session: session, defaults: defaults)
            let observe = Task { await model.start() }
            defer { observe.cancel() }
            await model.refreshAggregates()  // the board's appearance (`ShelfView`'s .task)
            await settle { model.books.contains { $0.reading.id == gatheringID } }
            #expect(model.gatheringCounts[gatheringID] == 1,
                    "premise: the board read the gathering's count on appearance")
            let readsBefore = model.oneShotReads

            // THE OUTSIDE MINT — no board door, no `refreshAggregates` call.
            _ = try session.operations.newPostInGathering(gatheringID)
            let stored = try #require(try await db.read {
                try Queries.bookcaseAggregates($0, wingID: "").gatheringCounts[gatheringID]
            })
            #expect(stored == 2, "premise: the store's own count of the gathering")

            await settle { model.gatheringCounts[gatheringID] == stored }
            print("VX-610 COUNT: row \(model.gatheringCounts[gatheringID] ?? -1) · store \(stored) · "
                + "one-shot re-reads since appearance \(model.oneShotReads - readsBefore)")
            let shown = model.gatheringCounts[gatheringID] ?? -1
            #expect(model.gatheringCounts[gatheringID] == stored,
                    "the row's count follows the mint — \(shown) shown, \(stored) stored")
            let row = try #require(model.books.first { $0.reading.id == gatheringID })
            #expect(BookcaseRowMeta.facts(
                        row, words: nil, progress: nil,
                        gatheringCount: model.gatheringCounts[gatheringID],
                        archived: 0).hasPrefix("2 notes"),
                    "the row as drawn says the fresh count")
        }
    }

    /// **The fix's P1 letter.** Whatever lets the one-shot follow a mint into
    /// a gathering may follow the APPLYING acts (a tag, a star, a mint wearing
    /// them), never autosave: typing in the gathering's own note — many
    /// autosaves — re-reads nothing. Green on both trees by nature (the old
    /// board never re-read); it guards the fix.
    @Test func typingInAGatheringsNoteNeverReReadsTheOneShot() async throws {
        try await withGatheringBookcase { session, _, defaults in
            let (gatheringID, noteID) = try gathering(session)
            let variantID = try session.operations.newBlock(
                in: noteID, text: "weigh it at home", registeringUndo: false).variant.id

            let model = ShelfViewModel(session: session, defaults: defaults)
            let observe = Task { await model.start() }
            defer { observe.cancel() }
            await model.refreshAggregates()
            await settle { model.gatheringCounts[gatheringID] == 1 }
            try? await Task.sleep(for: .milliseconds(150))
            let reads = model.oneShotReads

            var text = "weigh it at home"
            for i in 0..<40 {
                text += " typed\(i)"
                try session.operations.autosave(variantID, text: text, charDelta: 7)
            }
            try? await Task.sleep(for: .milliseconds(400))
            #expect(model.oneShotReads == reads,
                    "autosave never re-reads the store-wide one-shot (\(model.oneShotReads - reads) re-reads)")
        }
    }
}
