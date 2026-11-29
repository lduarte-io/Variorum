//
//  BookView.swift
//  Variorum
//
//  The continuous book view (Phase 10 Step 4; reworked Phase 13 B3): the
//  reading's posts in ONE continuous scroll with REAL CHAPTERS (R28/R50 —
//  reading_section rows, movable, superseding tag-path headers for curated
//  books), the terminal BOOK NAVIGATOR (R43: chapters · outline · settings;
//  clicking a post opens it IN the current editor — the inline focus, no
//  context jump; NO separate chapter view), and the READING FLOW mode
//  (R2 — direction C; a finished book opens into it). Unfocused posts
//  render read-cheap; exactly one upgrades to the live inline editor (P3).
//

import SwiftUI
import VariorumCore

struct BookView: View {
    /// 13i-c U4: the navigator's and Outline's note-row CONTEXT MENUS render
    /// the remove/release door (§20) — one act, its word the book's.
    static let contextMenuCapabilities: [CapabilityID] = [.removeFromBook]
        // 13i-d U3 (F-U2-3, the adjudication after U2): the book view's OWN
        // structure doors, declared — the note rows' "Move to Chapter ▸" and
        // the chapter rows' "Move Chapter Up / Down" are the Book Panel's acts
        // with a second renderer here (the drags are their twins' class).
        + [.fileNoteInChapter, .moveChapterUpInBook, .moveChapterDownInBook]
        // VX-803 (A-808-12 (h)): the same note-row menus carry Pin to Top /
        // Unpin (the note-title menu's structure group, beside Move to Chapter).
        + [.pinNoteInBook]
        // VX-1037 (L-8): a lane heading's right-click — on the page, the
        // navigator's row and the List's heading (`laneMenu`).
        + [.renameLane, .editLaneRule, .moveLaneUp, .moveLaneDown, .removeLane]
        // VX-802 (A-878-1, PROVISIONAL D-802-1): the note-title menu's note
        // doors — the note rows' grammar (`BookNoteTitleMenu`), a further
        // renderer of each.
        + BookNoteTitleMenuTable.capabilities
    /// 13i-d U3: the masthead's GEAR is the book's own door into its
    /// settings sheet (the sitting record §4's "the book's ⋯ menu" — the
    /// book's one masthead door, P-13id-U3-1), declared at last.
    static let surfaceCapabilities: [CapabilityID] = [.openBookSettings]
        // 13o U3 — the masthead's 🔍 (R-13o-14), the search-within-a-book door.
        + [.searchThisBook]
        // VX-217 — a gathering's "+ new note" (the navigator foot and the
        // Outline flow's end — `GatheringNoteDoor`).
        + [.newNoteInGathering]
        // VX-570 (the VX-439 run): a book's "+ new note" / "+ new entry" (the
        // same two places) — ⌥⌘N's act, its `.surface` renderers, declared at
        // last (they were undeclared since Sitting 9).
        + [.newNoteInBook]
        // VX-1039 — a chapter's own "+" on the outline page's chapter heading.
        + [.newNoteInChapter]
        // VX-1037 (L-7) — a lane's own "+" (its page heading, its navigator
        // row, its List heading — `LaneMintDoor`).
        + [.newNoteInLane]
        // VX-1040 — the order dial's save (a saving pick, the Save row, the
        // hand-ordered look's masthead door).
        + [.saveBookOrder]
        // VX-1038 — the card headers' "+" field and their pills' × are the
        // note-tagging act's book renderer (the masthead's ＃ and the
        // Library's rows are the others).
        + [.tagNote]
        // VX-563 — ⌘↑ / ⌘↓: the book's key monitor is the step's one door
        // (`BookNoteStepKeyMonitor`).
        + [.previousNoteInBook, .nextNoteInBook]
        // VX-1108 — the List's note rows wear the AI marks as the Library's
        // rows do (a new renderer is a new line): a waiting ask's glyph, the
        // ONE shared icon and its popover's doors, and the Private mark.
        + MCPAskGlyph.surfaceCapabilities
        + MCPSharedIcon.surfaceCapabilities
        + PrivateMarkView.noteSurfaceCapabilities

    let session: AppSession
    let readingID: String
    /// 13f batch 4 (the MOUNT rule): whether this book's PANE is focused.
    /// Defaults true, so every pre-split call site reads unchanged.
    var paneFocused: Bool = true
    /// Focusing a post inside an UNFOCUSED pane claims the pane first, so
    /// one click both takes the pane and opens the post.
    var onPaneFocusRequest: (() -> Void)?
    /// 13f W20(a) — THE ASCENT: the shell asks this book to open AT a post
    /// (the membership chip's link, wired at last). One-shot; the landing
    /// itself is W21's brain, so the ascent lands in whatever mode the book
    /// opens in, revealed.
    var revealPostID: String?
    /// **VX-292 U2 (A-292-1's arm)** — the ascent names OUTLINE: the book
    /// shows its Outline (the tabs' own mode road, `switchMode`; a no-op when
    /// it is there already) before the reveal lands. Only the tour's step-3
    /// reveal names it; every other ascent lands in whatever mode the book
    /// opens in, as before.
    var revealInOutline = false
    var onRevealConsumed: (() -> Void)?
    /// 13n-b U4 (AF-11 F-3) — a CHAPTER landing: the shell asks this book to
    /// show a chapter (`show_in_app`'s book target, a receipt's "Open ›").
    /// One-shot; delivered as Outline's own chapter landing (the mode
    /// switches to Outline — the navigator's chapter row's surface — and
    /// `requestChapterReveal` lands it at the top).
    var revealSectionID: String?
    var onRevealSectionConsumed: (() -> Void)?
    /// **VX-570 (the VX-439 run) — ⌥⌘N's request** (`ShellRouter.
    /// BookMintRequest`'s token): the shell hands it to the book in the
    /// focused pane only; this book takes it once — the SAME act its own foot
    /// door runs (`footMint(for:)`) — and clears it.
    var mintRequest: UUID?
    var onMintRequestConsumed: (() -> Void)?
    /// **VX-1038 (T-4 — her pick 2026-11-25, "Keep ⌘⇧I") — the tagging act's request**
    /// (`ShellRouter.BookTagRequest`'s token, ⌘⇧I in a book): this book
    /// takes it once — the card "+" field opens on the note she is on — and
    /// clears it.
    var tagRequest: UUID?
    var onTagRequestConsumed: (() -> Void)?
    /// **18d batch 1 (her U-10): what this book's sidebar note box shows.**
    /// A VALUE and a DOOR, published upward — the sidebar never constructs or
    /// holds this book's model, and `RootView` composes the box from what
    /// arrives here (CLAUDE.md's P39 refinement; "features receive view
    /// models, values, and closures"). Only the FOCUSED pane publishes: two
    /// books in a split would otherwise fight over one column.
    /// The publisher's own `readingID` rides every call, INCLUDING the clear
    /// on disappear: SwiftUI mounts the arriving `.id` before it unmounts the
    /// departing one, so an unstamped clear would erase the box the next book
    /// just filled (the `CommandRouter.unregisterDetail` token, one seam over).
    var onNoteBox: ((String, NoteBoxReport?, NoteBoxDoor?) -> Void)?
    /// **VX-292 U3 — this book's mode, for the composition root** (the
    /// onboarding tour's step 11 waits for the book's Read and rings its
    /// Book tab first). Only the FOCUSED pane publishes (`onNoteBox`'s
    /// rule); the publisher's `readingID` rides every call, including the
    /// nil of its departure (the arriving book mounts before the departing
    /// one unmounts). A fact, never a door.
    var onBookMode: ((String, BookStructureModel.ViewMode?) -> Void)?
    /// **13o U3 — where a search passage lands** (the architect's F1:
    /// "landing identical to the Library's"): the note opens IN WRITE AT ITS
    /// BLOCK with the find seed, through the shell's caret-precise road —
    /// composition (`RootView`), never a sibling's model. nil = no landing
    /// road (a test host); the passage then does nothing.
    ///
    /// **VX-303: the book's five OPEN doors ride this same road**
    /// (`openInWrite`), carrying her caret's block and its offset inside the
    /// block (a search passage names none — its `find` selects the match) and
    /// the mode the note arrives in — one value, `BookOpenDoor.Landing`. A
    /// nil block is a plain note-open.
    var onOpenSearchHit: ((BookOpenDoor.Landing) -> Void)?
    /// VX-802 (A-878-1): the note-title menu's roads beyond the book — the
    /// union star, Open Beside, Open in New Window — handed down by the
    /// composition root (a harness mount passes none; those doors don't draw).
    var noteRoads = BookNoteRoads()
    /// VX-802: the note-title menu's asks (rename, delete, the wing move),
    /// hosted on the book — an alert cannot hang off a menu item.
    @State private var noteDoors = BookNoteTitleDoors()
    /// VX-802: the window's wings brain, for the wing move's confirm.
    @Environment(WingsModel.self) private var wings: WingsModel?
    @State private var model: BookViewModel
    @State private var structure: BookStructureModel
    /// 13i-b U2 — the book's DOOR (the Arrivals face's model). Its own model
    /// rather than more of `BookViewModel` (P-9): it observes and judges
    /// arrivals and nothing else — since VX-821 through the review area the
    /// masthead door opens over the mode's body.
    @State private var arrivals: BookArrivalsModel
    /// 13i-d U4 — the book's ARCHIVED LINE (her #169(a)(1)): its own model
    /// (P-9), the Arrivals line's sibling on the same three hosts.
    @State private var archived: BookArchivedModel
    /// 13i-c U4 — THE BADGE FAMILY's facts for this book's rows (§6): ONE
    /// page-driven observation over the entries the book holds. Injectable
    /// for `model`'s reason (a pin loads it by hand).
    @State private var ownership: OwnershipFactsModel
    /// 13i-d U3 — the Index's GROUPED-BY state (the sitting record §17(f)):
    /// the masthead's `group ▾` sets it, the Index regroups by it. Its own
    /// model (P-9), remembered per book in a LOCAL store.
    @State private var grouping: BookIndexGroupingModel
    /// 13o U3 — SEARCH WITHIN THIS BOOK (R-13o-14 + the architect's F1): its
    /// own model (P-9) — the masthead's 🔍 and the answer drawn over the
    /// mode's body. Injectable for `model`'s reason.
    @State private var bookSearch: BookSearchModel
    /// VX-1038 — the book's TAGS (T-1…T-5): the per-book switch, the
    /// window's notes' pills and the "+" field. Its own model (P-9).
    /// Injectable for `model`'s reason (a pin drives `adopt` by hand).
    @State private var cardTags: BookCardTagsModel
    /// VX-881 — the per-book note-titles switch on Read's controls (P-9, its
    /// own model; `BookReadTitles.swift`).
    @State private var readTitles: BookReadTitlesModel
    /// VX-1080 (T-2) — the book's one title arbiter (P-9, its own model).
    @State private var titleTicker = BookTitleTickerModel()
    /// VX-1084 — the List mode's rows' edited stamps (P-9, its own model; its
    /// read is held only while List shows). VX-1105: and whether the panel
    /// beside the List is open. Injectable for `model`'s reason (a pin drives
    /// the row's act and reads the panel's state).
    @State private var listModel: BookListModel

    /// `model` is injectable for tests (hosted `.task` appearance callbacks
    /// don't fire under the test host — tests drive `adopt` by hand).
    /// `initiallyExpanded`: an explicit expand seed. Load-bearing again
    /// since her #43(a) ruling (13d batch 1) — Outline opens COLLAPSED, so
    /// a caller (or a pin) that needs prose on screen must expand what it
    /// means to read, exactly as she does.
    init(
        session: AppSession, readingID: String,
        model: BookViewModel? = nil,
        structure: BookStructureModel? = nil,
        arrivals: BookArrivalsModel? = nil,
        archived: BookArchivedModel? = nil,
        ownership: OwnershipFactsModel? = nil,
        grouping: BookIndexGroupingModel? = nil,
        initiallyExpanded: Set<String> = [],
        paneFocused: Bool = true,
        onPaneFocusRequest: (() -> Void)? = nil,
        revealPostID: String? = nil,
        revealInOutline: Bool = false,
        onRevealConsumed: (() -> Void)? = nil,
        revealSectionID: String? = nil,
        onRevealSectionConsumed: (() -> Void)? = nil,
        mintRequest: UUID? = nil,
        onMintRequestConsumed: (() -> Void)? = nil,
        tagRequest: UUID? = nil,
        onTagRequestConsumed: (() -> Void)? = nil,
        onNoteBox: ((String, NoteBoxReport?, NoteBoxDoor?) -> Void)? = nil,
        onBookMode: ((String, BookStructureModel.ViewMode?) -> Void)? = nil,
        bookSearch: BookSearchModel? = nil,
        onOpenSearchHit: ((BookOpenDoor.Landing) -> Void)? = nil,
        noteRoads: BookNoteRoads = BookNoteRoads(),
        cardTags: BookCardTagsModel? = nil,
        readTitles: BookReadTitlesModel? = nil,
        list: BookListModel? = nil
    ) {
        self.session = session
        self.readingID = readingID
        self.paneFocused = paneFocused
        self.onPaneFocusRequest = onPaneFocusRequest
        self.revealPostID = revealPostID
        self.revealInOutline = revealInOutline
        self.onRevealConsumed = onRevealConsumed
        self.revealSectionID = revealSectionID
        self.onRevealSectionConsumed = onRevealSectionConsumed
        self.mintRequest = mintRequest
        self.onMintRequestConsumed = onMintRequestConsumed
        self.tagRequest = tagRequest
        self.onTagRequestConsumed = onTagRequestConsumed
        self.onNoteBox = onNoteBox
        self.onBookMode = onBookMode
        self.onOpenSearchHit = onOpenSearchHit
        self.noteRoads = noteRoads
        let resolved = model ?? BookViewModel(session: session, readingID: readingID)
        for postID in initiallyExpanded { resolved.expand(postID) }
        _model = State(initialValue: resolved)
        // `structure` is injectable for the same reason `model` is (13c 2C):
        // a hosted test drives the view MODE from outside, and hosted
        // `.task` appearance callbacks don't fire under the test host.
        _structure = State(
            initialValue: structure
                ?? BookStructureModel(session: session, readingID: readingID))
        // Injectable for `model`'s reason: a pin drives the door's `adopt`.
        _arrivals = State(
            initialValue: arrivals
                ?? BookArrivalsModel(session: session, readingID: readingID))
        _archived = State(
            initialValue: archived
                ?? BookArchivedModel(session: session, readingID: readingID))
        _ownership = State(initialValue: ownership ?? OwnershipFactsModel())
        _grouping = State(initialValue: grouping ?? BookIndexGroupingModel(readingID: readingID))
        _bookSearch = State(
            initialValue: bookSearch ?? BookSearchModel(session: session, readingID: readingID))
        _cardTags = State(initialValue: cardTags ?? BookCardTagsModel(readingID: readingID))
        _readTitles = State(initialValue: readTitles ?? BookReadTitlesModel(readingID: readingID))
        _listModel = State(initialValue: list ?? BookListModel())
    }

    // Optional: test hosts (and future embeddings) may lack the
    // environment — fall back to the leading voice's tokens.
    @Environment(ThemeStore.self) private var themeStore: ThemeStore?
    @Environment(\.colorScheme) private var scheme
    /// VX-1109: the window's live tag colours (a one-tag lane's headings).
    @Environment(\.tagColorBook) private var colorBook
    /// VX-887: the masthead's mode row measures its STABLE widths in the
    /// view's own font context (`BookMastheadStableWidths.row`).
    @Environment(\.fontResolutionContext) private var fontContext
    @State private var newChapterPresented = false
    #if DEBUG
    /// **This book's own name in the DEBUG oracles** (18k UNIT C4 — the
    /// `MastheadStamp.oracleOwner` shape): minted once per view identity, it
    /// owns this book's focus door, navigator and anchor rows, and its rows
    /// read it by environment. DEBUG-only; the shipping build carries
    /// neither the field nor the mint.
    @State private var oracleOwner = UUID()
    #endif
    /// The owner above for a probe whose call site compiles in every build
    /// (`bookModeRowProbe` — a no-op outside DEBUG, where this is nil).
    private var debugOracleOwnerToken: UUID? {
        #if DEBUG
        return oracleOwner
        #else
        return nil
        #endif
    }
    @State private var chapterNameField = ""
    @State private var renameChapterTarget: ReadingSection?
    @State private var settingsShown = false
    /// 13i-c U3 (the U3 walk's finding W-1): the settings sheet's "Edit…"
    /// door HANDS the rule editor to the book view and closes itself — the
    /// editor's "also tag the N current members" OFFER is a toast on the
    /// window, and a still-open window-modal settings sheet blocked its
    /// button until the toast's clock ran out (walked: the press never
    /// landed). `pendingRuleEditor` waits for the settings sheet's dismissal;
    /// `ruleEditor` is the book view's own sheet item.
    @State private var pendingRuleEditor: RuleEditorModel?
    @State private var ruleEditor: RuleEditorModel?
    /// **13u3 UNIT A1 — the Outline PANE's width**, which is the only thing
    /// its text surfaces need that the prose column itself cannot tell them:
    /// how much whitespace stands beside the column. Read from the scroll
    /// view (the pane), written on a real change only, on the next turn (a
    /// harmless hop — `NearViewportObserver`'s doc). Zero until the
    /// first pass, where `outlineGutter` answers `.contained` — the shipped
    /// geometry, so the first frame is unchanged.
    @State private var outlinePaneWidth: CGFloat = 0
    // (13i-b U3: the bind sheet's state moved to `structure.bindOffer` — an
    // item that carries its own count, F-U2-3 — because the teaching offer
    // opens it from the structure model too.)

    private var tokens: VoiceTokens {
        themeStore?.tokens(for: scheme) ?? .fallback(for: scheme)
    }

    /// Outline's prose column (13c 2A): Write's own measure. The contained
    /// text surfaces carry `inlineSurfaceInset` on each side, so the text
    /// itself lands on exactly `EditorTypography.maxColumnWidth`.
    static let proseColumn =
        EditorTypography.maxColumnWidth + 2 * EditorTypography.inlineSurfaceInset

    /// **THE OUTLINE'S PROSE PLACEMENT** (13u3 UNIT A1, her R-13u-9). The
    /// column above is still the CHROME's measure — the masthead, the cards,
    /// the headings all stand on it — but the text surfaces now span the
    /// whole pane and place their prose back on exactly the point the
    /// centred column put it, so the whitespace beside it is theirs to
    /// decorate in.
    ///
    /// The bleed, term by term: the pane is padded 20 and two flexible
    /// margins centre a `min(pane − 40, proseColumn)` column, so the
    /// whitespace on each side is `(pane − column) / 2`, which is
    /// `max(20, (pane − proseColumn) / 2)` — 20 exactly while the column is
    /// squeezed, and the centring leftover plus the padding once it is not.
    private var outlineGutter: ProseGutter {
        guard outlinePaneWidth > 0 else { return .contained }
        return .outline(bleed: max(20, (outlinePaneWidth - BookView.proseColumn) / 2))
    }

    // (Wave 2c's DETAILS GUTTER — `outlineGutterWidth` · `outlineGutterSpacing`
    //  · `outlineFocusedRowWidth` — RETIRED at 18d batch 1, her U-17: *"the
    //  book's right gutter retires ENTIRELY"* once the bar moves into the
    //  sidebar's note box. Her ruling's own reason, U-10: *"then it can stop
    //  taking up room on the right."* The bar went to the box; the unfocused
    //  rows' facts line went with it — state 2 of the box carries the note's
    //  facts now, for the whole book rather than one card at a time. What is
    //  left is the prose at Write's measure, and it is CENTRED in the pane
    //  rather than left-anchored beside dead space (§5.4: *"the prose
    //  recentres on the full width"* — the taste note the correction round
    //  recorded as HELD, now answered).)

