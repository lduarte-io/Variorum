//
//  OwnershipBadge.swift
//  Variorum (Mac)
//
//  13i-c U4 — THE BADGE FAMILY (the sitting record §6: "the badge family —
//  direction ruled; toggleable as a set; silence the common case: in a book
//  view, the ruled shared-membership badge; in gatherings/listings/search, an
//  owned-by badge (click-through via the panel bridge). Ordinary free notes:
//  nothing, ever."). The 13i-c plan §3's badge facts; P-13ic-10's one switch
//  (`ownership_badges`, synced, default on).
//
//  The DIRECTION is the rule (the brief's item 6): the badge marks SHARED
//  membership INSIDE a book (this note also lives in other books — hover
//  names them: editing it here edits it there, §2's law made visible); the
//  OWNED-BY badge marks it OUTSIDE (a gathering, the Pool, a tag listing, the
//  Library — "owned by “X”", and a click opens that book at the note: the
//  ascent, `MembershipChip.ascend`).
//
//  Four pieces (P-9): the WORDS (`OwnershipBadgeCopy`), the RULE
//  (`OwnershipBadgeFace` — which badge, if any, a row wears: pure), the FACTS
//  (`OwnershipFactsModel` — ONE page-driven observation per listing over
//  `Queries.ownershipFacts`, ∝ the page, P1), the FACE (`OwnershipBadgeView`).
//  Shared home: five features render it.
//
//  VX-1075 (her report, 2026-11-24 — "what is this little two boxes symbol? i
//  can't click on it … looks like the snippets symbol" · "it isn't saying that
//  on hover … ticket it being given its own symbol and making a click list the
//  other books"): the SHARED mark wears its own symbol (`sharedSymbol`,
//  PROVISIONAL A-1082-1) and is a DOOR of its own (`SharedMarkDoor`): a click
//  opens a small list of the OTHER books holding the note, each row opening
//  that book at the note (the owned-by badge's ascent); the sentence is the
//  door's OWN hover. The trace (the run record, `notes/plans/fixes/
//  vx-1082-nov-24-fixes.md` BATCH B): the old mark was a plain glyph inside
//  an interaction shell on every host — the folded Outline card (a Button),
//  the Index row (a tap shell), the unfolded Outline header (a drag shell with
//  no help) — and a hover is answered by the innermost interactive view under
//  the pointer, so its own sentence never showed (on the header, nothing did).
//

import GRDB // AsyncValueObservation iteration
import SwiftUI
import VariorumCore

// MARK: - The words

/// Every word the badges say. Wording PROVISIONAL (13s); the direction is
/// ruled (§6).
nonisolated enum OwnershipBadgeCopy {
    static func quoted(_ name: String) -> String { "\u{201C}\(name)\u{201D}" }

    /// The shared badge's hover — the books, and the law it makes visible.
    static func sharedHelp(_ books: [String]) -> String {
        "Also in \(MembershipChoiceCopy.list(books)) \u{2014} editing it here edits it there too"
    }

    /// The owned-by badge's words.
    static func ownedBy(_ book: String) -> String { "owned by \(quoted(book))" }

    static func ownedByHelp(_ book: String) -> String {
        "\(quoted(book)) owns this note \u{2014} click to open the book at it"
    }

    /// VX-1075 — the shared mark's list (PROVISIONAL wording, for her pass):
    /// its headline over the other books…
    static func sharedListHeadline(count: Int) -> String {
        "Also in \(count) other book\(count == 1 ? "" : "s"):"
    }

    /// …the law under them (the hover's own second clause)…
    static let sharedListLaw = "Editing it here edits it there too."

    /// …and a row's hover — the membership chip's book-row words.
    static func openBookHelp(_ book: String) -> String { "Open \(quoted(book)) at this note" }

    /// **A ROW's hover, carrying its badge's sentence** (13i-c U4 walk, W-2):
    /// macOS shows the OUTERMOST help on a row whose whole face is one click
    /// target (a card's Button, a row's tap shell), so a badge's own `.help`
    /// inside it never surfaced — hovering the shared mark said "click to
    /// open this note". The row's help now says both. (VX-1075: the shared
    /// mark is now its OWN control and answers its own hover — the rule the
    /// run record traces is "the innermost interactive view under the pointer
    /// answers"; this second line stays on the rows as a belt.)
    static func rowHelp(_ base: String, badge: OwnershipBadgeFace.Badge?) -> String {
        switch badge {
        case .shared(let books): return base + "\n" + sharedHelp(books.map(\.shownName))
        case .ownedBy(let book): return base + "\n" + ownedByHelp(book.name)
        case nil: return base
        }
    }
}

