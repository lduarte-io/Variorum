//
//  MobileShelfView.swift
//  VariorumMobile
//
//  THE SHELF, the phone's home: the voiced top line (the wing's name, the New
//  Note glyph and the Settings gear, on the roots' one `MobileRootTopLine`),
//  the book rows with LK5's faces (note count + tags lead; ✓ finished a STATE
//  on the name), the quick-note box, and the tab bar's place below.
//
//  THE LAYOUT (the binding record is `notes/plans/mobile-round-2.md` §40/§41):
//
//  1. **The quick-note box is the shelf's MAIN area**, its own separated box
//     below `+ new book`.
//  2. **The books list is BOUNDED and scrolls inside itself.** Past ~8
//     books the LIST scrolls; it never pushes the writing area down.
//  3. **The proportions are `MobileShelfLayout`'s** — a pure brain, because
//     they are a rule and not a modifier, and because the keyboard case is
//     exactly the same arithmetic with a smaller region. The box is one line
//     until she clicks into it, and open it always has room to write.
//  4. **Today's Entry is a BADGE on the Journal book's row**, with no
//     blinking cursor: the blinking block is the quick-entry box's. When no
//     book on the shelf is the daily journal, the door falls back to its own
//     row at the end of the list, so it is reachable in every state.
//
//  Reading is cheap: the one LIVE editor never lives here (P3); the list
//  is author-scale (a shelf holds books, not corpus). The one focusable
//  control, the quick-note box's plain `TextField`, is not an editor in the
//  invariant's sense: it mounts no TK2 surface, holds no `BlockRangeIndex`,
//  and is not a `MobileEditorViewModel`, so the one-live-ring invariant is
//  not engaged.
//

import SwiftUI
import VariorumCore

struct MobileShelfView<TabBar: View>: View {
    @Bindable var model: MobileShelfViewModel
    /// The starred set. This surface wears only the book rows' STAR DOOR; the
    /// starred list is its own page (`MobileStarredView`). ONE model, threaded
    /// by the shell.
    @Bindable var stars: MobileStarsModel
    /// The home-screen quick note. Owned by the shell router so the
    /// app-lifecycle seam can reach it; the shelf only wears it.
    @Bindable var quickNote: MobileQuickNoteModel
    let tokens: VoiceTokens
    /// The name of the wing the phone stands in, the title on every root
    /// (SW-1); nil while unknown.
    var wingName: String? = nil
    /// The wing's name in the top line is the wing door (VM-225; the shell
    /// opens the list); nil in harness use draws the plain line.
    var onWingDoor: (() -> Void)? = nil
    /// The bar's place at the foot (VM-253: the shell hands its reserved place
    /// and draws the one bar over it, outside the band; a harness hands nothing).
    @ViewBuilder let tabBar: () -> TabBar
    let onOpenBook: (String) -> Void
    /// Open a note straight into typing — the Today button's landing, the New
    /// Note door's (P33) and the quick-note box's own Open.
    let onOpenForWriting: (String) -> Void
    /// **VM-259 — the books' scroll, read for the top line** (the slim line's
    /// hairline): a harness may hand its own to read the slim/full fact — a TEST
    /// SEAM and nothing else (`MobileShellView(heldDrag:)`'s precedent); the app
    /// hands nothing and the root holds its own.
    var heldGiveWay: MobileTopGiveWayTracker? = nil
    /// The clock the box's opening waits on, on the road the box's own mint clock
    /// takes its time (`MobileQuickNoteModel.sleep`): the app hands nothing; a
    /// test hands one it holds.
    var sleep: @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
    /// VM-48: the quick-entry box types in the note body, which follows the
    /// text size; the layout brain's floor is in lines of it.
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The room the box is open in; nil at rest, and with the caret taken until the
    /// room under the box has stood still (`MobileShelfLayout.wait`). Only the
    /// shelf's own size is ever put here: no keyboard notice is heard.
    @State private var openedIn: CGFloat?
    /// The room the shelf had when the caret came.
    @State private var roomAtCaret: CGFloat?

    @State private var createBookPresented = false
    /// VM-259: the books region's own scroll, read for the top line.
    @State private var ownGiveWay = MobileTopGiveWayTracker()
    private var giveWay: MobileTopGiveWayTracker { heldGiveWay ?? ownGiveWay }
    /// VM-83: the delete confirm's title, held so a gathering's never flashes
    /// the book's word while the alert animates away (the model clears
    /// `pendingDeleteBook` on dismissal).
    @State private var deleteTitle = MobileShelfFaces.deleteConfirmTitle(for: .book)

