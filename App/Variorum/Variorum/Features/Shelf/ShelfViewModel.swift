//
//  ShelfViewModel.swift
//  Variorum
//
//  Phase 13, B2 — the shelf's model; REBUILT at 13i-d U1 as **THE
//  BOOKCASE'S** (the sitting record §7, §19–§24; mockup v5). Two cost tiers
//  by contract, unchanged in kind: the HELD half (one wing's shelves + books
//  with their cheap counts — `Queries.bookcase`, whose tracked region never
//  includes `container`, so typing never wakes it: pinned
//  `theHeldSnapshotsRegionIsBlindToAutosave`) and the ONE-SHOT half (word
//  counts, the tags column, rule paths, and — new — last-edited + each
//  gathering's shown count), refreshed on appearance and after the board's
//  own acts.
//
//  Everything the board DECIDES is `BookcaseBoard` (Shared, pure); the view
//  preferences are `BookcasePrefs` (local, injected defaults). This model
//  holds the projections, the view state, and the acts — and SPEAKS through
//  the one status seam (18i: refusals toast, receipts take the quiet slot),
//  which retires the old bottom-left overlay that drew over the ⌘K hint
//  (KnownIssues rows 103's Bookcase half and 108).
//

import Foundation
import GRDB // AsyncValueObservation iteration
import Observation
import VariorumCore

@MainActor
@Observable
final class ShelfViewModel {
    @ObservationIgnored let session: AppSession
    /// The wing this Bookcase shows — Home ('') until 13i-d U5's switcher
    /// (PROVISIONAL P-13id-U1-7: the board is one wing's surface, §9).
    let wingID: String
    @ObservationIgnored private let prefs: BookcasePrefs

    // MARK: The held snapshot

    private(set) var books: [Queries.ShelfBook] = []
    private(set) var shelves: [Shelf] = []

    // MARK: The one-shot aggregates

    private(set) var wordCounts: [String: Int] = [:]
    private(set) var bookTags: [String: [String]] = [:]
    /// Each gathering's rule tags as named (`Queries.ruleTagNames`).
    var ruleTags: [String: [StoredTagName]] = [:]
    /// DERIVED last-edited stamps (§22 — never a synced column).
    private(set) var lastEdited: [String: String] = [:]
    /// How many notes each gathering shows.
    private(set) var gatheringCounts: [String: Int] = [:]
    /// 13i-d U4 — HONEST COUNTS (her #169(a)(1)): each book's ARCHIVED
    /// members (one-shot — the read touches `container`, so it never rides
    /// the held snapshot; U1's P1 pin).
    private(set) var archivedCounts: [String: Int] = [:]
    #if DEBUG
    /// **VX-231's P1 witness:** how many times the one-shot half was read
    /// (`refreshAggregates`). The one-shot is a STORE-WIDE read, so the pins
    /// hold it to its occasions — appearance, the board's own acts, and a
    /// held-snapshot move — and never autosave rate. Counted, never consulted.
    @ObservationIgnored private(set) var oneShotReads = 0
    #endif
    /// 13n-b U2 (P-13n-3) → 13n-c U3 (VX-271): the books — and since VX-185
    /// the gatherings, read through a wing grant or the open book — an
    /// approved MCP client reaches now, WITH who and why — the row's ONE shared icon
    /// (`MCPSharedIcon`, which replaced the "shared with AI" chip). A HELD
    /// observation since U3 (`watchSharing`), so a grant made from a row's
    /// own menu shows at once: the read touches `reading` and the grants
    /// store only — never `container`, so it never wakes at autosave rate.
    private(set) var aiReach: [String: [MCPPlaceReach]] = [:]
    /// 13n-c U3: the live books a grant may NOT name — their row draws no
    /// "Share with AI…" (P-2; `Queries.mcpFencedBookIDs`, the fence's own
    /// fragments). Held with `aiReach`.
    private(set) var fencedBooks: Set<String> = []
    /// **VX-831 — the board's books that wear the Private mark** (their own
    /// stamp — and, VX-1007, THE daily Journal's marker; a gathering never —
    /// `Queries.privateBookMarks`), held over the board's own rows
    /// (`holdPrivateMarks`), only while a client is approved (R-878-K3).
    /// Reads `reading` only — never at autosave rate.
    private(set) var privateBookMarks: [String: Queries.PrivateBookMark] = [:]

    // MARK: What the board said last (kept for the pins; also spoken)

    private(set) var lastError: String?
    /// R98: apply-and-report's REPORT half — not an error.
    private(set) var lastReport: String?

    // MARK: View state (local; the remembered ones write through)

    /// All, or one shelf solo'd. Opens on the DEFAULT shelf (§7), All when
    /// none is chosen (P-13id-U1-1).
    var scope: BookcaseScope
    /// The № census's active solo (one at a time; session-scoped — P-13id-U1-6).
    var solo: BookcaseSolo?
    var orderMode: BookcaseOrderMode { didSet { prefs.orderMode = orderMode } }
    var detailsShown: Bool { didSet { prefs.detailsShown = detailsShown } }
    var censusOpen: Bool { didSet { prefs.censusOpen = censusOpen } }

    /// **17y B-WALK W-3 — a masthead menu or popover opened: the № float
    /// goes** (her ruling: the float must never cover an open masthead menu —
    /// "unexcusable UI. not good at all"). Every masthead menu/popover door
    /// reports here (order ▾, the wing switcher ▾, the ⋯ shelf panel, a shelf
    /// name's right-click menu); № itself stays the float's own toggle. The
    /// close is the remembered one (the float stays closed until № opens it
    /// again — PROVISIONAL, #188). A closed float stays closed (no write).
    func mastheadDoorOpened() {
        if censusOpen { censusOpen = false }
        orderOpen = false
    }