// MARK: - The rule (which badge a row wears)

/// **One other book a shared note lives in** — what the shared mark names
/// and, since VX-1075, opens: the book's id (the door's destination), her name
/// for it, and whether it is archived (R-13ie-4 — every membership face names
/// an archived book "(archived)").
nonisolated struct SharedBook: Equatable, Sendable, Identifiable {
    let id: String
    let name: String
    var archived = false

    /// Her name, marked "(archived)" when it is.
    var shownName: String { BookArchiveCopy.name(name, archived: archived) }
}

nonisolated enum OwnershipBadgeFace {
    /// Where the row is drawn: inside a BOOK (its own view), or outside one
    /// (a gathering's view, the Pool, a tag listing, the Library).
    enum Placement: Equatable, Sendable { case inBook, outside }

    enum Badge: Equatable, Sendable {
        /// The note also lives in these OTHER books (the book view's badge).
        case shared([SharedBook])
        /// An owned book holds the note (the outside badge — click-through).
        case ownedBy(Queries.BookRef)
    }

    /// **VX-1075 — the shared mark's own symbol** (her ask: "ticket it being
    /// given its own symbol"): never the sidebar's Snippets glyph
    /// (`square.on.square`, which it wore until VX-1075). PROVISIONAL
    /// A-1082-1 — "books": the note lives in other books; the alternatives
    /// for her pick are in the run record.
    static let sharedSymbol = "books.vertical"

    /// **The rule.** Silence the common case: a free note, or a note whose
    /// only book is the one being viewed, wears nothing; the setting off
    /// silences the family as a SET (P-13ic-10). `archivedBooks` names the
    /// other books that are archived (the facts model reads them with the
    /// facts).
    static func badge(
        _ facts: Queries.OwnershipFacts?, placement: Placement, badgesOn: Bool,
        archivedBooks: Set<String> = []
    ) -> Badge? {
        guard badgesOn, let facts else { return nil }
        switch placement {
        case .inBook:
            return facts.otherBooks.isEmpty ? nil : .shared(facts.otherBooks.map { book in
                SharedBook(id: book.id, name: book.name, archived: archivedBooks.contains(book.id))
            })
        case .outside:
            return facts.ownedBy.map(Badge.ownedBy)
        }
    }
}

// MARK: - The facts (one observation per listing)

/// The badge facts of ONE listing's rows, observed. The statement is
/// page-driven (`Queries.ownershipFacts` — each id seeks its own rows; the
/// work is ∝ the ids passed, never the corpus), and it reads only the
/// membership tables, so it re-runs on membership changes, never on a
/// keystroke.
@MainActor
@Observable
final class OwnershipFactsModel {
    private(set) var facts: [String: Queries.OwnershipFacts] = [:]
    /// VX-1075: which of the facts' OTHER books are archived — read in the
    /// same statement set as the facts, so the shared mark's list (and its
    /// hover) name an archived book "(archived)".
    private(set) var archivedBooks: Set<String> = []

    init() {}

    /// What one read lands: the facts, and the archived other books.
    nonisolated struct Snapshot: Equatable, Sendable {
        var facts: [String: Queries.OwnershipFacts] = [:]
        var archivedBooks: Set<String> = []
    }

    /// **The read** — the page's facts (`Queries.ownershipFacts`, ∝ the ids
    /// passed) and the archived state of the other books they name.
    nonisolated static func read(
        _ db: Database, postIDs: [String], inBook readingID: String?
    ) throws -> Snapshot {
        let facts = try Queries.ownershipFacts(db, postIDs: postIDs, inBook: readingID)
        // VX-1075: one keyed row read per DISTINCT other book the facts name —
        // ∝ the facts read's own answer (P1), never the corpus.
        let others = Set(facts.values.flatMap { $0.otherBooks.map(\.id) })
        let archived = try others.compactMap { try Queries.reading(db, id: $0) }
            .filter { $0.archivedAt != nil }
            .map(\.id)
        return Snapshot(facts: facts, archivedBooks: Set(archived))
    }

    private func adopt(_ snapshot: Snapshot) {
        facts = snapshot.facts
        archivedBooks = snapshot.archivedBooks
    }