    var body: some View {
        let _ = MobileTapProbe.ran(.shelfBody)
        VStack(spacing: 0) {
            pathLine
            // R27: the books region and the writing region SHARE this space by
            // rule. The reader is real — it already carries the safe areas, the
            // top line, the tab bar, and the keyboard's own inset — so the
            // brain never has to guess at any of them.
            GeometryReader { proxy in
                let region = proxy.size.height
                // One line until she clicks in, and then until the room under
                // the box has stood still (`openedIn`). The caret's going
                // closes it in the same pass.
                let openIn = quickNote.isFocused ? openedIn : nil
                let split = MobileShelfLayout.split(
                    region: region,
                    bookRows: model.orderedBooks.count,
                    extraRows: extraBooksRegionRows,
                    openIn: openIn,
                    // Her floor in lines of the box's own text, at the current
                    // text size (VM-48).
                    lineHeight: MobileShelfLayout.quickEntryLineHeight(
                        voice: tokens.voice, typeSize: typeSize))
                let _ = MobileTapProbe.ran(.shelfSplit, split.writingHeight)
                VStack(spacing: 0) {
                    booksRegion
                        .frame(height: split.booksHeight)
                        .accessibilityIdentifier("shelf.booksRegion")
                    MobileQuickNoteBox(
                        model: quickNote, tokens: tokens,
                        writingHeight: split.writingHeight,
                        isOpen: openIn != nil,
                        onOpen: onOpenForWriting)
                        .frame(height: split.writingHeight, alignment: .top)
                        .accessibilityIdentifier("shelf.writingRegion")
                }
                .frame(
                    width: proxy.size.width, height: proxy.size.height,
                    alignment: .top)
                // R-47-1: her books and the box she writes into are on the
                // paper; the path line and the tab bar stay on the room.
                .background(tokens.surface)
                // The two shapes are a state change she asked for, so it
                // reads as one motion rather than a jump. The motion is the
                // opening's and the closing's alone: the pass in which the
                // keyboard takes or gives back its room is the system's.
                // Chrome-only: nothing here wakes the text layer (P3).
                .animation(Self.boxMotion(reduceMotion: reduceMotion), value: openIn)
                .onChange(of: ShelfRoom(hasCaret: quickNote.isFocused, height: region)) { was, now in
                    guard was.hasCaret != now.hasCaret else { return }
                    openedIn = nil
                    // The room before the caret, so a keyboard that takes its
                    // room in the caret's own pass still reads as a change.
                    roomAtCaret = now.hasCaret ? was.height : nil
                }
                // Started again by every change of the caret or of the room, so
                // what it waits out is always a room that has stood still.
                .task(id: ShelfRoom(hasCaret: quickNote.isFocused, height: region)) {
                    guard quickNote.isFocused, openedIn != region else { return }
                    let wait = MobileShelfLayout.wait(region: region, atCaret: roomAtCaret)
                    guard (try? await sleep(wait)) != nil, !Task.isCancelled else { return }
                    openedIn = region
                }
            }
            // VM-61: the shelf's report, its error and a star refusal speak
            // on the shell's one line (`MobileMessageLine`), never here.
            tabBar()
        }
        .background(tokens.room.ignoresSafeArea())
        // VM-47: the strips beyond the shell's band — the path line's room
        // above, the bar's room below.
        .mobileEdgeGrounds(top: tokens.room, bottom: tokens.room)
        .task { await model.start() }
        .task { await model.refreshTags() }
        // The delete confirm. `$model.deleteBookPresented` is a real
        // `@Bindable` projection over the observable model — never a computed
        // `Binding(get:set:)`, whose getter SwiftUI does not observe, so the
        // dialog never presents — AND the book rides into the action closure
        // through `presenting:`: read back after SwiftUI's dismissal it is
        // already `nil`, and the book would never be deleted (the rule is at
        // `MobileShelfViewModel.deleteBookPresented`). The message names the
        // book from the SAME captured value, so it can never blank
        // mid-presentation either.
        .alert(
            model.pendingDeleteBook.map {
                MobileShelfFaces.deleteConfirmTitle(for: $0.reading.kind)
            } ?? deleteTitle,
            isPresented: $model.deleteBookPresented,
            presenting: model.pendingDeleteBook
        ) { book in
            Button(tokens.chromeLabel("Delete"), role: .destructive) {
                let model = model
                Task { await model.confirmDeleteBook(book) }
            }
            Button(tokens.chromeLabel("Cancel"), role: .cancel) {}
        } message: { book in
            Text(MobileShelfFaces.deleteBookConfirmDetail(
                name: book.reading.name))
        }
        .onChange(of: model.pendingDeleteBook) { _, book in
            if let book { deleteTitle = MobileShelfFaces.deleteConfirmTitle(for: book.reading.kind) }
        }
    }

    /// The motion between the box's two shapes; none under Reduce Motion, where it
    /// takes the new one in a single step.
    static func boxMotion(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .easeOut(duration: 0.18)
    }

