//
//  TagColorFacesTests.swift
//  VariorumTests (Mac)
//
//  VX-1109 (the VX-1085 run, batch 5) — a colour for each tag, chosen in
//  Settings ▸ Tags and worn wherever a tag pill or tag name renders (her
//  R-1085-4). A Feature: the old tree had no token→ink mapping, no book and
//  no door, so these are red on old by construction; the readability floor is
//  the one measured claim, and it is measured here from the real resolver.
//
//  Core pins the column, the op, the family and the stored value
//  (`LanesMetadataOperationsTests`, `GatheringLanesTests`,
//  `TagColorChoiceTests`); these pin the faces' half: the token layer's inks
//  clear their floors on every ground in both voices under every palette, a
//  tag with no colour keeps its hashed hue byte for byte, the window's book
//  reads the live vocabulary first, the pill draws what the book says.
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
private func withTagColorWorld<T>(
    _ body: @MainActor (AppSession, AppDatabase) async throws -> T
) async throws -> T {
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
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1109))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

/// A test instrument: a token-layer colour as 24-bit sRGB and its alpha.
@MainActor
enum TagColorMeasure {
    static func rgb(_ color: Color) -> (value: UInt32, alpha: Double) {
        let ns = NSColor(color).usingColorSpace(.sRGB) ?? .clear
        func byte(_ c: CGFloat) -> UInt32 { UInt32(min(max(c * 255, 0), 255).rounded()) }
        return ((byte(ns.redComponent) << 16) | (byte(ns.greenComponent) << 8) | byte(ns.blueComponent),
                Double(ns.alphaComponent))
    }

    /// `top` at `alpha` over the opaque `bottom` — what the eye reads.
    static func over(_ top: UInt32, alpha: Double, _ bottom: UInt32) -> UInt32 {
        var out: UInt32 = 0
        for shift: UInt32 in [16, 8, 0] {
            let t = Double((top >> shift) & 0xFF), b = Double((bottom >> shift) & 0xFF)
            out |= UInt32((t * alpha + b * (1 - alpha)).rounded()) << shift
        }
        return out
    }

    /// A token colour that may be translucent (Study's wash), laid on the paper.
    static func opaque(_ color: Color, on paper: UInt32) -> UInt32 {
        let (value, alpha) = rgb(color)
        return alpha >= 0.999 ? value : over(value, alpha: alpha, paper)
    }

    /// The pill's label contrast: the ink on its own fill (the ink at the
    /// fill's opacity) over `ground`.
    static func labelContrast(ink: UInt32, on ground: UInt32) -> Double {
        PaletteDerivation.contrast(ink, over(ink, alpha: TagColorInk.fillOpacity, ground))
    }
}

@MainActor
@Suite("VX-1109 — tag colours: the token layer and the one pill", .serialized, .leftWindowsLetGo)
struct TagColorFacesTests {
    private static let dates = Date(timeIntervalSince1970: 1_782_864_000)

    private static func tag(_ id: String, _ path: String, color: String? = nil) -> VariorumCore.Tag {
        Tag(id: id, name: TagChipLabel.leaf(of: path), path: path, color: color,
            createdAt: dates, updatedAt: dates)
    }

    // MARK: - The token layer (readability first)

