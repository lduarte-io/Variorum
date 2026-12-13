//
//  StarredAcrossWingsModelTests.swift
//  VariorumTests (Mac)
//
//  VX-1087 — Starred across wings in the sidebar (`notes/plans/vx-1086-execution-plan.md`
//  §3, P-1086-A-9 and A-4; R-1036-11, R-1036-25, R-1036-41; mockup frame 6).
//  The model (`StarsModel` — the one read standing in her wing, following
//  her Starred choice, a wing's switch and a star arriving by sync), the
//  row's face (`StarredRowFace` — the standing wing's ★ normal, another
//  wing's in that wing's colour and named on hover and to VoiceOver, a
//  recolour or rename redrawing it), a row's acts in its own wing (the
//  un-star; the open's follow, a book's as a note's), and the neighbour
//  "Hide starred notes from Open" following Starred AS SHOWN.
//
//  FEATURE pins — a new scope, so no red-on-old to show.
//

import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withStarsWorld(
    _ body: @MainActor (AppSession, StarsWorld) async throws -> Void
) async throws {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1087))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let ops = session.operations
        let field = try ops.createWing(name: "Field")
        let kitchen = try ops.createWing(name: "Kitchen")
        let h1 = try ops.createPost(title: "this week")
        let f1 = try ops.createPost(title: "tide tables", wingId: field.id)
        let k1 = try ops.createPost(title: "sourdough", wingId: kitchen.id)
        let fb = try ops.createReading(name: "the ferry log", kind: .book, wingId: field.id)
        for target in [StarTarget.post(h1.id), .post(f1.id), .post(k1.id), .reading(fb.id)] {
            try ops.setStarred(target, starred: true)
        }
        try await body(session, StarsWorld(
            db: db, field: field.id, kitchen: kitchen.id, h1: h1.id, f1: f1.id, k1: k1.id, fb: fb.id))
    }
}

private struct StarsWorld {
    let db: AppDatabase
    let field: String
    let kitchen: String
    let h1: String
    let f1: String
    let k1: String
    let fb: String
}

/// Poll until a condition holds (the observation hops through the store).
@MainActor
private func settle(within seconds: Double = 3, _ condition: () -> Bool) async {
    let deadline = Date().addingTimeInterval(seconds)
    while Date() < deadline {
        if condition() { return }
        try? await Task.sleep(nanoseconds: 10_000_000)
    }
}

@MainActor
@Suite("VX-1087 — Starred across wings: the model and the row's face", .serialized)
struct StarredAcrossWingsModelTests {
    private let tokens = VoiceTokens.resolve(voice: .study, dark: false)

    private func resolved(_ color: Color) -> Color.Resolved { color.resolve(in: EnvironmentValues()) }

    private func item(_ stars: StarsModel, _ id: String) -> Queries.StarredItem? {
        stars.items.first { $0.target.id == id }
    }

    // MARK: - The parity cell