    // MARK: - The books region (R27 — bounded, and it scrolls)

    /// The trailing doors the region always or sometimes carries, counted
    /// for the layout brain: `+ new book`, plus the Today fallback row
    /// when no book on the shelf is the daily journal.
    private var extraBooksRegionRows: Int {
        showsTodayFallbackRow ? 2 : 1
    }

    /// The badge hangs off the daily journal's row, so the door needs a home
    /// when that row is not on this shelf (R26): there is no Journal, or she
    /// deleted it, or it is archived, or it lives in another wing.
    private var showsTodayFallbackRow: Bool {
        !model.orderedBooks.contains { $0.reading.id == model.dailyBookID }
    }

    private var booksRegion: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(model.orderedBooks, id: \.reading.id) { book in
                    bookRow(book)
                }
                if model.orderedBooks.isEmpty {
                    // A fresh install holds nothing until she writes, so the
                    // empty shelf names BOTH roads — start one, or bring yours
                    // down.
                    VStack(spacing: 6) {
                        Text(tokens.chromeLabel(MobileEmptyStoreCopy.noBooks))
                        Text(tokens.chromeLabel(MobileEmptyStoreCopy.signIn))
                            .foregroundStyle(tokens.phone.muted)
                    }
                    .phoneType(.meta, tokens)
                    .foregroundStyle(tokens.phone.muted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 24)
                }
                newBookRow
                if showsTodayFallbackRow {
                    todayFallbackRow
                }
            }
            .padding(.horizontal, 8)
        }
        // VM-259: the books' own scroll decides the line's slim state (the
        // hairline that marks the books running under it).
        .mobileTopGivesWay(giveWay)
    }

    /// **The top line**: the wing's name ALONE, which is the wing door (Study
    /// "Home", Terminal "~/home"); trailing, the writing glyph for New Note and
    /// the Settings gear. No trash door here: the Library's top line is its one
    /// door. **No count under the name** (R-260-11).
    ///
    /// **ONE 44 pt line** (VM-50): the doors are the phone's icon buttons with
    /// 44 pt hit areas that touch. Pinned by `MobilePathLineGeometryTests`.
    /// **The same line full or slim**: the roots' one face, `MobileRootTopLine`
    /// — the line already IS one 44 pt line, so as the books scroll under it
    /// nothing condenses; its hairline foot marks them (C-4a-2).
    private var pathLine: some View {
        MobileRootTopLine(tokens: tokens, wing: wingName, onWingDoor: onWingDoor, edge: giveWay.slim) {
            MobileNewNoteGlyphDoor(tokens: tokens) {
                Task {
                    if let postID = await model.newNote() {
                        onOpenForWriting(postID)
                    }
                }
            }
            MobileSettingsGear(tokens: tokens)
        }
    }

    /// One book's row: an HStack of two doors rather than one Button — a Button
    /// nested inside another Button's label is swallowed by the outer one, and
    /// a real door (the Today badge, R26) stands on this row.
    private func bookRow(_ book: Queries.ShelfBook) -> some View {
        let isDaily = book.reading.id == model.dailyBookID
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Button {
                onOpenBook(book.reading.id)
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    // Terminal reserves the selection-marker column (the
                    // mockup's alignment); the marker itself marks nothing at
                    // rest — rows are doors, not a selection. A marker is
                    // chrome, so `meta`: it holds at xxxLarge, where `rowTitle`
                    // grows with her words to ≈55 pt at AX5 and would leave two
                    // letters of a name (VM-47).
                    if !tokens.selectionMarker.isEmpty {
                        Text(tokens.selectionMarker)
                            .phoneType(.meta, tokens)
                            .foregroundStyle(tokens.accent)
                            .opacity(0)
                    }
                    Text(tokens.chromeLabel(model.rowName(for: book)))
                        .phoneType(.rowTitle, tokens)
                        .foregroundStyle(book.reading.locked ? tokens.accent : tokens.ink)
                        .lineLimit(1)
                    Spacer(minLength: 12)
                    // The badge IS the daily marker, so the meta line does not
                    // also say "daily" on the row that wears it — one marker
                    // for one fact, and phone width is scarce (QUESTIONS #194).
                    Text(tokens.chromeLabel(model.rowMeta(for: book, showingDailyMarker: !isDaily)))
                        .phoneType(.meta, tokens)
                        .foregroundStyle(tokens.phone.muted)
                        .lineLimit(1)
                }
                // The padding rides INSIDE the button's label, so the whole
                // row height is the tap target — and so the row's own
                // accessibility frame is the row, not the text line inside
                // it. (Measured: with the padding on the enclosing HStack
                // the element came back 17 pt tall against a 39 pt row.)
                .padding(.vertical, 11)
                .padding(.leading, 12)
                .phoneHitArea(alignment: .leading)
            }
            .buttonStyle(.plain)
            if isDaily {
                todayBadge
            }
        }
        .padding(.trailing, 12)
        // The long-press menu: Star, then Delete (or Archive on the daily
        // Journal); the book's other acts live on its details surface. The menu
        // is the model's act table (`rowActs`), drawn in its order — the doors
        // are data, so a pin reads what she sees.
        .contextMenu {
            let target = StarTarget.reading(book.reading.id)
            ForEach(
                Array(model.rowActs(for: book, starred: stars.isStarred(target)).enumerated()),
                id: \.offset
            ) { _, act in
                rowActButton(act, book: book, target: target)
            }
        }
    }

    /// One act of the row's menu. Star lifts the book to the top of the shelf.
    /// Delete: the confirm and the wording are the model's, so this door and
    /// the book-details door cannot describe one act two ways. The daily
    /// Journal's row offers ARCHIVE in Delete's place.
    @ViewBuilder
    private func rowActButton(
        _ act: MobileShelfRowAct, book: Queries.ShelfBook, target: StarTarget
    ) -> some View {
        switch act {
        case .star:
            Button(tokens.chromeLabel(act.title)) {
                let stars = stars
                Task { await stars.toggle(target, from: .shelf) }
            }
        case .archiveDailyJournal:
            Button(tokens.chromeLabel(act.title)) {
                let model = model
                Task { await model.archiveDailyJournal(book) }
            }
        case .delete:
            Button(tokens.chromeLabel(act.title), role: .destructive) {
                model.requestDeleteBook(book)
            }
        }
    }

    /// "+ new book": the list's own trailing row, where a list of books
    /// naturally ends with the door that adds one; the top line stays two doors
    /// wide. Opens the create sheet; the created book lands on its contents
    /// front.
    private var newBookRow: some View {
        Button {
            createBookPresented = true
        } label: {
            HStack {
                Text(tokens.chromeLabel(MobileCreateBookSheet.doorTitle))
                    .phoneType(.control, tokens)
                    .foregroundStyle(tokens.accent)
                Spacer()
            }
            .padding(.vertical, 11)
            .padding(.horizontal, 12)
            .phoneHitArea(alignment: .leading)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("New Book")
        .sheet(isPresented: $createBookPresented) {
            MobileCreateBookSheet(
                session: model.session, tokens: tokens,
                onCreated: { onOpenBook($0) })
        }
    }

    // MARK: - Today's Entry (R26 — a badge, not a button of its own)

    /// The badge beside the Journal book's name. NO blinking cursor: the block
    /// cursor is the quick-note box's. The words live on `MobileShelfFaces` so
    /// this door and its fallback row cannot drift.
    private var todayBadge: some View {
        Button {
            openToday()
        } label: {
            Text(tokens.chromeLabel(MobileShelfFaces.todayDoorTitle))
        }
        // The Today door's chip (VM-273): 24 pt, near-square, 13 medium, in a
        // 44 pt hit area.
        .buttonStyle(PhoneChipStyle(tokens: tokens))
        .accessibilityLabel(MobileShelfFaces.todayDoorSpoken)
    }

    /// The same door as its own row, for the states in which no shelf row can
    /// carry the badge. `shelveInDailyJournalBook` creates and stars the
    /// Journal book when none is designated, so pressing this is also how a
    /// shelf that lost its Journal gets one back — deliberately, by her asking.
    private var todayFallbackRow: some View {
        Button {
            openToday()
        } label: {
            HStack {
                Text(tokens.chromeLabel(MobileShelfFaces.todayDoorRowTitle))
                    .phoneType(.control, tokens)
                    .foregroundStyle(tokens.accent)
                Spacer()
            }
            .padding(.vertical, 11)
            .padding(.horizontal, 12)
            .phoneHitArea(alignment: .leading)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(MobileShelfFaces.todayDoorSpoken)
    }

    private func openToday() {
        Task {
            if let postID = await model.openToday() {
                onOpenForWriting(postID)
            }
        }
    }
}

/// What the box's opening waits on: whether the box has the caret, and the height
/// the shelf shares between the books and the box.
private nonisolated struct ShelfRoom: Equatable {
    var hasCaret: Bool
    var height: CGFloat
}

/// The terminal quick-entry idiom: a blinking block cursor
/// (`VoiceTokens.showsBlockCursor`).
struct BlinkingCursorBlock: View {
    let color: Color
    @State private var on = true

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: 7, height: 14)
            .opacity(on ? 1 : 0)
            .task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(550))
                    on.toggle()
                }
            }
            .accessibilityHidden(true)
    }
}
