//
//  BookTagsSwitchTests.swift
//  VariorumTests
//
//  **VX-1038 (T-5 / R-1036-39) — the per-book tags switch's face**: the
//  positions in the ruling's order, hidden first — three wherever a rule
//  places notes (a gathering, and since VX-1103's re-ruling a book that
//  collects by a rule), two on a book with no rule; each named on the chip and
//  in the menu; the help line true where it is drawn; the chip's act chooses
//  exactly the picked position. Pure (a value and a closure), so it runs
//  headless too — and, mounted, both hosts (the Outline's title row and the
//  List's top) offer what their book's rule says. The memory per book is
//  `BookCardTagsTests`; the positions' pills are `NotePlacingTagsTests` (core).
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1038 — the per-book tags switch's face", .leftWindowsLetGo)
struct BookTagsSwitchTests {
    /// VX-1103 (her ruling): the middle position is "non-rule tags" — the
    /// chip's short form "tags: non-rule" (PROVISIONAL P-1101-B1-1).
    @Test func theChipNamesThePositionInForce() {
        #expect(BookTagsSwitchCopy.chip(.hidden) == "tags: hidden")
        #expect(BookTagsSwitchCopy.chip(.otherTags) == "tags: non-rule")
        #expect(BookTagsSwitchCopy.chip(.allTags) == "tags: all")
    }

    /// VX-1103, re-ruled: where a rule places notes the menu offers the three
    /// positions in order; a book with no rule two — the core rule's offer,
    /// worded.
    @Test func theMenuOffersWhatTheReadingsRuleOffersInOrder() {
        #expect(BookTagsShown.offered(rulePlacesNotes: true).map(BookTagsSwitchCopy.row)
                == ["Hidden", "Non-rule tags", "All tags"])
        #expect(BookTagsShown.offered(rulePlacesNotes: false).map(BookTagsSwitchCopy.row) == ["Hidden", "All tags"])
    }

    private static let places: [(ReadingKind, Bool)] = [
        (.gathering, true), (.gathering, false), (.book, true), (.book, false),
    ]

    @Test func everyWordIsSentenceCaseAndNamesNoPlatformDoor() {
        let words = BookTagsShown.allCases.flatMap { [BookTagsSwitchCopy.chip($0), BookTagsSwitchCopy.row($0)] }
            + Self.places.map { BookTagsSwitchCopy.help(on: $0.0, rulePlacesNotes: $0.1) }
        for word in words {
            #expect(word.uppercased() != word, "no shouty caps: \(word)")
            #expect(!word.contains("TAGS") && !word.contains("ALL"), "\(word)")
            #expect(!word.lowercased().contains("other"), "VX-1103: the rejected word is gone: \(word)")
        }
        for (kind, ruled) in Self.places {
            #expect(BookTagsSwitchCopy.help(on: kind, rulePlacesNotes: ruled).contains("this Mac"),
                    "\(kind) (\(ruled)): the memory's reach said plainly")
        }
    }

    /// VX-1103, re-ruled: the help line is true where it is drawn — a
    /// gathering's names the middle position; a book that collects by a rule
    /// names it in the book's words (PROVISIONAL P-1101-B3-3); where no rule
    /// places notes — a book with no rule, and since the VX-1101 ladder's R1-8
    /// a gathering whose rule names no tag (P-1101-L1-1) — the line never
    /// mentions a position it does not offer.
    @Test func theHelpLineSaysWhatIsTrueWhereItIsDrawn() {
        let gathering = BookTagsSwitchCopy.help(on: .gathering, rulePlacesNotes: true)
        #expect(gathering.contains("non-rule tags"))
        #expect(gathering.contains("this gathering"))
        let plainGathering = BookTagsSwitchCopy.help(on: .gathering, rulePlacesNotes: false)
        #expect(plainGathering.contains("this gathering"), "R1-8: still the gathering's own words")
        #expect(!plainGathering.contains("non-rule"),
                "R1-8: a gathering whose rule names no tag offers no middle position, so its line names none")
        #expect(!plainGathering.contains("rule"))
        let ruledBook = BookTagsSwitchCopy.help(on: .book, rulePlacesNotes: true)
        #expect(ruledBook.contains("non-rule tags"))
        #expect(ruledBook.contains("this book\u{2019}s rule collects by"))
        #expect(!ruledBook.contains("gathering"))
        let plainBook = BookTagsSwitchCopy.help(on: .book, rulePlacesNotes: false)
        #expect(!plainBook.contains("non-rule"))
        #expect(!plainBook.contains("gathering"))
        #expect(!plainBook.contains("rule"))
    }

    /// **The VX-1101 ladder's R1-9:** the face draws NO position until the
    /// reading's row is here (nil kind) — whatever is remembered and whatever
    /// the rule; once it is, the core rule's offer, shown position and help
    /// line, nothing decided here.
    @Test func theSwitchDrawsNothingUntilTheReadingsRowIsHere() {
        let week = #"{"tag":"week"}"#
        let starOnly = #"{"star":true}"#
        for position in BookTagsShown.allCases {
            for spec in [week, starOnly, nil] as [String?] {
                #expect(BookTagsSwitch.drawn(position: position, kind: nil, querySpec: spec) == nil,
                        "\(position) (\(String(describing: spec))): nothing is drawn from a kind not yet known")
            }
        }
        // (kind, spec, what the stored middle position draws)
        let table: [(ReadingKind, String?, [BookTagsShown], BookTagsShown)] = [
            (.book, week, BookTagsShown.allCases, .otherTags),
            (.gathering, week, BookTagsShown.allCases, .otherTags),
            (.book, nil, [.hidden, .allTags], .allTags),
            (.gathering, starOnly, [.hidden, .allTags], .allTags),
        ]
        for (kind, spec, offered, shown) in table {
            let drawn = BookTagsSwitch.drawn(position: .otherTags, kind: kind, querySpec: spec)
            let ruled = BookTagsShown.rulePlacesNotes(querySpec: spec)
            #expect(drawn == .init(offered: offered, shown: shown,
                                   help: BookTagsSwitchCopy.help(on: kind, rulePlacesNotes: ruled)),
                    "\(kind) (\(String(describing: spec))): \(String(describing: drawn))")
        }
    }

    @Test func theFaceIsAValueAndAClosure() {
        var chosen: [BookTagsShown] = []
        let face = BookTagsSwitch(
            tokens: .fallback(for: .light), position: .otherTags, kind: .book, querySpec: #"{"tag":"week"}"#,
            choose: { chosen.append($0) })
        #expect(face.position == .otherTags)
        #expect(face.kind == .book)
        #expect(face.querySpec == #"{"tag":"week"}"#)
        face.choose(.allTags)
        #expect(chosen == [.allTags])
    }

    @Test func theBookViewDeclaresTheTaggingActItsHeadersRender() {
        #expect(BookView.surfaceCapabilities.contains(.tagNote),
                "the card headers' + and pills' × are the note-tagging act's book renderer (P-1)")
    }
}