    /// Observe the facts of `postIDs` (`inBook`: the book being viewed, left
    /// out of each note's other books). Hosted by `.task(id:)` on the ids.
    func observe(session: AppSession, postIDs: [String], inBook readingID: String?) async {
        guard !postIDs.isEmpty else {
            adopt(Snapshot())
            return
        }
        do {
            for try await value in session.database.observe({ db in
                try Self.read(db, postIDs: postIDs, inBook: readingID)
            }) {
                adopt(value)
            }
        } catch {
            // A failed read draws no badge — silence, never a wrong mark.
        }
    }

    /// One read — the pins' seam (a hosted `.task` does not fire under the
    /// test host), and a host that wants the facts without holding them.
    func load(session: AppSession, postIDs: [String], inBook readingID: String?) async {
        guard !postIDs.isEmpty else {
            adopt(Snapshot())
            return
        }
        adopt((try? await session.database.read { db in
            try Self.read(db, postIDs: postIDs, inBook: readingID)
        }) ?? Snapshot())
    }

    func badge(
        for postID: String, placement: OwnershipBadgeFace.Placement, badgesOn: Bool
    ) -> OwnershipBadgeFace.Badge? {
        OwnershipBadgeFace.badge(
            facts[postID], placement: placement, badgesOn: badgesOn, archivedBooks: archivedBooks)
    }
}

// MARK: - The face

/// **One badge** — the shared mark (a small glyph; hover names the books) or
/// the owned-by words (a click opens that book at the note — the ascent).
struct OwnershipBadgeView: View {
    /// The owned-by badge is the book ascent's third renderer (the context
    /// bar's book icon and the membership chip's book rows are the others).
    static let surfaceCapabilities: [CapabilityID] = [.openBookAtNote]

    let tokens: VoiceTokens
    let badge: OwnershipBadgeFace.Badge
    let postID: String
    #if DEBUG
    /// This badge's name in `OwnershipBadgeProbe` (its teardown takes only its
    /// own).
    @State private var probeOwner = UUID()
    #endif

    var body: some View {
        Group {
            switch badge {
            case .shared(let books):
                // VX-1075: its own symbol, and a door of its own.
                SharedMarkDoor(tokens: tokens, books: books, postID: postID)
            case .ownedBy(let book):
                Button {
                    MembershipChip.ascend(bookID: book.id, postID: postID)
                } label: {
                    // The book's name is hers — never chrome-labelled.
                    Text(OwnershipBadgeCopy.ownedBy(book.name))
                        .font(tokens.small)
                        .foregroundStyle(tokens.muted)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .buttonStyle(.plain)
                .help(OwnershipBadgeCopy.ownedByHelp(book.name))
            }
        }
        #if DEBUG
        .onAppear { OwnershipBadgeProbe.recordDrawn(badge, for: postID, owner: probeOwner) }
        .onDisappear { OwnershipBadgeProbe.withdrawDrawn(postID, owner: probeOwner) }
        #endif
    }
}

/// **VX-1075 — THE SHARED MARK, A DOOR OF ITS OWN.** The glyph is laid out
/// exactly as the old mark was (9 pt, faint ink — the badge never moves the
/// row or the prose); the TARGET is a button riding an overlay centred on it,
/// grown OUTWARD to `hitSide` (the fold disclosure's VX-291 shape — the
/// button's own frame IS the square, so a press in the overhang counts, and
/// the overhang stays inside every host's 6-pt spacing). Being the innermost
/// interactive view under the pointer, it answers its own hover with the
/// sentence on every host — the folded card, the Index row, the unfolded
/// header — and a click lists the other books, each row the ascent.
private struct SharedMarkDoor: View {
    let tokens: VoiceTokens
    let books: [SharedBook]
    let postID: String
    @State private var listShown = false
    #if DEBUG
    /// This door's name in `OwnershipBadgeProbe` (its teardown takes only its
    /// own).
    @State private var probeOwner = UUID()
    #endif

    /// The target's side: the 9-pt glyph's ~10-pt box grown outward by
    /// ~3 pt a side.
    static let hitSide: CGFloat = 16

    /// A list row's act: that book, opened at this note (the owned-by
    /// badge's click-through — `MembershipChip.ascend`).
    static func open(_ book: SharedBook, at postID: String) {
        MembershipChip.ascend(bookID: book.id, postID: postID)
    }

