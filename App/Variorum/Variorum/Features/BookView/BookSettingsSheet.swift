//
//  BookSettingsSheet.swift
//  Variorum
//
//  The navigator's settings leg (R43) — moved out of `BookView.swift` at
//  13i-c U3 (P-9: that file was 2,600 lines and this sheet grew two
//  sections).
//
//  13i-c U3 — THE BOOK SETTINGS SHEET (the 13i-c plan §7 U3 row; the sitting
//  record §4 "the COLLECTING pane", §5, §6; her post-close ruling 2 — the
//  DISCOVERABILITY report: "the book's own ⚙ Book Settings sheet carries NO
//  rule/dial/auto-tag … she could not find it from inside the book"). The
//  sheet is the SAME pane for a book and a gathering (§4: "its rule IS the
//  object, so binding keeps the user's mental map"):
//
//  - Name · Word target · Note cap — as shipped.
//  - **COLLECTING**, written as sentences (`CollectingCopy`): "Gathers from:
//    …" · "New matches: …" · "Notes written here are tagged: …" (a book) —
//    or the rule and the HIDE-OWNED toggle (a gathering) — with ONE "Edit…"
//    door into the rule editor.
//  - **STATE**: Finished · Sealed · Owned, their doors drawn from
//    `BookStateDoorSet` and acted through `BookStateDoors` — the SAME brain
//    and confirms the shelf row's menu uses.
//

import GRDB // AsyncValueObservation iteration (13n-c U3: the grant row's held read)
import SwiftUI
import VariorumCore

// MARK: - The Collecting sentences (pure)

/// A gathering's hide-owned toggle, three states (the plan §3 — nil FOLLOWS
/// the global default, `hide_owned_default`, SHOW unless she says otherwise).
nonisolated enum HideOwnedChoice: Equatable, Sendable, CaseIterable {
    case followDefault, show, hide

    init(stored: Bool?) {
        switch stored {
        case nil: self = .followDefault
        case false?: self = .show
        case true?: self = .hide
        }
    }

    /// What `setReadingHideOwned` stores for this choice.
    var stored: Bool? {
        switch self {
        case .followDefault: nil
        case .show: false
        case .hide: true
        }
    }
}

/// One Collecting sentence: a muted label and its value. A value that is
/// HER vocabulary (the rule read aloud — tag paths; the outflow's paths) is
/// never `chromeLabel`'d; a value in the APP's words ("join quietly at the
/// end", "nothing by itself") is voiced like any chrome word (`appWords` —
/// the U3 walk's W-3: "wait at Arrivals" stood capitalised beside lowercased
/// Terminal labels).
nonisolated struct CollectingLine: Equatable, Sendable {
    let label: String
    let value: String
    var appWords: Bool

    init(label: String, value: String, appWords: Bool = false) {
        self.label = label
        self.value = value
        self.appWords = appWords
    }
}

/// **One Collecting sentence with its value as runs** (VX-1134): each tag
/// term carries its tag, so its name wears the tag's chosen colour and the
/// words around it stay the sentence's ink. The runs joined are `line.value`,
/// byte for byte.
nonisolated struct CollectingSentence: Equatable, Sendable {
    let line: CollectingLine
    let runs: [TagWordsRun]

    /// A sentence that names no tag: its value is one run of words.
    static func plain(_ line: CollectingLine) -> CollectingSentence {
        CollectingSentence(line: line, runs: [.words(line.value)])
    }
}

