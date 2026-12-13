//
//  LibraryCatalogModel.swift
//  Variorum
//
//  The Library catalog's MODEL: the listing's query state (scope · mode ·
//  sort · the day), the ⌘-click pick and its ordering, the info panel's
//  subject, and the bounded per-listing reads (tag chips, note cards). The
//  VIEW is `LibraryCatalogView.swift`; the sort's and the day's own faces
//  are `LibraryTimeFace.swift` and `LibraryDayFilter.swift`.
//

import Foundation
import GRDB // AsyncValueObservation iteration
import Observation
import SwiftUI
import UniformTypeIdentifiers
import VariorumCore

@MainActor
@Observable
final class LibraryCatalogModel {
    enum Scope: String, CaseIterable {
        case all, books, posts, blocks

        /// The segment's word: the face says "Notes" (her noun); the case
        /// keeps the model term.
        var label: String {
            switch self {
            case .all: "All"
            case .books: "Books"
            case .posts: "Notes"
            case .blocks: "Blocks"
            }
        }
    }
    /// The view modes. `notes` is the Apple-Notes-shaped cards (title ·
    /// date · the first bit of text · the book it's in) — a mode beside the
    /// others, never a replacement.
    enum Mode: String, CaseIterable {
        case list, notes, timeline

        /// The segment's word, in ONE home (the `Scope.label` precedent):
        /// the cards view says "Cards" so two "Notes" never sit side by side
        /// at the Library's top (QUESTIONS #176). The case keeps its model
        /// name.
        var label: String {
            switch self {
            case .list: "List"
            case .notes: "Cards"
            case .timeline: "Timeline"
            }
        }
    }

    @ObservationIgnored let session: AppSession
    var scope: Scope = .all
    var mode: Mode = .list

    // MARK: - The All Wings Library (P-1086-A-6)

    /// **Her pick of the All Wings Library** (R-1036-22): this window's, in
    /// memory only — a launch opens in her wing. It is the Library's view
    /// alone: the app's standing wing does not move, so new notes, the
    /// Bookcase, the Pool, tags, the capture doors, the Trash door and
    /// Archived stay where she stands (`notes/plans/vx-1086-execution-plan.md`
    /// §3).
    private(set) var allWingsPicked = false

    /// **The Library shows All wings** — her pick, while a second wing exists:
    /// with one wing, or once the last other wing is gone, the Library is the
    /// wing she stands in.
    var showsAllWings: Bool { allWingsPicked && session.wing.wingCount > 1 }

    /// The All Wings Library's own key (`AllWingsLibraryKey.place`).
    nonisolated static let allWingsKey = AllWingsLibraryKey.place

    /// **What the listing's place is keyed on** — the wing she stands in, or
    /// the All Wings Library's own key. The remembered place reads it, and so
    /// does a one-wing listing's re-ask (`LibraryCatalogView.listingKey`), so
    /// the cross-wing follow after opening a row (which moves the standing
    /// wing) never starts an All Wings Library over.
    var wingKey: String { showsAllWings ? Self.allWingsKey : session.wing.currentID }

    /// The ▾ list's "All wings" (P-1086-A-5). Writes the pick; the view's
    /// re-ask (`LibraryCatalogView.listingKey`) reads the new question.
    func showAllWings() {
        allWingsPicked = true
    }

    /// **Back to the wing she stands in** — any deliberate wing switch, or the
    /// Library masthead's word pressed while it reads "all wings". Answers
    /// whether the Library was showing All wings.
    @discardableResult
    func leaveAllWings() -> Bool {
        let was = showsAllWings
        allWingsPicked = false
        return was
    }

    /// The span the LISTED rows were read over — the next pages ask the same
    /// (`loadMoreNotes`); the key they were read under (`listingAppeared`).
    @ObservationIgnored private(set) var listedSpan: WingSpan = .one("")
    @ObservationIgnored private(set) var listedWingKey = ""

    /// **Each listed wing's tag vocabulary, in the All Wings Library**
    /// (VX-1041): a row's tag "+" suggests its OWN wing's tags, never the
    /// standing wing's — a pick names a path the row's wing then adopts. Read
    /// once per span and again after an act on the listing's rows
    /// (`vocabulariesSpan`), ∝ the listed wings' tags; empty on a one-wing
    /// listing, whose rows read the standing wing's held vocabulary.
    private(set) var wingVocabularies: [String: [Tag]] = [:]

    /// The tags a row's "+" suggests: its own wing's in All wings, else the
    /// standing wing's (`standing` — the window's held vocabulary).
    func suggestedTags(for hit: Queries.CatalogHit, standing: [Tag]) -> [Tag] {
        hit.wingID.flatMap { vocabulary(ofWing: $0, standing: standing) } ?? standing
    }

    /// One listed wing's vocabulary in the All Wings Library: the wing she
    /// stands in reads `standing`, the window's live one, so a tag renamed or
    /// deleted there outside a row act is never offered by its old path (a
    /// pick would mint it again); another wing's is the span's held read.
    func vocabulary(ofWing wing: String, standing: [Tag]) -> [Tag]? {
        wing == session.wing.currentID ? standing : wingVocabularies[wing]
    }

    // MARK: - The view and the scope switch each other

    /// The Cards view renders NOTES only, so a scope over it that claims
    /// anything else (All, Books, Blocks) would say "No notes match" over a
    /// full library. Pure, both halves: picking Cards moves ANY scope to
    /// Notes; picking any scope but Notes while in Cards moves the view to
    /// List (R-LWP-6). List and the Timeline are untouched; leaving Cards
    /// never moves the scope back.
    nonisolated static func scope(afterPicking mode: Mode, from scope: Scope) -> Scope {
        mode == .notes ? .posts : scope
    }

    nonisolated static func mode(afterPicking scope: Scope, from mode: Mode) -> Mode {
        mode == .notes && scope != .posts ? .list : mode
    }

    /// **The view picker's door.** Writes the mode and, under the ruling, the
    /// scope it moves; answers whether the QUESTION changed (a moved scope
    /// owes a re-read — the caller spawns `search()`, this file's convention).
    /// The mode's own consequences stay `modeChanged()`'s (the view's
    /// `onChange`).
    @discardableResult
    func pickMode(_ next: Mode) -> Bool {
        mode = next
        let moved = Self.scope(afterPicking: next, from: scope)
        guard moved != scope else { return false }
        scope = moved
        return true
    }

    /// **The scope picker's door.** Writes the scope and, under the ruling,
    /// moves the view off Cards; the caller re-reads (a scope is always a new
    /// question).
    func pickScope(_ next: Scope) {
        scope = next
        mode = Self.mode(afterPicking: next, from: mode)
    }

    // MARK: - The sort (R-Q8)

    /// **What the notes are ordered by**, and which way.
    ///
    /// Written through `setSort`/`setDirection` (which remember it) and read
    /// by `search()`, which hands both to `Queries.searchCatalog` — a
    /// PARAMETER of the one catalog query, never a second listing. The
    /// `.timeline` mode keeps its own order: it IS the timeline.
    private(set) var sort: Queries.LibrarySort
    private(set) var direction: SortDirection

    /// Remembered LOCALLY — the `readModeOutlineShown` class: a posture of
    /// this machine's Library, never a synced `setting` (nothing about how
    /// she is looking at a list is document semantics).
    static let sortKey = "libraryCatalogSort"
    static let directionKey = "libraryCatalogSortDirection"
    /// **Injected**: the suites and her hand walks share the dev-store app's
    /// `.standard`, so a pin that read the real store would be reading
    /// whatever a walk left behind. `.standard` in the app, a scrubbed suite
    /// in the pins.
    @ObservationIgnored private let defaults: UserDefaults

