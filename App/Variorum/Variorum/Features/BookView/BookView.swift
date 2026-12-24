//
//  BookView.swift
//  Variorum
//
//  The book view: a reading's notes under its mode row — Outline · List ·
//  Index · Book · Read (a finished book opens into Read — R2) — with REAL
//  CHAPTERS on books (R28 — `reading_section` rows, movable) or a
//  gathering's lanes, and the BOOK NAVIGATOR beside them (R43: clicking a
//  note opens it IN the current editor — the inline focus, no context
//  jump). Unfocused notes render read-cheap; exactly one upgrades to the
//  live inline editor (P3).
//

import SwiftUI
import VariorumCore

struct BookView: View {
    /// The navigator's and Outline's note-row CONTEXT MENUS render the
    /// remove/release door — one act, its word the book's.
    static let contextMenuCapabilities: [CapabilityID] = [.removeFromBook]
        // The book view's OWN structure doors — the note rows' "Move to
        // Chapter ▸" and the chapter rows' "Move Chapter Up / Down" are the
        // Book Panel's acts with a second renderer here (the drags are their
        // twins' class).
        + [.fileNoteInChapter, .moveChapterUpInBook, .moveChapterDownInBook]
        // VX-803: the same note-row menus carry Pin to Top /
        // Unpin (the note-title menu's structure group, beside Move to Chapter).
        + [.pinNoteInBook]
        // VX-1037 (L-8): a lane heading's right-click — on the page, the
        // navigator's row and the List's heading (`laneMenu`).
        + [.renameLane, .editLaneRule, .moveLaneUp, .moveLaneDown, .removeLane]
        // VX-802: the note-title menu's note
        // doors — the note rows' grammar (`BookNoteTitleMenu`), a further
        // renderer of each.
        + BookNoteTitleMenuTable.capabilities
    /// The masthead's GEAR is the book's own door into its settings sheet
    /// (the book's one masthead door, P-13id-U3-1).
    static let surfaceCapabilities: [CapabilityID] = [.openBookSettings]
        // The masthead's 🔍 (R-13o-14), the search-within-a-book door.
        + [.searchThisBook]
        // VX-217 — a gathering's "+ new note" (the navigator foot and the
        // Outline flow's end — `GatheringNoteDoor`).
        + [.newNoteInGathering]
        // VX-570: a book's "+ new note" / "+ new entry" (the same two places)
        // — ⌥⌘N's act, its `.surface` renderers.
        + [.newNoteInBook]
        // VX-1039 — a chapter's own "+" on the outline page's chapter heading.
        + [.newNoteInChapter]
        // VX-1037 — a lane's own "+" (its page heading, its navigator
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
    /// The MOUNT rule: whether this book's PANE is focused. Defaults true,
    /// so a call site outside a split reads unchanged.
    var paneFocused: Bool = true
    /// Focusing a post inside an UNFOCUSED pane claims the pane first, so
    /// one click both takes the pane and opens the post.
    var onPaneFocusRequest: (() -> Void)?
    /// THE ASCENT: the shell asks this book to open AT a post (the
    /// membership chip's link). One-shot; the landing itself is the carry's
    /// brain (`BookAnchor`), so the ascent lands in whatever mode the book
    /// opens in, revealed.
    var revealPostID: String?
    /// **The ascent names OUTLINE** (A-292-1): the book
    /// shows its Outline (the tabs' own mode road, `switchMode`; a no-op when
    /// it is there already) before the reveal lands. Only the tour's step-3
    /// reveal names it; every other ascent lands in whatever mode the book
    /// opens in.
    var revealInOutline = false
    var onRevealConsumed: (() -> Void)?
    /// A CHAPTER landing: the shell asks this book to
    /// show a chapter (`show_in_app`'s book target, a receipt's "Open ›").
    /// One-shot; delivered as Outline's own chapter landing (the mode
    /// switches to Outline — the navigator's chapter row's surface — and
    /// `requestChapterReveal` lands it at the top).
    var revealSectionID: String?
    var onRevealSectionConsumed: (() -> Void)?
    /// **⌥⌘N's request** (VX-570; `ShellRouter.
    /// BookMintRequest`'s token): the shell hands it to the book in the
    /// focused pane only; this book takes it once — the SAME act its own foot
    /// door runs (`footMint(for:)`) — and clears it.
    var mintRequest: UUID?
    var onMintRequestConsumed: (() -> Void)?
    /// **The tagging act's request** (`ShellRouter.BookTagRequest`'s token,
    /// ⌘⇧I in a book — VX-1038): this book takes it once — the card "+"
    /// field opens on the note she is on — and clears it.
    var tagRequest: UUID?
    var onTagRequestConsumed: (() -> Void)?
    /// **What this book's sidebar note box shows.** A VALUE and a DOOR,
    /// published upward — the sidebar never constructs or holds this book's
    /// model, and `RootView` composes the box from what arrives here
    /// (CLAUDE.md's composition rule). Only the FOCUSED pane publishes: two
    /// books in a split would otherwise fight over one column.
    /// The publisher's own `readingID` rides every call, INCLUDING the clear
    /// on disappear: SwiftUI mounts the arriving `.id` before it unmounts the
    /// departing one, so an unstamped clear would erase the box the next book
    /// just filled (the `CommandRouter.unregisterDetail` token, one seam over).
    var onNoteBox: ((String, NoteBoxReport?, NoteBoxDoor?) -> Void)?
    /// **This book's mode, for the composition root** (the
    /// onboarding tour's step 11 waits for the book's Read and rings its
    /// Book tab first). Only the FOCUSED pane publishes (`onNoteBox`'s
    /// rule); the publisher's `readingID` rides every call, including the
    /// nil of its departure (the arriving book mounts before the departing
    /// one unmounts). A fact, never a door.
    var onBookMode: ((String, BookStructureModel.ViewMode?) -> Void)?
    /// **Where a search passage lands**, exactly as the Library's does: the
    /// note opens IN WRITE AT ITS BLOCK with the find seed, through the
    /// shell's caret-precise road — composition (`RootView`), never a
    /// sibling's model. nil = no landing road (a test host); the passage then
    /// does nothing.
    ///
    /// **VX-303: the book's five OPEN doors ride this same road**
    /// (`openInWrite`), carrying her caret's block and its offset inside the
    /// block (a search passage names none — its `find` selects the match) and
    /// the mode the note arrives in — one value, `BookOpenDoor.Landing`. A
    /// nil block is a plain note-open.
    var onOpenSearchHit: ((BookOpenDoor.Landing) -> Void)?
    /// VX-802: the note-title menu's roads beyond the book — the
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
    /// The book's DOOR (the Arrivals face's model). Its own model rather
    /// than more of `BookViewModel` (P-9): it observes and judges arrivals and
    /// nothing else; the masthead door opens its review area over the mode's
    /// body (VX-821).
    @State private var arrivals: BookArrivalsModel
    /// The book's ARCHIVED LINE (QUESTIONS #169(a)(1)): its own model
    /// (P-9), the Arrivals line's sibling on the same three hosts.
    @State private var archived: BookArchivedModel
    /// THE BADGE FAMILY's facts for this book's rows: ONE
    /// page-driven observation over the entries the book holds. Injectable
    /// for `model`'s reason (a pin loads it by hand).
    @State private var ownership: OwnershipFactsModel
    /// The Index's GROUPED-BY state:
    /// the masthead's `group ▾` sets it, the Index regroups by it. Its own
    /// model (P-9), remembered per book in a LOCAL store.
    @State private var grouping: BookIndexGroupingModel
    /// SEARCH WITHIN THIS BOOK (R-13o-14): its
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
    /// `initiallyExpanded`: an explicit expand seed. Load-bearing: Outline
    /// opens COLLAPSED (QUESTIONS #43(a)), so a caller (or a pin) that needs
    /// prose on screen must expand what it means to read, exactly as she
    /// does.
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
        onBookDeleted: ((String) -> Void)? = nil,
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
        // `structure` is injectable for the same reason `model` is:
        // a hosted test drives the view MODE from outside, and hosted
        // `.task` appearance callbacks don't fire under the test host.
        let resolvedStructure = structure ?? BookStructureModel(session: session, readingID: readingID)
        // VX-1327: the page leaves when its book is gone, whatever the road.
        if let onBookDeleted { resolvedStructure.onBookDeleted = onBookDeleted }
        _structure = State(initialValue: resolvedStructure)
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
    /// VX-1109: the window's live tag colours (a one-tag lane's headings; a
    /// tag-path heading reads them through `TagNameText`).
    @Environment(\.tagColorBook) private var colorBook
    /// VX-887: the masthead's mode row measures its STABLE widths in the
    /// view's own font context (`BookMastheadStableWidths.row`).
    @Environment(\.fontResolutionContext) private var fontContext
    @State private var newChapterPresented = false
    #if DEBUG
    /// **This book's own name in the DEBUG oracles** (the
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
    /// The settings sheet's "Edit…" door HANDS the rule editor to the book
    /// view and closes itself: the editor's "also tag the N current members"
    /// OFFER is a toast on the window, and a still-open window-modal settings
    /// sheet would block its button until the toast's clock ran out.
    /// `pendingRuleEditor` waits for the settings sheet's dismissal;
    /// `ruleEditor` is the book view's own sheet item.
    @State private var pendingRuleEditor: RuleEditorModel?
    @State private var ruleEditor: RuleEditorModel?
    /// **The Outline PANE's width**, which is the only thing
    /// its text surfaces need that the prose column itself cannot tell them:
    /// how much whitespace stands beside the column. Read from the scroll
    /// view (the pane), written on a real change only, on the next turn (a
    /// harmless hop — `NearViewportObserver`'s doc). Zero until the
    /// first pass, where `outlineGutter` answers `.contained` — the shipped
    /// geometry, so the first frame is unchanged.
    @State private var outlinePaneWidth: CGFloat = 0


    private var tokens: VoiceTokens {
        themeStore?.tokens(for: scheme) ?? .fallback(for: scheme)
    }

    /// Outline's prose column: Write's own measure. The contained
    /// text surfaces carry `inlineSurfaceInset` on each side, so the text
    /// itself lands on exactly `EditorTypography.maxColumnWidth`.
    static let proseColumn =
        EditorTypography.maxColumnWidth + 2 * EditorTypography.inlineSurfaceInset

    /// **THE OUTLINE'S PROSE PLACEMENT** (R-13u-9). The
    /// column above is the CHROME's measure — the masthead, the cards,
    /// the headings all stand on it — but the text surfaces span the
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

    // No right gutter: the note's bar and facts live in the sidebar's note
    // box, so the prose at Write's measure is CENTRED in the pane rather
    // than left-anchored beside dead space.