/// Every word the Collecting section says. Wording PROVISIONAL (13s
/// re-voices); the sentences' SHAPE is the sitting record §4's, ruled.
nonisolated enum CollectingCopy {
    static let section = "Collecting"
    static let stateSection = "State"
    static let gathersFromLabel = "Gathers from:"
    static let nothingByItself = "nothing by itself"
    static let unreadableRule = "a rule this version can\u{2019}t read"
    static let taggedNothing = "nothing"
    static let editDoor = "Edit\u{2026}"
    static let hideOwnedLabel = "Notes an owned book holds:"
    /// 13i-d U4 (F-U3-5): the hide-owned row's registry verb — the act its
    /// three chips set (`setReadingHideOwned`). Wording PROVISIONAL (13s).
    static let hideOwnedVerb = "Show or Hide Owned Notes"
    /// The extent fields' faint hint (13i-d U3 — was the fields' titles'
    /// "(blank = none)" suffix).
    static let blankIsNone = "blank = none"

    static func title(isBook: Bool) -> String { isBook ? "Book Settings" : "Gathering Settings" }

    // 13i-d U3 — the doors INTO the sheet (the sitting record §4: "reachable
    // from the book's ⋯ menu and the Bookcase row's context menu").
    /// The registry's verb (the plain book's); a gathering's row says its own.
    static let openVerb = "Book Settings\u{2026}"
    static func openVerb(isBook: Bool) -> String { title(isBook: isBook) + "\u{2026}" }
    static let openUnavailableNote =
        "A book's settings live on the book \u{2014} right-click it on the Bookcase, or use "
        + "the gear on its masthead."

    // 13i-d U3 — THE JOURNAL TRAIT's sentence (the sitting record §10,
    // verbatim: "Entries: date-stamped, named by their day, sorted by date —
    // on/off").
    static let journalTraitVerb = "Date-Stamped Entries"
    static let journalTraitLabel = "Entries:"
    static let journalTraitValue = "date-stamped, named by their day, sorted by date"
    /// The toggle's two words (the sentence's "on/off").
    static func journalTraitState(_ on: Bool) -> String { on ? "on" : "off" }
    static let journalTraitHelp =
        "Notes written here get the day's date, are named by it until you title them, and "
        + "the book sorts by date. Turning it off never changes an entry you already have."

    /// The rule in words — the boolean tree read aloud: tags by their live
    /// path, a deleted one by the name it had (`TagNameWords` — "#walk
    /// (deleted)", "(deleted tag)" where no row names it), the star, `not`,
    /// and `and` / `or` with a nested group in parentheses.
    static func ruleWords(
        _ term: RuleTerm, paths: [String: String], names: [String: StoredTagName] = [:]
    ) -> String {
        TagNameInk.string(ruleRuns(term, paths: paths, names: names))
    }

    /// **The same words as runs** (VX-1134): each live tag term carries its
    /// tag, so its name wears the tag's chosen colour — a copy a sync fold
    /// retired its survivor's (`roots`); a dead term and every joining word
    /// carry none. `ruleWords` is these runs joined.
    static func ruleRuns(
        _ term: RuleTerm, paths: [String: String], names: [String: StoredTagName] = [:],
        roots: [String: String] = [:]
    ) -> [TagWordsRun] {
        runs(term, paths: paths, names: names, roots: roots, nested: false)
    }

    /// One stored tag id as a run: its live path in its tag's colour, else
    /// the name it had in plain words.
    static func tagRun(
        _ id: String, paths: [String: String], names: [String: StoredTagName], roots: [String: String]
    ) -> TagWordsRun {
        if !id.isEmpty, let path = paths[id] { return .tag("#\(path)", .id(roots[id] ?? id)) }
        return .words(TagNameWords.term(id.isEmpty ? nil : names[id]))
    }

    private static func runs(
        _ term: RuleTerm, paths: [String: String], names: [String: StoredTagName], roots: [String: String],
        nested: Bool
    ) -> [TagWordsRun] {
        switch term {
        case .tag(let id):
            return [tagRun(id, paths: paths, names: names, roots: roots)]
        case .star:
            return [.words(RuleEditorCopy.starred)]
        case .not(let inner):
            return [.words("not ")] + runs(inner, paths: paths, names: names, roots: roots, nested: true)
        case .and(let terms), .or(let terms):
            let joiner = if case .and = term { " and " } else { " or " }
            var joined: [TagWordsRun] = []
            for (index, inner) in terms.enumerated() {
                if index > 0 { joined.append(.words(joiner)) }
                joined += runs(inner, paths: paths, names: names, roots: roots, nested: true)
            }
            return nested && terms.count > 1 ? [.words("(")] + joined + [.words(")")] : joined
        case .legacyProfile, .legacyEntryDateFrom, .legacyEntryDateTo:
            return [.words(RuleEditorCopy.legacy(term))]
        }
    }

    /// "Gathers from: …" — the rule, or what its absence means for THIS kind
    /// (a book with no rule collects nothing by itself — the kill switch; a
    /// gathering with no rule shows nothing — R-13ic-4, said whole).
    static func gathersFrom(
        _ rule: RuleGrammar.ReadResult, isBook: Bool, paths: [String: String],
        names: [String: StoredTagName] = [:]
    ) -> CollectingLine {
        gathersFromSentence(rule, isBook: isBook, paths: paths, names: names).line
    }

    /// `gathersFrom` with its value as runs (VX-1134).
    static func gathersFromSentence(
        _ rule: RuleGrammar.ReadResult, isBook: Bool, paths: [String: String],
        names: [String: StoredTagName] = [:], roots: [String: String] = [:]
    ) -> CollectingSentence {
        switch rule {
        case .rule(let term):
            let runs = ruleRuns(term, paths: paths, names: names, roots: roots)
            return CollectingSentence(
                line: CollectingLine(label: gathersFromLabel, value: TagNameInk.string(runs)), runs: runs)
        case .none:
            return .plain(isBook
                ? CollectingLine(label: gathersFromLabel, value: nothingByItself, appWords: true)
                : CollectingLine(label: "", value: RuleEditorCopy.noRuleGathering))
        case .malformed:
            return .plain(CollectingLine(label: gathersFromLabel, value: unreadableRule, appWords: true))
        }
    }

    /// "New matches: join quietly at the end / wait at Arrivals" (nil
    /// stored reads AUTO — P-13ib-5).
    static func newMatches(_ seating: IntakeSeating?) -> CollectingLine {
        CollectingLine(
            label: RuleEditorCopy.joinLabel,
            value: seating == .arrivals ? RuleEditorCopy.joinArrivals : RuleEditorCopy.joinAuto,
            appWords: true)
    }

    /// "Notes written here are tagged: #a #b / nothing".
    static func taggedHere(
        _ ids: [String], paths: [String: String], names: [String: StoredTagName] = [:]
    ) -> CollectingLine {
        taggedHereSentence(ids, paths: paths, names: names).line
    }

    /// `taggedHere` with its value as runs (VX-1134): each live tag in its
    /// colour, a deleted entry by the name it had (P-1323-D3 keeps it).
    static func taggedHereSentence(
        _ ids: [String], paths: [String: String], names: [String: StoredTagName] = [:],
        roots: [String: String] = [:]
    ) -> CollectingSentence {
        guard !ids.isEmpty else {
            return .plain(CollectingLine(label: RuleEditorCopy.autoTagLabel, value: taggedNothing, appWords: true))
        }
        var runs: [TagWordsRun] = []
        for (index, id) in ids.enumerated() {
            if index > 0 { runs.append(.words(" ")) }
            runs.append(tagRun(id, paths: paths, names: names, roots: roots))
        }
        return CollectingSentence(
            line: CollectingLine(label: RuleEditorCopy.autoTagLabel, value: TagNameInk.string(runs)),
            runs: runs)
    }

    /// The Collecting sentences for one reading, in the order they draw.
    static func sentences(
        for reading: Reading, paths: [String: String], names: [String: StoredTagName] = [:]
    ) -> [CollectingLine] {
        collecting(for: reading, paths: paths, names: names).map(\.line)
    }

    /// The same sentences with their values as runs — what the sheet draws.
    static func collecting(
        for reading: Reading, paths: [String: String], names: [String: StoredTagName] = [:],
        roots: [String: String] = [:]
    ) -> [CollectingSentence] {
        let isBook = reading.kind == .book
        var lines = [gathersFromSentence(
            RuleGrammar.read(reading.querySpec), isBook: isBook, paths: paths, names: names, roots: roots)]
        if isBook {
            lines.append(.plain(newMatches(reading.intakeSeating)))
            lines.append(taggedHereSentence(reading.autoTagIDs, paths: paths, names: names, roots: roots))
        }
        return lines
    }

    /// The hide-owned toggle's three words; the follow-default one says what
    /// the app's default currently is, so the choice is never a riddle.
    static func hideOwnedWord(_ choice: HideOwnedChoice, defaultHides: Bool) -> String {
        switch choice {
        case .followDefault: defaultHides ? "as the app does (hidden)" : "as the app does (shown)"
        case .show: "show them"
        case .hide: "hide them"
        }
    }

    // The STATE section's sentences. VM-78 batch A: the first sentence of the
    // Finished caption and the whole Sealed caption are the phone's too, so
    // they live in `Shared/BookStateCopy.swift` (bytes unchanged here).
    static let finishedCaption = BookStateCopy.finishedMeans + " A finished book opens as pure text."
    static let finishedWhileSealed =
        "A sealed book stays finished \u{2014} Unseal reopens it."
    static let sealOpenCaption = "Sealed means the book is done."
    static let sealedCaption = BookStateCopy.sealedMeans
    static let ownCaption = "An owned book is the only place its notes live."
    static let ownedCaption = "This book owns its notes \u{2014} each one lives only here."
    static let finishedToggle = "Finished"
    // 13i-e U2 — the State section's ARCHIVED row (R-13ie-1…4; her rider's
    // keep-forever framing: "it's just supposed to not be in the library, but
    // you do want to keep it forever"). The daily Journal's caption is the
    // sitting record §10's own sentence (`BookArchiveCopy.dailyJournalCaption`).
    static let archiveCaption =
        "Archiving keeps it forever \u{2014} off the Bookcase, under Archived, with no countdown."
    static let archivedCaption = "Archived \u{2014} kept under Archived, off the Bookcase."

    static func archiveCaption(for reading: Reading) -> String {
        if Queries.isDailyJournalMintShape(reading) { return BookArchiveCopy.dailyJournalCaption }
        return reading.archivedAt != nil ? archivedCaption : archiveCaption
    }

    /// VX-829 — the State section's WING row: where the book lives, and what
    /// a move takes with it (the move's own confirm says the rest — what
    /// comes, what is severed, a twin name). PROVISIONAL wording (her bundle).
    static func wingCaption(_ wingName: String, isGathering: Bool) -> String {
        let place = "In \u{201C}\(wingName)\u{201D}."
        return isGathering
            ? place + " A gathering shows the notes of the wing it\u{2019}s in."
            : place + " Moving the book takes its notes with it."
    }
}

// MARK: - What the sheet draws (13i-d U3 — row 107)