    /// Her pick from the `sort ▾` door. It takes the sort's NATURAL
    /// direction (newest-first for a stamp, A–Z for a name — the reading
    /// every list-sorting control gives), which an explicit direction pick
    /// then overrides until the next sort pick.
    ///
    /// Deliberately no `didSet` task: this writes and remembers, and the
    /// caller spawns `search()` — the convention `query`/`scope` already
    /// follow in this file, so a pin drives exactly the two steps the menu
    /// does.
    func setSort(_ sort: Queries.LibrarySort) {
        self.sort = sort
        direction = LibrarySortFace.naturalDirection(for: sort)
        defaults.set(sort.rawValue, forKey: Self.sortKey)
        defaults.set(direction.rawValue, forKey: Self.directionKey)
    }

    func setDirection(_ direction: SortDirection) {
        self.direction = direction
        defaults.set(direction.rawValue, forKey: Self.directionKey)
    }

    /// Where the catalog's own controls stand. The Timeline mode runs its
    /// OWN listing with its own order, so neither the sort door nor the day
    /// field can act there — a door that cannot act is not rendered (P-2).
    /// A rule on the model rather than an `if` buried in the header, so a
    /// pin can hold it (P-1's own doctrine: gating is data).
    var showsCatalogControls: Bool { mode != .timeline }

    // MARK: - The day filter (R-Q8)

    /// **"Notes edited on this day"**, or nil for the whole Library. A
    /// canonical `yyyy-MM-dd` key in HER calendar; `search()` converts it to
    /// the store's UTC window through core's one pure rule (`DayBounds`).
    ///
    /// Deliberately NOT remembered: the sort is a posture of how she likes
    /// her Library, and a filter is a question she asked once. A Library that
    /// reopened tomorrow still narrowed to yesterday — with most of her notes
    /// invisible — is the invisible-state hazard, not a convenience.
    ///
    /// **The door's RANGE** (`when ▾` → on a day… · between days… · any
    /// day; R-13o-13): the armed value is a run of days, first through last
    /// inclusive; one day is a run of one.
    private(set) var editedRange: LibraryDayRange?

    /// **The armed range's FIRST day** — nil when no day is armed; a one-day
    /// range IS its day (the one-day callers and pins read it through this
    /// name).
    var editedOn: String? { editedRange?.first }

    /// nil clears. Same convention as `setSort`: this writes, and the caller
    /// spawns `search()`, so a pin drives exactly the two steps the field
    /// does.
    ///
    /// **Arming a day moves a books/blocks scope to Notes** (QUESTIONS #104).
    /// A day names notes — the books and blocks arms stand down while one is
    /// armed — so a scope still pointing at a kind the day cannot answer
    /// would leave an EMPTY listing under a disabled picker, with ✕ the only
    /// escape. Moving the value is the smaller harm than that dead end.
    func setEditedOn(_ day: String?) {
        // A key that is not a real day would filter by a guess; refusing it
        // leaves the Library as it was (`DayBounds`' own nil rule, one layer
        // up so the model never holds a value the query would drop).
        guard let day else { editedRange = nil; return }
        guard let range = LibraryDayRange(day: day) else { return }
        setEditedRange(range)
    }

    /// **The `when` door's range** — the same door as `setEditedOn`, a run of
    /// days wide: nil clears; arming moves a books/blocks scope to Notes
    /// (QUESTIONS #104). The caller spawns `search()`.
    func setEditedRange(_ range: LibraryDayRange?) {
        editedRange = range
        guard range != nil else { return }
        if scope == .books || scope == .blocks { scope = .posts }
        // A day names NOTES and a mode facet names BOOKS — together they
        // answer nothing, so the day she arms takes the facet's place (the
        // facet's chip is not offered while a day is armed —
        // `LibrarySearchRouting.offersBookState`).
        searchState.setBookState(nil)
    }

    /// **The day the empty answer may speak about** — nil when something the
    /// day's sentence cannot honestly describe is also narrowing the listing.
    ///
    /// The sentence asserts a fact about the DAY (*"No note's last edit or
    /// savepoint falls on Sep 9."*), so it may only be spoken when the day is
    /// what emptied the listing. A typed query is handled by the WORDING (the
    /// face names the query too); a scope the day cannot answer is handled
    /// here, by silence — the plain `Nothing matches.` is honest where the
    /// day's sentence would not be. `setEditedOn` makes that case unreachable
    /// by moving the scope, so this is the guard that keeps it unreachable
    /// rather than a path she can walk.
    var dayForEmptyAnswer: String? { rangeForEmptyAnswer?.first }

    /// The same guard, the whole armed range (what the empty answer's
    /// sentence names: one day, or between two).
    var rangeForEmptyAnswer: LibraryDayRange? {
        guard let editedRange else { return nil }
        switch scope {
        case .all, .posts: return editedRange
        case .books, .blocks: return nil
        }
    }
    /// Set by the view's binding, which also spawns `search()` — no hidden
    /// didSet task (deterministic under test; the generation guard orders
    /// the UI's unordered spawns).
    ///
    /// **The field IS the one finder** (R-13o-7): its text is read into the
    /// search AST (`LibrarySearchQuestion`); a question with WORDS is the
    /// SEARCH STATE (`searchState` — the answer sheet).
    var query = ""

    /// **VX-350 — the 🔍 door's field is open** (the narrow class only shows
    /// the field while this is so — `LibraryControlsFlow.searchOpen`). HER
    /// state, set by her acts alone — the 🔍 press, or the field taking the
    /// keyboard — and never by the text, so neither typing nor a search asked
    /// from elsewhere (a tag chip, the band) adds or removes the field's line.
    /// Session-only, like the rest of the catalog's view state.
    var searchFieldOpened = false

    /// What a press of the 🔍 door does (VX-350, PROVISIONAL P-VX350-2).
    enum SearchTogglePress: Equatable {
        /// The field opens below the controls, the caret in it.
        case openAndFocus
        /// The field is open and holds a question: the caret goes back into
        /// it (a question is never hidden by a press).
        case focus
        /// The field is open and empty: it closes.
        case close
    }

    /// The 🔍 door pressed: open → caret; open with a question → caret;
    /// open and empty → closed.
    func pressSearchToggle() -> SearchTogglePress {
        guard searchFieldOpened else {
            searchFieldOpened = true
            return .openAndFocus
        }
        if !query.isEmpty { return .focus }
        searchFieldOpened = false
        return .close
    }

    /// **VX-822 — the sidebar field's ⏎ hands its question here** (R-819-4:
    /// "⏎ … moves her into the Library, text carried"). A PENDING ask the
    /// view takes — at once when the Library is on screen, else at its mount —
    /// by giving this field the keyboard, the caret at the end of the words;
    /// the field opens where the narrow class hides it (her act, by handoff —
    /// the 🔍 press's own `searchFieldOpened`).
    private(set) var searchFieldWantsKeyboard = false

    func askSearchFieldForKeyboard() {
        searchFieldOpened = true
        searchFieldWantsKeyboard = true
    }

    /// The view taking the ask — true exactly once per ask.
    func takeSearchFieldKeyboardAsk() -> Bool {
        defer { searchFieldWantsKeyboard = false }
        return searchFieldWantsKeyboard
    }

    /// **VX-822 — the sidebar field's words land as the Library's question**
    /// (R-819-4). `startingANewSearch`: the field went from empty to typed
    /// (`SidebarSearchFieldRule.Act.start`). The caller spawns `search()`
    /// (this file's convention) and lands the Library where it is not shown.
    func takeSidebarQuestion(_ words: String, startingANewSearch: Bool) {
        // The field opens empty and clears after every handoff, so every
        // question it starts is a fresh hunt — a NEW search (R-819-2):
        // relevance, and no facet carried over from the question it replaces
        // (exactly what a cleared field resets — the day and the scope stay,
        // as there). Refining its own question keeps, as refining keeps.
        if startingANewSearch { searchState.resetFacet() }
        // One engine, one finder: the field's words ARE this model's ONE
        // question — the field holds no search state of its own, mints no
        // second road, and the catalog asks in its own scope (the wing she
        // stands in, or the All Wings Library — VX-1041).
        query = words
        // The Timeline takes no question, so a Library standing in it moves
        // to List as the words land (R-819-4's live answer as you type; the
        // Cards rule's precedent — a view that cannot show the answer yields;
        // PROVISIONAL A-819-L1). Her mode does not come back when the search
        // ends (no hidden memory). ⌘K's road and the Library's own field are
        // untouched. On screen the view's `modeChanged` follows as for her
        // own pick.
        if mode == .timeline { pickMode(.list) }
    }