    // MARK: What is being dragged (librarywalkpolish VR-116, W-5)

    /// The Bookcase drag in flight, as its session says at every word
    /// (`View.saysBookcaseDrag`), and heard by every other window's board
    /// (`dragBegan`). A drop target's hover cannot read a payload, so this is
    /// how a target knows whether its drop would act; it asks once, as the
    /// hover begins, so a thing's first drag records it as its payload is made
    /// too, before the session's first word (pinned: mounting a board makes
    /// none).
    /// Never observed (nothing draws from it); a cancelled drag leaves a stale
    /// value that only the NEXT drag — which overwrites it — could read.
    @ObservationIgnored private(set) var dragInFlight: BookcaseDrag?

    /// The payload for a Bookcase drag, and the record of it.
    func beginDrag(_ drag: BookcaseDrag) -> BookcaseDragToken {
        dragInFlight = drag
        let token = BookcaseDragToken(drag)
        NotificationCenter.default.post(
            name: .variorumBookcaseDragBegan, object: nil, userInfo: ["drag": token])
        return token
    }

    /// A Bookcase drag is in flight, here or in another window.
    func dragBegan(_ token: BookcaseDragToken) {
        dragInFlight = token.drag
    }

    /// A shelf's name is being dragged, not a book.
    var shelfInFlight: Bool {
        if case .shelf? = dragInFlight { true } else { false }
    }

    /// **W-5 (her "remove the useless line"):** a section header's drop
    /// re-shelves a BOOK onto its shelf — so it lights only for a book that
    /// is NOT already there (`reshelve`'s same-shelf guard makes that drop a
    /// silent nothing — a door that does nothing must not offer, §12), and
    /// never for a dragged shelf name (a header takes no shelf).
    func headerDropLights(sectionShelfID: String?) -> Bool {
        guard case .book(let readingID)? = dragInFlight, let here = shelfKey(of: readingID) else { return false }
        return here != (sectionShelfID ?? BookcaseBoard.unshelvedKey)
    }

    /// A shelf NAME (the strip's chip, the ⋯ panel's row) lights only where
    /// its drop acts — a book from ANOTHER shelf (it re-shelves here), or a
    /// shelf that would move (it lands right before this one). A book over its
    /// own shelf's name, a shelf over its own and over the name right after it
    /// release into nothing (`drop(_:onShelfName:)`), so they light nothing.
    func shelfNameDropLights(shelfID: String) -> Bool {
        switch dragInFlight {
        case .book(let readingID)?: shelfKey(of: readingID).map { $0 != shelfID } ?? false
        case .shelf(let draggedID)?: shelfMoves(draggedID, before: shelfID)
        case nil: false
        }
    }

    private func shelfMoves(_ draggedID: String, before shelfID: String) -> Bool {
        ReorderDropRule.moves(draggedID, before: shelfID, in: shelves.map(\.id))
    }

    /// TK(macOS 27.0.1; pin: none)
    /// **A drop on a shelf's name**, the strip's and the ⋯ panel's: a book
    /// files on the shelf; a dragged shelf lands right before it, and one that
    /// already stands there writes nothing. The answer is the drop action's, and
    /// AppKit never hears it: it has its own before SwiftUI runs the action
    /// (`notes/plans/vx-1361/probes/drop-answers.swift.txt`).
    func drop(_ drag: BookcaseDrag, onShelfName shelfID: String) -> Bool {
        switch drag {
        case .book(let readingID):
            Task { await reshelve(readingID, to: shelfID) }
        case .shelf(let draggedID):
            guard shelfMoves(draggedID, before: shelfID) else { return false }
            Task { await moveShelf(draggedID, to: .before(shelfID)) }
        }
        return true
    }

    /// The strip's "starred" word outlines only for a book its drop would
    /// STAR — never an already-starred one (`starBook`'s guard: the drop asks
    /// for what is already true) and never a shelf name (the starred shelf is
    /// virtual; it takes no strip position).
    func starredDropLights() -> Bool {
        guard case .book(let readingID)? = dragInFlight,
              let book = books.first(where: { $0.reading.id == readingID })
        else { return false }
        return !book.starred
    }

    // MARK: A note's row held over the board

    /// The note the row being dragged carries, in whichever window, as its drag
    /// last said (`View.saysNoteInFlight`). A drag that is over leaves it
    /// standing: only the next note's drag, which replaces it, could read it.
    @ObservationIgnored private var noteSaid: String?
    /// What that note is, read as the hold reached the row under the pointer,
    /// and nil until the read answers: it can have joined a book or left one
    /// since its last drag. Observed: the row lights when the answer arrives.
    private(set) var noteInFlight: NoteStanding?
    @ObservationIgnored private var noteReads = 0

    /// A note's row is being dragged, said again and again while it is. Only a
    /// note not heard yet is read here, for a hold that reached a row first.
    func noteDragSaid(_ noteID: String) {
        guard noteID != noteSaid else { return }
        noteSaid = noteID
        readNoteInFlight()
    }

    /// The hold reached a book's row.
    func noteReachedARow() {
        readNoteInFlight()
    }