/// **WHICH of the sheet's fields and controls draw, as data** — the face and
/// its DEBUG probe read the same answer, so they can never disagree.
nonisolated enum BookSettingsFace {
    enum Field: String, CaseIterable, Sendable {
        case name = "Name"
        case wordTarget = "Word target"
        case noteCap = "Note cap"
    }

    /// A BOOK draws all three. A GATHERING has no word target or capacity
    /// (the sitting record §3; P-13ic-U3-2 ruled to its letter — KnownIssues
    /// row 107) — except a value ALREADY stored (a 13i-b-era gathering), whose
    /// field stays so it can be cleared: the legacy way out (P-13id-U3-3).
    static func fields(for reading: Reading) -> [Field] {
        guard reading.kind == .gathering else { return Field.allCases }
        var fields: [Field] = [.name]
        if reading.wordTarget != nil { fields.append(.wordTarget) }
        if reading.maxPosts != nil { fields.append(.noteCap) }
        return fields
    }

    /// A gathering has no finish (§3) — the control draws only on one ALREADY
    /// finished, where it is the Reopen door (`BookStateDoorSet`'s own cell).
    static func showsFinished(for reading: Reading) -> Bool {
        reading.kind == .book || reading.locked
    }

    /// 13n-c U3 — whether the grant row draws (P-2 + VX-272). **VX-189 (her
    /// word 2026-10-28 — "gatherings should have shared with doors"; book
    /// parity, superseding VX-185's P-VX185-2 "a gathering's Book Settings
    /// shows no sharing line" and VX-549's MB-18 "not built"):** a BOOK and a
    /// GATHERING alike — a gathering is a grant place of its own since
    /// VX-549, its reach the rule's (`Queries.mcpBookReach` →
    /// `decideGathering`).
    /// 13n-c Stage B R1 B4: `grantable` is the FENCE's own answer for this
    /// reading (`BookSettingsModel.isGrantable` — `Queries.mcpBookFacts` /
    /// `mcpGatheringFacts`, the derivation sites the op's refusal and the
    /// sheet's offer read), never a second fence spelled here from the profile
    /// and the Private flag (plan §2: no parallel fence).
    static func showsGrantRow(for reading: Reading, grantable: Bool, canShare: Bool) -> Bool {
        canShare && grantable
    }

    /// The grant row's sentence: "Shared with claude-code (read and suggest)"
    /// or "No client reaches this book." — "…this gathering." on a gathering
    /// (VX-189; PROVISIONAL wording P-440-11).
    static func grantRowCaption(_ reach: [MCPPlaceReach], kind: ReadingKind = .book) -> String {
        reach.isEmpty ? MCPShareCopy.notShared(kind)
            : "\(MCPShareCopy.sharedWithLabel) \(MCPShareCopy.clients(reach))"
    }

    /// VX-189: the row's Share… opens THE grant sheet on this reading's OWN
    /// place — a gathering's on the gathering (`MCPGrantPrefill.reading`),
    /// nothing replaced, WHO asked (the book row's road, unchanged).
    static func grantOpening(for reading: Reading) -> MCPGrantOpening {
        MCPGrantOpening(place: .reading(reading), origin: .place)
    }

    /// **VX-1007 — the Private row's face** (books only): whether it is
    /// ticked, whether it is LOCKED, and the one line under it.
    struct PrivateRow: Equatable {
        let ticked: Bool
        let locked: Bool
        let caption: String
    }

    static func privateRow(isPrivate: Bool, isDailyJournal: Bool) -> PrivateRow {
        isDailyJournal
            ? PrivateRow(ticked: true, locked: true, caption: PrivateMarkCopy.dailyJournalCaption)
            : PrivateRow(ticked: isPrivate, locked: false, caption: PrivateMarkCopy.bookCaption)
    }

    /// 13i-e U2 — the State section's Archived row: Archive or Unarchive, from
    /// the ONE archive table (`BookArchiveDoorSet` — the sheet carries no
    /// Delete door, so only its archive half draws here).
    static func archiveDoor(for reading: Reading) -> CapabilityID? {
        BookArchiveDoorSet.rendered(for: BookArchiveFacts(reading))
            .first { $0 == .archiveBook || $0 == .unarchiveBook }
    }
}

// MARK: - The model

/// The sheet's own brain: the Collecting projection (tag paths, the global
/// hide-owned default), the rule editor's door, the hide-owned write, and
/// the state doors. Holds projections and ids; every write is an op's.
@MainActor
@Observable
final class BookSettingsModel {
    @ObservationIgnored let session: AppSession
    let readingID: String
    /// Live paths of every tag the rule and the outflow name — and (VX-1037)
    /// every tag a lane's rule names, and each such tag's live survivor
    /// where a sync fold retired it (`tagRoots`).
    private(set) var paths: [String: String] = [:]
    /// The stored ids the rule, the outflow and the lanes name, read through
    /// their fold class (`Queries.liveRootIDs`): a copy a sync fold retired
    /// maps to its live survivor, a live id to itself; a dead one is absent.
    private(set) var tagRoots: [String: String] = [:]
    /// What each of those stored ids names here (`Queries.storedTagNames`):
    /// a deleted tag's words are the name it had (VX-1327).
    private(set) var names: [String: StoredTagName] = [:]
    /// The collecting rule's standing (`Queries.ruleStanding`): a book a
    /// deleted tag has left unable to match says it stopped (R-1186-4).
    private(set) var standing: Queries.RuleStanding = .none
    /// Each lane as the faces read it (`Queries.gatheringLanes`): its name, and
    /// whether it is a deleted tag's leftover (VX-1327).
    private(set) var laneHeadings: [Queries.LaneHeading] = []
    /// VX-1037 (L-8): the wing's live tags — "+ add lane"'s quick path and the
    /// "a lane for each tag under…" families (a gathering's sheet only).
    private(set) var wingTags: [VariorumCore.Tag] = []
    private(set) var hideOwnedDefault = false
    /// 13n-b U2 (R-13nb-4): the book's Private mark (read with the rest;
    /// kept off the `Reading` model so no stale model can ever clear it).
    private(set) var isPrivate = false
    /// **VX-1007 — THE daily Journal** (the fence's book leg, read through
    /// the faces' one fact — `Queries.privateBookMarks`' `dailyJournal`): its
    /// Private row is ticked and LOCKED with one line saying why (her ruling,
    /// 2026-11-18: "ticked and locked"); nothing is ever stamped for it.
    private(set) var isDailyJournal = false
    /// VX-641: the library has EVER had an MCP client (`MCPLibraryClients`,
    /// the pane's own fact), read with the mark.
    private(set) var libraryHasHadClient = false
    /// **VX-641 — the Private row shows** once the library has had a client,
    /// and always while the book is marked (her ruling 2026-10-28; the mark
    /// syncs, clients don't). LATCHED for the sheet's life (PROVISIONAL — the
    /// VX-648 record's bundle): clearing a mark in a library that never had a
    /// client keeps the row where her cursor is until the sheet closes.
    private(set) var showsPrivateRow = false

    private func notePrivateRowShown() {
        if MCPLibraryClients.showsPrivateRow(everHadClient: libraryHasHadClient, marked: isPrivate) {
            showsPrivateRow = true
        }
    }
    /// 13n-c U3 — who reaches this book now, and how far (the grant row —
    /// `Queries.mcpBookReach`, the ONE rule's why). Held while the sheet is up
    /// (`watchReach`) so a grant made from the row's own Share… shows at once.
    private(set) var reach: [MCPPlaceReach] = []
    /// 13n-c Stage B R1 B4 — whether a grant may name this book NOW, the
    /// fence's own answer (`isGrantable`), held with the reach so a Private
    /// mark or a daily-Journal designation hides the row at once.
    private(set) var grantable = false
    let stateDoors: BookStateDoors

    init(session: AppSession, readingID: String) {
        self.session = session
        self.readingID = readingID
        self.stateDoors = BookStateDoors(session: session)
    }

    /// The one-shot read behind the sentences — re-run whenever the rule,
    /// the outflow or the toggle changes (the host keys it on them).
    func load(for reading: Reading) async {
        let ids = Array(RuleGrammar.tagIDs(of: RuleGrammar.decode(reading.querySpec)))
            + reading.autoTagIDs
            + GatheringLanes.decode(reading.lanes).flatMap { RuleGrammar.tagIDs(of: $0.rule) }
        let readingID = readingID
        if reading.kind == .gathering {
            let wing = reading.wingId
            wingTags = (try? await session.database.read { db in try Queries.allTags(db, wingID: wing) }) ?? []
        }
        let spec = reading.querySpec
        guard let (paths, roots, hides, marked, hadClient, daily, leftovers) = try? await session.database.read({ db in
            let roots = try Queries.liveRootIDs(db, ids: ids)
            return (try Queries.tagPaths(db, ids: ids + Set(roots.values)), roots,
                    try Queries.hideOwnedDefault(db),
                    try Queries.isBookPrivate(db, readingID: readingID), try Queries.mcpLibraryHasHadClient(db),
                    // VX-1007: the fence's book leg, through the faces' one fact.
                    try Queries.privateBookMarks(db, readingIDs: [readingID])[readingID]?.dailyJournal ?? false,
                    // VX-1327: the names a deleted tag had, the rule's standing, the lanes.
                    (try Queries.storedTagNames(db, ids: ids), try Queries.ruleStanding(db, querySpec: spec),
                     try Queries.gatheringLanes(db, readingID: readingID)))
        }) else { return }
        self.paths = paths
        tagRoots = roots
        (names, standing, laneHeadings) = leftovers
        hideOwnedDefault = hides
        isPrivate = marked
        isDailyJournal = daily
        libraryHasHadClient = hadClient
        notePrivateRowShown()
    }