    /// **The search state's own brain**: the question, the band's numbers,
    /// the Books section, the groups and their expansions. Owned here the
    /// way `bookRowDoors` is; this model routes the field's question to it
    /// and lands the note groups' heads in `noteHits`.
    @ObservationIgnored let searchState: LibrarySearchModel
    /// **Where each Library pane was left, and from what** (its own file,
    /// `LibraryCatalogPlace.swift`; VX-823): it lives HERE because the model
    /// outlives the view, which dies with every note opened.
    @ObservationIgnored let placeMemory = LibraryPlaceMemory()
    /// **The listing, by kind.** Every book of the wing; the NOTES paged in
    /// as she scrolls (`LibraryCatalogPaging.swift` — keyset pages, never a
    /// cap). **In the search state** the books are the Books section's and
    /// the notes are the answer sheet's NOTE GROUPS' heads, in rank order —
    /// so the pick, the bulk bar, the info panel and the near window's extras
    /// keep working while she searches. Written only by this file's reads and
    /// the paging extensions.
    var bookHits: [Queries.CatalogHit] = []
    var noteHits: [Queries.CatalogHit] = [] {
        // The one flag the catalog's own body reads: a page landing changes
        // `noteHits` but never this, so the catalog does not re-evaluate per
        // page — only the paged list does.
        didSet { if hasNoteRows == noteHits.isEmpty { hasNoteRows = !noteHits.isEmpty } }
    }
    /// The listing has note rows at all (the section and the empty answer).
    private(set) var hasNoteRows = false
    /// **The blocks a `#tag` typed alone names in the Blocks scope** (a tag
    /// alone narrows the Library, and the Blocks scope narrows by BLOCK-level
    /// tags; VX-84a), a SET answered whole (`Queries.catalogTaggedBlocks`).
    /// Empty on every other road.
    private(set) var blockHits: [Queries.CatalogHit] = []
    /// Everything listed, in the listing's order (books · notes · blocks).
    /// The block arm answers ONE question only: a tag typed alone in the
    /// Blocks scope (a typed question with words is the search state, where
    /// named blocks and scraps join the grouped answer sheet).
    var hits: [Queries.CatalogHit] { bookHits + noteHits + blockHits }

    /// **The text-less question the listed notes are narrowed by** (VX-84a):
    /// the `#tag` typed alone, so the NEXT page of notes asks the same
    /// narrowed question its first page did. nil on every other road.
    @ObservationIgnored private(set) var listedNarrowing: SearchQuery?

    // MARK: - The notes' paging state (the extension is the brain)

    /// Where the next page of notes starts; nil when none follows.
    var notesCursor: Queries.CatalogCursor?
    /// Another page of notes exists beyond what is listed (the probe row's
    /// answer — never a count). The listing asks for it as she nears the end.
    var notesHaveMore = false
    /// A next page is in flight (one at a time) — read, or read and waiting
    /// to land.
    var loadingMoreNotes = false
    /// A page read while she was scrolling, waiting for her to stop (or to
    /// near the end) before it lands (`LibraryCatalogPaging.swift`).
    @ObservationIgnored var pendingLanding: PendingNotesPage?
    /// The listing is moving under her hand (rows coming and going on
    /// screen), and when a row last did; the watch that notices the rest.
    @ObservationIgnored var listMoving = false
    @ObservationIgnored var lastRowMotion = ContinuousClock.now
    @ObservationIgnored var restWatch: Task<Void, Never>?
    /// The last row position a view said was on screen (when the visible set
    /// is momentarily empty between two rows' callbacks).
    @ObservationIgnored var lastSeenPosition = 0
    /// The question the LISTED rows answer. While a newer question is being
    /// read, no page is asked for: its cursor would be the old listing's,
    /// read under the new question's query and sort, and could land after
    /// the new listing — rows out of order, rows skipped.
    @ObservationIgnored var listedGeneration = 0
    /// Each listed note's position (the visible window's arithmetic).
    @ObservationIgnored var noteIndex: [String: Int] = [:]
    /// The listed notes' positions the views say are on screen.
    @ObservationIgnored var visibleNoteIndices: Set<Int> = []
    /// The pages near what is on screen — the window whose extras (chips,
    /// card words) are kept loaded and whose ownership facts are OBSERVED.
    /// UNOBSERVED on purpose: the rows report what is on screen while SwiftUI
    /// lays them out, and a window the views READ would feed back into that
    /// very layout (measured: the Cards view's lazy column looped). The
    /// window acts on the extras and the held facts, never on the views.
    @ObservationIgnored var nearPages: ClosedRange<Int> = 0...0
    /// A window check is queued (the rows' callbacks coalesce into one per
    /// turn, run AFTER the layout that reported them).
    @ObservationIgnored var windowCheckQueued = false
    /// **The owned-by badge facts — HELD for the near window only** (owned
    /// here so the window, not the whole listing, is what it observes). The
    /// last answer each note had; the rows read theirs through their own
    /// slice (`rowExtras(for:)`), never this dictionary.
    @ObservationIgnored var heldFacts: [String: Queries.OwnershipFacts] = [:]
    @ObservationIgnored var ownershipHold: Task<Void, Never>?
    @ObservationIgnored var heldNoteIDs: [String] = []
    /// **VX-268 — who reaches the near window's notes** (the ONE shared icon
    /// on the note rows — List, Cards, the answer sheet's heads), HELD beside
    /// the owned-by facts over the SAME ids (`holdNearFacts`), so the held
    /// region stays a few pages however deep she scrolls. The last answer
    /// each note had; the rows read theirs through their own slice.
    @ObservationIgnored var heldReach: [String: [MCPPlaceReach]] = [:]
    @ObservationIgnored var reachHold: Task<Void, Never>?
    /// **VX-831 — the near window's Private marks** (the closed eye on the
    /// note rows — List, Cards, the answer sheet's heads), HELD beside the
    /// reach over the SAME ids (`holdNearFacts`) — the store's own fact,
    /// drawn only while a client is approved (R-878-K3 — the gated read),
    /// ∝ the window (P1). The last answer
    /// each note had; the rows read theirs through their own slice.
    @ObservationIgnored var heldMarks: [String: Queries.PrivateMark] = [:]
    @ObservationIgnored var markHold: Task<Void, Never>?
    /// **Each built row's own observable slice** (measured — the
    /// `LibraryNoteRowExtras` reason). Made on a row's first build and kept:
    /// a row SwiftUI keeps alive holds its slice, so a slice is never
    /// replaced under it.
    @ObservationIgnored private var rowSlices: [String: LibraryNoteRowExtras] = [:]
    /// The extras as last written, readable WITHOUT observing them (a row's
    /// slice is seeded from these inside the row's own build).
    @ObservationIgnored private var tagsAsWritten: [String: [Tag]] = [:]
    @ObservationIgnored private var cardsAsWritten: [String: NoteCards.Card] = [:]
    /// A merge pushes its own ids into the slices (∝ the page); any other
    /// write pushes every built slice (∝ the rows built — once per act or
    /// question, never per page).
    @ObservationIgnored private var mergingExtras = false
    /// Pages whose chips are loaded for the current listing; pages whose card
    /// words are loaded for the current mode.
    @ObservationIgnored var chipPages: Set<Int> = []
    @ObservationIgnored var cardPages: Set<Int> = []
    /// The listed notes' live tags (whole rows — see `TagChips`). The ROWS
    /// read their own slice (`rowExtras(for:)`); this dictionary stays
    /// observed for every other reader (the bulk bar's untag menu).
    private(set) var postTags: [String: [Tag]] = [:] {
        didSet {
            tagsAsWritten = postTags
            if !mergingExtras {
                for (id, slice) in rowSlices { slice.setTags(postTags[id] ?? []) }
            }
        }
    }
    /// postID → the note card's read-time extras (snippet + books). Loaded
    /// only for what the mode draws (`LibraryCardRead.plan` — Cards every
    /// listed note with its books, List only the rows that lead with their
    /// words, the Timeline none) and only for the pages near the screen —
    /// the same bounded-to-what-is-listed discipline as `postTags`. Rows
    /// read their slice, as for `postTags`.
    private(set) var noteCards: [String: NoteCards.Card] = [:] {
        didSet {
            cardsAsWritten = noteCards
            if !mergingExtras {
                for (id, slice) in rowSlices { slice.setCard(noteCards[id]) }
            }
        }
    }
    private(set) var lastError: String?
    /// Generation-stamped adoption: per-keystroke tasks are unordered; only
    /// the NEWEST read may land.
    private(set) var searchGeneration = 0

