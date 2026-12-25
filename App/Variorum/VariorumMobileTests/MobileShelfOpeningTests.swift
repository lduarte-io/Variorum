//
//  MobileShelfOpeningTests.swift
//  VariorumMobileTests
//
//  **THE CAPTURE BOX OPENS ONCE, IN THE ROOM THAT STANDS** — the rule by itself, and the
//  real shelf keeping it. A keyboard takes its room a moment after the caret comes, so a box
//  opened at the caret is handed the whole page's height and then the keyboard's. The shelf
//  keeps the box at its one line until the room under it has stood still, then opens it once.
//
//  WHAT THE RENDERED SUITE READS: every height the shelf gave the box, in order
//  (`MobileTapProbe`'s `shelfSplit` runs, on only while a test here listens). A frame read
//  after the fact would miss a height that was handed for one pass and taken back.
//
//  WHAT STANDS IN FOR WHAT: the model takes the caret, as `MobileShelfLayoutTests`' pins
//  have it do, and the window is made shorter and taller by hand, which is all a keyboard is
//  to the shelf. The waits end when the test says so (`HeldClock`). No keyboard is asked for,
//  and one that rose would be heard and fail the test: its passes would be in the counts.
//  The same rule under a finger and a real keyboard is `MobileCaptureBoxRiseUITests`'.
//  The record: `notes/plans/fixes/vm-296-capture-box-lags.md`.
//

import Foundation
import Observation
import SwiftUI
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

// MARK: - The rule

@Suite("Shelf layout — the box opens once: the rule")
struct MobileShelfOpeningRuleTests {
    /// Every shelf the rule is asked about: no room to a big phone's, no book to two
    /// hundred, the box's line at the default size and doubled.
    private static func everyShelf(_ body: (_ region: CGFloat, _ books: Int, _ extra: Int, _ line: CGFloat) -> Void) {
        for region in stride(from: 0.0, through: 900.0, by: 20.0) {
            for books in [0, 1, 3, 8, 9, 20, 200] {
                for extra in [1, 2] {
                    for line in [MobileShelfLayout.quickEntryLineHeight, CGFloat(48)] {
                        body(CGFloat(region), books, extra, line)
                    }
                }
            }
        }
    }

    /// Opened in the region as it stands, the split is the expanded one to the point.
    @Test func openedInTheRegionTheSplitIsTheExpandedOne() {
        Self.everyShelf { region, books, extra, line in
            let opened = MobileShelfLayout.split(
                region: region, bookRows: books, extraRows: extra, openIn: region, lineHeight: line)
            let expanded = MobileShelfLayout.split(
                region: region, bookRows: books, extraRows: extra, writing: .expanded, lineHeight: line)
            #expect(opened == expanded, "region \(region), books \(books)")
        }
    }

    /// With no room named the box is the one line it is at rest.
    @Test func notYetOpenedTheBoxIsOneLine() {
        Self.everyShelf { region, books, extra, line in
            let waiting = MobileShelfLayout.split(
                region: region, bookRows: books, extraRows: extra, openIn: nil, lineHeight: line)
            let rest = MobileShelfLayout.split(
                region: region, bookRows: books, extraRows: extra, writing: .collapsed, lineHeight: line)
            #expect(waiting == rest, "region \(region), books \(books)")
        }
    }