    /// One read of what the note is now; the last one asked for is kept.
    private func readNoteInFlight() {
        noteReads += 1
        let asked = noteReads
        if noteInFlight != nil { noteInFlight = nil }
        guard let noteID = noteSaid else { return }
        let wing = wingID
        Task {
            let standing = try? await session.database.read { db in
                try NoteStanding.read(db, noteID: noteID, boardWing: wing)
            }
            guard asked == noteReads else { return }
            noteInFlight = standing
        }
    }

    /// Whether the note in flight would act on this book's row.
    func noteDropLights(_ book: Queries.ShelfBook) -> Bool {
        NoteRowDropRule.lights(book, boardWing: wingID, note: noteInFlight)
    }

    // MARK: The two droppers (librarywalkpolish VR-115 — one popover idiom)

    /// The order popover is open (a menu's life: never remembered).
    var orderOpen = false

    /// **№** — the census popover; opening it closes the order popover
    /// (opening either dismisses the other — R-LWP-1 amended).
    func toggleCensus() {
        censusOpen.toggle()
        if censusOpen { orderOpen = false }
    }

    /// **order ▾** — the order popover; opening it closes the census.
    func toggleOrder() {
        orderOpen.toggle()
        if orderOpen, censusOpen { censusOpen = false }
    }

    /// An order row picked: the order is hers, the popover closes.
    func pickOrder(_ mode: BookcaseOrderMode) {
        orderMode = mode
        orderOpen = false
    }

    /// **A menu's life ended** (librarywalkpolish round 1's MINOR-1): the
    /// board left the screen (⌘K/⌘N/⌘J, a sidebar click), its window stopped
    /// being key, or the app stopped being active — the order popover closes,
    /// as a menu would, so it never greets her return. The census is a
    /// REMEMBERED float (#188(b)), never a menu, and is untouched.
    func orderMenuLifeEnded() {
        if orderOpen { orderOpen = false }
    }

    // MARK: "My order" steps back for 0.9.2 (librarywalkpolish VR-118)

    /// **Her ruling R-LWP-4:** "let's just hide 'my order' from the user,
    /// hide the send to top and bottom options, and add it next week or
    /// something as a post release update". OFF for this release: the order
    /// popover offers a–z · last edited, and every hand-placing door (the
    /// grips, the row drops, Send to Top/Bottom — all `placesByHand`'s) is
    /// gone. The MACHINERY stays (`shelf_position`, `placeReading`, the
    /// placement arithmetic) for its return (VR-120) — which is this one
    /// value, and which the machinery's own pins turn on per model.
    nonisolated static let handPlacingOfferedThisRelease = false
    var handPlacingOffered = ShelfViewModel.handPlacingOfferedThisRelease

    /// **The order the board DRAWS.** A stored "my order" (a preference she
    /// set before this release) reads as A–Z while hand placing is not
    /// offered — and is NEVER rewritten, so the return finds it where she
    /// left it (PROVISIONAL, QUESTIONS #188).
    nonisolated static func effectiveOrder(
        _ stored: BookcaseOrderMode, handPlacingOffered: Bool
    ) -> BookcaseOrderMode {
        stored == .mine && !handPlacingOffered ? .alphabetical : stored
    }

    var effectiveOrderMode: BookcaseOrderMode {
        Self.effectiveOrder(orderMode, handPlacingOffered: handPlacingOffered)
    }

    /// The order popover's rows.
    var offeredOrderModes: [BookcaseOrderMode] {
        BookcaseOrderMode.allCases.filter { $0 != .mine || handPlacingOffered }
    }
    private(set) var collapsed: Set<String>
    private(set) var defaultShelfID: String?

    /// 13i-c U3: the book's STATE doors — the shared brain the settings
    /// sheet also holds one of; the board presents its confirms.
    @ObservationIgnored let stateDoors: BookStateDoors
    /// 13i-c U4 (§4 row 17): the row drop's ownership CHOICE.
    @ObservationIgnored let membershipDoors: MembershipDoors
    /// VX-829 — the book rows' ONE brain (`BookRowDoors`, the shared home's):
    /// every door of the book row menu acts and presents through it, on the
    /// board exactly as on every row beyond it (the Library's, Starred's,
    /// Archived's) — sharing this board's state doors, its landings
    /// re-reading the board's one-shot aggregates.
    @ObservationIgnored let rowDoors: BookRowDoors

    init(session: AppSession, wingID: String = "", defaults: UserDefaults = .standard) {
        self.session = session
        self.wingID = wingID
        let prefs = BookcasePrefs(defaults: defaults, wingID: wingID)
        self.prefs = prefs
        self.orderMode = prefs.orderMode
        self.detailsShown = prefs.detailsShown
        self.censusOpen = prefs.censusOpen
        self.collapsed = prefs.collapsed
        self.defaultShelfID = prefs.defaultShelfID
        self.scope = prefs.defaultShelfID.map(BookcaseScope.shelf) ?? .all
        let stateDoors = BookStateDoors(session: session)
        self.stateDoors = stateDoors
        self.membershipDoors = MembershipDoors(session: session)
        self.rowDoors = BookRowDoors(session: session, stateDoors: stateDoors)
        // A row door that landed (an act, a confirm, a sheet closing — the
        // rule editor, Book Settings, Duplicate…) re-reads the one-shot
        // aggregates, as the board's own sheets' dismissals did (F-U3-1).
        rowDoors.onLanded = { [weak self] in
            Task { await self?.refreshAggregates() }
        }
    }

    /// The observed snapshot (Equatable for the observe seam; crosses off
    /// the main actor inside the observation).
    nonisolated struct ShelfSnapshot: Equatable, Sendable {
        var bookcase: Queries.BookcaseSnapshot
    }