    var body: some View {
        // **18d batch 3 (her U-13): the navigator is the shared LEADING side
        // column** — *"the panel with the chapter names should also be
        // draggable to be a bit bigger."* It was an `HStack` of a 190-pt slab,
        // a `Divider` and the mode; it is the same three things, drawn by
        // `SideColumn` so the boundary carries the drag grammar (`SeamGrip`'s
        // 14-pt grip and resize pointer, our own line in every window state) and
        // the width she chooses is remembered. `shown` keeps wave 2c's rule
        // exactly: in INDEX the minimal navigator steps aside — the index
        // column IS the outline pane grown up, and it carries the same
        // masthead so no chrome is lost. The minimal pane stays beside every
        // other mode (her sharpening: "i do like the more minimal outline to
        // go along with the current modes").
        SideColumn(
            tokens: tokens,
            shown: structure.mode != .index,
            widthKey: BookNavigatorLayout.widthKey,
            subjectKey: readingID,
            edge: .leading,
            ideal: BookNavigatorLayout.idealWidth,
            // VX-1091: the floor holds the mode row's tabs in this voice.
            minimum: BookNavigatorLayout.minimumWidth(
                tabs: BookMastheadStableWidths.tabs(tokens: tokens, in: fontContext)),
            maximum: BookNavigatorLayout.maximumWidth
        ) {
            // The mode's own body. Nothing wraps it: Outline's prose column
            // claims Write's measure by `layoutPriority` INSIDE this body
            // (18d batch 1's closing-suite finding), and a container of ours
            // around it would take that measure back.
            switch structure.mode {
            case .index:
                BookIndexView(
                    session: session, model: model, structure: structure,
                    archived: archived,
                        masthead: { bookMasthead },
                    ownershipBadge: { ownershipBadge($0) },
                    grouping: grouping,
                    hostsQuietReceipt: quietReceiptHome == .indexColumnFooter,
                    // 13o U3 (F1): in Index the answer covers the PANE — the
                    // column keeps the masthead (and so the field) in view.
                    // VX-821: the Arrivals review area rides the same slot
                    // (and wins it while open — the masthead door stays in
                    // view beside it).
                    searchAnswer: arrivals.reviewOpen
                        ? AnyView(arrivalsReview)
                        : (bookSearch.isAnswering ? AnyView(searchSheet) : nil),
                    onEditInOutline: { postID in
                        // Editing lives where editing lives: land the note
                        // focused in Outline through the ascent's own door
                        // (the reveal is consumed by Outline's landing).
                        model.focus(postID)
                        model.requestReveal(postID)
                        structure.mode = .outline
                    },
                    // VX-303: the row menu's "Open in the full editor".
                    onOpenInWrite: { openInWrite($0) },
                    // VX-901: the row ⋯ carries the note-title set — the
                    // book's hosted asks and the composition's roads.
                    noteDoors: noteDoors, noteRoads: noteRoads)
            case .outline:
                // 13i-d U4: the archived line atop the content (zero height
                // when nothing is set aside). 17y B3 (h): the Arrivals line
                // that stood above it here (her 13i-b morning ruling) LEFT
                // the content — the door is the masthead's icon (R-17y-1),
                // visible in every mode, Outline included.
                //
                // VX-562 — THE PINNED NAV INFO (her ask: the chapters and
                // notes counts stay fixed while scrolling, and "show during
                // scroll what # note you're in, maybe what chapter you're
                // in"), MOVED by VX-724 (R-724-1 — *"please just move it to
                // the bottom bar of the book view, instead of the top"*) to a
                // bar at the page's FOOT: a SIBLING below the page, never
                // inside its scroll — every landing measures its anchors'
                // tops in the scroll's own space, and chrome in the content
                // would shift every one of them (the Index's archived-line
                // convention, the same reason).
                VStack(spacing: 0) {
                    BookArchivedLine(model: archived, structure: structure)
                    outlineBody
                        // WA-1: the receipt at the page's foot, trailing —
                        // on the PAGE, so it floats above the bar rather than
                        // over its counts (P-724-3, ruled R-724-2).
                        .overlay(alignment: .bottomTrailing) { pageFootReceipt }
                    OutlineBottomBar(
                        readingID: readingID, model: model, structure: structure,
                        archivedCount: archived.door.count, tokens: tokens)
                }
                .overlay { contentOverlay }
            case .list:
                // VX-1084 — the List mode (R-1036-29, R-1036-38): the book's
                // notes as the Library's own rows (`BookListView`), the
                // Outline's frame around them — the archived line atop, the
                // receipt at the page's foot, the bottom bar's counts and,
                // for the List's selected note, its place ("note 4 of 11 ·
                // tuesday" — the round-2 mockup's frame 9a).
                VStack(spacing: 0) {
                    BookArchivedLine(model: archived, structure: structure)
                    // VX-1105: the selected note beside the List — the
                    // Library's panel, its width first, the List giving way.
                    BookListPanelHost(
                        session: session, model: model, list: listModel, tokens: tokens,
                        onOpen: { openInWrite($0) }
                    ) {
                        BookListView(
                            session: session, model: model, structure: structure,
                            tags: cardTags, list: listModel, tokens: tokens,
                            noteDoors: noteDoors, noteRoads: noteRoads,
                            badge: { ownershipBadge($0) },
                            onOpen: { openInWrite($0) },
                            chapterDoor: { chapterMintDoor($0) },
                            // VX-1037 (L-7): a lane heading's own "+ new note".
                            laneDoor: { lane in
                                AnyView(LaneMintDoor(
                                    tokens: tokens, word: BookLanesCopy.mintWord, lane: lane,
                                    face: structure.laneMints[lane.index]
                                ) { mint(.gathering, door: .general(onNote: nil), lane: lane.index) })
                            },
                            // L-8: a lane heading's right-click in List too.
                            laneMenu: { lane in AnyView(laneMenu(lane)) })
                            .overlay(alignment: .bottomTrailing) { pageFootReceipt }
                    }
                    OutlineBottomBar(
                        readingID: readingID, model: model, structure: structure,
                        archivedCount: archived.door.count, tokens: tokens,
                        pair: model.navigatorViewedPair(
                            mode: .list, readForm: structure.readForm,
                            // VX-1037: the List's selected note names its lane.
                            chapterOf: { postID in
                                structure.chapterID(of: postID) ?? (structure.lanesActive
                                    ? model.entries.first { $0.postID == postID }?.laneIndex
                                        .map(BookLanes.key)
                                    : nil)
                            }),
                        records: false)
                }
                .overlay { contentOverlay }
            case .spread:
                // The picker's "Book" (13c 2A's rename, 2B's build): the
                // TWO-UP spread — each page a whole scrollable post, the
                // active one editable in Write or the takes stack (A43/A44).
                SpreadBookView(
                    session: session, model: model, structure: structure,
                    archived: archived,
                    // WA-1: its flip bar's trailing end hosts the receipt
                    // (the page foot only while an empty book draws no bar).
                    hostsQuietReceipt: quietReceiptHome == .modeBottomBar,
                    // VX-303: the page header's "open ↗".
                    onOpenInWrite: { openInWrite($0) })
                    .overlay(alignment: .bottomTrailing) { pageFootReceipt }
                    .overlay { contentOverlay }
            case .read:
                // READ is a PAIR (13c 2C, her direction): the vertical
                // infinite scroll, and true book pagination. Neither is
                // editable — her A43 ruling, which is what keeps Read a
                // place to read rather than a third editor.
                switch structure.readForm {
                case .flow:
                    ReadingFlowView(
                        session: session,
                        readingName: bookName,
                        // VX-1037 (L-4): a laned gathering's lanes open
                        // their sections as chapters do (empty ones skipped).
                        grouped: structure.readSectionsActive
                            ? structure.readGroups(entries: model.entries)
                            : [(nil, model.entries)],
                        onWake: { postID, blockID in
                            // The scrolled-open door (row 38, R-cor-7): a
                            // click on a sentence in Read lands in the
                            // EDITABLE index at THAT block — the one
                            // `LandingTarget`, consumed by the index.
                            model.requestLanding(LandingTarget(postID: postID, blockID: blockID))
                            structure.mode = .index
                        },
                        reveal: model.pendingReveal,
                        onRevealLanded: { model.consumeReveal() },
                        sizes: model.flowSurfaceSizes,
                        extentsCache: model.flowExtents,
                        // VX-645: what the page shows — the navigator's
                        // follow-highlight and ⌘↑/⌘↓'s seam read it.
                        onViewed: { model.noteFlowViewed($0) },
                        // VX-881: each note's quiet title line, behind the
                        // per-book switch beside Scroll · Pages.
                        noteTitles: readTitles.shown)
                    // WA-1: the receipt at the page's foot, trailing.
                    .overlay(alignment: .bottomTrailing) { pageFootReceipt }
                    .overlay { contentOverlay }
                case .pages:
                    pagedRead
                        // WA-1: the page foot only while an empty book
                        // draws no flip bar (the bar hosts otherwise).
                        .overlay(alignment: .bottomTrailing) { pageFootReceipt }
                        .overlay { contentOverlay }
                }
            }
        } panel: {
            navigator
        }
        .background(tokens.surface)
        // VX-563 (her kickoff ruling; A-648-6): ⌘↑ / ⌘↓ step to the previous /
        // next note while she READS — the book's key monitor, live only in the
        // focused pane, never while text holds the keyboard, never in Index.
        .background {
            BookNoteStepKeyMonitor(
                // VX-821: never under the review area — its keys are its own.
                isActive: paneFocused && !arrivals.reviewOpen, mode: structure.mode,
                onStep: { stepNote($0) })
                .frame(width: 0, height: 0)
        }
        #if DEBUG
        // 18k C4: the navigator's rows register under THIS book's name.
        .environment(\.debugOracleOwner, oracleOwner)
        #endif
        // 13c 2D (A31): the assembly's ORDER is a task input, so changing
        // the way she is looking restarts the observation rather than
        // re-sorting delivered rows (the window is applied by the query —
        // a post-fetch sort would sort the first N of the OLD order).
        // 13i-d U3: the in-book FILTER is the same kind of task input (the
        // Index's filter bar narrows the assembly by it, never a re-filter).
        .task(id: model.observationKey) { await model.start() }
        .task { await structure.start() }
        // 13i-c U4 — the badge facts, keyed on WHICH notes the book shows (a
        // title edit re-delivers entries but changes no id, so no re-read).
        .task(id: ownershipKey) {
            await ownership.observe(
                session: session, postIDs: model.entries.map(\.postID), inBook: readingID)
        }
        // VX-1038 — the pills' read, keyed on whether the switch shows tags,
        // WHICH notes the window holds, the book's wing and its rule (VX-1103,
        // re-ruled: a gathering's or a book's — the reading's own). Hidden
        // reads nothing.
        .task(id: cardTagsKey) {
            await cardTags.track(session: session, key: cardTagsKey)
        }
        // 13f batch 4: the pane's focus reaches the book's own focus
        // authority. `onChange` alone would miss the initial value, and a
        // book that mounts into an unfocused pane must not bring a live
        // editor with it.
        .onAppear {
            model.paneFocused = paneFocused
            model.onPaneFocusRequest = onPaneFocusRequest
            takeAscentRequest()
            takeChapterRequest()
            takeTagRequest()
        }
        .onChange(of: paneFocused) { _, focused in
            model.paneFocused = focused
            // VX-143 ladder r1 (MAJOR-1): a pane GAINING focus re-speaks
            // this book's note-box word. A READ book's report is nil on
            // BOTH sides of a focus flip, so the `.onChange(of:
            // noteBoxReport)` below never fires for it — and without this
            // publish a Read book gaining focus never says "no box" WHILE
            // focused, which left RootView's held slot (VX-141) standing a
            // phantom empty box forever (two finished books in a split,
            // focus returned to the first).
            //
            // GAIN ONLY — the sanity pass's catch, confirmed: two panes may
            // legally show the SAME book (the one-note-per-pane rule is
            // notes-only) in different modes, and `adoptNoteBox` decides by
            // book id — a departing Read pane's loss-side nil, landing
            // after the gaining pane's report, would wipe the box under the
            // focused pane. The loss side also has nothing to add: editing
            // modes already speak on loss through the report road (the
            // report flips nil), and a Read pane's loss was silent before
            // this run too. Published AFTER `model.paneFocused` so the
            // report is computed against the settled pass; `publishNoteBox()`
            // alone — the note-place channel has its own cadence.
            if focused { publishNoteBox() }
            // VX-292 U3: …and its mode, on the same gain-only rule.
            if focused { onBookMode?(readingID, structure.mode) }
        }
        // 18d batch 1 (her U-10): publish this book's note box. `.onAppear`
        // and `.onChange` together, because the box must be right on the
        // book's OPEN and not only after something moves; `.onDisappear`
        // clears it, so a book leaving the pane takes its box with it.
        .onAppear {
            publishNoteBox()
            // VX-292 U3: the book's mode, for the tour's step 11 (focused only).
            if paneFocused { onBookMode?(readingID, structure.mode) }
            // 18o U4 (R-18k-6): the book's leaving road, wired before the
            // first report (the trail starts empty, so the first can leave
            // nothing).
            SavepointOnLeave.wire(book: model, session: session)
            reportNotePlace()
#if DEBUG
            // The round-end Fable pass, MAJOR-1's door: a pin that mounts the
            // REAL shell has no road to this book's focus (the model is this
            // view's `@State`), so the book publishes its one focus act,
            // keyed by its own id (J41: never a singleton) — and, since 18k
            // C4, under THIS view's own name, so a second window on the same
            // book neither overwrites it nor takes it down on leaving.
            BookOutlineGeometry.publishFocusDoor(readingID, owner: oracleOwner) { model.focus($0) }
            // VX-303: …and its ONE open door, for the same reason.
            BookOutlineGeometry.publishOpenDoor(readingID, owner: oracleOwner) { openInWrite($0) }
            // VX-304: …and its mode tabs' one act (the click-over's carry).
            BookOutlineGeometry.publishModeDoor(readingID, owner: oracleOwner) { switchMode(to: $0) }
#endif
        }
        .onChange(of: noteBoxReport) { _, _ in
            publishNoteBox()
            reportNotePlace()
        }
        // VX-304: the box's DOORS are mode-shaped (the Index's live box hands
        // "Takes"; Outline's hands none — its bar has one), and a mode switch
        // can leave the report itself equal (the same note live on both
        // sides), so the doors are re-handed with the mode. FOCUSED panes only
        // — the VX-143 gain-only rule's reason: an unfocused pane's report is
        // nil, and its nil landing for a book the focused pane also shows
        // would decline the box under the focused pane.
        .onChange(of: structure.mode) { _, mode in
            if paneFocused { publishNoteBox() }
            // VX-292 U3: the book's mode, for the tour's step 11.
            if paneFocused { onBookMode?(readingID, mode) }
        }
        .onDisappear {
            onNoteBox?(readingID, nil, nil)
            onBookMode?(readingID, nil)
            // 18o U4 (R-18k-6): the book leaving its pane is a leaving for the
            // note she was in (the pane shows something else, the split
            // closes, another book takes the pane, the window goes).
            model.leaveBook()
#if DEBUG
            // 18k C4: THIS book's registrations — its door, its navigator,
            // its rows' anchors — and nothing another window's book still
            // answers for (the old `focusDoors[readingID] = nil` cleared the
            // other window's door too; measured, `DebugOracleTwoWindowTests`).
            BookOutlineGeometry.release(owner: oracleOwner)
#endif
        }
        // 13f W20(a): the ascent's request, taken once — whether this book
        // was already open (onChange) or opened by the ascent (onAppear).
        .onChange(of: revealPostID) { _, _ in takeAscentRequest() }
        // VX-821: any navigation the book takes while the review is open —
        // a mode, a note focused, a reveal or a landing asked for — closes it,
        // so it never stands over what she asked to see.
        .onChange(of: reviewSignal) { old, new in
            if arrivals.reviewOpen, ArrivalsReviewSignal.navigated(from: old, to: new) {
                arrivals.setReviewOpen(false)
            }
        }
        // 13n-b U4: the chapter landing, taken once (open already or opened by it).
        .onChange(of: revealSectionID) { _, _ in takeChapterRequest() }
        // VX-570 (the VX-439 run): ⌥⌘N's request, taken once — or as soon as
        // the book's row has arrived to choose the act by.
        // VX-1038 (T-4): …and the tagging act's request, the same shape —
        // one hook for both (the body's chain is at the type-checker's limit).
        .onChange(of: BookShellRequests(mint: mintRequest, tag: tagRequest, readingID: structure.reading?.id)) { _, _ in
            takeShellRequests()
        }
        .overlay(alignment: .bottom) {
            if let error = model.lastError ?? structure.lastError ?? bookSearch.lastError {
                Text(error)
                    .font(tokens.small)
                    .alarmVoice()
                    .textSelection(.enabled)
                    .padding(4)
            }
        }
        .alert("New Chapter", isPresented: $newChapterPresented) {
            TextField("Name", text: $chapterNameField)
            Button("Create") {
                let name = chapterNameField
                Task { await structure.createChapter(named: name) }
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(
            "Rename Chapter",
            isPresented: Binding(
                get: { renameChapterTarget != nil },
                set: { if !$0 { renameChapterTarget = nil } }),
            presenting: renameChapterTarget
        ) { section in
            TextField("Name", text: $chapterNameField)
            Button("Rename") {
                let name = chapterNameField
                Task { await structure.renameChapter(section.id, to: name) }
            }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $settingsShown, onDismiss: {
            // The Edit… handoff: the editor opens once the settings sheet is
            // gone, over the book itself (W-1).
            if let next = pendingRuleEditor {
                pendingRuleEditor = nil
                ruleEditor = next
            }
        }) {
            BookSettingsSheet(structure: structure) { editor in
                pendingRuleEditor = editor
            }
        }
        .sheet(item: $ruleEditor) { editor in
            RuleEditorSheet(model: editor)
        }
        // VX-802 (A-878-1): the note-title menu's asks — the ONE rename ask,
        // the ONE delete confirm, the ONE cross-wing move confirm.
        .bookNoteTitleAsks(noteDoors, session: session, wings: wings)
        // VX-1037 (R-1036-32): the lane move's ask before it takes a tag off.
        .laneMoveAsk(structure.laneMoves, laneName: { structure.laneName($0) })
        // VX-1037 (L-8): Rename Lane…'s field (an alert cannot hang off a menu
        // item; the book hosts it). A blank name unsets it — a one-tag lane
        // then reads as its tag.
        .alert(BookLanesCopy.renameTitle, isPresented: Binding(
            get: { renameLaneTarget != nil }, set: { if !$0 { renameLaneTarget = nil } })
        ) {
            // O-F5: the lane's display name is the placeholder, never the text.
            TextField(renameLanePlaceholder, text: $renameLaneName)
            Button(BookLanesCopy.renameConfirm) {
                if let index = renameLaneTarget {
                    let name = renameLaneName
                    Task { await structure.renameLane(index, to: name) }
                }
                renameLaneTarget = nil
            }
            Button(BookLanesCopy.cancel, role: .cancel) { renameLaneTarget = nil }
        }
        // 13i-b U3 — BIND INTO A BOOK (the door 13c 2D shipped as the
        // conversion offer), opened here by the teaching offer a hand-drag
        // earns (VX-616 retired the navigator's "+ new chapter" road and the
        // chapter follow-up it ran). The item carries its count (F-U2-3) and
        // the view order she was looking through (K2).
        .sheet(item: Bindable(structure).bindOffer) { offer in
            BindIntoBookSheet(offer: offer) { ownedNotes in
                Task {
                    let bound = await structure.bind(order: offer.order, ownedNotes: ownedNotes)
                    // FROZEN is the book's order now — drop the override
                    // so the menu stops claiming a separate way of
                    // looking (the "Save as This Book's Order" door's own
                    // rule; the content is identical at this instant, so
                    // nothing on screen moves).
                    if bound { model.viewOrder = nil }
                }
            }
        }
    }

    // MARK: - Search within this book (13o U3 — R-13o-14 + the architect's F1)

    /// The book's answer sheet — the passages land through the shell's road.
    private var searchSheet: some View {
        BookSearchSheet(
            tokens: tokens, model: bookSearch,
            onOpen: { postID, blockID, find in
                onOpenSearchHit?(BookOpenDoor.Landing(postID: postID, blockID: blockID, find: find))
            },
            // VX-1074 (D-1082-S1): a chapter of this book found by its name —
            // the field closes (the answer was drawn OVER the mode) and the
            // book takes its own chapter landing.
            onOpenChapter: { sectionID in
                bookSearch.close()
                landChapter(sectionID)
            })
    }

    /// **Drawn OVER the mode's body while the field holds words** — an
    /// overlay, never a container (the Outline's measure is claimed inside
    /// its own body; an overlay leaves every mode's layout, scroll and live
    /// editor exactly as they were, so clearing the field returns the mode
    /// untouched).
    ///
    /// **VX-821 (R-808-5): the Arrivals review area is drawn here too, and
    /// wins while open** — the same overlay grammar, for her ruling's own
    /// reason: Done returns the book's prior mode exactly as she left it.
    @ViewBuilder private var contentOverlay: some View {
        if arrivals.reviewOpen {
            arrivalsReview
        } else if bookSearch.isAnswering {
            searchSheet
        }
    }

    /// **The Arrivals review area** (VX-821 — R-808-5, one home): the
    /// masthead door's press opens it over the mode's body; Done, esc, the
    /// door again, a mode tab or any navigation the book takes closes it
    /// (`ArrivalsReviewSignal`).
    private var arrivalsReview: some View {
        BookArrivalsReview(
            model: arrivals, structure: structure,
            hostsQuietReceipt: quietReceiptHome == .reviewBar,
            onDone: { arrivals.setReviewOpen(false) })
    }

    /// The book facts a navigation moves — while the review is open, a change
    /// she asked for closes it so she sees what she asked for.
    private var reviewSignal: ArrivalsReviewSignal {
        ArrivalsReviewSignal(
            mode: structure.mode,
            focusedPostID: model.focusedPostID,
            indexSelectedPostID: model.indexSelectedPostID,
            spreadFirstPostID: model.spreadEntries.first?.postID,
            reveal: model.pendingReveal,
            chapterReveal: model.pendingChapterReveal,
            landingPostID: model.pendingLanding?.postID)
    }

    // MARK: - The navigator (R43: chapters · outline · settings)

    /// The book's masthead chrome — title, the mode tabs, settings, the
    /// order control, the finished chip. ONE definition for the navigator
    /// AND the index column's header (wave 2c), so the two can never
    /// disagree about what the book's header says.
    ///
    /// The mode control is quiet voiced WORD-TABS now, not the segmented
    /// picker (wave 2c, the W8-2 restyle mandate — the segmented control is
    /// exactly the dated chrome grammar the mockups retire, and its ideal
    /// width already forced `.controlSize(.small)` at three labels; a
    /// fourth would have re-run the b6dae25 overflow the old comment here
    /// documented). The tabs own their line WHOLE (gear on the title line,
    /// labels lineLimit(1) + fixedSize): the first claim that "four labels
    /// + the gear measure under 190 pt" was falsified by the walk — the
    /// compressed row wrapped the words mid-letter. (VX-887: the ORDER DIAL
    /// shares the tabs' line wherever the width class says it fits —
    /// `BookMastheadModeRow` — and drops below them where it does not; the
    /// tabs themselves still never compress.)
    /// **VX-804 — the open book's name, as every face of this view says it**
    /// (the masthead, the Outline's page heading, Read ▸ Scroll's title):
    /// the reading row the structure model HOLDS for the view's life
    /// (`BookStructureModel.start()` observes `Queries.reading`), so a rename
    /// — Book Settings', a sync's — repaints the open book in place. It used
    /// to be `BookViewModel.readingName`, read ONCE at `start()` and never
    /// again (the tester's "couldn't get the new name to appear until I left
    /// that part of the app"); that copy is retired, and with it the view's
    /// `readingName:` override, which no host passed and which would have
    /// frozen the faces the same way. One row, one projection, one source.
    private var bookName: String { Self.shownName(of: structure.reading) }

    /// The name a book view shows for `reading` (pure — "book" before the
    /// row arrives, the shipped fallback).
    nonisolated static func shownName(of reading: Reading?) -> String {
        reading?.name ?? "book"
    }

    /// **The book's masthead — ONE view** (VX-1106, her report: "the distance
    /// of those 5 options from the top bar is changing when i move between
    /// options … it's differently only in index"). Its parts below were a bare
    /// builder, so each host's stack laid them out as its own children: the
    /// navigator's `VStack(spacing: 6)` stood them 6 pt apart, while the Index
    /// column's `masthead().padding(…)` padded EACH part — 12 pt above and 8
    /// below every one — and its mode row stood 20 pt under the title line, 14
    /// lower than in every other mode. One stack with its own spacing makes the
    /// masthead the same view in every host; a host's padding frames it once.
    private var bookMasthead: some View {
        VStack(alignment: .leading, spacing: BookNavigatorLayout.mastheadSpacing) {
            bookMastheadParts
        }
    }

    @ViewBuilder private var bookMastheadParts: some View {
        // The gear rides the TITLE line (which truncates and so always
        // yields), leaving the tab row the column's whole width — in the
        // 190 pt navigator, tabs + gear on one line compressed the labels
        // into mid-word wraps ("outl/ine"), the b6dae25 class this walk
        // caught live (2026-08-31).
        //
        // VX-1014: ONE Layout, never wider than the column — the open search
        // field's floor first (never past the room), then the name whole,
        // then the field's growth; the name yields the rest. At rest it is
        // the HStack it replaced (`BookMastheadTitleLine`).
        BookMastheadTitleLine {
            Text(tokens.path([bookName]))
                .bookNameProbe(.masthead, readingID: readingID, name: bookName)
                .font(tokens.heading)
                .foregroundStyle(tokens.accent)
                .lineLimit(1)
            // 13o U3 — SEARCH THIS BOOK (her R-13o-14): the masthead's right,
            // a magnifying glass at rest, the field only when clicked.
            BookSearchDoor(tokens: tokens, model: bookSearch)
            // 17y B3 item (h) — THE ARRIVALS DOOR (R-17y-1): the small icon
            // beside the gear, calm when nothing waits, presence when
            // something does; a press opens the review area over the book's
            // content and a second press closes it (VX-821, R-808-5 — the
            // popover retired). A BOOK's door only — a gathering holds
            // nothing, so it has none (P-2).
            if BookArrivalsDoor.isDrawn(for: structure.reading) {
                BookArrivalsDoor(model: arrivals, structure: structure)
            }
            Button {
                settingsShown = true
            } label: {
                Image(systemName: "gearshape")
            }
            .buttonStyle(.borderless)
            .help(CapabilityRegistry.capability(.openBookSettings).verb
                + " — collecting, finish, seal, own, length, rename")
        }
        // VX-1014 (D-1082-S3): the title line's OWN laid-out width, for the
        // DEBUG oracle (`BookOutlineGeometry.mastheadTitleLines`) — the whole
        // observation gated, so Release carries none (ladder round 1 NIT 1).
        #if DEBUG
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            BookOutlineGeometry.recordMastheadTitleLine(readingID, width, owner: oracleOwner)
        }
        // VX-1106: and where it stands, for the mode row's height pin — under
        // THIS book's name (the VX-1101 ladder's R1-4).
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
            BookMastheadProbe.recordTitleLine(readingID, frame, owner: oracleOwner)
        }
        #endif
        // VX-887 (her three rulings, 2026-11-05 — "the area in books is a bit
        // crowded and lacks visual hierarchy"): the ORDER DIAL rides the mode
        // row's one line — the modes leading, the dial at the trailing end —
        // and wraps below the modes only when the width class says so. ONE
        // Layout over these same two views (`BookMastheadModeRow`), decided at
        // whole points from STABLE widths — the tabs at their widest active
        // state, the dial at the stable width of the face it SHOWS (VX-896,
        // PROVISIONAL F-896 (1): "as soon as it would have standard spacing")
        // — never `ViewThatFits`, so a rename, a mode switch or a resize back
        // and forth never moves the line count off the width's own answer; a
        // look whose face needs more room than standard spacing leaves can.
        //
        // VX-914 ladder F1 — THE ROW WAITS FOR THE BOOK'S ROW. The dial is
        // counted at the face it shows, and before the book's row lands that
        // face is the placeholder "book's order ▾" — so a row drawn then
        // decided its line count from a placeholder and could flip it when the
        // real face landed (one line to two, or two to one, in a width band).
        // The tabs and the dial are ONE layout and ONE decision, so the whole
        // row draws only once the row it counts is here: its first paint is at
        // the book's real face, and no placeholder is ever counted. (A book
        // tombstoned while open reads as the same nil, so the row retires with
        // it — R2-N1, accepted.)
        if let reading = structure.reading {
            let stable = BookMastheadStableWidths.row(
                tokens: tokens, in: fontContext,
                face: BookOrderDial.face(tokens, order: BookOrderDial.shownOrder(
                    stored: BookOrderChoices.storedLabel(for: reading),
                    viewOrder: model.viewOrder)))
            BookMastheadModeRow(tabsWidth: stable.tabs, dialCounted: stable.dial, probeKey: readingID) {
                HStack(spacing: BookMastheadModeRowRule.tabSpacing) {
                    // Outline · Index · Book · Read — Index sits beside the
                    // writing surface, mirroring the note row's Write · Takes ·
                    // Index · Read shape (her cohesion mandate, W8-2).
                    ForEach(Self.tabOrder, id: \.self) { mode in
                        modeTab(Self.tabLabel(mode), mode)
                    }
                }
                // VX-1106: where the five tabs stand (the height pin's oracle;
                // a modifier, so the row still lays out exactly two views),
                // under THIS book's name (the VX-1101 ladder's R1-4).
                .bookModeRowProbe(readingID, owner: debugOracleOwnerToken)
                orderControl
            }
            // VX-1040: a hand-ordered book's look keeps Save and Back in
            // plain sight, under the row (two short lines while a look is on).
            lookDoors
        }
        // 13c 2C: READ's pair of faces (her direction — "the
        // Apple-Books/Kindle PAIR of modes"). It sits UNDER the mode
        // tabs rather than in a bottom bar, because one of the two
        // faces (the flow) is a vertical scroll and carries no bottom
        // chrome at all — the A6 argument. Surface-local, so
        // recorded rather than declared (Stage 4 lesson 10).
        //
        // VX-881 (RT-1, R-1036-21/-40): beside it, in Scroll, the per-book
        // note-titles switch (the round-1 mockup's frame 10d) — one layout
        // over the two, the switch under the picker when the navigator is too
        // narrow for both at their stable widths (`BookReadControlsRow`).
        // Pages draws no switch: each note already starts under its title.
        if structure.mode == .read {
            BookReadControlsRow {
                Picker("", selection: Binding(
                    get: { structure.readForm },
                    set: { switchReadForm(to: $0) })) {
                    Text(tokens.chromeLabel("Scroll")).tag(BookStructureModel.ReadForm.flow)
                    Text(tokens.chromeLabel("Pages")).tag(BookStructureModel.ReadForm.pages)
                }
                .pickerStyle(.segmented)
                .controlSize(.small)
                .help("Read the book as one continuous scroll, or as real pages "
                    + "with the text flowing across them")
                if structure.readForm == .flow {
                    BookReadTitlesSwitch(
                        tokens: tokens, shown: readTitles.shown, toggle: { readTitles.toggle() })
                }
            }
        }
        // 13i-d U3 — THE GROUPED-BY CONTROL (the sitting record §17(f), ruled:
        // "the Index masthead"): drawn only while the Index is the mode.
        if structure.mode == .index {
            BookIndexGroupingControl(tokens: tokens, grouping: grouping, structure: structure)
        }
        // 13i-c U4 (F-U3-7): the chip reads the book's state from the one
        // pure rule — a SEALED book says sealed (it is finished too, but
        // "the book is done" is the truer word).
        if let reading = structure.reading,
           let chip = BookStateCopy.navigatorChip(
               finished: reading.locked, sealed: reading.sealedAt != nil,
               // 13i-e U2: a book opened from Archived says where it lives.
               archived: reading.archivedAt != nil) {
            Text(tokens.chromeLabel(chip))
                .font(tokens.small)
                .foregroundStyle(tokens.accent)
                .lineLimit(1)
        }
    }

    /// One quiet word-tab (the note masthead's grammar): the active mode
    /// wears ink weight + the accent; every other is a muted word.
    private func modeTab(_ label: String, _ mode: BookStructureModel.ViewMode) -> some View {
        Button {
            switchMode(to: mode)
        } label: {
            // VX-887: the words are `BookModeTabLabel` — the face the mode
            // row's stable width measures (P-8's one line inside it).
            BookModeTabLabel(tokens: tokens, label: label, active: structure.mode == mode)
        }
        .buttonStyle(.plain)
        .help(modeHelp(mode))
        // 13s-b U2: step 9's climb ends on the Index tab.
        .tourAnchor(.bookModeTab(Self.tourMode(mode)), cornerRadius: 5)
    }

    /// **The book's mode row, in order, and each tab's word** — named once
    /// so the onboarding tour's step 11 quotes the views it teaches
    /// (VX-292 U3; 13u4 UNIT S3's rule — a door's name is its constant).
    /// The table is `BookModeTabs` (the VX-1036 run, batch 3 — hoisted so the
    /// mode row's measure compiles on its own); these names forward.
    static var tabOrder: [BookStructureModel.ViewMode] { BookModeTabs.order }

    static func tabLabel(_ mode: BookStructureModel.ViewMode) -> String {
        BookModeTabs.label(mode)
    }

    /// 13s-b U2: a book mode in the tour's vocabulary.
    static func tourMode(_ mode: BookStructureModel.ViewMode) -> Tour.BookMode {
        switch mode {
        case .outline: .outline
        case .list: .list
        case .index: .index
        case .spread: .book
        case .read: .read
        }
    }

    private func modeHelp(_ mode: BookStructureModel.ViewMode) -> String {
        switch mode {
        case .outline: "The book's writing surface — every note in one column"
        case .list: "The book's notes as rows — each one's day, tags and last edit, in the book's order"
        case .index: "The book's index — chapters and notes beside the whole text"
        case .spread: "The two-up spread — each page a whole note"
        case .read: "Read the book as pure text"
        }
    }