    /// **No height above the one it settles at**, whichever way the room has moved since the
    /// box was opened: it loses height with a room that shrank, keeps its own in one that
    /// grew, and the books take what is left.
    @Test func aRoomThatMovedNeverHandsTheBoxMoreThanItSettlesAt() {
        Self.everyShelf { region, books, extra, line in
            for room in stride(from: 20.0, through: 900.0, by: 80.0) {
                let room = CGFloat(room)
                let split = MobileShelfLayout.split(
                    region: region, bookRows: books, extraRows: extra, openIn: room, lineHeight: line)
                let settled = MobileShelfLayout.split(
                    region: region, bookRows: books, extraRows: extra, writing: .expanded, lineHeight: line)
                #expect(split.writingHeight <= settled.writingHeight + 0.001,
                        "region \(region), opened in \(room), books \(books)")
                if region >= room {
                    let had = MobileShelfLayout.split(
                        region: room, bookRows: books, extraRows: extra, writing: .expanded, lineHeight: line)
                    #expect(split.writingHeight == had.writingHeight)
                }
                #expect(abs(split.booksHeight + split.writingHeight - region) < 0.001)
                #expect(split.booksHeight >= 0)
            }
        }
    }

    /// The beat once the room differs from the one the caret came in, either way; the
    /// backstop while it does not, or while no caret's room is known.
    @Test func theWaitIsTheBeatOnceTheRoomHasChanged() {
        #expect(MobileShelfLayout.wait(region: 404, atCaret: 698) == MobileShelfLayout.openingBeat)
        #expect(MobileShelfLayout.wait(region: 698, atCaret: 404) == MobileShelfLayout.openingBeat)
        #expect(MobileShelfLayout.wait(region: 698, atCaret: 698) == MobileShelfLayout.openingBackstop)
        #expect(MobileShelfLayout.wait(region: 698, atCaret: nil) == MobileShelfLayout.openingBackstop)
        #expect(MobileShelfLayout.openingBeat < MobileShelfLayout.openingBackstop)
    }

    /// Under Reduce Motion the box takes its new shape in one step: the shelf adds no travel.
    @Test @MainActor func underReduceMotionTheShapeChangesWithoutTravel() {
        #expect(MobileShelfView<EmptyView>.boxMotion(reduceMotion: true) == nil)
        #expect(MobileShelfView<EmptyView>.boxMotion(reduceMotion: false) != nil)
    }
}

// MARK: - The rendered shelf

@MainActor
@Suite("Shelf layout — the box opens once: the rendered shelf", .serialized)
struct MobileShelfOpeningTests {
    /// A phone's page with no keyboard, with one, and with a taller one.
    private static let page: CGFloat = 932
    private static let underAKeyboard: CGFloat = 596
    private static let underATallerOne: CGFloat = 540