    var body: some View {
        let help = OwnershipBadgeCopy.sharedHelp(books.map(\.shownName))
        Image(systemName: OwnershipBadgeFace.sharedSymbol)
            .font(.system(size: 9))
            .foregroundStyle(tokens.faint)
            .accessibilityHidden(true)
            .overlay {
                Button {
                    listShown.toggle()
                } label: {
                    Color.clear
                        .frame(width: Self.hitSide, height: Self.hitSide)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(help)
                .accessibilityLabel(help)
                .popover(isPresented: $listShown, arrowEdge: .bottom) {
                    SharedBooksList(books: books) { book in
                        listShown = false
                        Self.open(book, at: postID)
                    }
                }
                // The probe rides the BUTTON itself: a registered door is a
                // drawn control.
                #if DEBUG
                .onAppear { register(books) }
                .onChange(of: books) { _, now in register(now) }
                .onDisappear { OwnershipBadgeProbe.withdrawDoor(postID, owner: probeOwner) }
                #endif
            }
    }

    #if DEBUG
    /// The door, as the probe's oracle: its hover, its list, and the very
    /// function a list row's press calls.
    private func register(_ books: [SharedBook]) {
        let postID = postID
        OwnershipBadgeProbe.registerDoor(
            .init(
                help: OwnershipBadgeCopy.sharedHelp(books.map(\.shownName)), books: books,
                open: { Self.open($0, at: postID) }),
            for: postID, owner: probeOwner)
    }
    #endif
}

/// The shared mark's list — the OTHER books holding the note, each a door to
/// that book at the note (the membership chip's popover idiom).
private struct SharedBooksList: View {
    let books: [SharedBook]
    let open: (SharedBook) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(OwnershipBadgeCopy.sharedListHeadline(count: books.count))
                .font(.callout.weight(.semibold))
                .lineLimit(1)
            ForEach(books) { book in
                // The book's name is hers — never chrome-labelled.
                Button(book.shownName) { open(book) }
                    .buttonStyle(.link)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .help(OwnershipBadgeCopy.openBookHelp(book.name))
            }
            Text(OwnershipBadgeCopy.sharedListLaw)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: 280, alignment: .leading)
        .padding(12)
    }
}

#if DEBUG
/// **WHICH BADGE EACH ROW DREW, AS A TEST ORACLE** (the `PoolTuckProbe`
/// pattern): recorded on appear, cleared on disappear — an absent row is an
/// honest "no badge drawn". DEBUG only.
///
/// Every record names the badge or door that drew it, and a teardown takes
/// only its own (`Core/Views/DebugOracleOwnership.swift`): a remount, or a
/// later test's row on the same `.incrementing` note id, is a twin that can
/// draw the SAME badge, so a closed row's late teardown clearing by an equal
/// value would erase the live twin's record.
@MainActor
enum OwnershipBadgeProbe {
    private static var drawnStore = OwnedRegistrations<String, OwnershipBadgeFace.Badge>()
    static var drawn: [String: OwnershipBadgeFace.Badge] { drawnStore.current }
    /// **VX-1075 — each drawn shared mark's DOOR, by note** (the
    /// `MembershipChipProbe` shape): registered by the mark's own control —
    /// its hover, the books its list names, and the very function a list
    /// row's press calls. Absent = no door was drawn for that note.
    struct SharedDoor {
        let help: String
        let books: [SharedBook]
        let open: (SharedBook) -> Void
    }
    private static var doorStore = OwnedRegistrations<String, SharedDoor>()
    static var doors: [String: SharedDoor] { doorStore.current }

    static func recordDrawn(_ badge: OwnershipBadgeFace.Badge, for postID: String, owner: UUID) {
        drawnStore.publish(badge, for: postID, owner: owner)
    }

    static func withdrawDrawn(_ postID: String, owner: UUID) {
        drawnStore.withdraw(postID, owner: owner)
    }

    static func registerDoor(_ door: SharedDoor, for postID: String, owner: UUID) {
        doorStore.publish(door, for: postID, owner: owner)
    }

    static func withdrawDoor(_ postID: String, owner: UUID) {
        doorStore.withdraw(postID, owner: owner)
    }

    /// A PIN's door, unconditional (a pin owns nothing).
    static func reset() {
        drawnStore.forgetAll()
        doorStore.forgetAll()
    }
}
#endif