    /// The held half: one wing's shelves + books (author-scale).
    ///
    /// **VX-231 (Run VX-246 U4) — the one-shot half FOLLOWS this one.** The
    /// one-shot aggregates (`refreshAggregates`) used to be re-read only on
    /// appearance and after the board's OWN acts, so a note joining a book
    /// from anywhere else — an MCP client's write, a sync apply, the Book
    /// Panel, another window — moved this held snapshot ("7 notes") and left
    /// the words from before the join ("120w", VX-184 U1's live round). Now a
    /// held delivery whose BOOKS differ from the last one held re-reads the
    /// one-shot half (`followHeldMove` — single-flight). The first delivery
    /// is the appearance, which `ShelfView`'s own `.task` already reads. P1:
    /// this region never wakes at autosave rate (pinned —
    /// `theHeldSnapshotsRegionIsBlindToAutosave`), so the store-wide re-read
    /// runs at membership / reading-change rate, never per keystroke (pinned —
    /// `typingInAMemberNoteNeverReReadsTheOneShot`). A member note's words
    /// changing by EDITING stays the one-shot's documented staleness.
    func start() async {
        let wing = wingID
        // VX-610 — the gatherings' half of the follow (below): it lives and
        // ends with this held observation, so the board's one `.task` (and a
        // pin's one `start()`) runs both.
        let gatherings = Task { await followGatheringAssemblies() }
        defer {
            gatherings.cancel()
            heldMoveFollow?.cancel()
            heldMoveFollow = nil
        }
        do {
            var held = false
            for try await value in session.database.observe({ db in
                ShelfSnapshot(bookcase: try Queries.bookcase(db, wingID: wing))
            }) {
                let booksMoved = held && value.bookcase.books != books
                books = value.bookcase.books
                shelves = value.bookcase.shelves
                held = true
                if booksMoved { followHeldMove() }
            }
        } catch is CancellationError {
        } catch {
            lastError = String(describing: error)
        }
    }

    /// **VX-610 — a gathering's count follows a note that joins it from
    /// outside the board.** A gathering holds no rows, so a note minted into
    /// it (her mint door, a client's `create_note`), or tagged or starred into
    /// it from anywhere else, writes `container`, `post_tag` or the star list
    /// and never `reading_post` — the held snapshot above does not move and
    /// VX-231's follow never fires, so the row kept the count from before
    /// (traced in the VX-1085 record, batch 4). This observation is woken by
    /// NAMED regions only (`AppDatabase.observe(tracking:)`): the tag
    /// applications, the tags themselves (a deleted or revived tag moves a
    /// rule's match), and `setting` (the star list) — the applying acts'
    /// tables, none of which `autosave` writes, so typing never wakes it
    /// (pinned, `typingInAGatheringsNoteNeverReReadsTheOneShot`). Its value is
    /// the wing's gathering counts as the one-shot reads them; a delivery that
    /// MOVED one (`removeDuplicates` drops the rest) re-reads the one-shot
    /// half through the same single-flight follow. P1, said exactly: each wake
    /// costs one `bookcaseAggregates` (∝ the wing's memberships and its
    /// gatherings' extents) at tagging rate, never keystroke rate; a note's
    /// archive or deletion elsewhere — `container`-only writes — still waits
    /// for the board's next appearance (`container` is autosave's table, so
    /// no named region can carry it; recorded).
    private func followGatheringAssemblies() async {
        let wing = wingID
        do {
            var held = false
            for try await _ in session.database.observe(
                tracking: [Table("post_tag"), Table("tag"), Table("setting")]
            ) { db in
                try Queries.bookcaseAggregates(db, wingID: wing).gatheringCounts
            } {
                if held { followHeldMove() }
                held = true
            }
        } catch is CancellationError {
        } catch {
            lastError = String(describing: error)
        }
    }

    /// VX-231: the one-shot re-read that follows a held move — never inside
    /// the observation loop's own turn, and SINGLE-FLIGHT: a move landing
    /// while a re-read runs asks for exactly one more after it. Reads coalesce
    /// ONLY when moves land during a read in flight; a paced client (each
    /// join its own call, landing after the last read finished) costs one
    /// store-wide read per join. There is no debounce — the rate stays
    /// membership-change rate, never keystroke rate (the P1 argument above).
    @ObservationIgnored private var heldMoveFollow: Task<Void, Never>?
    @ObservationIgnored private var heldMoveAgain = false

    private func followHeldMove() {
        guard heldMoveFollow == nil else {
            heldMoveAgain = true
            return
        }
        heldMoveFollow = Task { [weak self] in
            guard let self else { return }
            repeat {
                heldMoveAgain = false
                await refreshAggregates()
            } while heldMoveAgain && !Task.isCancelled
            // A cancelled follow was already released by `start`'s exit —
            // never clear a handle that may now be a later board's.
            if !Task.isCancelled { heldMoveFollow = nil }
        }
    }

    /// **13n-c U3 — the shared icons' held half** (VX-271): who reaches each
    /// book — and, since VX-185, each GATHERING (a wing grant on its wing or
    /// the open book, R-VX185-1) — now (`Queries.mcpBookReaches` — through the
    /// ONE rule, each kind's own) and which books cannot take a grant. ∝ the
    /// readings × the approved clients; wakes only on `reading`, `wing` and
    /// the grants store, never at autosave rate.
    func watchSharing() async {
        do {
            for try await value in session.database.observe({ db in
                SharingSnapshot(reach: try Queries.mcpBookReaches(db), fenced: try Queries.mcpFencedBookIDs(db))
            }) {
                if aiReach != value.reach { aiReach = value.reach }
                if fencedBooks != value.fenced { fencedBooks = value.fenced }
            }
        } catch is CancellationError {
        } catch {
            lastError = String(describing: error)
        }
    }