    /// **A lane as every other face reads it** (the page, List, the Index —
    /// `Queries.storedLanes`): each id its rule names read through
    /// `tagRoots`, so a copy a sync fold retired names its survivor, by name
    /// and by colour. For the words only: every write starts from the stored
    /// set, so nothing stored is rewritten (notes/plans/vx-1186/design.md §7).
    func shown(_ lane: GatheringLanes.Lane) -> GatheringLanes.Lane {
        GatheringLanes.Lane(name: lane.name, rule: RuleGrammar.mapTagIDs(lane.rule) { tagRoots[$0] ?? $0 })
    }

    /// The held heading of the lane at `index`, while it still reads as the
    /// row drawn (the read is re-run whenever the lanes change).
    func heading(_ lane: GatheringLanes.Lane, at index: Int) -> Queries.LaneHeading? {
        laneHeadings.first { $0.index == index && $0.lane == lane }
    }

    /// A book a deleted tag has left unable to match: it has stopped
    /// (R-1186-4). Nil for a rule that can still match or never could, and
    /// for a gathering.
    func stoppedSentence(_ reading: Reading) -> String? {
        guard reading.kind == .book, standing.isLeftover else { return nil }
        return TagNameWords.bookStopped(standing.deadTags)
    }

    /// **13n-c U3 — the grant row's held read** (reading + the grants store
    /// only; never `container`, so never at autosave rate).
    func watchReach() async {
        let id = readingID
        do {
            for try await value in session.database.observe({ db in
                GrantRowFacts(
                    reach: try Queries.mcpBookReach(db, readingID: id),
                    grantable: try Self.isGrantable(db, readingID: id))
            }) {
                if reach != value.reach { reach = value.reach }
                if grantable != value.grantable { grantable = value.grantable }
            }
        } catch {}
    }

    /// The grant row's held facts (one observation — `reading` + the grants
    /// store; never `container`, so never at autosave rate).
    nonisolated struct GrantRowFacts: Equatable, Sendable {
        let reach: [MCPPlaceReach]
        let grantable: Bool
    }

    /// **May a grant name this book — or gathering?** — the fence's OWN facts
    /// (`Queries.mcpBookFacts`: a live BOOK with no fence — not THE daily
    /// Journal, not Private; VX-189: `Queries.mcpGatheringFacts`, a live
    /// GATHERING on the same two fragments), the very reads `insertMCPGrant`
    /// refuses on and `mcpGrantableBooks` / `mcpGrantableGatherings` /
    /// `mcpFencedBookIDs` filter by. Never re-derived.
    nonisolated static func isGrantable(_ db: Database, readingID: String) throws -> Bool {
        guard let facts = try Queries.mcpBookFacts(db, readingID: readingID)
            ?? Queries.mcpGatheringFacts(db, readingID: readingID)
        else { return false }
        return facts.fence == nil
    }

    /// Pins hand a reach in (hosted `.task`s don't fire under the test host).
    func adoptReach(_ value: [MCPPlaceReach], grantable: Bool = true) {
        reach = value
        self.grantable = grantable
    }

    /// **The Private row** (13n-b U2 — R-13nb-4): `setBookPrivate` through
    /// the runner; the receipt in the app's voice, or the op's own refusal.
    /// Allowed on a finished, sealed or archived book (PROVISIONAL
    /// P-13nb-U2-1 — the mark protects rather than authors).
    func setPrivate(_ on: Bool, name: String) async {
        // VX-1007 (contract 6): THE daily Journal's row is locked — the DOOR
        // is closed here (the toggle is disabled too); `setBookPrivate` itself
        // keeps its store behaviour for every other caller.
        guard !isDailyJournal else { return }
        let id = readingID
        do {
            let wrote = try await session.runner.run { try $0.setBookPrivate(id, on) }
            isPrivate = on
            notePrivateRowShown()
            if wrote {
                session.status.receipt(on ? PrivateMarkCopy.markedBook(name) : PrivateMarkCopy.clearedBook(name))
            }
        } catch {
            session.status.refuse(OpsRefusalCopy.message(for: error))
        }
    }

    /// The "Edit…" door's editor — the rule editor for THIS reading. The
    /// sheet HANDS it to its host and closes (W-1, the U3 walk): the editor's
    /// "also tag the N current members" offer is a toast on the window, and
    /// a settings sheet left open over it blocked its button (window-modal)
    /// until the toast's clock ran out — so the editor must never open while
    /// this sheet is up.
    func makeRuleEditor() -> RuleEditorModel {
        RuleEditorModel(session: session, readingID: readingID)
    }

    /// **The journal trait's toggle** (13i-d U3 — the sitting record §10:
    /// *"Entries: date-stamped, named by their day, sorted by date — on/off"*).
    /// Through `setJournalTrait`; its refusals SPEAK, named for the book —
    /// the daily Journal's trait is constitutive (`dailyJournalTraitIs
    /// Constitutive`), a finished book's is frozen (`lockedReading`).
    ///
    /// **ON also sorts the book by entry date, newest first** — unless it
    /// already sorts by date (PROVISIONAL P-13id-U3-2): the sentence she
    /// switches on says "sorted by date", and the trait's op writes only the
    /// profile, so without this the row would turn on a sentence that is
    /// false of her book. Newest first is the Create Journal Book door's own
    /// order. OFF leaves the order hers ("flipping it off never rewrites
    /// existing entries" — and never her order either).
    func setJournalTrait(_ on: Bool, reading: Reading) async {
        let id = readingID
        let sortsByDate = reading.sortField == .entryDate
        do {
            try await session.runner.run { ops in
                try ops.setJournalTrait(id, on: on)
                if on, !sortsByDate {
                    try ops.setReadingSort(id, field: .entryDate, direction: .desc)
                }
            }
        } catch {
            session.status.refuse(BookStateCopy.refusal(
                for: error, name: reading.name, sealed: reading.sealedAt != nil))
        }
    }

    /// A gathering's hide-owned toggle (`setReadingHideOwned`; gatherings
    /// only — a book never renders the row).
    func setHideOwned(_ choice: HideOwnedChoice) async {
        let id = readingID
        do {
            try await session.runner.run { ops in try ops.setReadingHideOwned(id, choice.stored) }
        } catch {
            session.status.refuse(OpsRefusalCopy.message(for: error))
        }
    }
}

// MARK: - The face

struct BookSettingsSheet: View {
    /// The REGISTRY acts this sheet renders as `.surface` doors (P-1's walk):
    /// the six state doors (which of each pair — `BookStateDoorSet`) and the
    /// rule editor's door ("Edit…" in the Collecting section).
    static let surfaceCapabilities: [CapabilityID] = BookStateDoorSet.all + [.editRule]
        // VX-1037 (L-8): the Lanes section's doors.
        + [.editLaneRule, .removeLane, .addLane, .addLanesForTagFamily]
        // 13i-e U2: the State section's Archived row (Archive / Unarchive —
        // `BookArchiveDoorSet`; the sheet draws no Delete).
        + [.archiveBook, .unarchiveBook]
        // 13i-d U3: the journal trait's on/off (§10).
        + [.setJournalTrait]
        // 13i-d U4 (F-U3-5, the adjudication after U3): a GATHERING's
        // hide-owned chips — 13i-c U3's row, undeclared until now.
        + [.setReadingHideOwned]
        // 13n-b U2 (R-13nb-4): the State section's Private row (books only).
        + [.markBookPrivate]
        // 13n-c U3 (R-13n-4's grant face; VX-156 item 2): the grant row's
        // Share… — THE grant sheet pre-filled on this book, over this sheet.
        + [.mcpShareBook]
        // VX-829 (her 2026-11-04 ask: "the Book Settings sheet has no Move to
        // Wing door — add it (beside the State doors)"): the State section's
        // wing row — the Bookcase row's act, a second door on one declaration.
        + [.moveBookToWing]

    /// The REGISTRY acts this sheet renders as `.contextMenu` doors: a Lanes
    /// row's right-click, Move Up / Move Down — the row drag's twins and a
    /// second renderer of the lane heading menu's acts (VX-1274).
    static let contextMenuCapabilities: [CapabilityID] = [.moveLaneUp, .moveLaneDown]
    /// The Lanes list's name in the DEBUG reorder oracle (`ReorderLineProbe`).
    static let lanesProbe = "gathering-settings-lanes"