    #if DEBUG
    /// **VX-408's pin seam** (DEBUG only; nil everywhere but its pins): awaited
    /// by the listing's one read AFTER its database answer and BEFORE the
    /// generation guard, with that read's generation — so a pin can hold ONE
    /// read's answer until another has landed, the completion order the
    /// serial in-memory test store can never produce on its own. Changes
    /// nothing while nil.
    @ObservationIgnored var listingAnswerGate: (@MainActor (_ generation: Int) async -> Void)?
    #endif

    // MARK: - The ⌘-click pick (P-0)

    /// The notes she has picked. **Model state, not the view's `@State`**:
    /// the routing decision lives where a pin can drive it, never buried in
    /// a gesture closure.
    var selectedPosts: Set<String> = []
    /// The last row a ⌘/⇧-click named — a ⇧-range's other end.
    private(set) var selectionAnchor: String?

    /// The note ids **as this list is showing them**. Both ordered answers
    /// (the ⇧-range, and the confirm's list) come from here, because a `Set`
    /// has none.
    var listedNoteIDs: [String] {
        noteHits.map(\.id)
    }

    /// The pick in list order — what the confirm and the receipt name.
    var selectedNotesInListOrder: [String] {
        listedNoteIDs.filter { selectedPosts.contains($0) }
    }

    /// **The info panel's subject**: the row a body click selected, note or
    /// book. The panel renders while this is set; navigation, a mode switch
    /// and a listing that no longer shows the row all clear it.
    var infoHit: Queries.CatalogHit?

    /// **A click on a note row's BODY.** Her ruled model: a plain click
    /// SELECTS and shows the info panel (never opens — the title and a
    /// double-click are the opening clicks, routed at the view); ⌘ toggles
    /// the pick; ⇧ extends the range. The modifiers decide,
    /// `NoteRowSelection` says what the pick becomes, and the panel follows
    /// the row she last touched.
    func clickNoteRow(_ postID: String, modifiers: NoteRowClickModifiers) {
        let intent = NoteRowSelection.intent(for: modifiers)
        let next = NoteRowSelection.apply(
            intent, row: postID, to: selectedPosts,
            anchor: selectionAnchor, order: listedNoteIDs)
        selectedPosts = next.selection
        selectionAnchor = next.anchor
        infoHit = noteHits.first { $0.id == postID }
        // VX-823 (P-828-12): her next row click ends the return mark.
        placeMemory.clearMarks()
    }

    /// A click on a BOOK row's body — same ruling, the book's facts.
    func selectBook(_ hit: Queries.CatalogHit) {
        selectedPosts = []
        selectionAnchor = nil
        infoHit = hit
        placeMemory.clearMarks()   // VX-823 (P-828-12)
    }

    /// The panel's own close door.
    func closeInfo() {
        infoHit = nil
    }

    /// Drop the pick. Called when the list stops being the surface showing it
    /// — a mode switch, or a delete that consumed it. A bar offering to delete
    /// notes she cannot see highlighted is the invisible-selection hazard.
    func clearSelection() {
        selectedPosts = []
        selectionAnchor = nil
        infoHit = nil
    }

    /// **The view mode changed** — everything the LISTING owns that the new
    /// mode cannot show goes with it: the pick (a mode that draws no
    /// selection must not hold one) and the DAY (the Timeline runs its own
    /// listing, so its door is not drawn, and an armed day left behind there
    /// would keep the scope picker disabled with the only control that could
    /// clear it off screen). One door the view calls, rather than two calls a
    /// future mode could forget one of.
    ///
    /// **The caller RE-READS when it cleared the day**: clearing `editedOn`
    /// changes what the listing should show, and nothing else on a mode
    /// change re-runs `search()` — without the re-read, coming back to List
    /// would draw the DAY's notes under a header reading `on day…` with the
    /// scope picker live again, the invisible-state hazard one step down.
    ///
    /// **SYNCHRONOUS, and it RETURNS whether a re-read is owed**: an `async`
    /// version folding the re-read in would defer `clearSelection()` off the
    /// update in which the mode changed — a `Task {}` body cannot run before
    /// the current synchronous update completes — so the destructive bulk bar
    /// and the info panel, neither of them mode-gated, could draw for a frame
    /// in a mode that shows no selection: exactly what `clearSelection`'s own
    /// doc forbids. The model's convention (write here, the caller spawns the
    /// read) therefore does NOT bend: the answer tells the caller whether to
    /// spawn it, which is the one thing an `onChange` could not work out for
    /// itself.
    func modeChanged() -> Bool {
        clearSelection()
        // VX-823: a mode switch ends the return mark (P-828-12) and starts the
        // new view at its top, as it always did — a mode switch is not a
        // return (`LibraryCatalogPlace.swift`).
        placeMemory.questionChanged()
        // The near window's held facts follow the rows the mode DRAWS —
        // entering the Timeline ends them, leaving re-holds them
        // (`holdNearFacts`' gate; synchronous like the clear above).
        holdNearFacts()
        guard !showsCatalogControls, editedOn != nil else { return false }
        // R3-6: through the one door the field's `private(set)` exists to
        // force — nil takes the same path today, but two writers of one field
        // is how a future clause in that door (QUESTIONS #104's option (c),
        // say) gets skipped on one of the two roads.
        setEditedOn(nil)
        return true
    }

    func deselect(_ postIDs: [String]) {
        selectedPosts.subtract(postIDs)
        if let anchor = selectionAnchor, postIDs.contains(anchor) { selectionAnchor = nil }
    }

    /// **Keep the pick to what the list is SHOWING** — `clearSelection`'s
    /// own standard, applied on the other road that changes what is on
    /// screen. `search()` re-reads `hits` on every typed query and scope
    /// change; a pick left over from one query, its row not drawn under the
    /// next, would put the bulk bar over notes nothing on screen highlights,
    /// let the Tag/Untag menus act on them, and let the labels' counts
    /// disagree with the delete button's own `selectedNotesInListOrder`
    /// ("Delete 5 notes…" deleting 2).
    ///
    /// **Pruned, not cleared.** Clearing on every `search()` would be the
    /// simpler line and the wrong one: `search()` also re-runs after a bulk
    /// tag apply/remove and after a delete, so a pick would evaporate under
    /// the very act it was made for. Intersecting drops exactly the rows that
    /// left, and leaves a pick whose rows are still drawn alone. The mode
    /// rule stays a CLEAR because leaving List mode draws no selection at all.
    private func pruneSelectionToListing() {
        // The info panel follows the listing exactly as the pick does: a
        // panel describing a row the list no longer draws is the same
        // invisible-state hazard.
        if let info = infoHit, !hits.contains(where: { $0.id == info.id }) {
            infoHit = nil
        }
        // The anchor is checked even with an empty pick: toggling the last
        // row off leaves an anchor behind, and a ⇧-click aimed from a row the
        // list no longer draws is the same invisible-state hazard.
        guard !selectedPosts.isEmpty || selectionAnchor != nil else { return }
        let listed = Set(listedNoteIDs)
        selectedPosts.formIntersection(listed)
        if let anchor = selectionAnchor, !listed.contains(anchor) { selectionAnchor = nil }
    }