    nonisolated struct SharingSnapshot: Equatable, Sendable {
        var reach: [String: [MCPPlaceReach]]
        var fenced: Set<String>
    }

    /// The ids of the readings the board holds (its rows' subjects).
    var bookIDs: [String] { books.map(\.reading.id) }

    /// VX-831 — hold the board's books' Private marks (the view's
    /// `.task(id: bookIDs)` — a new set of rows restarts it).
    func holdPrivateMarks(_ ids: [String]) async {
        await PrivateMarkHold.books(session, ids) { [weak self] value in
            guard let self, self.privateBookMarks != value else { return }
            self.privateBookMarks = value
        }
    }

    /// The one-shot half (on appearance and after the board's own acts — a
    /// deliberate fetch, never a held observation). Said honestly (ladder A
    /// round 1, MINOR 2's re-word): `bookWordCounts`, `shelfBookTags` and
    /// `ruleTagNames` are STORE-WIDE one-shots (the 13 B2 shapes, keyed per
    /// reading and consulted per wing row); `bookcaseAggregates` is the
    /// wing's own. All one-shot — none rides the held snapshot.
    func refreshAggregates() async {
        #if DEBUG
        oneShotReads += 1
        #endif
        let wing = wingID
        do {
            let (words, tags, rules, aggregates) = try await session.database.read { db in
                (try Queries.bookWordCounts(db), try Queries.shelfBookTags(db),
                 try Queries.ruleTagNames(db), try Queries.bookcaseAggregates(db, wingID: wing))
            }
            wordCounts = words
            bookTags = tags
            ruleTags = rules
            lastEdited = aggregates.lastEdited
            gatheringCounts = aggregates.gatheringCounts
            archivedCounts = aggregates.archivedCounts
        } catch {
            lastError = String(describing: error)
        }
    }

    // MARK: - What the board draws (BookcaseBoard's answers)

    /// The scope as drawable (a dead solo'd shelf reads as All).
    var effectiveScope: BookcaseScope {
        BookcaseBoard.effectiveScope(scope, shelves: shelves)
    }

    var sections: [BookcaseBoard.Section] {
        BookcaseBoard.sections(
            books: books, shelves: shelves, scope: scope, solo: solo,
            mode: effectiveOrderMode, lastEdited: lastEdited)
    }

    /// The № census over what is in scope (a count never promises books a
    /// solo could not show — P-13id-U1-6).
    var census: [BookcaseSolo: Int] {
        BookcaseBoard.census(BookcaseBoard.booksInScope(books, shelves: shelves, scope: scope))
    }

    /// The strip's hover counts, keyed by shelf id.
    var shelfCounts: [String: Int] { BookcaseBoard.shelfCounts(books, shelves: shelves) }

    /// Where + New Book lands (§19.1/§24 — the solo'd shelf, else unshelved).
    var mintShelfID: String? { BookcaseBoard.mintShelf(for: scope, shelves: shelves) }

    /// Whether the rows are placed by hand HERE (17y (s): never on the
    /// starred shelf — a filter, whose rows live on other shelves).
    var placesByHand: Bool { BookcaseBoard.placesByHand(effectiveOrderMode, in: effectiveScope) }

    /// Each book's resolved shelf key (`BookcaseBoard.unshelvedKey` for none).
    func shelfKey(of readingID: String) -> String? {
        BookcaseBoard.resolvedShelves(books, shelves: shelves)[readingID]
    }

    func isCollapsed(_ sectionID: String) -> Bool { collapsed.contains(sectionID) }

    func toggleCollapsed(_ sectionID: String) {
        if collapsed.contains(sectionID) { collapsed.remove(sectionID) } else { collapsed.insert(sectionID) }
        prefs.collapsed = collapsed
    }

    /// The census row's click: solo it, or clear it if it is the active one.
    func toggleSolo(_ solo: BookcaseSolo) {
        self.solo = self.solo == solo ? nil : solo
    }

    /// The tags column's words for one book: a gathering shows its own rule
    /// tags (the rule IS its identity), a deleted one by the name it had
    /// (`TagNameWords`); a book shows its members' most-applied paths (the
    /// core aggregate).
    func tagsColumn(for book: Queries.ShelfBook) -> [String] {
        ShelfOrder.smartQueryTagNames(of: book.reading, ruleNames: ruleTags)?.map { TagNameWords.term($0) }
            ?? (bookTags[book.reading.id] ?? []).map { "#\($0)" }
    }

    /// Bounded progress for the meta column ("62% of 10,000w").
    func progress(for book: Queries.ShelfBook) -> (percent: Int, target: Int)? {
        guard let target = book.reading.wordTarget, target > 0 else { return nil }
        let words = wordCounts[book.reading.id] ?? 0
        return (Int((Double(words) / Double(target) * 100).rounded()), target)
    }

    // MARK: - Shelf acts (the strip's doors)

    @discardableResult
    func createShelf(named name: String) async -> String? {
        let wing = wingID
        do {
            let shelf = try await session.runner.run { ops in
                try ops.createShelf(name: name, wingID: wing)
            }
            receipt("Made the shelf \u{201C}\(shelf.name)\u{201D}.")
            return shelf.id
        } catch {
            refuse(error)
            return nil
        }
    }