    let structure: BookStructureModel
    /// The Edit… handoff (W-1): the host presents the editor AFTER this
    /// sheet dismisses. The default does nothing (a pin's mount).
    var onEditRule: (RuleEditorModel) -> Void = { _ in }
    @State private var model: BookSettingsModel
    @State private var nameField = ""
    @State private var wordTargetField = ""
    @State private var maxPostsField = ""
    @State private var parseError: String?
    @State private var seeded = false
    /// 13n-c U3: the grant sheet THIS sheet presents (a sheet over a sheet —
    /// T-U3-7: the window's own grant sheet cannot present while this is up).
    @State private var grantOpening: MCPGrantOpening?
    /// 13n-c U3: the window's road (nil in harness mounts — no grant row).
    @Environment(\.mcpShareRoad) private var mcpShareRoad
    /// VX-829: the window's one wings brain (the composition root's, carried
    /// in the environment like the note ▾ menus' — nil in a harness mount
    /// that hands none: then no wing row draws, P-2).
    @Environment(WingsModel.self) private var wings: WingsModel?
    /// VX-829: the book move's counting confirm (its item IS the act's
    /// preview — the Bookcase row's shape).
    @State private var bookMoveAsk: WingsModel.BookMoveAsk?
    @Environment(\.dismiss) private var dismiss
    @Environment(ThemeStore.self) private var themeStore: ThemeStore?
    @Environment(\.colorScheme) private var scheme

    /// `model` is injectable so a pin can hand in one it already LOADED
    /// (hosted `.task` callbacks don't fire under the test host — the
    /// `RuleEditorModel` precedent); the app passes nothing.
    init(
        structure: BookStructureModel, model: BookSettingsModel? = nil,
        onEditRule: @escaping (RuleEditorModel) -> Void = { _ in }
    ) {
        self.structure = structure
        self.onEditRule = onEditRule
        _model = State(initialValue: model ?? BookSettingsModel(
            session: structure.session, readingID: structure.readingID))
    }

