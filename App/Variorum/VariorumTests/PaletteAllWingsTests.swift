//
//  PaletteAllWingsTests.swift
//  VariorumTests (Mac)
//
//  VX-1041 — ⌘K's last row (P-1086-A-8; R-1036-27, W-8 as drawn): while more
//  than one wing takes part the palette's results end with "Search all wings
//  for “‹words›” ›" after "All matches in the Library ›"; its press re-asks
//  the same words across the wings taking part in place, for this open only;
//  "All matches in the Library ›" pressed after widening opens the Library in
//  All wings with the words. FEATURE pins — a new row, no red-on-old.
//

import Dependencies
import Foundation
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1041 — ⌘K's search all wings row", .serialized)
struct PaletteAllWingsTests {
    private func withPalette<T>(
        _ body: @MainActor (AppSession, PaletteModel, _ studio: String) async throws -> T
    ) async throws -> T {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
        return try await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = DateGenerator {
                start.addingTimeInterval(Double(tick.withValue { v -> Int in defer { v += 1 }; return v }))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1041))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            let studio = try ops.createWing(name: "Studio").id
            for (title, wing) in [("home ferry", ""), ("studio ferry", studio)] {
                let note = try ops.createPost(title: title, wingId: wing)
                _ = try ops.newBlock(in: note.id, text: "the ferry left at dawn")
            }
            return try await body(session, PaletteModel(session: session), studio)
        }
    }

    private func titles(_ model: PaletteModel) -> [String] {
        model.items.filter { $0.kind == .post }.map(\.title)
    }

    /// The row follows "All matches", its words the field's; the palette asks
    /// the standing wing until it is pressed.
    @Test func theRowEndsTheResultsWhileMoreThanOneWingTakesPart() async throws {
        try await withPalette { _, model, _ in
            model.query = "ferry"
            await model.refresh()
            #expect(titles(model) == ["home ferry"], "the palette stays in her wing")
            let kinds = model.items.suffix(2).map(\.kind)
            #expect(kinds == [.allMatches, .searchAllWings])
            #expect(model.items.last?.title == CommandPaletteCopy.searchAllWings("ferry"))
            #expect(model.items.last?.title == "Search all wings for \u{201C}ferry\u{201D} \u{203A}")
        }
    }

    /// Pressed, the same words are re-asked across the wings in place; the
    /// row has done its work and goes; "All matches" now opens the All Wings
    /// Library; the next open starts in her wing again.
    @Test func itsPressWidensInPlaceUntilThePaletteCloses() async throws {
        try await withPalette { _, model, _ in
            model.query = "ferry"
            await model.refresh()
            await model.widenToAllWings()
            #expect(Set(titles(model)) == ["home ferry", "studio ferry"], "both wings answer")
            #expect(!model.items.contains { $0.kind == .searchAllWings }, "the row has done its work")

            var library: String?
            var allWings: String?
            let road = try #require(model.items.first { $0.kind == .allMatches })
            model.execute(
                road, onOpen: { _, _ in },
                onSearchLibrary: { library = $0 }, onSearchAllWings: { allWings = $0 })
            #expect(allWings == "ferry" && library == nil, "the road opens the All Wings Library")

            model.query = "ferry d"
            await model.refresh()
            #expect(model.widened, "typing on keeps the wider scope while the palette is open")

            await model.prepare()
            model.query = "ferry"
            await model.refresh()
            #expect(!model.widened && titles(model) == ["home ferry"], "a new open starts in her wing")
        }
    }

    /// With one wing taking part there is nothing wider to ask: no row.
    @Test func noRowWhileOneWingTakesPart() async throws {
        try await withPalette { session, model, studio in
            try session.operations.setWingTakesPartInAll(studio, false)
            model.query = "ferry"
            await model.refresh()
            #expect(model.items.last?.kind == .allMatches)
            #expect(!model.items.contains { $0.kind == .searchAllWings })
        }
    }
}