    /// **THE RULE, ON THE REAL SHELF.** The caret comes, the keyboard takes its room, the box
    /// opens: one line until the room has stood still, then its settled height, and nothing
    /// above that at any time. A shelf that splits at the caret hands the box the whole page's
    /// height first, and is red here on that height.
    @Test func aKeyboardsRiseGivesTheBoxItsSettledHeightOnce() async throws {
        try await withShelf { shelf in
            shelf.listen()
            shelf.box.setFocused(true)
            await shelf.surface.settle(5)
            try shelf.stand(Self.underAKeyboard)
            await shelf.surface.settle(5)
            let waiting = shelf.given
            shelf.clock.ring()
            await shelf.surface.settle(20)

            let given = shelf.given
            let settled = try shelf.settled()
            #expect((given.max() ?? .infinity) <= settled + 0.5,
                    "a height above the one it settles at (\(settled)): \(given)")
            #expect(neverFalls(given), "a height below the one before it: \(given)")
            #expect(given.last.map { abs($0 - settled) <= 0.5 } == true, "it settles at \(settled): \(given)")
            #expect(!waiting.isEmpty && waiting.allSatisfy { $0 == shelf.oneLine },
                    "one line until the room has stood still: \(waiting)")
            #expect(shelf.clock.asked.first == MobileShelfLayout.openingBackstop)
            #expect(shelf.clock.asked.last == MobileShelfLayout.openingBeat)
            let drawn = try shelf.drawn()
            #expect(abs(drawn.writing - settled) <= 1, "and it is drawn there: \(drawn)")
        }
    }

    /// With no software keyboard the room never changes: the box opens in the page as it
    /// stands, after the backstop and not before.
    @Test func withNoKeyboardTheBoxOpensInThePageAsItStands() async throws {
        try await withShelf { shelf in
            shelf.listen()
            shelf.box.setFocused(true)
            await shelf.surface.settle(10)
            #expect(shelf.clock.asked == [MobileShelfLayout.openingBackstop])
            #expect(!shelf.given.isEmpty && shelf.given.allSatisfy { $0 == shelf.oneLine }, "\(shelf.given)")
            shelf.clock.ring()
            await shelf.surface.settle(20)
            let settled = try shelf.settled()
            #expect(neverFalls(shelf.given), "\(shelf.given)")
            #expect(shelf.given.last.map { abs($0 - settled) <= 0.5 } == true,
                    "it opens to \(settled): \(shelf.given)")
        }
    }

    /// **A room changed again before it has stood still is waited out:** the box opens once,
    /// in the last of them. (The shell can change it so: where the keyboard guide it reads
    /// shows that the system took less of the page than the keyboard covers, it mends the
    /// page's foot a moment later; where that guide is short by as much, it mends nothing:
    /// `MobileKeyboardFloor`.)
    @Test func aRoomStillChangingIsWaitedOut() async throws {
        try await withShelf { shelf in
            shelf.listen()
            shelf.box.setFocused(true)
            await shelf.surface.settle(5)
            try shelf.stand(Self.underAKeyboard)
            await shelf.surface.settle(5)
            try shelf.stand(Self.underATallerOne)
            await shelf.surface.settle(5)
            #expect(!shelf.given.isEmpty && shelf.given.allSatisfy { $0 == shelf.oneLine }, "\(shelf.given)")
            #expect(shelf.clock.asked.suffix(2) == [MobileShelfLayout.openingBeat, MobileShelfLayout.openingBeat])
            shelf.clock.ring()
            await shelf.surface.settle(20)
            let settled = try shelf.settled()
            let opened = shelf.given.filter { $0 != shelf.oneLine }
            #expect(!opened.isEmpty && opened.allSatisfy { abs($0 - settled) <= 0.5 },
                    "it opens once, to \(settled): \(shelf.given)")
        }
    }

    /// Without the caret nothing waits and nothing opens: another page's keyboard moves the
    /// one-line box with the page's foot, and a caret that goes before the room has stood
    /// still takes the opening with it.
    @Test func withoutTheCaretTheBoxStaysOneLine() async throws {
        try await withShelf { shelf in
            shelf.listen()
            try shelf.stand(Self.underAKeyboard)
            await shelf.surface.settle(5)
            try shelf.stand(Self.page)
            await shelf.surface.settle(5)
            #expect(shelf.clock.asked.isEmpty, "no caret, no wait: \(shelf.clock.asked)")

            shelf.box.setFocused(true)
            await shelf.surface.settle(5)
            try shelf.stand(Self.underAKeyboard)
            await shelf.surface.settle(5)
            #expect(shelf.clock.asked.last == MobileShelfLayout.openingBeat, "PREMISE: the box was about to open")
            shelf.box.setFocused(false)
            shelf.clock.ring()
            await shelf.surface.settle(20)
            #expect(!shelf.given.isEmpty && shelf.given.allSatisfy { $0 == shelf.oneLine }, "\(shelf.given)")
        }
    }

    /// How the caret goes: before the room comes back, after it, or by a page change, whose
    /// filing lets go of the box.
    enum Leaving: CaseIterable { case caretFirst, roomFirst, pageChange }

    /// **The way back, in either order.** The box folds to its one line in the caret's own
    /// pass and never grows on the way, not even when the page is given back first.
    @Test(arguments: Leaving.allCases)
    func theBoxOnlyFoldsAsTheKeyboardLeaves(leaving: Leaving) async throws {
        try await withShelf { shelf in
            try await shelf.open(under: Self.underAKeyboard)
            let open = try shelf.settled()
            shelf.listen()
            switch leaving {
            case .caretFirst:
                shelf.box.setFocused(false)
                await shelf.surface.settle(3)
                try shelf.stand(Self.page)
            case .roomFirst:
                try shelf.stand(Self.page)
                await shelf.surface.settle(3)
                #expect(shelf.given.allSatisfy { abs($0 - open) <= 0.5 },
                        "it keeps the height it has until the caret is reported gone: \(shelf.given)")
                #expect(shelf.clock.asked.last == MobileShelfLayout.openingBackstop,
                        "the page back as the caret found it is not a room to open in at once")
                shelf.box.setFocused(false)
            case .pageChange:
                await shelf.box.fileOnLeaving()
                await shelf.surface.settle(3)
                try shelf.stand(Self.page)
            }
            await shelf.surface.settle(20)

            let given = shelf.given
            #expect(neverRises([open] + given), "it grew on the way back: \(given)")
            #expect(given.last == shelf.oneLine, "and ends as one line: \(given)")
            #expect(!shelf.box.isFocused)
            #expect(try abs(shelf.drawn().writing - shelf.oneLine) <= 1)
        }
    }

    /// A keyboard that changes its height under an open box: a taller one takes the box's
    /// room in the same pass; a shorter one gives the books the rest until it has stood
    /// still, and then the box.
    @Test func aKeyboardThatChangesUnderAnOpenBoxNeverOvershoots() async throws {
        try await withShelf { shelf in
            try await shelf.open(under: Self.underAKeyboard)
            shelf.listen()
            try shelf.stand(Self.underATallerOne)
            await shelf.surface.settle(5)
            let low = try shelf.settled()
            #expect(!shelf.given.isEmpty && shelf.given.allSatisfy { abs($0 - low) <= 0.5 },
                    "a taller keyboard: \(shelf.given), settled \(low)")
            shelf.clock.ring()
            await shelf.surface.settle(5)

            shelf.listen()
            try shelf.stand(Self.underAKeyboard)
            await shelf.surface.settle(5)
            #expect(shelf.given.allSatisfy { abs($0 - low) <= 0.5 }, "a shorter one, not yet still: \(shelf.given)")
            shelf.clock.ring()
            await shelf.surface.settle(20)
            let high = try shelf.settled()
            #expect(high > low)
            #expect(neverFalls(shelf.given) && (shelf.given.max() ?? .infinity) <= high + 0.5, "\(shelf.given)")
            #expect(shelf.given.last.map { abs($0 - high) <= 0.5 } == true, "\(shelf.given), settled \(high)")
        }
    }

    /// Under an open box the split follows her books and her text size.
    /// **What it does not show:** that the phone's own text-size setting reaches SwiftUI's
    /// environment, where the shelf reads it. The size is set there (`SizedShelf`).
    @Test func theOpenBoxFollowsHerBooksAndHerTextSize() async throws {
        try await withShelf(books: 1) { shelf in
            try await shelf.open(under: Self.page)
            let withOne = try shelf.settled()
            #expect(try abs(shelf.drawn().writing - withOne) <= 1)

            try await shelf.addBooks(12)
            await shelf.surface.settle(20)
            let withMany = try shelf.settled()
            #expect(withMany < withOne, "PREMISE: a fuller shelf leaves the box less")
            #expect(shelf.given.last.map { abs($0 - withMany) <= 0.5 } == true,
                    "\(shelf.given), settled \(withMany)")

            shelf.listen()
            shelf.textSize.now = .accessibility5
            await shelf.surface.settle(10)
            // The larger text may have taken some of the page for its own lines.
            shelf.clock.ring()
            await shelf.surface.settle(20)
            let atTheLargest = try shelf.settled(typeSize: .accessibility5)
            #expect(atTheLargest > withMany + 1,
                    "PREMISE: six lines at the largest size are more than the books left: \(atTheLargest) over \(withMany)")
            #expect(shelf.given.last.map { abs($0 - atTheLargest) <= 0.5 } == true,
                    "\(shelf.given), settled \(atTheLargest)")
            #expect(try abs(shelf.drawn().writing - atTheLargest) <= 1, "and it is drawn there")
        }
    }

    /// Her words and the caret's place stand through the opening: the field's line limit and
    /// its least height change under a caret set in the middle of a text.
    @Test func aCaretInTheMiddleOfHerWordsStaysWhereItWasPut() async throws {
        let words = "one two three four"
        try await withShelf(words: words) { shelf in
            let field = try #require(shelf.field, "the box's real field is mounted")
            #expect(field.becomeFirstResponder(), "the field takes the caret")
            await shelf.surface.settle(5)
            #expect(shelf.box.isFocused, "and the box tells the shelf")
            let middle = try #require(field.position(from: field.beginningOfDocument, offset: 7))
            field.selectedTextRange = field.textRange(from: middle, to: middle)
            await shelf.surface.settle(2)
            #expect(shelf.caret == 7, "PREMISE: the caret is where the test put it")

            try shelf.stand(Self.underAKeyboard)
            await shelf.surface.settle(5)
            shelf.clock.ring()
            await shelf.surface.settle(20)

            #expect(try abs(shelf.drawn().writing - shelf.settled()) <= 1, "PREMISE: the box opened")
            #expect(field.isFirstResponder, "it still has the caret")
            #expect(shelf.caret == 7, "where it was put")
            #expect(shelf.box.text == words)
            field.resignFirstResponder()
            await shelf.surface.settle(3)
        }
    }

    // MARK: - The heights

    private func neverFalls(_ heights: [CGFloat]) -> Bool {
        zip(heights, heights.dropFirst()).allSatisfy { $1 >= $0 - 0.5 }
    }

    private func neverRises(_ heights: [CGFloat]) -> Bool {
        zip(heights, heights.dropFirst()).allSatisfy { $1 <= $0 + 0.5 }
    }

    // MARK: - The shelf

    private func withShelf(
        books: Int = 14, words: String = "", _ body: @MainActor (ShelfInHand) async throws -> Void
    ) async throws {
        try await withEditorWorld { session, _ in
            let shelf = ShelfInHand(session: session, words: words, height: Self.page)
            defer { shelf.tearDown() }
            try await shelf.addBooks(books)
            await shelf.surface.settle(20)
            #expect(shelf.shelf.orderedBooks.count == books, "PREMISE: the shelf shows its books")
            try await body(shelf)
            #expect(shelf.keyboards.rose == 0, "INCONCLUSIVE: a real keyboard rose \(shelf.keyboards.rose) times")
        }
    }
}