    func renameShelf(_ id: String, to name: String) async {
        await run { try $0.renameShelf(id, to: name) }
    }

    func setGlyph(_ id: String, glyph: String?) async {
        await run { try $0.setShelfGlyph(id, glyph: glyph) }
    }

    /// Deleting a shelf returns its books to UNSHELVED and never touches a
    /// book (§19). The receipt says the one consequence.
    func deleteShelf(_ id: String) async {
        let name = shelves.first { $0.id == id }?.name ?? "shelf"
        let count = shelfCounts[id] ?? 0
        do {
            try await session.runner.run { try $0.deleteShelf(id) }
            if case .shelf(id) = scope { scope = .all }
            if defaultShelfID == id { makeDefault(nil) }
            receipt(BookcaseCopy.deletedShelf(name, books: count))
        } catch {
            refuse(error)
        }
    }

    func moveShelf(_ id: String, to insert: Operations.InsertPosition) async {
        await run { try $0.moveShelf(id, to: insert) }
    }

    /// Make Default — the shelf the Bookcase opens on (nil = All). LOCAL
    /// (P-13id-U1-1).
    func makeDefault(_ shelfID: String?) {
        defaultShelfID = shelfID
        prefs.defaultShelfID = shelfID
    }

    // MARK: - Book placement acts

    /// Re-shelve (a drop onto a shelf's name or header, or Move to Shelf ▸).
    /// nil = unshelved. Lands never-placed (the end of "my order" there).
    func reshelve(_ readingID: String, to shelfID: String?) async {
        guard shelfKey(of: readingID) != (shelfID ?? BookcaseBoard.unshelvedKey) else { return }
        let bookName = books.first { $0.reading.id == readingID }?.reading.name ?? "book"
        let shelfName = shelfID.flatMap { id in shelves.first { $0.id == id }?.name }
        do {
            try await session.runner.run { try $0.setReadingShelf(readingID, shelf: shelfID) }
            receipt(BookcaseCopy.reshelved(bookName, onto: shelfName))
        } catch {
            refuse(error)
        }
    }

    /// **A book dropped on the strip's "starred" row STARS it** (17y item
    /// (s), R-17y-9 — the strip's drop grammar; its menu twin is the row's
    /// own Star/Unstar). One-way: an already-starred book is a quiet
    /// nothing (the drop asked for what is already true). The write is the
    /// union star's one road (`setStarred(.reading)` — both stores; no cap
    /// since VX-643), and any refusal (a book deleted under the drag) speaks
    /// exactly as at every star door (`OpsRefusalCopy` — `StarsModel.toggle`'s
    /// words).
    /// Silent on success, like every star door: the ★ and the starred
    /// shelf's row are the answer (PROVISIONAL P-17y-B3-s5).
    func starBook(_ readingID: String) async {
        guard let book = books.first(where: { $0.reading.id == readingID }),
              !book.starred
        else { return }
        do {
            try await session.runner.run { ops in
                try ops.setStarred(.reading(readingID), starred: true)
            }
            lastError = nil
        } catch {
            refuse(error)
        }
    }

    /// Send to Top / Send to Bottom (my order's own doors, §20).
    func place(_ readingID: String, at placement: BookcaseOrdering.Placement) async {
        await run { try $0.placeReading(readingID, at: placement) }
    }

    /// A BOOK dropped onto a book row in "my order": land immediately before
    /// it — re-shelving first when the row sits on another shelf (one
    /// runner turn, two operations; the drag is the gesture).
    func dropBook(_ readingID: String, before targetID: String) async {
        guard readingID != targetID, let targetKey = shelfKey(of: targetID) else { return }
        let destination: String? = targetKey == BookcaseBoard.unshelvedKey ? nil : targetKey
        let moving = shelfKey(of: readingID) != targetKey
        do {
            try await session.runner.run { ops in
                if moving { try ops.setReadingShelf(readingID, shelf: destination) }
                try ops.placeReading(readingID, at: .before(targetID))
            }
            lastError = nil
        } catch {
            refuse(error)
        }
    }

    // MARK: - The book doors carried over (13i-b/13i-c)

    // (13i-d U2 ACT 0: `setPinned` RETIRED with the Mac's "Pin to Shelf Top"
    // door — the row's ★ door is the one star, `StarsModel.toggle`.)

    func setWordTarget(_ readingID: String, target: Int?) async {
        await run { try $0.setReadingWordTarget(readingID, wordTarget: target) }
        await refreshAggregates()
    }

    func setMaxPosts(_ readingID: String, maxPosts: Int?) async {
        await run { try $0.setReadingMaxPosts(readingID, maxPosts: maxPosts) }
    }

    // (VX-829: the re-designation door — round 2, MAJOR 2's "Use as Daily
    // Journal" — moved to the book rows' one brain, `BookRowDoors
    // .designateDailyJournal`, with the rest of the row menu's acts.)

    /// **BIND INTO A BOOK** (13i-b U3 — the sitting record §3, §14.6). The
    /// SAME row becomes the book (§19.6) and it keeps collecting. Reports
    /// what happened rather than going quiet: binding changes what a row IS.
    func bind(
        _ readingID: String, ownedNotes: Operations.BindOwnedNotes = .leaveOut
    ) async {
        do {
            // VX-829: the act's ONE body (`BookRowActs.bind` — the book row
            // menu beyond the Bookcase runs it too); the board words its
            // outcome. 13i-c U3: the receipt names the owned-notes limb's.
            receipt(try await BookRowActs.bind(
                session: session, readingID: readingID, ownedNotes: ownedNotes))
        } catch let error as OperationError {
            refuse(bookRefusal(error, readingID: readingID))
        } catch {
            refuse(OpsRefusalCopy.macPlainWords(for: error))
        }
        await refreshAggregates()
    }