    /// A store with no choices shows exactly today's Starred: this wing's
    /// stars, every row wearing the normal ★ with today's hover and label.
    @Test func aStoreWithNoChoicesShowsTodaysStarred() async throws {
        try await withStarsWorld { session, w in
            let stars = StarsModel(session: session)
            let wings = WingsModel(session: session)
            await wings.load()
            let task = Task { await stars.start() }
            defer { task.cancel() }
            await settle { stars.items.count == 1 }
            let today = try await w.db.read { try Queries.starred($0, wingID: "") }
            #expect(stars.items.map(\.target) == today.map(\.target))
            #expect(stars.standing == "")
            for row in stars.items {
                #expect(stars.otherWing(of: row) == nil)
                #expect(resolved(StarredRowFace.ink(row, standing: stars.standing, wings: wings,
                                                    tokens: tokens, dark: false)) == resolved(tokens.star))
                #expect(StarredRowFace.help(row, standing: stars.standing, wings: wings) == StarCopy.rowHelp)
                #expect(StarredRowFace.accessibilityLabel(row, standing: stars.standing, wings: wings) == nil)
            }
        }
    }

    // MARK: - All wings: the list and the face

    /// On "All wings" the list holds every star in her one order; the
    /// standing wing's ★ is the normal one, another wing's wears that wing's
    /// colour and says "in ‹wing›" on hover and to VoiceOver — and nothing
    /// is drawn without a wings model but the normal star.
    @Test func allWingsListsEveryStarAndAnotherWingsStarWearsItsColour() async throws {
        try await withStarsWorld { session, w in
            let stars = StarsModel(session: session)
            let wings = WingsModel(session: session)
            await wings.load()
            let task = Task { await stars.start() }
            defer { task.cancel() }
            await settle { stars.items.count == 1 }
            try session.operations.setStarredScope(.all)
            await settle { stars.items.count == 4 }
            #expect(stars.items.map(\.target) == [.post(w.h1), .post(w.f1), .post(w.k1), .reading(w.fb)],
                    "her one star order, never regrouped by wing")
            let home = try #require(item(stars, w.h1))
            let field = try #require(item(stars, w.f1))
            #expect(stars.otherWing(of: home) == nil)
            #expect(stars.otherWing(of: field) == w.field)
            for dark in [false, true] {
                #expect(resolved(StarredRowFace.ink(home, standing: stars.standing, wings: wings,
                                                    tokens: tokens, dark: dark)) == resolved(tokens.star))
                #expect(resolved(StarredRowFace.ink(field, standing: stars.standing, wings: wings,
                                                    tokens: tokens, dark: dark))
                        == resolved(TagColorInk.color(wings.color(of: w.field), dark: dark)),
                        "Field's star wears Field's colour (dark: \(dark))")
            }
            #expect(StarredRowFace.help(field, standing: stars.standing, wings: wings)
                        == "in Field\n" + StarCopy.rowHelp)
            #expect(StarredRowFace.accessibilityLabel(field, standing: stars.standing, wings: wings)
                        == "\u{2605} in Field")
            #expect(resolved(StarredRowFace.ink(field, standing: stars.standing, wings: nil,
                                                tokens: tokens, dark: false)) == resolved(tokens.star),
                    "a harness mount with no wings model draws the normal star")
        }
    }

    // MARK: - What the list follows

    /// The list follows a choice flipped, a wing switched out, a star that
    /// arrives as a raw row write (as sync applies one), and the standing
    /// wing (the shell restarts the read on a switch) — after which Home's
    /// star is the one wearing a colour.
    @Test func theListFollowsTheChoicesAStarBySyncAndTheStandingWing() async throws {
        try await withStarsWorld { session, w in
            let ops = session.operations
            let stars = StarsModel(session: session)
            var task = Task { await stars.start() }
            defer { task.cancel() }
            try ops.setStarredScope(.all)
            await settle { stars.items.count == 4 }
            #expect(stars.items.count == 4)

            try ops.setWingShownInAllStarred(w.kitchen, false)
            await settle { stars.items.count == 3 }
            #expect(!stars.items.contains { $0.target == .post(w.k1) }, "Kitchen switched out: absent")

            let arrived = try ops.createPost(title: "arrived", wingId: w.field)
            let keys = [StarTarget.post(w.h1), .post(w.f1), .post(w.k1), .reading(w.fb), .post(arrived.id)]
                .map(\.key)
            let json = String(decoding: try JSONEncoder().encode(keys), as: UTF8.self)
            try await w.db.write { db in
                try db.execute(sql: "UPDATE setting SET value = ? WHERE key = 'starred'", arguments: [json])
            }
            await settle { stars.items.count == 4 }
            #expect(stars.items.last?.target == .post(arrived.id), "a star arriving by sync is listed")

            task.cancel()
            session.wing.switchTo(w.field)
            task = Task { await stars.start() }
            await settle { stars.standing == w.field }
            #expect(stars.standing == w.field)
            let homeRow = try #require(item(stars, w.h1))
            let fieldRow = try #require(item(stars, w.f1))
            #expect(stars.otherWing(of: homeRow) == "", "Home's is now another wing's")
            #expect(stars.otherWing(of: fieldRow) == nil, "Field's is the normal star")

            try ops.setStarredScope(.wing)
            await settle { stars.items.count == 3 }
            #expect(stars.items.map(\.target) == [.post(w.f1), .reading(w.fb), .post(arrived.id)],
                    "This wing: Field's own")
        }
    }

    /// A recoloured or renamed wing redraws its star: the face reads the
    /// window's tracked wings model.
    @Test func aRecolouredOrRenamedWingRedrawsItsStar() async throws {
        try await withStarsWorld { session, w in
            let ops = session.operations
            let stars = StarsModel(session: session)
            let wings = WingsModel(session: session)
            await wings.load()
            let task = Task { await stars.start() }
            defer { task.cancel() }
            try ops.setStarredScope(.all)
            await settle { stars.items.count == 4 }
            let field = try #require(item(stars, w.f1))
            try ops.setWingColor(w.field, .token(.iris))
            await wings.load()
            #expect(resolved(StarredRowFace.ink(field, standing: stars.standing, wings: wings,
                                                tokens: tokens, dark: false))
                    == resolved(TagColorInk.color(.iris, dark: false)))
            try ops.renameWing(w.field, to: "Fieldwork")
            await wings.load()
            #expect(StarredRowFace.help(field, standing: stars.standing, wings: wings)
                        == "in Fieldwork\n" + StarCopy.rowHelp)
        }
    }

    // MARK: - A row's acts, in its own wing

    /// Another wing's row un-stars from where she stands (the row's ★ and its
    /// menu's Unstar read the list she sees), and opening another wing's
    /// starred BOOK follows its wing exactly as a note's open does.
    @Test func anotherWingsRowUnstarsAndItsBookOpensIntoItsWing() async throws {
        try await withStarsWorld { session, w in
            let stars = StarsModel(session: session)
            let task = Task { await stars.start() }
            defer { task.cancel() }
            try session.operations.setStarredScope(.all)
            await settle { stars.items.count == 4 }
            #expect(stars.isStarred(.post(w.f1)))
            await stars.toggle(.post(w.f1))
            await settle { stars.items.count == 3 }
            #expect(!stars.items.contains { $0.target == .post(w.f1) })
            #expect(try await w.db.read { try Queries.starred($0) }.map(\.target)
                        == [.post(w.h1), .post(w.k1), .reading(w.fb)], "the store's star is gone")

            let workspace = WorkspaceModel()
            WingFollow.wire(workspace: workspace, session: session)
            workspace.select(StarTargeting.selection(for: .reading(w.fb)))
            await settle { session.wing.currentID == w.field }
            #expect(session.wing.currentID == w.field, "the book's wing follows, as a note's does")
            #expect(session.status.spoken?.text == WingFollow.nowIn("Field", isHome: false))
        }
    }

    // MARK: - The neighbour: "Hide starred notes from Open"

    /// The setting keeps a note out of Open only while its row is in Starred
    /// AS SHOWN: another wing's starred note stays in Open while Starred shows
    /// this wing, leaves it while Starred shows all wings and that wing takes
    /// part, and comes back when that wing is switched out.
    @Test func hideStarredFromOpenFollowsStarredAsShown() async throws {
        try await withStarsWorld { session, w in
            let ops = session.operations
            let stars = StarsModel(session: session)
            let task = Task { await stars.start() }
            defer { task.cancel() }
            await settle { stars.items.count == 1 }
            let open = [w.f1, w.h1]
            @MainActor func drawn() -> [String] {
                SidebarLayout.OpenListStarredFilter.displayed(
                    open, starredNotes: Set(stars.shownNoteIDs), hidingStarred: true)
            }
            #expect(drawn() == [w.f1], "This wing: Field's starred note stays in Open; Home's is hidden")

            try ops.setStarredScope(.all)
            await settle { stars.items.count == 4 }
            #expect(drawn().isEmpty, "All wings, Field taking part: it is in Starred, so not in Open")

            try ops.setWingShownInAllStarred(w.field, false)
            await settle { stars.items.count == 2 }
            #expect(drawn() == [w.f1], "Field switched out of all-wings Starred: back in Open")
        }
    }
}