    var body: some View {
        // **The navigator is the shared LEADING side column**, drawn by
        // `SideColumn` so the boundary carries the drag grammar (`SeamGrip`'s
        // 14-pt grip and resize pointer, our own line in every window state) and
        // the width she chooses is remembered. `shown`: in INDEX the minimal
        // navigator steps aside — the index column IS the outline pane grown up,
        // and it carries the same masthead so no chrome is lost; the minimal pane
        // stays beside every other mode.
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
            // The mode's own body. Nothing wraps it: Outline's prose column claims
            // Write's measure by `layoutPriority` INSIDE this body, and a container
            // of ours around it would take that measure back.
            switch structure.mode {
            case .index:
                BookIndexView(
                    session: session, model: model, structure: structure,
                    archived: archived,
                        masthead: { bookMasthead },
                    ownershipBadge: { ownershipBadge($0) },
                    grouping: grouping,
                    hostsQuietReceipt: quietReceiptHome == .indexColumnFooter,
                    // In Index the answer covers the PANE — the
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
                // The archived line atop the content (zero height when nothing is set
                // aside); the Arrivals door is the masthead's icon (R-17y-1), visible in
                // every mode, Outline included.
                //
                // THE PINNED NAV INFO (VX-562, R-724-1): the chapters and notes counts
                // and the note and chapter she is in, fixed while she scrolls, in a bar
                // at the page's FOOT: a SIBLING below the page, never inside its scroll —
                // every landing measures its anchors' tops in the scroll's own space, and
                // chrome in the content would shift every one of them (the Index's
                // archived-line convention, the same reason).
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
                // tuesday").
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
                // The picker's "Book": the TWO-UP spread — each page a whole
                // scrollable post, the active one editable in Write or the takes stack.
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
                // READ is a PAIR: the vertical infinite scroll, and true book
                // pagination. Neither is editable, which is what keeps Read a place to
                // read rather than a third editor (A43).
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
                            // The scrolled-open door (R-cor-7): a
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
        // VX-563: ⌘↑ / ⌘↓ step to the previous /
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
        // The navigator's rows register under THIS book's name.
        .environment(\.debugOracleOwner, oracleOwner)
        #endif
        // The assembly's ORDER is a task input, so changing the way she is
        // looking restarts the observation rather than re-sorting delivered
        // rows (the window is applied by the query — a post-fetch sort would
        // sort the first N of the OLD order). The in-book FILTER is the same
        // kind of task input (the Index's filter bar narrows the assembly by
        // it, never a re-filter).
        .task(id: model.observationKey) { await model.start() }
        .task { await structure.start() }
        // The badge facts, keyed on WHICH notes the book shows (a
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
        // The pane's focus reaches the book's own focus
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
            // A pane GAINING focus re-speaks this book's note-box word. A READ
            // book's report is nil on BOTH sides of a focus flip, so the
            // `.onChange(of: noteBoxReport)` below never fires for it — and without
            // this publish a Read book gaining focus never says "no box" WHILE
            // focused, leaving RootView's held slot standing a phantom empty box
            // (two finished books in a split, focus returned to the first; VX-143).
            //
            // GAIN ONLY: two panes may legally show the SAME book (the
            // one-note-per-pane rule is notes-only) in different modes, and
            // `adoptNoteBox` decides by book id — a departing Read pane's loss-side
            // nil, landing after the gaining pane's report, would wipe the box under
            // the focused pane. The loss side has nothing to add: editing modes
            // already speak on loss through the report road (the report flips nil),
            // and a Read pane's loss is silent. Published AFTER `model.paneFocused`
            // so the report is computed against the settled pass; `publishNoteBox()`
            // alone — the note-place channel has its own cadence.
            if focused { publishNoteBox() }
            // …and its mode, on the same gain-only rule.
            if focused { onBookMode?(readingID, structure.mode) }
        }
        // Publish this book's note box. `.onAppear`
        // and `.onChange` together, because the box must be right on the
        // book's OPEN and not only after something moves; `.onDisappear`
        // clears it, so a book leaving the pane takes its box with it.
        .onAppear {
            publishNoteBox()
            // The book's mode, for the tour's step 11 (focused only).
            if paneFocused { onBookMode?(readingID, structure.mode) }
            // The book's leaving road (R-18k-6), wired before the
            // first report (the trail starts empty, so the first can leave
            // nothing).
            SavepointOnLeave.wire(book: model, session: session)
            reportNotePlace()
#if DEBUG
            // A pin that mounts the REAL shell has no road to this book's focus
            // (the model is this view's `@State`), so the book publishes its one
            // focus act, keyed by its own id (never a singleton) and under THIS
            // view's own name, so a second window on the same book neither
            // overwrites it nor takes it down on leaving.
            BookOutlineGeometry.publishFocusDoor(readingID, owner: oracleOwner) { model.focus($0) }
            // VX-303: …and its ONE open door, for the same reason.
            BookOutlineGeometry.publishOpenDoor(readingID, owner: oracleOwner) { openInWrite($0) }
            // VX-304: …and its mode tabs' one act (the click-over's carry).
            BookOutlineGeometry.publishModeDoor(readingID, owner: oracleOwner) { switchMode(to: $0) }
            // VX-1148: …and the lane "+"'s one act.
            BookOutlineGeometry.publishLaneMintDoor(readingID, owner: oracleOwner) { lane in
                mint(.gathering, door: .general(onNote: nil), lane: lane)
            }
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
            // The book's mode, for the tour's step 11.
            if paneFocused { onBookMode?(readingID, mode) }
        }
        .onDisappear {
            onNoteBox?(readingID, nil, nil)
            onBookMode?(readingID, nil)
            // The book leaving its pane is a leaving for the
            // note she was in (the pane shows something else, the split
            // closes, another book takes the pane, the window goes).
            model.leaveBook()
#if DEBUG
            // THIS book's registrations — its door, its navigator, its rows'
            // anchors — and nothing another window's book still answers for (a
            // release by reading id would clear the other window's door too;
            // pinned, `DebugOracleTwoWindowTests`).
            BookOutlineGeometry.release(owner: oracleOwner)
#endif
        }
        // The ascent's request, taken once — whether this book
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
        // The chapter landing, taken once (open already or opened by it).
        .onChange(of: revealSectionID) { _, _ in takeChapterRequest() }
        // ⌥⌘N's request (VX-570), taken once — or as soon as the book's row has
        // arrived to choose the act by — and the tagging act's request
        // (VX-1038), the same shape: one hook for both (the body's chain is at
        // the type-checker's limit).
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
        // VX-802: the note-title menu's asks — the ONE rename ask,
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
        // BIND INTO A BOOK, opened here by the teaching offer a hand-drag
        // earns. The item carries its count and the view order she was looking
        // through.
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

    // MARK: - Search within this book (R-13o-14)

    /// The book's answer sheet — the passages land through the shell's road.
    private var searchSheet: some View {
        BookSearchSheet(
            tokens: tokens, model: bookSearch,
            onOpen: { postID, blockID, find in
                onOpenSearchHit?(BookOpenDoor.Landing(postID: postID, blockID: blockID, find: find))
            },
            // VX-1074: a chapter of this book found by its name —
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

    /// **The open book's name, as every face of this view says it** (VX-804
    /// — the masthead, the Outline's page heading, Read ▸ Scroll's title):
    /// the reading row the structure model HOLDS for the view's life
    /// (`BookStructureModel.start()` observes `Queries.reading`), so a
    /// rename — Book Settings', a sync's — repaints the open book in place;
    /// never a copy read once at `start()`. One row, one projection, one
    /// source.
    private var bookName: String { Self.shownName(of: structure.reading) }

    /// The name a book view shows for `reading` (pure — "book" before the
    /// row arrives, the shipped fallback).
    nonisolated static func shownName(of reading: Reading?) -> String {
        reading?.name ?? "book"
    }

    /// **The book's masthead — ONE view** (VX-1106): one stack with its own
    /// spacing makes the masthead the same view in every host, and a host's
    /// padding frames it once. A bare builder of parts would let each host's
    /// stack lay them out as its own children (the navigator's 6-pt stack vs
    /// the Index column padding EACH part), moving the mode row's distance
    /// from the title line between modes.
    private var bookMasthead: some View {
        VStack(alignment: .leading, spacing: BookNavigatorLayout.mastheadSpacing) {
            bookMastheadParts
        }
    }

    /// The masthead's parts — title, the mode tabs, settings, the order
    /// control, the finished chip — ONE definition for the navigator AND the
    /// index column's header, so the two can never disagree about what the
    /// book's header says. The mode control is quiet voiced WORD-TABS, never
    /// the segmented picker (the dated chrome grammar the mockups retire),
    /// and the tabs own their line WHOLE (gear on the title line, labels
    /// `lineLimit(1)` + `fixedSize`): a compressed row wraps the words
    /// mid-letter. The ORDER DIAL shares the tabs' line wherever the width
    /// class says it fits (`BookMastheadModeRow`, VX-887) and drops below
    /// them where it does not; the tabs themselves never compress.
    @ViewBuilder private var bookMastheadParts: some View {
        // The gear rides the TITLE line (which truncates and so always
        // yields), leaving the tab row the column's whole width — in the 190 pt
        // navigator, tabs + gear on one line compressed the labels into
        // mid-word wraps ("outl/ine").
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
            // SEARCH THIS BOOK (R-13o-14): the masthead's right,
            // a magnifying glass at rest, the field only when clicked.
            BookSearchDoor(tokens: tokens, model: bookSearch)
            // THE ARRIVALS DOOR (R-17y-1): the small icon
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
        // The title line's OWN laid-out width, for the DEBUG oracle
        // (`BookOutlineGeometry.mastheadTitleLines`) — the whole observation
        // gated, so Release carries none.
        #if DEBUG
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            BookOutlineGeometry.recordMastheadTitleLine(readingID, width, owner: oracleOwner)
        }
        // And where it stands, for the mode row's height pin — under THIS
        // book's name (VX-1106).
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
            BookMastheadProbe.recordTitleLine(readingID, frame, owner: oracleOwner)
        }
        #endif
        // The ORDER DIAL rides the mode row's one line — the modes leading, the
        // dial at the trailing end — and wraps below the modes only when the
        // width class says so (VX-887). ONE Layout over these same two views
        // (`BookMastheadModeRow`), decided at whole points from STABLE widths —
        // the tabs at their widest active state, the dial at the stable width
        // of the face it SHOWS (wrapping as soon as standard spacing would be
        // lost — VX-896) — never `ViewThatFits`, so a rename, a mode switch or
        // a resize back and forth never moves the line count off the width's
        // own answer; a look whose face needs more room than standard spacing
        // leaves can.
        //
        // THE ROW WAITS FOR THE BOOK'S ROW. The dial is counted at the face it
        // shows, and before the book's row lands that face is the placeholder
        // "book's order ▾" — so a row drawn then would decide its line count
        // from a placeholder and could flip it when the real face landed. The
        // tabs and the dial are ONE layout and ONE decision, so the whole row
        // draws only once the row it counts is here: its first paint is at the
        // book's real face, and no placeholder is ever counted. (A book
        // tombstoned while open reads as the same nil, so the row retires with
        // it.)
        if let reading = structure.reading {
            let stable = BookMastheadStableWidths.row(
                tokens: tokens, in: fontContext,
                face: BookOrderDial.face(tokens, order: BookOrderDial.shownOrder(
                    stored: BookOrderChoices.storedLabel(for: reading),
                    viewOrder: model.viewOrder)))
            BookMastheadModeRow(tabsWidth: stable.tabs, dialCounted: stable.dial, probeKey: readingID) {
                HStack(spacing: BookMastheadModeRowRule.tabSpacing) {
                    // Outline · List · Index · Book · Read (`BookModeTabs.order`) — Index
                    // sits beside the writing surfaces, mirroring the note row's shape.
                    ForEach(Self.tabOrder, id: \.self) { mode in
                        modeTab(Self.tabLabel(mode), mode)
                    }
                }
                // Where the five tabs stand (the height pin's oracle; a modifier, so
                // the row still lays out exactly two views), under THIS book's name
                // (VX-1106).
                .bookModeRowProbe(readingID, owner: debugOracleOwnerToken)
                orderControl
            }
            // VX-1040: a hand-ordered book's look keeps Save and Back in
            // plain sight, under the row (two short lines while a look is on).
            lookDoors
        }
        // READ's pair of faces, UNDER the mode tabs rather than in a bottom
        // bar, because one of the two faces (the flow) is a vertical scroll and
        // carries no bottom chrome at all. Surface-local, so recorded rather
        // than declared.
        //
        // Beside it, in Scroll, the per-book note-titles switch (VX-881) — one
        // layout over the two, the switch under the picker when the navigator
        // is too narrow for both at their stable widths (`BookReadControlsRow`).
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
        // THE GROUPED-BY CONTROL, on the Index masthead: drawn only while the
        // Index is the mode.
        if structure.mode == .index {
            BookIndexGroupingControl(tokens: tokens, grouping: grouping, structure: structure)
        }
        // The chip reads the book's state from the one
        // pure rule — a SEALED book says sealed (it is finished too, but
        // "the book is done" is the truer word).
        if let reading = structure.reading,
           let chip = BookStateCopy.navigatorChip(
               finished: reading.locked, sealed: reading.sealedAt != nil,
               // A book opened from Archived says where it lives.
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
        // Step 9's climb ends on the Index tab.
        .tourAnchor(.bookModeTab(Self.tourMode(mode)), cornerRadius: 5)
    }

    /// **The book's mode row, in order, and each tab's word** — named once
    /// so the onboarding tour's step 11 quotes the views it teaches (a door's
    /// name is its constant). The table is `BookModeTabs` (hoisted so the
    /// mode row's measure compiles on its own); these names forward.
    static var tabOrder: [BookStructureModel.ViewMode] { BookModeTabs.order }

    static func tabLabel(_ mode: BookStructureModel.ViewMode) -> String {
        BookModeTabs.label(mode)
    }

    /// A book mode in the tour's vocabulary.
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
                    // Where a drag's line stands on the navigator, once per body.
                    let navigatorDropLine = bookDropLine(navigatorDropHover)
                    // **The chapters have room.** Each GROUP is its own stack (its chapter
                    // row and the notes under it, touching, because they belong together),
                    // and the groups stand apart by the mockup's own group gap; the rows
                    // themselves carry the sidebar's generous pitch — never one tight stack
                    // of text-height rows that reads as a solid block of words.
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
                                // Row 8 (her "the chapters + the blocks named
                                // the same" — the Sherlock book): a chapter
                                // whose ONE note says its name shows ONE row,
                                // and that row OPENS the note.
                                let collapsedNote = BookOutlineRows.noteLineCollapsesIntoChapter(
                                    section: section, entries: group.entries)
                                    ? group.entries.first : nil
                                Button {
                                    // A collapsed one-note chapter row IS
                                    // the note's row and takes the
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
                                    // VX-562: the label — grip, name, the one-note chapter's note marker,
                                    // and in Outline the viewed-chapter wash — is its own view, so a
                                    // viewed-pair change re-renders the marks and never this whole body. It
                                    // carries the row's FRAME (the wash covers the whole row).
                                    //
                                    // The whole ROW is the target, not the glyphs — INSIDE the label: a
                                    // plain Button acts on its LABEL's shape, so a frame + contentShape
                                    // outside the button would widen the hover/menu shape only, and a click
                                    // right of the text would do nothing. At the generous pitch the taller
                                    // row is a bigger target too.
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
                                // The chapter's own "+" (VX-1039), a further renderer of
                                // `.newNoteInChapter`: its own button over the row's trailing end, never
                                // the row's act.
                                .overlay(alignment: .trailing) { navigatorChapterMintDoor(section) }
                                // VX-646: the row's scroll identity (the follow's reveal).
                                .id(BookNavigatorFollow.chapterRowID(section.id))
                                .contextMenu {
                                    chapterMenu(section)
                                    if let collapsedNote {
                                        Divider()
                                        // VX-802: the collapsed note's own row — its note-title menu.
                                        BookNoteTitleMenu(
                                            structure: structure, postID: collapsedNote.postID,
                                            title: collapsedNote.displayTitle,
                                            pinned: collapsedNote.pinned,
                                            doors: noteDoors, roads: noteRoads)
                                    }
                                }
                                .bookDrag(structure.chapterDragPayload(section.id), ended: structure.dragEnded)
                                // The drop shows exactly where the thing in
                                // flight lands (`chapterHeadingDrop`), as an
                                // overlay — the rows never move under a drag.
                                .modifier(chapterHeadingDrop(
                                    section, line: navigatorDropLine, hover: $navigatorDropHover,
                                    face: .navigator))
                            } else if structure.chaptersActive {
                                Text(tokens.chromeLabel("unfiled"))
                                    .font(tokens.small.weight(.semibold))
                                    .foregroundStyle(tokens.muted)
                                    .frame(
                                        maxWidth: .infinity,
                                        minHeight: BookNavigatorLayout.chapterRowHeight,
                                        alignment: .leading)
                                    .unfiledHeadingDropLine(
                                        navigatorDropLine, tokens: tokens,
                                        probe: unfiledHeadingSite(.navigator))
                            }
                            // The top-level outline: posts; clicking one
                            // opens it in the CURRENT editor (R43 — no
                            // context jump). A note line that collapsed into
                            // its chapter row is not drawn twice.
                            let noteLines = group.section.map { section in
                                BookOutlineRows.noteLineCollapsesIntoChapter(
                                    section: section, entries: group.entries)
                                    ? [] : group.entries
                            } ?? group.entries
                            let chapterLit = navigatorDropLine == BookDropLine.intoChapter(group.section?.id)
                            ForEach(noteLines, id: \.postID) { entry in
                                navigatorNoteRow(
                                    entry, indented: group.section != nil, bookLine: navigatorDropLine,
                                    chapterLit: chapterLit)
                            }
                          }
                        }
                        }
                        // The end drop zone: drag a chapter past the last one to land it at
                        // the end (R19). Tall, because with TWO chapters this strip is the ONLY
                        // way to move one down.
                        if structure.chaptersActive, structure.reading?.kind == .book {
                            // It takes the WHOLE room under the last row — up
                            // over the gap after the last group, down to the
                            // list's foot (`navigatorListFill`) — so no band
                            // under the last row neither lights nor acts
                            // (PROVISIONAL P-1232-B4-1).
                            Color.clear
                                .frame(
                                    minHeight: 28 + BookNavigatorLayout.groupSpacing,
                                    maxHeight: .infinity)
                                .frame(maxWidth: .infinity)
                                .modifier(endZoneDrop(
                                    line: navigatorDropLine, hover: $navigatorDropHover, face: .navigator,
                                    reach: BookNavigatorLayout.groupSpacing))
                                .padding(.top, -BookNavigatorLayout.groupSpacing)
                        }
                    }
                    .modifier(NavigatorListFill(
                        fill: navigatorListFill,
                        active: structure.chaptersActive && structure.reading?.kind == .book))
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
                    navigatorListFill.height = height
                }
                .onScrollPhaseChange { _, phase in navigatorFollow.phase(phase) }
                .onAppear { wireNavigatorFollow(proxy) }
                .padding(.horizontal, -BookNavigatorLayout.washBleed)
                Spacer(minLength: 4)
                if let reading = structure.reading, reading.kind == .book {
                    // The foot's doors in ONE order, as data (`BookFootDoors.book`) — the
                    // two everyday mints side by side, the recovery door after them and set
                    // apart, never between them (VX-553).
                    ForEach(BookFootDoors.book(
                        journalTrait: Queries.hasJournalTrait(reading.profile),
                        finished: reading.locked,
                        hasDeletedChapters: !structure.deletedSections.isEmpty
                    ), id: \.self) { door in
                        footDoor(door)
                    }
                }
                if structure.reading?.kind == .gathering {
                    // The gathering's foot draws "+ new note" alone (`BookFootDoors.gathering`,
                    // pinned): no "+ new chapter" — a gathering holds no notes, so it has
                    // no chapters, and binding stays where it is asked for by name (the row
                    // menu's "Bind into a Book…" — `.bindIntoBook` — and the teaching offer
                    // a hand-drag earns; VX-616); no explanatory footer either (VX-217). The
                    // note door is always drawn; where a new note can't land it greys and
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

            }
            .padding(BookNavigatorLayout.contentInset)
            // No fixed width — `SideColumn` gives the panel the width she dragged
            // (190 … 360, remembered).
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
    ///
    /// `chapterLit`: a book's drop lights this row's chapter whole (the one
    /// rule's `intoChapter`), so the row wears the quiet outline.
    @ViewBuilder
    private func navigatorNoteRow(
        _ entry: Queries.ReadingEntry, indented: Bool, bookLine: BookDropLine? = nil,
        chapterLit: Bool = false
    ) -> some View {
        Button {
            // ONE door, by tab (R-cor-17): in Read the row lands the read page
            // (Scroll: the flow; Pages: the reader) and never leaves Read; the
            // spread page-jumps; Outline opens the note.
            BookNavigatorDoor.noteRowClicked(entry, model: model, structure: structure)
        } label: {
            // The marked post wears the color › in the navigator too — and while
            // PAGING, the current page does. In Outline the mark is the note the
            // page is SHOWING, never the caret's, drawn by its own view (VX-562).
            NavigatorNoteLabel(
                model: model, mode: structure.mode,
                readForm: structure.readForm, entry: entry,
                tokens: tokens, follow: navigatorFollow)
            .padding(.leading, indented ? 10 : 0)
            // The whole row is the target — inside the label (see the chapter
            // row). A note row nests UNDER its chapter, so it takes the column's
            // compact pitch rather than the chapter's generous one — the step
            // between them is the hierarchy, drawn.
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
        // VX-802: the note-title menu.
        .contextMenu {
            BookNoteTitleMenu(
                structure: structure, postID: entry.postID,
                title: entry.displayTitle, pinned: entry.pinned,
                doors: noteDoors, roads: noteRoads,
                currentLane: BookStructureModel.destination(of: entry))
        }
        // A post row DRAGS (to another chapter) and RECEIVES (a chapter
        // dropped between posts snaps to the nearest chapter boundary). It
        // lights where the drop acts: in a book where the one rule puts the
        // line (`bookDropLine` — a chapter in flight lights its boundary,
        // never this row; a drop that names no slot lights the chapter
        // whole); in a laned gathering its LANE lights (`litLane`), never a
        // line between rows; in a gathering with no lanes nothing lights
        // (every drop there is the teaching offer, which moves nothing).
        .bookDrag(structure.postDragPayload(entry.postID), ended: structure.dragEnded)
        .modifier(LaneDropTarget(
            tokens: tokens,
            lit: structure.reading?.kind == .book && bookLine == BookDropLine.aboveNote(entry.postID),
            accept: { acceptDrop($0, chapter: .post(entry.postID), post: .post(entry.postID)) },
            targeted: { targeted in
                dropHover($navigatorDropHover, .note(entry.postID))(targeted)
                if structure.lanesActive { laneRowHover($navigatorLaneRowHover, entry)(targeted) }
            },
            line: .aboveRow,
            probe: navigatorNoteSite(entry.postID)))
        // A lit group's rows wear the quiet outline, never a line between
        // rows: a laned gathering's hovered lane, or a book's chapter lit
        // whole.
        .laneRowOutline(
            chapterLit
                || (structure.lanesActive
                    && litLane(by: navigatorLaneRowHover) == BookListRows.rowLane(entry).key),
            tokens: tokens, probe: navigatorNoteSite(entry.postID))
    }

    /// A navigator note row as a drop target, for the DEBUG drop-region
    /// oracle (`LaneDropProbe`).
    private func navigatorNoteSite(_ postID: String) -> LaneDropSite {
        LaneDropSite(
            readingID: readingID, face: .navigator, name: LaneDropSite.noteName(postID), site: .post(postID))
    }

    /// A chaptered book's end zone on `face`, for the DEBUG drop-region oracle.
    private func endZoneSite(_ face: LaneDropSite.Face) -> LaneDropSite {
        LaneDropSite(readingID: readingID, face: face, name: LaneDropSite.endName, site: .unfiled)
    }

    /// A chaptered book's "unfiled" heading on `face` (its line only).
    private func unfiledHeadingSite(_ face: LaneDropSite.Face) -> LaneDropSite {
        LaneDropSite(readingID: readingID, face: face, name: LaneDropSite.unfiledHeadingName, site: .unfiled)
    }

    /// **A chaptered book's end zone's drop** (the page's and the
    /// navigator's): a chapter dropped here lands last, a note leaves every
    /// chapter (`acceptDrop`'s `.end` / `.unfiled`); its line draws over the
    /// zone's top — never a bar that pushes the zone down under the pointer —
    /// and only where the one rule says the thing lands there (`endZoneLit`):
    /// a note that will stand above another unfiled note lights that note's
    /// row instead.
    ///
    /// `reach`: how far the zone reaches up over the gap above it (the column's
    /// spacing after the last row); its line draws where that gap ends, as a
    /// heading's does.
    private func endZoneDrop(
        line: BookDropLine?, hover: Binding<BookDropLine.Hover?>, face: LaneDropSite.Face,
        reach: CGFloat
    ) -> LaneDropTarget {
        LaneDropTarget(
            tokens: tokens, lit: endZoneLit(line),
            accept: { acceptDrop($0, chapter: .end, post: .unfiled) },
            targeted: dropHover(hover, .end),
            line: .aboveRow,
            lineInset: reach,
            probe: endZoneSite(face))
    }

    /// **VX-1037 (L-6) — a lane heading's (or the trailing group's) drop**: a
    /// note dropped here moves to that lane through the structure model's one
    /// dispatcher (`acceptDrop` → `LaneMoveDoor`), and the heading LIGHTS only
    /// where the move can work for the note in flight (the false-offer rule).
    /// `targetKey` is the heading's own drop-state key; `site` what it means.
    private func laneDropTarget(
        _ site: BookStructureModel.PostDropSite, targetKey: String,
        state: Binding<String?>, face: LaneDropSite.Face,
        line: LaneDropTarget.LineSeat = .underName
    ) -> LaneDropTarget {
        LaneDropTarget(
            tokens: tokens,
            lit: (state.wrappedValue == targetKey
                    || (face == .page ? bodyLaneRowHover : navigatorLaneRowHover)?.key == targetKey)
                && structure.dropLights(site, entries: model.entries),
            accept: { items in acceptDrop(items, chapter: .end, post: site) },
            targeted: { targeted in
                if targeted {
                    state.wrappedValue = targetKey
                } else if state.wrappedValue == targetKey {
                    state.wrappedValue = nil
                }
            },
            line: line,
            probe: LaneDropSite(readingID: readingID, face: face, name: targetKey, site: site))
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
                        .chapter(key), targetKey: key, state: $navigatorLaneDropTarget, face: .navigator))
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
                            .unfiled, targetKey: "unfiled", state: $navigatorLaneDropTarget,
                            face: .navigator))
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

    /// **The page foot's quiet slot**: Outline and Read's flow have no
    /// bottom bar that hosts it, so the receipt sits at the main column's
    /// bottom TRAILING end, where every bar puts it; Outline's position bar
    /// holds no receipt slot — the receipt floats on the page just above it
    /// (R-724-2). An OVERLAY, so nothing in the column moves for it (idle it
    /// is the empty line at zero width, always mounted). While it speaks it
    /// backs itself with the page's own colour, so prose scrolled under the
    /// corner never reads through the words; idle it takes no hits.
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

    // MARK: - The sidebar's note box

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
    /// total is a floor past it and the line says so (`totalIsAtLeast`). The
    /// nil branch is a GUARD, not a reachable
    /// state: every door that can make a note this box's subject (the
    /// navigator, Outline's rows, the Index column, the spread) builds its rows
    /// from this same windowed list, so a note past the window cannot be
    /// clicked and cannot arrive here.
    private func identity(of postID: String?) -> NoteBoxIdentity? {
        guard let postID,
              let i = model.entries.firstIndex(where: { $0.postID == postID })
        else { return nil }
        let entry = model.entries[i]
        // Under the in-book FILTER the entries are the filtered few, so "1 of
        // 2 in this book" would be false — the position is UNKNOWN there (index
        // 0, which the box omits).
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

    /// The note box's book context: the remove/release door for the box's
    /// note, in the book's word. A gathering has no membership to remove, so
    /// no door (P-2: a door that can never act isn't rendered).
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

    /// **The same fact, to the book's leaving road** (R-18k-6). The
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
    ///   `LandingTarget` the Read click travels on.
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
            // out of a mode with no editor (P-2's fire-and-DO).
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

    /// **THE BOOK'S ONE OPEN DOOR** (VX-303). Every "open" button calls this
    /// with its note: Outline's expanded header and its collapsed card's body
    /// and "open ↗" (`OutlinePostRow`), Index's "Open in the full editor"
    /// (`BookIndexView`), the spread page's "open ↗" (`SpreadPage`).
    ///
    /// It lands in Write at her block — the shell's block-landing road (the
    /// search-hit road; `jump` forces Write) with HER PLACE in the note
    /// (`BookOpenDoor` holds the rule) — never a plain note-open, which would
    /// land at the note's START in its remembered mode, a deep link that
    /// drops its target.
    ///
    /// **Her typing lands first** when a place rides the door: the landing's
    /// offset is measured in the editor's buffer, and `jump` measures the
    /// block's start in the STORE, so the note's pending autosave is flushed
    /// before the road is taken (the doors' flush-first precedent —
    /// `divergePostForReading`'s doors, the MCP door's pre-act flush). A
    /// write ALREADY in flight when the door is pressed (the coordinator's
    /// debounce took the batch) lands before the flush returns too
    /// (`AutosaveCoordinator.flushNow`, VX-402), so `jump` never measures the
    /// pre-write store. Nothing live ⇒ no place ⇒ the same road with no
    /// block: the plain open's place, in WRITE all the same (R-U1a-2 — every
    /// door names the mode).
    ///
    /// No road (a host without the shell — a pin over the book alone) does
    /// nothing, the search passage's own rule beside it; the old broadcast is
    /// app-wide, and a door in a hostless book must not navigate somebody
    /// else's window.
    private func openInWrite(_ postID: String) {
        guard let road = onOpenSearchHit else { return }
        // EVERY door lands in Write (R-U1a-2) — a door with no place
        // included, whose note then arrives with the plain open's place
        // (R-18l-1), shown in Write.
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
    /// is THIS note's (`EditorRouter.editing`, never `active`'s shadow).
    /// `caretIdentity` is the editor's existing read-only answer (block +
    /// UTF-16 offset; nil in the open tail).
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

    /// The ascent, adopted. The shell's one-shot request becomes this book's
    /// landing (the carry's slot), so "open the book at this post" needs no
    /// second mechanism: it is the same reveal a mode switch parks, consumed
    /// by whichever surface the book opens in.
    private func takeAscentRequest() {
        guard let revealPostID else { return }
        // The tour's ascent (A-292-1) turns a book that arrived in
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

    /// The chapter landing, adopted: Outline (her navigator's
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
            // No entry door on a FINISHED book (additive —
            // the model's in-closure gate covers the concurrent-lock race the
            // hidden button can't; `BookFootDoors` drops it when finished).
            Button(tokens.chromeLabel("+ new entry")) {
                mint(.entry, door: generalMintDoor)
            }
            .buttonStyle(.borderless)
            .font(tokens.small)
            .foregroundStyle(tokens.accent)
        case .newNote:
            // The non-journal door: making a note inside a book is easy (R62/R75).
            Button(tokens.chromeLabel("+ new note")) {
                mint(.note, door: generalMintDoor)
            }
            .buttonStyle(.borderless)
            .font(tokens.small)
            .foregroundStyle(tokens.accent)
            .help("A new note born inside this book — no drag needed")
        case .restoreChapter:
            // The recovery door lives HERE too — deleting the ONLY chapter leaves
            // no section row to hang the context menu off — after the everyday
            // pair, never between it, with the gap that says it is a different kind
            // of door (VX-553).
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
    /// **Every door lands its note; no door can ask it not to** (VX-1039):
    /// there is no `reveal:` switch, so a minted note is never left focused
    /// off the page (pinned at the source: `BookMintDoorsLandSourceTests`).
    private func mint(_ kind: FootMint, door: BookMintPlacement.Door, lane: Int? = nil) {
        // Read at the press — the page as she sees it — never after the write.
        let placement = mintPlacement(door)
        // VX-1037 (L-7): a lane's own "+" names its lane; the general doors on
        // a laned gathering mint into the lane of the note she is on (none —
        // or an unfiled note — the shipped mint).
        let gatheringLane = lane ?? generalMintLane(door)
        // A door pressed in READ turns the book to the Outline at the press,
        // so the note arrives LIVE with the caret in it (P-2's fire-and-DO
        // choreography) — Read itself stays read-only. The navigator note door's
        // own road (no carry: the arrival IS the landing, and a carried reveal
        // landing after it would let it go).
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

    /// The general doors' face: the face of the lane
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

    /// **The tagging act in a book** (⌘⇧I — VX-1038), taken ONCE: the card
    /// "+" field opens on the note she is on.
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

    /// A mode switch carries her place. The DEPARTING mode is the one that
    /// knows where she is, so the place is captured before the mode changes
    /// and parked as a landing the arriving surface consumes (`BookAnchor`
    /// holds the rule; `BookViewModel` holds the slot; each surface performs
    /// its own landing, because "reveal" means something different on a
    /// scroll, a spread and a page domain).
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

    // MARK: - The order control

    /// The book's order dial — the lens grammar, exactly: picking an
    /// attribute is a way of LOOKING (view-local, writes nothing, every other
    /// reader still sees the book's own order); "Save as this book's order"
    /// is the adopt door (`setReadingSort`). A FINISHED book browses freely
    /// and cannot save — its order is part of what "done" froze, and the op
    /// refuses anyway.
    ///
    /// The dial is `BookOrderDial` (its face, its menu, its help — one home
    /// beside the mode row that lays it out; VX-887), and its face names the
    /// order alone ("Manual order ▾"). The acts are the book view's: a pick
    /// sets the view order, the adopt door saves it and drops the override.
    ///
    /// What a pick MEANS is the book's (`BookOrderDial.Grammar.of` over the
    /// pure `BookOrderPick`; VX-1040): on a gathering and on a book whose
    /// order is not manual a pick IS the book's order at once
    /// (`setReadingSort` — the wire's `set_book_order` road); on a
    /// hand-ordered book it stays a look with Save and Back in plain sight
    /// (`lookDoors`); a finished book looks and cannot save. Every landed
    /// save speaks the receipt kind; a refusal is the structure model's line.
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

    // MARK: - Outline's landing
    //
    // The one programmatic-scroll mechanism Outline has. NO animation: an
    // animated `scrollTo` in a LazyVStack travels toward an ESTIMATED offset
    // (unrealized lazy rows, and a focused inline editor whose row is
    // 20,000 pt tall after its projection fills); rows realize under the
    // travel, the target moves, and the animation either stops short (a
    // chapter click landing mid-story, reproduced deterministically on the
    // Sherlock book) or retargets forever (every hot frame lazy placement).
    // Instead the landing CONVERGES on the TARGET'S MEASURED FRAME — land,
    // read back where the anchor actually sits, and hop again while it is
    // not at the top.
    //
    // The convergence is STABILITY-driven, never count-driven. The rows
    // around the target are still LOADING while the hops run — an expanded
    // read-cheap story or a live editor realizes at 40/24 pt and grows to
    // ~8,500 pt a beat later (its DB read, then its projection fill) — so a
    // fixed hop budget lets the anchor oscillate (8517 → 470 → −80 → 269 →
    // 200 pt, then a drift to 361) and the page end inside the WRONG story;
    // and a hop issued in the same burst as the report it answers scrolls
    // against estimates that have not yet absorbed the sizes that just
    // changed (399 → 419 → 416 → 417 → 414 pt). So every anchor report
    // re-arms a short quiet interval; when the interval passes with the
    // anchor AT the top, the landing is done; when it passes with the anchor
    // away from the top (or with no report at all — the target may have been
    // de-realized by a shift), the landing hops ONCE, against a layout that
    // has had the interval to settle, and waits again. Two fences bound it —
    // a generous hop cap and a time budget (the watchdog) — so a target that
    // will not settle stops moving the page rather than chasing it for the
    // rest of the session. When the click also EXPANDS the target (a
    // collapsed story opened from the navigator), the same loop lands it
    // after its expansion has laid out: the target's own growth is downward
    // and leaves its top where it is, and any neighbour's growth is one more
    // report.

    /// The Outline's own page bookkeeping — NOT render state. Nothing in the
    /// body reads it, so it lives in a reference box that `@State` merely
    /// holds: its mutations never invalidate the view. (A `@State` slot
    /// written on every content report re-lays the column out on each
    /// write, and a relayout that moves the content height is one more
    /// report — a loop of the landing's own making.)
    ///
    /// The LANDING's own bookkeeping lives in the one authority
    /// (`LandingAuthority`, `Surface/`) — the pending anchor, the hops, the
    /// quiet interval's timer and the seed of where every row last said it
    /// was. What stays here is what belongs to this PAGE rather than to any
    /// landing: which row is at the top (the width change's anchor) and, in
    /// DEBUG, the per-landing height log.
    @MainActor private final class OutlineLandingBox {
        /// **The row at the top of the page right now** — the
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
        /// book pages share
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
        /// R-562-C): the one value that decides,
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
    /// R-562-C — more than 8 pt of scroll lets it go), and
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
    /// — except a re-stand's KEEP landing, which has no target (`landOutline`
    /// skips this for `keepingTop`);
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

    /// **THE ONE LANDING AUTHORITY** (`Surface/LandingAuthority.swift`): the
    /// aim/hold/quiet/hop discipline, parameterized; this surface keeps the
    /// policy's numbers (below) and hands the authority its one act — an
    /// unanimated `scrollTo` — its manifest facts, and every row's geometry
    /// report.
    #if DEBUG
    @State private var landing = LandingAuthority(
        policy: .bookOutline,
        storyboard: LandingStoryboard(
            note: { BookOutlineGeometry.trace.append($0) },
            dump: {
                // A landing's story is only this landing's: print from the last line
                // that ENDS in " LAND" (else every landing prints the whole session's
                // trace).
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
    /// **How far beyond the viewport a SMALL row still draws
    /// real content** (`OutlineRunRow`). Smaller than the expanded rows'
    /// 2,500 because a heading or a card is ~50–100 pt, so this is already
    /// a dozen rows of slack above and below — and the hysteresis triples it
    /// before a row lets go again. Bigger would keep a hundred cards' text,
    /// their drop targets and their context menus alive for nothing (P3).
    static let runRowNearMargin: CGFloat = 1200

    /// Put an Outline anchor at the top of the page (no animation — see the
    /// mark above), and watch it settle. **The watching is the
    /// authority's**; what stays here is this surface's own act (the scroll)
    /// and what only this surface knows (its manifest's facts about the
    /// column, and the per-landing height log).
    ///
    /// `showingWholly`: a mint's ARRIVAL (VX-1147) — the row's home is
    /// anywhere wholly on the page, so the page moves only as far as it must
    /// to show the new note and not at all where it already stands on the
    /// page (`BookPageKeepHome.Place.onPage`); a page the probe cannot reach
    /// lands it at the top, the shipped act.
    private func landOutline(
        _ anchorID: String, _ proxy: ScrollViewProxy,
        homingOnBlock block: (postID: String, blockID: String)? = nil,
        keepingTop keptTop: CGFloat? = nil,
        showingWholly: Bool = false
    ) {
        #if DEBUG
        landingBox.rowHeights = [:]
        #endif
        // VX-680: this landing's home — the carried block's minimal reveal, or
        // (every other landing) the row's top. A new landing supersedes any
        // block an earlier one was homing on.
        landingBox.blockHome = block.map { (anchor: anchorID, postID: $0.postID, blockID: $0.blockID) }
        // VX-1102: or the row's own place on the page (a re-stand's `keep`),
        // or — VX-1147, a mint's arrival — anywhere wholly on the page, seeded
        // with the row's distance from that home NOW — the shared keep home
        // (`BookPageKeepHome.begin`), which first lets go of a home an earlier
        // landing was still keeping, its row's true top back to the seed table
        // (the flow's supersede).
        let onPage = showingWholly && landingBox.keep.probe?.enclosingScrollView != nil
        landingBox.keep.begin(
            anchorID, place: onPage ? .onPage : keptTop.map { .top($0) },
            tops: landingBox.page.tops, heights: landingBox.page.heights,
            viewport: landingBox.page.scroll.viewport, authority: landing)
        #if DEBUG
        if onPage {
            PageMoveTrace.arrival(
                anchorID, scroll: landingBox.keep.probe?.enclosingScrollView,
                viewport: landingBox.page.scroll.viewport)
        }
        #endif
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
        // A KEEP landing has no target she chose — it keeps the row she was
        // reading where it stood, so nothing on the page moves, and the
        // navigator must go on naming what the page SHOWS (SurfaceContracts,
        // "The Outline follows the page"). Adopting its anchor would name the
        // row BELOW the one straddling the top edge (the kept row is on screen
        // by construction, so the adoption would stand until she scrolled 8
        // pt). It adopts nothing: the follower stays frozen through the landing
        // and the rule answers at its end — Read ▸ Scroll's keep home's own
        // posture (`ReadingFlowView.relandRow`).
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
            // VX-624: how far the page can still move, read off the scroll's own
            // last report at every look (`OutlineScrollFacts`: the derived offset
            // from 0 to the REACHABLE travel). A target in the book's last
            // screenful that the page cannot bring any nearer the top settles there
            // at the hold instead of correcting into an immovable page until the
            // watchdog.
            reach: { [box] in Self.outlineReach(box) }
        ) { [box] id in
            // VX-1102: homing on the row's own place (VX-1147: or wholly on the
            // page), the act moves the page by the row's distance from it —
            // nothing on a re-stand's first aim, which runs before its layout
            // has reported, so a page with no reason to move never does; and
            // nothing at an arrival's first aim, whose one move is the new
            // row's report's (the shared keep home's `act`).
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

    // (The keep home — its seed, report-as-distance, act, finish and
    // supersede, and the page probe — is `BookPageKeepHome` in
    // `BookPageScroll.swift`, ONE for this page and Read ▸ Scroll's flow.)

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
    /// (`decide` takes it as an autoclosure: the width road asks on every
    /// tick of a resize drag and never reads it).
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
    /// never the report's.
    fileprivate func outlineAnchorMoved(
        _ anchorID: String, top: CGFloat, height: CGFloat, _ proxy: ScrollViewProxy
    ) {
        // Who is at the top (the width change's anchor). Where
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
        PageMoveTrace.row(anchorID, top: top, height: height)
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
        if landingBox.keep.report(
            anchorID, top: top, height: height, viewport: landingBox.page.scroll.viewport,
            authority: landing) { return }
        // VX-680: the PENDING landing homing on a carried block hears the
        // block's minimal-reveal residual once the live editor has laid it out
        // (the row's own report is the moment anything that moves the block on
        // the page has moved: her page's scroll, the row's top, the editor's
        // height) — unless the block would be wholly on the page with the row
        // at its top: then the home is still the ROW's top, and a row knocked
        // off it (a content collapse that clamps the page) is corrected as
        // every Outline landing's is (the row first; the act above asks the
        // same rule). Every other report — every other row, every other
        // landing — is the row's top. Read only for the target row while it
        // lands (P1: one block's fragments, never per row).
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

    /// The navigator's note-row click in Outline: REVEAL the note and land in
    /// it at its first block — through the model's one landing slot, which
    /// Outline lands whether the card is on screen or unrealized far below
    /// (`landOutline`). The chapter row of a one-note chapter that says the
    /// note's name takes this same door. The rows go through
    /// `BookNavigatorDoor` (R-cor-17), whose Outline act is exactly this.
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

    /// The navigator's chapter click — and the body's chapter HEADING: one
    /// act, mode by mode. In the SPREAD it shows the chapter's first page; in
    /// paginated Read it turns to that page; in Read ▸ Scroll it lands the
    /// flow on the chapter's first note; in Outline it lands the chapter
    /// heading at the top.
    private func navigateToChapter(_ section: ReadingSection) {
        let first = structure
            .grouped(entries: model.entries)
            .first(where: { $0.section?.id == section.id })?
            .entries.first
        switch structure.mode {
        case .spread:
            if let first { model.showPost(first.postID) }
        case .read where structure.readForm == .pages:
            // A chapter opens at its first PAGE, without leaving Read.
            if let first { model.focus(first.postID) }
        case .read:
            if let first { model.requestReveal(first.postID) }
        case .outline:
            // A chapter row is a click OUT of the note — you asked for the chapter,
            // not the note you were in — so the focus is released and the box
            // empties ("no note selected"). The expansion is untouched: what you
            // unfolded stays unfolded.
            model.focus(nil)
            model.requestChapterReveal(section.id)
        case .list:
            // VX-1084: List brings the chapter's heading into view (it takes
            // the chapter reveal, as the Outline does); a chapter is a click
            // OUT of the selected note there too.
            model.noteListSelection(nil)
            model.requestChapterReveal(section.id)
        case .index:
            // Nothing in Index consumes a chapter reveal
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

    /// **VX-646 — the navigator list's follow** (`BookNavigatorFollow`): a
    /// reference box, so the highlighted row's frame reports and the list's
    /// readings never re-render the book.
    @State private var navigatorFollow = BookNavigatorFollowMemory()

    /// The navigator list's visible height, for its end zone's fill
    /// (`NavigatorListFill`) — written by the list's scroll geometry and read
    /// only by the fill's own frame, so a resize never re-renders the book.
    @State private var navigatorListFill = BookNavigatorListFill()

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

    @ViewBuilder
    private func chapterMenu(_ section: ReadingSection) -> some View {
        Button("Rename…") {
            chapterNameField = section.name
            renameChapterTarget = section
        }
        // The book view's own chapter moves join the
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


    // MARK: - OUTLINE: the book's writing surface
    //
    // A proper Write mode for the whole book: it looks like Write, with the
    // chapter headings inline and the posts collapsible — the BOOK level as a
    // writing surface, so composing never has to happen inside one post. Not
    // a decorated list: Write's measure, Write's typography, and one live
    // editor that migrates exactly as it does everywhere else (P3).
    //
    // What is NOT here, deliberately: no second liveness mechanism (the
    // focused post mounts the ONE full-document editor, `BookViewModel` is
    // the single focus authority), no in-place TK2 text folding (collapse is
    // view state — TEXTKIT2 §3; AppSpec §12), and no scrub or progress chrome
    // at the page's foot (A6 — the jump slider and the progress bar stay
    // banned). The one bar there is the sanctioned position bar
    // (`OutlineBottomBar`, R-724-1): a sibling below the page's scroll, never
    // an inset on it.

    /// The column is a plain `VStack` whose rows are its direct children, one
    /// per row of the row source — small rows (headings, cards) virtualizing
    /// themselves at heights the manifest knows (`OutlineRunRow`), each
    /// expanded note virtualized by its own row. No lazy container estimates
    /// a row's height, so the column's geometry is exact wherever it matters
    /// (the `BookOutlineRows` header has the trace).
    private var outlineBody: some View {
        ScrollViewReader { proxy in
            ScrollView {
                HStack(alignment: .top, spacing: 0) {
                clickOutMargin
                VStack(alignment: .leading, spacing: BookOutlineHeights.rowSpacing) {
                    // The book's TITLE heads the content column, aligned with the posts —
                    // never floating in rail-side dead space.
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tokens.chromeLabel(bookName))
                            .bookNameProbe(.outlineTitle, readingID: readingID, name: bookName)
                            .font(tokens.title)
                            .foregroundStyle(tokens.ink)
                        // The book's counts live in the pinned bottom bar (`OutlineBottomBar`;
                        // P-562-3), not here; this row holds the two doors, at their height.
                        HStack(spacing: 8) {
                            // The book opens as CARDS (QUESTIONS #43(a)) and "expand all" opens
                            // it whole in one click; "collapse all" folds it back (it releases the
                            // focused post's editor too).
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
                        // A deleted tag's leftover gathering, or an archived
                        // one, says so IN the title block, at the page's width,
                        // on up to `BookEmptyStateCopy.inFlowLineLimit` lines
                        // (`BookEmptyStateCopy.takesRoom`); the ordinary empty
                        // line stays out of flow, below.
                        if model.entries.isEmpty,
                           BookEmptyStateCopy.takesRoom(structure.reading, structure.standing) {
                            BookEmptyStateLine(tokens: tokens, structure: structure, lines: BookEmptyStateCopy.inFlowLineLimit, face: "outline")
                                .padding(.top, 6)
                        }
                    }
                    // Where the title block's foot stands on the page (the
                    // controls row's, or a gathering's in-flow empty sentence
                    // under it), for the DEBUG oracle
                    // (`BookOutlineGeometry.controlsFeet`) — read before the
                    // block's own bottom air.
                    #if DEBUG
                    .onGeometryChange(for: CGFloat.self) {
                        $0.frame(in: .named(BookView.outlineSpace)).maxY
                    } action: { foot in
                        BookOutlineGeometry.recordControlsFoot(readingID, foot, owner: oracleOwner)
                    }
                    #endif
                    .padding(.bottom, 22)
                    // VX-45: the one empty-state home (a live gathering speaks
                    // its own kind; an archived or leftover gathering's line
                    // takes room in the title block above, `takesRoom`). It
                    // draws in the band under the controls row and takes no
                    // room of its own, so
                    // the first note's arrival moves no heading under it — at
                    // the page's top no scroll could make up a line leaving
                    // the flow above them (A-1232-17, PROVISIONAL P-1232-B5-3).
                    .overlay(alignment: .bottomLeading) {
                        if model.entries.isEmpty,
                           !BookEmptyStateCopy.takesRoom(structure.reading, structure.standing) {
                            BookEmptyStateLine(tokens: tokens, structure: structure, face: "outline")
                        }
                    }
                    // ONE ForEach over the rows, whose identities ARE the landing
                    // anchors (`BookOutlineRows`): a chapter heading, the unfiled
                    // heading, a tag-path heading, a lane heading and a note are each
                    // one direct child of this column, so a landing reaches any row by
                    // its identity, and a row keeps that identity — and its state —
                    // whatever is inserted, removed, expanded or collapsed around it.
                    // A small row re-made by its neighbours would start far and draw
                    // its blank placeholder until its first geometry report has run
                    // (`OutlineRunRow`), a blank page under an insert (VX-1258). Every
                    // row virtualizes ITSELF at a height the manifest knows, so no lazy
                    // container estimates a row's height (an estimate moves the page
                    // out from under a landing that has already arrived).
                    // The rows are built once per body (∝ entries) and read by the
                    // rooms and the column alike.
                    let rows = outlineRows
                    let rooms = laneRooms(rows)
                    let first = rows.first?.id
                    // Where a drag's line stands on the page, once per body.
                    let dropLine = bookDropLine(bodyDropHover)
                    let rowLitLane = litLane(by: bodyLaneRowHover)
                    ForEach(rows) { row in
                        if case .note(let entry) = row, model.isExpanded(entry.postID) {
                            // An expanded note stands on its own — the row
                            // virtualizes its surface (near the viewport ⇒
                            // real; far ⇒ a placeholder of its remembered
                            // height), so the column's geometry is exact
                            // and only near-viewport text surfaces exist.
                            postRow(entry, dropLine: dropLine, litLane: rowLitLane)
                                .outlineAnchor(row.id, in: self, proxy)
                                .zIndex(tagFieldLift([entry.postID]))
                        } else {
                            smallRow(
                                row, rooms: rooms, first: row.id == first, dropLine: dropLine,
                                litLane: rowLitLane, proxy)
                        }
                    }
                    if let end = rooms.end {
                        // VX-1146: a page that ends on an EMPTY lane — the room
                        // under its heading, a heading's air tall.
                        laneRoom(end, name: "end-" + BookLanes.key(end.index))
                    }
                    if structure.chaptersActive {
                        bodyChapterEndZone(dropLine)  // N21: drag a chapter past the last
                    }
                    // The window's line with its road (P-13o-U3-8) — the road IS the
                    // windowing.
                    BookWindowLine(tokens: tokens, model: model)
                    // The add-post door lives IN the book's flow too, where writing ends —
                    // the navigator rail's twin (R62/R75; discoverability is the point).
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
                // WRITE'S OWN MEASURE, at book scale (R9 — margins are sacred). The
                // detail editor centers an `EditorTypography.maxColumnWidth` prose
                // column; both text tiers in this column (the inline editor and the
                // read surface) carry the same 8pt container inset, so a column of
                // maxColumn + 2×inset puts this book's prose on exactly the measure
                // Write puts a post's on.
                //
                // **It is CENTRED in the pane**: with no right gutter beside it,
                // left-anchoring would leave the page bizarrely open on the right.
                .frame(maxWidth: BookView.proseColumn, alignment: .leading)
                // The measure the manifest's heights stand at. A card wraps
                // differently at another width and a story reflows, so everything
                // learned under the old one is dropped when this moves
                // (`BookOutlineHeights.stand`). Written only on a real change (the app's
                // one 1-pt tolerance), and on the next turn (a harmless hop —
                // `NearViewportObserver`'s doc says why it is not the
                // state-during-update class).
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
                // The column claims its measure BEFORE the margins flex: `maxWidth`
                // only CAPS, so three flexible children would split the pane evenly and
                // the prose would land at 374 pt against Write's 680
                // (`outlineProseSitsOnWritesOwnMeasure` exists for exactly this).
                .padding(.vertical, 22)
                .layoutPriority(1)
                clickOutMargin
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
            }
            .coordinateSpace(name: Self.outlineSpace)
            // The PANE's width — what the text surfaces need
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
            // OUTLINE'S LANDING. Both halves are needed and for different reasons:
            // `onAppear` catches the arrival (this body mounts only after the mode
            // has already changed, so the carry's request predates the view),
            // `onChange` catches a reveal that arrives while Outline is already on
            // screen (an ascent into a book that is open, the navigator's rows).
            //
            // Reveal is SCROLL-TO and never an auto-expand: posts open collapsed
            // (QUESTIONS #43(a)), and the ROW carries the `page-<id>` anchor
            // whichever form it wears — never an inner view, whose id on an
            // unrealized row is unknown to the scroll reader. The navigator's
            // note-row click focuses AND reveals, so the arrival is unfolded by her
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
            // A pending landing dies WITH the Outline (the flow's and the Index's
            // own line). The authority is `BookView`'s `@State`, so a mode switch
            // mid-landing would leave it alive with its check armed: it would finish
            // `DONE: settled` on the last report a second later (or aim through the
            // dead proxy until the watchdog filed `gave up`) — a landing, and a
            // signpost line, for a surface already gone. Silent by the authority's
            // own rule. Pinned: `OutlineLandingTeardownTests`.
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
            // A reveal that arrived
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
            // **A WIDTH CHANGE KEEPS HER PLACE.** Every row's height changes with
            // the measure, so a scroll offset kept through it points at different
            // prose (measured: a width change alone relocated a settled page
            // mid-story). The column re-lands on the row that was at the top, which
            // is the only thing about the old offset worth keeping. (The FIRST
            // report is not a change: `previous == 0` is the column arriving.) At
            // the TOP of the page nothing is above its top edge, so the page stays
            // (`OutlinePlaceKeeping`, VX-1102); below the top, the re-land.
            .onChange(of: model.outlineContentWidth) { previous, _ in
                guard previous > 0 else { return }
                relandAfterRestand(.width, proxy)
            }
            // The VOICE moved: the type the heights were measured in is gone
            // (Study's 16-pt Iowan is not Terminal's 14-pt monospace), so the column
            // re-measures and forgets what it learned. The rows re-render anyway —
            // the tokens are what changed. **What is OWED here and recorded UNBUILT
            // — QUESTIONS #115(b):** the width road above also RE-LANDS the row that
            // was at the top; this road does not yet, so a voice change mid-book
            // silently relocates the page (the same class, strictly stronger).
            // #115(b) carries the two load-bearing guards the fix must wear (re-land
            // only when `stand` reports movement AND no landing is in flight —
            // `tokens` flips once at mount on a Study store) and why the pin could
            // not be built honestly yet.
            .onChange(of: tokens) { _, _ in model.restandOutlineHeights() }
            // The book's TAGS SWITCH is the stamp's third fact — a card's header
            // holds its pills when the book shows tags, so a move drops what the
            // column learned under the old position. Handed at mount too
            // (`initial`), so a book remembered at "all tags" never learns under the
            // default's stamp.
            //
            // A MOVE KEEPS HER PLACE, as a width change does: every card drawn above
            // the top gains or loses its pill row, so the offset kept through the
            // move points at other rows. The column re-lands the row that was at the
            // top (the width road's anchor), wearing QUESTIONS #115(b)'s two guards
            // — only when `stand` says something moved, and never over a landing
            // already in flight (a reveal in the same breath keeps its own target) —
            // and a third: only for a MOVE while the Outline shows, never the
            // mount's `initial` call (old == new there), whose arrival is the mode
            // switch's own landing to make. `OutlinePlaceKeeping` decides the place
            // (VX-1102): the page at its top, or no note above its top edge (the
            // title block and headings never change height on a move) — the page
            // stays exactly; otherwise the row she was reading stays where it stood
            // ON THE PAGE.
            .onChange(of: cardTags.position, initial: true) { previous, position in
                let moved = model.outlineTagsShown(position)
                guard moved, previous != position, !landing.isPending else { return }
                relandAfterRestand(.tagsSwitch, proxy)
            }
            // Outline has NO bottom inset — no jump slider (a horizontal control
            // on a vertical page) and no progress bar (A6): a clean vertical scroll
            // + the navigator, plus the position bar, a sibling BELOW this scroll,
            // never an inset on it (R-724-1). If a progress bar is ever re-added,
            // the bugginess observed in it is investigated FIRST — a defect parked
            // by removal, not chased. The model's scrub brain stays (pure, pinned —
            // `BookViewModel.scrubIndex`): the Book spread and Read's paginated
            // sub-mode both KEEP a bottom bar.
        }
    }

    /// **The page's empty margin, and it is a DOOR**: a click beside the
    /// column releases the note's focus (the box then says "no note
    /// selected") — the live editor comes down and flushes exactly as a
    /// collapse brings it down — and leaves every expansion alone.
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

    /// Outline's half of the carry's landing — and the chapter landing's
    /// only consumer: put the requested note (or chapter) at the top — a
    /// mint's arrival wholly on the page, the page moving as little as it
    /// must (VX-1147) — and consume the request. Nothing else moves — no
    /// focus, no expansion.
    ///
    /// **A request whose note the entries have not delivered stays PARKED**
    /// — at Outline's `onAppear` the book's entries have not arrived yet, so
    /// consuming before checking would drop an ascent INTO a not-yet-mounted
    /// book (the Library panel's outline row, the membership chip's link) and
    /// open the book at the top; the entries' arrival (`onChange` above)
    /// lands it. A request for a note the DELIVERED entries do not hold is
    /// foreign and is dropped — a stale request must never land on a later
    /// navigation.
    private func landOutlineReveal(_ proxy: ScrollViewProxy) {
        // ONLY WHILE OUTLINE IS THE MODE (VX-304). A click-over FROM Outline
        // parks its reveal for the ARRIVING surface, but this departing
        // Outline's `onChange(of: pendingReveal)` still fires in the switch's
        // own update, with the mode already `.index` — consuming the reveal AND
        // its block landing (`consumeReveal`) there would leave the Index's
        // `landOrSeed` nothing, so it would seed on the focused note and the
        // block could never carry. Every road that lands the Outline does so
        // with the mode already Outline (the tabs, the chapter landing's
        // `switchMode`).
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
        // VX-1147: a mint's arrival moves the page only as far as it must.
        let arrival = model.pendingRevealIsArrival
        model.consumeReveal()
        landOutline(
            BookOutlineRows.Row.noteAnchor(postID), proxy,
            homingOnBlock: block.map { (postID: postID, blockID: $0) },
            showingWholly: arrival && block == nil)
    }

    /// The paged Read's paragraph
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

    /// The body's chapter header DRAGS — its dots are honest: same
    /// insert-before semantics, same indicator grammar, and the same model
    /// door (`moveChapter(before:)`) as the navigator; the end zone below the
    /// last group lands a chapter last.
    private func chapterHeader(_ section: ReadingSection, air: CGFloat, dropLine: BookDropLine?) -> some View {
        HStack(spacing: 6) {
            Text("⠿")
                .font(tokens.small)
                .foregroundStyle(tokens.faint)
                .help("Drag to reorder this chapter — here or in the navigator "
                    + "(right-click for Move Up / Move Down)")
            // A chapter reads as a HEADING in the book's own voice — the title
            // face, with real air above it — not as a chrome row above a list. The
            // heading is a DOOR too: a click puts the chapter at the top of the
            // page, exactly as the navigator's row does; the drag handle stays a
            // handle. Its own "+" stands on the title's baseline at the line's
            // trailing end (VX-1039); the grip keeps its place beside the pair.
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
        .padding(.top, air)
        // THE REACH: without a `contentShape` the body header's target would be
        // the GLYPHS (the navigator's is a `Button` and takes its row). It is the
        // full-width row INCLUDING the air above it, which is the gap between
        // one chapter's last post and the next chapter's heading — a target in
        // the gap, without a second view to keep in sync. (The page's first
        // heading has no air: its reach is its line.)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .contextMenu { chapterMenu(section) }
        .bookDrag(structure.chapterDragPayload(section.id), ended: structure.dragEnded)
        // The drop indicator rides as an overlay rather than a sibling row,
        // so the heading stays ONE row carrying one anchor (the row-level
        // identity the scroll reader lands on — see `outlineAnchor`).
        .modifier(chapterHeadingDrop(section, line: dropLine, hover: $bodyDropHover, face: .page))
    }

    /// **A chapter heading's drop** (the page's heading and the navigator's
    /// row): the book's one dispatcher — a chapter dropped here lands before
    /// this chapter, a note joins it at its top (`acceptDrop`) — through the
    /// one drop target the lane headings use (`LaneDropTarget`, its lit line,
    /// its probe). It lights where the one rule (`bookDropLine`) puts the
    /// line on it: under the name for a note joining the chapter (at its top,
    /// or — a note held over one of its rows where the book's order places
    /// the note — wherever that order puts it, its rows outlined beside),
    /// before the heading for a chapter landing here — or for a chapter held
    /// over a note's row that snaps to this boundary — and nowhere the drop
    /// would change nothing. The heading's own key is the section's id.
    private func chapterHeadingDrop(
        _ section: ReadingSection, line: BookDropLine?, hover: Binding<BookDropLine.Hover?>,
        face: LaneDropSite.Face
    ) -> LaneDropTarget {
        let underName = line == BookDropLine.underChapterName(section.id)
            || line == BookDropLine.intoChapter(section.id)
        return LaneDropTarget(
            tokens: tokens, lit: underName || line == BookDropLine.beforeChapter(section.id),
            accept: { items in
                acceptDrop(items, chapter: .chapter(section.id), post: .chapter(section.id))
            },
            targeted: dropHover(hover, .chapter(section.id)),
            line: underName ? .underName : .beforeHeading,
            probe: LaneDropSite(readingID: readingID, face: face, name: section.id, site: .chapter(section.id)))
    }

    /// **VX-1037 (L-4) — a lane's heading on the Outline's page**, where a
    /// chapter heading stands and in its face (the title voice, the accent,
    /// the same air above — `chapterHeader`'s, without the grip: a gathering's
    /// lanes are reordered in its settings, never dragged on the page). The
    /// name is a door that puts the lane at the top of the page; an EMPTY
    /// lane keeps its heading (R-1036-41).
    ///
    /// The drop target is the full-width row INCLUDING the air above it (the
    /// chapter heading's reach) — except under an EMPTY lane: then that air is
    /// the room under the empty lane's heading, and takes ITS drop
    /// (`emptyAbove` — `BookLanes.EmptyLaneRooms`), the same height,
    /// so the page lays out as before. The lane's menu opens from its title
    /// line only: the air above it, and an empty lane's room, carry none
    /// (R-1233-12).
    @ViewBuilder
    private func laneHeader(
        _ lane: Queries.LaneHeading, emptyAbove: Queries.LaneHeading?, air: CGFloat
    ) -> some View {
        let key = BookLanes.key(lane.index)
        if let emptyAbove {
            VStack(alignment: .leading, spacing: 0) {
                laneRoom(emptyAbove, name: "air-" + key)
                laneMenuLine(lane)
                    .modifier(laneDropTarget(.chapter(key), targetKey: key, state: $bodyLaneDropTarget, face: .page))
            }
        } else {
            laneMenuLine(lane)
                .padding(.top, air)
                .modifier(laneDropTarget(.chapter(key), targetKey: key, state: $bodyLaneDropTarget, face: .page))
        }
    }

    /// A lane heading's title line across the page's width, carrying the
    /// lane's menu — the one region on the page that opens it. The air a
    /// caller pads above it stays outside the menu (the drop target, applied
    /// after the padding, still reaches it).
    private func laneMenuLine(_ lane: Queries.LaneHeading) -> some View {
        laneTitleLine(lane)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .contextMenu { laneMenu(lane) }
    }

    /// A lane heading's line: the name (a door that puts the lane at the top
    /// of the page) and the lane's own "+ new note".
    private func laneTitleLine(_ lane: Queries.LaneHeading) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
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
    }

    /// **The room under an EMPTY lane's heading** on the page: a heading's
    /// air (`headingAir`) whose drop moves the note into `lane`, lit only
    /// where that move can work; it carries no menu — a lane's menu opens
    /// from its title line (R-1233-12). A deleted tag's leftover lane says why
    /// in it, with Remove Lane beside (VX-1327) — over the air, so the page's
    /// geometry is the same either way.
    private func laneRoom(_ lane: Queries.LaneHeading, name: String) -> some View {
        Color.clear
            .frame(height: BookLanes.headingAir)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .modifier(laneDropTarget(
                .chapter(BookLanes.key(lane.index)), targetKey: name, state: $bodyLaneDropTarget, face: .page,
                line: .roomTop))
            .overlay(alignment: .leading) {
                if lane.isLeftover { deadLaneLine(lane) }
            }
    }

    /// A deleted tag's leftover lane: why it can never hold a note, and its
    /// own way out.
    private func deadLaneLine(_ lane: Queries.LaneHeading) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(TagNameWords.laneNeverMatches(lane.deletedTags))
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
                .truncationMode(.tail)
            Button(tokens.chromeLabel(CapabilityRegistry.capability(.removeLane).verb)) {
                Task { await structure.removeLane(lane.index) }
            }
            .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
            .lineLimit(1)
            .fixedSize()
            .help(CapabilityRegistry.capability(.removeLane).verb)
        }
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
    /// the trailing group), lit only where that move can work. Under an EMPTY
    /// last lane its air is that lane's room (`laneHeader`'s rule).
    @ViewBuilder
    private func laneUnfiledHeader(emptyAbove: Queries.LaneHeading?, air: CGFloat) -> some View {
        let title = Text(tokens.chromeLabel(BookPanelCopy.unfiled))
            .font(tokens.heading)
            .foregroundStyle(tokens.muted)
        if let emptyAbove {
            VStack(alignment: .leading, spacing: 0) {
                laneRoom(emptyAbove, name: "air-unfiled")
                title
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .modifier(laneDropTarget(
                        .unfiled, targetKey: "unfiled", state: $bodyLaneDropTarget, face: .page))
            }
        } else {
            title
                .padding(.top, air)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .modifier(laneDropTarget(.unfiled, targetKey: "unfiled", state: $bodyLaneDropTarget, face: .page))
        }
    }

    /// **A chapter's own "+"** (VX-1039): a new note made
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
    /// P-1036-B1-3).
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

    /// **The navigator chapter row's "+"**: it makes the note at the end of
    /// that chapter and shows it ready to type — a further renderer of the
    /// ONE declared act (`.newNoteInChapter`), the same mint (`mint(kind,
    /// door: .chapter(id))`) under the same fence.
    @ViewBuilder
    private func navigatorChapterMintDoor(_ section: ReadingSection) -> some View {
        if let kind = chapterMintKind {
            Button {
                mint(kind, door: .chapter(section.id))
            } label: {
                // Its own copy home's glyph — never the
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
    /// dispatcher; the view only says what a chapter and a post MEAN at this
    /// spot.
    @MainActor
    private func acceptDrop(
        _ items: [BookDragToken],
        chapter chapterSite: BookStructureModel.ChapterDropSite,
        post postSite: BookStructureModel.PostDropSite
    ) -> Bool {
        structure.acceptDrop(
            items, chapter: chapterSite, post: postSite,
            entries: model.entries, viewOrder: model.viewOrder)
    }

    /// The body's end drop zone (N21's twin of the navigator's R19 zone).
    @ViewBuilder
    private func bodyChapterEndZone(_ dropLine: BookDropLine?) -> some View {
        if structure.chaptersActive, structure.reading?.kind == .book {
            Color.clear
                // Tall (44): in the BODY this strip sits after a whole book's prose and
                // is the only "put this chapter last" target there is — a two-chapter
                // book has nowhere else to go. Empty space at the end of a scroll costs
                // nothing. It reaches up over the column's gap after the last row, so
                // the room right under that row takes the drop too (PROVISIONAL
                // P-1232-B4-1); the page's layout is unchanged (the reach's padding
                // gives back what its height takes).
                .frame(height: 44 + BookOutlineHeights.rowSpacing)
                .frame(maxWidth: .infinity)
                .modifier(endZoneDrop(
                    line: dropLine, hover: $bodyDropHover, face: .page, reach: BookOutlineHeights.rowSpacing))
                .padding(.top, -BookOutlineHeights.rowSpacing)
        }
    }

    /// **The book target under a drag**, per face (the page's, the
    /// navigator's): set by that target's arrival and cleared only by ITS
    /// leaving, so passing from one target to the next never drops the light.
    /// Where the line stands is the one rule's (`bookDropLine`).
    @State private var bodyDropHover: BookDropLine.Hover?
    @State private var navigatorDropHover: BookDropLine.Hover?

    /// **The note row a drag hovers in a LANED gathering**, and the key of
    /// its lane, per face: the LANE lights (`litLane`), never a line between
    /// rows. Kept by the row's id, so passing from one row of a lane to the
    /// next never clears the lane's light, whichever hover act lands first.
    private struct LaneRowHover: Equatable {
        let postID: String
        let key: String
    }

    @State private var bodyLaneRowHover: LaneRowHover?
    @State private var navigatorLaneRowHover: LaneRowHover?

    /// A laned gathering's note row's hover act on `state`.
    private func laneRowHover(
        _ state: Binding<LaneRowHover?>, _ entry: Queries.ReadingEntry
    ) -> (Bool) -> Void {
        let key = BookListRows.rowLane(entry).key
        return { on in
            if on {
                state.wrappedValue = LaneRowHover(postID: entry.postID, key: key)
            } else if state.wrappedValue?.postID == entry.postID {
                state.wrappedValue = nil
            }
        }
    }

    /// The lane a row hover lights — only where the move into it can work for
    /// the note in flight (`dropLights`, the planner's own answer); nil
    /// otherwise, and off a laned gathering.
    private func litLane(by hover: LaneRowHover?) -> String? {
        guard structure.lanesActive, let hover else { return nil }
        let site: BookStructureModel.PostDropSite = hover.key == "unfiled" ? .unfiled : .chapter(hover.key)
        return structure.dropLights(site, entries: model.entries) ? hover.key : nil
    }

    /// **Where a BOOK's lit drop line stands on a face** (nil: nothing lit)
    /// — the one rule (`BookDropLine`) over what is in flight, the target
    /// under the cursor and the book's own order. A gathering's targets light
    /// by their own rules (`BookStructureModel.dropLights`). O(entries), read
    /// once per body while a drag hovers.
    private func bookDropLine(_ hover: BookDropLine.Hover?) -> BookDropLine? {
        guard let hover, let reading = structure.reading, reading.kind == .book else { return nil }
        let entries = model.entries
        return BookDropLine.line(
            carrying: structure.inFlight, over: hover, groups: structure.grouped(entries: entries),
            entries: entries, sections: structure.sections,
            reposition: structure.repositionsOnDrop(viewOrder: model.viewOrder),
            frozen: reading.locked)
    }

    /// A book target's hover act on `state`: its arrival names it, its
    /// leaving clears it only while it is still the one named.
    private func dropHover(
        _ state: Binding<BookDropLine.Hover?>, _ hover: BookDropLine.Hover
    ) -> (Bool) -> Void {
        { on in
            if on {
                state.wrappedValue = hover
            } else if state.wrappedValue == hover {
                state.wrappedValue = nil
            }
        }
    }

    /// Whether a chaptered book's end zone wears `line`: a note landing last,
    /// or a chapter landing last while no "unfiled" heading stands after the
    /// chapters (where it does, that heading wears the line).
    private func endZoneLit(_ line: BookDropLine?) -> Bool {
        switch line {
        case .bookEnd?: true
        case .afterChapters?: !structure.grouped(entries: model.entries).contains { $0.section == nil }
        default: false
        }
    }

    /// VX-1037 (L-8): Rename Lane…'s ask — the lane and the field.
    @State private var renameLaneTarget: Int?
    @State private var renameLaneName = ""
    @State private var renameLanePlaceholder = BookLanesCopy.renameField
    /// VX-1037: the lane heading (or "unfiled") under a drag — the navigator's
    /// and the page's, each its own.
    @State private var navigatorLaneDropTarget: String?
    @State private var bodyLaneDropTarget: String?

    // (The navigator's "you are here" is ONE pure table, `BookNavigatorMark`
    //  (`BookOutlineViewed.swift`), read by the rows' own label views below:
    //  Outline marks the note the page is showing, every other mode the
    //  shipped rule — the focused post, and in the SPREAD both pages on
    //  screen.)

    /// **One SMALL row of the Outline's column** — a heading or a collapsed
    /// note's card — virtualized by `OutlineRunRow` at the height the manifest
    /// knows for its shape.
    @ViewBuilder
    private func smallRow(
        _ row: BookOutlineRows.Row, rooms: BookLanes.EmptyLaneRooms, first: Bool,
        dropLine: BookDropLine?, litLane: String?, _ proxy: ScrollViewProxy
    ) -> some View {
        let air = headingAir(first: first)
        switch row {
        case .chapter(let section):
            OutlineRunRow(
                anchorID: row.id, shape: BookViewModel.headingShape(.chapterHeading, first: first),
                bornNear: runRowBornNear(row.id), book: self, model: model, proxy: proxy
            ) {
                chapterHeader(section, air: air, dropLine: dropLine)
            }
        case .unfiledHeading:
            // UNFILED trails the chapters (ratified, QUESTIONS #26(b)) — the
            // grouping brain's order, rendered, never re-decided here.
            OutlineRunRow(
                anchorID: row.id, shape: BookViewModel.headingShape(.unfiledHeading, first: first),
                bornNear: runRowBornNear(row.id), book: self, model: model, proxy: proxy
            ) {
                if structure.lanesActive {
                    // VX-1037: a lane move's target too.
                    laneUnfiledHeader(emptyAbove: rooms.airAbove[row.id], air: air)
                } else {
                    Text(tokens.chromeLabel("unfiled"))
                        .font(tokens.heading)
                        .foregroundStyle(tokens.muted)
                        .padding(.top, air)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        // A chapter landing last lands before this heading;
                        // a note joining the unfiled notes where the order
                        // places it lights under its name.
                        .unfiledHeadingDropLine(dropLine, tokens: tokens, probe: unfiledHeadingSite(.page))
                }
            }
        case .lane(let lane):
            // VX-1037 (L-4): a lane heading where a chapter heading stands —
            // the empty ones too (a drop target and a "+").
            OutlineRunRow(
                anchorID: row.id, shape: BookViewModel.headingShape(.chapterHeading, first: first),
                bornNear: runRowBornNear(row.id), book: self, model: model, proxy: proxy
            ) {
                laneHeader(lane, emptyAbove: rooms.airAbove[row.id], air: air)
            }
        case .tagHeading(let path, _, _):
            // Smart books keep tag-path sectioning (`grouping_tag_id`) — same
            // heading voice, in the tag's chosen colour where it has one
            // (VX-1134).
            OutlineRunRow(
                anchorID: row.id, shape: BookViewModel.headingShape(.tagHeading, first: first),
                bornNear: runRowBornNear(row.id), book: self, model: model, proxy: proxy
            ) {
                TagNameText(text: path, tag: row.namedTag, fallback: tokens.accent)
                    .font(tokens.title)
                    .padding(.top, air)
            }
        case .note(let entry):
            // A small row's note is collapsed (the column draws an expanded
            // one on its own), so its shape is its card's.
            OutlineRunRow(
                anchorID: row.id,
                shape: model.outlineCardShape(entry.postID), bornNear: runRowBornNear(row.id),
                book: self, model: model, proxy: proxy
            ) {
                postRow(entry, dropLine: dropLine, litLane: litLane)
            }
            .zIndex(tagFieldLift([entry.postID]))
        }
    }

    /// **Whether a small row is born near** (A-1232-11): the page's last
    /// report for its anchor (`landingBox.page`, fed by every row's report and
    /// emptied when the Outline leaves) stands inside the near band —
    /// `NearBand`'s one rule, as the row's own reports decide it. A note
    /// collapsing to its card is the row this is for: its open row stood
    /// there a moment ago, so the card draws its words in its first frame.
    /// No known place — a first mount, a row the page never reported — is
    /// born far, as every row was. Read at the row's first install only (its
    /// `@State` keeps that value); O(1) per row. The place may be stale for a
    /// row that left the column and came back; its first report corrects it
    /// through the hop, as for every row.
    private func runRowBornNear(_ anchorID: String) -> Bool {
        guard let top = landingBox.page.tops[anchorID],
              let height = landingBox.page.heights[anchorID]
        else { return false }
        let distance = NearBand.distance(top: top, height: height, margin: Self.runRowNearMargin)
        return NearBand.decide(distance: distance, near: false, margin: Self.runRowNearMargin) == true
    }

    /// **The air above a heading on the page**: a mid-page heading's
    /// (`BookLanes.headingAir` — the room between the notes above it and its
    /// title), none on the page's FIRST row, which stands at the title
    /// block's own spacing under the controls row (VX-1273, PROVISIONAL
    /// P-1232-B5-2). A first heading never has an empty lane above it, so no
    /// room is lost.
    private func headingAir(first: Bool) -> CGFloat {
        first ? 0 : BookLanes.headingAir
    }

    /// VX-1146 — the room under each EMPTY lane's heading on the page, over
    /// the body's own rows (`BookLanes.emptyLaneRooms`); none off a laned
    /// gathering.
    private func laneRooms(_ rows: [BookOutlineRows.Row]) -> BookLanes.EmptyLaneRooms {
        structure.lanesActive ? BookLanes.emptyLaneRooms(rows: rows) : .init()
    }

    /// Outline's row list (`BookOutlineRows`): chapters from the structure
    /// model where they govern, lanes on a laned gathering, else the tag-path
    /// grammar.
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

    /// **The whole column, as heights and offsets.** Built on
    /// demand — it is arithmetic over the rows in hand (∝ entries, no read,
    /// no layout), and building it fresh is cheaper than keeping it correct.
    /// The rows themselves ask the same brain one row at a time
    /// (`BookViewModel.outlineRowHeight`), so the two can never disagree.
    ///
    /// Offsets are from the FIRST ROW, not from the top of the scroll's
    /// content: the column's own lead (the book's title block and the
    /// vertical padding) is voice- and width-dependent, and nothing here
    /// consumes an absolute offset — the landing addresses rows by anchor,
    /// which is exact because no row's height is estimated. A consumer that
    /// wants the absolute number measures the lead itself.
    var outlineHeightManifest: BookHeightManifest {
        model.outlineHeightManifest(rows: outlineRows)
    }

    /// The badge facts' task key — the ids the book shows.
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

    /// One post in the outline — its own builder, so the row has an INIT
    /// the virtualization counter can ride (the `ReadingFlowView` precedent).
    private func postRow(
        _ entry: Queries.ReadingEntry, dropLine: BookDropLine?, litLane: String?
    ) -> some View {
        let birth = expandedRowBirth(entry.postID)
        return OutlinePostRow(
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
            ticker: titleTicker,
            // A-1232-13: a note opened where the page stood it.
            bornNear: birth.near, bornFloor: birth.floor,
            // R-1233-18: in a book, the row's drop light by the one rule; in a
            // laned gathering, the lane's; in a gathering with no lanes, none.
            bookDrop: rowDrop(entry, dropLine: dropLine, litLane: litLane))
    }

    /// **A page card's drop light.** In a BOOK, the one rule's line
    /// (`bookDropLine`) — and where that rule lights a chapter whole (a drop
    /// that names no slot, as in a stamp order: `intoChapter`), the cards of
    /// that chapter wear the quiet outline beside its heading's line. In a
    /// LANED gathering the order inside a lane is the gathering's, so no line
    /// ever stands between cards: a hover on a card lights that card's LANE —
    /// its heading's line under the name and its cards' quiet outline
    /// (PROVISIONAL P-1232-B2-2) — where the move can work, and nothing over
    /// the note's own lane (the drop there is the teaching offer, spoken after
    /// it). nil in a gathering with no lanes: every drop there is the teaching
    /// offer, which moves nothing, so nothing lights.
    private func rowDrop(
        _ entry: Queries.ReadingEntry, dropLine: BookDropLine?, litLane: String?
    ) -> BookRowDrop? {
        if structure.reading?.kind == .book {
            var outlined = false
            if case .intoChapter(let sectionID)? = dropLine {
                outlined = structure.chapterID(of: entry.postID) == sectionID
            }
            return BookRowDrop(
                lit: dropLine == .aboveNote(entry.postID),
                hover: dropHover($bodyDropHover, .note(entry.postID)),
                outlined: outlined)
        }
        guard structure.lanesActive else { return nil }
        return BookRowDrop(
            lit: false, hover: laneRowHover($bodyLaneRowHover, entry),
            outlined: litLane == BookListRows.rowLane(entry).key)
    }

    /// **Where a note's open row is born** (A-1232-13): the page's last
    /// report for its anchor — its card's, a moment before it opened
    /// (`landingBox.page`, emptied when the Outline leaves) — inside the
    /// expanded rows' near band (`NearBand`'s one rule, the band its own
    /// observer decides by) makes it born near, its surfaces mounted from the
    /// first frame and its row holding that card's height until a surface
    /// has drawn; no known place (a first mount, a row far away) is born far,
    /// its placeholder as before (VX-91's guard on mounting a far row early
    /// unchanged). A row the landing pre-mounts — a mint's arrival, from the
    /// moment it is pending, or a focused note with a memory at this width —
    /// is born as that road has it, never by this rule: it already stands at
    /// its real height from its first frame, and in the live order a mint's
    /// note is delivered as a card BEFORE its arrival opens it, so its card's
    /// report would otherwise make the opened row born near with the card's
    /// floor, and the arrival's one least move was read against a row that
    /// stood elsewhere in its first frame (two more moves and the air under
    /// the note — `MintArrivalScrollTests`). Only the note a SINGLE opening
    /// act opened is born by this rule (`singlyOpenedPostID`): "expand all"
    /// opens every card at once, and born near they would all mount their
    /// surfaces in one frame — the rows it opens are born far, and the near
    /// band realizes them by their own reports (P3, `BookOutlineCostTests`).
    /// Read only at the open row's first install (its `@State` keeps the
    /// value); O(1) per row.
    private func expandedRowBirth(_ postID: String) -> (near: Bool, floor: CGFloat?) {
        guard model.singlyOpenedPostID == postID,
              model.pendingArrival != postID, !model.outlineRowPreMounts(postID)
        else { return (false, nil) }
        let anchor = BookOutlineRows.Row.noteAnchor(postID)
        guard let top = landingBox.page.tops[anchor], let height = landingBox.page.heights[anchor]
        else { return (false, nil) }
        let margin = OutlinePostRow.nearMargin
        let distance = NearBand.distance(top: top, height: height, margin: margin)
        guard NearBand.decide(distance: distance, near: false, margin: margin) == true
        else { return (false, nil) }
        return (true, height)
    }
}

#if DEBUG
/// The Outline's virtualization pin support (the
/// `ReadingFlowMaterialization` precedent): counts `OutlinePostRow`
/// materializations so the P3 pin can assert off-viewport rows are
/// deferred — an unvirtualized outline would realize a row per post in
/// the book, and a text surface per expanded one.
@MainActor
enum BookOutlineMaterialization {
    static var count = 0
}

/// **How many times each small Outline row was MADE** — a new
/// `OutlineRunRow` view with fresh state (its `near` false again) — by book
/// and by the row's anchor. Each view is born holding a `Birth` in a
/// `@State`, which keeps the first value it is given and drops every later
/// initializer's, so a row's body reading a birth it has not read before is
/// a new view of that row. A row that keeps its identity across an act
/// counts one; a row re-made by its neighbours counts again. One book
/// mounted once (the pins' shape): two live views of one row would count
/// each other's bodies. Keyed by the book (`DebugProbeScope`'s reason:
/// suites run in parallel); two numbers per row, so it never grows with the
/// session.
@MainActor
enum BookOutlineRowMakes {
    @MainActor
    final class Birth {
        let serial: Int
        init() {
            BookOutlineRowMakes.serial += 1
            serial = BookOutlineRowMakes.serial
        }
    }

    private static var serial = 0
    private static var rows: [String: [String: (last: Int, makes: Int)]] = [:]

    static func see(_ readingID: String, _ anchorID: String, _ birth: Birth) {
        let seen = rows[readingID]?[anchorID]
        guard seen?.last != birth.serial else { return }
        rows[readingID, default: [:]][anchorID] = (birth.serial, (seen?.makes ?? 0) + 1)
    }

    /// Each row's count of makes so far, for one book.
    static func makes(_ readingID: String) -> [String: Int] {
        (rows[readingID] ?? [:]).mapValues(\.makes)
    }
}


/// The landing oracle: where every REALIZED Outline
/// anchor (`page-<postID>` · `chapter-<sectionID>`) sits, in the scroll's
/// visible space — `0` is the top of the page. Fed by the same geometry
/// reports the landing's convergence reads, so a pin asserts the landing
/// the user sees, not a scroll request that was merely issued.
@MainActor
enum BookOutlineGeometry {
    // **EVERY REGISTRATION BELOW NAMES ITS OWNER** (the rule and its
    // reasons: `Core/Views/DebugOracleOwnership.swift`). The owner is the
    // mounted `BookView`'s `oracleOwner` — its rows read it by environment —
    // and a `BookView` leaving releases ONLY its own: keyed by book alone,
    // the same book in two windows would share every key (the focus door nil
    // after EITHER window's teardown, the navigator answering with the
    // closed window's rectangle — pinned, `DebugOracleTwoWindowTests`). A
    // pin resets through the named door, never by assignment.
    private static var anchorTopStore = OwnedRegistrations<String, CGFloat>()
    private static var rowHeightStore = OwnedRegistrations<String, CGFloat>()
    private static var navigatorFrameStore = OwnedRegistrations<String, CGRect>()
    private static var mastheadTitleLineStore = OwnedRegistrations<String, CGFloat>()
    private static var controlsFootStore = OwnedRegistrations<String, CGFloat>()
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
    private static var runRowFaceStore = OwnedRegistrations<String, Bool>()
    private static var laneMintDoorStore = OwnedRegistrations<String, @MainActor (Int) -> Void>()

    static var anchorTops: [String: CGFloat] { anchorTopStore.current }
    /// **Each anchor row's CURRENT height**, recorded on the same report as
    /// its top and keyed the same way (the anchor id carries the
    /// post/section id, so this is subject-keyed like `anchorTops` beside it
    /// — never "the row"). What the card-drift pin reads: a card whose height
    /// MOVES when its preview read returns is the drift measured on the real
    /// Sherlock book. The landing's own `landingBox.rowHeights` below is
    /// separate — that one is a per-landing change LOG, and this is the
    /// current fact.
    static var rowHeights: [String: CGFloat] { rowHeightStore.current }
    /// The pending landing's report sequence (id · top · hop) — what a pin
    /// prints when a landing does not converge. An append-only LOG, so it is
    /// not a registration (no owner's teardown can erase another's lines);
    /// it is BOUNDED (the `TakeCardGeometry` rule), never growing for a DEBUG
    /// process's whole life.
    static var trace: [String] = [] {
        didSet { DebugOracleLog.bound(&trace) }
    }
    /// **What the NAVIGATOR actually drew** — the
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
    /// **Where the Outline's title block ends** — the foot of its last line
    /// (the controls row, "expand all · collapse all" and the tags switch, or
    /// under it a gathering's in-flow empty sentence), in the page's visible
    /// space like `anchorTops`, keyed by the book: the line the first
    /// heading's distance is measured from.
    static var controlsFeet: [String: CGFloat] { controlsFootStore.current }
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
    /// Each mounted book's ONE focus act
    /// (`BookViewModel.focus`), published by the view whose `@State` holds
    /// the model — the only way a pin over the real shell can make a note
    /// live in the Outline. Keyed by the book's id and OWNED by the view
    /// that published it: the most recently mounted book answers,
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
    /// hand scroll; the test host posts no wheel events).
    static var navigatorPhaseSeams: [String: @MainActor (ScrollPhase) -> Void] {
        navigatorPhaseSeamStore.current
    }
    /// **VX-1148 — what each small Outline row DREW** (`OutlineRunRow`), by
    /// anchor: true for its real content, false for its far placeholder —
    /// recorded in the row's body, so a run-loop sampler after the frame's
    /// commit reads what that frame showed.
    static var runRowFaces: [String: Bool] { runRowFaceStore.current }
    /// **VX-1148 — each mounted book's lane "+" act** (`mint(.gathering, …,
    /// lane:)`, the act every lane "+" renderer performs), published for the
    /// focus door's reason: a button's closure is unreachable from a pin.
    static var laneMintDoors: [String: @MainActor (Int) -> Void] { laneMintDoorStore.current }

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

    static func recordControlsFoot(_ readingID: String, _ foot: CGFloat, owner: UUID) {
        controlsFootStore.publish(foot, for: readingID, owner: owner)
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

    static func recordRunRowFace(_ anchorID: String, real: Bool, owner: UUID) {
        runRowFaceStore.publish(real, for: anchorID, owner: owner)
    }

    static func publishLaneMintDoor(
        _ readingID: String, owner: UUID, _ door: @escaping @MainActor (Int) -> Void
    ) {
        laneMintDoorStore.publish(door, for: readingID, owner: owner)
    }

    /// A `BookView` leaving: its own registrations, every one, and nothing
    /// another window's book still answers for.
    static func release(owner: UUID) {
        anchorTopStore.release(owner: owner)
        rowHeightStore.release(owner: owner)
        navigatorFrameStore.release(owner: owner)
        mastheadTitleLineStore.release(owner: owner)
        controlsFootStore.release(owner: owner)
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
        runRowFaceStore.release(owner: owner)
        laneMintDoorStore.release(owner: owner)
        // VX-291: the Outline's fold controls' frames.
        BookFoldGeometry.release(owner: owner)
        // The masthead's title line and mode row (VX-1106), the List's pane and
        // panel (VX-1105) and the tags switch's last drawing (VX-1103) — each
        // registered under this book's name.
        BookMastheadProbe.release(owner: owner)
        BookListPanelProbe.release(owner: owner)
        BookTagsSwitchProbe.release(owner: owner)
        // VX-1111: the List's row tops and its switch row's frame.
        BookListProbe.release(owner: owner)
        // VX-1146: where each lane drop target stands, on every face.
        LaneDropProbe.release(owner: owner)
    }

    // MARK: - A pin's doors (unconditional — a pin owns nothing)

    static func resetNavigator() {
        navigatorFrameStore.forgetAll()
        mastheadTitleLineStore.forgetAll()
        controlsFootStore.forgetAll()
        navigatorChapterRowStore.forgetAll()
        navigatorNoteRowStore.forgetAll()
        navigatorChapterMarkStore.forgetAll()
        navigatorNoteMarkStore.forgetAll()
        navigatorFollowStore.forgetAll()
    }

    /// VX-562: the pinned line's oracle, for a pin starting clean — ITS OWN
    /// book's three records and no other's: a store-wide wipe would take the
    /// records of any other book still on screen — another window, or one an
    /// earlier test left open — which re-report only when their geometry
    /// moves.
    static func forgetOutlinePins(_ readingID: String) {
        outlinePinLineStore.forget(readingID)
        outlinePinFrameStore.forget(readingID)
        outlineScrollStore.forget(readingID)
    }

    static func forgetAnchorTops() { anchorTopStore.forgetAll() }

    static func forgetRowHeights() { rowHeightStore.forgetAll() }

    static func forgetFocusDoor(_ readingID: String) { focusDoorStore.forget(readingID) }

    static func forgetOpenDoor(_ readingID: String) { openDoorStore.forget(readingID) }

    static func forgetModeDoor(_ readingID: String) { modeDoorStore.forget(readingID) }
}
#endif

/// **THE NAVIGATOR'S ROOM**: chapters with air between them, in a column
/// she can drag wider.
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
    /// A bit bigger, never half the window: a chapter list dragged half the
    /// window wide is not a chapter list; the note's panels keep the brain's
    /// own 640.
    static let maximumWidth: CGFloat = 360
    static let chapterRowHeight: CGFloat = 30
    /// The chapter row's "+" — its hit width at the row's end.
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
    /// **Why the accent and not the wash:** the selected-row wash at the
    /// masthead popover's resting strength (`QuietFill.rest`, wash × 0.55)
    /// measured RGB (10,12,14) on the black room, 1.07:1 — no highlight at
    /// normal viewing.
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
/// A modifier rather than a bare `onGeometryChange`, because it must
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
/// mark is made of: Outline and Read never read the focus (a focus
/// change would re-render every label for a mark that ignores it), the
/// spread and Index never read a viewed note, and the spread's pages are
/// read only in the spread.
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
        // Each mode's own facts only: Outline and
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
/// chapter's note marker (that row IS the note's row, so it wears the
/// note's mark), and in Outline the viewed chapter's mark behind the whole
/// row (`BookNavigatorMark.chapter`): the accent fill with the name in ink
/// (`BookNavigatorLayout.viewedChapterFill`). It owns the row's frame so
/// the fill covers the row, and reaches `washBleed` past it on each side
/// (the sidebar's selected-row grammar) without moving a word. Its own
/// view for the note label's reason, reading only its mode's facts.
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
    /// The room the chapter's "+" takes at the row's trailing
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
/// (VX-724): the position she is reading at, and the book's fixed facts to
/// the right, separated.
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
///   count line — kind + extent at a glance, moved out of the scrolling
///   title block (PROVISIONAL P-562-3 — no duplication). Both halves say
///   ONE note total (`BookOutlineViewed.bar` — the window's floor, "300+",
///   in both). Muted, the chrome's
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
/// landing's re-arm) and where the page stands in its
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

    /// The measured fact: at the page's true bottom the RAW offset stops at
    /// exactly content − container (1983 = 2792 − 809 on the walked book)
    /// while the 40-pt bottom inset — the app's bottom bar — reports in
    /// `ScrollGeometry.contentInsets` without ever becoming scrollable room on
    /// macOS. So `travel` is the REACHABLE maximum of the derived offset, and
    /// `insetBottom` deliberately plays no part (a parameter so the geometry
    /// init hands over the whole fact set): an inset-extended travel would
    /// leave the end clamp 40 pt out of reach forever.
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
    /// An Outline row's landing anchor, at the ROW's level: the id the
    /// scroll reader lands on, and the geometry report the landing converges
    /// on (`BookView.outlineAnchorMoved`). At the row, not inside it — an
    /// unrealized row's inner views do not exist yet, so an id on the card or
    /// the header would be invisible to `scrollTo` until the row happened to
    /// be on screen.
    ///
    /// This is the EXPANDED rows' anchor only — a small row carries the same
    /// report inside `OutlineRunRow`, where one observation serves the
    /// landing, the height learning and the near/far decision at once.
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

/// **One small row of Outline's column: real near the viewport, a
/// manifest-height placeholder far from it — and its landing anchor
/// either way.**
///
/// The expanded notes' self-virtualization, extended downward to the
/// headings and cards, for a measured reason rather than for symmetry: a
/// lazy container answers "how tall is a row I have not realized" with
/// the AVERAGE of the ones it has — so arriving at a landing target
/// de-realizes the rows above it, the column shrinks ~70 pt above the
/// target, and the page slides off the thing it had just landed on
/// (measured: thirteen hops, four seconds; `top = 0` is not a fixpoint of
/// such a column). A height the column ASSERTS cannot do that.
///
/// **What it is NOT:** it is not the closed "one row scale per lazy run"
/// road. The expanded notes — and therefore the ONE live editor — keep their
/// exact identity and position as direct children of the column (P-3's
/// fence); only headings and collapsed cards take this form, and no liveness
/// mechanism is touched. Anchors are kept on every row, realized or not, so
/// `scrollTo(id:)` reaches any row.
///
/// A row keeps its identity — and with it `near` — whatever is inserted,
/// expanded or collapsed around it (each row is one direct child of the
/// column, keyed by its anchor): a row re-made by its neighbours would draw
/// its placeholder until its first report's hop has run, a blank page under
/// an insert (VX-1258).
///
/// A row that must be new where the page already stands — a note collapsing
/// to its card — is BORN near when the page knows its anchor's place inside
/// the near band (`BookView.runRowBornNear`), so it draws its content in its
/// first frame rather than its placeholder (A-1232-11). A row with no known
/// place (every row of a first mount) is born far, so a mount realizes only
/// what its reports find near (P3).
private struct OutlineRunRow<Content: View>: View {
    let anchorID: String
    let shape: BookOutlineHeights.Shape
    let book: BookView
    let model: BookViewModel
    let proxy: ScrollViewProxy
    @ViewBuilder let content: () -> Content
    /// The row's first value only (a `@State` keeps the value it is born with
    /// and drops every later initializer's): far unless `bornNear`, so a far
    /// row never draws real content for one frame; every later change is the
    /// row's own geometry reports' (`OutlinePostRow`'s rule).
    @State private var near: Bool
    #if DEBUG
    @Environment(\.debugOracleOwner) private var oracleOwner
    /// The mark this view was born with (`BookOutlineRowMakes`): a `@State`
    /// keeps its FIRST value and drops every later initializer's.
    @State private var birth = BookOutlineRowMakes.Birth()
    #endif

    init(
        anchorID: String, shape: BookOutlineHeights.Shape, bornNear: Bool,
        book: BookView, model: BookViewModel, proxy: ScrollViewProxy,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.anchorID = anchorID
        self.shape = shape
        self.book = book
        self.model = model
        self.proxy = proxy
        self.content = content
        _near = State(initialValue: bornNear)
    }

    var body: some View {
        #if DEBUG
        // VX-1148's oracle: what this row draws in the frame this body feeds.
        let _ = BookOutlineGeometry.recordRunRowFace(
            anchorID, real: near, owner: oracleOwner ?? DebugOracleOwner.unowned)
        let _ = BookOutlineRowMakes.see(model.readingID, anchorID, birth)
        #endif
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

/// One post in Outline: a card until it is deliberately expanded, and
/// then its prose (read-cheap, or THE one live editor when focused).
///
/// The CARD is the default (QUESTIONS #43(a)); `expand` is the deliberate
/// act (the model tracks the EXPANDED set). Either way it is pure view
/// state — never in-place text folding inside a live TK2 editor (TEXTKIT2
/// §3; AppSpec §12).
///
/// Expansion + focus live on the MODEL — ONE authority. The focused post
/// is expanded because `focus` insists, and `collapse` releases focus, so
/// the two can never disagree.
private struct OutlinePostRow: View {
    let session: AppSession
    let model: BookViewModel
    let structure: BookStructureModel
    let entry: Queries.ReadingEntry
    let tokens: VoiceTokens
    /// The Outline's prose placement, handed down from the
    /// pane that knows its own width (`BookView.outlineGutter`).
    let gutter: ProseGutter
    /// The badge this row wears, or nil — decided by the book
    /// (`BookView.ownershipBadge`), drawn beside the title.
    let badge: OwnershipBadgeFace.Badge?
    /// VX-303: the book's ONE open door (`BookView.openInWrite`) — this row's
    /// expanded header, its collapsed card's body and that card's "open ↗"
    /// all call it with the row's note.
    let onOpenInWrite: (String) -> Void
    /// VX-802: the note-title menu's asks (hosted by the book) and
    /// its roads beyond the book — the header's and the card's right-click.
    let noteDoors: BookNoteTitleDoors
    let noteRoads: BookNoteRoads
    /// VX-1038 (T-1/T-3): the book's tags — the header's pills and "+", drawn
    /// while the book's switch shows tags (nil: a harness mount, no pills).
    let tags: BookCardTagsModel?
    /// VX-1080 (T-2): the book's one title arbiter — which ONE long title may
    /// move (nil: a harness mount; titles rest).
    let ticker: BookTitleTickerModel?
    /// The row's drop light (`BookView.rowDrop`); nil lights nothing.
    let bookDrop: BookRowDrop?

    init(
        session: AppSession, model: BookViewModel, structure: BookStructureModel,
        entry: Queries.ReadingEntry, tokens: VoiceTokens, gutter: ProseGutter,
        badge: OwnershipBadgeFace.Badge? = nil,
        onOpenInWrite: @escaping (String) -> Void = { _ in },
        noteDoors: BookNoteTitleDoors = BookNoteTitleDoors(),
        noteRoads: BookNoteRoads = BookNoteRoads(),
        tags: BookCardTagsModel? = nil,
        ticker: BookTitleTickerModel? = nil,
        bornNear: Bool = false,
        bornFloor: CGFloat? = nil,
        bookDrop: BookRowDrop? = nil
    ) {
        self.bookDrop = bookDrop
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
        self.bornFloor = bornFloor
        _nearViewport = State(initialValue: bornNear)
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
    /// surface — the book's own virtualization of the heavy unit, since no
    /// lazy container holds the column. Its first value only
    /// is the caller's (`bornNear`): a note opened where the page already
    /// stood it inside the near band mounts its surfaces from its first
    /// frame (A-1232-13); every other row starts far, so a far row never
    /// mounts a surface for one frame, and its first geometry report decides.
    @State private var nearViewport: Bool
    /// How far beyond the viewport (in points, above and below) a row still
    /// counts as near — generous, so a surface is realized before it
    /// scrolls into view and released well after it leaves.
    fileprivate static let nearMargin: CGFloat = 2500
    /// **The height an opening note's row holds until its surface has drawn**
    /// (A-1232-13): the height its card stood at a moment ago, so the rows
    /// under it stay where they were rather than standing under an empty
    /// surface (shorter) or the unmeasured guess (`expandedUnknown`, taller
    /// than the page — every row under it off the page for the frames
    /// before the surface drew). nil for a row not born near. Released for
    /// good the first time a surface says it shows the note (`floorReleased`);
    /// a remembered size, when there is one, already reserves the real height
    /// (`StableSurface`), which stands above this floor.
    let bornFloor: CGFloat?
    @State private var floorReleased = false
    /// The placeholder height for an expanded note the column has never
    /// measured (expanded far away, by "expand all"); it corrects when the
    /// row nears the viewport.
    private static let unmeasuredSurfaceHeight: CGFloat = 800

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
    /// frame**: the model primes every entry's opening words in one bounded
    /// read as the entries arrive (`BookViewModel.adopt`), so there is no
    /// moment at which this row knows less than it will know. A row that
    /// fetched its own preview would grow from 46 pt to 103 pt whenever that
    /// read returned — 854 pt of column drift on the real Sherlock book, AFTER
    /// a landing had already arrived.
    private var excerpt: String { model.cardPreview(entry.postID) }

    var body: some View {
        Group {
            if model.isExpanded(entry.postID) {
                // ONE expanded shape for both states (VX-75): in one ZStack the read
                // surface keeps its identity across the focus flip and is released only
                // once the editor has drawn the note at its real height — two separate
                // branches would dismantle the read surface at once while the editor is
                // still born empty, a blank row every frame until its first projection.
                // P-3 holds: the read surface is never live, and there is still exactly
                // one live editor.
                let isLive = model.liveFocusedPostID == entry.postID
                VStack(alignment: .leading, spacing: 6) {
                    // The HEADER is the handle, not the prose: an expanded post shows a
                    // text surface, and a drag over it would fight selection. The focused
                    // note's editor renders NO bar here — its doors are in the sidebar's
                    // note box — so the row is the prose at Write's measure and nothing
                    // else.
                    postHeader
                        .bookDropRow(self, tokens: tokens)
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
                                            // Focus FIRST (PROVISIONAL), then the fan panel opens on the
                                            // one live surface.
                                            model.focus(entry.postID, fanBlock: blockID)
                                        },
                                        onShowing: {
                                            readShowing = true
                                            floorReleased = true
                                        })
                                }
                                .id("read-\(entry.postID)")
                                .onAppear { materialized() }
                                .onDisappear { readShowing = false }
                            }
                            // VX-82: the editor lingers after focus leaves — visible, no hit
                            // testing, never first responder — until the fresh read surface above
                            // has drawn the note (`readShowing`), the exact mirror of the forward
                            // swap's hold; `isLive` alone would unmount it while that surface is
                            // still empty, a reserved-height blank beat ∝ the story. A re-click
                            // during the beat finds it still mounted: instant return.
                            if isLive || (liveShowing && !readShowing) {
                                StableSurface(
                                    known: model.rememberedSurfaceSize(entry.postID),
                                    followsShrinks: true,
                                    // The settle is the ONE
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
                                        onLiveShowing: {
                                            liveShowing = true
                                            floorReleased = true
                                        })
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
                .frame(minHeight: floorReleased ? nil : bornFloor, alignment: .top)
                .modifier(NearViewportObserver(near: $nearViewport, margin: Self.nearMargin, space: BookView.outlineSpace))
            } else {
                collapsedPostCard
                    .bookDropRow(self, tokens: tokens)
                    .frame(maxWidth: BookView.proseColumn, alignment: .leading)
                    .padding(.bottom, 2)
                    .onAppear { materialized() }
            }
        }

    }

    /// The far expanded row's stand-in: exactly the surface's remembered
    /// height (so the column's geometry is what it will be when the row
    /// nears), or the unmeasured fallback. The order is
    /// remembered-at-this-width → the lengths estimate → a remembered size
    /// from another width → the unmeasured constant
    /// (`BookViewModel.outlineSurfaceHeight` states each step's reason): a
    /// width her memories were not taken at falls to an estimate built from
    /// this note's own block lengths rather than straight to 800 pt (a
    /// 20,848-pt first-aim error, measured).
    ///
    /// **The third step deliberately does NOT check the record's WIDTH**
    /// (its TYPOGRAPHY is checked — `SurfaceSizeMemory.size` refuses a record
    /// stamped under another voice). A placeholder is a GUESS, and a note's
    /// height measured at 696 pt is a far better guess for the same note at
    /// 500 pt than `unmeasuredSurfaceHeight` — off by the width ratio rather
    /// than by twenty-five times. The place a wrong width must never be
    /// believed is the RESERVATION, and `StableSurface.reserved` refuses it
    /// there (`stableSurfaceWidthTolerance` — pinned twice, once on a
    /// persisted record). The reading flow makes the same split through one
    /// brain (`FlowHeightEstimate.honestHeight`), where it has an estimate to
    /// fall back to.
    private var surfacePlaceholder: some View {
        Color.clear.frame(height: model.outlineSurfaceHeight(entry.postID))
    }

    /// The virtualization count (`BookOutlineMaterialization`): a row counts
    /// when it renders REAL content — a card, or an expanded note's text
    /// surface — never a far row's placeholder (not at the row's init, which
    /// runs for every row; the P3 fact the pin guards is how many SURFACES
    /// exist).
    private func materialized() {
        #if DEBUG
        BookOutlineMaterialization.count += 1
        #endif
    }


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

    /// The row's own drag/drop contract, shared by both forms
    /// (collapsed card and expanded header) through `bookDropRow`.
    fileprivate var dragPayload: BookDragToken {
        // VX-1037: a laned gathering also records the note in flight, so the
        // lane headings light only where its move can work.
        structure.postDragPayload(entry.postID)
    }

    /// Where this row stands as a drop target, for the DEBUG drop-region
    /// oracle (`LaneDropProbe`).
    fileprivate var dropSite: LaneDropSite {
        LaneDropSite(
            readingID: structure.readingID, face: .page,
            name: LaneDropSite.noteName(entry.postID), site: .post(entry.postID))
    }

    fileprivate func accept(_ items: [BookDragToken]) -> Bool {
        structure.acceptDrop(
            items, chapter: .post(entry.postID), post: .post(entry.postID),
            entries: model.entries, viewOrder: model.viewOrder)
    }

    /// The post's heading in the book's own voice: the title reads
    /// as a title; the doors — collapse, and out into the full editor —
    /// recede to quiet chrome beside it, because this is a page she writes
    /// on, not a catalog row.
    private var postHeader: some View {
        // ONE header line (VX-1038) — the title and its doors lead; the note's
        // pills trail at the far right, wrapping there when many, or taking
        // their own row under a title that fills the line (`BookCardHeaderLine`).
        BookCardHeaderLine(ownRowIndent: Self.titleIndent) {
            HStack(spacing: 6) {
                // The ONE collapse door — it releases focus too,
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
                // The door OUT of the book into the post's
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
        // The note-title menu (VX-802); the `page-<id>` landing anchor is the
        // ROW's (`BookView.outlineAnchor`).
        .contextMenu {
            BookNoteTitleMenu(
                structure: structure, postID: entry.postID, title: entry.displayTitle,
                pinned: entry.pinned, doors: noteDoors, roads: noteRoads,
                currentLane: BookStructureModel.destination(of: entry))
        }
    }


    /// The collapsed card — this surface's DEFAULT form (QUESTIONS #43(a)).
    /// The card BODY opens the post in the full editor; the ▸ disclosure
    /// unfolds it in place. Each target does what it looks like.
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
                        // A 22-pt target grown OUTWARD (VX-291) — the card lays out what it
                        // always did, so its learned height holds, and a near miss no longer
                        // opens the note.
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
                        // The badge family, beside the title.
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
                // The excerpt stays on the card, and the note's facts are not under it:
                // the sidebar's note box carries them, for whichever note the book is
                // pointing at.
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
            // The card's ground is a rounded SHAPE, never a clip: the "+"
            // field's matches hang past the card's foot over the rows below
            // (the row lifts itself above them — `tagFieldLift`), and a clip
            // here cut them at the card's edge. Nothing else in the card
            // reaches its edge (its padding; the title's ticker clips itself).
            .background(tokens.card, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(tokens.line, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // VX-1080: the pointer on the card claims the ticker for its title.
        .onHover { ticker?.pointer(entry.postID, isOn: $0) }
        // The card's hover carries its badge's sentence.
        .help(OwnershipBadgeCopy.rowHelp(
            "Click to open this note in the full editor; ▸ unfolds it here", badge: badge))
        // VX-802: the note-title menu.
        .contextMenu {
            BookNoteTitleMenu(
                structure: structure, postID: entry.postID, title: entry.displayTitle,
                pinned: entry.pinned, doors: noteDoors, roads: noteRoads,
                currentLane: BookStructureModel.destination(of: entry))
        }
        // Step 3 points at the first story's card (the card's body
        // IS the door into the note's own page).
        .tourAnchor(.outlineCard(entry.postID), cornerRadius: 10)
    }
}

/// The navigator list's visible height (`NavigatorListFill`'s one input).
@Observable
final class BookNavigatorListFill {
    var height: CGFloat = 0
}

/// **The navigator's rows stand in at least the list's visible height**, so
/// a chaptered book's end zone — the column's one row that grows — takes the
/// whole room under the last row (no band there that neither lights nor
/// acts). The height is read by a child view, so a resize re-renders this
/// frame alone, never the book.
struct NavigatorListFill: ViewModifier {
    let fill: BookNavigatorListFill
    let active: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if active {
            NavigatorListFillFrame(fill: fill, content: content)
        } else {
            content
        }
    }
}

private struct NavigatorListFillFrame<Content: View>: View {
    let fill: BookNavigatorListFill
    let content: Content

    var body: some View {
        content.frame(minHeight: fill.height, alignment: .top)
    }
}

/// **A page card's drop light** — whether the line stands above this row
/// now (a book's one rule, `BookDropLine`), whether the row wears the quiet
/// lit outline, and the row's hover act (it names the row as the page's
/// target under the drag).
fileprivate struct BookRowDrop {
    let lit: Bool
    let hover: (Bool) -> Void
    /// The row's group is lit whole by a hover on one of its rows — a laned
    /// gathering's lane, or a book's chapter where its order places the note
    /// — so the row wears the quiet lit outline (PROVISIONAL P-1232-B2-2).
    var outlined = false
}

private extension View {
    /// One modifier, both of an outline row's forms: the row drags
    /// (its post) and receives (a chapter snapping to the nearest boundary,
    /// or another post filing into this one's chapter) through the page's
    /// one drop target (`LaneDropTarget`). It lights only as `bookDrop`
    /// says (`BookView.rowDrop` — the false-offer rule): nil lights nothing.
    func bookDropRow(_ row: OutlinePostRow, tokens: VoiceTokens) -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .bookDrag(row.dragPayload, ended: row.structure.dragEnded)
            .modifier(LaneDropTarget(
                tokens: tokens,
                lit: row.bookDrop?.lit ?? false,
                accept: row.accept,
                targeted: { on in row.bookDrop?.hover(on) },
                line: .aboveRow,
                probe: row.dropSite))
            .laneRowOutline(row.bookDrop?.outlined ?? false, tokens: tokens, probe: row.dropSite)
    }

    /// **The quiet lit outline** a laned gathering's row wears while a note
    /// in flight hovers a row of its lane and the move there can work
    /// (PROVISIONAL P-1232-B2-2, the List's face): the line's ink, softened,
    /// round the row — so a lit target is under her eyes where the lane's
    /// heading has scrolled away. It takes no hits.
    func laneRowOutline(_ lit: Bool, tokens: VoiceTokens, probe: LaneDropSite) -> some View {
        overlay {
            if lit {
                RoundedRectangle(cornerRadius: 6)
                    .stroke(tokens.ring.opacity(0.5), lineWidth: 1)
                    .laneDropLineProbe(probe)
                    .allowsHitTesting(false)
            }
        }
    }

    /// A chaptered book's "unfiled" heading wears a book drag's line (the
    /// heading itself takes no drop): at its top while a chapter in flight
    /// would land last, before it (`BookDropLine.afterChapters`); under its
    /// name while a note joins the notes outside every chapter where the
    /// book's order places it (`.intoChapter(nil)` — its rows outlined beside).
    func unfiledHeadingDropLine(_ line: BookDropLine?, tokens: VoiceTokens, probe: LaneDropSite) -> some View {
        let atTop = line == BookDropLine.afterChapters
        return overlay(alignment: atTop ? .top : .bottom) {
            if atTop || line == BookDropLine.intoChapter(nil) {
                Rectangle().fill(tokens.ring).frame(height: 2)
                    .laneDropLineProbe(probe)
                    // A zero-height frame on the seat's edge, its content
                    // top-aligned: the line hangs DOWN from that edge.
                    .frame(height: 0, alignment: .top)
                    .allowsHitTesting(false)
            }
        }
    }
}


/// A reading entry's display title — shared by every book surface's rows.
/// The ONE display brain — title, else the note's
/// date. Kept as a named helper only so the call sites read the same.
private func outlineEntryTitle(_ entry: Queries.ReadingEntry) -> String {
    entry.displayTitle
}


// MARK: - The navigator's note-row door (R-cor-17)

/// ONE door behind every navigator NOTE row — and the collapsed one-note
/// chapter row, which is that note's row: the act is decided by the pure
/// brain (`BookOutlineRows.navigatorNoteRowAct`) and PERFORMED here on the
/// two models, so a pin can drive it without a window and the two Buttons
/// cannot drift (P-1's one-declaration rule). R-cor-17: in Read — Scroll
/// and Pages — the row lands the read page at that story and the
/// navigator never leaves Read; Outline keeps opening the note for
/// editing.
@MainActor
enum BookNavigatorDoor {
    static func noteRowClicked(
        _ entry: Queries.ReadingEntry, model: BookViewModel, structure: BookStructureModel
    ) {
        switch BookOutlineRows.navigatorNoteRowAct(mode: structure.mode, readForm: structure.readForm) {
        case .openTheNote:
            openTheNote(entry, model: model, structure: structure)
        case .showOnSpread:
            // Show the post read-cheap; a post already on the spread stays where
            // it is.
            model.showPost(entry.postID)
        case .turnThePages:
            // The paged reader follows the book's focus to the
            // story's first page — the road the chapter row takes there.
            model.focus(entry.postID)
        case .landTheFlow:
            // The flow consumes the reveal and lands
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

/// **The book view's own words**, pure and static so the pins read the
/// sentences the faces draw.
nonisolated enum BookViewCopy {
    /// The book's count line (the Outline bottom bar's trailing half —
    /// `BookOutlineViewed.bar`): the kind, chapters, notes and the set-aside
    /// count. "gathering", never "smart book"; singular where one (never
    /// "1 chapters"); the archived count rides only when there is one.
    ///
    /// `notesAreAtLeast` — the book's WINDOW is hiding later notes, so the
    /// count is a floor ("300+ notes"), the same total the bar's "note N of
    /// 300+" says (`BookOutlineViewed.bar` feeds both halves from one
    /// value).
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

}

// MARK: - VX-553 — THE BOOK FOOT'S ORDER (data, so a pin can read it)

/// One door at a book's navigator foot. A GATHERING's foot draws only
/// the planner's note door (`.newNote` → `GatheringNoteDoor`) — no
/// "+ new chapter" (VX-616).
nonisolated enum BookFootDoor: Hashable, Sendable {
    case newChapter, newEntry, newNote, restoreChapter
}

/// **The book foot's doors, in order** (VX-553). The two everyday mints
/// stand side by side — "+ new chapter", then "+ new entry" on a
/// journal-trait book or "+ new note" on any other (neither on a
/// FINISHED book) — and the recovery door, drawn only while a deleted
/// chapter waits, comes AFTER them, set apart by `recoveryGap`, never
/// between them. The surface has no overflow or settings door that holds
/// chapter acts, so "after, set apart" is its existing idiom (A-439-5).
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

    /// **A GATHERING's foot** (VX-616): the note door alone, always drawn (it greys
    /// where a note can't land — R-VX214-3). No chapter door: a gathering
    /// holds no notes, so it has no chapters; binding is asked for by name in
    /// the row menu ("Bind into a Book…") or earned by a hand-drag's teaching
    /// offer. No restore door either: a gathering refuses sections.
    static func gathering() -> [BookFootDoor] {
        [.newNote]
    }
}

// MARK: - VX-1036 P7 — a mint in Read lands live

/// **Which book modes a mint door turns to the Outline**: READ, a mode
/// with no live editor of its own (A43 — Read is read-only), so its doors'
/// notes arrive live on the Outline instead of shown on the page; LIST,
/// rows only, no editor (VX-1084 — every mint door ends with the new note
/// on the page, live; PROVISIONAL P-1036-B3-2); and the INDEX: it makes a
/// note live only by a BLOCK landing (`pendingLanding` → its pane's
/// `takePendingLiveBlock`), and a note born in a book has no block yet
/// (`newPostInReading` mints the note alone; the Outline's editor holds an
/// empty note as its open tail, the Index's pane has nothing to go live
/// on), so a mint there would be selected, never live. Outline and the
/// spread land a minted note their own way (`BookViewModel.arrive`).
enum BookReadMint {
    static func turnsToOutline(_ mode: BookStructureModel.ViewMode) -> Bool {
        mode == .read || mode == .list || mode == .index
    }
}

// MARK: - VX-1039 — a chapter's own "+" (N-2)

/// **The chapter door's words** (VX-1039, her R-1036-8): the registry's verb
/// and refusal note (`.newNoteInChapter`, P-1) and the heading door's hover.
/// Its refusals while drawn are the operations layer's own (a full book, a
/// chapter deleted meanwhile — `ReadingsViewModel.plainWords`, the book's line);
/// a finished book draws no mint door at all.
nonisolated enum ChapterMintDoorCopy {
    static let verb = "New Note in This Chapter"
    static let unavailableNote =
        "A note is made in a chapter from the \u{201C}+ new note\u{201D} on its heading, in a book that isn\u{2019}t finished."
    static let help = "A new note at the end of this chapter"
    /// The navigator chapter row's door — a chapter's "+". Its own
    /// constant, never the tags header's (`BookCardTagsCopy.plus`), so a
    /// change to one door's glyph never moves the other's.
    static let plus = "+"
}

/// The shell's one-shot requests a book takes, as ONE value its hook watches
/// (⌥⌘N's mint, VX-1038's tagging act, and the book's row arriving).
struct BookShellRequests: Equatable {
    var mint: UUID?
    var tag: UUID?
    var readingID: String?
}