    /// **The spawn's PREFILL** (13i-c — R-13ic-1 and her item (i)): the
    /// rule's POSITIVE tags, each a LIVE tag of the gathering's wing.
    nonisolated static func spawnPrefill(_ db: Database, gathering: Reading) throws -> [String] {
        try RuleGrammar.positiveTagIDs(of: RuleGrammar.decode(gathering.querySpec))
            .filter { try Queries.tagIsLive(db, id: $0, wingID: gathering.wingId) }
    }

    /// **MAKE A BOOK FROM THIS GATHERING** (13i-b U3 — the spawn): a SIBLING
    /// book carrying the gathering's rule, in its wing, intake on;
    /// `createReading`'s creation-time backfill seats the current matches.
    /// `outflow` is the spawn sheet's CHOSEN set; nil = the prefill. The
    /// sibling lands where every non-context mint lands — unshelved (§19).
    @discardableResult
    func spawnBook(
        from gatheringID: String, named name: String, outflow chosen: [String]? = nil
    ) async -> String? {
        do {
            // VX-829: the act's ONE body (`BookRowActs.spawnBook` — the book
            // row menu beyond the Bookcase runs it too); the board words it.
            let made = try await BookRowActs.spawnBook(
                session: session, from: gatheringID, named: name, outflow: chosen)
            receipt(made.receipt)
            await refreshAggregates()
            return made.bookID
        } catch {
            refuse(ReadingsViewModel.plainWords(error))
        }
        return nil
    }

    /// **What a book's row does with the notes dropped on it**: each joins the
    /// book through the one add road below. Answers whether the drop carried a
    /// note at all; the add's own outcome is spoken, never returned.
    func acceptNotes(_ tokens: [NoteDragToken], onto readingID: String) -> Bool {
        for token in tokens {
            Task { await addPost(token.noteID, to: readingID) }
        }
        return !tokens.isEmpty
    }

    /// Drag a NOTE onto a book row (sitting 1). Tolerant of the already-in
    /// case — a drop is a gesture, not a form. R98: a GATHERING accepts the
    /// drop BY TAGGING (apply-and-report). A note that joins a book says so in
    /// the words the note's own Add to Book says it in.
    func addPost(_ postID: String, to readingID: String) async {
        do {
            let reading = books.first { $0.reading.id == readingID }?.reading
            if reading?.kind == .gathering {
                let result = try await session.runner.run { ops in
                    try ops.collectPostIntoSmartReading(postID, into: readingID)
                }
                // VX-241: the op's in-transaction fact decides "shows it
                // now" (the board lists unarchived books, but the row can be
                // stale under an archive from another door).
                receipt(BookcaseCopy.collectReceipt(result))
            } else {
                // 13i-c U4 (§4 row 17): the one membership road — an
                // ownership refusal OPENS the choice sheet (P-2).
                let joined = try await membershipDoors.addOrOffer(postID, to: readingID)
                if joined, let name = reading?.name {
                    receipt(AddToBookCopy.added(to: name))
                } else {
                    lastError = nil
                }
            }
        } catch let error as OperationError {
            if case .alreadyInReading = error { return }
            if case .smartFilterUnsatisfiable(_, let reason) = error {
                refuse("That book can't take this note: \(reason)")
            } else {
                refuse(bookRefusal(error, readingID: readingID))
            }
        } catch {
            refuse(OpsRefusalCopy.macPlainWords(for: error))
        }
        await refreshAggregates()
    }

    // MARK: - Speaking (the one status seam — 18i)

    /// A refusal: always the toast (18i), and kept for the pins.
    func refuse(_ text: String) {
        lastReport = nil
        lastError = text
        session.status.refuse(text)
    }

    private func refuse(_ error: Error) {
        refuse(ReadingsViewModel.plainWords(error))
    }

    /// **A refusal about ONE book on the board** (13i-d U6 — KnownIssues row
    /// 106): the board holds the row, so a finished book names Reopen and a
    /// SEALED one Unseal (Reopen refuses there, R-13ic-3) — the book's own
    /// words through `BookStateCopy.refusal`. Every other refusal is said in the
    /// books' words, never a case's name (`ReadingsViewModel.plainWords`).
    func bookRefusal(_ error: OperationError, readingID: String) -> String {
        if case .lockedReading = error,
           let row = books.first(where: { $0.reading.id == readingID }) {
            return BookStateCopy.refusal(
                for: error, name: row.reading.name, sealed: row.reading.sealedAt != nil)
        }
        return ReadingsViewModel.plainWords(error)
    }

    /// A receipt: the quiet slot under her default (18i), the toast under
    /// `.toast`, nothing under `.off`.
    func receipt(_ text: String) {
        lastError = nil
        lastReport = text
        session.status.receipt(text)
    }

    private func run(_ body: @escaping @Sendable (Operations) throws -> Void) async {
        do {
            try await session.runner.run(body)
            lastError = nil
        } catch {
            // The shelf family's words come from the shared table behind these.
            refuse(ReadingsViewModel.plainWords(error))
        }
    }
}