    /// The book rows' context menu brain (the Bookcase's menu trimmed of
    /// position — `BookRowMenu`, the shared home). Its facts are the LISTED
    /// book hits' rows, read once per listing.
    @ObservationIgnored let bookRowDoors: BookRowDoors

    /// The book hits' ids, in listing order — what the row menus' facts read.
    var listedBookIDs: [String] { bookHits.map(\.id) }

    /// **VX-268 — who reaches each LISTED book and gathering now** (the ONE
    /// icon on the Library's book rows — List, the capped region, the answer
    /// sheet): `Queries.mcpBookReaches(readingIDs:)`, the Bookcase map's own
    /// rule for exactly the listed ids (a gathering by VX-185's truth). Held
    /// while they are listed; the read touches `reading`, `wing` and the
    /// grants store only — never `container`, so it never wakes at autosave
    /// rate. ∝ the listed books (the Library lists its wing's books whole —
    /// the Bookcase's own class).
    private(set) var bookReach: [String: [MCPPlaceReach]] = [:]

    /// VX-268 — hold the listed books' reach while they are listed (the
    /// view's `.task(id: listedBookIDs)` — a new listing restarts it).
    func holdBookReach(_ ids: [String]) async {
        await MCPRowReach.hold(session, { try Queries.mcpBookReaches($0, readingIDs: ids) }) { [weak self] value in
            guard let self, self.bookReach != value else { return }
            self.bookReach = value
        }
    }

    /// **VX-831 — the LISTED books that wear the Private mark** (their own
    /// stamp — and, VX-1007, THE daily Journal's marker; a gathering never —
    /// `Queries.privateBookMarks`), held while they are listed, only while a
    /// client is approved (R-878-K3). Reads `reading` only.
    private(set) var privateBookMarks: [String: Queries.PrivateBookMark] = [:]

    /// VX-831 — hold the listed books' marks (the view's `.task(id:
    /// listedBookIDs)` beside the reach's).
    func holdBookMarks(_ ids: [String]) async {
        await PrivateMarkHold.books(session, ids) { [weak self] value in
            guard let self, self.privateBookMarks != value else { return }
            self.privateBookMarks = value
        }
    }

    init(session: AppSession, defaults: UserDefaults = .standard) {
        self.session = session
        self.defaults = defaults
        self.bookRowDoors = BookRowDoors(session: session)
        self.searchState = LibrarySearchModel(session: session)
        // A remembered value the enum does not PARSE (a hand-edited plist,
        // an older build's key) reads as the shipped default.
        //
        // Only a hand edit reaches a value that parses but no menu row offers
        // (`"last_major_revision"` parses while `LibrarySortFace.offered` does
        // not list it — the door would read with no ✓ on any row); nothing in
        // the app writes it, which is why this is a sentence and not a guard.
        // Validating against `offered` on read is the one line if it ever
        // stops being hypothetical.
        sort = defaults.string(forKey: Self.sortKey)
            .flatMap(Queries.LibrarySort.init(rawValue:)) ?? .lastTouched
        direction = defaults.string(forKey: Self.directionKey)
            .flatMap(SortDirection.init(rawValue:)) ?? .desc
        // The listing is a ONE-SHOT read, so a book archived or deleted from
        // its row menu must re-ask it.
        bookRowDoors.onLanded = { [weak self] in
            Task { await self?.refresh() }
        }
    }

    /// **A NEW QUESTION** (a typed query, a scope, a sort, a direction, a day,
    /// a wing, the archived facet): the listing starts over — every book, the
    /// FIRST page of notes (or, in the search state, of the answer sheet's
    /// groups). The rest arrive as she scrolls (`loadMoreNotes`,
    /// `loadMoreSearchGroups`).
    func search() async {
        // VX-823: a new question starts at the top — every pane's remembered
        // place, and every return mark, go (`LibraryCatalogPlace.swift`).
        placeMemory.questionChanged()
        // VX-408: a NEW question is asked — whichever read lands it next
        // lands it as this question's first page (`read`).
        askedQuestion += 1
        await startOver()
    }

    /// **The SAME question's first page, asked again** — the mount's read when
    /// the pane remembers no place (VX-823: not a new question, so another
    /// pane's place survives it). What `search()` read before VX-823, exactly.
    func startOver() async {
        await read(
            noteDepth: Self.pageSize, groupDepth: LibrarySearchModel.groupPageSize,
            startingOver: true)
    }

    /// **VX-823 — the return's in-place re-ask** to a remembered place's depth
    /// (Q5, `LibraryCatalogPlace.listingAppeared`): `refresh()`'s road with the
    /// place's own depth instead of what is listed.
    func reread(noteDepth: Int, groupDepth: Int) async {
        await read(noteDepth: noteDepth, groupDepth: groupDepth, startingOver: false)
    }

    /// **The one-shot listing FOLLOWS the held one** (VX-384 —
    /// `LibraryViewModel.listingMoves`, VX-231's road, the Bookcase's
    /// `followHeldMove` one surface over). This listing is a one-shot
    /// `search()` answer, re-asked only by its own doors, a wing, a mode and
    /// the deleted-notes signal; any change in WHICH notes the wing holds —
    /// from any door, a row menu's mint included — re-asks it in place
    /// (`refresh` — her scroll and pages kept).
    ///
    /// SINGLE-FLIGHT, never inside the observation's own turn: a move landing
    /// while a re-read runs asks for exactly one more after it. ∝ the listed
    /// rows once per membership move, never per keystroke (P1). An act whose
    /// own door already re-asks (an archive from the row menu) reads twice —
    /// VX-231's accepted double read, one per act.
    @ObservationIgnored private var listingFollow: Task<Void, Never>?
    @ObservationIgnored private var listingFollowAgain = false

    func followListingMove() {
        guard listingFollow == nil else {
            listingFollowAgain = true
            return
        }
        listingFollow = Task { [weak self] in
            guard let self else { return }
            repeat {
                listingFollowAgain = false
                await refresh()
            } while listingFollowAgain && !Task.isCancelled
            listingFollow = nil
        }
    }

    /// **The SAME question, re-asked IN PLACE** after an act on the listing's
    /// own rows (a rename, a tag, an archive, a delete, a wing move, a book's
    /// row menu): every note she has scrolled through is re-read in ONE
    /// statement (∝ what is listed, once per act — never per scroll), so the
    /// list she is halfway down stays where it is instead of snapping back to
    /// its first page. The search state re-reads its groups to the depth she
    /// paged to, the same way.
    func refresh() async {
        await read(
            noteDepth: max(Self.pageSize, noteHits.count),
            groupDepth: max(LibrarySearchModel.groupPageSize, searchState.groups.count),
            startingOver: false, rereadingVocabularies: true)
    }

    /// **VX-408 — the QUESTION token, beside the read generation.** The
    /// generation orders READS (only the newest lands); this says whether
    /// the question a read answers is the one already LISTED. `search()`
    /// bumps `askedQuestion`; a read lands `listedQuestion`. An in-place
    /// re-ask (`refresh` — the listing follow, `.variorumNotesDeleted`, a
    /// row act) that begins while a newer question's own read is still in
    /// flight overtakes that read (its generation is newer) and answers the
    /// current question — so it must land it as the NEW question's first
    /// page, starting over, never in place at the old listing's depth with
    /// the old listing's on-screen positions (the traced edge; pinned by
    /// `VX408ListingRaceTests.aRefreshThatOvertakesANewerQuestionLandsItAsAFirstPage`).
    @ObservationIgnored private(set) var askedQuestion = 0
    @ObservationIgnored private(set) var listedQuestion = 0