    private var tokens: VoiceTokens {
        themeStore?.tokens(for: scheme) ?? .fallback(for: scheme)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(CollectingCopy.title(isBook: structure.reading?.kind != .gathering))
                .font(tokens.heading)
                .foregroundStyle(tokens.ink)
                .lineLimit(1)
            let fields = structure.reading.map(BookSettingsFace.fields(for:))
                ?? BookSettingsFace.Field.allCases
            // 13i-d U3 (the 13i-c walk's polish note): the three fields take
            // the voice — `VoicedField`, the chrome vocabulary's own.
            VStack(alignment: .leading, spacing: 8) {
                ForEach(fields, id: \.self) { field in
                    switch field {
                    case .name:
                        VoicedField(tokens: tokens, label: field.rawValue, text: $nameField)
                    case .wordTarget:
                        VoicedField(
                            tokens: tokens, label: field.rawValue, text: $wordTargetField,
                            prompt: CollectingCopy.blankIsNone)
                    case .noteCap:
                        VoicedField(
                            tokens: tokens, label: field.rawValue, text: $maxPostsField,
                            prompt: CollectingCopy.blankIsNone)
                    }
                }
            }
            if let reading = structure.reading {
                collecting(reading)
                // VX-1037 (L-8): a gathering's LANES, under Collecting.
                if reading.kind == .gathering { lanesSection(reading) }
                state(reading)
            }
            if let parseError {
                Text(parseError).font(tokens.small).alarmVoice()
            }
            HStack {
                Spacer()
                Button(tokens.chromeLabel("Close")) {
                    if save() { dismiss() }
                }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .primary))
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(16)
        .frame(minWidth: 420, alignment: .leading)
        .background(tokens.surface)
        // 13i-d U3: seeded ONCE, from the book itself — on appear when the
        // book is already in hand (the book view's road, the Bookcase's
        // pre-loaded target), else the moment it arrives.
        .onAppear { seedFields() }
        .onChange(of: structure.reading?.id) { _, _ in seedFields() }
        // The sentences' one-shot read, re-keyed on everything they say.
        .task(id: factsKey) {
            if let reading = structure.reading { await model.load(for: reading) }
        }
        .bookStateConfirms(model.stateDoors)
        // VX-829: the wing row's counting confirm — the Bookcase row's own
        // (`wingBookMoveConfirm` — the one presentation of the book move).
        .wingBookMoveConfirm($bookMoveAsk, wings: wings)
        // 13n-c U3: who reaches the book, held while the sheet is up; and the
        // grant sheet it opens, presented over it.
        .task { await model.watchReach() }
        .sheet(item: $grantOpening) { opening in
            if let road = mcpShareRoad {
                road.sheet(opening) { grantOpening = nil }
            }
        }
        #if DEBUG
        .onAppear { record() }
        .onChange(of: drawnKey) { _, _ in record() }
        #endif
    }

    private var factsKey: String {
        guard let reading = structure.reading else { return "" }
        // VX-1007: and the profile — the daily marker moving re-reads the
        // Private row's lock.
        return [reading.querySpec ?? "", reading.autoTagIds ?? "",
                "\(String(describing: reading.hideOwned))", reading.profile ?? "",
                // VX-1037: the lanes' tag paths re-read with the lanes.
                reading.lanes ?? ""].joined(separator: "|")
    }

    // MARK: Sections

    private func sectionLabel(_ words: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(tokens.chromeLabel(words))
                .font(tokens.small)
                .foregroundStyle(tokens.faint)
                .lineLimit(1)
            Rectangle().fill(tokens.line).frame(height: 1)
        }
        .padding(.top, 8)
    }

    private func sentence(_ sentence: CollectingSentence) -> some View {
        let line = sentence.line
        return HStack(alignment: .firstTextBaseline, spacing: 6) {
            if !line.label.isEmpty {
                Text(tokens.chromeLabel(line.label))
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(1)
                    .fixedSize()
            }
            // Her vocabulary (tag paths) — never `chromeLabel`'d, each tag's
            // name in its chosen colour (VX-1134); the app's own words are
            // voiced.
            Group {
                if line.appWords {
                    Text(tokens.chromeLabel(line.value)).foregroundStyle(tokens.ink)
                } else {
                    TagWordsText(runs: sentence.runs, fallback: tokens.ink)
                }
            }
            .font(tokens.small)
            .lineLimit(3)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func collecting(_ reading: Reading) -> some View {
        sectionLabel(CollectingCopy.section)
        // 13i-e U2 — THE VISIBLE PAUSE (R-13ie-4: "every method of auto
        // ingestion should pause, which should be clear to users"). Said
        // first, above the rule it pauses; the explicit add doors are
        // untouched (her amendment). nil where nothing auto-ingests.
        if let paused = BookArchiveCopy.pausedSentence(for: reading) {
            ChromeNotice(tokens: tokens, text: paused, ink: tokens.ink, lines: 3)
        }
        // R-1186-4: a book a deleted tag has left unable to match keeps its
        // notes and says it stopped; Edit… below is its way on.
        if let stopped = model.stoppedSentence(reading) {
            ChromeNotice(tokens: tokens, text: stopped, ink: tokens.ink, lines: 3)
        }
        ForEach(Array(CollectingCopy.collecting(
            for: reading, paths: model.paths, names: model.names, roots: model.tagRoots).enumerated()),
                id: \.offset) { _, line in
            sentence(line)
        }
        if reading.kind == .gathering {
            // The label on its own line and the three chips under it (W-2,
            // the U3 walk: on one line at the sheet's width the chips
            // truncated to "as the a…" / "show th…").
            VStack(alignment: .leading, spacing: 4) {
                Text(tokens.chromeLabel(CollectingCopy.hideOwnedLabel))
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(1)
                    .fixedSize()
                HStack(spacing: 6) {
                    ForEach(HideOwnedChoice.allCases, id: \.self) { choice in
                        VoicedChip(
                            tokens: tokens,
                            text: CollectingCopy.hideOwnedWord(
                                choice, defaultHides: model.hideOwnedDefault),
                            on: HideOwnedChoice(stored: reading.hideOwned) == choice,
                            action: { Task { await model.setHideOwned(choice) } }, lines: 1)
                            .lineLimit(1)  // 19g: a one-line chip (P-8)
                            .fixedSize()
                    }
                }
                .padding(.leading, 12)
                // 13i-d U4 (F-U3-5): the chips are a declared act now.
                .help(CapabilityRegistry.capability(.setReadingHideOwned).verb)
            }
        }
        Button(tokens.chromeLabel(CollectingCopy.editDoor)) {
            // W-1: hand the editor to the host and close — the editor opens
            // over the book once this sheet is gone.
            onEditRule(model.makeRuleEditor())
            dismiss()
        }
            .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .primary))
            .help(CapabilityRegistry.capability(.editRule).verb)
        // 13i-d U3 — THE JOURNAL TRAIT joins the pane (§10): BOOKS only — a
        // gathering mints no entries, so the row could never act there (P-2).
        if reading.kind == .book {
            journalTraitRow(reading)
        }
    }

    /// **VX-1037 (L-8; mockup-1 frame 5a) — the Lanes section**: the ordered
    /// list, each row "‹name› — ‹the rule as a sentence›" (the Collecting
    /// sentences' voice), a grip, Edit… (the rule editor on the lane's rule —
    /// handed to the host as Collecting's Edit… is, W-1) and Remove (which
    /// never untags); "+ add lane" (a tag — the quick path — or "a rule…") and
    /// the one quick start, "a lane for each tag under ‹family›". Every write
    /// is the whole set through `setGatheringLanes`, computed from THIS row's
    /// stored value.
    ///
    /// **The rows reorder by the app's drag mechanic** (VX-1274, R-1233-18 —
    /// `ReorderLineList`): a lit line in the gap where the lane will land,
    /// only where the order would change, the lane's name as the drag's chip;
    /// each row's right-click carries Move Up / Move Down, the drag's twins.
    @ViewBuilder
    private func lanesSection(_ reading: Reading) -> some View {
        let lanes = GatheringLanes.decode(reading.lanes)
        sectionLabel(BookLanesCopy.section)
        if lanes.isEmpty {
            Text(tokens.chromeLabel(BookLanesCopy.none))
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(2)
        } else {
            // No list (and so no end zone's room) while there is no lane.
            ReorderLineList(
                tokens: tokens, count: lanes.count,
                chipTitle: { index in
                    lanes.indices.contains(index) ? laneName(lanes[index], at: index) : ""
                },
                move: { from, before in
                    // The set as stored when the drop lands — the rows drawn.
                    let stored = GatheringLanes.decode(structure.reading?.lanes)
                    Task { await structure.writeLanes(GatheringLaneEdits.moved(stored, from: from, before: before)) }
                },
                probe: Self.lanesProbe
            ) { index in
                if lanes.indices.contains(index) {
                    laneRow(lanes, index, reading: reading)
                }
            } menu: { index in
                laneRowMenu(lanes, index)
            }
        }
        HStack(spacing: 8) {
            // Gate fix (P-8): the chrome vocabulary's menu, as the wing row's
            // Move to Wing ▾ below — its own "▾", line policy and size.
            VoicedMenu(tokens: tokens, label: BookLanesCopy.addDoor) {
                // O-F4: a tag that already has its lane is not offered.
                // VX-1335: a lane naming a copy a sync fold retired files by
                // its survivor, so the survivor is not offered again.
                ForEach(GatheringLaneEdits.addableTags(model.wingTags, lanes: lanes, survivors: model.tagRoots),
                        id: \.id) { tag in
                    Button("#\(tag.path)") {
                        Task {
                            await structure.writeLanes(GatheringLaneEdits.appendingTagLane(
                                lanes, tagID: tag.id, survivors: model.tagRoots))
                        }
                    }
                }
                Divider()
                Button(BookLanesCopy.aRuleRow) {
                    onEditRule(RuleEditorModel(session: structure.session, readingID: reading.id, lane: .add))
                    dismiss()
                }
            }
            .help(CapabilityRegistry.capability(.addLane).verb)
            // O-F4: a family whose every child has its lane is not offered.
            let families = GatheringLaneEdits.addableFamilies(model.wingTags, lanes: lanes, survivors: model.tagRoots)
            if !families.isEmpty {
                VoicedMenu(tokens: tokens, label: BookLanesCopy.familyDoor) {
                    ForEach(families, id: \.family.id) { family, children in
                        Button("#\(family.path)") {
                            guard let new = GatheringLaneEdits.appendingFamily(
                                lanes, childTagIDs: children, survivors: model.tagRoots) else { return }
                            Task {
                                await structure.writeLanes(new, receipt: BookLanesCopy.addedFamily(
                                    count: new.count - lanes.count, family: family.path))
                            }
                        }
                    }
                }
                .help(CapabilityRegistry.capability(.addLanesForTagFamily).verb)
            }
        }
    }

    /// A lane's name as its row says it: the held heading
    /// (`BookSettingsModel.heading` — her name, else the one tag it files by,
    /// a copy a sync fold retired by its survivor, a deleted tag by the name
    /// it had with the mark); until that read holds the lane,
    /// `GatheringLanes.displayName` over the wing's tags, a retired copy named
    /// by its survivor (`BookSettingsModel.shown`).
    private func laneName(_ lane: GatheringLanes.Lane, at index: Int) -> String {
        if let heading = model.heading(lane, at: index) { return heading.name }
        return GatheringLanes.displayName(model.shown(lane), at: index) { id in
            model.wingTags.first { $0.id == id }?.name
        }
    }

    /// **One lane's row in words** — "‹name› — ‹the rule as a sentence›",
    /// each tag named in its chosen colour (VX-1134), a retired copy as its
    /// survivor: what the row draws and the DEBUG oracle records.
    private func laneRowRuns(_ lane: GatheringLanes.Lane, at index: Int) -> [TagWordsRun] {
        let shown = model.shown(lane)
        return BookLanesCopy.rowRuns(
            name: laneName(lane, at: index), nameTag: BookLanes.oneTagID(shown).map(TagRef.id),
            rule: CollectingCopy.ruleRuns(lane.rule, paths: model.paths, names: model.names, roots: model.tagRoots))
    }

    /// A deleted tag's leftover lane: why, in words (VX-1327); nil for any
    /// other lane. Its row's Remove is the way out.
    private func laneLeftover(_ lane: GatheringLanes.Lane, at index: Int) -> String? {
        guard let heading = model.heading(lane, at: index), heading.isLeftover else { return nil }
        return TagNameWords.laneNeverMatches(heading.deletedTags)
    }

    /// One lane's row: the grip, "‹name› — ‹the rule as a sentence›", Edit…
    /// and Remove — and, under it, why a deleted tag's leftover lane is empty
    /// (VX-1327).
    @ViewBuilder
    private func laneRow(
        _ lanes: [GatheringLanes.Lane], _ index: Int, reading: Reading
    ) -> some View {
        if let why = laneLeftover(lanes[index], at: index) {
            VStack(alignment: .leading, spacing: 2) {
                laneRowLine(lanes, index, reading: reading)
                ChromeNotice(tokens: tokens, text: why, ink: tokens.muted, lines: 3)
                    .padding(.leading, 18)
            }
        } else {
            laneRowLine(lanes, index, reading: reading)
        }
    }

    /// The row's one line: the grip, its words, Edit… and Remove.
    private func laneRowLine(
        _ lanes: [GatheringLanes.Lane], _ index: Int, reading: Reading
    ) -> some View {
        let name = laneName(lanes[index], at: index)
        return HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text("\u{283F}")
                .font(tokens.small)
                .foregroundStyle(tokens.faint)
                .help(BookLanesCopy.dragHelp)
            // Her words (a lane's name, tag paths) — never `chromeLabel`'d;
            // each tag named in its chosen colour (VX-1134).
            TagWordsText(runs: laneRowRuns(lanes[index], at: index), fallback: tokens.ink)
                .font(tokens.small)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button(tokens.chromeLabel(BookLanesCopy.editDoor)) {
                onEditRule(RuleEditorModel(
                    session: structure.session, readingID: reading.id, lane: .edit(index)))
                dismiss()
            }
            .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
            .lineLimit(1)
            .fixedSize()
            .help(CapabilityRegistry.capability(.editLaneRule).verb)
            Button(tokens.chromeLabel(BookLanesCopy.removeDoor)) {
                Task {
                    await structure.writeLanes(
                        GatheringLaneEdits.removed(lanes, at: index),
                        receipt: BookLanesCopy.removedLane(name))
                }
            }
            .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
            .lineLimit(1)
            .fixedSize()
            .help(CapabilityRegistry.capability(.removeLane).verb)
        }
    }

    /// A lane row's right-click — the drag's twins, Move Up / Move Down (the
    /// lane heading menu's acts, `contextMenuCapabilities`), each drawn only
    /// where the lane can move (P-2).
    @ViewBuilder
    private func laneRowMenu(_ lanes: [GatheringLanes.Lane], _ index: Int) -> some View {
        if let up = GatheringLaneEdits.moved(lanes, at: index, up: true) {
            Button(CapabilityRegistry.capability(.moveLaneUp).verb) {
                Task { await structure.writeLanes(up) }
            }
        }
        if let down = GatheringLaneEdits.moved(lanes, at: index, up: false) {
            Button(CapabilityRegistry.capability(.moveLaneDown).verb) {
                Task { await structure.writeLanes(down) }
            }
        }
    }

    /// §10's sentence, verbatim in shape — "Entries: date-stamped, named by
    /// their day, sorted by date — on/off" — the label muted, the app's words
    /// voiced, and the on/off pair as the sheet's own chips (the hide-owned
    /// row's idiom). A chip acts only when it CHANGES the trait; the daily
    /// Journal's "off" acts and speaks the op's refusal (P-2: fire-and-do).
    private func journalTraitRow(_ reading: Reading) -> some View {
        let on = Queries.hasJournalTrait(reading.profile)
        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(tokens.chromeLabel(CollectingCopy.journalTraitLabel))
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(1)
                    .fixedSize()
                Text(tokens.chromeLabel(CollectingCopy.journalTraitValue))
                    .font(tokens.small)
                    .foregroundStyle(tokens.ink)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 6) {
                ForEach([true, false], id: \.self) { value in
                    VoicedChip(
                        tokens: tokens,
                        text: CollectingCopy.journalTraitState(value),
                        on: on == value,
                        action: {
                            guard value != on else { return }
                            Task { await model.setJournalTrait(value, reading: reading) }
                        },
                        lines: 1)
                        .lineLimit(1)  // 19g: a one-line chip (P-8)
                        .fixedSize()
                }
            }
            .padding(.leading, 12)
        }
        .padding(.top, 4)
        .help(CollectingCopy.journalTraitHelp)
    }

    @ViewBuilder
    private func state(_ reading: Reading) -> some View {
        let acts = BookStateDoorSet.rendered(for: BookStateFacts(reading))
        let showsFinished = BookSettingsFace.showsFinished(for: reading)
        let archive = BookSettingsFace.archiveDoor(for: reading)
        // 13i-d U3 (row 107): a section with nothing in it draws no label.
        // 13i-e U2: every reading has the Archived row now (R-13ie-3 —
        // gatherings archive too), so the section always draws.
        if showsFinished || !acts.isEmpty || archive != nil {
            sectionLabel(CollectingCopy.stateSection)
        }
        // FINISHED — one control for the finish pair. While SEALED it stays
        // on and DISABLED with the sealed words: Reopen refuses a sealed
        // book (`readingSealed`), so no Reopen door renders (P-2).
        if showsFinished {
            Toggle(tokens.chromeLabel(CollectingCopy.finishedToggle), isOn: Binding(
                get: { reading.locked },
                set: { finished in
                    let act: CapabilityID = finished ? .finishBook : .reopenBook
                    guard acts.contains(act) else { return }
                    Task { await model.stateDoors.open(act, readingID: reading.id) }
                }))
                .font(tokens.small)
                .disabled(!acts.contains(.finishBook) && !acts.contains(.reopenBook))
            ChromeNotice(
                tokens: tokens,
                text: reading.sealedAt != nil
                    ? CollectingCopy.finishedWhileSealed : CollectingCopy.finishedCaption,
                lines: 3)
        }
        if let seal = acts.first(where: { $0 == .sealBook || $0 == .unsealBook }) {
            stateRow(
                caption: seal == .unsealBook
                    ? CollectingCopy.sealedCaption : CollectingCopy.sealOpenCaption,
                act: seal, readingID: reading.id)
        }
        if let own = acts.first(where: { $0 == .ownBook || $0 == .unownBook }) {
            stateRow(
                caption: own == .unownBook ? CollectingCopy.ownedCaption : CollectingCopy.ownCaption,
                act: own, readingID: reading.id)
        }
        // 13n-b U2 — PRIVATE (R-13nb-4): BOOKS only — a gathering refuses
        // the mark (`wrongReadingKind`), so it never renders (P-2). VX-641: and
        // only once the library has had an MCP client, or while the book is
        // marked (`model.showsPrivateRow` — the pane's one fact).
        // VX-1007: THE daily Journal's row reads ticked and LOCKED, its line
        // saying why (`BookSettingsFace.privateRow`); the setter refuses there.
        if reading.kind == .book, model.showsPrivateRow {
            let row = BookSettingsFace.privateRow(isPrivate: model.isPrivate, isDailyJournal: model.isDailyJournal)
            Toggle(tokens.chromeLabel(CapabilityRegistry.capability(.markBookPrivate).verb), isOn: Binding(
                get: { row.ticked },
                set: { on in
                    guard !row.locked else { return }
                    Task { await model.setPrivate(on, name: reading.name) }
                }))
                .font(tokens.small)
                .disabled(row.locked)
            ChromeNotice(tokens: tokens, text: row.caption, lines: 3)
        }
        // 13n-c U3 — THE GRANT ROW (R-13n-4 named Book Settings a grant face;
        // VX-156 item 2, mockup §2): who reaches this book now, and Share… —
        // THE grant sheet pre-filled. Drawn only where a grant can land (P-2):
        // not THE daily Journal and not Private (the fence — the op refuses;
        // the Private row above says why), and only while an approved client
        // exists (VX-272). VX-189: on a GATHERING too (book parity — its own
        // grant place since VX-549; the sheet opens on the gathering). Settings-
        // class words, no "AI" — the client's own name says who.
        if BookSettingsFace.showsGrantRow(
            for: reading, grantable: model.grantable, canShare: mcpShareRoad?.canShare ?? false) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(tokens.chromeLabel(BookSettingsFace.grantRowCaption(model.reach, kind: reading.kind)))
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Button(tokens.chromeLabel(CapabilityRegistry.capability(.mcpShareBook).verb)) {
                    grantOpening = BookSettingsFace.grantOpening(for: reading)
                }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .secondary))
            }
        }
        // 13i-e U2 — ARCHIVED (the table's Archive / Unarchive; an owned
        // book's Archive asks — "Archive…").
        if let archive {
            stateRow(
                caption: CollectingCopy.archiveCaption(for: reading), act: archive,
                readingID: reading.id,
                label: archive == .archiveBook
                    ? BookStateCopy.archiveDoorLabel(asks: BookStateCopy.archiveAsks(reading)) : nil)
        }
        // VX-829 — THE WING ROW (her ask: "the Book Settings sheet has no Move
        // to Wing door — add it (beside the State doors; it's book
        // configuration like the rest)"). The Bookcase row's act and drawing
        // rule (`WingBookMoveDoor.drawn` — while another wing exists, books AND
        // gatherings, the daily Journal too since VX-435), from the book's OWN
        // wing; a pick opens the act's counting confirm (or the door speaks a
        // frozen stay-behind's refusal) — the one `bookMoveAsk` road.
        if let wings {
            let destinations = Self.wingDestinations(for: reading, wings: wings)
            if !destinations.isEmpty {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(tokens.chromeLabel(CollectingCopy.wingCaption(
                        wings.name(of: reading.wingId), isGathering: reading.kind == .gathering)))
                        .font(tokens.small)
                        .foregroundStyle(tokens.muted)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    VoicedMenu(
                        tokens: tokens, label: CapabilityRegistry.capability(.moveBookToWing).verb
                    ) {
                        ForEach(destinations) { row in
                            Button(row.name) {
                                Task { bookMoveAsk = await wings.bookMoveAsk(reading: reading, to: row.id) }
                            }
                        }
                    }
                }
            }
        }
    }

    /// VX-829: the wings the row offers — every OTHER wing than the book's
    /// own, in her order (`WingOrder` — Home first until she places it), and
    /// none at all while the door cannot act (`WingBookMoveDoor.drawn`, the
    /// Bookcase row's one rule — P-2).
    static func wingDestinations(for reading: Reading, wings: WingsModel) -> [WingsModel.Row] {
        let others = wings.destinations(from: reading.wingId)
        return WingBookMoveDoor.drawn(reading: reading, destinations: others.count) ? others : []
    }

    private func stateRow(
        caption: String, act: CapabilityID, readingID: String, label: String? = nil
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(tokens.chromeLabel(caption))
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button(tokens.chromeLabel(label ?? CapabilityRegistry.capability(act).verb)) {
                Task { await model.stateDoors.open(act, readingID: readingID) }
            }
            .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .secondary))
        }
    }

    // MARK: Saving the three fields (as shipped)

    private func seedFields() {
        guard !seeded, let reading = structure.reading else { return }
        seeded = true
        nameField = reading.name
        wordTargetField = reading.wordTarget.map(String.init) ?? ""
        maxPostsField = reading.maxPosts.map(String.init) ?? ""
    }

    /// Round 2, MINOR: unparseable input REFUSES and keeps (ExtentInput —
    /// the one parse rule shared with the shelf's sheet).
    private func save() -> Bool {
        // 13i-d U3: a sheet whose book never arrived (or left) writes nothing
        // — its fields were never seeded, so they say nothing about the book.
        guard structure.reading != nil else { return true }
        guard let target = ExtentInput.parse(wordTargetField),
              let cap = ExtentInput.parse(maxPostsField)
        else {
            parseError = "Extents are plain positive numbers (e.g. 10000) — nothing was changed."
            return false
        }
        let name = nameField.trimmingCharacters(in: .whitespaces)
        Task {
            if !name.isEmpty, name != structure.reading?.name {
                await structure.rename(to: name)
            }
            if target.intValue != structure.reading?.wordTarget {
                await structure.setWordTarget(target.intValue)
            }
            if cap.intValue != structure.reading?.maxPosts {
                await structure.setMaxPosts(cap.intValue)
            }
        }
        return true
    }

    #if DEBUG
    private var drawnKey: String {
        guard let reading = structure.reading else { return "" }
        return factsKey + "|\(reading.locked)|\(String(describing: reading.sealedAt))"
            + "|\(reading.owned)|\(model.paths.count)|\(model.hideOwnedDefault)"
            // VX-1327: the names, the rule's standing and the lanes' headings.
            + "|\(model.names.count)|\(model.standing.canNeverMatch)|\(model.laneHeadings.map(\.name))"
            + "|\(reading.profile ?? "")|\(String(describing: reading.wordTarget))"
            + "|\(String(describing: reading.maxPosts))"
            + "|\(String(describing: reading.archivedAt))"
            // VX-829: the wing row reads the wings and the book's own wing.
            + "|\(reading.wingId)|\(wings?.rows.map(\.id).joined(separator: ",") ?? "-")"
            // The Lanes rows name their tags from the wing's.
            + "|\(model.wingTags.count)"
    }

    private func record() {
        guard let reading = structure.reading else { return }
        BookSettingsProbe.drawn[reading.id] = .init(
            title: CollectingCopy.title(isBook: reading.kind == .book),
            collecting: CollectingCopy.sentences(for: reading, paths: model.paths, names: model.names),
            hideOwned: reading.kind == .gathering
                ? HideOwnedChoice.allCases.map {
                    CollectingCopy.hideOwnedWord($0, defaultHides: model.hideOwnedDefault)
                } : [],
            stateDoors: BookStateDoorSet.rendered(for: BookStateFacts(reading)),
            finishedDisabled: reading.sealedAt != nil,
            journalTrait: reading.kind == .book ? Queries.hasJournalTrait(reading.profile) : nil,
            fields: BookSettingsFace.fields(for: reading).map(\.rawValue),
            finishedShown: BookSettingsFace.showsFinished(for: reading),
            archiveDoor: BookSettingsFace.archiveDoor(for: reading),
            archiveCaption: CollectingCopy.archiveCaption(for: reading),
            paused: BookArchiveCopy.pausedSentence(for: reading),
            wingDestinations: wings.map { Self.wingDestinations(for: reading, wings: $0).map(\.name) },
            lanes: reading.kind == .gathering
                ? GatheringLanes.decode(reading.lanes).enumerated().map { laneRowRuns($1, at: $0) } : [],
            stopped: model.stoppedSentence(reading),
            laneLeftovers: reading.kind == .gathering
                ? GatheringLanes.decode(reading.lanes).enumerated().map { laneLeftover($1, at: $0) } : [])
    }
    #endif
}