    /// **Every ink clears its floor on every ground a pill can sit on** — the
    /// room, the paper and the card at 4.5:1, the selection wash at 3:1 — in
    /// THIS voice and appearance, under every palette the app ships (the
    /// default's Classic and every preset; Custom without a seed resolves to
    /// Classic). Measured on the pill's own fill, through the real resolver.
    @Test(arguments: [ThemeVoice.terminal, .study], [false, true])
    func everyInkClearsItsFloorOnEveryGround(voice: ThemeVoice, dark: Bool) {
        var failures: [String] = []
        for palette in ThemePalette.allCases {
            let tokens = VoiceTokens.resolve(voice: voice, palette: palette, tint: .none, dark: dark)
            let paper = TagColorMeasure.opaque(tokens.surface, on: 0xFFFFFF)
            let grounds: [(String, UInt32)] = [
                ("room", TagColorMeasure.opaque(tokens.room, on: paper)),
                ("surface", paper),
                ("card", TagColorMeasure.opaque(tokens.card, on: paper)),
            ]
            let wash = TagColorMeasure.opaque(tokens.wash, on: paper)
            for token in TagColor.allCases {
                let ink = TagColorInk.value(token, dark: dark)
                for (name, ground) in grounds {
                    let ratio = TagColorMeasure.labelContrast(ink: ink, on: ground)
                    if ratio < TagColorInk.contrastFloor {
                        failures.append("\(palette) \(token) on the \(name): \(ratio)")
                    }
                }
                let onWash = TagColorMeasure.labelContrast(ink: ink, on: wash)
                if onWash < TagColorInk.washFloor {
                    failures.append("\(palette) \(token) on the wash: \(onWash)")
                }
            }
        }
        #expect(failures.isEmpty, """
            \(voice) \(dark ? "dark" : "light"): a chosen tag colour must read — \
            4.5:1 on every room, paper and card, 3:1 on the wash:
            \(failures.joined(separator: "\n"))
            """)
    }

    /// Twelve defaults, twelve inks, in each appearance — a pick never reads
    /// as another; the six first shipped keep their inks byte for byte.
    @Test(arguments: [false, true])
    func theTwelveInksAreTwelveColours(dark: Bool) {
        let inks = TagColor.allCases.map { TagColorInk.value($0, dark: dark) }
        #expect(Set(inks).count == TagColor.allCases.count)
        #expect(TagColor.allCases.count == 12, "the family is core's — the faces map it, never extend it")
        let shipped: [(TagColor, UInt32, UInt32)] = [
            (.sea, 0x2C6354, 0x7CC2AE), (.clay, 0x854A2D, 0xD9946F), (.ochre, 0x6E5614, 0xD6B45A),
            (.plum, 0x724B7C, 0xB993C4), (.slate, 0x475C6C, 0x9DB3C4), (.rose, 0x8C4354, 0xD891A2),
        ]
        for (token, light, darkInk) in shipped {
            #expect(TagColorInk.value(token, dark: dark) == (dark ? darkInk : light), "\(token) is unchanged")
        }
    }

    // MARK: - A custom colour's ink (P-1151-B3-3)

    /// The grounds a pill can sit on, measured by THIS file's instrument (the
    /// NSColor road, independent of the token layer's) over both voices and
    /// every palette — the set the floor pin above walks.
    private static func measuredGrounds(dark: Bool) -> TagColorInk.Grounds {
        var surfaces = Set<UInt32>(), washes = Set<UInt32>()
        for voice in [ThemeVoice.terminal, .study] {
            for palette in ThemePalette.allCases {
                let tokens = VoiceTokens.resolve(voice: voice, palette: palette, tint: .none, dark: dark)
                let paper = TagColorMeasure.opaque(tokens.surface, on: 0xFFFFFF)
                surfaces.formUnion([
                    TagColorMeasure.opaque(tokens.room, on: paper), paper,
                    TagColorMeasure.opaque(tokens.card, on: paper),
                ])
                washes.insert(TagColorMeasure.opaque(tokens.wash, on: paper))
            }
        }
        return TagColorInk.Grounds(surfaces: surfaces.sorted(), washes: washes.sorted())
    }

    /// The rule measures a custom ink against the SAME grounds the floor pin
    /// walks — read from the real resolver, byte for byte what this file's
    /// own instrument reads.
    @Test(arguments: [false, true])
    func theCustomInksGroundsAreEveryGroundAPillCanSitOn(dark: Bool) {
        #expect(TagColorInk.grounds(dark: dark) == Self.measuredGrounds(dark: dark))
    }

    /// **The sweep**: her hex, whatever it is — black, white, pure yellow,
    /// pure blue, the primaries, mid greys, very desaturated colours, the
    /// twelve's own seeds, and 400 seeded random colours — derives an ink
    /// whose label clears 4.5:1 on every room, paper and card and 3:1 on the
    /// wash, in both voices under every palette, in both appearances; a seed
    /// that already clears is its own ink; a stepped one keeps its hue.
    @Test(arguments: [false, true])
    func everyCustomInkClearsTheFloors(dark: Bool) {
        var generator = SeededGenerator(seed: 1150)
        let named: [UInt32] = [
            0x000000, 0xFFFFFF, 0xFFFF00, 0x0000FF, 0xFF0000, 0x00FF00, 0x00FFFF, 0xFF00FF,
            0x808080, 0x777777, 0x999999, 0x7F7F80, 0x010101, 0xFEFEFE,
            0xF5F0E8, 0x3A3B3C, 0xE0E2E1, 0xEDEFEA, 0x1A1C1B,
            0x3E8C77, 0xB8673F, 0xA8841F, 0x8C5C99, 0x5E7A8F, 0xB05A6E,
            0xB8393A, 0xA08A6E, 0x4F8A43, 0x2696A8, 0x2F5CCF, 0x7350C4,
        ]
        let seeds = named + (0..<400).map { _ in UInt32.random(in: 0...0xFFFFFF, using: &generator) }
        let grounds = Self.measuredGrounds(dark: dark)
        var failures: [String] = []
        for seed in seeds {
            let ink = TagColorInk.value(.custom(seed), dark: dark)
            let onGround = TagColorInk.worstContrast(ink, over: grounds.surfaces)
            let onWash = TagColorInk.worstContrast(ink, over: grounds.washes)
            if onGround < TagColorInk.contrastFloor || onWash < TagColorInk.washFloor {
                failures.append(String(format: "#%06X → #%06X: %.2f on grounds, %.2f on the wash", seed, ink, onGround, onWash))
            }
            if TagColorInk.clears(seed, over: grounds), ink != seed {
                failures.append(String(format: "#%06X already reads, yet became #%06X", seed, ink))
            }
            let (before, after) = (HSL(seed), HSL(ink))
            if ink != seed, before.saturation > 0.25, (0.12...0.88).contains(after.lightness) {
                let drift = min(abs(before.hue - after.hue), 1 - abs(before.hue - after.hue))
                if drift > 0.02 { failures.append(String(format: "#%06X → #%06X moved its hue by %.3f", seed, ink, drift)) }
            }
        }
        #expect(failures.isEmpty, "\(dark ? "dark" : "light"): \(failures.joined(separator: "\n"))")
    }

    /// The custom ink is the rule's answer, the same every time (memoized per
    /// value and appearance), and the extremes land where the floors put them.
    @Test func theCustomInkIsDeterministicAndItsExtremesRead() {
        #expect(TagColorInk.value(.custom(0x000000), dark: false) == 0x000000, "black already reads on paper")
        #expect(TagColorInk.value(.custom(0xFFFFFF), dark: true) == 0xFFFFFF, "white already reads on the black room")
        let yellow = TagColorInk.value(.custom(0xFFFF00), dark: false)
        #expect(yellow != 0xFFFF00 && HSL(yellow).lightness < HSL(0xFFFF00).lightness, "pure yellow steps darker")
        #expect(TagColorInk.value(.custom(0xFFFF00), dark: false) == yellow)
        #expect(TagColorInk.value(.custom(0x3E8C77), dark: false) == TagColorInk.value(.sea, dark: false),
                "sea's own seed, run through the rule, is sea's shipped light ink — one method")
        #expect(TagColorInk.value(.token(.cobalt), dark: true) == TagColorInk.value(.cobalt, dark: true))
    }

    // MARK: - The one tint

    /// **No colour = today's look exactly**: a tag with no colour, and one whose
    /// stored token this build does not know, wear the hashed hue they always
    /// wore; a chosen token wears its ink instead.
    @Test(arguments: [false, true])
    func noColourKeepsTheHashedHueAndAChosenTokenWearsItsInk(dark: Bool) {
        let plain = Self.tag("t1", "life/goals")
        let unknown = Self.tag("t2", "life/goals", color: "teal")
        let sea = Self.tag("t3", "life/goals", color: "sea")
        let hashed = TagChipColor.color(forPath: "life/goals", dark: dark)
        #expect(TagChipTint.color(plain, book: .empty, dark: dark) == hashed)
        #expect(TagChipTint.color(unknown, book: .empty, dark: dark) == hashed,
                "an unknown stored token reads as no colour")
        #expect(TagChipTint.chosen(plain, book: .empty, dark: dark) == nil)
        #expect(TagChipTint.chosen(unknown, book: .empty, dark: dark) == nil)
        #expect(TagChipTint.color(sea, book: .empty, dark: dark) == TagColorInk.color(.sea, dark: dark))
    }

    // MARK: - The window's book

    /// The book reads the LIVE vocabulary first and the row second: a colour
    /// chosen since a one-shot row was read wins over the row's stale NULL, a
    /// colour TAKEN OFF since wins over the row's stale token, and a tag the
    /// book does not know (another wing's) wears its row's own token.
    @Test func theBookReadsTheLiveVocabularyFirstAndTheRowSecond() {
        let book = TagColorBook([
            Self.tag("a", "week/monday", color: "sea"),
            Self.tag("b", "week/tuesday"),
            Self.tag("c", "garden", color: "nonsense"),
        ])
        #expect(book.color(for: Self.tag("a", "week/monday")) == .token(.sea), "chosen since the row was read")
        #expect(book.color(for: Self.tag("b", "week/tuesday", color: "plum")) == nil,
                "taken off since the row was read")
        #expect(book.color(for: Self.tag("c", "garden", color: "rose")) == nil,
                "the vocabulary's unknown token is none")
        #expect(book.color(for: Self.tag("z", "elsewhere", color: "plum")) == .token(.plum),
                "a tag the book does not know wears its row's own")
        #expect(book.color(forTagID: "a") == .token(.sea))
        #expect(book.color(forTagID: "b") == nil)
        #expect(book.color(forPath: "week/monday") == .token(.sea))
        #expect(book.color(forPath: "week/tuesday") == nil)
        #expect(TagColorBook.empty.color(for: Self.tag("z", "x", color: "clay")) == .token(.clay))
        #expect(TagColorBook([Self.tag("a", "p")]) == TagColorBook([Self.tag("a", "p")]))
        #expect(TagColorBook([Self.tag("a", "p")]) != TagColorBook([Self.tag("a", "p", color: "sea")]))
    }

    private func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
    }

    private func settle(until condition: () -> Bool, turns: Int = 150) async {
        for _ in 0..<turns {
            if condition() { return }
            pump()
            await Task.yield()
        }
    }

    /// The window's vocabulary model builds the book from its live listing: a
    /// colour set through the operation reaches the book with no re-read by
    /// any host, and taking it off takes it out.
    @Test func aColourSetThroughTheOperationReachesTheWindowsBookLive() async throws {
        try await withTagColorWorld { session, _ in
            let ops = session.operations
            let monday = try ops.createTag(name: "monday")
            let model = TagsViewModel(session: session)
            let run = Task { await model.start() }
            defer { run.cancel() }
            await settle(until: { model.tags.count == 1 })
            #expect(model.colorBook.color(forTagID: monday.id) == nil)

            try ops.setTagColor(monday.id, .token(.ochre))
            await settle(until: { model.colorBook.color(forTagID: monday.id) == .token(.ochre) })
            #expect(model.colorBook.color(forTagID: monday.id) == .token(.ochre))
            #expect(model.colorBook.color(forPath: "monday") == .token(.ochre))

            try ops.setTagColor(monday.id, nil)
            await settle(until: { model.colorBook.color(forTagID: monday.id) == nil })
            #expect(model.colorBook.color(forTagID: monday.id) == nil)
        }
    }

    // MARK: - The other faces that name a tag (piece 2)

    /// A capture pick is a path until the filing: it wears the landing wing's
    /// vocabulary's chosen colour for that path (the tag it will be), else the
    /// path's hashed hue — a new path, or no vocabulary read yet.
    @Test func aCapturePickWearsItsVocabularyTagsColour() {
        let vocabulary = [Self.tag("a", "garden", color: "clay"), Self.tag("b", "kitchen")]
        let coloured = CaptureTagItems.pill("garden", vocabulary: vocabulary)
        #expect(coloured.color == "clay")
        #expect(coloured.id == "capture-pick:garden", "still a pick, never the row")
        #expect(CaptureTagItems.pill("kitchen", vocabulary: vocabulary).color == nil)
        #expect(CaptureTagItems.pill("rhubarb", vocabulary: vocabulary).color == nil, "a new path")
        #expect(CaptureTagItems.pill("garden").color == nil, "no vocabulary read yet")
        #expect(TagChipTint.color(coloured, book: .empty, dark: false) == TagColorInk.color(.clay, dark: false))
    }

    /// The faces that name a tag by its PATH (the search band's `#tag` chip
    /// and its offer) or by its ID (a one-tag lane's headings) read the same
    /// book: the chosen ink, or nil — the face's own shipped ink.
    @Test(arguments: [false, true])
    func thePathAndIDFacesReadTheSameBook(dark: Bool) {
        let book = TagColorBook([Self.tag("a", "week/monday", color: "rose"), Self.tag("b", "week/tuesday")])
        #expect(TagChipTint.chosen(path: "week/monday", book: book, dark: dark) == TagColorInk.color(.rose, dark: dark))
        #expect(TagChipTint.chosen(path: "week/tuesday", book: book, dark: dark) == nil)
        #expect(TagChipTint.chosen(path: "nowhere", book: book, dark: dark) == nil)
        #expect(TagChipTint.chosen(tagID: "a", book: book, dark: dark) == TagColorInk.color(.rose, dark: dark))
        #expect(TagChipTint.chosen(tagID: "b", book: book, dark: dark) == nil)
    }

    /// **The reach (VX-1150)**: a CUSTOM colour rides every road a default
    /// does — the pill read from its row, the window's book by row, path and
    /// id, a capture pick — always as the DERIVED ink, never her literal hex;
    /// a malformed stored hex is no colour (the hashed hue, as before).
    @Test(arguments: [false, true])
    func aCustomColourRidesEveryRoadAsItsDerivedInk(dark: Bool) {
        let derived = TagColorInk.color(.custom(0xFFFF00), dark: dark)
        let row = Self.tag("a", "week/monday", color: "#FFFF00")
        #expect(TagChipTint.color(row, book: .empty, dark: dark) == derived)
        let book = TagColorBook([row])
        #expect(TagChipTint.color(Self.tag("a", "week/monday"), book: book, dark: dark) == derived,
                "the book's live choice beats the one-shot row")
        #expect(TagChipTint.chosen(path: "week/monday", book: book, dark: dark) == derived)
        #expect(TagChipTint.chosen(tagID: "a", book: book, dark: dark) == derived)
        let pick = CaptureTagItems.pill("week/monday", vocabulary: [row])
        #expect(TagChipTint.color(pick, book: .empty, dark: dark) == derived)
        let malformed = Self.tag("m", "week/monday", color: "#FFFF0")
        #expect(TagChipTint.color(malformed, book: .empty, dark: dark)
                == TagChipColor.color(forPath: "week/monday", dark: dark))
        if !dark {
            #expect(derived != TagColorInk.literal(0xFFFF00), "pure yellow never reaches a light pill as itself")
        }
    }

    /// Only a ONE-TAG lane wears a tag's colour on its headings — the lane
    /// whose rule is exactly one tag, named or not; a longer rule, none.
    @Test func onlyAOneTagLaneNamesATag() {
        #expect(BookLanes.oneTagID(GatheringLanes.Lane(rule: .tag("a"))) == "a")
        #expect(BookLanes.oneTagID(GatheringLanes.Lane(name: "chores", rule: .tag("a"))) == "a")
        #expect(BookLanes.oneTagID(GatheringLanes.Lane(rule: .or([.tag("a"), .tag("b")]))) == nil)
        #expect(BookLanes.oneTagID(GatheringLanes.Lane(rule: .and([.tag("a"), .not(.tag("b"))]))) == nil)
        #expect(BookLanes.oneTagID(GatheringLanes.Lane(rule: .star)) == nil)
    }

    // MARK: - The pill's face (drawn, off-screen)

    private static func bytes(_ image: CGImage) -> Data? {
        image.dataProvider?.data as Data?
    }

    /// **The pill draws what the book says** — rendered off-screen, both voices
    /// and appearances: a pill with no colour and one with an unknown stored
    /// token draw the SAME pixels (no colour is today's look); a pill whose
    /// colour the window's book holds draws the same pixels as one whose row
    /// carries it; and a coloured pill does not draw the plain one's.
    @Test(arguments: [ThemeVoice.terminal, .study], [false, true])
    func thePillDrawsWhatTheBookSays(voice: ThemeVoice, dark: Bool) throws {
        let tokens = VoiceTokens.resolve(voice: voice, dark: dark)
        func draw(_ tag: VariorumCore.Tag, book: TagColorBook = .empty) throws -> Data {
            let card = TagChipCard(tokens: tokens, tag: tag, onRemove: { _ in })
                .padding(6)
                .background(tokens.surface)
                .environment(\.tagColorBook, book)
            let image = try #require(ChipInk.render(card, dark: dark))
            return try #require(Self.bytes(image))
        }
        let plain = try draw(Self.tag("t", "season"))
        let unknown = try draw(Self.tag("t", "season", color: "teal"))
        let rowSea = try draw(Self.tag("t", "season", color: "sea"))
        let bookSea = try draw(Self.tag("t", "season"), book: TagColorBook([Self.tag("t", "season", color: "sea")]))
        let bookTookItOff = try draw(Self.tag("t", "season", color: "sea"), book: TagColorBook([Self.tag("t", "season")]))
        #expect(plain == unknown, "an unknown token draws the plain pill")
        #expect(rowSea == bookSea, "the book's colour is the row's colour")
        #expect(bookTookItOff == plain, "a colour the book took off draws the plain pill")
        #expect(rowSea != plain, "a chosen colour changes the pill")
    }
}

@MainActor
@Suite("VX-1109 — Settings ▸ Tags' colour door", .serialized, .leftWindowsLetGo)
struct TagColorDoorTests {
    private func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
    }

    private func settle(until condition: () -> Bool, turns: Int = 150) async {
        for _ in 0..<turns {
            if condition() { return }
            pump()
            await Task.yield()
        }
    }

    /// The door is declared ONCE (P-1): one `.surface` door, rendered by the
    /// tag manager alone (the registry walk's union carries the pane's list).
    @Test func theDoorIsDeclaredOnceOnThePane() {
        let declared = CapabilityRegistry.all.filter { $0.id == .setTagColor }
        #expect(declared.count == 1)
        let door = CapabilityRegistry.capability(.setTagColor)
        #expect(door.doors == [.surface])
        #expect(door.verb == TagManagerCopy.colourVerb)
        #expect(TagManagerPane.surfaceCapabilities.contains(.setTagColor))
        #expect(!TagManagerPane.contextMenuCapabilities.contains(.setTagColor))
    }

    /// The popover offers the family in its order, then none — and names each
    /// as the mockup did.
    @Test func theChoicesAreTheFamilyThenNone() {
        #expect(TagColorDoor.choices == TagColor.allCases.map { .token($0) } + [nil])
        #expect(TagColorDoor.choices.map(TagManagerCopy.colourName)
                == ["brick", "clay", "sand", "ochre", "moss", "sea",
                    "lagoon", "slate", "cobalt", "iris", "plum", "rose", "none"])
        #expect(TagManagerCopy.colourHelp(name: "monday", current: nil)
                == "Choose a colour for \u{201C}monday\u{201D}")
        #expect(TagManagerCopy.colourHelp(name: "monday", current: .token(.sea))
                == "\u{201C}monday\u{201D} is sea \u{2014} choose another colour, or none")
    }

    /// VX-1150: the popover's two rows are the twelve in the family's order,
    /// six and six; a custom colour names itself with its hex wherever the
    /// door describes it (its hover, its accessibility value).
    @Test func theTwelveSitInTwoRowsAndACustomColourSaysItsHex() {
        #expect(TagColorDoor.rows.map(\.count) == [6, 6])
        #expect(TagColorDoor.rows.flatMap { $0 } == TagColor.allCases)
        #expect(TagManagerCopy.colourName(.custom(0x3E8C77)) == "custom")
        #expect(TagManagerCopy.colourDescription(.custom(0x3E8C77)) == "custom #3E8C77")
        #expect(TagManagerCopy.colourDescription(.token(.moss)) == "moss")
        #expect(TagManagerCopy.colourDescription(nil) == "none")
        #expect(TagManagerCopy.colourHelp(name: "monday", current: .custom(0x3E8C77))
                == "\u{201C}monday\u{201D} is custom #3E8C77 \u{2014} choose another colour, or none")
        #expect(TagManagerCopy.hexRefusal(" 3e8c7 ")
                == "\u{201C}3e8c7\u{201D} isn\u{2019}t a colour \u{2014} type six hex digits, like 3E8C77.")
    }

    /// The model's act writes ONE tag row through the operation: a pick lands,
    /// the same pick again writes nothing, none clears (an unknown stored token
    /// too), a parent's colour never reaches its child, nothing joins the
    /// undo stack, and a tag that died under the popover speaks its refusal.
    @Test func thePickWritesOneTagRowThroughTheOperation() async throws {
        try await withTagColorWorld { session, db in
            let ops = session.operations
            let week = try ops.createTag(name: "week")
            let monday = try ops.createTag(parent: week.id, name: "monday")
            session.undoStack.removeAll()
            let model = TagsViewModel(session: session)
            let run = Task { await model.start() }
            defer { run.cancel() }
            await settle(until: { model.tags.count == 2 })

            func stored(_ id: String) async throws -> (color: String?, updated: String) {
                try await db.read { db in
                    let row = try Row.fetchOne(db, sql: "SELECT color, updated_at FROM tag WHERE id = ?",
                                               arguments: [id])
                    return (row?["color"], row?["updated_at"] ?? "")
                }
            }

            await model.setTagColor(week.id, .token(.plum))
            #expect(try await stored(week.id).color == "plum")
            #expect(try await stored(monday.id).color == nil, "one row, never its subtree")
            await settle(until: { model.tags.first { $0.id == week.id }?.color == "plum" })
            let stamped = try await stored(week.id).updated

            await model.setTagColor(week.id, .token(.plum))
            #expect(try await stored(week.id).updated == stamped, "the same pick writes nothing")

            try await db.write { try $0.execute(sql: "UPDATE tag SET color = 'teal' WHERE id = ?", arguments: [monday.id]) }
            await settle(until: { model.tags.first { $0.id == monday.id }?.color == "teal" })
            await model.setTagColor(monday.id, nil)
            #expect(try await stored(monday.id).color == nil, "none clears an unknown token")

            await model.setTagColor(week.id, .custom(0x3E8C77))
            #expect(try await stored(week.id).color == "#3E8C77", "a custom colour, canonical")
            await settle(until: { model.tags.first { $0.id == week.id }?.color == "#3E8C77" })
            let customStamp = try await stored(week.id).updated
            await model.setTagColor(week.id, .custom(0x3E8C77))
            #expect(try await stored(week.id).updated == customStamp, "the same custom colour writes nothing")

            await model.setTagColor(week.id, nil)
            #expect(try await stored(week.id).color == nil)
            #expect(session.undoStack.depth == 0, "a colour is no undo entry — the door puts it back")
            #expect(model.lastError == nil)

            try ops.deleteTag(monday.id, removing: .empty)
            await model.setTagColor(monday.id, .token(.rose))
            #expect(model.lastError == "That tag no longer exists.")
        }
    }
}