// MARK: - Both hosts, mounted (VX-1103 re-ruled)

/// **VX-1103, re-ruled — both hosts read the BOOK's rule.** A book that
/// collects by `#week`, a book with no rule and a gathering on `#week`, each
/// mounted in its Outline and then its List: the switch each host draws offers
/// what the core's fact says (three, two, three — `BookTagsSwitchProbe`, the
/// face's DEBUG record of what it drew), and the pills the model hands both
/// faces (`BookCardTagsModel.pills(for:)` — THE read seam, the Outline's cards
/// and the List's rows alike) leave off the tags the BOOK's rule places by: a
/// note the rule holds wears its other tags only; a note the book holds by
/// hand, which the rule does not hold, wears every tag. The book's own held
/// read runs (`BookView`'s `.task(id: cardTagsKey)` — the book's rule now in
/// its key); nothing is adopted by hand.
@MainActor
@Suite("VX-1103 re-ruled — both hosts offer what the book's rule says (mounted)", .serialized, .leftWindowsLetGo)
struct BookTagsSwitchHostsTests {
    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(_ window: NSWindow, _ hosting: NSView, until predicate: () -> Bool) async {
        for _ in 0..<150 {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
            if predicate() { return }
        }
    }

    private func world<T>(_ body: @MainActor (AppSession, AppDatabase) async throws -> T) async throws -> T {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1103))
        } operation: { @MainActor in
            try await body(AppSession(database: db), db)
        }
    }

    @Test func bothHostsOfferTheMiddlePositionWhereTheBooksRulePlacesNotes() async throws {
        try await world { session, db in
            let ops = session.operations
            let week = try ops.createTag(name: "week")
            let todo = try ops.createTag(name: "todo")
            let plumber = try ops.createTag(name: "plumber")
            // A note the rule holds (#week) and one it does not (held by hand).
            let held = try ops.createPost(title: "the plumber came on monday")
            try ops.applyTag(week.id, toPost: held.id)
            try ops.applyTag(todo.id, toPost: held.id)
            let byHand = try ops.createPost(title: "the gutter")
            try ops.applyTag(todo.id, toPost: byHand.id)
            try ops.applyTag(plumber.id, toPost: byHand.id)
            let spec = try #require(try RuleGrammar.encode(.tag(week.id)))
            let ruled = try ops.createReading(name: "harbour review", kind: .book, querySpec: spec)
            let plain = try ops.createReading(name: "harbour notebook", kind: .book)
            let gathering = try ops.createReading(name: "this week", kind: .gathering, querySpec: spec)
            for book in [ruled, plain] {
                let members = try await db.read { [id = book.id] in
                    try Queries.assembleReading($0, readingID: id).map(\.postID)
                }
                for note in [held, byHand] where !members.contains(note.id) {
                    try ops.addPostToReading(note.id, to: book.id)
                }
            }

            // (the reading, what its switch offers, the held note's pills and
            // the hand-held note's under the middle position)
            let cases: [(Reading, [BookTagsShown], [String], [String])] = [
                (ruled, BookTagsShown.allCases, ["todo"], ["plumber", "todo"]),
                (plain, [.hidden, .allTags], ["todo", "week"], ["plumber", "todo"]),
                (gathering, BookTagsShown.allCases, ["todo"], []),
            ]
            for (reading, offered, heldPills, handPills) in cases {
                let model = BookViewModel(session: session, readingID: reading.id)
                await model.adopt(try await db.read { try Queries.assembleReading($0, readingID: reading.id) })
                let structure = BookStructureModel(session: session, readingID: reading.id)
                structure.adopt(try await db.read { db in
                    .init(
                        reading: try Queries.reading(db, id: reading.id),
                        sections: [], deletedSections: [], assignments: [:])
                })
                let suite = "BookTagsSwitchHostsTests.\(UUID().uuidString)"
                let defaults = try #require(UserDefaults(suiteName: suite))
                defer { defaults.removePersistentDomain(forName: suite) }
                let tags = BookCardTagsModel(readingID: reading.id, defaults: defaults)
                tags.setPosition(.otherTags)

                BookTagsSwitchProbe.forget()
                let window = NSWindow(
                    contentRect: NSRect(x: 60, y: 60, width: 1100, height: 700),
                    styleMask: [.titled], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                let hosting = NSHostingView(
                    rootView: BookView(
                        session: session, readingID: reading.id, model: model,
                        structure: structure, cardTags: tags)
                        .environment(ThemeStore(session: session)))
                hosting.frame = NSRect(x: 0, y: 0, width: 1100, height: 700)
                window.contentView = hosting
                window.makeKeyAndOrderFront(nil)
                defer {
                    window.orderOut(nil)
                    window.contentView = nil
                    window.close()
                }
                await settle(window, hosting) {
                    BookTagsSwitchProbe.offered == offered
                        && tags.pills(for: held.id)?.map(\.path) == heldPills
                }
                #expect(BookTagsSwitchProbe.offered == offered,
                        "\(reading.name) — the Outline's switch offers \(offered), not \(String(describing: BookTagsSwitchProbe.offered))")
                #expect(BookTagsSwitchProbe.shown == .otherTags.shown(rulePlacesNotes: offered.count == 3),
                        "\(reading.name) — its chip shows the stored middle position as its reading draws it")
                #expect(tags.pills(for: held.id)?.map(\.path) == heldPills,
                        "\(reading.name) — the note the rule holds: \(String(describing: tags.pills(for: held.id)?.map(\.path)))")
                if reading.kind == .book {
                    #expect(tags.pills(for: byHand.id)?.map(\.path) == handPills,
                            "\(reading.name) — the hand-held note the rule does not hold wears every tag")
                }

                BookTagsSwitchProbe.forget()
                structure.mode = .list
                await settle(window, hosting) { BookTagsSwitchProbe.offered != nil }
                #expect(BookTagsSwitchProbe.offered == offered,
                        "\(reading.name) — the List's switch offers \(offered), not \(String(describing: BookTagsSwitchProbe.offered))")
                #expect(tags.pills(for: held.id)?.map(\.path) == heldPills,
                        "\(reading.name) — the List's rows read the same pills")
            }
        }
    }

    /// **The VX-1101 ladder, round 1 — R1-9 (RED ON OLD): no position is ever
    /// drawn from a kind not yet known.** A book that collects by `#week`, its
    /// switch remembered at the middle position, mounted in each host with
    /// its row NOT yet adopted — the book's own observation (`BookView`'s
    /// `structure.start()`) brings it, as on a real open. Old: until the row
    /// landed the face read nil kind as a book with no rule, so the chip drew
    /// "tags: all" (the middle position's page there — P-1101-B1-2) and then
    /// flipped to "tags: non-rule". The mode row's dial waits for the row for
    /// the same reason (VX-896, the VX-914 ladder's F1). The oracle is the
    /// switch's own drawing log (`BookTagsSwitchProbe.drawings`, DEBUG): every
    /// drawing, from the first, is the row's answer — three offered, the
    /// middle position shown.
    @Test func aRememberedPositionIsNeverDrawnFromAKindNotYetKnown() async throws {
        try await world { session, db in
            let ops = session.operations
            let week = try ops.createTag(name: "week")
            let note = try ops.createPost(title: "the plumber came on monday")
            try ops.applyTag(week.id, toPost: note.id)
            let spec = try #require(try RuleGrammar.encode(.tag(week.id)))
            let ruled = try ops.createReading(name: "harbour review", kind: .book, querySpec: spec)
            let members = try await db.read { [id = ruled.id] in
                try Queries.assembleReading($0, readingID: id).map(\.postID)
            }
            if !members.contains(note.id) { try ops.addPostToReading(note.id, to: ruled.id) }

            for host in [BookStructureModel.ViewMode.outline, .list] {
                let model = BookViewModel(session: session, readingID: ruled.id)
                await model.adopt(try await db.read { try Queries.assembleReading($0, readingID: ruled.id) })
                // The row is NOT adopted here: the mounted book's own
                // observation brings it, after its first paint.
                let structure = BookStructureModel(session: session, readingID: ruled.id)
                if host == .list { structure.nameModeBeforeTheSeed(.list) }
                try #require(structure.reading == nil, "the premise: the book's row has not landed at mount")
                let suite = "BookTagsSwitchHostsTests.\(UUID().uuidString)"
                let defaults = try #require(UserDefaults(suiteName: suite))
                defer { defaults.removePersistentDomain(forName: suite) }
                let tags = BookCardTagsModel(readingID: ruled.id, defaults: defaults)
                tags.setPosition(.otherTags)

                BookTagsSwitchProbe.forget()
                let window = NSWindow(
                    contentRect: NSRect(x: 60, y: 60, width: 1100, height: 700),
                    styleMask: [.titled], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                let hosting = NSHostingView(
                    rootView: BookView(
                        session: session, readingID: ruled.id, model: model,
                        structure: structure, cardTags: tags)
                        .environment(ThemeStore(session: session)))
                hosting.frame = NSRect(x: 0, y: 0, width: 1100, height: 700)
                window.contentView = hosting
                window.makeKeyAndOrderFront(nil)
                defer {
                    window.orderOut(nil)
                    window.contentView = nil
                    window.close()
                }
                await settle(window, hosting) {
                    structure.reading != nil && BookTagsSwitchProbe.offered == BookTagsShown.allCases
                }
                try #require(structure.reading?.kind == .book && structure.mode == host,
                             "the premise: the ruled book's row landed, in \(host)")
                try #require(BookTagsSwitchProbe.offered == BookTagsShown.allCases,
                             "the premise: \(host)'s switch drew the row's answer")
                let drawn = BookTagsSwitchProbe.drawings
                print("R1-9 DRAWINGS (\(host)):", drawn.map { "\($0.offered.count):\($0.shown)" })
                #expect(!drawn.isEmpty, "\(host): the switch drew")
                #expect(drawn.allSatisfy { $0 == .init(offered: BookTagsShown.allCases, shown: .otherTags) },
                        "\(host): every drawing is the row's answer — never one from a kind not yet known, \(drawn)")
            }
        }
    }
}