// MARK: - The Bookcase's road into the sheet (13i-d U3)

/// **The sheet, opened from OUTSIDE the book** — the Bookcase row's "Book
/// Settings…" (the sitting record §4's second road). The book view hands the
/// sheet its own live `BookStructureModel`; a host that has none makes one
/// here, LOADED before the sheet presents (the `BindOffer.load` rule: the
/// item arrives with its facts, so the sheet's fields never seed from an
/// empty book — an empty Word target saved back would CLEAR the stored one)
/// and observed for the sheet's life by `BookSettingsHost`.
@MainActor
struct BookSettingsTarget: Identifiable {
    let readingID: String
    let structure: BookStructureModel
    var id: String { readingID }

    /// nil when the book is gone (deleted elsewhere between the click and
    /// the read) — the caller speaks the refusal.
    static func load(session: AppSession, readingID: String) async -> BookSettingsTarget? {
        let structure = BookStructureModel(session: session, readingID: readingID)
        guard let snapshot = try? await session.database.read({ db in
            BookStructureModel.Snapshot(
                reading: try Queries.reading(db, id: readingID),
                sections: try Queries.readingSections(db, readingID: readingID),
                deletedSections: try Queries.deletedReadingSections(db, readingID: readingID),
                assignments: try Queries.sectionAssignments(db, readingID: readingID))
        }), snapshot.reading != nil else { return nil }
        structure.adopt(snapshot)
        return BookSettingsTarget(readingID: readingID, structure: structure)
    }
}