/// The text size the shelf stands at: the device's own until a test names one.
@MainActor
@Observable
private final class SizeInHand {
    var now: DynamicTypeSize?
}

/// The shelf at that size, set in the environment, where the shelf reads it. An override of
/// the hosting window's traits does not arrive there (`HostedSurface`, a window with no scene).
private struct SizedShelf: View {
    let shelf: MobileShelfView<EmptyView>
    let size: SizeInHand

    var body: some View {
        let named = size.now
        shelf.transformEnvironment(\.dynamicTypeSize) { if let named { $0 = named } }
    }
}

/// The shelf alone in a window of its own, its clock, its height and its text size in the
/// test's hand.
@MainActor
private final class ShelfInHand {
    let surface: HostedSurface<SizedShelf>
    let textSize = SizeInHand()
    let shelf: MobileShelfViewModel
    let box: MobileQuickNoteModel
    let clock = HeldClock()
    let keyboards = KeyboardEar()
    private let session: AppSession
    private let tokens = VoiceTokens.terminalLight
    private var booksMade = 0

    init(session: AppSession, words: String, height: CGFloat) {
        self.session = session
        shelf = MobileShelfViewModel(session: session)
        box = MobileQuickNoteModel(session: session)
        // The box's own mint clock never fires: nothing here is about filing.
        box.sleep = { _ in throw CancellationError() }
        box.text = words
        let clock = clock
        surface = HostedSurface(
            SizedShelf(
                shelf: MobileShelfView(
                    model: shelf, stars: MobileStarsModel(session: session), quickNote: box,
                    tokens: tokens, tabBar: { EmptyView() },
                    onOpenBook: { _ in }, onOpenForWriting: { _ in },
                    sleep: { try await clock.wait($0) }),
                size: textSize),
            size: CGSize(width: 430, height: height))
    }