    /// The span the held `wingVocabularies` were read over (nil: none held).
    /// A read over the same span keeps them — a keystroke, a sort or scope
    /// pick reads no vocabulary — and an act on the listing's rows re-reads
    /// them (`refresh`, the in-place re-ask every row act runs, a tag made
    /// from a row's "+" included).
    @ObservationIgnored private var vocabulariesSpan: WingSpan?

    /// The one read behind both doors.
    private func read(
        noteDepth: Int, groupDepth: Int, startingOver: Bool, rereadingVocabularies: Bool = false
    ) async {
        searchGeneration += 1
        let generation = searchGeneration
        // VX-408: a read carrying a question not yet listed is that
        // question's first read, whichever door asked.
        let asked = askedQuestion
        let carriesNewQuestion = asked != listedQuestion
        let startingOver = startingOver || carriesNewQuestion
        let noteDepth = carriesNewQuestion ? Self.pageSize : noteDepth
        let groupDepth = carriesNewQuestion ? LibrarySearchModel.groupPageSize : groupDepth
        do {
            let (sort, direction, scope) = (sort, direction, scope)
            // Her day range, in her calendar, converted once (first through
            // last, inclusive — `DayBounds`' range form, the noon-anchored
            // rule); the query compares the store's own UTC text.
            let day = editedRange.flatMap {
                DayBounds(firstDay: $0.first, lastDay: $0.last, calendar: LibraryDayFace.calendar)
            }
            // The field's text as the one AST (R-13o-7/8). A cleared field
            // ends the question, the archived facet with it.
            let question = LibrarySearchQuestion.read(
                query,
                range: day.map { SearchDayRange(field: .edited, start: $0.start, end: $0.end) },
                visibility: searchState.visibility, bookState: searchState.bookState,
                savepoints: searchState.includesSavepoints)
            if question == nil { searchState.resetFacet() }
            // VX-820: the answer sheet's order (relevance unless she picked
            // one for this search — a cleared field reset it just above).
            let order = searchState.order
            // The CURRENT WING's catalog — search scopes by wing; the Library
            // is "everything" in THIS library — or, in the All Wings Library,
            // the wings taking part as the store says them now. A pick left
            // standing when the last other wing went falls back here.
            if allWingsPicked, !showsAllWings { allWingsPicked = false }
            let wing = session.wing.currentID
            let allWings = showsAllWings
            let key = wingKey
            let heldVocabularies = rereadingVocabularies ? nil : vocabulariesSpan
            let listing = try await session.database.read { db in
                try Self.listing(
                    db, question: question, scope: scope, sort: sort, direction: direction,
                    day: day, wings: allWings ? try Queries.allWingsSpan(db) : .one(wing),
                    noteDepth: noteDepth, groupDepth: groupDepth, order: order,
                    vocabulariesHeldFor: heldVocabularies)
            }
            #if DEBUG
            if let gate = listingAnswerGate { await gate(generation) }
            #endif
            guard generation == searchGeneration else { return }  // stale
            listedGeneration = generation
            listedQuestion = asked   // VX-408
            bookHits = listing.books
            noteHits = listing.notes
            blockHits = listing.blocks
            listedNarrowing = listing.narrowing
            listedSpan = listing.wings
            listedWingKey = key
            if listing.vocabulariesRead || !listing.wings.isAllWings {
                if wingVocabularies != listing.vocabularies { wingVocabularies = listing.vocabularies }
                vocabulariesSpan = listing.wings.isAllWings ? listing.wings : nil
            }
            notesCursor = listing.next
            notesHaveMore = listing.next != nil
            searchState.land(
                listing.search, question: question, scope: scope, wings: listing.wings,
                generation: generation, startingOver: startingOver, order: order)
            reindexNotes()
            if startingOver {
                visibleNoteIndices = []
                lastSeenPosition = 0
                // A NEW question drops the slices of notes it does not list,
                // so the dictionary — and the per-write loops over it — stay
                // ∝ the listing, never ∝ every note ever listed this session.
                // A still-listed id KEEPS its slice OBJECT (a live row whose
                // body the Equatable host skips holds its slice, and a
                // replaced one would go stale under it); `filter` keeps the
                // same instances. `refresh` never prunes — it re-reads the
                // same listing in place.
                rowSlices = rowSlices.filter { noteIndex[$0.key] != nil }
            }
            // Whatever page was in hand answered the question before this one.
            pendingLanding = nil
            loadingMoreNotes = false
            pruneSelectionToListing()   // R2-2: the pick follows the listing
            // The extras (chips, card words) are the NEAR pages' only — and a
            // re-asked listing's are all stale, so the window re-reads.
            chipPages = []
            cardPages = []
            nearPages = Self.window(visible: visibleNoteIndices, count: noteHits.count)
            holdNearFacts()
            await loadNearExtras(generation: generation, replacing: true)
            lastError = nil
            // An in-place re-ask keeps the groups she opened open, re-read.
            if !startingOver { await searchState.reloadExpansions() }
        } catch {
            guard generation == searchGeneration else { return }
            lastError = String(describing: error)
        }
    }

    /// What one read returns (the listing's arms; the search state's answer
    /// when the field asks — the sheet with words, the band's numbers and the
    /// association's books for a tag alone).
    struct Listing {
        var books: [Queries.CatalogHit] = []
        var notes: [Queries.CatalogHit] = []
        var next: Queries.CatalogCursor?
        var search: LibrarySearchListing?
        /// VX-84a: the Blocks scope's tagged blocks (a tag alone).
        var blocks: [Queries.CatalogHit] = []
        /// The text-less question the notes were narrowed by (VX-84a).
        var narrowing: SearchQuery?
        /// The wings the read looked in (the next pages ask the same).
        var wings: WingSpan = .one("")
        /// Each listed wing's tag vocabulary — the All Wings Library's only,
        /// and only when this read asked for it (`vocabulariesRead`).
        var vocabularies: [String: [Tag]] = [:]
        var vocabulariesRead = false
    }

    /// **One read, every arm the scope shows** — and only those: a scope
    /// that draws no notes reads none.
    ///
    /// **The field's question decides the road**: words are the SEARCH STATE
    /// (the answer sheet, `LibrarySearchModel.listing` — the books it names,
    /// its note groups' heads as the notes); no question at all is the
    /// shipped listing, unnarrowed.
    ///
    /// **A `#tag` typed WITHOUT words NARROWS THE LIBRARY** (VX-84a):
    /// the catalog's OWN listing — the Books section still the tag's
    /// ASSOCIATED books, the NOTES the tag names (post-level, its subtree;
    /// paged, in the sort door's order — nothing was ranked, so nothing is
    /// fabricated), and in the Blocks scope the BLOCKS it names by their own
    /// (block-level) tags. Every narrowing is the ONE composer's text-less
    /// road (`SearchComposer.listingNarrowing`), so an armed day, a
    /// book-state facet and the archived facet compose with the tag exactly
    /// as they do with words. The band keeps its chips and counts.
    nonisolated static func listing(
        _ db: Database, question: LibrarySearchQuestion?, scope: Scope,
        sort: Queries.LibrarySort, direction: SortDirection, day: DayBounds?, wing: String,
        noteDepth: Int, groupDepth: Int, order: SearchOrder = .relevance
    ) throws -> Listing {
        try listing(
            db, question: question, scope: scope, sort: sort, direction: direction, day: day,
            wings: .one(wing), noteDepth: noteDepth, groupDepth: groupDepth, order: order)
    }