    private var navigator: some View {
        ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: BookNavigatorLayout.mastheadSpacing) {
                bookMasthead
                ScrollView {
                    // **18d batch 3 (her U-13): the chapters have room.** The
                    // list was one `VStack(spacing: 2)` of text-height rows, so
                    // a book of chapters read as a solid block of words —
                    // *"the chapters feel too tightly clustered."* Now each
                    // GROUP is its own stack (its chapter row and the notes
                    // under it, touching, because they belong together) and the
                    // groups stand apart by the mockup's own group gap; the
                    // rows themselves carry the sidebar's generous pitch.
                    VStack(alignment: .leading, spacing: BookNavigatorLayout.groupSpacing) {
                        if structure.lanesActive {
                            // VX-1037 (L-4): a laned gathering's navigator — a
                            // row per lane with its count (the empty ones too:
                            // a week shows its empty wednesday — R-1036-41),
                            // its notes beneath; unfiled last while it holds one.
                            navigatorLaneGroups
                        } else {
                        ForEach(structure.grouped(entries: model.entries), id: \.section?.id) { group in
                          VStack(alignment: .leading, spacing: BookNavigatorLayout.rowSpacing) {
                            if let section = group.section {
                                // R19's insertion bar: the drop target
                                // shows exactly where the chapter lands.
                                if chapterDropTarget == section.id {
                                    Rectangle()
                                        .fill(tokens.ring)
                                        .frame(height: 2)
                                }
                                // Row 8 (her "the chapters + the blocks named
                                // the same" — the Sherlock book): a chapter
                                // whose ONE note says its name shows ONE row,
                                // and that row OPENS the note.
                                let collapsedNote = BookOutlineRows.noteLineCollapsesIntoChapter(
                                    section: section, entries: group.entries)
                                    ? group.entries.first : nil
                                Button {
                                    // A collapsed one-note chapter row IS
                                    // the note's row (row 8) and takes the
                                    // note row's act by tab — R-cor-17: in
                                    // Read it lands the read page, never a
                                    // jump into Outline.
                                    if let collapsedNote {
                                        BookNavigatorDoor.noteRowClicked(
                                            collapsedNote, model: model, structure: structure)
                                    } else {
                                        navigateToChapter(section)
                                    }
                                } label: {
                                    // VX-562: the label — grip, name, the
                                    // one-note chapter's note marker, and in
                                    // Outline the viewed-chapter wash — is its
                                    // own view, so a viewed-pair change
                                    // re-renders the marks and never this
                                    // whole body. It carries the row's FRAME
                                    // (the wash covers the whole row).
                                    //
                                    // 13f W11a: the whole ROW is the target,
                                    // not the glyphs — INSIDE the label (the
                                    // correction round's walk, capture 23: a
                                    // click right of the text did nothing,
                                    // because a plain Button acts on its
                                    // LABEL's shape; a frame + contentShape
                                    // outside the button widened the
                                    // hover/menu shape only).
                                    //
                                    // 18d batch 3: at the generous pitch, and
                                    // the taller row is a bigger target too.
                                    NavigatorChapterLabel(
                                        model: model, structure: structure,
                                        mode: structure.mode, readForm: structure.readForm,
                                        rowKey: section.id, name: section.name,
                                        collapsedNote: collapsedNote, tokens: tokens,
                                        follow: navigatorFollow,
                                        trailingRoom: chapterMintKind == nil
                                            ? 0 : BookNavigatorLayout.chapterDoorRoom)
                                        .contentShape(Rectangle())
                                        .navigatorRowFrame(section.id, chapter: true)
                                }
                                .buttonStyle(.plain)
                                // VX-1039/ledger row 14 — the chapter's own "+"
                                // (mockup-1 frame 8b), a further renderer of
                                // `.newNoteInChapter`: its own button over the
                                // row's trailing end, never the row's act.
                                .overlay(alignment: .trailing) { navigatorChapterMintDoor(section) }
                                // VX-646: the row's scroll identity (the follow's reveal).
                                .id(BookNavigatorFollow.chapterRowID(section.id))
                                .contextMenu {
                                    chapterMenu(section)
                                    if let collapsedNote {
                                        Divider()
                                        // VX-802: the collapsed note's own row — its
                                        // note-title menu (A-878-1).
                                        BookNoteTitleMenu(
                                            structure: structure, postID: collapsedNote.postID,
                                            title: collapsedNote.displayTitle,
                                            pinned: collapsedNote.pinned,
                                            doors: noteDoors, roads: noteRoads)
                                    }
                                }
                                .draggable(BookStructureModel.BookDrag.chapter(section.id).payload)
                                .dropDestination(for: String.self) { items, _ in
                                    acceptDrop(
                                        items, chapter: .chapter(section.id),
                                        post: .chapter(section.id))
                                } isTargeted: { targeted in
                                    if targeted {
                                        chapterDropTarget = section.id
                                    } else if chapterDropTarget == section.id {
                                        chapterDropTarget = nil
                                    }
                                }
                            } else if structure.chaptersActive {
                                Text(tokens.chromeLabel("unfiled"))
                                    .font(tokens.small.weight(.semibold))
                                    .foregroundStyle(tokens.muted)
                                    .frame(
                                        minHeight: BookNavigatorLayout.chapterRowHeight,
                                        alignment: .leading)
                            }
                            // The top-level outline: posts; clicking one
                            // opens it in the CURRENT editor (R43 — no
                            // context jump). A note line that collapsed into
                            // its chapter row (row 8) is not drawn twice.
                            let noteLines = group.section.map { section in
                                BookOutlineRows.noteLineCollapsesIntoChapter(
                                    section: section, entries: group.entries)
                                    ? [] : group.entries
                            } ?? group.entries
                            ForEach(noteLines, id: \.postID) { entry in
                                navigatorNoteRow(entry, indented: group.section != nil)
                            }
                          }
                        }
                        }
                        // The end drop zone: drag a chapter past the last
                        // one to land it at the end (R19). 13f W11a: taller,
                        // because with TWO chapters this strip was the ONLY
                        // way to move one down and it was 14 pt of nothing.
                        if structure.chaptersActive, structure.reading?.kind == .book {
                            if chapterDropAtEnd {
                                Rectangle()
                                    .fill(tokens.ring)
                                    .frame(height: 2)
                            }
                            Color.clear
                                .frame(height: 28)
                                .frame(maxWidth: .infinity)
                                .contentShape(Rectangle())
                                .dropDestination(for: String.self) { items, _ in
                                    acceptDrop(items, chapter: .end, post: .unfiled)
                                } isTargeted: { chapterDropAtEnd = $0 }
                        }
                    }
                    // VX-562: room for the viewed chapter's wash to reach past
                    // its row (`BookNavigatorLayout.washBleed`) — the list's
                    // content steps in by the bleed and its scroll steps out
                    // by the same into the column's own padding, so every
                    // row's text and frame stand exactly where they stood; only
                    // the scroll's clip (and its scroller) moves outward, by
                    // the bleed, which is what lets the wash's rounded ends
                    // show instead of being cut square at the clip.
                    .padding(.horizontal, BookNavigatorLayout.washBleed)
                    .id("nav-noop")
                }
                // VX-646 — the list follows its highlighted row (the Open
                // list's idiom, `BookNavigatorFollow`): the rows' frames are
                // read in the list's own visible space, the list's height and
                // her hand's scroll phase reach the follow, and the reveal
                // lands through this reader's proxy.
                .coordinateSpace(name: BookNavigatorFollow.space)
                .onScrollGeometryChange(for: CGFloat.self) { $0.containerSize.height } action: { _, height in
                    navigatorFollow.listResized(height)
                }
                .onScrollPhaseChange { _, phase in navigatorFollow.phase(phase) }
                .onAppear { wireNavigatorFollow(proxy) }
                .padding(.horizontal, -BookNavigatorLayout.washBleed)
                Spacer(minLength: 4)
                if let reading = structure.reading, reading.kind == .book {
                    // VX-553 (the VX-439 run — her words: "'restore deleted
                    // chapter' can NOT be in between new note and new chapter
                    // at the bottom of a book"): the foot's doors in ONE
                    // order, as data (`BookFootDoors.book`) — the two everyday
                    // mints side by side, the recovery door after them and set
                    // apart. Each door's words, act and condition are
                    // unchanged; only the order and the gap are new.
                    ForEach(BookFootDoors.book(
                        journalTrait: Queries.hasJournalTrait(reading.profile),
                        finished: reading.locked,
                        hasDeletedChapters: !structure.deletedSections.isEmpty
                    ), id: \.self) { door in
                        footDoor(door)
                    }
                }
                if structure.reading?.kind == .gathering {
                    // VX-616 (her ruling 2026-10-28 — "agree with removing the
                    // button"): the gathering's foot no longer draws "+ new
                    // chapter". It ACTED (13c 2D's bind-then-chapter
                    // choreography) but read as a promise a gathering cannot
                    // keep — a gathering holds no notes, so it has no
                    // chapters. Binding stays where it is asked for by name:
                    // the row menu's "Bind into a Book…" (`.bindIntoBook`) and
                    // the teaching offer a hand-drag earns. The foot is data
                    // (`BookFootDoors.gathering`, pinned): "+ new note" alone.
                    //
                    // VX-217 (her ruling): the footer that explained what a
                    // gathering is (batch 6's legibility notice) is GONE: "we
                    // don't need that info here, it's in the field guide if
                    // they care and it looks cluttered." The note door is
                    // always drawn; where a new note can't land it greys and
                    // says why (R-VX214-3).
                    ForEach(BookFootDoors.gathering(), id: \.self) { door in
                        if door == .newNote {
                            GatheringNoteDoor(
                                tokens: tokens, word: GatheringNoteDoorCopy.navigatorWord,
                                face: generalMintFace
                            ) {
                                mint(.gathering, door: generalMintDoor)
                            }
                        }
                    }
                }
                // (The quiet slot that stood at the navigator's foot here —
                // 13i-d U3, P-13id-U3-6 — moved to the MAIN column's foot at
                // the 13n-a walk's WA-1: ~200 pt truncated every real
                // receipt. `BookNoteBox.quietReceiptHome` says where.)
            }
            .padding(BookNavigatorLayout.contentInset)
            // 18d batch 3: NO fixed width any more — `SideColumn` gives the
            // panel the width she dragged (190 … 360, remembered).
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tokens.room)
            .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                #if DEBUG
                BookOutlineGeometry.recordNavigator(
                    readingID, CGRect(origin: .zero, size: size), owner: oracleOwner)
                #endif
            }
            .coordinateSpace(name: BookNavigatorLayout.space)
        }
    }

    /// **One navigator NOTE row** (factored at VX-1037 so the chapter groups
    /// and the lane groups draw the same row): the row's one door by tab, the
    /// note-title menu, the drag, and the drop that lands here.
    @ViewBuilder
    private func navigatorNoteRow(_ entry: Queries.ReadingEntry, indented: Bool) -> some View {
        Button {
            // ONE door, by tab (R-cor-17): in Read the row lands the read page
            // (Scroll: the flow; Pages: the reader) and never leaves Read; the
            // spread page-jumps (13b 4F); Outline opens the note.
            BookNavigatorDoor.noteRowClicked(entry, model: model, structure: structure)
        } label: {
            // Batch 9 (R100's continuation): the marked post wears the color ›
            // in the navigator too — and while PAGING, the current page does
            // (13b 4F). VX-562: in Outline the mark is the note the page is
            // SHOWING (her ruling — never the caret's), drawn by its own view.
            NavigatorNoteLabel(
                model: model, mode: structure.mode,
                readForm: structure.readForm, entry: entry,
                tokens: tokens, follow: navigatorFollow)
            .padding(.leading, indented ? 10 : 0)
            // The whole row is the target — inside the label (see the chapter
            // row). 18d batch 3: a note row nests UNDER its chapter, so it
            // takes the column's compact pitch rather than the chapter's
            // generous one — the step between them is the hierarchy, drawn.
            .frame(
                maxWidth: .infinity,
                minHeight: BookNavigatorLayout.noteRowHeight,
                alignment: .leading)
            .contentShape(Rectangle())
            .navigatorRowFrame(entry.postID, chapter: false)
        }
        .buttonStyle(.plain)
        // VX-646: the row's scroll identity (the follow's reveal).
        .id(BookNavigatorFollow.noteRowID(entry.postID))
        // VX-802 (A-878-1): the note-title menu.
        .contextMenu {
            BookNoteTitleMenu(
                structure: structure, postID: entry.postID,
                title: entry.displayTitle, pinned: entry.pinned,
                doors: noteDoors, roads: noteRoads,
                currentLane: BookStructureModel.destination(of: entry))
        }
        // 13f W11: a post row DRAGS (her ruling — "pick up a post and move it
        // to another chapter") and RECEIVES (a chapter dropped between posts
        // snaps to the nearest chapter boundary — W11a's reach half).
        .draggable(structure.postDragPayload(entry.postID))
        .dropDestination(for: String.self) { items, _ in
            acceptDrop(items, chapter: .post(entry.postID), post: .post(entry.postID))
        } isTargeted: { targeted in
            if targeted {
                postDropTarget = entry.postID
            } else if postDropTarget == entry.postID {
                postDropTarget = nil
            }
        }
        .overlay(alignment: .top) {
            // VX-1037: in a laned gathering, only where the drop would act.
            if postDropTarget == entry.postID,
               structure.dropLights(.post(entry.postID), entries: model.entries) {
                Rectangle().fill(tokens.ring).frame(height: 2)
            }
        }
    }

    /// **VX-1037 (L-6) — a lane heading's (or the trailing group's) drop**: a
    /// note dropped here moves to that lane through the structure model's one
    /// dispatcher (`acceptDrop` → `LaneMoveDoor`), and the heading LIGHTS only
    /// where the move can work for the note in flight (the false-offer rule).
    /// `targetKey` is the heading's own drop-state key; `site` what it means.
    private func laneDropTarget(
        _ site: BookStructureModel.PostDropSite, targetKey: String,
        state: Binding<String?>
    ) -> LaneDropTarget {
        LaneDropTarget(
            tokens: tokens, lit: state.wrappedValue == targetKey
                && structure.dropLights(site, entries: model.entries),
            accept: { items in acceptDrop(items, chapter: .end, post: site) },
            targeted: { targeted in
                if targeted {
                    state.wrappedValue = targetKey
                } else if state.wrappedValue == targetKey {
                    state.wrappedValue = nil
                }
            })
    }

    /// **VX-1037 (L-4) — a laned gathering's navigator groups**: a row per
    /// lane in lane order with its count — the EMPTY ones too (R-1036-41: a
    /// week shows its empty wednesday) — its notes beneath, and "unfiled" last
    /// only while it holds a note (L-9). A lane row's click opens the lane as
    /// a chapter row's does (`navigateToLane`).
    @ViewBuilder
    private var navigatorLaneGroups: some View {
        ForEach(structure.laneGroups(entries: model.entries), id: \.key) { group in
            VStack(alignment: .leading, spacing: BookNavigatorLayout.rowSpacing) {
                if let lane = group.lane {
                    let key = BookLanes.key(lane.index)
                    Button {
                        navigateToLane(lane)
                    } label: {
                        NavigatorChapterLabel(
                            model: model, structure: structure,
                            mode: structure.mode, readForm: structure.readForm,
                            rowKey: key, name: lane.name,
                            collapsedNote: nil, tokens: tokens,
                            follow: navigatorFollow,
                            trailingRoom: BookNavigatorLayout.chapterDoorRoom,
                            showsGrip: false, count: group.entries.count,
                            nameInk: laneInk(lane))
                            .contentShape(Rectangle())
                            .navigatorRowFrame(key, chapter: true)
                    }
                    .buttonStyle(.plain)
                    .help(BookLanesCopy.navigatorRowHelp)
                    // L-7 (mockup-1 frame 4): the lane's own "+" over the row's
                    // trailing end — its own button, never the row's act.
                    .overlay(alignment: .trailing) {
                        LaneMintDoor(
                            tokens: tokens, word: ChapterMintDoorCopy.plus, lane: lane,
                            face: structure.laneMints[lane.index], compact: true
                        ) { mint(.gathering, door: .general(onNote: nil), lane: lane.index) }
                    }
                    // VX-646: the row's scroll identity (the follow's reveal).
                    .id(BookNavigatorFollow.chapterRowID(key))
                    // L-8: the heading's right-click, on its navigator row too.
                    .contextMenu { laneMenu(lane) }
                    // L-6: the navigator takes the same drop as the page.
                    .modifier(laneDropTarget(
                        .chapter(key), targetKey: key, state: $navigatorLaneDropTarget))
                } else {
                    Text(tokens.chromeLabel(BookPanelCopy.unfiled))
                        .font(tokens.small.weight(.semibold))
                        .foregroundStyle(tokens.muted)
                        .lineLimit(1)
                        .frame(
                            maxWidth: .infinity,
                            minHeight: BookNavigatorLayout.chapterRowHeight, alignment: .leading)
                        .contentShape(Rectangle())
                        .modifier(laneDropTarget(
                            .unfiled, targetKey: "unfiled", state: $navigatorLaneDropTarget))
                }
                ForEach(group.entries, id: \.postID) { entry in
                    navigatorNoteRow(entry, indented: true)
                }
            }
        }
    }

    /// Where this book's quiet receipt sits right now (WA-1 — one rule,
    /// `BookNoteBox.quietReceiptHome`; every host below asks it).
    private var quietReceiptHome: BookNoteBox.QuietReceiptHome {
        BookNoteBox.quietReceiptHome(
            mode: structure.mode, pagedRead: structure.readForm == .pages,
            // Both flip bars draw only over a book with notes.
            modeBarShown: !model.entries.isEmpty,
            box: noteBoxReport?.state,
            // VX-821: the review area covers the mode's bar and page foot.
            reviewing: arrivals.reviewOpen)
    }

    /// **The page foot's quiet slot** (WA-1 — Outline and Read's flow have no
    /// bottom bar that hosts it, so the receipt sits at the main column's
    /// bottom TRAILING end, where every bar puts it; Outline's position bar,
    /// VX-724, holds no receipt slot — the receipt floats on the page just
    /// above it — P-724-3, ruled R-724-2). An OVERLAY, so nothing in the column
    /// moves for it (18i's always-mounted rule, kept: idle it is the empty
    /// line at zero width). While it speaks it backs itself with the page's
    /// own colour, so prose scrolled under the corner never reads through
    /// the words; idle it takes no hits.
    private var pageFootReceipt: some View {
        let hosting = quietReceiptHome == .pageFoot
        // VX-676: the line speaks a receipt, or a standing ask to show her something.
        let speaking = hosting && session.status.lineItem != nil
        return QuietReceiptLine(status: session.status, tokens: tokens)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(tokens.surface.opacity(speaking ? 1 : 0))
            .animation(.easeInOut(duration: 0.18), value: speaking)
            .opacity(hosting ? 1 : 0)
            .accessibilityHidden(!hosting)
            .allowsHitTesting(speaking)
            .padding(.trailing, 18)
            .padding(.bottom, 8)
    }

    // MARK: - The sidebar's note box (18d batch 1 — her U-10)

    /// What the box should show, derived from facts the modes already hold
    /// (`BookNoteBox`, pure). nil ⇒ nothing to show: Read, or an UNFOCUSED
    /// pane — a split's second book must not speak for the one column.
    private var noteBoxReport: NoteBoxReport? {
        guard paneFocused, BookNoteBox.shows(mode: structure.mode) else { return nil }
        let selected = BookNoteBox.selectedPost(
            mode: structure.mode,
            focusedPostID: model.focusedPostID,
            spreadPostIDs: model.spreadEntries.map(\.postID),
            indexPostID: model.indexSelectedPostID,
            listPostID: model.listSelectedPostID)
        let live = BookNoteBox.livePost(
            mode: structure.mode,
            liveFocusedPostID: model.liveFocusedPostID,
            indexLivePostID: model.indexLivePostID)
        return NoteBoxReport(
            readingID: readingID, selected: selected, live: live,
            identity: identity(of: live ?? selected))
    }

    /// The note's identity as THIS book knows it — its title, the chapter it
    /// sits under, and its place in the reading order. `sectionPath` already
    /// carries the chapter's NAME where chapters govern (and the tag path
    /// where they do not), so this walks the entries once and asks the
    /// grouping brain nothing.
    ///
    /// `entries` is the book's WINDOW (`BookViewModel.entryWindow`), so the
    /// total is a floor past it and the line says so (`totalIsAtLeast` — the
    /// round-end Fable pass, NIT-3). The nil branch is a GUARD, not a reachable
    /// state: every door that can make a note this box's subject (the
    /// navigator, Outline's rows, the Index column, the spread) builds its rows
    /// from this same windowed list, so a note past the window cannot be
    /// clicked and cannot arrive here.
    private func identity(of postID: String?) -> NoteBoxIdentity? {
        guard let postID,
              let i = model.entries.firstIndex(where: { $0.postID == postID })
        else { return nil }
        let entry = model.entries[i]
        // 13i-d U3 (the walk's W-3): under the in-book FILTER the entries are
        // the filtered few, so "1 of 2 in this book" would be false — the
        // position is UNKNOWN there (index 0, which the box omits).
        return NoteBoxIdentity(
            postID: postID, title: entry.displayTitle, chapter: entry.sectionPath,
            index: BookNoteBox.position(i + 1, filtered: model.viewFilter != nil),
            total: model.entries.count, totalIsAtLeast: model.truncated)
    }

    private func publishNoteBox() {
        let report = noteBoxReport
        onNoteBox?(
            readingID, report,
            report.map { report in
                NoteBoxDoor(
                    editHere: { editHere(report) },
                    removeFromBook: removeDoor(report),
                    openInWrite: openDoor(report),
                    openTakes: takesDoor(report))
            })
    }

    /// **VX-304 — the Index-live box's "Takes"**: the LIVE block's takes, in
    /// place, over the book — asked through the book's one takes slot, which
    /// the Index takes (releasing its live pane and writing her typing first;
    /// P-U1b-4). Index only: Outline and the spread's live box carries the
    /// editor's bar, whose own Takes door is the one (no second door). The
    /// live block is read at the PRESS (it moves inside one note).
    private func takesDoor(_ report: NoteBoxReport) -> (() -> Void)? {
        guard structure.mode == .index, let live = report.live else { return nil }
        let model = model
        return {
            guard model.indexLivePostID == live, let block = model.indexLiveBlockID else { return }
            model.requestIndexTakes(LandingTarget(postID: live, blockID: block))
        }
    }

    /// **VX-304 — the box's "open ↗"**: the book's ONE open door
    /// (`openInWrite`) for the box's note, in every book mode — so the door
    /// she could not see by a long note's title stands in the box. It reads
    /// her place at the PRESS (live: her caret's block and offset; selected:
    /// none — the plain open's place, in Write). A book with no landing road
    /// (a hostless pin) hands none: a door that can never act is not drawn
    /// (P-2).
    private func openDoor(_ report: NoteBoxReport) -> (() -> Void)? {
        guard onOpenSearchHit != nil, let postID = report.live ?? report.selected else {
            return nil
        }
        return { openInWrite(postID) }
    }

    /// 13i-c U4 (§20) — the note box's book context: the remove/release door
    /// for the box's note, in the book's word. A gathering has no membership
    /// to remove, so no door (P-2: a door that can never act isn't rendered).
    private func removeDoor(_ report: NoteBoxReport) -> NoteBoxRemoveDoor? {
        guard let book = structure.reading, book.kind == .book,
              let postID = report.selected ?? report.live
        else { return nil }
        let session = session
        return NoteBoxRemoveDoor(verb: RemoveFromBookCopy.verb(owned: book.owned)) {
            Task {
                await RemoveFromBookDoor.remove(session: session, postID: postID, book: book)
            }
        }
    }

    /// **18o U4 (R-18k-6) — the same fact, to the book's leaving road.** The
    /// box's state IS the book's answer to "which note is she in" (`.live` —
    /// her caret's note; `.selected` — the note the book points at; `.empty`
    /// — none: clicked out, Read, an unfocused pane), so moving into another
    /// note reads exactly what the box shows; `BookNoteTrail` holds the rule.
    /// Not folded into `publishNoteBox`: the box is a face, this is a
    /// lifecycle signal, and a clear on the box's side must never read as
    /// her leaving a note.
    private func reportNotePlace() {
        model.notePlaceChanged(noteBoxReport?.state ?? .empty)
    }

    /// **The box's one act**, and it is mode-shaped because "live" is:
    ///
    /// - Outline and the spread mount the ONE full-document editor through
    ///   the book's own focus authority, so the door focuses the note — and
    ///   parks a bare `WriteIntent` at the block she was last in, which is
    ///   the shipped road every "open in Write at this block" door already
    ///   takes (a bare focus lands at the note's FIRST block by design).
    /// - Index upgrades ONE BLOCK to a live pane instead, and its own
    ///   landing door is the book's `requestLanding` — the same
    ///   `LandingTarget` the Read click travels on (row 38).
    private func editHere(_ report: NoteBoxReport) {
        guard let postID = report.selected ?? report.live else { return }
        let remembered = session.commandRouter.currentBlock(for: postID)
        switch structure.mode {
        case .index:
            model.requestLanding(
                LandingTarget(postID: postID, blockID: remembered?.blockID))
        case .outline, .spread:
            if let blockID = remembered?.blockID {
                session.commandRouter.pendingWriteIntent = WriteIntent(
                    postID: postID, blockID: blockID,
                    offsetInBlock: remembered?.utf16Offset ?? 0)
            }
            model.focus(postID)
            model.requestReveal(postID)
        case .list:
            // VX-1084 (PROVISIONAL P-1036-B3-5): List mounts no editor, so
            // "edit here" turns the book to the Outline and makes the note
            // live there at her remembered block — the mint's own choreography
            // out of a mode with no editor (P-2's fire-and-DO; ledger row 15).
            if let blockID = remembered?.blockID {
                session.commandRouter.pendingWriteIntent = WriteIntent(
                    postID: postID, blockID: blockID,
                    offsetInBlock: remembered?.utf16Offset ?? 0)
            }
            structure.mode = .outline
            model.focus(postID)
            model.requestReveal(postID)
        case .read:
            break
        }
    }

    /// **VX-303 — THE BOOK'S ONE OPEN DOOR.** All five "open" buttons call
    /// this with their note: Outline's expanded header and its collapsed
    /// card's body and "open ↗" (`OutlinePostRow`), Index's "Open in the full
    /// editor" (`BookIndexView`), the spread page's "open ↗" (`SpreadPage`).
    ///
    /// Her ruling (2026-10-13): *"it can land in Write at the block - more
    /// consistent and useful than the note's last used mode."* So the door
    /// rides the shell's block-landing road (13o U3's search-hit road; `jump`
    /// forces Write) with HER PLACE in the note — `BookOpenDoor` holds the
    /// rule. Before, every door posted `.variorumOpenPost` with the note's id
    /// alone: a plain note-open, which R-18l-1 lands at the note's START in
    /// its remembered mode — a deep link that dropped its target.
    ///
    /// **Her typing lands first** when a place rides the door: the landing's
    /// offset is measured in the editor's buffer, and `jump` measures the
    /// block's start in the STORE, so the note's pending autosave is flushed
    /// before the road is taken (the doors' flush-first precedent —
    /// `divergePostForReading`'s doors, the MCP door's pre-act flush). A
    /// write ALREADY in flight when the door is pressed (the coordinator's
    /// debounce took the batch) lands before the flush returns too — the
    /// ladder's R1-3, CLOSED by VX-402 in the shared helper
    /// (`AutosaveCoordinator.flushNow`) — so `jump` never measures the
    /// pre-write store. Nothing
    /// live ⇒ no place ⇒ the same road with no block: the plain open's place,
    /// in WRITE all the same (R-U1a-2 — every door names the mode).
    ///
    /// No road (a host without the shell — a pin over the book alone) does
    /// nothing, the search passage's own rule beside it; the old broadcast is
    /// app-wide, and a door in a hostless book must not navigate somebody
    /// else's window.
    private func openInWrite(_ postID: String) {
        guard let road = onOpenSearchHit else { return }
        // R-U1a-2 (the orchestrator's ruling on her words): EVERY door lands
        // in Write — a door with no place included, whose note then arrives
        // with the plain open's place (R-18l-1), shown in Write.
        guard let place = openPlace(of: postID) else {
            road(BookOpenDoor.Landing(postID: postID, mode: .write))
            return
        }
        let session = session
        Task {
            await session.flushExistingAutosave(forPost: postID)
            road(BookOpenDoor.Landing(
                postID: postID, blockID: place.blockID, offsetInBlock: place.offsetInBlock,
                mode: .write))
        }
    }

    /// Her place in `postID` right now, assembled for `BookOpenDoor` from the
    /// book's own reports and the editor under the caret — read only when it
    /// is THIS note's (`EditorRouter.editing`, never `active`'s shadow: the
    /// 18d ladder's MINOR-1). `caretIdentity` is the editor's existing
    /// read-only answer (block + UTF-16 offset; nil in the open tail).
    private func openPlace(of postID: String) -> BookOpenDoor.Place? {
        let editor = session.editorRouter.editing
        let editorCaret: BookOpenDoor.Place? = editor?.postID == postID
            ? editor?.caretIdentity().map {
                BookOpenDoor.Place(blockID: $0.blockID, offsetInBlock: $0.offset)
            }
            : nil
        let indexCaret = model.indexCaret
        return BookOpenDoor.place(
            of: postID, mode: structure.mode,
            live: BookOpenDoor.Live(
                editorPostID: model.liveFocusedPostID, editorCaret: editorCaret,
                indexPostID: model.indexLivePostID, indexBlockID: model.indexLiveBlockID,
                indexCaret: indexCaret?.postID == postID ? indexCaret?.place : nil))
    }

    /// 13f W20(a) — the ascent, adopted. The shell's one-shot request becomes
    /// this book's landing (W21's slot), so "open the book at this post"
    /// needs no second mechanism: it is the same reveal a mode switch parks,
    /// consumed by whichever surface the book opens in.
    private func takeAscentRequest() {
        guard let revealPostID else { return }
        // VX-292 U2 (A-292-1): the tour's ascent turns a book that arrived in
        // another mode (a finished book opens in Read — R2) to its Outline
        // FIRST, so the reveal below is parked for the Outline it names (the
        // chapter landing's `takeChapterRequest` order). A book whose first
        // row has not landed yet — the usual case, the ascent arrives in the
        // pass the book mounts — has not seeded its mode, and the seed would
        // overrule a plain switch a beat later; it is NAMED instead (the
        // seed's own guard). Once seeded, the tabs' own road. Neither road
        // refuses: every book has an Outline.
        if revealInOutline {
            if structure.reading == nil {
                structure.nameModeBeforeTheSeed(.outline)
            } else {
                switchMode(to: .outline)
            }
        }
        model.requestReveal(revealPostID)
        onRevealConsumed?()
    }

    /// 13n-b U4 — the chapter landing, adopted: Outline (her navigator's
    /// chapter row's own surface) and its one chapter-landing door.
    private func takeChapterRequest() {
        guard let revealSectionID else { return }
        landChapter(revealSectionID)
        onRevealSectionConsumed?()
    }

    /// **The book's chapter landing** — Outline (her navigator's chapter
    /// row's own surface) and its one chapter-landing door. The shell's
    /// request takes it (above), and since VX-1074 (D-1082-S1) so does a
    /// chapter row in this book's own search answer.
    private func landChapter(_ sectionID: String) {
        switchMode(to: .outline)
        model.requestChapterReveal(sectionID)
    }

    // MARK: - VX-553 — the book foot's doors, one per case

    /// One of a BOOK's navigator-foot doors (the order is `BookFootDoors`').
    @ViewBuilder
    private func footDoor(_ door: BookFootDoor) -> some View {
        switch door {
        case .newChapter:
            Button(tokens.chromeLabel("+ new chapter")) {
                chapterNameField = ""
                newChapterPresented = true
            }
            .buttonStyle(.borderless)
            .font(tokens.small)
            .foregroundStyle(tokens.accent)
        case .newEntry:
            // Round 3, MINOR: no entry door on a FINISHED book (additive —
            // the model's in-closure gate covers the concurrent-lock race the
            // hidden button can't; `BookFootDoors` drops it when finished).
            Button(tokens.chromeLabel("+ new entry")) {
                mint(.entry, door: generalMintDoor)
            }
            .buttonStyle(.borderless)
            .font(tokens.small)
            .foregroundStyle(tokens.accent)
        case .newNote:
            // Sitting 9 (R62/R75): "it needs to be easy to make a post inside
            // of a book" — the non-journal door.
            Button(tokens.chromeLabel("+ new note")) {
                mint(.note, door: generalMintDoor)
            }
            .buttonStyle(.borderless)
            .font(tokens.small)
            .foregroundStyle(tokens.accent)
            .help("A new note born inside this book — no drag needed")
        case .restoreChapter:
            // Round 2, MINOR: the recovery door lives HERE too — deleting the
            // ONLY chapter leaves no section row to hang the context menu off.
            // VX-553: after the everyday pair, never between it, with the
            // gap that says it is a different kind of door.
            Button(tokens.chromeLabel("restore deleted chapter")) {
                Task { await structure.restoreLastDeletedChapter() }
            }
            .buttonStyle(.borderless)
            .font(tokens.small)
            .foregroundStyle(tokens.muted)
            .padding(.top, BookFootDoors.recoveryGap)
        }
    }

    // MARK: - VX-570 — the book's ONE mint act (the foot's doors and ⌥⌘N)

    /// Which of the foot's three mints a book's OWN door runs — the one rule
    /// ⌥⌘N asks (C-570-1). A GATHERING's foot door is the planner's
    /// (`.newNoteInGathering`); a journal-trait BOOK's is "+ new entry"; any
    /// other book's is "+ new note". Pure, so a pin reads the choice.
    enum FootMint: Equatable, Sendable { case note, entry, gathering }

    nonisolated static func footMint(for reading: Reading) -> FootMint {
        if reading.kind == .gathering { return .gathering }
        return Queries.hasJournalTrait(reading.profile) ? .entry : .note
    }

    /// **The act behind every mint door this book draws** — the navigator
    /// foot's, the Outline flow's, a chapter heading's own "+", and ⌥⌘N's: the
    /// structure model's mint (one transaction; refusals mint no stray and land
    /// on the model's own line, the operations layer's words), born where its
    /// door stands (N-2 — `BookMintPlacement`, over the page as she sees it at
    /// the press), then the note ARRIVES: focused, landed on the page once the
    /// entries hold it, the window widened to hold it (N-1, N-3 —
    /// `BookViewModel.arrive`).
    ///
    /// **VX-1039 — every door lands its note; no door can ask it not to.** The
    /// navigator foot's three doors passed `reveal: false` (the design record's
    /// §3a): the note was minted and focused, and the page never went to it —
    /// her "you can't actually see the new note ready to be edited". The
    /// switch is gone (pinned at the source: `BookMintDoorsLandSourceTests`).
    private func mint(_ kind: FootMint, door: BookMintPlacement.Door, lane: Int? = nil) {
        // Read at the press — the page as she sees it — never after the write.
        let placement = mintPlacement(door)
        // VX-1037 (L-7): a lane's own "+" names its lane; the general doors on
        // a laned gathering mint into the lane of the note she is on (none —
        // or an unfiled note — the shipped mint).
        let gatheringLane = lane ?? generalMintLane(door)
        // VX-1036 P7 (ledger row 15 — P-1036-B1-2's alternative, ruled in): a
        // door pressed in READ turns the book to the Outline at the press, so
        // the note arrives LIVE with the caret in it (N-1's letter; P-2's
        // fire-and-DO choreography) — Read itself stays read-only. The
        // navigator note door's own road (no carry: the arrival IS the
        // landing, and a carried reveal landing after it would let it go).
        if BookReadMint.turnsToOutline(structure.mode) {
            arrivals.setReviewOpen(false)
            structure.mode = .outline
        }
        Task {
            let id: String?
            switch kind {
            case .note: id = await structure.newPost(placedAt: placement)
            case .entry: id = await structure.newEntry(placedAt: placement)
            // A gathering has no hand order and no chapters: the place is
            // the order's (its planner mints the note; N-2's stamp-order arm).
            case .gathering: id = await structure.newPostInGathering(inLane: gatheringLane)
            }
            guard let id else { return }
            await model.arrive(at: id)
        }
    }

    /// N-2 — where the door's note is born, by the pure rule, over the notes
    /// the page shows (each one's chapter and pin, in the order drawn) and
    /// whether that order IS the hand order (no stamp order stored, no look).
    private func mintPlacement(_ door: BookMintPlacement.Door) -> BookMintPlacement.Placement {
        let field = model.viewOrder?.field ?? structure.reading?.sortField ?? .manual
        return BookMintPlacement.placement(
            for: door,
            shown: model.entries.map {
                BookMintPlacement.Shown(postID: $0.postID, sectionID: $0.sectionID, pinned: $0.pinned)
            },
            manualOrder: field == .manual)
    }

    /// **VX-1037 (L-7) — the lane a general door mints into** on a laned
    /// gathering: the lane of the note she is on (`noteSheIsOn`'s one rule), as
    /// the assembly filed it; nil — no lanes, no note, an unfiled note — the
    /// shipped mint ("with none, as today").
    private func generalMintLane(_ door: BookMintPlacement.Door) -> Int? {
        guard structure.lanesActive, case .general(let onNote) = door else { return nil }
        return BookLanes.mintLane(onNote: onNote, entries: model.entries)
    }

    /// The general doors' face (ladder round 1, O-F2): the face of the lane
    /// their press mints into, else the gathering's — never the lane-less face
    /// over a press that acts through a lane (P-2's false offer).
    private var generalMintFace: GatheringMintFace? {
        BookLanes.generalMintFace(
            lane: generalMintLane(generalMintDoor), laneMints: structure.laneMints,
            gathering: structure.gatheringMint)
    }

    /// N-2's general doors (the navigator foot, the page foot, ⌥⌘N): beside
    /// the note she is on — this mode's live or selected note, else the note
    /// the navigator marks as viewed (`BookNoteBox.mintNeighbour`, PROVISIONAL).
    private var generalMintDoor: BookMintPlacement.Door {
        .general(onNote: noteSheIsOn)
    }

    /// **The note she is on** — P-1036-B1-1's one rule (this mode's live note,
    /// else its selected note, else the navigator's viewed note), read by the
    /// general mint doors and by the tagging act's request (VX-1038's T-4).
    private var noteSheIsOn: String? {
        let mode = structure.mode
        return BookNoteBox.mintNeighbour(
            live: BookNoteBox.livePost(
                mode: mode, liveFocusedPostID: model.liveFocusedPostID,
                indexLivePostID: model.indexLivePostID),
            selected: BookNoteBox.selectedPost(
                mode: mode, focusedPostID: model.focusedPostID,
                spreadPostIDs: model.spreadEntries.map(\.postID),
                indexPostID: model.indexSelectedPostID,
                listPostID: model.listSelectedPostID),
            viewed: model.navigatorViewedPair(
                mode: mode, readForm: structure.readForm,
                chapterOf: { structure.chapterID(of: $0) }).postID)
    }

    /// ⌥⌘N's request, taken ONCE: the book's own foot act. The shell hands it
    /// only to a book the focused pane already shows; one that lands before
    /// the book's first observation (no row to choose the act by yet) waits,
    /// and the row's arrival re-asks.
    private func takeMintRequest() {
        guard mintRequest != nil, let reading = structure.reading else { return }
        onMintRequestConsumed?()
        mint(Self.footMint(for: reading), door: generalMintDoor)
    }

    /// ⌥⌘N's and the tagging act's requests, each taken once (each guards
    /// on its own token) — or as soon as the book's row has arrived.
    private func takeShellRequests() {
        takeMintRequest()
        takeTagRequest()
    }

    /// **VX-1038 (T-4 — ruled at her 2026-11-25 check-in: "Keep ⌘⇧I") — the tagging act in a
    /// book**, taken ONCE: the card "+" field opens on the note she is on.
    /// P-2's fire-and-DO: the field lives on the Outline's cards, so another
    /// mode turns to the Outline first (the tabs' own road, carrying her
    /// place); a book hiding its tags shows them — all tags — so the field has
    /// its "+" (P-1036-B2-P5b). No note to stand on: the registry's honest
    /// refusal, said.
    private func takeTagRequest() {
        guard tagRequest != nil, structure.reading != nil else { return }
        onTagRequestConsumed?()
        guard let postID = noteSheIsOn else {
            session.status.refuse(BookTagChordCopy.noNote)
            return
        }
        let action = BookTagChord.act(mode: structure.mode, position: cardTags.position)
        if action.switchesToOutline { switchMode(to: .outline) }
        if let shown = action.showsTags { cardTags.setPosition(shown) }
        cardTags.openField(on: postID, session: session, wingID: structure.reading?.wingId ?? "")
    }

    // MARK: - W21 — the mode click-over CARRIES your place

    /// Her round-8 condition, answered YES: *"if you click over does it move
    /// where you are?"* The DEPARTING mode is the one that knows where she
    /// is, so the place is captured before the mode changes and parked as a
    /// landing the arriving surface consumes (`BookAnchor` holds the rule;
    /// `BookViewModel` holds the slot; each surface performs its own
    /// landing, because "reveal" means something different on a scroll, a
    /// spread and a page domain).
    private func switchMode(to newMode: BookStructureModel.ViewMode) {
        // VX-821: a mode tab is a road back to the book — the review area
        // steps aside, the CURRENT mode's tab included (it returns to it).
        arrivals.setReviewOpen(false)
        guard newMode != structure.mode else { return }
        // VX-304: the click-over carries her BLOCK out of Outline too (Index
        // arrives with it live — `BookAnchor.landing`); VX-630: and out of
        // Index (Outline arrives with it live — the carry's `to:`).
        let live = liveCaretBlock()
        model.carryPlace(
            from: structure.mode, to: newMode, readForm: structure.readForm,
            livePostID: live?.postID, liveBlockID: live?.blockID)
        structure.mode = newMode
    }

    /// **VX-304 — the book's live note and the block her caret stands in**,
    /// read at the switch from the editor under the caret, only when it is
    /// the book's live note (`EditorRouter.editing`, never `active`'s shadow
    /// — `openPlace`'s rule; `caretIdentity` is the editor's existing
    /// read-only answer, nil in the open tail). The model holds no editor, so
    /// the view hands it the fact.
    ///
    /// **VX-630 — leaving INDEX**, the fact is its one live pane's: the note
    /// and block the pane holds, as the Index reports them to the book
    /// (`noteIndexLive` / `noteIndexLiveBlock` — still current at the switch,
    /// which runs before the Index disappears). Index mounts no full-document
    /// editor, so the editor road above has nothing to say there.
    private func liveCaretBlock() -> (postID: String, blockID: String)? {
        if structure.mode == .index {
            guard let post = model.indexLivePostID, let block = model.indexLiveBlockID
            else { return nil }
            return (post, block)
        }
        guard let live = model.liveFocusedPostID,
              let editor = session.editorRouter.editing, editor.postID == live,
              let block = editor.caretIdentity()?.blockID
        else { return nil }
        return (live, block)
    }

    /// Read's two faces are a mode switch by any other name — the same
    /// carry, so Scroll ↔ Pages keeps her place too.
    private func switchReadForm(to newForm: BookStructureModel.ReadForm) {
        guard newForm != structure.readForm else { return }
        model.carryPlace(from: structure.mode, readForm: structure.readForm)
        structure.readForm = newForm
    }

    // MARK: - The order control (13c 2D — A31)

    /// *"see a book either by its saved custom order or by an attribute
    /// like time to freely change the order of it - should be more like
    /// lenses where the order can be saved."*
    ///
    /// The lens grammar, exactly: picking an attribute is a way of LOOKING
    /// (view-local, writes nothing, every other reader still sees the
    /// book's own order); "Save as this book's order" is the adopt door
    /// (`setReadingSort`). A FINISHED book browses freely and cannot save —
    /// its order is part of what "done" froze, and the op refuses anyway.
    ///
    /// **VX-887:** the dial is `BookOrderDial` (its face, its menu, its help —
    /// one home beside the mode row that lays it out), and its face names the
    /// order alone ("Manual order ▾" — the doubled "order" gone). The acts
    /// are the book view's, unchanged: a pick sets the view order, the adopt
    /// door saves it and drops the override.
    ///
    /// **VX-1040 (D-1, her R-1036-33 — "the order dial as drawn"):** what a
    /// pick MEANS is the book's (`BookOrderDial.Grammar.of` over the pure
    /// `BookOrderPick`): on a gathering and on a book whose order is not
    /// manual a pick IS the book's order at once (`setReadingSort` — the
    /// wire's `set_book_order` road, unchanged); on a hand-ordered book it
    /// stays a look with Save and Back in plain sight (`lookDoors`); a
    /// finished book looks and cannot save, as before. Every landed save
    /// speaks the receipt kind; a refusal is the structure model's line.
    private var orderControl: some View {
        let reading = structure.reading
        let dial = BookOrderDial(
            tokens: tokens,
            stored: BookOrderChoices.storedLabel(for: reading),
            viewOrder: model.viewOrder,
            canSave: reading?.locked != true,
            onLook: { model.viewOrder = $0 },
            onSave: { saveOrder($0) },
            grammar: BookOrderDial.Grammar.of(reading),
            storedOrder: reading.map { Queries.ReadingOrder(field: $0.sortField, direction: $0.sortDir) },
            gathering: reading?.kind == .gathering)
        return dial
            .bookOrderDialProbe(readingID, face: BookOrderDial.face(tokens, order: dial.shownOrder))
    }

    /// The one save every dial road runs (a pick that saves, the Save row,
    /// the masthead's "save as this book's order").
    private func saveOrder(_ order: Queries.ReadingOrder) {
        let name = bookName
        let gathering = structure.reading?.kind == .gathering
        Task {
            guard await structure.saveOrder(order) else { return }
            // Saved IS the book's order now — drop the override so the menu
            // stops claiming a separate way of looking (and every other
            // reader agrees).
            model.viewOrder = nil
            session.status.receipt(BookOrderChoices.savedReceipt(
                bookName: name, order: order, gathering: gathering))
        }
    }

    /// **VX-1040 — the hand-ordered book's look, its two doors in plain
    /// sight** under the mode row (mockup frame 9b), only while a look is on
    /// and the book can save.
    @ViewBuilder private var lookDoors: some View {
        if BookOrderDial.Grammar.of(structure.reading) == .handOrdered, let look = model.viewOrder {
            BookOrderLookDoors(
                tokens: tokens,
                onSave: { saveOrder(look) },
                onBack: { model.viewOrder = nil })
        }
    }

    // MARK: - Outline's landing (the Act 10 correction round, rows 9/12/14/44/47 — and row 53)
    //
    // The one programmatic-scroll mechanism Outline has. What it replaces:
    // a view-private `scrollTarget` beside W21's model slot (two landing
    // doors), and `withAnimation { proxy.scrollTo(…) }` toward targets in a
    // LazyVStack. The animated form was the traced class behind her
    // "scrolling went absolutely berserk … landed me at the end of the
    // note" and the triage walk's livelock: an animation travels toward an
    // ESTIMATED offset (unrealized lazy rows, and a focused inline editor
    // whose row is 20,000 pt tall after its projection fills), rows
    // realize under the travel, the target moves, and the animation either
    // stops short (reproduced twice, deterministically, on the Sherlock
    // book — a chapter click landed mid-story at the same paragraph) or
    // retargets forever (the walk's 190 s sample: every hot frame lazy
    // placement). The fix shape: NO animation, and a convergence on the
    // TARGET'S MEASURED FRAME — land, read back where the anchor actually
    // sits, and hop again while it is not at the top.
    //
    // Row 53 (the orchestrator's walk): the first cut of that convergence
    // hopped at most FOUR times, each hop fired on the very next run-loop
    // turn after a report. With two or more expanded stories in play that
    // is not enough, twice over: (1) the rows around the target are still
    // LOADING while the hops run — an expanded read-cheap story or a live
    // editor realizes at 40/24 pt and grows to ~8,500 pt a beat later
    // (its DB read, then its projection fill) — so the anchor oscillates
    // (traced: 8517 → 470 → −80 → 269 → 200 pt, budget spent, then it
    // drifted to 361) and the page ends inside the WRONG story; (2) a hop
    // issued in the same burst as the report it answers scrolls against a
    // lazy layout whose estimates have not yet absorbed the sizes that
    // just changed, so four immediate hops can land at the same wrong
    // offset four times (traced: 399 → 419 → 416 → 417 → 414 pt). The
    // convergence is therefore STABILITY-driven, never count-driven: every
    // anchor report re-arms a short quiet interval; when the interval
    // passes with the anchor AT the top, the landing is done; when it
    // passes with the anchor away from the top (or with no report at all —
    // the target may have been de-realized by a shift), the landing hops
    // ONCE, against a layout that has had the interval to settle, and
    // waits again. Two fences bound it — a generous hop cap and a time
    // budget (the watchdog) — so a target that will not settle stops
    // moving the page rather than chasing it for the rest of the session.
    // When the click also EXPANDS the target (a collapsed story opened
    // from the navigator), the same loop lands it after its expansion has
    // laid out: the target's own growth is downward and leaves its top
    // where it is, and any neighbour's growth is one more report.

    /// The Outline's own page bookkeeping — NOT render state. Nothing in the
    /// body reads it, so it lives in a reference box that `@State` merely
    /// holds: its mutations never invalidate the view. (The second cut of the
    /// row-53 fix wrote a `@State` slot on every content report; every
    /// such write re-laid the lazy column out, every relayout re-estimated
    /// the unrealized rows and moved the content height, which was one
    /// more report — a loop of the landing's own making, at ~7 Hz.)
    ///
    /// **13u2b UNIT 2:** the LANDING's own bookkeeping left this box for the
    /// one authority (`LandingAuthority`, `Surface/`) — the pending anchor,
    /// the hops, the quiet interval's timer and the seed of where every row
    /// last said it was. What stays here is what belongs to this PAGE rather
    /// than to any landing: which row is at the top (the width change's
    /// anchor) and, in DEBUG, the per-landing height log.
    @MainActor private final class OutlineLandingBox {
        /// **13u2b UNIT 1: the row at the top of the page right now** — the
        /// one thing about the current scroll offset worth keeping across a
        /// WIDTH change, which changes every row's height and so makes the
        /// offset itself meaningless (the trace watched a width change
        /// relocate a settled page mid-story).
        ///
        /// Kept by the reports the rows already send, in two lines: a report
        /// for the row we are holding updates it; any other row closer to the
        /// top takes it; a holder that has scrolled off the top lets go, so
        /// the next row below can take it (without that last clause the
        /// holder's own receding top would out-rank every candidate forever).
        var topRow: (id: String, top: CGFloat)?
        /// **VX-562 — the page the viewed pair is read off**
        /// (`BookOutlineViewed.Page`): where every row last said its top was
        /// and how tall it is (written per report in O(1) from
        /// `outlineAnchorMoved`; every row of the column reports — none
        /// de-realizes, a far row is a placeholder at a known height — so the
        /// maps are the column's own geometry, and a row the column no longer
        /// has is never read: the rule walks the CURRENT rows), the page's
        /// height (its own frame — the foot of R-562-A's on-screen test, `0`
        /// until the first geometry pass), and where it stands in its scroll
        /// (offset and travel — R-562-D's end clamp and R-562-C's
        /// release; the scroll-geometry observer). Read once per run-loop
        /// turn. The rows and the scroll position are emptied when the
        /// Outline leaves, so a return never reads the old page.
        var page = BookOutlineViewed.Page()
        /// **VX-624 — has the scroll's own geometry reported in this
        /// appearance?** `page.scroll` reads zeros until the observer's first
        /// pass and after the Outline leaves (`forgetViewedPair`), and a
        /// landing's REACH must never read those zeros as "the page can move
        /// no further" — so it is unknown (`nil`, the pre-VX-624 decision)
        /// until a report has landed.
        var scrollReported = false
        /// **VX-680 — the pending landing's HOME is a block inside the live
        /// editor** (an Index → Outline click-over carried her block —
        /// `BookViewModel.takeOutlineBlockLanding`): the landing's anchor (the
        /// note's row), the note and the block. While set, the row's reports
        /// carry the block's minimal-reveal residual once the editor has laid
        /// the block out (`OutlineBlockSighting`), and a correction reveals it.
        /// Set only by `landOutline`; cleared when its landing ends (any way)
        /// and when the Outline leaves.
        var blockHome: (anchor: String, postID: String, blockID: String)?
        /// **VX-1102 — the pending landing's HOME may be a row's own place on
        /// the page** (`OutlinePlaceKeeping`'s `keep`: a switch move that keeps
        /// the row she was reading where it stood) — the ONE keep home both
        /// book pages share since the VX-1101 ladder's R1-3
        /// (`BookPageKeepHome`, `BookPageScroll.swift`): its home, its seed,
        /// its report-as-distance, its act, its finish and its supersede, and
        /// the page probe its act reaches the page's scroll view through.
        /// Begun by every `landOutline`; let go when its landing ends (any
        /// way), when another landing supersedes it, and when the Outline
        /// leaves.
        let keep: BookPageKeepHome = {
            let keep = BookPageKeepHome()
            #if DEBUG
            // VX-1126: the keep home's reports and moves into this page's own
            // story, beside the landing's lines.
            keep.note = { BookOutlineGeometry.trace.append($0) }
            #endif
            return keep
        }()
        /// **VX-562 — the follower's ADOPT / RELEASE state** (R-562-A,
        /// R-562-C; ladder round 1 finding 6): the one value that decides,
        /// fed by the acts below — a landing's start (`adoptLandingTarget`),
        /// an axis change (`releaseStandingAdoption`), her scroll phase
        /// (`outlineUserScrolled`), the Outline leaving (`forgetViewedPair`)
        /// — and asked once per turn (`deriveViewedPair`).
        var follower = BookOutlineFollower()
        /// One derivation per run-loop turn: set when a turn's derivation is
        /// queued, cleared when it runs.
        var viewedTurnQueued = false
        #if DEBUG
        /// Realized row heights, for the trace's "who grew" line.
        var rowHeights: [String: CGFloat] = [:]
        #endif
    }
    @State private var landingBox = OutlineLandingBox()

    /// **VX-562 — the viewed pair's derivation, at most once per run-loop
    /// turn.** A scroll reports every row every frame, so the report path
    /// stays O(1) (a dictionary write and this flag) and the O(rows) scan
    /// runs once per turn, after the turn's reports have all landed.
    ///
    /// Static, over the four references it needs and nothing else: the queued
    /// hop and the landing's `onFinish` hold these, never a copy of the view —
    /// a closure the landing keeps that captured the view would hold the
    /// view's own state boxes (and so the landing itself) in a cycle.
    fileprivate func queueViewedPair() {
        Self.queueViewedPair(
            box: landingBox, landing: landing, model: model, structure: structure)
    }

    private static func queueViewedPair(
        box: OutlineLandingBox, landing: LandingAuthority,
        model: BookViewModel, structure: BookStructureModel
    ) {
        guard !box.viewedTurnQueued else { return }
        box.viewedTurnQueued = true
        DispatchQueue.main.async {
            box.viewedTurnQueued = false
            deriveViewedPair(box: box, landing: landing, model: model, structure: structure)
        }
    }

    /// **What the page is showing, published as a CHANGE** (the slot's own
    /// equality gate). Two conditions hold it still:
    /// - **the Outline only** — a report racing a mode switch never speaks
    ///   for another mode's page;
    /// - **FROZEN while a landing travels** (`landing.isPending`): a
    ///   programmatic travel — a navigator click, a chapter landing, a width
    ///   change's re-land — moves the column through rows she never chose to
    ///   look at while it settles, and the highlight must not flicker through
    ///   them. Since R-562-A what the freeze holds is the landing's TARGET,
    ///   adopted and published at the click (`adoptLandingTarget`), never
    ///   the page she left. The landing's END asks again (`landOutline`
    ///   wires `onFinish` here), and her own scroll ends a landing at once
    ///   (`userTookOver`), which unfreezes it.
    ///
    /// Unfrozen, it is the follower's look (`BookOutlineFollower.look`): an
    /// adopted target STANDS while its row is on the page and the page has
    /// not scrolled from where its landing left it (R-562-A — wherever on
    /// the page: a row in the book's last screenful never reaches the top,
    /// finding F-1; R-562-C — more than 8 pt of scroll lets it go), and
    /// otherwise THE RULE names what the page shows where the page stands
    /// (the top edge, and the last note at the bottom — R-562-D), the
    /// adoption dropped by the same look.
    private static func deriveViewedPair(
        box: OutlineLandingBox, landing: LandingAuthority,
        model: BookViewModel, structure: BookStructureModel
    ) {
        // The freeze is the follower's (`look` answers nil while a landing
        // travels); asked here first only so a frozen turn skips the O(rows)
        // row list.
        guard structure.mode == .outline, !landing.isPending else { return }
        let rows = outlineRows(structure: structure, entries: model.entries)
        guard let pair = box.follower.look(
            rows: rows, page: box.page, landingPending: landing.isPending)
        else { return }
        model.noteOutlineViewed(pair)
    }

    /// **R-562-A — a landing's START: the follower adopts its target**, and
    /// the slot says the target at once — the highlight and the pinned line
    /// move at the click, exactly as the old focus mark did, and the freeze
    /// then holds it through the travel. Every landing re-adopts (a new
    /// landing is one of the ruling's releases: it replaces the old target)
    /// — except a re-stand's KEEP landing, which has no target (the VX-1101
    /// ladder's R1-1: `landOutline` skips this for `keepingTop`);
    /// a target the column has no row for adopts nothing, and the freeze
    /// holds the page as it was until the landing's end asks the rule.
    /// Static, over the three references it needs (the `deriveViewedPair`
    /// shape). Writes the slot and the box — never focus, the caret seeds,
    /// `pendingReveal` or the landing's aim.
    private static func adoptLandingTarget(
        _ anchorID: String, box: OutlineLandingBox,
        model: BookViewModel, structure: BookStructureModel
    ) {
        let rows = structure.mode == .outline
            ? outlineRows(structure: structure, entries: model.entries) : []
        if let adopted = box.follower.landingStarted(anchor: anchorID, rows: rows) {
            model.noteOutlineViewed(adopted)
        }
    }

    /// **R-562-A — an AXIS change returns the follower to the rule** (the
    /// entries, the chapters, an expansion or a collapse): the adopted target
    /// is let go — but only an adoption whose landing has ENDED. One still
    /// travelling belongs to its landing, whose end asks `follow` against the
    /// column as it then stands; and the navigator's note-row click is itself
    /// an expansion (`BookNavigatorDoor.openTheNote` is `focus` — which
    /// unfolds the note — and `requestReveal` in one act), so an axis that let
    /// go of a travelling adoption would undo the click's own, whichever of
    /// the two changes SwiftUI delivers first (the decision is
    /// `BookOutlineFollower.axisChanged`, table-tested in both orders). The
    /// caller queues the derivation that resumes the rule.
    private func releaseStandingAdoption() {
        landingBox.follower.axisChanged(landingPending: landing.isPending)
    }

    /// The Outline left: its page is gone, so is what it was showing — and
    /// the target it had adopted (R-562-A: leaving the Outline is a release).
    /// The rows and the scroll position go with the page (a return starts at
    /// rest, the edge probe, until its own reports arrive); the page's
    /// height is re-measured by the returning scroll's own first pass.
    private func forgetViewedPair() {
        landingBox.page = BookOutlineViewed.Page(
            scroll: BookOutlineViewed.Scroll(viewport: landingBox.page.scroll.viewport))
        // VX-624: the scroll position went with the page — a landing's reach
        // is unknown again until the returning scroll reports.
        landingBox.scrollReported = false
        // VX-680: the landing died with the page (`landing.end()`, silent),
        // and with it any block it was homing on (VX-1102: or the row's place).
        landingBox.blockHome = nil
        landingBox.keep.forget()
        landingBox.follower.forget()
        model.noteOutlineViewed(.nothingViewed)
    }

    /// **THE ONE LANDING AUTHORITY** (13u2b UNIT 2 — `Surface/LandingAuthority.swift`).
    /// The aim/hold/quiet/hop discipline that grew here at row 53 lives there
    /// now, parameterized; this surface keeps the policy's numbers (below,
    /// unchanged) and hands the authority its one act — an unanimated
    /// `scrollTo` — its manifest facts, and every row's geometry report.
    #if DEBUG
    @State private var landing = LandingAuthority(
        policy: .bookOutline,
        storyboard: LandingStoryboard(
            note: { BookOutlineGeometry.trace.append($0) },
            dump: {
                // A landing's story is only this landing's: print from the
                // last line that ENDS in " LAND". (Measured the hard way on
                // UNIT 1's own walk, when every landing printed the whole
                // session's trace.)
                let start = BookOutlineGeometry.trace
                    .lastIndex(where: { $0.hasSuffix(" LAND") }) ?? 0
                return BookOutlineGeometry.trace[start...].joined(separator: " | ")
            }))
    #else
    @State private var landing = LandingAuthority(policy: .bookOutline)
    #endif

    /// The scroll's named space — anchor frames read in it are visible-
    /// relative, so "at the top" is `minY ≈ 0`.
    static let outlineSpace = "book-outline-scroll"

    /// **The Outline's landing policy** — the row-53 numbers, unchanged by
    /// the hoist and now stated in one place with the reasoning for each
    /// (`LandingPolicy.bookOutline`). The five names below are kept as
    /// aliases because the suites and the flow already speak them: the
    /// address moved, not the behaviour.
    static let landingPolicy = LandingPolicy.bookOutline
    static var landingTolerance: CGFloat { landingPolicy.tolerance }
    static var landingSettleInterval: TimeInterval { landingPolicy.settleInterval }
    static var landingMinimumHold: TimeInterval { landingPolicy.minimumHold }
    static var landingMaxWait: TimeInterval { landingPolicy.maxWait }
    static var landingHopBudget: Int { landingPolicy.correctionBudget }
    static var landingTimeBudget: TimeInterval { landingPolicy.timeBudget }
    /// **13u2b UNIT 1: how far beyond the viewport a SMALL row still draws
    /// real content** (`OutlineRunRow`). Smaller than the expanded rows'
    /// 2,500 because a heading or a card is ~50–100 pt, so this is already
    /// a dozen rows of slack above and below — and the hysteresis triples it
    /// before a row lets go again. Bigger would keep a hundred cards' text,
    /// their drop targets and their context menus alive for nothing (P3).
    static let runRowNearMargin: CGFloat = 1200

    /// Put an Outline anchor at the top of the page (no animation — see the
    /// mark above), and watch it settle. **13u2b UNIT 2: the watching is the
    /// authority's**; what stays here is this surface's own act (the scroll)
    /// and what only this surface knows (its manifest's facts about the
    /// column, and the per-landing height log).
    private func landOutline(
        _ anchorID: String, _ proxy: ScrollViewProxy,
        homingOnBlock block: (postID: String, blockID: String)? = nil,
        keepingTop keptTop: CGFloat? = nil
    ) {
        #if DEBUG
        landingBox.rowHeights = [:]
        #endif
        // VX-680: this landing's home — the carried block's minimal reveal, or
        // (every other landing) the row's top. A new landing supersedes any
        // block an earlier one was homing on.
        landingBox.blockHome = block.map { (anchor: anchorID, postID: $0.postID, blockID: $0.blockID) }
        // VX-1102: or the row's own place on the page (a re-stand's `keep`),
        // seeded with the row's distance from that place NOW — the shared keep
        // home (`BookPageKeepHome.begin`, the VX-1101 ladder's R1-3), which
        // first lets go of a home an earlier landing was still keeping, its
        // row's true top back to the seed table (the flow's supersede; this
        // page used to drop it without).
        landingBox.keep.begin(anchorID, keepingTop: keptTop, tops: landingBox.page.tops, authority: landing)
        // VX-562: the landing's END asks the follower again — once, with the
        // authority already idle (`finish` calls this last): the adopted
        // target stands if it is on the page, else the rule (R-562-A). Weak on
        // the landing: it is the closure's own holder.
        let box = landingBox, model = model, structure = structure, authority = landing
        let session = session
        // VX-96: a landing on ANOTHER row supersedes the travel — the row the
        // reveal was taking her to is no longer where the page is going.
        if let travel = model.travelingTo, BookOutlineRows.Row.noteAnchor(travel) != anchorID {
            model.travelEnded()
        }
        authority.onFinish = { [weak authority] ended, outcome in
            guard let authority else { return }
            // VX-96: the travelling note's landing ended — settled, given up,
            // or handed over to her scroll (the authority's three moments).
            if let travel = model.travelingTo, BookOutlineRows.Row.noteAnchor(travel) == ended {
                model.travelEnded()
            }
            Self.deriveViewedPair(box: box, landing: authority, model: model, structure: structure)
            Self.finishBlockHome(box: box, landing: authority, session: session, ended: ended, outcome: outcome)
            // VX-1102: a keep home's landing ended — the row's true top back
            // to the seed table, and the home goes (the shared keep home).
            box.keep.finish(ended, tops: box.page.tops, authority: authority)
        }
        // R-562-A: the follower adopts the TARGET at the click — before the
        // aim, so the freeze holds the target, never the page she left.
        //
        // The VX-1101 ladder's R1-1 (MAJOR): a KEEP landing has no target she
        // chose — it keeps the row she was reading where it stood, so nothing
        // on the page moves, and the navigator must go on naming what the page
        // SHOWS (SurfaceContracts, "The Outline follows the page"). Adopting its
        // anchor named the row BELOW the one straddling the top edge (the kept
        // row is on screen by construction, so the adoption stood until she
        // scrolled 8 pt). It adopts nothing: the follower stays frozen through
        // the landing and the rule answers at its end — Read ▸ Scroll's keep
        // home's own posture (`ReadingFlowView.relandRow`).
        if keptTop == nil {
            Self.adoptLandingTarget(anchorID, box: box, model: model, structure: structure)
        }
        landing.land(
            anchorID,
            // Built on every landing rather than only in DEBUG since this
            // unit: the SIGNPOST is what they are for, and it ships. It is
            // arithmetic over the rows in hand — ∝ entries, measured at
            // 1.16 ms for the 400-row window cap and ~0.08 ms at Sherlock's
            // 26 — paid once per click.
            facts: LandingFacts(manifest: outlineHeightManifest, anchor: anchorID),
            // VX-624: how far the page can still move, read off the scroll's
            // own last report at every look (`OutlineScrollFacts`: the derived
            // offset from 0 to the REACHABLE travel — VX-562's trace-walk
            // arithmetic). A target in the book's last screenful that the
            // page cannot bring any nearer the top settles there at the hold
            // instead of correcting into an immovable page until the watchdog.
            reach: { [box] in Self.outlineReach(box) }
        ) { [box] id in
            // VX-1102: homing on the row's own place, the act moves the page by
            // the row's distance from it — nothing on the first aim, which runs
            // before the re-stand's layout has reported (the distance is 0), so
            // a page with no reason to move never does (the shared keep home).
            if box.keep.act(id, tops: box.page.tops) { return }
            // VX-680: homing on a block the live editor has laid out that would
            // NOT fit below the row at the page's top, the act is the block's
            // minimal reveal (AppKit's own scroll up the clip chain — the caret
            // road the inline editor already scrolls this page by); until then,
            // while the block fits below the row (the row first — D-2, the same
            // rule the report below asks), and on every other landing, the
            // row's unanimated top.
            if let seen = Self.blockSighting(box, anchor: id, session: session),
               !(box.page.tops[id].map { seen.sighting.homeIsTheRow(rowTop: $0) } ?? false) {
                seen.textView.scrollToVisible(seen.sighting.target)
            } else {
                proxy.scrollTo(id, anchor: .top)
            }
        }
    }

    /// **VX-680 — what the live editor can say about the block this landing
    /// homes on**, or nil (no block home for `anchor`, the note's live editor
    /// not the one under the caret yet, or the block not laid out — the
    /// landing then aims and reports the row exactly as before).
    private static func blockSighting(
        _ box: OutlineLandingBox, anchor: String, session: AppSession
    ) -> (sighting: OutlineBlockSighting, textView: NSTextView)? {
        // The editor under the caret, for THIS note, and an INLINE one (no
        // scroll view of its own — the book's live editor, scrolled by this
        // page; never Write's detail editor of the same note elsewhere).
        guard let home = box.blockHome, home.anchor == anchor,
              let editor = session.editorRouter.editing, editor.postID == home.postID,
              editor.scrollView == nil,
              let textView = editor.textView,
              let sighting = OutlineBlockSighting.read(
                blockID: home.blockID, textView: textView, index: editor.index)
        else { return nil }
        return (sighting, textView)
    }

    /// **VX-680 — the block-homing landing ENDED** (settled, given up or
    /// handed over — never at `end()`, which is the Outline leaving and
    /// clears the home itself). Two duties, then the home goes:
    /// - the authority's seed table gets the ROW's true top back (its reports
    ///   carried the block's residual while it homed — a later landing on the
    ///   row must seed from where the row is, never from that number);
    /// - a landing that ended without her hand (`settled` / `gaveup`) while
    ///   the block is still not wholly on the page — it settled on the row's
    ///   reports before the editor's geometry reached it, or the watchdog
    ///   ended it — reveals the block ONCE now. Her scroll (`handedover`)
    ///   reveals nothing: a landing never fights her hand.
    private static func finishBlockHome(
        box: OutlineLandingBox, landing: LandingAuthority, session: AppSession,
        ended: String, outcome: LandingOutcome
    ) {
        guard let home = box.blockHome, home.anchor == ended else { return }
        defer { box.blockHome = nil }
        if let top = box.page.tops[ended] { landing.noteTop(ended, top) }
        guard outcome != .handedover,
              let seen = blockSighting(box, anchor: ended, session: session),
              abs(seen.sighting.residual) > LandingPolicy.bookOutline.tolerance
        else { return }
        #if DEBUG
        BookOutlineGeometry.trace.append(
            "\(ended) BLOCK-REVEAL at the landing's end (residual \(Int(seen.sighting.residual)))")
        #endif
        seen.textView.scrollToVisible(seen.sighting.target)
    }

    // (VX-1102's keep home — its seed, report-as-distance, act, finish and
    // supersede, and the page probe — is `BookPageKeepHome` in
    // `BookPageScroll.swift`, ONE for this page and Read ▸ Scroll's flow since
    // the VX-1101 ladder's R1-3.)

    /// **VX-1102 — the re-land a re-stand asks for** (`OutlinePlaceKeeping`,
    /// which carries the trace): leave the page, put the row at the top edge
    /// (the shipped act), or keep it where it stood on the page.
    private func relandAfterRestand(_ road: OutlinePlaceKeeping.Road, _ proxy: ScrollViewProxy) {
        let decision = OutlinePlaceKeeping.decide(
            road: road, offset: landingBox.page.scroll.offset, topRow: landingBox.topRow,
            firstNote: firstNoteOnPage(), tolerance: Self.landingTolerance)
        #if DEBUG
        BookOutlineGeometry.trace.append("RESTAND \(road) offset=\(Int(landingBox.page.scroll.offset)) \(decision)")
        #endif
        // The shared keep home's reading of the decision: nothing, the row at
        // the edge, or the row kept where it stood — a page whose scroll view
        // the probe cannot reach keeping the shipped act rather than none.
        guard let asked = landingBox.keep.landing(for: decision) else { return }
        landOutline(asked.anchor, proxy, keepingTop: asked.keptTop)
    }

    /// Where the column's first NOTE row stands (`OutlinePlaceKeeping.FirstNote`)
    /// — read off the page's own reports. ∝ rows, and only on the switch road
    /// (`decide` takes it as an autoclosure — the VX-1101 ladder's R1-7: the
    /// width road asks on every tick of a resize drag and never reads it).
    private func firstNoteOnPage() -> OutlinePlaceKeeping.FirstNote {
        guard let first = Self.outlineRows(structure: structure, entries: model.entries)
            .first(where: { if case .note = $0 { true } else { false } })
        else { return .none }
        return landingBox.page.tops[first.id].map { .at($0) } ?? .unreported
    }

    /// **VX-624 — the Outline page's reach** (`LandingReach`), or nil before
    /// its scroll has reported in this appearance (never the zeros the box
    /// holds until then).
    private static func outlineReach(_ box: OutlineLandingBox) -> LandingReach? {
        guard box.scrollReported else { return nil }
        return LandingReach(offset: box.page.scroll.offset, maxOffset: box.page.scroll.travel)
    }

    /// A realized anchor reported where it sits. Every report feeds the
    /// DEBUG geometry oracle; a report for the PENDING landing records the
    /// top and re-arms the quiet interval — the decision is the interval's,
    /// never the report's (row 53).
    fileprivate func outlineAnchorMoved(
        _ anchorID: String, top: CGFloat, height: CGFloat, _ proxy: ScrollViewProxy
    ) {
        // 13u2b UNIT 1: who is at the top (the width change's anchor). Where
        // EVERY row is — the landing's seed — is the authority's, below.
        if landingBox.topRow?.id == anchorID {
            landingBox.topRow = top >= -Self.landingTolerance ? (anchorID, top) : nil
        } else if top >= -Self.landingTolerance,
                  top < landingBox.topRow?.top ?? .greatestFiniteMagnitude {
            landingBox.topRow = (anchorID, top)
        }
        // VX-562: and where EVERY row is, for the viewed pair — O(1) here; the
        // derivation runs once for the turn's reports (`queueViewedPair`).
        // Its height too (R-562-A: the hold's on-screen test).
        landingBox.page.tops[anchorID] = top
        landingBox.page.heights[anchorID] = height
        queueViewedPair()
        #if DEBUG
        BookOutlineGeometry.recordAnchor(anchorID, top: top, height: height, owner: oracleOwner)
        if landing.isPending {
            let known = landingBox.rowHeights[anchorID]
            if known == nil || abs((known ?? 0) - height) > 0.5 {
                BookOutlineGeometry.trace.append("\(anchorID.prefix(13)) h=\(Int(height))")
            }
            landingBox.rowHeights[anchorID] = height
        }
        if landing.anchor == anchorID {
            BookOutlineGeometry.trace.append("\(anchorID) top=\(top) hops=\(landing.corrections)")
        }
        #endif
        // VX-1102: the PENDING landing homing on the row's own place hears
        // the row's distance from it (0 = home), never its raw top (the shared
        // keep home).
        if landingBox.keep.report(anchorID, top: top, authority: landing) { return }
        // VX-680: the PENDING landing homing on a carried block hears the
        // block's minimal-reveal residual once the live editor has laid it out
        // (the row's own report is the moment anything that moves the block on
        // the page has moved: her page's scroll, the row's top, the editor's
        // height) — unless the block would be wholly on the page with the row
        // at its top: then the home is still the ROW's top, and a row knocked
        // off it (a content collapse that clamps the page) is corrected as
        // every Outline landing's is (the row first — the VX-677 dispositions
        // record, D-2; the act above asks the same rule). Every other report —
        // every other row, every other landing — is the row's top, exactly as
        // before. Read only for the target row while it lands (P1: one block's
        // fragments, never per row).
        if landing.anchor == anchorID, landingBox.blockHome?.anchor == anchorID,
           let seen = Self.blockSighting(landingBox, anchor: anchorID, session: session) {
            let rowFirst = seen.sighting.homeIsTheRow(rowTop: top)
            #if DEBUG
            BookOutlineGeometry.trace.append(
                "\(anchorID) block-home residual=\(Int(seen.sighting.residual)) row-top=\(Int(top))"
                    + (rowFirst ? " row-first" : ""))
            #endif
            landing.noteTop(anchorID, rowFirst ? top : seen.sighting.residual)
            return
        }
        landing.noteTop(anchorID, top)
    }

    /// The column's content height changed (a realized row loaded its
    /// text, a card its excerpt, a story its editor): the layout is still
    /// settling, whatever the anchor last said — re-arm the interval.
    fileprivate func outlineContentResized(_ height: CGFloat, _ proxy: ScrollViewProxy) {
        landing.contentChanged(height)
    }

    /// The user scrolled while a landing was pending: she took over — the
    /// landing ends where she put the page, never fighting her.
    ///
    /// VX-562 R-562-A: her hand on the page (the user scroll phase) also
    /// returns the follower to the rule — the adopted target let go FIRST,
    /// so a landing her scroll ends delivers the rule's pair rather than the
    /// target's, and a hold standing after its landing (nothing to end) is
    /// asked again at once.
    fileprivate func outlineUserScrolled() {
        landingBox.follower.userScrolled()
        landing.userTookOver()
        queueViewedPair()
    }

    /// **VX-562 r1 — where the page stands in its scroll** (R-562-D's end
    /// clamp, R-562-C's release), from the scroll's own geometry:
    /// written into the reference box (bookkeeping, never render state), and
    /// the follower asked again. The landing hears only a content-HEIGHT
    /// change, exactly as before (the flow's `FlowScrollFacts` shape — an
    /// offset change must never re-arm a landing's quiet interval).
    fileprivate func outlineScrolled(
        _ old: OutlineScrollFacts, _ new: OutlineScrollFacts, _ proxy: ScrollViewProxy
    ) {
        landingBox.page.scroll.offset = new.offset
        landingBox.page.scroll.travel = new.travel
        landingBox.scrollReported = true
        if old.contentHeight != new.contentHeight {
            outlineContentResized(new.contentHeight, proxy)
        }
        queueViewedPair()
        #if DEBUG
        BookOutlineGeometry.recordOutlineScroll(
            model.readingID, landingBox.page.scroll, owner: oracleOwner)
        #endif
    }

    /// The navigator's note-row click in Outline (the correction round,
    /// rows 7/23/47): REVEAL the note and land in it at its first block —
    /// through the model's one landing slot, which Outline lands whether the
    /// card is on screen or unrealized far below (`landOutline`). The
    /// chapter row of a one-note chapter that says the note's name (row 8)
    /// takes this same door. Since R-cor-17 the rows go through
    /// `BookNavigatorDoor`, whose Outline act is exactly this.
    private func openFromNavigator(_ entry: Queries.ReadingEntry) {
        BookNavigatorDoor.openTheNote(entry, model: model, structure: structure)
    }

    /// **VX-563 — ⌘↑ / ⌘↓, one step** (A-648-6): from the mode's VIEWED note
    /// (the named seam, `BookNoteStep.viewedNote`) through the mode's own page
    /// order, landed by `BookNoteStepDoor` — or, at the book's ends, its words
    /// said as a refusal. Answers whether the key was used (an empty book uses
    /// nothing — the key passes on).
    private func stepNote(_ direction: BookNoteStep.Direction) -> Bool {
        BookNoteStepDoor.step(direction, model: model, structure: structure, status: session.status)
    }

    /// The navigator's chapter click — and, since the correction round
    /// (row 14), the body's chapter HEADING: one act, mode by mode. In the
    /// SPREAD it shows the chapter's first page; in paginated Read it turns
    /// to that page; in Read ▸ Scroll it lands the flow on the chapter's
    /// first note (before this round the click wrote Outline's private
    /// target there and nothing consumed it — the flow never moved); in
    /// Outline it lands the chapter heading at the top.
    private func navigateToChapter(_ section: ReadingSection) {
        let first = structure
            .grouped(entries: model.entries)
            .first(where: { $0.section?.id == section.id })?
            .entries.first
        switch structure.mode {
        case .spread:
            if let first { model.showPost(first.postID) }
        case .read where structure.readForm == .pages:
            // 13c 2C: a chapter opens at its first PAGE, without leaving Read.
            if let first { model.focus(first.postID) }
        case .read:
            if let first { model.requestReveal(first.postID) }
        case .outline:
            // 18d batch 1 (her U-10: the box shows *"no note selected"* when
            // *"you've clicked out of something"*): a chapter row is a click
            // OUT of the note — you asked for the chapter, not the note you
            // were in — so the focus is released and the box empties. The
            // expansion is untouched: what you unfolded stays unfolded.
            model.focus(nil)
            model.requestChapterReveal(section.id)
        case .list:
            // VX-1084: List brings the chapter's heading into view (it takes
            // the chapter reveal, as the Outline does); a chapter is a click
            // OUT of the selected note there too.
            model.noteListSelection(nil)
            model.requestChapterReveal(section.id)
        case .index:
            // Ladder R1-16: nothing in Index consumes a chapter reveal
            // (`BookIndexView.landOrSeed` reads `pendingReveal` only) and the
            // navigator is hidden there — a parked chapter request would
            // land on the NEXT Outline entry as a surprise scroll. No act.
            break
        }
    }
    /// **VX-1037 — a lane row's or heading's click** (L-4: a lane opens as a
    /// chapter does): `navigateToChapter`'s roads by tab, the lane's key in
    /// the chapter namespace where a section id would ride (the Outline's and
    /// the List's heading reveal), its first note where the mode shows notes
    /// (Read and Book — an empty lane, which they skip, lands nowhere there).
    private func navigateToLane(_ lane: Queries.LaneHeading) {
        let key = BookLanes.key(lane.index)
        let first = structure.laneGroups(entries: model.entries)
            .first(where: { $0.lane?.index == lane.index })?
            .entries.first
        switch structure.mode {
        case .spread:
            if let first { model.showPost(first.postID) }
        case .read where structure.readForm == .pages:
            if let first { model.focus(first.postID) }
        case .read:
            if let first { model.requestReveal(first.postID) }
        case .outline:
            model.focus(nil)
            model.requestChapterReveal(key)
        case .list:
            model.noteListSelection(nil)
            model.requestChapterReveal(key)
        case .index:
            break
        }
    }

    /// R19 drag state: the chapter the dragged one would land BEFORE, and
    /// the end zone's highlight.
    @State private var chapterDropTarget: String?

    /// **VX-646 — the navigator list's follow** (`BookNavigatorFollow`): a
    /// reference box, so the highlighted row's frame reports and the list's
    /// readings never re-render the book.
    @State private var navigatorFollow = BookNavigatorFollowMemory()

    /// VX-646: the follow's road (the list's proxy) and, in DEBUG, its oracle
    /// and its phase seam — a pin plays a hand scroll through the same door
    /// `onScrollPhaseChange` takes (the Open list's `SidebarSectionPhaseSeam`
    /// precedent: the test host injects no pointer events).
    private func wireNavigatorFollow(_ proxy: ScrollViewProxy) {
        navigatorFollow.proxy = proxy
        #if DEBUG
        let readingID = readingID, owner = oracleOwner, follow = navigatorFollow
        follow.report = { state in
            BookOutlineGeometry.recordNavigatorFollow(readingID, state, owner: owner)
        }
        BookOutlineGeometry.publishNavigatorPhaseSeam(readingID, owner: owner) { phase in
            follow.phase(phase)
        }
        #endif
    }
    @State private var chapterDropAtEnd = false

    @ViewBuilder
    private func chapterMenu(_ section: ReadingSection) -> some View {
        Button("Rename…") {
            chapterNameField = section.name
            renameChapterTarget = section
        }
        // 13i-d U3 (F-U2-3): the book view's own chapter moves join the
        // registry as the Book Panel's acts (one act, a second renderer),
        // spelled from it ("Move Chapter Up / Down"), and an edge move that
        // could never act is not drawn (P-2 — the panel's own rule).
        if BookPanelBrain.chapterMove(section.id, up: true, sections: structure.sections) != nil {
            Button(CapabilityRegistry.capability(.moveChapterUpInBook).verb) {
                Task { await structure.moveChapter(section.id, up: true) }
            }
        }
        if BookPanelBrain.chapterMove(section.id, up: false, sections: structure.sections) != nil {
            Button(CapabilityRegistry.capability(.moveChapterDownInBook).verb) {
                Task { await structure.moveChapter(section.id, up: false) }
            }
        }
        Divider()
        Button("Delete Chapter", role: .destructive) {
            Task { await structure.deleteChapter(section.id) }
        }
        Button("Restore Last Deleted Chapter") {
            Task { await structure.restoreLastDeletedChapter() }
        }
    }


    // MARK: - OUTLINE: the book's writing surface (13c 2A — A39)
    //
    // Her words: *"i also feel like I need more of a proper 'write' mode for
    // the whole book - like literally looks like write mode but has the
    // chapter headings and the posts are collapsible."* And the finding that
    // gives it weight (A45): she wanted sub-takes, refused the idea herself,
    // and diagnosed the cause — the BOOK level had never been a writing
    // surface, so the only natural place to compose was inside one post.
    // So this is not a decorated list: it is Write's measure, Write's
    // typography, chapter headings inline, and one live editor that migrates
    // exactly as it does everywhere else (P3).
    //
    // What is NOT here, deliberately: no second liveness mechanism (the
    // focused post mounts the ONE full-document editor, `BookViewModel` is
    // the single focus authority — 13b 3E's fold), no in-place TK2 text
    // folding (collapse is view state — TEXTKIT2 §3; AppSpec §12), and no
    // scrub or progress chrome at the page's foot (A6 — the jump slider and
    // the progress bar stay banned). The one bar there is the sanctioned
    // position bar (`OutlineBottomBar`, VX-724 R-724-1, which amends A6's
    // reach): a sibling below the page's scroll, never an inset on it.

    /// Row 53: the column is a plain `VStack` of SEGMENTS — each run of small
    /// rows (headings, cards) in its own `LazyVStack`, each expanded note a
    /// direct child virtualized by the row itself (`BookOutlineRows.Segment`
    /// has the trace and the reason). A lazy container never again holds
    /// both a 100-pt card and a 20,000-pt story, so its estimates stay
    /// honest and the column's geometry is exact wherever it matters.
    private var outlineBody: some View {
        ScrollViewReader { proxy in
            ScrollView {
                HStack(alignment: .top, spacing: 0) {
                clickOutMargin
                VStack(alignment: .leading, spacing: BookOutlineHeights.rowSpacing) {
                    // Batch 12 (her mockup reference): the book's TITLE
                    // heads the content column, aligned with the posts —
                    // never floating in rail-side dead space.
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tokens.chromeLabel(bookName))
                            .bookNameProbe(.outlineTitle, readingID: readingID, name: bookName)
                            .font(tokens.title)
                            .foregroundStyle(tokens.ink)
                        // VX-562 (P-562-3): the count line that led this row
                        // ("book · N chapters · M notes") MOVED to the pinned
                        // line — her "stays fixed while scrolling" — now the
                        // bottom bar's trailing half (`OutlineBottomBar`,
                        // VX-724). The row keeps the two doors, and its
                        // height (the doors were already its tallest members).
                        HStack(spacing: 8) {
                            // Her #43(a) ruling (13d batch 1): the book opens
                            // as CARDS and "expand all" opens it whole in one
                            // click; "collapse all" folds it back (13b 3E D1:
                            // it releases the focused post's editor too).
                            Button(tokens.chromeLabel("expand all")) {
                                model.expandAll()
                            }
                            .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                            Button(tokens.chromeLabel("collapse all")) {
                                model.collapseAll()
                            }
                            .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                            // VX-1038 (T-5 / R-1036-39): the per-book tags
                            // switch — hidden · non-rule tags · all tags
                            // wherever a rule places notes (a gathering, a book
                            // that collects by a rule), hidden · all tags on a
                            // book with none (VX-1103, re-ruled).
                            BookTagsSwitch(
                                tokens: tokens, position: cardTags.position,
                                kind: structure.reading?.kind,
                                querySpec: structure.reading?.querySpec,
                                choose: { cardTags.setPosition($0) })
                        }
                    }
                    .padding(.bottom, 22)
                    if model.entries.isEmpty {
                        // VX-45: the one empty-state home (an archived or live gathering
                        // speaks its own kind).
                        Text(BookEmptyStateCopy.line(for: structure.reading))
                            .foregroundStyle(tokens.muted)
                    }
                    // ONE flat ForEach whose identities ARE the landing
                    // anchors (`BookOutlineRows` — the correction round): a
                    // chapter heading, the unfiled heading, a tag-path
                    // heading and a note are each one lazy item, so a
                    // landing on an UNREALIZED row is reachable by the
                    // reader (the nested-ForEach shape hid every anchor
                    // until its row happened to be on screen).
                    ForEach(outlineSegments) { segment in
                        switch segment {
                        case .run(let rows):
                            // 13u2b UNIT 1: a plain `VStack`, and each row
                            // virtualizes ITSELF at a height the manifest
                            // knows (`OutlineRunRow` carries the trace). A
                            // lazy container's average estimate for its
                            // unrealized rows is what moved the page out from
                            // under a landing that had already arrived.
                            VStack(alignment: .leading, spacing: BookOutlineHeights.rowSpacing) {
                                ForEach(rows) { row in
                                    switch row {
                                    case .chapter(let section):
                                        OutlineRunRow(
                                            anchorID: row.id, shape: .chapterHeading,
                                            book: self, model: model, proxy: proxy
                                        ) {
                                            chapterHeader(section)
                                        }
                                    case .unfiledHeading:
                                        // UNFILED trails the chapters (ratified,
                                        // QUESTIONS #26(b)) — the grouping brain's
                                        // order, rendered, never re-decided here.
                                        OutlineRunRow(
                                            anchorID: row.id, shape: .unfiledHeading,
                                            book: self, model: model, proxy: proxy
                                        ) {
                                            if structure.lanesActive {
                                                // VX-1037: a lane move's target too.
                                                laneUnfiledHeader
                                            } else {
                                                Text(tokens.chromeLabel("unfiled"))
                                                    .font(tokens.heading)
                                                    .foregroundStyle(tokens.muted)
                                                    .padding(.top, 28)
                                            }
                                        }
                                    case .lane(let lane):
                                        // VX-1037 (L-4): a lane heading where a
                                        // chapter heading stands — the empty
                                        // ones too (a drop target and a "+").
                                        OutlineRunRow(
                                            anchorID: row.id, shape: .chapterHeading,
                                            book: self, model: model, proxy: proxy
                                        ) {
                                            laneHeader(lane)
                                        }
                                    case .tagHeading(let path, _):
                                        // Smart books keep tag-path sectioning
                                        // (`grouping_tag_id`) — same heading voice.
                                        OutlineRunRow(
                                            anchorID: row.id, shape: .tagHeading,
                                            book: self, model: model, proxy: proxy
                                        ) {
                                            Text(path)
                                                .font(tokens.title)
                                                .foregroundStyle(tokens.accent)
                                                .padding(.top, 28)
                                        }
                                    case .note(let entry):
                                        // A note inside a RUN is collapsed by
                                        // construction (`segments` splits at
                                        // every expanded one), so its shape is
                                        // its card's.
                                        OutlineRunRow(
                                            anchorID: row.id,
                                            shape: model.outlineCardShape(entry.postID),
                                            book: self, model: model, proxy: proxy
                                        ) {
                                            postRow(entry)
                                        }
                                        .zIndex(tagFieldLift([entry.postID]))
                                    }
                                }
                            }
                            .zIndex(tagFieldLift(rows.compactMap {
                                if case .note(let entry) = $0 { entry.postID } else { nil }
                            }))
                        case .expanded(let entry):
                            // An expanded note stands on its own — the row
                            // virtualizes its surface (near the viewport ⇒
                            // real; far ⇒ a placeholder of its remembered
                            // height), so the column's geometry is exact
                            // and only near-viewport text surfaces exist.
                            postRow(entry)
                                .outlineAnchor(segment.id, in: self, proxy)
                                .zIndex(tagFieldLift([entry.postID]))
                        }
                    }
                    if structure.chaptersActive {
                        bodyChapterEndZone  // N21: drag a chapter past the last
                    }
                    // 13o U3 (P-13o-U3-8): the window's line with its road
                    // (the stale "windowing arrives with Phase 12" promise
                    // retired — the road IS the windowing).
                    BookWindowLine(tokens: tokens, model: model)
                    // Sitting 9 batch 6: the add-post door lives IN the
                    // book's flow too, where writing ends — the navigator
                    // rail's twin (R62/R75; discoverability is the point).
                    if structure.reading?.locked != true {
                        if Queries.hasJournalTrait(structure.reading?.profile) {
                            Button(tokens.chromeLabel("+ new entry")) {
                                mint(.entry, door: generalMintDoor)
                            }
                            .buttonStyle(.borderless)
                            .font(tokens.small)
                            .foregroundStyle(tokens.accent)
                            .padding(.top, 12)
                        } else if structure.reading?.kind == .book {
                            Button(tokens.chromeLabel("+ new note in this book")) {
                                mint(.note, door: generalMintDoor)
                            }
                            .buttonStyle(.borderless)
                            .font(tokens.small)
                            .foregroundStyle(tokens.accent)
                            .padding(.top, 12)
                            .help("A new note born inside this book — no drag needed")
                        }
                    }
                    // VX-217 — the gathering's flow twin (the architect's
                    // rider 1: "look the same" extends to the twin). Outside
                    // the finished guard on purpose: her R-VX214-3 draws it
                    // ALWAYS, greyed with the reason where it can't land.
                    if structure.reading?.kind == .gathering {
                        GatheringNoteDoor(
                            tokens: tokens, word: GatheringNoteDoorCopy.flowWord,
                            face: generalMintFace
                        ) {
                            mint(.gathering, door: generalMintDoor)
                        }
                        .padding(.top, 12)
                    }
                }
                // 13c 2A: WRITE'S OWN MEASURE, at book scale (A39's
                // "literally looks like write mode"; R9 — margins are
                // sacred). The detail editor centers an
                // `EditorTypography.maxColumnWidth` prose column; both text
                // tiers in this column (the inline editor and the read
                // surface) carry the same 8pt container inset, so a column
                // of maxColumn + 2×inset puts this book's prose on exactly
                // the measure Write puts a post's on.
                //
                // **18d batch 1 — it RECENTRES** (§5.4: *"the prose recentres
                // on the full width"*; the taste note the correction round
                // recorded as HELD, now answered by her U-17). It was
                // left-anchored because a 190-pt details gutter stood to its
                // right and the pane's right edge was the gutter's; with the
                // gutter retired, left-anchoring would leave exactly the
                // *"bizarrely open on the right"* she reported at wave 2c.
                .frame(maxWidth: BookView.proseColumn, alignment: .leading)
                // 13u2b UNIT 1: the measure the manifest's heights stand at.
                // A card wraps differently at another width and a story
                // reflows, so everything learned under the old one is dropped
                // when this moves (`BookOutlineHeights.stand`). Written only
                // on a real change (the app's one 1-pt tolerance), and on the
                // next turn (a harmless hop, kept — `NearViewportObserver`'s
                // doc says why it is not the state-during-update class it
                // was once blamed on).
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                    guard abs(width - model.outlineContentWidth) > stableSurfaceWidthTolerance
                    else { return }
                    DispatchQueue.main.async { model.reportOutlineContentWidth(width) }
                }
                // VX-1102: one point of the page's content that hands the book
                // the page's scroll view (a keep home's act moves it). Draws
                // nothing, takes no events.
                .background(alignment: .topLeading) {
                    BookPageScrollProbe { [box = landingBox] in box.keep.probe = $0 }
                        .frame(width: 1, height: 1)
                }
                // The column claims its measure BEFORE the margins flex —
                // the same device the retired gutter's row used, and the
                // reason it is needed here: `maxWidth` only CAPS, so three
                // flexible children split the pane evenly and the prose
                // landed at 374 pt against Write's 680 (caught by
                // `outlineProseSitsOnWritesOwnMeasure`, which exists for
                // exactly this).
                .padding(.vertical, 22)
                .layoutPriority(1)
                clickOutMargin
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
            }
            .coordinateSpace(name: Self.outlineSpace)
            // 13u3 UNIT A1: the PANE's width — what the text surfaces need
            // to know to absorb the whitespace beside the column.
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                guard abs(width - outlinePaneWidth) > stableSurfaceWidthTolerance
                else { return }
                DispatchQueue.main.async { outlinePaneWidth = width }
            }
            // VX-562 R-562-A: the PAGE's height — the foot of the adopted
            // target's on-screen test (the space every row's top is read in
            // is this scroll's own). Into the reference box: bookkeeping,
            // never render state, so it re-lays nothing out; a change asks
            // the follower again.
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                landingBox.page.scroll.viewport = height
                queueViewedPair()
                #if DEBUG
                BookOutlineGeometry.recordOutlineScroll(
                    model.readingID, landingBox.page.scroll, owner: oracleOwner)
                #endif
            }
            // Row 53: the landing listens to the WHOLE column, not only its
            // anchor — any content-height change re-arms its quiet
            // interval, and a scroll by the user ends it.
            //
            // VX-562 r1: the same observer carries where the page stands in
            // its scroll (offset and travel — R-562-D's end clamp and
            // R-562-C's release); only a HEIGHT change reaches the landing
            // (`outlineScrolled` — the flow's `FlowScrollFacts` shape). No
            // new observer: the existing one widened.
            .onScrollGeometryChange(for: OutlineScrollFacts.self) { geometry in
                OutlineScrollFacts(geometry)
            } action: { old, new in
                outlineScrolled(old, new, proxy)
            }
            .onScrollPhaseChange { _, phase in
                #if DEBUG
                if landing.isPending { BookOutlineGeometry.trace.append("phase=\(phase)") }
                #endif
                if phase == .interacting { outlineUserScrolled() }
            }
            // 13f W21 — OUTLINE'S LANDING. Both halves are needed and for
            // different reasons: `onAppear` catches the arrival (this body
            // mounts only after the mode has already changed, so the carry's
            // request predates the view), `onChange` catches a reveal that
            // arrives while Outline is already on screen (W20's ascent into
            // a book that is open, the navigator's rows).
            //
            // Reveal is SCROLL-TO and never an auto-expand: posts open
            // collapsed by her #43(a) ruling, and the ROW carries the
            // `page-<id>` anchor whichever form it wears (the correction
            // round moved the anchor from the card/header INSIDE the row to
            // the row itself — an id on an inner view of an unrealized lazy
            // row is unknown to the scroll reader, which is why an off-screen
            // note could not be revealed: row 47). The navigator's note-row
            // click focuses AND reveals, so the arrival is unfolded by her
            // own act, never by the reveal.
            .onAppear {
                landOutlineReveal(proxy)
                // VX-96: an Outline arriving with nothing to land and nothing
                // parked holds no travel (another mode's surface took the
                // request and left the travel behind).
                if model.pendingReveal == nil, !landing.isPending { model.travelEnded() }
                // VX-562: the first post-layout pass derives what the page
                // shows even where no row reports (an empty book) — the
                // rows' own first reports queue the same turn's derivation.
                queueViewedPair()
            }
            // Ladder R2-12 (the flow's and the Index's own line, brought here at
            // 18l-b U4 — the health review's §1.3 item 4): a pending landing dies
            // WITH the Outline. The authority is `BookView`'s `@State`, so a mode
            // switch mid-landing left it alive with its check armed: it finished
            // `DONE: settled` on the last report a second later (or aimed through
            // the dead proxy until the watchdog filed `gave up`) — a landing, and
            // a signpost line, for a surface already gone. Silent by the
            // authority's own rule. Pinned: `OutlineLandingTeardownTests`.
            .onDisappear {
                landing.end()
                // VX-96: the travel dies with the landing (`end()` is silent —
                // no `onFinish` to end it).
                model.travelEnded()
                // VX-562: the page leaves, and with it what it was showing.
                forgetViewedPair()
            }
            .onChange(of: model.pendingReveal) { _, _ in landOutlineReveal(proxy) }
            .onChange(of: model.pendingChapterReveal) { _, _ in landOutlineReveal(proxy) }
            // Row 73 (the correction round, batch G): a reveal that arrived
            // BEFORE the entries (an ascent into a not-yet-mounted book —
            // the Library panel's outline row, the membership chip's link)
            // stays parked, and the entries' arrival lands it.
            //
            // VX-562: the same two moments change the ROWS the viewed pair
            // is read through (a note leaving, a chapter added) — re-derived
            // even when no row's top moves. R-562-A: each is an AXIS change,
            // which lets a standing adopted target go — FIRST, so a parked
            // reveal this lands adopts its own target afterwards.
            .onChange(of: model.entries.map(\.postID)) { _, _ in
                releaseStandingAdoption()
                landOutlineReveal(proxy)
                queueViewedPair()
            }
            .onChange(of: structure.sections.map(\.id)) { _, _ in
                releaseStandingAdoption()
                landOutlineReveal(proxy)
                queueViewedPair()
            }
            // VX-562: an expansion or a collapse is the third axis (the rows'
            // heights move — their reports queue it too; this is the
            // guarantee, not the usual road). R-562-A: it lets a STANDING
            // adoption go; the navigator click's own unfolding never lets go
            // of the target the click is travelling to
            // (`releaseStandingAdoption`).
            .onChange(of: model.expandedPosts) { _, _ in
                releaseStandingAdoption()
                queueViewedPair()
            }
            // **13u2b UNIT 1 — A WIDTH CHANGE KEEPS HER PLACE.** The trace
            // measured it directly: after a settled landing, a width change
            // alone silently relocated the page mid-story. It has to — every
            // row's height changes with the measure, so a scroll offset
            // kept through it points at different prose. The column re-lands
            // on the row that was at the top, which is the only thing about
            // the old offset worth keeping. (The FIRST report is not a
            // change: `previous == 0` is the column arriving.)
            //
            // VX-1102 (her report's class sweep): FROM THE TOP of the page this
            // road made the same move as the switch's — it put the row nearest
            // the edge (the first chapter's heading, under the title block) AT
            // the edge. A page at its top has nothing above its top edge, so it
            // stays (`OutlinePlaceKeeping`); below the top, the re-land is
            // unchanged.
            .onChange(of: model.outlineContentWidth) { previous, _ in
                guard previous > 0 else { return }
                relandAfterRestand(.width, proxy)
            }
            // The VOICE moved: the type the heights were measured in is gone
            // (Study's 16-pt Iowan is not Terminal's 14-pt monospace), so the
            // column re-measures and forgets what it learned. The rows
            // re-render anyway — the tokens are what changed. **What is OWED
            // here and recorded UNBUILT — QUESTIONS #115(b) (13u2b ladder
            // round 1, MINOR 2):** the width road above also RE-LANDS the row
            // that was at the top; this road does not yet, so a voice change
            // mid-book silently relocates the page (the same class, strictly
            // stronger). #115(b) carries the two load-bearing guards the fix
            // must wear (re-land only when `stand` reports movement AND no
            // landing is in flight — `tokens` flips once at mount on a Study
            // store) and why the pin could not be built honestly yet.
            .onChange(of: tokens) { _, _ in model.restandOutlineHeights() }
            // The VX-1036 ladder's R1-1: the book's TAGS SWITCH is the
            // stamp's third fact — a card's header holds its pills when the
            // book shows tags, so a move drops what the column learned under
            // the old position. Handed at mount too (`initial`), so a book
            // remembered at "all tags" never learns under the default's stamp.
            //
            // R2-2 — A MOVE KEEPS HER PLACE, as a width change does: every card
            // drawn above the top gains or loses its pill row, so the offset
            // kept through the move points at other rows. The column re-lands
            // the row that was at the top (the width road's anchor, 13u2b
            // UNIT 1), wearing QUESTIONS #115(b)'s two guards — only when
            // `stand` says something moved, and never over a landing already
            // in flight (a reveal in the same breath keeps its own target) —
            // and a third: only for a MOVE while the Outline shows, never the
            // mount's `initial` call (old == new there), whose arrival is the
            // mode switch's own landing to make.
            //
            // VX-1102 — her report: "changing what tags are visible scrolls me
            // down to the first chapter." The re-land put the row nearest the
            // top edge AT the edge, which is her place only when it was already
            // there. Now `OutlinePlaceKeeping` decides: the page at its top, or
            // no note above its top edge (the title block and headings never
            // change height on a move) — the page stays exactly; otherwise the
            // row she was reading stays where it stood ON THE PAGE.
            .onChange(of: cardTags.position, initial: true) { previous, position in
                let moved = model.outlineTagsShown(position)
                guard moved, previous != position, !landing.isPending else { return }
                relandAfterRestand(.tagsSwitch, proxy)
            }
            // 13c 2A (her item A6, RULED 2026-07-24): Outline's ENTIRE
            // bottom inset is gone — the `Slider` jump control ("it makes
            // no sense to have a horizontal scrollbar on a vertical page")
            // AND the progress bar above it ("it seems a bit buggy… remove
            // it fully for now, I'll add it later if I feel inclined").
            // If it is ever re-added, the bugginess she saw is investigated
            // FIRST — an observed defect parked by removal, not chased.
            // Outline ends as a clean vertical scroll + the navigator (VX-724,
            // R-724-1: plus the position bar, a sibling BELOW this scroll —
            // never an inset on it; the scrub/progress ban stands).
            // The model's scrub/progress brains stay (pure, pinned): the
            // Book spread and Read's paginated sub-mode both KEEP a bottom
            // bar, and 2B/2C are their owners.
        }
    }

    /// **The page's empty margin, and it is a DOOR** (18d batch 1, her U-10:
    /// the box says *"no note selected"* when *"you've clicked out of
    /// something"*). A click beside the column releases the note's focus —
    /// the live editor comes down and flushes exactly as a collapse brings it
    /// down — and leaves every expansion alone.
    ///
    /// It is a SIBLING of the prose, never an overlay or a background: a tap
    /// layer under a live text surface would fight the caret, which is the
    /// one thing this must not do. Scrolling is untouched (a tap is not a
    /// drag), and nothing droppable lives out here — the rows' drop targets
    /// are the cards themselves.
    private var clickOutMargin: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture { model.focus(nil) }
    }

    /// Outline's half of W21's landing — and the chapter landing's only
    /// consumer: put the requested note (or chapter) at the top and consume
    /// the request. Nothing else moves — no focus, no expansion.
    ///
    /// **Row 73 (the Act 10 correction round, batch G — E's trace):** this
    /// used to CONSUME the request BEFORE checking that its note was in
    /// `entries`; at Outline's `onAppear` the book's entries have not
    /// arrived yet, so an ascent INTO a not-yet-mounted book (the Library
    /// panel's outline row, the standing 13f W20 chip link — reproduced
    /// twice in E's walk) consumed and DROPPED its reveal, and the book
    /// opened at the top. Now a request whose note the entries have not
    /// delivered stays PARKED; the entries' arrival (`onChange` above)
    /// lands it. A request for a note the DELIVERED entries do not hold is
    /// foreign and is dropped as before — a stale request must never land
    /// on a later navigation.
    private func landOutlineReveal(_ proxy: ScrollViewProxy) {
        // VX-304 — ONLY WHILE OUTLINE IS THE MODE. A click-over FROM Outline
        // parks its reveal for the ARRIVING surface (W21: "the arriving
        // surface consumes"), but this departing Outline's `onChange(of:
        // pendingReveal)` still fires in the switch's own update — traced in
        // the `vx-382-u1b` window: it ran with the mode already `.index` and
        // consumed the reveal AND its block landing (`consumeReveal`), so the
        // Index's `landOrSeed` found nothing and seeded on the focused note.
        // The note "carried" only by that seed's accident; the block never
        // could. Every road that lands the Outline does so with the mode
        // already Outline (the tabs, the chapter landing's `switchMode`).
        guard structure.mode == .outline else { return }
        if let sectionID = model.pendingChapterReveal {
            // VX-1037: a lane's key lands its heading as a chapter's id does.
            if structure.sections.contains(where: { $0.id == sectionID })
                || structure.lane(forKey: sectionID) != nil {
                model.consumeChapterReveal()
                landOutline(BookOutlineRows.Row.chapterAnchor(sectionID), proxy)
            } else if !structure.sections.isEmpty || structure.lanesActive {
                model.consumeChapterReveal()
            }
        }
        guard let postID = model.pendingReveal else { return }
        guard model.entries.contains(where: { $0.postID == postID }) else {
            if !model.entries.isEmpty {
                model.consumeReveal()
                model.travelEnded()   // VX-96: a foreign reveal travels nowhere
            }
            return
        }
        // VX-680: an Index → Outline click-over parked her block beside the
        // note (VX-630 focused the note at it): this landing homes on that
        // block's minimal reveal, so the page shows her block — not only the
        // note's row. Taken once; any other reveal lands the row as always.
        let block = model.takeOutlineBlockLanding(for: postID)
        model.consumeReveal()
        landOutline(
            BookOutlineRows.Row.noteAnchor(postID), proxy,
            homingOnBlock: block.map { (postID: postID, blockID: $0) })
    }

    /// Row 82 (the correction round, batch G): the paged Read's paragraph
    /// click is the SAME door as the flow's — the editable index at that
    /// block (its own property: the body's expression outgrew the
    /// type-checker with the closure inline).
    private var pagedRead: some View {
        PagedReadView(
            session: session, model: model, structure: structure,
            // WA-1: its flip bar's trailing end hosts the receipt.
            hostsQuietReceipt: quietReceiptHome == .modeBottomBar,
            onWake: { postID, blockID in
                model.requestLanding(LandingTarget(postID: postID, blockID: blockID))
                structure.mode = .index
            })
    }

    /// 13b 3E (N21 — her "the dots … make me feel like it should be
    /// draggable and it isn't"): the body's chapter header now DRAGS. The
    /// dots are honest — same insert-before semantics, same indicator
    /// grammar, and the same model door (`moveChapter(before:)`) as the
    /// navigator; the end zone below the last group lands a chapter last.
    private func chapterHeader(_ section: ReadingSection) -> some View {
        HStack(spacing: 6) {
            Text("⠿")
                .font(tokens.small)
                .foregroundStyle(tokens.faint)
                .help("Drag to reorder this chapter — here or in the navigator "
                    + "(right-click for Move Up / Move Down)")
            // 13c 2A (A39: "has the chapter headings"): a chapter reads as
            // a HEADING in the book's own voice — the title face, with real
            // air above it — not as a chrome row above a list. The
            // correction round (row 14 — "clicking on the chapters isn't
            // even TRYING to navigate"): the heading is a DOOR too — a
            // click puts the chapter at the top of the page, exactly as the
            // navigator's row does; the drag handle stays a handle.
            // VX-1039 (N-2): the heading's own "+" stands on the title's
            // baseline at the line's trailing end (the round-1 mockup's frame
            // 8b); the grip keeps its place beside the pair.
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Button {
                    navigateToChapter(section)
                } label: {
                    Text(tokens.chromeLabel(section.name))
                        .font(tokens.title)
                        .foregroundStyle(tokens.accent)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("Put this chapter at the top of the page")
                Spacer(minLength: 12)
                chapterMintDoor(section)
            }
        }
        .padding(.top, 28)
        // The drop indicator rides as an overlay rather than a sibling row,
        // so the heading is ONE lazy item carrying one anchor (the row-level
        // identity the scroll reader lands on — see `outlineAnchor`).
        .overlay(alignment: .top) {
            if bodyChapterDropTarget == section.id {
                Rectangle()
                    .fill(tokens.ring)
                    .frame(height: 2)
            }
        }
        // 13f W11a — THE REACH FIX, at the site batch 1's trace named: the
        // body header carried no `contentShape`, so its target was the
        // GLYPHS (the navigator's is a `Button` and takes its row). It is now
        // the full-width row INCLUDING the 28 pt of air above it, which is
        // the gap between one chapter's last post and the next chapter's
        // heading — the "target in the gap" her ruling asked for, without a
        // second view to keep in sync.
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .contextMenu { chapterMenu(section) }
        .draggable(BookStructureModel.BookDrag.chapter(section.id).payload)
        .dropDestination(for: String.self) { items, _ in
            acceptDrop(items, chapter: .chapter(section.id), post: .chapter(section.id))
        } isTargeted: { targeted in
            if targeted {
                bodyChapterDropTarget = section.id
            } else if bodyChapterDropTarget == section.id {
                bodyChapterDropTarget = nil
            }
        }
    }

    /// **VX-1037 (L-4) — a lane's heading on the Outline's page**, where a
    /// chapter heading stands and in its face (the title voice, the accent,
    /// the same air above — `chapterHeader`'s, without the grip: a gathering's
    /// lanes are reordered in its settings, never dragged on the page). The
    /// name is a door that puts the lane at the top of the page; an EMPTY
    /// lane keeps its heading (R-1036-41).
    private func laneHeader(_ lane: Queries.LaneHeading) -> some View {
        let key = BookLanes.key(lane.index)
        return HStack(alignment: .firstTextBaseline, spacing: 6) {
            Button {
                navigateToLane(lane)
            } label: {
                Text(tokens.chromeLabel(lane.name))
                    .font(tokens.title)
                    .foregroundStyle(laneInk(lane) ?? tokens.accent)
                    .lineLimit(1)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(BookLanesCopy.headingHelp)
            Spacer(minLength: 12)
            // L-7 (mockup-1 frame 4): the lane's own "+ new note" at the end of
            // its heading line, on the title's baseline (the chapter's door's seat).
            LaneMintDoor(
                tokens: tokens, word: BookLanesCopy.mintWord, lane: lane,
                face: structure.laneMints[lane.index]
            ) { mint(.gathering, door: .general(onNote: nil), lane: lane.index) }
        }
        .padding(.top, 28)
        // The target is the full-width row INCLUDING the air above it (the
        // chapter heading's 13f W11a reach).
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .contextMenu { laneMenu(lane) }
        .modifier(laneDropTarget(.chapter(key), targetKey: key, state: $bodyLaneDropTarget))
    }

    /// **VX-1109 — a one-tag lane's heading wears its tag's chosen colour**
    /// (her R-1085-4), on the page and the navigator's row alike (the List's
    /// heading reads the same pair): the tag's ink from the window's live book,
    /// nil — the heading's shipped ink — for a longer rule or a tag with none.
    private func laneInk(_ lane: Queries.LaneHeading) -> Color? {
        BookLanes.oneTagID(lane.lane).flatMap {
            TagChipTint.chosen(tagID: $0, book: colorBook, dark: scheme == .dark)
        }
    }

    /// **VX-1037 (L-8; mockup-1 frame 5e) — a lane heading's right-click**, on
    /// the page, the navigator's row and the List's heading: Rename Lane… ·
    /// Edit Rule… (the rule editor on the lane's rule) · Move Up / Move Down
    /// (drawn only where the lane can move — P-2) · Remove Lane (which never
    /// untags). Each writes the whole set through `setGatheringLanes`.
    @ViewBuilder
    private func laneMenu(_ lane: Queries.LaneHeading) -> some View {
        Button(CapabilityRegistry.capability(.renameLane).verb) {
            (renameLaneName, renameLanePlaceholder) = GatheringLaneEdits.renameField(lane)
            renameLaneTarget = lane.index
        }
        Button(CapabilityRegistry.capability(.editLaneRule).verb) {
            ruleEditor = RuleEditorModel(session: session, readingID: readingID, lane: .edit(lane.index))
        }
        if GatheringLaneEdits.moved(structure.laneValues, at: lane.index, up: true) != nil {
            Button(CapabilityRegistry.capability(.moveLaneUp).verb) {
                Task { await structure.moveLane(lane.index, up: true) }
            }
        }
        if GatheringLaneEdits.moved(structure.laneValues, at: lane.index, up: false) != nil {
            Button(CapabilityRegistry.capability(.moveLaneDown).verb) {
                Task { await structure.moveLane(lane.index, up: false) }
            }
        }
        Divider()
        Button(CapabilityRegistry.capability(.removeLane).verb) {
            Task { await structure.removeLane(lane.index) }
        }
    }

    /// VX-1037 (L-9): the trailing group's heading on a laned gathering's page
    /// — "unfiled", the chapter heading's voice — and a drop target (a move to
    /// the trailing group), lit only where that move can work.
    private var laneUnfiledHeader: some View {
        Text(tokens.chromeLabel(BookPanelCopy.unfiled))
            .font(tokens.heading)
            .foregroundStyle(tokens.muted)
            .padding(.top, 28)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .modifier(laneDropTarget(.unfiled, targetKey: "unfiled", state: $bodyLaneDropTarget))
    }

    /// **VX-1039 (N-2, her R-1036-8) — a chapter's own "+"**: a new note made
    /// in THIS chapter, at its end, and landed on the page live with the caret
    /// in it — the book's one mint act (`.newNoteInChapter`, declared once in
    /// the registry). The book's own foot word ("+ new entry" on a
    /// journal-trait book, which mints an entry, as its foot does). Drawn only
    /// where it can act (P-2): a FINISHED book draws no mint door anywhere
    /// (the foot's rule); a refusal it can still meet (a full book, a chapter
    /// deleted meanwhile) is the operations layer's words on the book's line.
    /// Nor on THE daily Journal: its entries file through ⌘J's own gate
    /// (`shelveInDailyJournalBook` — at the end, in no chapter), so a chapter
    /// door there could never put its entry in the chapter (PROVISIONAL
    /// P-1036-B1-3, the batch record).
    @ViewBuilder
    private func chapterMintDoor(_ section: ReadingSection) -> some View {
        if let kind = chapterMintKind {
            Button(tokens.chromeLabel(kind == .entry ? "+ new entry" : "+ new note")) {
                mint(kind, door: .chapter(section.id))
            }
            .buttonStyle(.borderless)
            .font(tokens.small)
            .foregroundStyle(tokens.muted)
            .lineLimit(1)
            .fixedSize()
            .help(ChapterMintDoorCopy.help)
        }
    }

    /// **The chapter door's one fence** (VX-1039, P-2 — drawn only where it can
    /// act): a book's own chapters, an unfinished book, never THE daily
    /// Journal; the kind is the book's foot mint (an entry on a journal-trait
    /// book). nil = no chapter door draws, on any of its renderers.
    private var chapterMintKind: FootMint? {
        guard let reading = structure.reading, reading.kind == .book, !reading.locked,
              reading.profile != Queries.dailyJournalBookProfile
        else { return nil }
        return Self.footMint(for: reading)
    }

    /// **Ledger row 14 — the navigator chapter row's "+"** (mockup-1 frame 8b:
    /// "a chapter's + (its navigator row, or '+ new note' on its heading line)
    /// makes the note at the end of that chapter and shows it ready to type"):
    /// a further renderer of the ONE declared act (`.newNoteInChapter`), the
    /// same mint (`mint(kind, door: .chapter(id))`) under the same fence.
    @ViewBuilder
    private func navigatorChapterMintDoor(_ section: ReadingSection) -> some View {
        if let kind = chapterMintKind {
            Button {
                mint(kind, door: .chapter(section.id))
            } label: {
                // The ladder's R2-4: its own copy home's glyph — never the
                // tags header's constant.
                Text(ChapterMintDoorCopy.plus)
                    .font(tokens.small)
                    .foregroundStyle(tokens.faint)
                    .lineLimit(1)
                    .frame(width: BookNavigatorLayout.chapterDoorRoom, alignment: .center)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(ChapterMintDoorCopy.help)
        }
    }

    /// Every drop target in this view routes through the model's one
    /// dispatcher (13f W11); the view only says what a chapter and a post
    /// MEAN at this spot.
    @MainActor
    private func acceptDrop(
        _ items: [String],
        chapter chapterSite: BookStructureModel.ChapterDropSite,
        post postSite: BookStructureModel.PostDropSite
    ) -> Bool {
        structure.acceptDrop(
            items, chapter: chapterSite, post: postSite,
            entries: model.entries, viewOrder: model.viewOrder)
    }

    /// The body's end drop zone (N21's twin of the navigator's R19 zone).
    @ViewBuilder
    private var bodyChapterEndZone: some View {
        if structure.chaptersActive, structure.reading?.kind == .book {
            if bodyChapterDropAtEnd {
                Rectangle()
                    .fill(tokens.ring)
                    .frame(height: 2)
            }
            Color.clear
                // 13f W11a: 14 → 44. In the BODY this strip sits after a
                // whole book's prose and was the only "put this chapter
                // last" target there is; a two-chapter book had nowhere else
                // to go. Empty space at the end of a scroll costs nothing.
                .frame(height: 44)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .dropDestination(for: String.self) { items, _ in
                    acceptDrop(items, chapter: .end, post: .unfiled)
                } isTargeted: { bodyChapterDropAtEnd = $0 }
        }
    }

    @State private var bodyChapterDropTarget: String?
    @State private var bodyChapterDropAtEnd = false
    /// VX-1037 (L-8): Rename Lane…'s ask — the lane and the field.
    @State private var renameLaneTarget: Int?
    @State private var renameLaneName = ""
    @State private var renameLanePlaceholder = BookLanesCopy.renameField
    /// VX-1037: the lane heading (or "unfiled") under a drag — the navigator's
    /// and the page's, each its own.
    @State private var navigatorLaneDropTarget: String?
    @State private var bodyLaneDropTarget: String?
    /// 13f W11: the navigator's post-row drop indicator.
    @State private var postDropTarget: String?

    // (The navigator's "you are here" — `navigatorMarks` — became ONE pure
    //  table at VX-562, `BookNavigatorMark` (`BookOutlineViewed.swift`), read
    //  by the rows' own label views below: Outline marks the note the page is
    //  showing, every other mode the shipped rule — the focused post, and in
    //  the SPREAD both pages on screen, 13b 4F / 13c 2B.)

    /// Outline's flat row list (`BookOutlineRows`): chapters from the
    /// structure model where they govern, else the tag-path grammar.
    private var outlineRows: [BookOutlineRows.Row] {
        Self.outlineRows(structure: structure, entries: model.entries)
    }

    /// The same list over the two models alone (VX-562: the viewed pair's
    /// derivation runs from a queued hop and a landing's finish, which hold
    /// the models, never the view; the pinned line reads it too).
    /// (Internal since VX-1084: the List groups the same rows — `BookListRows`.)
    static func outlineRows(
        structure: BookStructureModel, entries: [Queries.ReadingEntry]
    ) -> [BookOutlineRows.Row] {
        // VX-1037: a laned gathering's page stands under its lanes (every
        // lane's heading, the empty ones too; unfiled trailing while it holds
        // a note) — the assembly resolved each note's lane; this only lays it.
        if structure.lanesActive {
            return BookOutlineRows.rows(lanes: structure.lanes, entries: entries)
        }
        return structure.chaptersActive
            ? BookOutlineRows.rows(grouped: structure.grouped(entries: entries))
            : BookOutlineRows.rows(flat: entries)
    }

    /// Row 53: the rows split at every expanded note (`BookOutlineRows.Segment`).
    private var outlineSegments: [BookOutlineRows.Segment] {
        BookOutlineRows.segments(rows: outlineRows, isExpanded: model.isExpanded)
    }

    /// **13u2b UNIT 1: the whole column, as heights and offsets.** Built on
    /// demand — it is arithmetic over the rows in hand (∝ entries, no read,
    /// no layout), and building it fresh is cheaper than keeping it correct.
    /// The rows themselves ask the same brain one row at a time
    /// (`BookViewModel.outlineRowHeight`), so the two can never disagree.
    ///
    /// Offsets are from the FIRST ROW, not from the top of the scroll's
    /// content: the column's own lead (the book's title block and the
    /// vertical padding) is voice- and width-dependent, and nothing here
    /// consumes an absolute offset — the landing addresses rows by anchor,
    /// which is exact now that no row's height is estimated. UNIT 2's flow is
    /// the first consumer that may want the absolute number, and measuring
    /// the lead is its own small piece of work when it does.
    var outlineHeightManifest: BookHeightManifest {
        model.outlineHeightManifest(rows: outlineRows)
    }

    /// Batch 12: kind + extent at a glance under the title.
    /// 13i-c U4: the badge facts' task key — the ids the book shows.
    private var ownershipKey: [String] { model.entries.map(\.postID) }

    /// VX-1038: the pills' read key (`BookCardTagsModel.Key`).
    private var cardTagsKey: BookCardTagsModel.Key {
        BookCardTagsModel.Key(
            shows: cardTags.position != .hidden,
            postIDs: cardTags.position != .hidden ? model.entries.map(\.postID) : [],
            wingID: structure.reading?.wingId ?? "",
            // VX-1103, re-ruled: the READING's rule, whatever its kind — a
            // book that collects by a rule leaves its rule tags off too.
            querySpec: structure.reading?.querySpec,
            // VX-1037 (R-1036-39): and a laned gathering's lane rules, with
            // the lane each note files under.
            lanes: structure.lanesActive ? structure.reading?.lanes : nil,
            noteLanes: structure.lanesActive && cardTags.position == .otherTags
                ? Dictionary(model.entries.compactMap { entry in
                    entry.laneIndex.map { (entry.postID, $0) }
                }, uniquingKeysWith: { first, _ in first })
                : [:])
    }

    /// VX-1038: the row whose "+" field is open stands above its neighbours,
    /// so the field's suggestions hang over the rows below it.
    func tagFieldLift(_ postIDs: [String]) -> Double {
        guard let open = cardTags.fieldPostID else { return 0 }
        return postIDs.contains(open) ? 1 : 0
    }

    /// **The badge a row wears** (§6's direction): inside a BOOK, the shared
    /// mark; a GATHERING's view is outside every book, so its rows wear the
    /// owned-by mark. The setting silences the set (P-13ic-10).
    func ownershipBadge(_ postID: String) -> OwnershipBadgeFace.Badge? {
        ownership.badge(
            for: postID,
            placement: structure.reading?.kind == .gathering ? .outside : .inBook,
            badgesOn: themeStore?.settings.ownershipBadges ?? true)
    }

    /// One post in the outline (13c 2A — extracted from four inline
    /// builders so the row has an INIT the virtualization counter can ride,
    /// the `ReadingFlowView` precedent; P-9's split rides along).
    private func postRow(_ entry: Queries.ReadingEntry) -> some View {
        OutlinePostRow(
            session: session, model: model, structure: structure,
            entry: entry, tokens: tokens, gutter: outlineGutter,
            badge: ownershipBadge(entry.postID),
            // VX-303: the row's three open doors (the expanded header's
            // "open ↗", the collapsed card's body and its "open ↗").
            onOpenInWrite: { openInWrite($0) },
            // VX-802: the note-title menu's asks and roads.
            noteDoors: noteDoors, noteRoads: noteRoads,
            // VX-1038: the header's pills and "+".
            tags: cardTags,
            // VX-1080: which one long title may move.
            ticker: titleTicker)
    }
}

#if DEBUG
/// 13c 2A's virtualization pin support (the `ReadingFlowMaterialization`
/// precedent): counts `OutlinePostRow` materializations so the P3 pin can
/// assert the `LazyVStack` defers off-viewport rows. Load-bearing HERE in a
/// way it was not before: posts render OPEN by default now, so an
/// unvirtualized outline would realize a text surface per post in the book.
@MainActor
enum BookOutlineMaterialization {
    static var count = 0
}

// (Ladder R1-10's `BookOutlineFactsReads` counter RETIRED at 13u2 UNIT A2
//  with the thing it counted: the Outline's rows perform no whole-note facts
//  read at all now — the book primes the cards' openings in one bounded read
//  (`BookViewModel`), and `BookCardPreviewReads` beside it counts THOSE. A
//  counter whose incrementer has been deleted is a pin that cannot fail, so
//  it goes rather than standing as reassurance.)

/// The correction round's landing oracle: where every REALIZED Outline
/// anchor (`page-<postID>` · `chapter-<sectionID>`) sits, in the scroll's
/// visible space — `0` is the top of the page. Fed by the same geometry
/// reports the landing's convergence reads, so a pin asserts the landing
/// the user sees, not a scroll request that was merely issued.
@MainActor
enum BookOutlineGeometry {
    // **18k UNIT C4 — EVERY REGISTRATION BELOW NAMES ITS OWNER** (the rule
    // and its reasons: `Core/Views/DebugOracleOwnership.swift`). The owner is
    // the mounted `BookView`'s `oracleOwner` — its rows read it by
    // environment — and a `BookView` leaving releases ONLY its own. Before,
    // the same book in two windows shared every key: the focus door was nil
    // after EITHER window's teardown (its `onDisappear` cleared the book's
    // key), and the navigator answered with the closed window's rectangle —
    // measured red, `DebugOracleTwoWindowTests`. The read names and shapes
    // are unchanged; a pin that used to ASSIGN a reset calls the named door.
    private static var anchorTopStore = OwnedRegistrations<String, CGFloat>()
    private static var rowHeightStore = OwnedRegistrations<String, CGFloat>()
    private static var navigatorFrameStore = OwnedRegistrations<String, CGRect>()
    private static var mastheadTitleLineStore = OwnedRegistrations<String, CGFloat>()
    private static var navigatorChapterRowStore = OwnedRegistrations<String, CGRect>()
    private static var navigatorNoteRowStore = OwnedRegistrations<String, CGRect>()
    private static var navigatorChapterMarkStore = OwnedRegistrations<String, Bool>()
    private static var navigatorNoteMarkStore = OwnedRegistrations<String, Bool>()
    private static var outlinePinLineStore = OwnedRegistrations<String, BookOutlineViewed.Bar>()
    private static var outlinePinFrameStore = OwnedRegistrations<String, CGRect>()
    private static var outlineScrollStore = OwnedRegistrations<String, BookOutlineViewed.Scroll>()
    private static var focusDoorStore = OwnedRegistrations<String, @MainActor (String?) -> Void>()
    private static var openDoorStore = OwnedRegistrations<String, @MainActor (String) -> Void>()
    private static var modeDoorStore = OwnedRegistrations<
        String, @MainActor (BookStructureModel.ViewMode) -> Void>()
    private static var navigatorFollowStore = OwnedRegistrations<String, BookNavigatorFollowState>()
    private static var navigatorPhaseSeamStore = OwnedRegistrations<
        String, @MainActor (ScrollPhase) -> Void>()

    static var anchorTops: [String: CGFloat] { anchorTopStore.current }
    /// **13u2 UNIT A2: each anchor row's CURRENT height**, recorded on the
    /// same report as its top and keyed the same way (the anchor id carries
    /// the post/section id, so this is subject-keyed like `anchorTops` beside
    /// it — never "the row"). What item 18's pin reads: a card whose height
    /// MOVES when its preview read returns is the drift TRACE 2 measured on
    /// the real Sherlock book. The landing's own `landingBox.rowHeights`
    /// below is untouched — that one is a per-landing change LOG, and this is
    /// the current fact.
    static var rowHeights: [String: CGFloat] { rowHeightStore.current }
    /// The pending landing's report sequence (id · top · hop) — what a pin
    /// prints when a landing does not converge. An append-only LOG, so it is
    /// not a registration (18k C4: no owner's teardown can erase another's
    /// lines — SAFE-AS-IS (A)); what C4 adds is the BOUND, the 13u2 UNIT E
    /// `TakeCardGeometry` rule: it used to grow for a DEBUG process's whole
    /// life, pruned only by pins.
    static var trace: [String] = [] {
        didSet { DebugOracleLog.bound(&trace) }
    }
    /// **18d batch 3 (her U-13): what the NAVIGATOR actually drew** — the
    /// column's own rect, and each chapter/note row's rect in the
    /// navigator's own named space. "The chapters have room" and "the
    /// column is the width she dragged" are claims about rectangles, so
    /// the pins read rectangles rather than the constants below.
    /// Keyed by the BOOK's id, and the rows by their own: Swift Testing runs
    /// SUITES in parallel, so a second book mounted in another suite lands in
    /// the same statics — a pin that reads "the navigator" rather than "MY
    /// navigator" is flaky by construction (measured: 4 chapter rows in a
    /// two-chapter book, and a frame from someone else's mount).
    static var navigatorFrames: [String: CGRect] { navigatorFrameStore.current }
    /// **VX-1014 (D-1082-S3) — the masthead TITLE LINE's own laid-out
    /// width** (`BookMastheadTitleLine` — name · search door · trailing
    /// doors), keyed by the book: in the navigator and in the Index column
    /// alike (one masthead, one at a time). "The open field never widens its
    /// column" is a claim about THIS line, so the pins read it rather than the
    /// whole column (whose width any other child can move).
    static var mastheadTitleLines: [String: CGFloat] { mastheadTitleLineStore.current }
    static var navigatorChapterRows: [String: CGRect] { navigatorChapterRowStore.current }
    static var navigatorNoteRows: [String: CGRect] { navigatorNoteRowStore.current }
    /// **VX-562 — what the navigator MARKED**: per chapter row (by section
    /// id) whether it wears the viewed-chapter wash, and per note row (by
    /// post id — a one-note chapter's collapsed row records its note here
    /// too) whether it wears the "you are here" mark. Keyed by the rows' own
    /// ids, as the frames beside them are.
    static var navigatorChapterMarks: [String: Bool] { navigatorChapterMarkStore.current }
    static var navigatorNoteMarks: [String: Bool] { navigatorNoteMarkStore.current }
    /// **VX-562 — the Outline's PINNED line** (VX-724: its bottom bar),
    /// keyed by the book: the two halves it draws, by name
    /// (`BookOutlineViewed.Bar` — leading `position`, trailing `counts`, as
    /// composed, before the voice's case folding) and the bar's rectangle in
    /// the window, so a pin can assert what it says, where it stands, and
    /// that the page's scroll never moves it.
    static var outlinePinLines: [String: BookOutlineViewed.Bar] { outlinePinLineStore.current }
    static var outlinePinFrames: [String: CGRect] { outlinePinFrameStore.current }
    /// **VX-562 r1 — where each mounted Outline's page stands in its scroll**
    /// (viewport, offset, travel — exactly what the follower reads: R-562-A's
    /// on-screen test, R-562-C's release, R-562-D's end clamp), keyed by the
    /// book. So a pin can ask THE RULE over the page's own facts rather than
    /// a second reading of the scroll view.
    static var outlineScrolls: [String: BookOutlineViewed.Scroll] { outlineScrollStore.current }
    /// The round-end Fable pass, MAJOR-1: each mounted book's ONE focus act
    /// (`BookViewModel.focus`), published by the view whose `@State` holds
    /// the model — the only way a pin over the real shell can make a note
    /// live in the Outline. Keyed by the book's id and OWNED by the view
    /// that published it (18k C4): the most recently mounted book answers,
    /// and a book leaving takes only its own door.
    static var focusDoors: [String: @MainActor (String?) -> Void] { focusDoorStore.current }
    /// **VX-303 — each mounted book's ONE open door** (`BookView.openInWrite`,
    /// the act all five of its "open" buttons perform), published for the
    /// focus door's reason: a button's closure is unreachable from a pin, and
    /// the five buttons call this one function with their row's note. Keyed
    /// and owned exactly as the focus door is.
    static var openDoors: [String: @MainActor (String) -> Void] { openDoorStore.current }
    /// **VX-304 — each mounted book's MODE door** (`BookView.switchMode`, the
    /// act the masthead's mode tabs perform — the click-over that CARRIES her
    /// place), published for the focus door's reason: a tab's closure is
    /// unreachable from a pin. Keyed and owned exactly as the focus door is.
    static var modeDoors: [String: @MainActor (BookStructureModel.ViewMode) -> Void] {
        modeDoorStore.current
    }
    /// **VX-646 — each mounted navigator's follow, as it stands** (following
    /// or paused, the highlighted row's id, its frame in the list's visible
    /// space, the list's height), keyed by the book — so a pin asks "is the
    /// highlighted row in view" of the list's own facts.
    static var navigatorFollows: [String: BookNavigatorFollowState] { navigatorFollowStore.current }
    /// **VX-646 — each mounted navigator's phase seam**: feeds a scroll
    /// PHASE to its follow exactly as `onScrollPhaseChange` does (a pin's
    /// hand scroll; the test host posts no wheel events — U8).
    static var navigatorPhaseSeams: [String: @MainActor (ScrollPhase) -> Void] {
        navigatorPhaseSeamStore.current
    }

    // MARK: - The writes (each names its owner)

    static func recordAnchor(_ anchorID: String, top: CGFloat, height: CGFloat, owner: UUID) {
        anchorTopStore.publish(top, for: anchorID, owner: owner)
        rowHeightStore.publish(height, for: anchorID, owner: owner)
    }

    static func recordNavigator(_ readingID: String, _ frame: CGRect, owner: UUID) {
        navigatorFrameStore.publish(frame, for: readingID, owner: owner)
    }

    static func recordMastheadTitleLine(_ readingID: String, _ width: CGFloat, owner: UUID) {
        mastheadTitleLineStore.publish(width, for: readingID, owner: owner)
    }

    static func recordNavigatorRow(_ id: String, chapter: Bool, _ frame: CGRect, owner: UUID) {
        if chapter {
            navigatorChapterRowStore.publish(frame, for: id, owner: owner)
        } else {
            navigatorNoteRowStore.publish(frame, for: id, owner: owner)
        }
    }

    static func recordNavigatorMark(_ id: String, chapter: Bool, marked: Bool, owner: UUID) {
        if chapter {
            navigatorChapterMarkStore.publish(marked, for: id, owner: owner)
        } else {
            navigatorNoteMarkStore.publish(marked, for: id, owner: owner)
        }
    }

    static func recordOutlinePin(_ readingID: String, bar: BookOutlineViewed.Bar, owner: UUID) {
        outlinePinLineStore.publish(bar, for: readingID, owner: owner)
    }

    static func recordOutlinePinFrame(_ readingID: String, _ frame: CGRect, owner: UUID) {
        outlinePinFrameStore.publish(frame, for: readingID, owner: owner)
    }

    static func recordOutlineScroll(
        _ readingID: String, _ scroll: BookOutlineViewed.Scroll, owner: UUID
    ) {
        outlineScrollStore.publish(scroll, for: readingID, owner: owner)
    }

    static func publishFocusDoor(
        _ readingID: String, owner: UUID, _ door: @escaping @MainActor (String?) -> Void
    ) {
        focusDoorStore.publish(door, for: readingID, owner: owner)
    }

    static func publishOpenDoor(
        _ readingID: String, owner: UUID, _ door: @escaping @MainActor (String) -> Void
    ) {
        openDoorStore.publish(door, for: readingID, owner: owner)
    }

    static func publishModeDoor(
        _ readingID: String, owner: UUID,
        _ door: @escaping @MainActor (BookStructureModel.ViewMode) -> Void
    ) {
        modeDoorStore.publish(door, for: readingID, owner: owner)
    }

    static func recordNavigatorFollow(
        _ readingID: String, _ state: BookNavigatorFollowState, owner: UUID
    ) {
        navigatorFollowStore.publish(state, for: readingID, owner: owner)
    }

    static func publishNavigatorPhaseSeam(
        _ readingID: String, owner: UUID, _ seam: @escaping @MainActor (ScrollPhase) -> Void
    ) {
        navigatorPhaseSeamStore.publish(seam, for: readingID, owner: owner)
    }

    /// A `BookView` leaving: its own registrations, every one, and nothing
    /// another window's book still answers for.
    static func release(owner: UUID) {
        anchorTopStore.release(owner: owner)
        rowHeightStore.release(owner: owner)
        navigatorFrameStore.release(owner: owner)
        mastheadTitleLineStore.release(owner: owner)
        navigatorChapterRowStore.release(owner: owner)
        navigatorNoteRowStore.release(owner: owner)
        navigatorChapterMarkStore.release(owner: owner)
        navigatorNoteMarkStore.release(owner: owner)
        outlinePinLineStore.release(owner: owner)
        outlinePinFrameStore.release(owner: owner)
        outlineScrollStore.release(owner: owner)
        focusDoorStore.release(owner: owner)
        openDoorStore.release(owner: owner)
        modeDoorStore.release(owner: owner)
        navigatorFollowStore.release(owner: owner)
        navigatorPhaseSeamStore.release(owner: owner)
        // VX-291: the Outline's fold controls' frames.
        BookFoldGeometry.release(owner: owner)
        // The VX-1101 ladder's R1-4: the masthead's title line and mode row
        // (VX-1106), the List's pane and panel (VX-1105) and the tags switch's
        // last drawing (VX-1103) — each registered under this book's name.
        BookMastheadProbe.release(owner: owner)
        BookListPanelProbe.release(owner: owner)
        BookTagsSwitchProbe.release(owner: owner)
        // VX-1111: the List's row tops and its switch row's frame.
        BookListProbe.release(owner: owner)
    }

    // MARK: - A pin's doors (unconditional — a pin owns nothing)

    static func resetNavigator() {
        navigatorFrameStore.forgetAll()
        mastheadTitleLineStore.forgetAll()
        navigatorChapterRowStore.forgetAll()
        navigatorNoteRowStore.forgetAll()
        navigatorChapterMarkStore.forgetAll()
        navigatorNoteMarkStore.forgetAll()
        navigatorFollowStore.forgetAll()
    }

    /// VX-562: the pinned line's oracle, for a pin starting clean.
    static func forgetOutlinePins() {
        outlinePinLineStore.forgetAll()
        outlinePinFrameStore.forgetAll()
        outlineScrollStore.forgetAll()
    }

    static func forgetAnchorTops() { anchorTopStore.forgetAll() }

    static func forgetRowHeights() { rowHeightStore.forgetAll() }

    static func forgetFocusDoor(_ readingID: String) { focusDoorStore.forget(readingID) }

    static func forgetOpenDoor(_ readingID: String) { openDoorStore.forget(readingID) }

    static func forgetModeDoor(_ readingID: String) { modeDoorStore.forget(readingID) }
}
#endif

/// **THE NAVIGATOR'S ROOM** (18d batch 3, her U-13: *"the chapters feel too
/// tightly clustered and the panel with the chapter names should also be
/// draggable to be a bit bigger"*).
///
/// The pitch numbers take the SIDEBAR's as their reference — the mockup's
/// `.sb-row` grammar, 5 px of padding around a 13 pt line, which
/// `SidebarLayout.generousRowHeight`/`compactRowHeight` round to 30 and 24 —
/// and the group gap is the mockup's own `.sb-group { margin-bottom: 20px }`.
/// They are stated HERE rather than read from `SidebarLayout` deliberately:
/// the sidebar's numbers are a pitch that COMPRESSES with its column's
/// height, and this column never compresses, so the two are the same value
/// for the same reason and not one truth two places read (a change to the
/// sidebar's compression must not silently retune the book's navigator).
nonisolated enum BookNavigatorLayout {
    /// One posture for every book, like `readModeOutlineShown` — the width
    /// she settles on is how she wants to read books, not a fact about one.
    static let widthKey = "bookNavigatorWidth"
    static let space = "book-navigator"
    /// Where it starts: exactly the slab's shipped width, so nothing moves
    /// until she drags it.
    static let idealWidth: CGFloat = 190
    static let minimumWidth: CGFloat = 190
    /// The navigator's own padding on each side (its content's `.padding`).
    static let contentInset: CGFloat = 12
    /// **VX-1106 — the masthead's own spacing**, between its title line, its
    /// mode row and the lines under them — the navigator column's spacing
    /// (`BookView.navigator`), and the masthead's in EVERY host since it is
    /// one view (`BookView.bookMasthead`), so the row stands at one height
    /// under the title line in every mode, the Index column's included.
    static let mastheadSpacing: CGFloat = 6
    /// **VX-1091 — the floor the column is given in a voice**: the shipped
    /// floor, read through the one rule (`BookNavigatorFloor`) with the mode
    /// row's stable tab width in that voice (`BookMastheadStableWidths.tabs`).
    static func minimumWidth(tabs: CGFloat) -> CGFloat {
        BookNavigatorFloor.width(tabs: tabs, shipped: minimumWidth, inset: contentInset)
    }
    /// *"a bit bigger"* — a chapter list dragged half the window wide is not
    /// a chapter list; the note's panels keep the brain's own 640.
    static let maximumWidth: CGFloat = 360
    static let chapterRowHeight: CGFloat = 30
    /// Ledger row 14: the chapter row's "+" — its hit width at the row's end.
    static let chapterDoorRoom: CGFloat = 18
    static let noteRowHeight: CGFloat = 24
    /// Inside a group the rows touch — a chapter and its notes belong
    /// together, and their own pitches carry the air.
    static let rowSpacing: CGFloat = 1
    /// Between groups: the mockup's group gap.
    static let groupSpacing: CGFloat = 20
    /// **VX-562 — how far the viewed chapter's wash reaches past its row**
    /// on each side: the sidebar's own selected-row inset (`.sb-row.sel` — a
    /// wash with air around the words, never a band flush with them), given
    /// without moving the row's text (the list's scroll makes the room).
    static let washBleed: CGFloat = 6
    /// **VX-562 — the viewed chapter's mark: a FILL behind the row, its name
    /// in ink** — the sidebar's own selected-row grammar (a fill with air
    /// around the words, the selected title in ink), quieter than a
    /// selection's marker.
    ///
    /// **Ladder round 1, finding 8 (walk 2, Study dark):** the batch's mark
    /// was the selected-row wash at the masthead popover's resting strength
    /// (`QuietFill.rest`, wash × 0.55) — measured RGB (10,12,14) on the black
    /// room, 1.07:1, *"at normal viewing … does not read as a highlight"*.
    /// Study's wash is already a translucent accent (12–13 %) and Terminal
    /// light's is 1.06:1 at full strength, so no strength of the wash reads
    /// in all four. The fill is the voice's ACCENT at `viewedChapterFill-
    /// Strength`: ≈1.33–1.39:1 against the room in Terminal and Study, light
    /// and dark, and ≥1.25:1 under every palette (the dark room stays black —
    /// a small tinted tile in the navigator, never a band across the room).
    /// The name turns to INK on it: the accent-coloured name on an accent
    /// fill falls under the palette layer's own selected-row floor (4.5:1 —
    /// `PaletteDerivation`, "selected-row ink on the wash"); ink clears it
    /// everywhere. Token-only, no literal colour; pinned by token maths
    /// (`BookOutlineViewedTests`).
    static let viewedChapterFillStrength: Double = 0.22

    /// The viewed chapter's fill, as a token composition (see above).
    @MainActor static func viewedChapterFill(_ tokens: VoiceTokens) -> Color {
        tokens.accent.opacity(viewedChapterFillStrength)
    }

    /// The viewed chapter's name ink: INK on the fill, the voice's accent
    /// otherwise (every chapter name's shipped colour).
    @MainActor static func chapterNameInk(_ tokens: VoiceTokens, viewed: Bool) -> Color {
        viewed ? tokens.ink : tokens.accent
    }
}

private extension View {
    /// A navigator row's rect, for the DEBUG oracle only (the
    /// `outlineAnchor` pattern: the reporter lives at the row, and the app
    /// build carries nothing).
    @ViewBuilder func navigatorRowFrame(_ id: String, chapter: Bool) -> some View {
        #if DEBUG
        self.modifier(NavigatorRowProbe(id: id, chapter: chapter))
        #else
        self
        #endif
    }
}

#if DEBUG
/// 18k C4: a modifier rather than a bare `onGeometryChange`, because it must
/// READ its owning book from the environment (`TakeCardGeometryProbe`'s own
/// reason) — the row's rectangle is that book's, and goes when it does.
private struct NavigatorRowProbe: ViewModifier {
    let id: String
    let chapter: Bool
    @Environment(\.debugOracleOwner) private var owner

    func body(content: Content) -> some View {
        content.onGeometryChange(for: CGRect.self) {
            $0.frame(in: .named(BookNavigatorLayout.space))
        } action: { frame in
            BookOutlineGeometry.recordNavigatorRow(
                id, chapter: chapter, frame, owner: owner ?? DebugOracleOwner.unowned)
        }
    }
}
#endif

// MARK: - VX-562 — the navigator's marks, each drawn by its own small view

/// **The voice's "you are here" glyph** — the `›` (Terminal; Study's marker
/// is empty and draws nothing), in the accent, bold: the navigator's shipped
/// marker, unchanged, named once for the two labels below.
private struct NavigatorMarker: View {
    let tokens: VoiceTokens

    var body: some View {
        Text(tokens.selectionMarker.trimmingCharacters(in: .whitespaces))
            .font(tokens.small.weight(.bold))
            .foregroundStyle(tokens.accent)
    }
}

/// **A navigator NOTE row's label** — the marker and the title in the
/// mark's ink (`BookNavigatorMark.note`: in Outline and Read the note the page
/// is SHOWING — VX-645 — and in the spread and Index the shipped rule).
///
/// Its OWN view so the mark is read in its own body: a viewed-pair change —
/// every note boundary a scroll crosses — re-renders these labels and
/// nothing else, never the book's whole body with its Outline column
/// (P-8: invalidation ∝ what changed). Each mode reads only the facts its
/// mark is made of: Outline and Read never read the focus (ladder round 1,
/// finding 7 — a focus change re-rendered every label for a mark that
/// ignores it), the spread and Index never read a viewed note, and the
/// spread's pages are read only in the spread.
private struct NavigatorNoteLabel: View {
    let model: BookViewModel
    let mode: BookStructureModel.ViewMode
    /// VX-645: Read's face decides which follower it reads.
    let readForm: BookStructureModel.ReadForm
    let entry: Queries.ReadingEntry
    let tokens: VoiceTokens
    /// VX-646: the list's follow — this row reports its frame while it is
    /// the highlighted row.
    let follow: BookNavigatorFollowMemory

    var body: some View {
        // Each mode's own facts only (ladder round 1, finding 7): Outline and
        // Read their viewed note (VX-645 — `navigatorViewedPair`); the spread
        // its pages and the focus for the MARK, its left page for the follow;
        // Index the focus (its navigator is hidden — nothing follows).
        let follows = mode == .outline || mode == .read || mode == .list
        let viewed = mode == .index
            ? .nothingViewed
            : model.navigatorViewedPair(mode: mode, readForm: readForm, chapterOf: { _ in nil })
        let marked = BookNavigatorMark.note(
            mode: mode, postID: entry.postID,
            focusedPostID: follows ? nil : model.focusedPostID,
            viewedPostID: follows ? viewed.postID : nil,
            spreadPostIDs: mode == .spread ? model.spreadEntries.map(\.postID) : [])
        HStack(spacing: 2) {
            if marked, !tokens.selectionMarker.isEmpty {
                NavigatorMarker(tokens: tokens)
            }
            Text(outlineEntryTitle(entry))
                .font(tokens.small)
                .foregroundStyle(marked ? tokens.ink : tokens.muted)
                .lineLimit(1)
            // VX-803 (A-808-12 (i)): a pinned note's muted pin — the table of
            // contents says why it leads its group.
            PinMark(pinned: entry.pinned, tokens: tokens)
        }
        .modifier(NavigatorFollowReport(
            memory: follow, rowID: BookNavigatorFollow.noteRowID(entry.postID),
            active: BookNavigatorFollow.followsNoteRow(entry.postID, viewed: viewed)))
        #if DEBUG
        .modifier(NavigatorMarkProbe(id: entry.postID, chapter: false, marked: marked))
        #endif
    }
}

/// **A navigator CHAPTER row's label** — the grip, the name, a one-note
/// chapter's note marker (row 8: that row IS the note's row, so it wears the
/// note's mark), and in Outline the viewed chapter's mark behind the whole
/// row (`BookNavigatorMark.chapter`): the accent fill with the name in ink
/// (`BookNavigatorLayout.viewedChapterFill` — ladder round 1, finding 8). It
/// owns the row's frame so the fill covers the row, and reaches `washBleed`
/// past it on each side (the sidebar's selected-row grammar) without moving
/// a word. Its own view for the note label's reason, reading only its
/// mode's facts.
private struct NavigatorChapterLabel: View {
    let model: BookViewModel
    /// VX-645: the grouping's chapter attribution, for the discrete pages'
    /// viewed chapter (`BookStructureModel.chapterID(of:)`).
    let structure: BookStructureModel
    let mode: BookStructureModel.ViewMode
    let readForm: BookStructureModel.ReadForm
    /// The row's key in the chapter namespace — a chapter's section id, or
    /// (VX-1037) a lane's `BookLanes.key` — and the name it shows.
    let rowKey: String
    let name: String
    let collapsedNote: Queries.ReadingEntry?
    let tokens: VoiceTokens
    /// VX-646: the list's follow (the note label's reason).
    let follow: BookNavigatorFollowMemory
    /// Ledger row 14: the room the chapter's "+" takes at the row's trailing
    /// end (0 where no door draws), so a long name truncates before it.
    var trailingRoom: CGFloat = 0
    /// VX-1037 (L-4): a lane row shows no grip (lanes are reordered in the
    /// gathering's settings, never dragged here) and wears its count —
    /// "monday 2" (mockup-1 frame 2; the empty lane's 0 too).
    var showsGrip = true
    var count: Int? = nil
    /// VX-1109: a one-tag lane's row names its tag in the tag's chosen ink;
    /// nil — every chapter row, every other lane — keeps the shipped ink.
    var nameInk: Color? = nil

    var body: some View {
        // VX-645: every mode but Index has a viewed pair now — Outline's and
        // Read ▸ Scroll's followers, Read ▸ Pages' shown note, the spread's
        // left page (A-648-8).
        let viewed = mode == .index
            ? .nothingViewed
            : model.navigatorViewedPair(
                mode: mode, readForm: readForm, chapterOf: { postID in
                    // VX-1037: the discrete pages' viewed note names its LANE
                    // where a chapter would stand (its entry's resolved lane —
                    // one lookup over the window, for the one note shown).
                    structure.chapterID(of: postID) ?? (structure.lanesActive
                        ? model.entries.first { $0.postID == postID }?.laneIndex.map(BookLanes.key)
                        : nil)
                })
        let follows = mode == .outline || mode == .read || mode == .list
        let noteMarked = collapsedNote.map { note in
            BookNavigatorMark.note(
                mode: mode, postID: note.postID,
                focusedPostID: follows ? nil : model.focusedPostID,
                viewedPostID: viewed.postID,
                spreadPostIDs: mode == .spread ? model.spreadEntries.map(\.postID) : [])
        } ?? false
        let washed = BookNavigatorMark.chapter(
            mode: mode, sectionID: rowKey, viewedSectionID: viewed.sectionID)
        HStack(spacing: 4) {
            if showsGrip {
                Text("⠿")
                    .font(tokens.small)
                    .foregroundStyle(tokens.faint)
            }
            if noteMarked, !tokens.selectionMarker.isEmpty {
                NavigatorMarker(tokens: tokens)
            }
            Text(tokens.chromeLabel(name))
                .font(tokens.small.weight(.semibold))
                .foregroundStyle(nameInk ?? BookNavigatorLayout.chapterNameInk(tokens, viewed: washed))
                .lineLimit(1)
            if let count {
                Text("\(count)")
                    .font(tokens.small)
                    .foregroundStyle(tokens.faint)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .padding(.trailing, trailingRoom)
        .frame(
            maxWidth: .infinity,
            minHeight: BookNavigatorLayout.chapterRowHeight,
            alignment: .leading)
        .background {
            if washed {
                RoundedRectangle(cornerRadius: 6)
                    .fill(BookNavigatorLayout.viewedChapterFill(tokens))
                    .padding(.horizontal, -BookNavigatorLayout.washBleed)
            }
        }
        // VX-646: the row's whole frame, while it is the highlighted row.
        .modifier(NavigatorFollowReport(
            memory: follow, rowID: BookNavigatorFollow.chapterRowID(rowKey),
            active: BookNavigatorFollow.followsChapterRow(
                rowKey, collapsedNote: collapsedNote?.postID, viewed: viewed)))
        #if DEBUG
        .modifier(NavigatorMarkProbe(id: rowKey, chapter: true, marked: washed))
        .modifier(NavigatorMarkProbe(
            id: collapsedNote?.postID, chapter: false, marked: noteMarked))
        #endif
    }
}

#if DEBUG
/// **What the navigator MARKED, as a test oracle** (VX-562 — the
/// `NavigatorRowProbe` shape: it reads its owning book from the environment
/// and registers under that name). Recorded on appear and on every change of
/// the mark — a mark changes no geometry, so the row probe never hears it.
/// A nil id records nothing (a chapter row with no collapsed note).
private struct NavigatorMarkProbe: ViewModifier {
    let id: String?
    let chapter: Bool
    let marked: Bool
    @Environment(\.debugOracleOwner) private var owner

    func body(content: Content) -> some View {
        content
            .onAppear { record() }
            .onChange(of: marked) { _, _ in record() }
    }

    private func record() {
        guard let id else { return }
        BookOutlineGeometry.recordNavigatorMark(
            id, chapter: chapter, marked: marked, owner: owner ?? DebugOracleOwner.unowned)
    }
}
#endif

// MARK: - VX-562 / VX-724 — the Outline's pinned nav info, a bottom bar

/// **The bar that stays at the foot of the Outline while the page scrolls**
/// — her beta ask (*"the navigation info (number of chapters and notes)
/// stays fixed at the top while scrolling"*), widened by her improvements
/// note (*"show during scroll what # note you're in, maybe what chapter
/// you're in"*); its FIXED half stands, and its at-the-top half she moved
/// (VX-724, R-724-1: *"please just move it to the bottom bar of the book
/// view, instead of the top. also, I would change it so that the
/// information that isn't changing is to the right, separated"*).
///
/// - **Where:** a sibling BELOW the page's scroll view (`BookView.body`'s
///   `.outline` stack), never inside it — the landings measure every anchor's
///   top in the scroll's own space, and chrome in the content would move
///   them all. It runs the pane's width — a bottom bar, not a line caged to
///   the prose column (PROVISIONAL P-724-1).
/// - **What:** LEADING, the position words for the viewed pair through the
///   one wording brain (`BookOutlineViewed.positionLine` →
///   `NoteBoxCopy.viewedLine`; the chapter only where chapters govern,
///   PROVISIONAL P-562-4), nothing at rest; TRAILING, separated, the book's
///   count line — kind + extent at a glance (batch 12), moved out of the
///   scrolling title block (PROVISIONAL P-562-3 — no duplication). Both
///   halves say ONE note total (`BookOutlineViewed.bar` — ladder round 1,
///   finding 3: the window's floor, "300+", in both). Muted, the chrome's
///   small face; neither half ever wraps (P-8) — under width pressure the
///   POSITION wins and the counts truncate (PROVISIONAL P-724-2: the
///   position is the half she reads while scrolling).
/// - **Cost:** its own view, so a viewed-pair change re-renders this bar and
///   the navigator's marks, never the page. The rows are read only while a
///   pair is viewed.
private struct OutlineBottomBar: View {
    let readingID: String
    let model: BookViewModel
    let structure: BookStructureModel
    /// The book's set-aside notes (the archived line's count) — the count
    /// line's last piece.
    let archivedCount: Int
    let tokens: VoiceTokens
    /// VX-1084: the pair the bar's position names — nil, the Outline's viewed
    /// pair (as shipped); the List hands its selected note's.
    var pair: BookOutlineViewed.Pair? = nil
    /// VX-1084: whether the Outline's DEBUG bar oracles record this bar (the
    /// List's copy records nothing there — they are the Outline's).
    var records = true
    #if DEBUG
    @Environment(\.debugOracleOwner) private var owner
    #endif

    var body: some View {
        let pair = pair ?? model.viewedOutlinePair
        let bar = BookOutlineViewed.bar(
            gathering: structure.reading?.kind == .gathering,
            chapters: structure.sections.count, archived: archivedCount,
            total: BookOutlineViewed.NoteTotal(
                count: model.entries.count, isAtLeast: model.truncated),
            pair: pair,
            // The rows are read only while a pair is viewed (the position's
            // ordinal and chapter name); at rest the bar is the counts alone.
            rows: pair == .nothingViewed
                ? [] : BookView.outlineRows(structure: structure, entries: model.entries),
            // VX-1037: a laned gathering names its lane, and "unfiled", as a
            // chaptered book names its chapter.
            chaptered: structure.chaptersActive || structure.lanesActive,
            filtered: model.viewFilter != nil)
        HStack(spacing: 0) {
            Text(tokens.chromeLabel(bar.position))
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
                .truncationMode(.tail)
                .layoutPriority(1)
            // Separated (her word): the halves never touch, however narrow.
            Spacer(minLength: 16)
            Text(tokens.chromeLabel(bar.counts))
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 6)
        // The page's edge, drawn: the archived line's hairline idiom, now on
        // the bar's TOP edge — the page's foot.
        .overlay(alignment: .top) {
            Rectangle()
                .fill(tokens.line)
                .frame(height: 1)
        }
        #if DEBUG
        .onAppear { if records { record(bar) } }
        .onChange(of: bar) { _, new in if records { record(new) } }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
            guard records else { return }
            BookOutlineGeometry.recordOutlinePinFrame(
                readingID, frame, owner: owner ?? DebugOracleOwner.unowned)
        }
        #endif
    }

    #if DEBUG
    private func record(_ bar: BookOutlineViewed.Bar) {
        BookOutlineGeometry.recordOutlinePin(
            readingID, bar: bar, owner: owner ?? DebugOracleOwner.unowned)
    }
    #endif
}

/// What an Outline anchor reports: where its top sits in the scroll's
/// visible space, and how tall the row is (the landing converges on the
/// first; the DEBUG trace names the growing row by the second).
nonisolated private struct OutlineAnchorGeometry: Equatable, Sendable {
    var top: CGFloat
    var height: CGFloat
}

/// **VX-562 r1 — what the Outline's scroll says about the page**, read by
/// its one scroll-geometry observer: the column's content height (the
/// landing's re-arm, row 53 — unchanged) and where the page stands in its
/// scroll, measured from the page's top whatever the insets (the read
/// face's `ReadScrollFacts` arithmetic): `offset` 0 at rest, `travel` the
/// maximum offset (0 when the column fits the page).
nonisolated struct OutlineScrollFacts: Equatable, Sendable {
    var contentHeight: CGFloat = 0
    var offset: CGFloat = 0
    var travel: CGFloat = 0

    init(contentHeight: CGFloat = 0, offset: CGFloat = 0, travel: CGFloat = 0) {
        self.contentHeight = contentHeight
        self.offset = offset
        self.travel = travel
    }

    init(_ geometry: ScrollGeometry) {
        self.init(
            rawOffset: geometry.contentOffset.y,
            contentHeight: geometry.contentSize.height,
            containerHeight: geometry.containerSize.height,
            insetTop: geometry.contentInsets.top,
            insetBottom: geometry.contentInsets.bottom)
    }

    /// The TRACE WALK's measured fact (2026-10-27, the record's §TRACE WALK):
    /// at the page's true bottom the RAW offset stops at exactly
    /// content − container (1983 = 2792 − 809 on the walked book) while the
    /// 40-pt bottom inset — the app's bottom bar — reports in
    /// `ScrollGeometry.contentInsets` without ever becoming scrollable room
    /// on macOS. So `travel` is the REACHABLE maximum of the derived offset,
    /// and `insetBottom` deliberately plays no part (it is a parameter so the
    /// geometry init hands over the whole fact set and the revert recipe is
    /// one edit). The inset-extended travel left the end clamp 40 pt out of
    /// reach forever — walk 4's dead clamp.
    init(rawOffset: CGFloat, contentHeight: CGFloat, containerHeight: CGFloat,
         insetTop: CGFloat, insetBottom: CGFloat) {
        self.contentHeight = contentHeight
        offset = rawOffset + insetTop
        travel = max(contentHeight - containerHeight + insetTop, 0)
    }
}

// (VX-1102's page probe and its act — `BookPageScrollProbe`, `BookPageScroll`
// — live in `BookPageScroll.swift` since VX-1098 gave them a second host, Read
// ▸ Scroll's flow.)

private extension View {
    /// An Outline row's landing anchor, at the LAZY STACK's level: the id
    /// the scroll reader lands on, and the geometry report the landing
    /// converges on (`BookView.outlineAnchorMoved`). At the row, not inside
    /// it — an unrealized lazy row's inner views do not exist yet, so an id
    /// on the card or the header was invisible to `scrollTo` until the row
    /// happened to be on screen (row 47's "the page did not move").
    ///
    /// **13u2b UNIT 1:** this is now the EXPANDED rows' anchor only — a small
    /// row carries the same report inside `OutlineRunRow`, where one
    /// observation serves the landing, the height learning and the near/far
    /// decision at once.
    func outlineAnchor(_ id: String, in book: BookView, _ proxy: ScrollViewProxy) -> some View {
        self
            .id(id)
            .onGeometryChange(for: OutlineAnchorGeometry.self) { geometry in
                let frame = geometry.frame(in: .named(BookView.outlineSpace))
                return OutlineAnchorGeometry(top: frame.minY, height: frame.height)
            } action: { geometry in
                book.outlineAnchorMoved(id, top: geometry.top, height: geometry.height, proxy)
            }
    }
}

/// **One small row of Outline's column (13u2b UNIT 1): real near the
/// viewport, a manifest-height placeholder far from it — and its landing
/// anchor either way.**
///
/// This is the row-53 virtualization the expanded notes have shipped since
/// the Act 10 correction round, extended downward to the headings and cards,
/// and it is here for a measured reason rather than for symmetry. The runs
/// used to be `LazyVStack`s, and a lazy container answers "how tall is a row
/// I have not realized" with the AVERAGE of the ones it has — so arriving at
/// a landing target de-realized the rows above it, the column shrank ~70 pt
/// above the target, and the page slid off the thing it had just landed on
/// (the plan's UNIT 1 RECORD has the trace and the probe: thirteen hops, four
/// seconds, and `top = 0` is not a fixpoint of such a column). A height the
/// column ASSERTS cannot do that.
///
/// **What it is NOT:** it is not the closed "one row scale per lazy run"
/// road. The expanded notes — and therefore the ONE live editor — keep their
/// exact identity and position as direct children of the column (P-3's
/// fence); only runs of headings and collapsed cards change form, and no
/// liveness mechanism is touched. Anchors are kept on every row, realized or
/// not, so `scrollTo(id:)` is unchanged and no landing pin's mechanism moves.
private struct OutlineRunRow<Content: View>: View {
    let anchorID: String
    let shape: BookOutlineHeights.Shape
    let book: BookView
    let model: BookViewModel
    let proxy: ScrollViewProxy
    @ViewBuilder let content: () -> Content
    /// Starts false so a far row never draws real content for one frame; the
    /// row's own first geometry report decides (`OutlinePostRow`'s rule).
    @State private var near = false

    var body: some View {
        Group {
            if near {
                content()
            } else {
                Color.clear.frame(height: model.outlineRowHeight(anchorID, shape: shape))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .id(anchorID)
        // ONE geometry report, three readers — the landing converges on the
        // top, the manifest learns the height, and the row decides near or
        // far. The band's rule is `NearBand`'s, shared with
        // `NearViewportObserver` rather than copied: at the window's 300-note
        // cap a second observer per row would be 400 more of them, and P-8 is
        // this phase's spine.
        .onGeometryChange(for: OutlineAnchorGeometry.self) { geometry in
            let frame = geometry.frame(in: .named(BookView.outlineSpace))
            return OutlineAnchorGeometry(top: frame.minY, height: frame.height)
        } action: { geometry in
            if near { model.learnOutlineRowHeight(anchorID, shape: shape, height: geometry.height) }
            book.outlineAnchorMoved(
                anchorID, top: geometry.top, height: geometry.height, proxy)
            let distance = NearBand.distance(
                top: geometry.top, height: geometry.height, margin: BookView.runRowNearMargin)
            guard let becomesNear = NearBand.decide(
                distance: distance, near: near, margin: BookView.runRowNearMargin)
            else { return }
            // On the next turn, as `NearViewportObserver` does (a harmless
            // hop, kept; its doc corrects the reason once given for it).
            DispatchQueue.main.async { near = becomesNear }
        }
    }
}

/// One post in Outline: batch 12's card until it is deliberately expanded,
/// and then its prose (read-cheap, or THE one live editor when focused).
///
/// Her #43(a) ruling (13d batch 1) put the CARD back as the default here —
/// 2A's open-by-default was PROVISIONAL and she overturned it; `expand` is
/// the deliberate act (the model tracks the EXPANDED set). Either way it is
/// pure view state — never in-place text folding inside a live TK2 editor
/// (TEXTKIT2 §3; AppSpec §12).
///
/// 13b 3E (D1): expansion + focus live on the MODEL — ONE authority. The
/// focused post is expanded because `focus` insists, and `collapse`
/// releases focus, so the old force-expand disjunct is gone.
private struct OutlinePostRow: View {
    let session: AppSession
    let model: BookViewModel
    let structure: BookStructureModel
    let entry: Queries.ReadingEntry
    let tokens: VoiceTokens
    /// 13u3 UNIT A1: the Outline's prose placement, handed down from the
    /// pane that knows its own width (`BookView.outlineGutter`).
    let gutter: ProseGutter
    /// 13i-c U4 (§6): the badge this row wears, or nil — decided by the book
    /// (`BookView.ownershipBadge`), drawn beside the title.
    let badge: OwnershipBadgeFace.Badge?
    /// VX-303: the book's ONE open door (`BookView.openInWrite`) — this row's
    /// expanded header, its collapsed card's body and that card's "open ↗"
    /// all call it with the row's note.
    let onOpenInWrite: (String) -> Void
    /// VX-802 (A-878-1): the note-title menu's asks (hosted by the book) and
    /// its roads beyond the book — the header's and the card's right-click.
    let noteDoors: BookNoteTitleDoors
    let noteRoads: BookNoteRoads
    /// VX-1038 (T-1/T-3): the book's tags — the header's pills and "+", drawn
    /// while the book's switch shows tags (nil: a harness mount, no pills).
    let tags: BookCardTagsModel?
    /// VX-1080 (T-2): the book's one title arbiter — which ONE long title may
    /// move (nil: a harness mount; titles rest).
    let ticker: BookTitleTickerModel?

    init(
        session: AppSession, model: BookViewModel, structure: BookStructureModel,
        entry: Queries.ReadingEntry, tokens: VoiceTokens, gutter: ProseGutter,
        badge: OwnershipBadgeFace.Badge? = nil,
        onOpenInWrite: @escaping (String) -> Void = { _ in },
        noteDoors: BookNoteTitleDoors = BookNoteTitleDoors(),
        noteRoads: BookNoteRoads = BookNoteRoads(),
        tags: BookCardTagsModel? = nil,
        ticker: BookTitleTickerModel? = nil
    ) {
        self.session = session
        self.model = model
        self.structure = structure
        self.entry = entry
        self.tokens = tokens
        self.gutter = gutter
        self.badge = badge
        self.onOpenInWrite = onOpenInWrite
        self.noteDoors = noteDoors
        self.noteRoads = noteRoads
        self.tags = tags
        self.ticker = ticker
    }

    /// VX-1038 (T-1): where the pills' own row starts — the title's leading
    /// edge, past the fold disclosure and the header's spacing.
    static let titleIndent = BookFoldDisclosure.footprint.width + 6

    /// The header's pills and "+" (nothing while the book hides tags).
    @ViewBuilder
    private var headerPills: some View {
        if let tags {
            BookCardPills(
                session: session, tags: tags, postID: entry.postID,
                wingID: structure.reading?.wingId ?? "", tokens: tokens)
        }
    }

    /// Row 53: is this row near the viewport? An EXPANDED row far from it
    /// renders a placeholder of its remembered height instead of its text
    /// surface — the book's own virtualization of the heavy unit, now that
    /// expanded rows stand outside the lazy containers. Starts false so a
    /// far row never mounts a surface for one frame; the row's first
    /// geometry report decides.
    @State private var nearViewport = false
    /// How far beyond the viewport (in points, above and below) a row still
    /// counts as near — generous, so a surface is realized before it
    /// scrolls into view and released well after it leaves.
    private static let nearMargin: CGFloat = 2500
    /// The placeholder height for an expanded note the column has never
    /// measured (expanded far away, by "expand all"); it corrects when the
    /// row nears the viewport.
    private static let unmeasuredSurfaceHeight: CGFloat = 800

    /// 13f W11: this row's drop indicator (a chapter or a post is hovering).
    @State private var dropTargeted = false

    /// VX-75: whether the live editor mounted in this row has drawn its note
    /// at its real height. Until it has, the read surface stays mounted under
    /// it and the editor stays invisible, so a click into editing never shows
    /// an empty note while the editor's first projection is on its way.
    @State private var liveShowing = false

    /// VX-82 — the INVERSE swap's flag: whether the CURRENTLY mounted read
    /// surface has drawn the note at its real height (`ReadPostView.
    /// onShowing`; reset when that surface leaves). On leaving edit mode the
    /// fresh read surface mounts empty and fills asynchronously, so the
    /// outgoing editor HOLDS — mounted, visible, inert — exactly until this
    /// flips, the mirror of what `liveShowing` does for the forward swap.
    /// Every condition reads row `@State` already correct in the body
    /// evaluation that acts on it, so no `onChange` ordering is involved.
    @State private var readShowing = false

    /// The card's preview — **the BOOK's, in hand before this row's first
    /// frame** (13u2 UNIT A2, item 18). It used to be this row's own `@State`,
    /// filled by a `.task` that rendered the WHOLE note; the card therefore
    /// grew from 46 pt to 103 pt whenever that read happened to return, which
    /// on the real Sherlock book meant 854 pt of column drift AFTER a landing
    /// had already arrived — her *"stutter … once I've already arrived"* and
    /// the second, separate hop that followed it. The model primes every
    /// entry's opening words in one bounded read as the entries arrive
    /// (`BookViewModel.adopt`), so there is no moment at which this row knows
    /// less than it will know.
    private var excerpt: String { model.cardPreview(entry.postID) }

    var body: some View {
        Group {
            if model.isExpanded(entry.postID) {
                // ONE expanded shape for both states (VX-75). The focused
                // note's live editor and the read-cheap surface used to be two
                // separate branches, so focusing dismantled the read surface
                // at once while the editor was still born empty — every frame
                // until its first projection showed a blank row (her "whole
                // screen text disappears"). In one ZStack the read surface
                // keeps its identity across the focus flip and is released
                // only once the editor has drawn the note at its real height.
                // P-3 holds: the read surface is never live, and there is
                // still exactly one live editor.
                let isLive = model.liveFocusedPostID == entry.postID
                VStack(alignment: .leading, spacing: 6) {
                    // The HEADER is the handle, not the prose: an expanded
                    // post shows a text surface, and a drag over it would
                    // fight selection. 18d batch 1 (U-10/U-17): the focused
                    // note's editor renders NO bar here — its doors are in the
                    // sidebar's note box — so the row is the prose at Write's
                    // measure and nothing else.
                    postHeader
                        .bookDropRow(self, targeted: $dropTargeted, tokens: tokens)
                        .frame(maxWidth: BookView.proseColumn, alignment: .leading)
                        // VX-1038: the "+" field's suggestions hang over the
                        // note's text below the header.
                        .zIndex(1)
                    // VX-91: `nearViewport` alone left the clicked far
                    // story's row a placeholder until the scroll ARRIVED —
                    // the title-alone-over-blank beat. The row she is on
                    // her way to pre-mounts (`outlineRowPreMounts`: focused
                    // or the reveal's target, with a width-matched memory
                    // so the reservation holds the column's geometry).
                    if nearViewport || model.outlineRowPreMounts(entry.postID) {
                        ZStack(alignment: .topLeading) {
                            if !(isLive && liveShowing) {
                                StableSurface(
                                    known: model.rememberedSurfaceSize(entry.postID),
                                    followsShrinks: false,
                                    settled: { model.persistSurfaceSize(entry.postID) },
                                    remember: { model.rememberSurfaceSize(entry.postID, $0) }
                                ) {
                                    ReadPostView(
                                        session: session, postID: entry.postID,
                                        gutter: gutter,
                                        onFocusRequest: { offset in
                                            model.focus(entry.postID, caret: offset)
                                        },
                                        onBadgeTap: { blockID in
                                            // Interpretation 1 (PROVISIONAL): focus
                                            // FIRST, then the fan panel opens on the
                                            // one live surface.
                                            model.focus(entry.postID, fanBlock: blockID)
                                        },
                                        onShowing: { readShowing = true })
                                }
                                .id("read-\(entry.postID)")
                                .onAppear { materialized() }
                                .onDisappear { readShowing = false }
                            }
                            // VX-82: `isLive` alone unmounted the editor the
                            // instant focus left, while the fresh read surface
                            // above was still empty — a reserved-height blank
                            // beat ∝ the story (her "that pause is noticable").
                            // The editor now lingers — visible, no hit testing,
                            // never first responder — until that surface has
                            // drawn the note (`readShowing`), the exact mirror
                            // of the forward swap's hold. A re-click during the
                            // beat finds it still mounted: instant return.
                            if isLive || (liveShowing && !readShowing) {
                                StableSurface(
                                    known: model.rememberedSurfaceSize(entry.postID),
                                    followsShrinks: true,
                                    // 18d batch 4 (U-12): the settle is the ONE
                                    // occasion this note's remembered length
                                    // reaches the disk — the memory itself takes
                                    // every geometry report, and a live editor
                                    // reports on every keystroke.
                                    settled: { model.persistSurfaceSize(entry.postID) },
                                    remember: { model.rememberSurfaceSize(entry.postID, $0) }
                                ) {
                                    EditorView(
                                        session: session, postID: entry.postID, inline: true,
                                        caretSeed: model.caretSeed,
                                        caretSeedIsHers: model.caretSeedIsHers,
                                        // VX-630: the carry back from the Index.
                                        caretBlockSeed: model.caretBlockSeed,
                                        fanSeed: model.fanSeed,
                                        barPlacement: .inSidebarBox,
                                        gutter: gutter,
                                        onLiveShowing: { liveShowing = true })
                                }
                                .id(entry.postID)
                                .opacity(liveShowing ? 1 : 0)
                                // VX-82: no hit testing while lingering — a
                                // click during the beat falls through to the
                                // read surface's own focus-request road.
                                .allowsHitTesting(isLive && liveShowing)
                                .onAppear { materialized() }
                                .onDisappear { liveShowing = false }
                            }
                        }
                    } else {
                        surfacePlaceholder
                    }
                }
                .frame(maxWidth: BookView.proseColumn, alignment: .leading)
                .padding(.bottom, 26)
                .modifier(NearViewportObserver(near: $nearViewport, margin: Self.nearMargin, space: BookView.outlineSpace))
            } else {
                collapsedPostCard
                    .bookDropRow(self, targeted: $dropTargeted, tokens: tokens)
                    .frame(maxWidth: BookView.proseColumn, alignment: .leading)
                    .padding(.bottom, 2)
                    .onAppear { materialized() }
            }
        }
        // (13u2 UNIT A2 — THE PER-ROW READ IS GONE. What stood here was a
        //  `.task` that rendered the WHOLE note to get the card's forty
        //  words, once per realized row, keyed so that a row collapsing later
        //  re-read. Ladder R1-10 had already narrowed it to collapsed rows
        //  because "expand all" on Sherlock otherwise read twelve full
        //  stories for nothing rendered — the narrowing was right and the
        //  read was still the wrong shape twice over: it cost ∝ the note's
        //  text (0.24 → 16 ms as a note grows; the bounded read is a flat
        //  0.16), and it delivered the card's HEIGHT late, which is item 18.
        //  The book now primes every entry's opening in ONE bounded read as
        //  the entries arrive, and the freshness the task's id used to buy —
        //  a re-read when a note closes — rides `BookViewModel.collapse`.)
    }

    /// The far expanded row's stand-in: exactly the surface's remembered
    /// height (so the column's geometry is what it will be when the row
    /// nears), or the unmeasured fallback.
    /// **What this reads, and what it deliberately does NOT check (18d batch
    /// 4).** The memory is now persisted, so this — the FAR row's stand-in,
    /// and therefore the height an expanded note holds in the first frames
    /// after a relaunch — can stand on a record written at another window
    /// width. It does so on purpose. The record's TYPOGRAPHY is checked for
    /// it (`SurfaceSizeMemory.size` refuses a record stamped under another
    /// voice, so a Study launch falls back to the unmeasured height), but its
    /// WIDTH is not, because a placeholder is a GUESS and a note's height
    /// measured at 696 pt is a far better guess for the same note at 500 pt
    /// than `unmeasuredSurfaceHeight` — off by the width ratio rather than by
    /// twenty-five times. The place a wrong width must never be believed is
    /// the RESERVATION, and `StableSurface.reserved` refuses it there
    /// (`stableSurfaceWidthTolerance`, ladder R1-1 — pinned twice, once on a
    /// persisted record). The reading flow makes the same split for the same
    /// reason through one brain (`FlowHeightEstimate.honestHeight`, R2-1 — the
    /// rule its story row calls, and since 18l-b U4 the manifest's own
    /// precedence over `FlowHeightEstimate.storyInput`), where it has an
    /// estimate to fall back to and the Outline has none.
    /// **13u2b UNIT 1 — and the ESTIMATE arm arrived here.** The order is
    /// now remembered-at-this-width → the lengths estimate → a remembered
    /// size from another width → the unmeasured constant
    /// (`BookViewModel.outlineSurfaceHeight` states each step's reason). The
    /// paragraph above still holds for the third step, which is the one it
    /// was written about; what changed is that a width her memories were NOT
    /// taken at now falls to an estimate built from this note's own block
    /// lengths instead of straight to 800 pt — the case the architectural
    /// trace measured at 20,848 pt of first-aim error. 18d's per-width
    /// refusal in `StableSurface.reserved` is untouched: covering that case
    /// is exactly what this arm is for.
    private var surfacePlaceholder: some View {
        Color.clear.frame(height: model.outlineSurfaceHeight(entry.postID))
    }

    /// 13c 2A's virtualization count (`BookOutlineMaterialization`): a row
    /// counts when it renders REAL content — a card, or an expanded note's
    /// text surface — never a far row's placeholder (row 53 moved the count
    /// from the row's init: expanded rows now stand outside the lazy
    /// containers, so the init runs for every one of them; the P3 fact the
    /// pin guards is how many SURFACES exist).
    private func materialized() {
        #if DEBUG
        BookOutlineMaterialization.count += 1
        #endif
    }

    // (The gutter's details view RETIRED at 18d batch 1 with the gutter
    //  itself — U-17. The takes fact it carried is a fact about a NOTE, and
    //  the note box's second state says it for whichever note the book is
    //  pointing at, beside its words, its blocks and its two stamps. One
    //  place, more facts, and no rail reserved down the right of every card.)

    /// **VX-1037 (L-5, R-1036-6) — the one quiet "also:" mark**: in a laned
    /// gathering, the LATER lanes this note also matches (the assembly's own
    /// `alsoLanes`, named by the headings read) — "also: thursday". Nothing
    /// elsewhere; never drawn twice (a note files once and wears this once).
    @ViewBuilder
    private var alsoMark: some View {
        if structure.lanesActive,
           let line = BookLanes.alsoLine(BookLanes.alsoNames(entry, lanes: structure.lanes)) {
            Text(tokens.chromeLabel(line))
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
                .fixedSize()
                .help(BookLanesCopy.alsoHelp)
        }
    }

    /// 13f W11 — the row's own drag/drop contract, shared by both forms
    /// (collapsed card and expanded header) through `bookDropRow`.
    fileprivate var dragPayload: String {
        // VX-1037: a laned gathering also records the note in flight, so the
        // lane headings light only where its move can work.
        structure.postDragPayload(entry.postID)
    }

    /// VX-1037: whether a drop on this row would act (the false-offer rule).
    fileprivate var dropLights: Bool {
        structure.dropLights(.post(entry.postID), entries: model.entries)
    }

    fileprivate func accept(_ items: [String]) -> Bool {
        structure.acceptDrop(
            items, chapter: .post(entry.postID), post: .post(entry.postID),
            entries: model.entries, viewOrder: model.viewOrder)
    }

    /// The post's heading in the book's own voice (13c 2A): the title reads
    /// as a title; the doors — collapse, and out into the full editor —
    /// recede to quiet chrome beside it, because this is a page she writes
    /// on, not a catalog row.
    private var postHeader: some View {
        // VX-1038 (T-1, the round-2 mockup's frame 1): ONE header line — the
        // title and its doors lead; the note's pills trail at the far right,
        // wrapping there when many, or taking their own row under a title that
        // fills the line (`BookCardHeaderLine`).
        BookCardHeaderLine(ownRowIndent: Self.titleIndent) {
            HStack(spacing: 6) {
                // 13b 3E (D1): the ONE collapse door — it releases focus too,
                // so collapsing the post you're typing in actually collapses it.
                // VX-291: the card's ▸ and this ▾ are ONE control (the 22-pt
                // target, grown outward).
                BookFoldDisclosure(
                    tokens: tokens, folded: false, help: "Collapse this note back to its card",
                    probeKey: "header-\(entry.postID)"
                ) { model.collapse(entry.postID) }
                // VX-1080 (T-2 / R-1036-35): one line, "…" at rest; the radio
                // ticker under the pointer or on the live note, one at a time.
                BookNoteTitle(
                    title: outlineEntryTitle(entry), postID: entry.postID,
                    ticker: ticker, live: model.liveFocusedPostID)
                    .font(tokens.heading)
                    .foregroundStyle(tokens.ink)
                // VX-1037 (L-5, R-1036-6): the one quiet "also:" mark — the
                // later lanes this note also matches, never drawn twice.
                alsoMark
                if let date = entry.entryDate {
                    Text(date)
                        .font(tokens.small)
                        .foregroundStyle(tokens.muted)
                        .lineLimit(1)
                        .fixedSize()
                }
                if let badge {
                    // P-8: the badge is a one-line label (the owned-by words
                    // carry their own limit inside; the shared mark is a glyph).
                    OwnershipBadgeView(tokens: tokens, badge: badge, postID: entry.postID)
                        .lineLimit(1)
                        .fixedSize()
                }
                // Sitting 9 batch 7: the door OUT of the book into the post's
                // full editor (modes, takes, lenses — everything). VX-303: the
                // book's ONE open door, carrying her place in this note.
                Button(tokens.chromeLabel("open ↗")) { onOpenInWrite(entry.postID) }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                .help("Open this note in the full editor (Write · Takes · Lenses · …)")
                .lineLimit(1)
                .fixedSize()
            }
            .bookCardHeaderRole(.lead)
            headerPills
        }
        .padding(.top, 10)
        // VX-1080: the pointer on the header claims the ticker for its title.
        .onHover { ticker?.pointer(entry.postID, isOn: $0) }
        // (The `page-<id>` landing anchor moved to the ROW, at the lazy
        // stack's level — `BookView.outlineAnchor`; the correction round.)
        // VX-802 (A-878-1): the note-title menu.
        .contextMenu {
            BookNoteTitleMenu(
                structure: structure, postID: entry.postID, title: entry.displayTitle,
                pinned: entry.pinned, doors: noteDoors, roads: noteRoads,
                currentLane: BookStructureModel.destination(of: entry))
        }
    }

    // (postBody's two branches were inlined into `body` at wave 2c — the
    // focused branch is still THE one live editor, P3 by construction (a
    // single focused id via `liveFocusedPostID`, 13f batch 4's mount rule);
    // its bar now rides the gutter through `barPlacement: .side`.)

    /// The collapsed card (batch 12's ruling — and, since her #43(a) ruling
    /// at the 13c walk, this surface's DEFAULT form again). 13b 3E
    /// (N22): the card BODY opens the post in the full editor; the ▸
    /// disclosure unfolds it in place. Each target does what it looks like.
    private var collapsedPostCard: some View {
        // VX-303: the card's body is the book's ONE open door too. A collapsed
        // card's note is never the live one (focus implies expansion), so this
        // door opens plainly — `BookOpenDoor`'s nothing-live arm.
        Button {
            onOpenInWrite(entry.postID)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                // VX-1038 (T-1): the card's header line — the title leads,
                // "open ↗" stands at the far end, and the note's pills sit just
                // before it (wrapping there, or on their own row under a title
                // that fills the line — `BookCardHeaderLine`).
                BookCardHeaderLine(ownRowIndent: Self.titleIndent) {
                    HStack(spacing: 6) {
                        // VX-291 (her "that one little triangle could stand to
                        // just be a bit bigger"): a 22-pt target grown OUTWARD —
                        // the card lays out what it always did, so its learned
                        // height holds, and a near miss no longer opens the note.
                        BookFoldDisclosure(
                            tokens: tokens, folded: true,
                            help: "Unfold this note in place — write in it right here",
                            probeKey: "card-\(entry.postID)"
                        ) { model.expand(entry.postID) }
                        // VX-1080 (T-2 / R-1036-35): one line, "…" at rest;
                        // the ticker under the pointer, one title at a time.
                        BookNoteTitle(
                            title: outlineEntryTitle(entry), postID: entry.postID,
                            ticker: ticker, live: model.liveFocusedPostID)
                            .font(tokens.body.weight(.semibold))
                            .foregroundStyle(tokens.ink)
                        // VX-1037 (L-5): "also: thursday", on the title line.
                        alsoMark
                        if let date = entry.entryDate {
                            Text(date)
                                .font(tokens.small)
                                .foregroundStyle(tokens.muted)
                                .lineLimit(1)
                                .fixedSize()
                        }
                        // 13i-c U4 (§6): the badge family, beside the title.
                        if let badge {
                            // P-8: a one-line label, as the header's badge.
                            OwnershipBadgeView(tokens: tokens, badge: badge, postID: entry.postID)
                                .lineLimit(1)
                                .fixedSize()
                        }
                    }
                    .bookCardHeaderRole(.lead)
                    headerPills
                    Button(tokens.chromeLabel("open ↗")) { onOpenInWrite(entry.postID) }
                    .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .primary))
                    .help("Open this note in the full editor (Write · Takes · Lenses · …)")
                    .lineLimit(1)
                    .fixedSize()
                    .bookCardHeaderRole(.trailing)
                }
                // The "+" field's suggestions hang over the excerpt below.
                .zIndex(1)
                // Wave 2c (W8-5): the excerpt stays on the card, and the
                // note's facts are not under it. They were in the details
                // gutter to the right until 18d batch 1 retired it (U-17);
                // the sidebar's note box carries them now, for whichever
                // note the book is pointing at.
                if !excerpt.isEmpty {
                    Text(excerpt)
                        .font(tokens.body)
                        .foregroundStyle(tokens.ink)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tokens.card)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(tokens.line, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // VX-1080: the pointer on the card claims the ticker for its title.
        .onHover { ticker?.pointer(entry.postID, isOn: $0) }
        // 13i-c U4 walk (W-2): the card's hover carries its badge's sentence.
        .help(OwnershipBadgeCopy.rowHelp(
            "Click to open this note in the full editor; ▸ unfolds it here", badge: badge))
        // VX-802 (A-878-1): the note-title menu.
        .contextMenu {
            BookNoteTitleMenu(
                structure: structure, postID: entry.postID, title: entry.displayTitle,
                pinned: entry.pinned, doors: noteDoors, roads: noteRoads,
                currentLane: BookStructureModel.destination(of: entry))
        }
        // 13s-b U2: step 3 points at the first story's card (the card's body
        // IS the door into the note's own page).
        .tourAnchor(.outlineCard(entry.postID), cornerRadius: 10)
    }
}

private extension View {
    /// 13f W11 — one modifier, both of an outline row's forms: the row drags
    /// (its post) and receives (a chapter snapping to the nearest boundary,
    /// or another post filing into this one's chapter). The insertion bar is
    /// the same grammar the chapter drag has used since R19.
    func bookDropRow(
        _ row: OutlinePostRow, targeted: Binding<Bool>, tokens: VoiceTokens
    ) -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .draggable(row.dragPayload)
            .dropDestination(for: String.self) { items, _ in
                row.accept(items)
            } isTargeted: { targeted.wrappedValue = $0 }
            .overlay(alignment: .top) {
                // VX-1037: in a laned gathering the bar draws only where the
                // drop would act (`dropLights` — the false-offer rule).
                if targeted.wrappedValue, row.dropLights {
                    Rectangle().fill(tokens.ring).frame(height: 2)
                }
            }
    }
}

// (VX-802: `outlineChapterMenu` — the note rows' chapter-filing menu — grew
// into the book views' NOTE-TITLE menu, `BookNoteTitleMenu`, in its own file:
// its structure pair unchanged, the note's own doors beside it — A-878-1. VX-803's
// Pin to Top / Unpin rides that structure group, beside Move to Chapter —
// A-808-12 (h).)

/// A reading entry's display title — shared by every book surface's rows.
/// 13g batch 7 (R6-3): the ONE display brain — title, else the note's
/// date. Kept as a named helper only so the call sites read the same.
private func outlineEntryTitle(_ entry: Queries.ReadingEntry) -> String {
    entry.displayTitle
}

// (PostCardExcerpt was absorbed into OutlinePostRow at wave 2c; since 18d
// batch 1 retired the gutter (U-17) the one fetch serves the card's excerpt
// alone, at the same per-realized-row cadence.)

// (13i-c U3: `BookSettingsSheet` — the navigator's settings leg, R43 — moved
// to its own file, `BookSettingsSheet.swift`, when it grew the Collecting and
// State sections; P-9.)

// MARK: - The navigator's note-row door (R-cor-17; ladder fix 2, R2-10)

/// ONE door behind every navigator NOTE row — and the collapsed one-note
/// chapter row, which is that note's row (row 8): the act is decided by
/// the pure brain (`BookOutlineRows.navigatorNoteRowAct`) and PERFORMED
/// here on the two models, so a pin can drive it without a window and the
/// two Buttons cannot drift (P-1's one-declaration rule). Her ruling
/// R-cor-17 (2026-09-02): in Read — Scroll and Pages — the row lands the
/// read page at that story and the navigator never leaves Read; Outline
/// keeps opening the note for editing.
@MainActor
enum BookNavigatorDoor {
    static func noteRowClicked(
        _ entry: Queries.ReadingEntry, model: BookViewModel, structure: BookStructureModel
    ) {
        switch BookOutlineRows.navigatorNoteRowAct(mode: structure.mode, readForm: structure.readForm) {
        case .openTheNote:
            openTheNote(entry, model: model, structure: structure)
        case .showOnSpread:
            // 13b 4F: show the post read-cheap; a post already on the
            // spread stays where it is (13c 2B).
            model.showPost(entry.postID)
        case .turnThePages:
            // 13c 2C: the paged reader follows the book's focus to the
            // story's first page — the road the chapter row takes there.
            model.focus(entry.postID)
        case .landTheFlow:
            // Batch B's row 50 road: the flow consumes the reveal and lands
            // the story (its chapter's heading when it opens the chapter).
            model.requestReveal(entry.postID)
        case .showInList:
            // VX-1084: List takes the reveal — the row selected and brought
            // into view, as her click on it would select it.
            model.requestReveal(entry.postID)
        }
    }

    /// Outline's act (rows 7/23/47): focus + reveal, landed by Outline
    /// whether the card is on screen or unrealized far below.
    static func openTheNote(
        _ entry: Queries.ReadingEntry, model: BookViewModel, structure: BookStructureModel
    ) {
        structure.mode = .outline
        model.focus(entry.postID)
        model.requestReveal(entry.postID)
    }
}

/// **VX-563 — ⌘↑ / ⌘↓'s act** (A-648-6; the rule is `BookNoteStep`'s, pure).
/// One step from the mode's VIEWED note through the mode's own page order —
/// the order that mode renders: Outline's rows and Read ▸ Scroll's flow (the
/// chapters' grouping when chapters are on), the spread's and Read ▸ Pages'
/// leaves (the book's entries). The landing is the navigator's note-row act
/// for the mode, except Outline's, which is REVEAL-ONLY (A-648-6 (3) — never
/// the focus that mounts a live editor and would take the keyboard from the
/// next press). Separate from `BookNavigatorDoor` so the navigator's click
/// keeps its own acts exactly.
@MainActor
enum BookNoteStepDoor {
    /// The mode's page order, as post ids.
    static func order(structure: BookStructureModel, entries: [Queries.ReadingEntry]) -> [String] {
        switch (structure.mode, structure.readForm) {
        case (.outline, _), (.read, .flow):
            let grouped = structure.chaptersActive
                ? structure.grouped(entries: entries).flatMap(\.entries)
                : entries
            return grouped.map(\.postID)
        case (.spread, _), (.read, .pages):
            return entries.map(\.postID)
        case (.index, _), (.list, _):
            return []
        }
    }

    /// The seam's facts, read from what the book's surfaces already report.
    static func facts(model: BookViewModel) -> BookNoteStep.Facts {
        BookNoteStep.Facts(
            outlineViewed: model.viewedOutlinePair.postID,
            spreadLeft: model.leftPage?.postID,
            pagedShown: model.pagedAnchorPostID,
            // VX-645 (A-648-6 (2)): the follow brain's viewed note.
            flowViewed: model.viewedFlowPair.postID)
    }

    /// One press: lands the neighbour, or says the book's end as a refusal.
    /// Returns whether the key was used (false only for a book with no notes,
    /// or a mode that never steps).
    @discardableResult
    static func step(
        _ direction: BookNoteStep.Direction, model: BookViewModel, structure: BookStructureModel,
        status: StatusCenter
    ) -> Bool {
        guard BookNoteStep.steps(in: structure.mode) else { return false }
        let order = order(structure: structure, entries: model.entries)
        let viewed = BookNoteStep.viewedNote(
            mode: structure.mode, readForm: structure.readForm, facts: facts(model: model), order: order)
        guard let outcome = BookNoteStep.step(direction, from: viewed, order: order) else { return false }
        if let words = BookNoteStep.words(for: outcome) {
            status.refuse(words)
            return true
        }
        if case .land(let postID) = outcome {
            land(postID, model: model, structure: structure)
        }
        return true
    }

    /// The landing per mode.
    static func land(_ postID: String, model: BookViewModel, structure: BookStructureModel) {
        switch (structure.mode, structure.readForm) {
        case (.outline, _):
            // REVEAL-ONLY (A-648-6 (3)): Outline's landing puts the note at the
            // top and its follower adopts it at the landing's start (VX-562), so
            // the next press steps on from here; focus — the live editor — is
            // left exactly as it was.
            model.requestReveal(postID)
        case (.spread, _):
            // The note becomes the LEFT page: one note further, never the leaf
            // (two) — the navigator's `showPost` would leave a note already on
            // the spread where it is, which a step must not do.
            if let index = model.entries.firstIndex(where: { $0.postID == postID }) {
                model.openSpread(leftIndex: index)
            }
        case (.read, .pages):
            // The paged reader follows the book's focus to the story's first
            // page — the navigator's `.turnThePages`.
            model.focus(postID)
        case (.read, .flow):
            // The flow consumes the reveal and lands the story — the
            // navigator's `.landTheFlow`; the flow's follower adopts the
            // landing's target at its start (VX-645), so the next press steps
            // on from it.
            model.requestReveal(postID)
        case (.index, _), (.list, _):
            break
        }
    }
}

/// **The book view's own words** (13i-d U6 — the vocabulary sweep), pure and
/// static so the pins read the sentences the faces draw.
nonisolated enum BookViewCopy {
    /// The masthead's count line: the kind, chapters, notes and the
    /// set-aside count. "gathering", never "smart book" (the sitting record
    /// §1 — "smart" retired app-wide, §14); singular where one (KnownIssues
    /// row 111 — "1 chapters"). 13i-d U4's honest counts kept as built: the
    /// archived count rides only when there is one.
    ///
    /// VX-562 r1 (finding 3): `notesAreAtLeast` — the book's WINDOW is hiding
    /// later notes, so the count is a floor ("300+ notes"), the same total
    /// the Outline bar's "note N of 300+" says (`BookOutlineViewed.bar`
    /// feeds both halves from one value).
    static func metaLine(
        gathering: Bool, chapters: Int, notes: Int, notesAreAtLeast: Bool = false, archived: Int
    ) -> String {
        var parts: [String] = [gathering ? "gathering" : "book"]
        if chapters > 0 { parts.append("\(chapters) chapter\(chapters == 1 ? "" : "s")") }
        if notesAreAtLeast {
            parts.append("\(notes)+ notes")
        } else {
            parts.append("\(notes) note\(notes == 1 ? "" : "s")")
        }
        if archived > 0 { parts.append(ArchivedLineCopy.line(count: archived)) }
        return parts.joined(separator: " \u{00B7} ")
    }

    // (VX-724: `outlinePinLine` — the joiner that put the position words
    // after this count line in one sentence above the Outline — is RETIRED.
    // The two now stand at the two ends of the Outline's bottom bar
    // (`BookOutlineViewed.bar`), so nothing joins them.)

    // (VX-217, her ruling 2026-10-13: the gathering's navigator FOOTER —
    // "gathering — it shows every note its rule matches and holds none of
    // them. A note comes and goes with its tags and its star." — is RETIRED:
    // "we don't need that info here, it's in the field guide if they care and
    // it looks cluttered. the bottom of a book and the bottom of a gathering
    // should look the same." The truth it carried is the field guide's
    // gathering lesson.)
}

// MARK: - VX-553 — THE BOOK FOOT'S ORDER (data, so a pin can read it)

/// One door at a book's navigator foot. A GATHERING's foot draws only the
/// planner's note door (`.newNote` → `GatheringNoteDoor`) — VX-616 retired its
/// "+ new chapter" (the bind offer in a chapter's clothes).
nonisolated enum BookFootDoor: Hashable, Sendable {
    case newChapter, newEntry, newNote, restoreChapter
}

/// **The book foot's doors, in order** (VX-553, the VX-439 run — A-439-5;
/// her words: "'restore deleted chapter' can NOT be in between new note and
/// new chapter at the bottom of a book — that's so annoying, def the wrong
/// place for it"). The two everyday mints stand side by side — "+ new
/// chapter", then "+ new entry" on a journal-trait book or "+ new note" on
/// any other (neither on a FINISHED book, Round 3's rule) — and the recovery
/// door, drawn only while a deleted chapter waits, comes AFTER them, set
/// apart by `recoveryGap`. The surface has no overflow or settings door that
/// holds chapter acts, so "after, set apart" is its existing idiom (the
/// implementer's pick A-439-5 asked for).
nonisolated enum BookFootDoors {
    /// The extra space above the recovery door — the foot's own row gap
    /// doubled, enough to read as a second group without a rule line.
    static let recoveryGap: CGFloat = 6

    static func book(
        journalTrait: Bool, finished: Bool, hasDeletedChapters: Bool
    ) -> [BookFootDoor] {
        var doors: [BookFootDoor] = [.newChapter]
        if !finished { doors.append(journalTrait ? .newEntry : .newNote) }
        if hasDeletedChapters { doors.append(.restoreChapter) }
        return doors
    }

    /// **A GATHERING's foot** (VX-616 — her ruling 2026-10-28, "agree with
    /// removing the button"): the note door alone, always drawn (it greys
    /// where a note can't land — R-VX214-3). No chapter door: a gathering
    /// holds no notes, so it has no chapters; binding is asked for by name in
    /// the row menu ("Bind into a Book…") or earned by a hand-drag's teaching
    /// offer. No restore door either: a gathering refuses sections.
    static func gathering() -> [BookFootDoor] {
        [.newNote]
    }
}

// MARK: - VX-1036 P7 — a mint in Read lands live

/// **Which book modes a mint door turns to the Outline** (the VX-1036 run,
/// batch 2 — ledger row 15): READ, a mode with no live editor of its own (A43 —
/// Read is read-only), so its doors' notes arrive live on the Outline instead
/// of shown on the page — and, since batch 3, LIST, the other (VX-1084: rows
/// only, no editor; N-1's letter, "every mint door ends with the new note on
/// the page, live" — PROVISIONAL P-1036-B3-2) — and, since the run's ladder
/// (round 1, R1-3), the INDEX: it makes a note live only by a BLOCK landing
/// (`pendingLanding` → its pane's `takePendingLiveBlock`), and a note born in a
/// book has no block yet (`newPostInReading` mints the note alone; the
/// Outline's editor holds an empty note as its open tail, the Index's pane has
/// nothing to go live on), so a mint there was selected, never live. Outline
/// and the spread land a minted note their own way (batch 1's arrival).
enum BookReadMint {
    static func turnsToOutline(_ mode: BookStructureModel.ViewMode) -> Bool {
        mode == .read || mode == .list || mode == .index
    }
}

// MARK: - VX-1039 — a chapter's own "+" (N-2)

/// **The chapter door's words** (VX-1039, her R-1036-8): the registry's verb
/// and refusal note (`.newNoteInChapter`, P-1) and the heading door's hover.
/// Its refusals while drawn are the operations layer's own (a full book, a
/// chapter deleted meanwhile — `ReadingsViewModel.message`, the book's line);
/// a finished book draws no mint door at all.
nonisolated enum ChapterMintDoorCopy {
    static let verb = "New Note in This Chapter"
    static let unavailableNote =
        "A note is made in a chapter from the \u{201C}+ new note\u{201D} on its heading, in a book that isn\u{2019}t finished."
    static let help = "A new note at the end of this chapter"
    /// The navigator chapter row's door (ledger row 14 — mockup-1 frame 8b's
    /// "a chapter's +"). Its own constant (the VX-1036 ladder's R2-4): it
    /// used to draw the tags header's "+" (`BookCardTagsCopy.plus`), so a
    /// change to one door's glyph would have moved the other's.
    static let plus = "+"
}

/// The shell's one-shot requests a book takes, as ONE value its hook watches
/// (⌥⌘N's mint, VX-1038's tagging act, and the book's row arriving).
struct BookShellRequests: Equatable {
    var mint: UUID?
    var tag: UUID?
    var readingID: String?
}