    func tearDown() {
        MobileTapProbe.stop()
        surface.tearDown()
    }

    func addBooks(_ count: Int) async throws {
        for _ in 0..<count {
            booksMade += 1
            let name = "Volume \(booksMade)"
            _ = try await session.runner.run { ops in try ops.createReading(name: name, kind: .book) }
        }
    }

    // MARK: The room

    /// The window made this tall: the room a keyboard takes, or gives back.
    func stand(_ height: CGFloat) throws {
        surface.window.frame = CGRect(x: 0, y: 0, width: surface.window.frame.width, height: height)
        surface.host.view.frame = surface.window.bounds
        surface.host.view.layoutIfNeeded()
        try #require(abs(surface.host.view.bounds.height - height) < 1,
                     "INCONCLUSIVE: the window did not take the height \(height)")
    }

    /// The box opened and at rest in a page of this height, by the shelf's own road.
    func open(under height: CGFloat) async throws {
        listen()
        box.setFocused(true)
        await surface.settle(5)
        try stand(height)
        await surface.settle(5)
        clock.ring()
        await surface.settle(20)
        let settled = try settled()
        try #require(given.last.map { abs($0 - settled) <= 0.5 } == true,
                     "PREMISE: the box stands open at \(settled): \(given)")
    }

    // MARK: The readings

    /// Begins a fresh list of the heights the shelf gives the box.
    func listen() {
        MobileTapProbe.start()
        MobileTapProbe.begin()
    }

    /// Every height given since `listen()`, in order.
    var given: [CGFloat] {
        MobileTapProbe.snapshot().runs
            .filter { $0.site == MobileTapSite.shelfSplit.rawValue }
            .compactMap { $0.value.map { CGFloat($0) } }
    }

    var oneLine: CGFloat { MobileShelfLayout.collapsedWritingHeight }

    /// What the books and the box share, and the box's part of it, as drawn: the books'
    /// region is a real scroll view, and the box has all that lies under it.
    func drawn() throws -> (region: CGFloat, writing: CGFloat) {
        let root = try #require(surface.host.view)
        func walk(_ view: UIView) -> UIScrollView? {
            if let scroll = view as? UIScrollView, !(scroll is UITextView) { return scroll }
            return view.subviews.lazy.compactMap(walk).first
        }
        let books = try #require(walk(root), "the books' region is on the shelf")
        let frame = books.convert(books.bounds, to: root)
        return (root.bounds.height - frame.minY, root.bounds.height - frame.maxY)
    }

    /// The height an open box settles at in the room as it is now, by the ruled split.
    func settled(typeSize: DynamicTypeSize = .large) throws -> CGFloat {
        let hasTheDaily = shelf.orderedBooks.contains { $0.reading.id == shelf.dailyBookID }
        return MobileShelfLayout.split(
            region: try drawn().region, bookRows: shelf.orderedBooks.count, extraRows: hasTheDaily ? 1 : 2,
            writing: .expanded,
            lineHeight: MobileShelfLayout.quickEntryLineHeight(voice: tokens.voice, typeSize: typeSize)).writingHeight
    }

    // MARK: The field

    /// The box's own text input, found in the mounted view tree.
    var field: (UIView & UITextInput)? {
        func walk(_ view: UIView) -> (UIView & UITextInput)? {
            if let input = view as? (UIView & UITextInput) { return input }
            return view.subviews.lazy.compactMap(walk).first
        }
        return surface.host.view.flatMap(walk)
    }

    /// Where its caret stands, from the start of the text; nil with a selection or none.
    var caret: Int? {
        guard let field, let range = field.selectedTextRange, range.isEmpty else { return nil }
        return field.offset(from: field.beginningOfDocument, to: range.start)
    }
}

/// The shelf's clock in the test's hand: a wait ends when the test rings, or when the shelf
/// gives it up.
@MainActor
private final class HeldClock {
    /// Every wait asked for, in order.
    private(set) var asked: [Duration] = []
    private var rung = 0

    func wait(_ duration: Duration) async throws {
        asked.append(duration)
        let mine = asked.count
        while rung < mine { try await Task.sleep(for: .milliseconds(1)) }
    }

    /// Ends every wait asked for so far.
    func ring() { rung = asked.count }
}

/// Hears a real keyboard that covers a part of the screen. None should rise here.
@MainActor
private final class KeyboardEar: NSObject {
    private(set) var rose = 0

    override init() {
        super.init()
        NotificationCenter.default.addObserver(
            self, selector: #selector(willShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
    }

    @objc private func willShow(_ note: Notification) {
        // One that stays below the screen's foot is a hardware keyboard's.
        if let end = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
           let screen = note.object as? UIScreen, end.minY >= screen.bounds.maxY - 100 { return }
        rose += 1
    }
}