    /// The same read over a span of wings (`WingSpan` — one wing, or the All
    /// Wings Library's): every arm asks the span, and on the All Wings
    /// Library's span each row says its wing and each listed wing's
    /// vocabulary is read for its rows' "+" — unless the caller already holds
    /// them for this very span (`vocabulariesHeldFor`), since they scale with
    /// the wings' tags, not the question.
    nonisolated static func listing(
        _ db: Database, question: LibrarySearchQuestion?, scope: Scope,
        sort: Queries.LibrarySort, direction: SortDirection, day: DayBounds?, wings: WingSpan,
        noteDepth: Int, groupDepth: Int, order: SearchOrder = .relevance,
        vocabulariesHeldFor held: WingSpan? = nil
    ) throws -> Listing {
        var listing = Listing()
        listing.wings = wings
        if wings.isAllWings, wings != held {
            for wing in wings.wingIDs {
                listing.vocabularies[wing] = try Queries.allTags(db, wingID: wing)
            }
            listing.vocabulariesRead = true
        }
        if let question {
            guard question.answers else { return listing }
            let answer = try LibrarySearchModel.listing(
                db, question: question, scope: scope, wings: wings, groupDepth: groupDepth, order: order)
            listing.books = answer.books
            listing.search = answer
            if question.hasWords {
                listing.notes = answer.groups.compactMap(\.note)
                return listing
            }
            // VX-84a (D-1): the tag alone narrows the catalog's own listing.
            listing.narrowing = question.query
            if scope == .all || scope == .posts {
                let page = try Queries.catalogNotesPage(
                    db, query: "", sort: sort, direction: direction,
                    limit: noteDepth, narrowing: question.query, wings: wings)
                listing.notes = page.hits
                listing.next = page.next
            }
            if scope == .blocks {
                listing.blocks = try Queries.catalogTaggedBlocks(db, narrowing: question.query, wings: wings)
            }
            return listing
        }
        // **The day's answer is a SET, so it is not paged**: "which notes did
        // I edit on Sep 8" is answered whole, and the books stand down (they
        // carry no edit stamp).
        if let day {
            guard scope == .all || scope == .posts else { return listing }
            listing.notes = try Queries.searchCatalog(
                db, query: "", limitPerKind: nil, sort: sort, direction: direction,
                editedOn: day, wings: wings)
            .filter { $0.kind == .post }
            return listing
        }
        if scope == .all || scope == .books {
            // Every book of the wing (∝ the wing's books — the Bookcase's own
            // class): a book listing is never a page.
            listing.books = try Queries.catalogBooks(db, query: "", limit: nil, wings: wings)
        }
        if scope == .all || scope == .posts {
            let page = try Queries.catalogNotesPage(
                db, query: "", sort: sort, direction: direction,
                limit: noteDepth, wings: wings)
            listing.notes = page.hits
            listing.next = page.next
        }
        return listing
    }

    /// **The notes' FIRST page** — a page, never a cap: the listing reads
    /// this many first; each next page doubles what is listed up to
    /// `maxPageSize` (`nextPageSize`) and is asked for as she nears the end.
    /// Large enough that a page outruns a fast scroll (two screens of List
    /// rows, four of cards), small enough that a page is one quick statement
    /// (measured: ~2 ms at 20,000 notes in the edited sort).
    nonisolated static let pageSize = 80
    /// How many rows before the end of the listed notes ask for the next page.
    nonisolated static let prefetchMargin = 30
    /// Within this many rows of the end a page in hand lands at once, scroll
    /// or no scroll (she must never reach an end that is not the Library's).
    nonisolated static let landNowMargin = 40
    /// How long the rows must be still before a waiting page lands.
    nonisolated static let restInterval = Duration.milliseconds(200)
    /// The largest page the listing grows to (`nextPageSize`).
    nonisolated static let maxPageSize = 1_280
    // No listing in the Library is capped (R-13o-9): named blocks and scraps
    // are found by the search state's composer and page like the notes —
    // every "all N ›" a real road.

    /// Trim each kind to the page and say WHICH kinds were over.
    /// `nil` = uncapped (the day's answer), which is never truncated.
    static func capped(
        _ hits: [Queries.CatalogHit], to page: Int?
    ) -> (hits: [Queries.CatalogHit], truncated: Set<Queries.CatalogHit.Kind>) {
        guard let page else { return (hits, []) }
        var seen: [Queries.CatalogHit.Kind: Int] = [:]
        var kept: [Queries.CatalogHit] = []
        var over: Set<Queries.CatalogHit.Kind> = []
        for hit in hits {
            let n = (seen[hit.kind] ?? 0) + 1
            seen[hit.kind] = n
            if n <= page { kept.append(hit) } else { over.insert(hit.kind) }
        }
        return (kept, over)
    }

    func filtered(_ all: [Queries.CatalogHit]) -> [Queries.CatalogHit] {
        switch scope {
        case .all: return all
        case .books: return all.filter { $0.kind == .book }
        case .posts: return all.filter { $0.kind == .post }
        case .blocks: return all.filter { $0.kind == .block }
        }
    }

    /// The tags column's chips (bounded to the visible hits; ONE grouped
    /// query, never a per-post loop of round trips). The chips read is a
    /// SECOND suspension point, so it re-checks the generation before
    /// landing (an older generation's chips could otherwise resume last and
    /// describe the previous query's hits). Internal for the stale-generation
    /// pin.
    func loadTagChips(for postIDs: [String], generation: Int) async {
        guard !postIDs.isEmpty else {
            if generation == searchGeneration { postTags = [:] }
            return
        }
        do {
            let chips = try await session.database.read { db in
                try TagChips.load(db, postIDs: postIDs)
            }
            guard generation == searchGeneration else { return }  // stale chips never land
            postTags = chips
        } catch {
            guard generation == searchGeneration else { return }
            lastError = String(describing: error)
        }
    }

    /// The note cards' read-time extras. Costs NOTHING outside the
    /// modes that draw them (a mode she is not in must not pay for it), and
    /// inside them two grouped reads over the hits already on screen — the
    /// `loadTagChips` shape exactly, generation guard included, because a
    /// second suspension point can otherwise land a stale query's cards. The
    /// List mode asks for LESS than the Notes mode (`LibraryCardRead.plan`):
    /// only the rows that would otherwise be a bare date (an untitled row
    /// leads with the note's own first words), never the book memberships,
    /// which that row does not draw. A library of named notes pays nothing.
    func loadNoteCards(for postIDs: [String], generation: Int) async {
        let plan = LibraryCardRead.plan(mode: mode, hits: noteHits)
        // The passed ids remain the listing's own (the generation's subject);
        // the plan narrows them, and can never widen past them.
        let wanted = plan.ids.filter(Set(postIDs).contains)
        guard !wanted.isEmpty else {
            if generation == searchGeneration { noteCards = [:] }
            return
        }
        do {
            let books = plan.books
            let cards = try await session.database.read { db in
                try NoteCards.load(db, postIDs: wanted, includingBooks: books)
            }
            guard generation == searchGeneration else { return }
            noteCards = cards
        } catch {
            guard generation == searchGeneration else { return }
            lastError = String(describing: error)
        }
    }

    /// The view calls this when the MODE changes (a mode switch does not
    /// re-run the search, and switching INTO a mode that draws words must
    /// fill them) — the NEAR pages' words; farther pages fill as she scrolls
    /// to them. The words REPLACE what the old mode held: a mode
    /// keeps only what it draws (`LibraryCardRead.plan` — the List keeps the
    /// bare rows' words and no books; the Timeline keeps nothing).
    func refreshNoteCards() async {
        cardPages = []
        await loadNearExtras(generation: searchGeneration, replacing: true, cardsOnly: true)
    }