/// The board's own words (the receipts it speaks; 13s may re-voice).
///
/// VM-78 batch A (VM-21): the collect/mint RECEIPT FAMILY (`shownByTagging`,
/// `taggedWhileArchived`, `alreadyMatchesWhileArchived`, `shownByMint` and
/// their private tails) lives in `Shared/CollectReceiptCopy.swift` — the
/// phone's membership sheet speaks it too. This extension keeps the board's.
nonisolated extension BookcaseCopy {
    // 13i-d U6 (a) — the vocabulary sweep's words on the board ("smart"
    // retired app-wide — the sitting record §1, §14).

    /// The New Book prompt's message — the three kinds it mints, in lesson
    /// 1's terms (§25): a book HOLDS, a gathering SHOWS and holds nothing.
    static let newBookMessage =
        "A book holds the notes you put in it, in your order; a gathering shows every "
        + "note its rule matches and holds none of them; a journal book holds dated entries."

    /// A note dropped on a GATHERING's row (R98 — adding IS tagging): the
    /// receipts say what the act did — it tagged — and why the gathering now
    /// shows the note. Never "collected"/"added" (a gathering holds nothing)
    /// — save her own "Added to the gathering." (#217), the mint's arm for a
    /// new note that needed to wear nothing.
    static let alreadyShowing = "Already showing \u{2014} it matches this gathering's rule."

    /// The board's collect receipt (a note dropped on a gathering's row):
    /// the op's own in-transaction fact decides whether "shows it now" is
    /// true (VX-241). VX-249: a collect that SET the star names it — the
    /// mint's family exactly (`shownByMint`, whose tags-only arm IS
    /// `shownByTagging`, so a tags-only collect reads as it did).
    static func collectReceipt(_ result: Operations.SmartCollectResult) -> String {
        switch (result.gatheringArchived, result.alreadyMatched) {
        case (false, true): alreadyShowing
        case (false, false): shownByMint(result.appliedTagPaths, starred: result.starred)
        case (true, true): alreadyMatchesWhileArchived
        case (true, false): taggedWhileArchived(result.appliedTagPaths, starred: result.starred)
        }
    }

    // The registry's verbs (13i-d U1).
    static let newShelfVerb = "New Shelf"
    static let renameShelfVerb = "Rename\u{2026}"
    static let setGlyphVerb = "Set Glyph\u{2026}"
    static let makeDefaultVerb = "Make Default"
    /// `.makeDefaultShelf`'s other direction, on the shelf that IS the
    /// default (the `toggleStar` Star/Unstar shape — one act, two words).
    static let openOnAllVerb = "Open on All Instead"
    static let moveToStartVerb = "Move to Start"
    static let moveToEndVerb = "Move to End"
    static let deleteShelfVerb = "Delete Shelf\u{2026}"
    static let moveToShelfVerb = "Move to Shelf"
    static let sendToTopVerb = "Send to Top"
    static let sendToBottomVerb = "Send to Bottom"
    static let unshelvedName = "Unshelved"
    /// 17y (s) — the starred shelf's word (R-17y-9: lowercase, the strip's
    /// idiom — PROVISIONAL P-17y-B3-s2) and its hover (no count, no
    /// sentence INLINE — her second addendum: the row is the bare word).
    static let starredShelfName = "starred"
    static let starredShelfHelp =
        "Every starred book, wherever it\u{2019}s shelved \u{2014} drop a book here to star it"
    /// The one-liner, drawn ONLY in the solo'd board when nothing is starred
    /// (her addendum: "only give it the one liner when you click on it").
    static let starredShelfEmpty =
        "No starred books \u{2014} star one from its menu, or drop it on \u{201C}starred\u{201D}."
    static let unavailableNote = "Open the Bookcase to arrange shelves and books."
    static let placingUnavailableNote =
        "Switch the Bookcase's order to \u{201C}my order\u{201D} to place books by hand."
    /// 17y B2 (b) — my order's row grip (the app's one handle glyph, ⠿ —
    /// the Lenses rows', the book view's chapter headers', the Book Panel's).
    static let gripGlyph = "\u{283F}"
    /// The grip column's width — inside the row, pulled into the board's
    /// 28-pt gutter so the name column never moves between orders.
    static let gripColumn: CGFloat = 16
    /// Promises only what §20 delivers (the B2 ladder's NIT-6): a drop lands
    /// right above its row EXCEPT across the starred line — starred books
    /// always float first, so a book dropped across it settles in its own
    /// half (QUESTIONS #184(h)). Wording PROVISIONAL (13s re-voices).
    static let gripHelp =
        "Drag to place this book by hand, on any shelf. Dropped on a book, it lands right above "
        + "it \u{2014} except across the starred line: starred books always stay first."

    /// The shelf delete's confirm (P-13id-U1-4 — the one net for cheap
    /// metadata with no Trash and no undo).
    static func deleteShelfTitle(_ name: String) -> String {
        "Delete the shelf \u{201C}\(name)\u{201D}?"
    }

    static func deleteShelfMessage(books: Int) -> String {
        books == 0
            ? "It holds no books. No book is ever touched by deleting a shelf."
            : "Its \(books) \(books == 1 ? "book returns" : "books return") to Unshelved "
                + "— no book is touched."
    }

    static func deletedShelf(_ name: String, books: Int) -> String {
        books == 0
            ? "Deleted the shelf \u{201C}\(name)\u{201D}."
            : "Deleted the shelf \u{201C}\(name)\u{201D} — its \(books) "
                + "\(books == 1 ? "book is" : "books are") unshelved now."
    }

    static func reshelved(_ book: String, onto shelf: String?) -> String {
        if let shelf { return "Moved \u{201C}\(book)\u{201D} to \(shelf)." }
        return "\u{201C}\(book)\u{201D} is unshelved now."
    }
}
