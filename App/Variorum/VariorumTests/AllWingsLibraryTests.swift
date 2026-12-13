//
//  AllWingsLibraryTests.swift
//  VariorumTests (Mac)
//
//  VX-1041 — THE ALL WINGS LIBRARY's faces (R-1036-22/-23/-36/-41;
//  `notes/plans/vx-1086-execution-plan.md` §3 P-1086-A-4…A-7). The window's
//  Library model holds the pick (in memory, per window), reads the store's
//  span of wings taking part, keys its place on it, ends it on a deliberate
//  switch and never on the cross-wing follow, and falls back with one wing;
//  the band's chip reads "in: all wings"; the masthead's old line is gone.
//  FEATURE pins — a new scope, no red-on-old — except the two single-row
//  fixes of the inventory (`notes/plans/vx-1086/batch-3-record.md` §2a), the
//  one-wing fallback, the bulk Tag line's count and the standing wing's live
//  suggestions:
//
//  RED ON OLD, by behavioural revert (one each, never combined):
//  - R7, `aRowsTagSuggestionsAreItsOwnWings` — make
//    `LibraryCatalogModel.suggestedTags(for:standing:)` return `standing`:
//    Studio's row suggests Home's tags;
//  - R12, `aRowsWingDoorsStartFromItsOwnWing` — drop `fromWing: hit.wingID,`
//    from `LibraryCatalogView.postRowMenu`'s `WingNoteDoors`: the catalog's
//    row menu no longer hands the row's wing (a context menu is not readable
//    from a hosted test, so the call site is read; the destinations' rule is
//    `WingsModel.destinations`, pinned by `WingDestinationsDeadWingTests`);
//  - `oneWingFallsBackToTheStandingWing` — drop `wings.onlyHomeLeft = …` from
//    `RootView.wireAllWings`: a wing made after the last other one went,
//    with no Library read between, brings the All Wings pick back;
//  - `theBulkTagLineCountsOnlyTheNotesStillLive` — in `applyTagPath`,
//    `of: plan.notes` → `of: postIDs.count`: a note deleted since the pick is
//    counted "of";
//  - `theStandingWingsRowsSuggestItsLiveTags` — in
//    `LibraryCatalogModel.vocabulary(ofWing:standing:)`,
//    `wing == session.wing.currentID ? standing : wingVocabularies[wing]` →
//    `wingVocabularies[wing]`: Home's row still suggests the renamed `essays`.
//

import AppKit
import Dependencies
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1041 — the All Wings Library's scope and faces", .serialized, .leftWindowsLetGo)
struct AllWingsLibraryTests {
    private final class Clock: @unchecked Sendable {
        private let state = LockIsolated(Date(timeIntervalSince1970: 1_782_864_000))
        func next() -> Date {
            state.withValue { value in
                defer { value = value.addingTimeInterval(11) }
                return value
            }
        }
    }

    /// Home, Studio and Attic (Attic switched out of all wings). Each holds a
    /// note saying "ferry"; Home's wears `essays`, Studio's `drafts`.
    private struct World {
        let studio: String, attic: String
        let home1: String, studio1: String, attic1: String
    }