    /// **The extras of the pages near what is on screen**: the tag chips and
    /// the card words of every near page not yet loaded — ONE
    /// read for both, bounded by the window (a few pages), never by how far
    /// she has scrolled. `replacing` drops what other pages held (a new or
    /// re-asked listing's extras are stale); otherwise the near pages' merge
    /// in. Pages are marked BEFORE the read, so a window that moves again
    /// mid-read never asks twice.
    func loadNearExtras(generation: Int, replacing: Bool, cardsOnly: Bool = false) async {
        let pages = Array(nearPages)
        let chipWanted = cardsOnly ? [] : pages.filter { !chipPages.contains($0) }
        let cardWanted = pages.filter { !cardPages.contains($0) }
        chipPages.formUnion(chipWanted)
        cardPages.formUnion(cardWanted)
        let chipIDs = chipWanted.flatMap { notesOfPage($0) }.map(\.id)
        let plan = LibraryCardRead.plan(
            mode: mode, hits: cardWanted.flatMap { notesOfPage($0) })
        let (cardIDs, books) = (plan.ids, plan.books)
        // Guarded on the IDS, not the pages: nothing wanted means no read is
        // dispatched. The window Task runs at row-callback rate while she
        // scrolls, and an empty read per turn would be a reader-pool
        // round-trip serving nothing; gating on the ids also covers wanted
        // pages that yield no id (a List page of all-titled notes plans zero
        // card reads). The REPLACING path stays unguarded: its empty
        // assignment is the mode switch's clearing (`eachModeReadsWhatItDraws`
        // pins it).
        if !replacing, chipIDs.isEmpty, cardIDs.isEmpty { return }
        do {
            let (chips, cards) = try await session.database.read { db in
                (chipIDs.isEmpty ? [:] : try TagChips.load(db, postIDs: chipIDs),
                 cardIDs.isEmpty ? [:] : try NoteCards.load(db, postIDs: cardIDs, includingBooks: books))
            }
            guard generation == searchGeneration else { return }  // stale extras never land
            if replacing {
                if !cardsOnly { postTags = chips }
                noteCards = cards
            } else {
                mergeExtras(chipIDs: chipIDs, chips: chips, cardIDs: cardIDs, cards: cards)
            }
        } catch {
            chipPages.subtract(chipWanted)
            cardPages.subtract(cardWanted)
            guard generation == searchGeneration else { return }
            lastError = String(describing: error)
        }
    }

    /// **Merge one read's extras in ONE assignment per dictionary**
    /// (measured): every row reads these dictionaries, so each assignment
    /// re-draws every row on screen — a per-id loop of assignments paid that
    /// once per id. A page whose ids carry no tag still OWES its entries'
    /// removal (a chip taken off since the last read): the ids read here are
    /// the truth for those rows.
    func mergeExtras(
        chipIDs: [String], chips: [String: [Tag]],
        cardIDs: [String], cards: [String: NoteCards.Card]
    ) {
        mergingExtras = true
        defer { mergingExtras = false }
        if !chipIDs.isEmpty {
            var merged = tagsAsWritten
            var changed = false
            for id in chipIDs where merged[id] != chips[id] {
                merged[id] = chips[id]
                changed = true
            }
            if changed { postTags = merged }
            // ONLY these ids' rows hear it (the measured reason).
            for id in chipIDs { rowSlices[id]?.setTags(chips[id] ?? []) }
        }
        if !cardIDs.isEmpty {
            var merged = cardsAsWritten
            var changed = false
            for id in cardIDs where merged[id] != cards[id] {
                merged[id] = cards[id]
                changed = true
            }
            if changed { noteCards = merged }
            for id in cardIDs { rowSlices[id]?.setCard(cards[id]) }
        }
    }

    /// **A row's own slice of the extras**: the row reads its tags, card
    /// words and owned-by facts HERE, so a write for other rows
    /// (a page landing, a window's extras, another note's badge) never
    /// re-draws it. Seeded from what is written, without observing it.
    func rowExtras(for id: String) -> LibraryNoteRowExtras {
        if let slice = rowSlices[id] { return slice }
        let slice = LibraryNoteRowExtras(
            tags: tagsAsWritten[id] ?? [], card: cardsAsWritten[id], facts: heldFacts[id],
            reach: heldReach[id] ?? [], privateMark: heldMarks[id])
        rowSlices[id] = slice
        return slice
    }

    /// VX-831 — the held marks for `ids` land in their slices — only the
    /// notes whose mark changed hear it (a note absent from the answer is not
    /// Private).
    func landMarks(_ value: [String: Queries.PrivateMark], for ids: [String]) {
        for id in ids where heldMarks[id] != value[id] {
            heldMarks[id] = value[id]
            rowSlices[id]?.setPrivateMark(value[id])
        }
    }

    /// The held observation's answer for `ids` lands in their slices — only
    /// the notes whose facts changed hear it.
    func landFacts(_ value: [String: Queries.OwnershipFacts], for ids: [String]) {
        for id in ids where heldFacts[id] != value[id] {
            heldFacts[id] = value[id]
            rowSlices[id]?.setFacts(value[id])
        }
    }

    /// VX-268 — the held reach for `ids` lands in their slices — only the
    /// notes whose reach changed hear it (a note absent from the answer is
    /// reached by nobody).
    func landReach(_ value: [String: [MCPPlaceReach]], for ids: [String]) {
        for id in ids {
            let reach = value[id] ?? []
            guard (heldReach[id] ?? []) != reach else { continue }
            heldReach[id] = reach.isEmpty ? nil : reach
            rowSlices[id]?.setReach(reach)
        }
    }

    /// The notes of one page of the listing (positions `page × pageSize ..<`).
    func notesOfPage(_ page: Int) -> ArraySlice<Queries.CatalogHit> {
        let start = page * Self.pageSize
        guard start < noteHits.count, start >= 0 else { return [] }
        return noteHits[start..<min(noteHits.count, start + Self.pageSize)]
    }

    /// **The tag acts' one report door.** Those acts live in
    /// `LibraryCatalogTagActs.swift`, and `private(set)` scopes a setter to
    /// its declaring FILE — so the one other writer gets ONE named door and
    /// `lastError` stays this file's to write, never widened to the module.
    func report(_ message: String?) { lastError = message }
}

/// **A page of notes read and waiting to land**: the rows, their chips and
/// card words, and the question they answer.
struct PendingNotesPage {
    let page: Queries.CatalogNotesPage
    let chips: [String: [Tag]]
    let cards: [String: NoteCards.Card]
    let cardIDs: [String]
    let generation: Int
}

/// **One listed note's own observable slice** (measured on the 822-note
/// fixture): a row that read the WHOLE extras dictionaries (`postTags`,
/// `noteCards`) and the whole owned-by facts was re-drawn by every write —
/// a page landing its chips, a window loading its extras, a badge for some
/// other note — across every row SwiftUI held alive: 105–159 card rows per
/// page landing (the Cards' lazy column keeps far more than the screen),
/// 36–86 List rows, a 100–270 ms frame each time. A row reads only its own
/// slice; a write reaches only the rows whose values changed.
@MainActor @Observable
final class LibraryNoteRowExtras {
    private(set) var tags: [Tag]
    private(set) var card: NoteCards.Card?
    private(set) var facts: Queries.OwnershipFacts?
    /// VX-268 — who reaches this note now, how far and why (the ONE icon's
    /// reaches — `Queries.mcpNoteReaches`, held for the near window with the
    /// facts); empty when no approved client reaches it.
    private(set) var reach: [MCPPlaceReach]
    /// VX-831 — the note's Private mark (`Queries.privateMarks`, held for the
    /// near window with the reach); nil when it is not Private.
    private(set) var privateMark: Queries.PrivateMark?

    init(
        tags: [Tag], card: NoteCards.Card?, facts: Queries.OwnershipFacts?,
        reach: [MCPPlaceReach] = [], privateMark: Queries.PrivateMark? = nil
    ) {
        self.tags = tags
        self.card = card
        self.facts = facts
        self.reach = reach
        self.privateMark = privateMark
    }

    // Equal writes never notify (an @Observable setter always would).
    func setTags(_ value: [Tag]) { if value != tags { tags = value } }
    func setCard(_ value: NoteCards.Card?) { if value != card { card = value } }
    func setFacts(_ value: Queries.OwnershipFacts?) { if value != facts { facts = value } }
    func setReach(_ value: [MCPPlaceReach]) { if value != reach { reach = value } }
    func setPrivateMark(_ value: Queries.PrivateMark?) { if value != privateMark { privateMark = value } }
}