/// The sheet over a target's structure, observed while it is up (the book
/// view's own structure is observed by the book view; this one by its host).
struct BookSettingsHost: View {
    let target: BookSettingsTarget
    var onEditRule: (RuleEditorModel) -> Void = { _ in }

    var body: some View {
        BookSettingsSheet(structure: target.structure, onEditRule: onEditRule)
            .task { await target.structure.start() }
    }
}

#if DEBUG
/// **WHAT THE MOUNTED SETTINGS SHEET DREW, AS A TEST ORACLE** (the
/// `RuleEditorProbe` pattern — a hosted SwiftUI tree exposes no
/// accessibility children in this test host). DEBUG only.
@MainActor
enum BookSettingsProbe {
    struct Drawn: Equatable {
        var title: String
        var collecting: [CollectingLine]
        var hideOwned: [String]
        var stateDoors: [CapabilityID]
        var finishedDisabled: Bool
        /// 13i-d U3: the journal-trait row's state — nil when no row is drawn
        /// (a gathering).
        var journalTrait: Bool? = nil
        /// 13i-d U3 (row 107): which of the three fields are drawn, and
        /// whether the Finished control is.
        var fields: [String] = []
        var finishedShown = true
        /// 13i-e U2: the Archived row's door and caption, and the Collecting
        /// pane's pause sentence (nil when not drawn).
        var archiveDoor: CapabilityID? = nil
        var archiveCaption: String? = nil
        var paused: String? = nil
        /// VX-829: the wing row's offered wings (empty: no row drawn — one
        /// library, P-2); nil when the mount carried no wings brain.
        var wingDestinations: [String]? = nil
        /// A gathering's Lanes rows, in order, each as its words and the tag
        /// each word names (`laneRowRuns`); empty for a book.
        var lanes: [[TagWordsRun]] = []
        /// VX-1327: the stopped book's sentence, and each lane row's "can never
        /// hold a note" sentence (nil where none is drawn), lane order.
        var stopped: String? = nil
        var laneLeftovers: [String?] = []
    }

    static var drawn: [String: Drawn] = [:]
}
#endif