    private func withLibrary<T>(
        _ body: @MainActor (AppSession, WingsModel, LibraryCatalogModel, World) async throws -> T
    ) async throws -> T {
        let db = try AppDatabase.inMemory()
        let clock = Clock()
        return try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = DateGenerator { clock.next() }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1041))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            let studio = try ops.createWing(name: "Studio").id
            let attic = try ops.createWing(name: "Attic").id
            func note(_ title: String, _ wing: String, tag: VariorumCore.Tag) throws -> String {
                let post = try ops.createPost(title: title, wingId: wing)
                _ = try ops.newBlock(in: post.id, text: "\(title) took the ferry")
                _ = try ops.applyTag(tag.id, toPost: post.id)
                return post.id
            }
            let world = World(
                studio: studio, attic: attic,
                home1: try note("home one", "", tag: try ops.createTag(name: "essays")),
                studio1: try note("studio one", studio, tag: try ops.createTag(name: "drafts", wingID: studio)),
                attic1: try note("attic one", attic, tag: try ops.createTag(name: "attic", wingID: attic)))
            try ops.setWingTakesPartInAll(attic, false)
            let suite = "vx-1041-all-wings-\(UUID().uuidString)"
            let defaults = try #require(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            let wings = WingsModel(session: session)
            await wings.load()
            let model = LibraryCatalogModel(session: session, defaults: defaults)
            RootView.wireAllWings(wings: wings, catalog: model)
            return try await body(session, wings, model, world)
        }
    }

    // MARK: - The scope

    /// Picked, the Library lists every wing taking part as one library — a
    /// wing switched out is absent — each row saying its wing, while the app
    /// stands where it stood; a search there answers across them too.
    @Test func theAllWingsLibraryListsEveryWingTakingPart() async throws {
        try await withLibrary { session, _, model, w in
            await model.search()
            #expect(Set(model.noteHits.map(\.id)) == [w.home1], "the premise: Home's Library")
            #expect(model.noteHits.allSatisfy { $0.wingID == nil }, "a one-wing row says no wing")

            model.showAllWings()
            #expect(model.showsAllWings && model.wingKey == LibraryCatalogModel.allWingsKey)
            await model.search()
            #expect(Set(model.noteHits.map(\.id)) == [w.home1, w.studio1], "Attic is switched out")
            let wingOf = Dictionary(uniqueKeysWithValues: model.noteHits.map { ($0.id, $0.wingID) })
            #expect(wingOf[w.home1] == "" && wingOf[w.studio1] == w.studio, "each row says its wing")
            #expect(session.wing.currentID == "", "the standing wing never moves")

            model.query = "ferry"
            await model.search()
            #expect(Set(model.noteHits.map(\.id)) == [w.home1, w.studio1], "the search answers both")
            #expect(model.searchState.wings.isAllWings)
            #expect(model.noteHits.first { $0.id == w.studio1 }?.wingID == w.studio, "a group's head says its wing")
        }
    }

    /// The sidebar's field asks the Library's own scope.
    @Test func theSidebarFieldAsksTheLibrarysScope() async throws {
        try await withLibrary { _, _, model, w in
            model.showAllWings()
            model.takeSidebarQuestion("ferry", startingANewSearch: true)
            await model.search()
            #expect(Set(model.noteHits.map(\.id)) == [w.home1, w.studio1])
        }
    }

    /// Any deliberate switch ends it (the ▾ list, ⌘L, ⌘1–⌘9, a cycle — the one
    /// road `WingsModel.goTo`); the cross-wing follow after an open does not;
    /// the Library masthead's word, pressed while it reads "All wings",
    /// returns to the standing wing and moves her nowhere.
    @Test func aDeliberateSwitchEndsItAndTheFollowDoesNot() async throws {
        try await withLibrary { session, wings, model, w in
            model.showAllWings()
            session.wing.switchTo(w.studio)   // the follow's own road
            #expect(model.showsAllWings && model.wingKey == LibraryCatalogModel.allWingsKey,
                    "the follow keeps the All Wings Library and its place key")

            wings.cycleInPlace()
            #expect(!model.showsAllWings, "the word returns the Library to the standing wing")
            #expect(session.wing.currentID == w.studio, "…and moves her nowhere")
            wings.cycleInPlace()
            #expect(session.wing.currentID != w.studio, "the next press cycles as ever")

            model.showAllWings()
            wings.goTo("", saying: false)
            #expect(!model.showsAllWings, "the ▾ list's pick ends it")
            model.showAllWings()
            wings.switchSaying(w.studio)
            #expect(!model.showsAllWings, "⌘L's commit ends it")
            model.showAllWings()
            #expect(wings.answer(.goTo("")))
            #expect(!model.showsAllWings, "⌘1–⌘9 end it")
            model.showAllWings()
            wings.cycle()
            #expect(!model.showsAllWings, "the Bookcase's cycle ends it")
        }
    }

    /// With one wing there is no All Wings Library; once the last other wing
    /// is gone the Library is the standing wing's, and a wing made later does
    /// not bring the old pick back — with no read of the Library between (a
    /// Library not mounted while the wing went: the window's wings brain
    /// lets the pick go at the read that finds Home alone).
    /// RED ON OLD — its one revert: drop the `wings.onlyHomeLeft = …` line
    /// from `RootView.wireAllWings` (the pick then clears only inside a
    /// Library read, and the wing made later brings it back).
    @Test func oneWingFallsBackToTheStandingWing() async throws {
        try await withLibrary { session, wings, model, w in
            let ops = session.operations
            for wing in [w.studio, w.attic] { _ = try ops.moveWingContents(from: wing, to: "") }
            try ops.deleteWing(w.studio)
            await wings.load()
            #expect(wings.rows.count == 2)
            model.showAllWings()
            #expect(model.showsAllWings)
            try ops.deleteWing(w.attic)
            await wings.load()
            #expect(!model.showsAllWings, "one wing: no All Wings Library")
            #expect(model.wingKey == session.wing.currentID)
            _ = try ops.createWing(name: "Later")
            await wings.load()
            #expect(!model.showsAllWings, "the pick was let go with the last other wing")
        }
    }

    // MARK: - The two single-row fixes (the inventory's R7 and R12)

    /// R7: a row's tag "+" suggests its OWN wing's tags — never the standing
    /// wing's, whose path the row's wing would then mint.
    @Test func aRowsTagSuggestionsAreItsOwnWings() async throws {
        try await withLibrary { session, _, model, w in
            let standing = try await session.database.read { try Queries.allTags($0, wingID: "") }
            #expect(standing.map(\.path) == ["essays"], "the premise: Home's vocabulary")
            model.showAllWings()
            await model.search()
            let studioRow = try #require(model.noteHits.first { $0.id == w.studio1 })
            let homeRow = try #require(model.noteHits.first { $0.id == w.home1 })
            #expect(model.suggestedTags(for: studioRow, standing: standing).map(\.path) == ["drafts"],
                    "Studio's row suggests Studio's tags")
            #expect(model.suggestedTags(for: homeRow, standing: standing).map(\.path) == ["essays"])

            let view = try Self.source("Features/Library/LibraryCatalogView.swift")
            #expect(view.components(separatedBy: "model.suggestedTags(for: hit, standing: tags.tags)").count == 3,
                    "both renderers (the List row and the card) hand the row its own wing's tags")
        }
    }

    /// The rows of the wing she stands in suggest that wing's LIVE vocabulary
    /// (the window's, handed in as `standing`), so a tag renamed outside a row
    /// act is never offered by its old path, which a pick would mint again;
    /// another wing's rows suggest that wing's own. The bulk Tag menu reads
    /// the same, and after the cross-wing follow the wing she now stands in
    /// is the one read live.
    @Test func theStandingWingsRowsSuggestItsLiveTags() async throws {
        try await withLibrary { session, _, model, w in
            let ops = session.operations
            model.showAllWings()
            await model.search()
            let essays = try #require(try await session.database.read {
                try Queries.allTags($0, wingID: "").first { $0.path == "essays" }
            })
            try ops.renameTag(essays.id, newName: "essay")   // Settings ▸ Tags' road, not a row act
            let home = try await session.database.read { try Queries.allTags($0, wingID: "") }
            #expect(home.map(\.path) == ["essay"], "the premise: Home's vocabulary now")
            let homeRow = try #require(model.noteHits.first { $0.id == w.home1 })
            let studioRow = try #require(model.noteHits.first { $0.id == w.studio1 })
            #expect(model.suggestedTags(for: homeRow, standing: home).map(\.path) == ["essay"],
                    "her wing's row suggests its tags as they are now")
            #expect(model.suggestedTags(for: studioRow, standing: home).map(\.path) == ["drafts"],
                    "another wing's row suggests its own wing's, never hers")
            #expect(model.bulkTagOffers([w.home1, w.studio1], standing: home).map(\.path) == ["drafts", "essay"],
                    "the bulk Tag menu reads the same")

            _ = try ops.createTag(name: "sketches", wingID: w.studio)
            session.wing.switchTo(w.studio)   // the follow's own road
            #expect(model.showsAllWings, "the premise: the follow keeps All wings")
            let studio = try await session.database.read { try Queries.allTags($0, wingID: w.studio) }
            #expect(Set(model.suggestedTags(for: studioRow, standing: studio).map(\.path)) == ["drafts", "sketches"],
                    "the wing she now stands in is read live")
            #expect(!model.suggestedTags(for: homeRow, standing: studio).contains { $0.wingId == w.studio },
                    "Home's row is never handed Studio's vocabulary")
        }
    }

    /// R12: a row's Move / Copy to Wing starts from the ROW's wing — every wing
    /// but its own (Studio's row is offered Home, never Studio).
    @Test func aRowsWingDoorsStartFromItsOwnWing() async throws {
        try await withLibrary { _, wings, model, w in
            model.showAllWings()
            await model.search()
            let studioRow = try #require(model.noteHits.first { $0.id == w.studio1 })
            let offered = wings.destinations(from: studioRow.wingID ?? wings.currentID).map(\.id)
            #expect(!offered.contains(w.studio) && offered.contains(""), "every wing but the row's own")

            let view = try Self.source("Features/Library/LibraryCatalogView.swift")
            #expect(view.contains("wings: wings, postID: hit.id, title: hit.title,")
                    && view.contains("fromWing: hit.wingID,"),
                    "the row menu's wing doors are handed the row's own wing")
        }
    }

    // MARK: - The bulk acts by path (P-1086-A-12, PROVISIONAL)

    /// A pick spanning three wings: the Tag menu lists each path once; Tag
    /// gives each note its OWN wing's tag of the path, leaves the note whose
    /// wing has none as it is (minting nothing) and says so in one line.
    @Test func aMixedPickIsTaggedEachInItsOwnWing() async throws {
        try await withLibrary { session, _, model, w in
            let ops = session.operations
            try ops.setWingTakesPartInAll(w.attic, true)
            let studioEssays = try ops.createTag(name: "essays", wingID: w.studio)
            let homeEssays = try #require(try await session.database.read {
                try Queries.allTags($0, wingID: "").first { $0.path == "essays" }
            })
            model.showAllWings()
            await model.search()
            let pick: Set<String> = [w.home1, w.studio1, w.attic1]
            let paths = model.bulkTagOffers(pick, standing: []).map(\.path)
            #expect(paths == ["attic", "drafts", "essays"], "each path once, every picked wing's")

            await model.applyTagPath("essays", to: Array(pick))
            let worn = try await session.database.read { try TagChips.load($0, postIDs: Array(pick)) }
            #expect(worn[w.home1]?.contains { $0.id == homeEssays.id } == true, "Home's note wears Home's")
            #expect(worn[w.studio1]?.contains { $0.id == studioEssays.id } == true, "Studio's wears Studio's")
            #expect(worn[w.attic1]?.contains { $0.path == "essays" } != true, "Attic's is left as it is")
            let atticTags = try await session.database.read { try Queries.allTags($0, wingID: w.attic) }
            #expect(!atticTags.contains { $0.path == "essays" }, "nothing is minted")
            #expect(model.lastError == "Tagged 2 of 3 notes. Attic has no tag \u{201C}essays\u{201D}.")
        }
    }

    /// The act's line counts the picked notes still live: a note deleted
    /// since the pick takes no turn and is not counted "of".
    /// RED ON OLD — its one revert: in `applyTagPath`, `of: plan.notes` →
    /// `of: postIDs.count` (the line reads "of 3").
    @Test func theBulkTagLineCountsOnlyTheNotesStillLive() async throws {
        try await withLibrary { session, _, model, w in
            let ops = session.operations
            let gone = try ops.createPost(title: "gone since the pick").id
            model.showAllWings()
            await model.search()
            try ops.deleteContainer(gone)
            await model.applyTagPath("essays", to: [w.home1, w.studio1, gone])
            #expect(model.lastError == "Tagged 1 of 2 notes. Studio has no tag \u{201C}essays\u{201D}.")
        }
    }

    /// Untag lists each worn path once and takes each note's own tag off.
    @Test func untagByPathTakesEachNotesOwnTagOff() async throws {
        try await withLibrary { session, _, model, w in
            let ops = session.operations
            let studioEssays = try ops.createTag(name: "essays", wingID: w.studio)
            _ = try ops.applyTag(studioEssays.id, toPost: w.studio1)
            model.showAllWings()
            // The listing's own read loads the near pages' worn tags — every
            // listed row's, another wing's included (what its pills draw
            // from). A second replacing load here would find those pages
            // already loaded, read nothing, and land that empty answer over
            // them; the product never asks one outside its read.
            await model.search()
            #expect(Set(model.postTags[w.home1]?.map(\.path) ?? []) == ["essays"], "Home's row wears its tags")
            #expect(Set(model.postTags[w.studio1]?.map(\.path) ?? []) == ["drafts", "essays"],
                    "another wing's row wears its own tags")
            let pick: Set<String> = [w.home1, w.studio1]
            #expect(model.bulkWornOffers(pick).filter { $0.path == "essays" }.count == 1, "one row per path")
            #expect(model.tagsOn(pick).filter { $0.path == "essays" }.count == 2, "premise: two wings' tags of one path")

            await model.removeTagPath("essays", from: Array(pick))
            let worn = try await session.database.read { try TagChips.load($0, postIDs: Array(pick)) }
            #expect(worn.values.allSatisfy { !$0.contains { $0.path == "essays" } }, "both taken off")
            #expect(worn[w.studio1]?.contains { $0.path == "drafts" } == true, "nothing else moves")
        }
    }

    /// A one-wing listing's pick is offered the standing wing's vocabulary as
    /// it is.
    @Test func aOneWingPickIsOfferedItsWingsTagsAsEver() async throws {
        try await withLibrary { session, _, model, w in
            await model.search()
            let standing = try await session.database.read { try Queries.allTags($0, wingID: "") }
            #expect(model.bulkTagOffers([w.home1], standing: standing) == standing)
        }
    }

    /// The listed wings' vocabularies (each row's "+" suggestions) are read
    /// once per span, not per question: a tag made in Studio outside the
    /// listing's rows is not read by the next keystroke's question, and is by
    /// the in-place re-ask every row act runs.
    @Test func theWingsVocabulariesAreReadOncePerSpanAndAgainAfterARowAct() async throws {
        try await withLibrary { session, _, model, w in
            model.showAllWings()
            await model.search()
            #expect(model.wingVocabularies[w.studio]?.map(\.path) == ["drafts"], "the premise: Studio's")
            _ = try session.operations.createTag(name: "sketches", wingID: w.studio)
            model.query = "ferry"
            await model.search()
            #expect(model.wingVocabularies[w.studio]?.map(\.path) == ["drafts"],
                    "a new question over the same span reads no vocabulary")
            await model.refresh()
            #expect(Set(model.wingVocabularies[w.studio]?.map(\.path) ?? []) == ["drafts", "sketches"],
                    "a row act's re-ask reads them again")
            model.leaveAllWings()
            await model.search()
            #expect(model.wingVocabularies.isEmpty, "a one-wing listing holds none")
        }
    }

    // MARK: - The faces

    /// The masthead's quiet line is gone in every scope (R-1036-23).
    @Test func theMastheadsLineIsGone() throws {
        #expect(!(try Self.source("Features/Library/LibraryCatalogView.swift"))
            .contains("everything \u{2014} sortable, searchable"))
    }

    /// The ▾ list's "All wings" is one declared act, rendered by the switcher.
    @Test func theEntryIsOneDeclaredAct() {
        #expect(CapabilityRegistry.all.filter { $0.id == .showAllWings }.count == 1)
        #expect(CapabilityRegistry.capability(.showAllWings).doors == [.surface])
        #expect(WingSwitcherMenu.surfaceCapabilities.contains(.showAllWings))
    }

    private nonisolated static func pumpRunLoop(_ seconds: TimeInterval) {
        MainActor.assumeIsolated {
            RunLoop.main.run(until: Date().addingTimeInterval(seconds))
        }
    }

    private static func settle(_ window: NSWindow, _ hosting: NSView, _ seconds: TimeInterval = 0.6) async {
        let deadline = Date().addingTimeInterval(seconds)
        while Date() < deadline {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pumpRunLoop(0.03)
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
        }
    }

    /// The band's place chip reads "in: all wings" in the All Wings Library
    /// (R-1036-41) and the wing's name elsewhere, in both voices.
    @Test(arguments: [ThemeVoice.terminal, .study])
    func theBandsChipReadsAllWings(voice: ThemeVoice) async throws {
        #if DEBUG
        try await withLibrary { session, wings, model, _ in
            try session.operations.setThemeVoice(voice)
            let theme = ThemeStore(session: session)
            let observing = Task { await theme.start() }
            defer { observing.cancel() }
            LibrarySearchDrawnOracle.reset()
            let window = NSWindow(
                contentRect: NSRect(x: 40, y: 40, width: 1_100, height: 700),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let hosting = NSHostingView(rootView: AnyView(
                LibraryCatalogView(
                    session: session, model: model, library: LibraryViewModel(session: session),
                    tags: TagsViewModel(session: session), onOpen: { _ in }, wings: wings)
                .environment(theme)
                .environment(wings)))
            hosting.frame = NSRect(x: 0, y: 0, width: 1_100, height: 700)
            window.contentView = hosting
            window.orderFrontRegardless()
            defer {
                window.orderOut(nil)
                window.contentView = nil
                window.close()
            }
            await Self.settle(window, hosting, 1.0)
            let tokens = theme.tokens(for: .light)
            model.query = "ferry"
            await model.search()
            await Self.settle(window, hosting)
            #expect(LibrarySearchDrawnOracle.drawn(.wingChip, in: session)
                    == tokens.chromeLabel(LibrarySearchCopy.wingChip(WingWords.home)),
                    "\(voice): the premise — Home's chip")
            model.showAllWings()
            await model.search()
            await Self.settle(window, hosting)
            #expect(LibrarySearchDrawnOracle.drawn(.wingChip, in: session) == tokens.chromeLabel("in: all wings"),
                    "\(voice): the chip reads in: all wings, not \(LibrarySearchDrawnOracle.drawn(.wingChip, in: session) ?? "nil")")
        }
        #endif
    }

    /// The app target's source, read for the call-site checks above.
    private static func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Variorum")
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }
}
