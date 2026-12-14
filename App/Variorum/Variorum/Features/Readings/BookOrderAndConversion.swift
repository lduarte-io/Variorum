//
//  BookOrderAndConversion.swift
//  Variorum
//
//  Phase 13c, Batch 2D — two book-shaped faces that belong together
//  because both are about a book's membership and ordering being
//  something she can shape:
//
//  1. **The order vocabulary (A31)** — *"see a book either by its saved
//     custom order or by an attribute like time to freely change the order
//     of it - should be more like lenses where the order can be saved."*
//     The attribute half is a FACE over machinery that has shipped since
//     Phase 2 (`reading.sort_field` + `setReadingSort`); the lens half is
//     the read-time override (`Queries.ReadingOrder`) plus one deliberate
//     save door.
//  2. **The smart→curated conversion offer (C2/N38)** — the one sheet the
//     shelf's deliberate menu item and the hand-drag's teaching offer open,
//     per the memo's §3. (The navigator's "+ new chapter" on a gathering was
//     its third road until VX-616 retired it — her ruling 2026-10-28.)
//

import SwiftUI
import VariorumCore

// MARK: - The order vocabulary (A31)

/// The reading orders offered anywhere a book's order is chosen — ONE list,
/// so the shelf, the navigator and any future door can never drift.
///
/// The list itself is inherited verbatim from the Phase 10 sidebar's
/// `ReadingsSection`, which was retired at Phase 13's IA rework (Shelf ·
/// Library · Pool · Blocks). **That took the app's ONLY sort door with
/// it** — `setReadingSort` has had no reachable face since, which is a
/// large part of why A31 reads as a missing feature rather than a missing
/// button. The book's own navigator is its home now.
enum BookOrderChoices {
    struct Choice: Identifiable, Equatable {
        let label: String
        let order: Queries.ReadingOrder
        var id: String { "\(order.field.rawValue)-\(order.direction.rawValue)" }
    }

    /// `manual` leads: it is the book's HAND order, which is the thing the
    /// other choices are alternatives to.
    static let all: [Choice] = [
        .init(label: "Manual order", order: .init(field: .manual, direction: .asc)),
        .init(label: "Entry date ↑", order: .init(field: .entryDate, direction: .asc)),
        .init(label: "Entry date ↓", order: .init(field: .entryDate, direction: .desc)),
        .init(label: "Created ↑", order: .init(field: .createdAt, direction: .asc)),
        .init(label: "Created ↓", order: .init(field: .createdAt, direction: .desc)),
        .init(label: "Last touched ↓", order: .init(field: .lastTouched, direction: .desc)),
        .init(label: "Major revision ↓", order: .init(field: .lastMajorRevision, direction: .desc)),
    ]

    /// What to call an order in chrome. Unlisted pairs (a stored
    /// `last_touched ASC` — the wire's `set_book_order` and the mints can
    /// store any field × direction) still get a readable name rather than a
    /// raw enum: **VX-887 (PROVISIONAL D-887-3) — in the list's own words**,
    /// the field's listed name and the arrow ("Last touched ↑", "Major
    /// revision ↑", "Manual order ↓"). The fallback used to spell the raw
    /// value lowercased ("last major revision ↑"); counted as the order
    /// dial's widest form (the mode row's stable width), that spelling alone
    /// kept Terminal's masthead from ever fitting one line in the navigator.
    static func label(for order: Queries.ReadingOrder) -> String {
        if let known = all.first(where: { $0.order == order }) { return known.label }
        let arrow = order.direction == .desc ? "↓" : "↑"
        return "\(fieldName(order.field)) \(arrow)"
    }

    /// The list's own name for each field (its arrow aside) — the words the
    /// unlisted pairs compose from. Exhaustive by construction (a new field
    /// is a compile error here).
    static func fieldName(_ field: SortField) -> String {
        switch field {
        case .manual: "Manual order"
        case .entryDate: "Entry date"
        case .createdAt: "Created"
        case .lastTouched: "Last touched"
        case .lastMajorRevision: "Major revision"
        }
    }

    /// Every field a stored order can name — `sort_field`'s CHECK values
    /// (AppSpec §7; pinned against them).
    static let everyField: [SortField] = [.manual, .entryDate, .createdAt, .lastTouched, .lastMajorRevision]

    /// The stored order's name before the book's row has landed (the book's
    /// masthead never shows it — its mode row waits for the row, ladder F1).
    static let unloadedName = "book's order"

    /// **A gathering has no hand order** (VX-1269): it holds no positions, so
    /// its stored `manual` reads the notes' created date, oldest first — the
    /// assembly's rule (`Queries.assembleReading`), whatever the direction —
    /// and on a gathering `manual` IS that order, named by that order's own
    /// name everywhere the dial and its receipt speak: one name for one
    /// order (PROVISIONAL P-1232-B5-1).
    static func effective(_ order: Queries.ReadingOrder, gathering: Bool) -> Queries.ReadingOrder {
        gathering && order.field == .manual ? .init(field: .createdAt, direction: .asc) : order
    }

    /// The orders a dial lists: every listed order on a book; on a gathering
    /// the same without `manual`, which is the created date's ↑ there.
    static func choices(gathering: Bool) -> [Choice] {
        gathering ? all.filter { $0.order.field != .manual } : all
    }

    /// **VX-1040 — the receipt a saved order speaks** (the dial's pick on a
    /// gathering or a non-manual book, and "Save as This Book's Order"): the
    /// status seam's receipt kind, her order's name mid-sentence — the mockup's
    /// words, 'Saved the order for "this week" — created ↓.'
    static func savedReceipt(bookName: String, order: Queries.ReadingOrder, gathering: Bool) -> String {
        let name = label(for: effective(order, gathering: gathering))
        let spoken = name.prefix(1).lowercased() + name.dropFirst()
        return "Saved the order for \u{201C}\(bookName)\u{201D} \u{2014} \(spoken)."
    }

    /// **Every name `label(for:)` and `storedLabel(for:)` can produce**
    /// (VX-887): every field × direction (the view order is always one of
    /// them; a stored order may be any — a gathering's `manual` among them, by
    /// its listed name), plus the not-yet-loaded "book's order" — the set the
    /// dial's pins sweep (each face counted at its own width, "order" said
    /// once). Nothing counts
    /// the masthead over this set any more: since VX-896 the mode row counts
    /// the dial at the face it SHOWS, so a look picked, or the book's own
    /// stored order changed (saved here, or arriving by sync), can move the
    /// masthead's line count; and since the VX-914 ladder's F1 the row draws
    /// only once the book's row has landed, so the masthead never draws or
    /// counts "book's order".
    static var everyName: [String] {
        var names: [String] = []
        for field in everyField {
            for direction in [SortDirection.asc, .desc] {
                let name = label(for: Queries.ReadingOrder(field: field, direction: direction))
                if !names.contains(name) { names.append(name) }
            }
        }
        if !names.contains(unloadedName) { names.append(unloadedName) }
        return names
    }

    /// The book's stored order, named — a gathering's `manual` by the order
    /// it reads in (`effective`), so the dial never says "manual" of a book
    /// with no hand order.
    static func storedLabel(for reading: Reading?) -> String {
        guard let reading else { return unloadedName }
        let stored = Queries.ReadingOrder(
            field: reading.sortField, direction: reading.sortDir)
        return label(for: effective(stored, gathering: reading.kind == .gathering))
    }
}

// MARK: - BIND INTO A BOOK (13i-b U3 — the sitting record §3, §14.6, §19.6)
//
// The door that used to be "Convert to a Hand-Shaped Book…" (13c 2D, C2/N38
// shape A). The sitting record §14.6 RECAST it: binding a gathering into a
// book KEEPS COLLECTING (her 2026-07-30 words honored over N38 shape A's
// stops-collecting) — so the old sheet's "New tag matches will stop arriving
// here." went FALSE at 13i-b U1 (finding F-1), and its default-on "keep a
// fresh smart book collecting this filter" offer began to DOUBLE-collect (the
// sibling showed a match AND the bound book seated it). Both died here; "the
// '(collecting)' offer dies" is the ruling's own clause. The deliberate
// sibling road is the spawn door beside this one ("Make a Book from This
// Gathering…").
//
// The op needed no recast: `convertSmartReadingToCurated` already IS the bind
// (same row — §19.6, pinned — the assembly materialized, the rule left on the
// row, so the book is a LIVING book under U1's intake).

// (VX-616 — her ruling 2026-10-28: the gathering navigator's "+ new chapter"
// is removed. `BindFollowUp` — what the bind completed afterwards, its one
// non-trivial case the chapter that door asked for — retired with it: no
// road binds-then-anything now, so the sheet's title, body and confirm are
// the bind's own words alone.)

/// How many notes a gathering SHOWS right now — the number the bind promises
/// will become members.
///
/// It deliberately runs the gathering's own assembly rather than any cheaper
/// count, so "its N notes become members" is the count of rows the bind will
/// actually mint, by construction. **The shelf's own `postCount` cannot
/// answer this**: it counts `reading_post` rows, and a gathering holds none.
/// One-shot, on a deliberate press (the `bookWordCounts` cost tier — never in
/// a held observation).
enum SmartConversionCount {
    static func collected(_ session: AppSession, readingID: String) async -> Int {
        (try? await session.database.read { db in
            try Queries.assembleReading(db, readingID: readingID).count
        }) ?? 0
    }
}

/// **THE BIND SHEET'S ITEM — and it CARRIES the count** (F-U2-3, 13i-b U3).
///
/// U2's walk saw the old sheet promise "Its current 0 notes" for a gathering
/// showing 2. The count was right; the PLUMBING was not: the door set a
/// separate `@State` count and then the sheet's item, and the sheet read the
/// count inside its content closure — which ran on a view value whose
/// `@State` snapshot predated the count (nothing in the host's body read it,
/// so no re-render captured it). Carrying the count IN the item makes the
/// sheet's content a function of its own parameter: there is no second piece
/// of state to be stale. Pinned red-on-old through the real shelf
/// (`BindDoorTests`).
struct BindOffer: Identifiable, Equatable {
    let reading: Reading
    /// The notes the gathering shows — what becomes membership.
    let count: Int
    /// The A31 view order the host is LOOKING through (the book view's), so
    /// the bind freezes the order she sees; nil = the stored order.
    let order: Queries.ReadingOrder?
    /// 13i-c U3 — THE OWNED-NOTES LIMB (the 13i-c plan §3: "the sheet gains
    /// the limb in U3"; the sitting record §3: "owned notes in the assembly
    /// can't materialize, so the confirm lists them: copy in / leave out").
    /// The assembly's notes another book OWNS, named with their owner —
    /// exactly `Queries.bindOwnedNotesPreview`, the set the op's
    /// `ownedNotes:` limb acts on. Empty in the common case.
    var ownedElsewhere: [BindCopy.OwnedNote] = []
    /// What the bound book can do with its rule (VX-1295); nil = the rule's
    /// heard terms alone (`BindCopy.hearsActs`).
    var promise: BindCopy.Promise? = nil

    var id: String { reading.id }

    /// The door's one road to an offer: load the count, the owned-notes limb
    /// and the rule's standing, then hand back ONE value — the host assigns
    /// it in a single write.
    static func load(
        _ session: AppSession, reading: Reading, order: Queries.ReadingOrder? = nil
    ) async -> BindOffer {
        let count = await SmartConversionCount.collected(session, readingID: reading.id)
        let read = try? await session.database.read { db in
            (try Queries.bindOwnedNotesPreview(db, readingID: reading.id, order: order),
             try Queries.ruleStanding(db, querySpec: reading.querySpec))
        }
        return BindOffer(
            reading: reading, count: count, order: order,
            ownedElsewhere: (read?.0 ?? []).map { BindCopy.OwnedNote(title: $0.title, owner: $0.owner.name) },
            promise: BindCopy.promise(read?.1, querySpec: reading.querySpec))
    }
}

/// Every word the two strengthening doors say (the bind and the spawn), in
/// one home. Wording PROVISIONAL — 13s re-voices the app; the TRUTH is ruled
/// (the sitting record §3, §14.6, §25 lesson 3).
nonisolated enum BindCopy {
    /// The registry's verbs.
    static let bindVerb = "Bind into a Book\u{2026}"
    static let spawnVerb = "Make a Book from This Gathering\u{2026}"

    static func title(_ name: String) -> String {
        "Bind \u{201C}\(name)\u{201D} into a book?"
    }

    static let confirm = "Bind into a Book"

    /// **What a bound or spawned book can do with its rule** (VX-1295) — read
    /// through folds (`Queries.ruleStanding`), so each door says something
    /// true: it keeps collecting; its rule can never match (a tag it needs
    /// was deleted, or it never could); or it can match but no tagging or
    /// starring brings a note in by it (only exclusions — P-1323-D7 — or only
    /// legacy terms), so it collects only when it catches up.
    enum Promise: Equatable, Sendable {
        case collects
        /// It can never match: the deleted tags that are the cause, or none
        /// (a rule that could never match even with its tags alive names no
        /// tag — `Queries.RuleStanding.isLeftover`).
        case neverMatches([StoredTagName])
        case onlyAtCatchUp

        /// A readable rule's promise; no rule or an unreadable one keeps
        /// "collects" here (their own arms speak for them). "Won't collect" is
        /// decided by `canNeverMatch` alone; a tag is named only where it is
        /// the cause (`isLeftover`).
        static func of(_ standing: Queries.RuleStanding, rule: RuleGrammar.ReadResult) -> Promise {
            guard case .rule = rule else { return .collects }
            if standing.canNeverMatch { return .neverMatches(standing.isLeftover ? standing.deadTags : []) }
            return standing.collects ? .collects : .onlyAtCatchUp
        }

        /// The rule's heard terms alone (`hearsActs`), for callers that hold
        /// no standing.
        static func heard(_ hearsActs: Bool) -> Promise { hearsActs ? .collects : .onlyAtCatchUp }
    }

    /// The bound book that can never match (VX-1295): it keeps what it binds
    /// and says why nothing more will join — the deleted tags where they are
    /// the cause, else only that its rule can never match.
    static func neverCollects(_ dead: [StoredTagName]) -> String {
        "It stays the same book on your Bookcase \u{2014} same name, same star \u{2014} but it "
            + "won\u{2019}t collect: " + neverWhy(dead) + "."
    }

    /// Why a rule will not collect: "a tag its rule needs, #walk, was
    /// deleted, so its rule can never match again", or, with no deleted tag
    /// as the cause, "its rule can never match".
    static func neverWhy(_ dead: [StoredTagName]) -> String {
        dead.isEmpty ? "its rule can never match"
            : "\(TagNameWords.why(dead)), so its rule can never match again"
    }

    /// A receipt's last words for a rule that can never match (no tag named).
    static func neverReceipt(_ dead: [StoredTagName]) -> String {
        dead.isEmpty ? "its rule can never match." : "its rule can never match again."
    }

    /// The promise of a reading as it stands now (one read off the main
    /// thread), through the one fallback below.
    @MainActor
    static func promise(_ session: AppSession, of reading: Reading) async -> Promise {
        let standing = try? await session.database.read { db in
            try Queries.ruleStanding(db, querySpec: reading.querySpec)
        }
        return promise(standing, querySpec: reading.querySpec)
    }

    /// **The one fallback of the sheets and the receipts**: the standing's
    /// promise, or — when its read failed (nil) — the stored rule's heard
    /// terms alone (`hearsActs`), so a sheet and its receipt never say two
    /// different things about one rule.
    static func promise(_ standing: Queries.RuleStanding?, querySpec: String?) -> Promise {
        let rule = RuleGrammar.read(querySpec)
        guard let standing else {
            if case .rule(let term) = rule { return .heard(RuleGrammar.hearsApplyingActs(term)) }
            return .collects
        }
        return .of(standing, rule: rule)
    }

    static func promiseSentence(_ promise: Promise) -> String {
        switch promise {
        case .collects: keepsCollecting
        case .neverMatches(let dead): neverCollects(dead)
        case .onlyAtCatchUp: collectsOnlyAtCatchUp
        }
    }

    /// The sheet's body — the trade made concrete, and the truth §14.6 rules:
    /// the bound book KEEPS COLLECTING, where its rule can still bring a note
    /// in (`promise`, VX-1295).
    static func explanation(count: Int, hearsActs: Bool = true, promise: Promise? = nil) -> String {
        let opener =
            "A gathering shows every note its rule matches and holds none of them, so it "
                + "can\u{2019}t be arranged by hand. Bind it into a book to take it in hand: "
        let members: String = switch count {
        case 0: "it shows no notes right now, so the book starts empty"
        case 1: "the 1 note it shows becomes a member, ready to reorder and give chapters"
        default:
            "the \(count) notes it shows become members, in the order you\u{2019}re looking "
                + "at them, ready to reorder and give chapters"
        }
        return opener + members + ".\n\n" + promiseSentence(promise ?? .heard(hearsActs))
    }

    /// **Whether an applying act is heard by the rule at all** (13i-d U6 —
    /// KnownIssues row 111): a READABLE rule naming a tag or carrying a star
    /// term (`RuleGrammar.hearsApplyingActs`, which reads ids, never
    /// liveness). The rule's standing decides the promise (`promise`); this
    /// is its fallback when that read fails. A rule of legacy terms only
    /// collects at catch-ups. (No rule / a malformed one keep the shipped
    /// words — their own corners, outside the row.)
    static func hearsActs(_ reading: Reading) -> Bool {
        if case .rule(let term) = RuleGrammar.read(reading.querySpec) {
            return RuleGrammar.hearsApplyingActs(term)
        }
        return true
    }

    /// The truth of a rule no applying act reaches (row 111) — only legacy
    /// terms, or only exclusions (P-1323-D7): new matches come in only when
    /// the book CATCHES UP.
    static let collectsOnlyAtCatchUp =
        "It stays the same book on your Bookcase \u{2014} same name, same star. No tagging "
        + "or starring brings a note in by its rule, so it collects only when it catches up "
        + "(reopened, restored, or its rule edited)."


    /// The sentence F-1 replaced ("New tag matches will stop arriving here."
    /// — false since U1). Lesson 3's truth, in the door's words.
    static let keepsCollecting =
        "It stays the same book on your Bookcase \u{2014} same name, same star \u{2014} and it "
        + "keeps collecting after you bind it: new notes that match its rule join at the end."

    static func bound(
        _ name: String, count: Int, copied: Int = 0, leftOut: Int = 0, hearsActs: Bool = true,
        promise: Promise? = nil
    ) -> String {
        let notes = count == 1 ? "1 note" : "\(count) notes"
        var limb: [String] = []
        if copied > 0 { limb.append(copied == 1 ? "1 came in as a copy" : "\(copied) came in as copies") }
        if leftOut > 0 {
            limb.append(leftOut == 1
                ? "1 was left out \u{2014} another book owns it"
                : "\(leftOut) were left out \u{2014} other books own them")
        }
        let aside = limb.isEmpty ? "" : " (" + limb.joined(separator: "; ") + ")"
        let tail = switch promise ?? .heard(hearsActs) {
        case .collects: "It keeps collecting."
        case .neverMatches(let dead): "It won\u{2019}t collect: " + neverReceipt(dead)
        case .onlyAtCatchUp: "It collects only when it catches up."
        }
        return "\u{201C}\(name)\u{201D} is a book now \u{2014} \(notes) bound in, in the order "
            + "you had them\(aside). " + tail
    }

    // MARK: The bind's OWNED-NOTES LIMB (13i-c U3 — the plan §3, sitting §3)

    /// A note of the assembly another book owns, named with its owner (the
    /// app's own value, mapped from `Queries.OwnedElsewhereNote`).
    struct OwnedNote: Equatable, Sendable {
        let title: String
        let owner: String
    }

    static let ownedLead =
        "These notes belong to books that own them, so they can\u{2019}t simply join this one:"
    static func ownedLine(_ note: OwnedNote) -> String {
        "\(note.title) \u{2014} owned by \u{201C}\(note.owner)\u{201D}"
    }
    static let leaveOutChoice = "leave them out"
    static let copyInChoice = "copy them in"
    /// What each choice does, said whole (P-13ic-4: LEAVE OUT is the default
    /// — copies are ceremonies, never silent).
    static let leaveOutMeans =
        "Left out, they won\u{2019}t be in the book \u{2014} they stay where they are."
    static let copyInMeans =
        "Copied in, each gets its own copy here (tags and all); the originals stay with "
        + "the books that own them."

    /// The members the bind will make under a choice: the shown notes,
    /// minus the owned ones when they are left out (copies are members).
    static func memberCount(shown: Int, owned: Int, choice: Operations.BindOwnedNotes) -> Int {
        choice == .copyIn ? shown : max(0, shown - owned)
    }

    /// The teaching moment (the sitting record §3, verbatim): a hand-drag
    /// inside a gathering is answered with this OFFER, whose act opens the
    /// bind's confirm.
    static let teachingOffer = "Turn into a book to arrange by hand?"
    static let teachingAction = "Bind into a Book\u{2026}"

    // The spawn ("Make a book from this gathering" — the sitting record §3).
    static func spawnTitle(_ name: String) -> String { "Make a book from \u{201C}\(name)\u{201D}" }

    /// The spawn sheet's body, per the gathering's RULE STATE (ladder
    /// F-R1-3): the collecting promise is true only of a READABLE rule —
    /// NULL on a BOOK means "collects nothing by itself" (the kill switch's
    /// own asymmetry) and a malformed rule runs no intake (P-13ib-5), so
    /// those arms speak the born-empty truth instead of promising joins.
    /// Whether a rule-less gathering should offer the spawn at all is hers
    /// (bundled beside F-U4-7); these words tell the truth either way.
    static func spawnMessage(for rule: RuleGrammar.ReadResult, promise: Promise? = nil) -> String {
        switch rule {
        case .rule(let term):
            // 13i-d U6 (row 111): "keep joining" only where an act can bring
            // a note in by the rule.
            switch promise ?? .heard(RuleGrammar.hearsApplyingActs(term)) {
            case .collects:
                return "A new book with the same rule: the notes it matches now join it, and "
                    + "new matches keep joining. The gathering stays as it is."
            case .neverMatches(let dead):
                return "A new book with the same rule. It starts empty and won\u{2019}t collect: "
                    + neverWhy(dead) + ". The gathering stays as it is."
            case .onlyAtCatchUp:
                return "A new book with the same rule: the notes it matches now join it. No "
                    + "tagging or starring brings a note in by its rule, so later matches join "
                    + "only when it catches up. The gathering stays as it is."
            }
        case .none:
            // 13i-c U3 (R-13ic-4, F-U1-3's class): no rule = NOTHING on a
            // gathering — "it shows every note" went false at U1. (The shelf
            // hides this door on a rule-less gathering now; the words stay
            // true for any road that reaches it.)
            return "This gathering has no rule, so it shows nothing. The new book "
                + "starts empty and collects nothing by itself until you give it a rule "
                + "(Edit Rule\u{2026}). The gathering stays as it is."
        case .malformed:
            return "This gathering\u{2019}s rule is stored in a form this version "
                + "can\u{2019}t read, so the new book starts empty and won\u{2019}t collect "
                + "until the rule is fixed. The gathering stays as it is."
        }
    }

    /// PROVISIONAL (P-13ib-U3-2): the sibling's suggested name.
    static func spawnDefaultName(_ name: String) -> String { "\(name) (book)" }
    static let spawnConfirm = "Make Book"
    /// 13i-c U3 — the spawn's OUTFLOW CHOOSER (her item (i): the spawn
    /// OFFERS the choice): its note under the chooser.
    static let spawnOutflowNote =
        "Prefilled with the tags its rule asks for \u{2014} change them as you like, or "
        + "remove them all."

    /// The spawn's receipt — the SAME rule-state vocabulary as the sheet
    /// (ladder round 2, NEW-R2-1: sheet and receipt read ONE
    /// `RuleGrammar.ReadResult`, so no cell can promise a door its rule
    /// state refuses). `.rule` keeps the standing promise (F-R1-3's gate:
    /// only a readable rule collects, P-13ib-5). `.none` is born empty and
    /// MAY name Edit Rule — a NULL spec edits fine, the door works.
    /// `.malformed` is born empty and names NO door: the editor refuses to
    /// edit a malformed rule by design (`ruleIsEditable` false, `needsWrite`
    /// false — a newer client's rule is not this build's to destroy), so the
    /// receipt mirrors its sheet's truth instead of instructing an
    /// impossible act.
    static func spawned(
        _ name: String, count: Int, rule: RuleGrammar.ReadResult, promise: Promise? = nil
    ) -> String {
        switch rule {
        case .rule(let term):
            let notes = count == 1 ? "1 note" : "\(count) notes"
            switch promise ?? .heard(RuleGrammar.hearsApplyingActs(term)) {
            case .collects:
                return "Made \u{201C}\(name)\u{201D} \u{2014} \(notes) joined, and it keeps collecting."
            case .neverMatches(let dead):
                return "Made \u{201C}\(name)\u{201D} \u{2014} it won\u{2019}t collect: " + neverReceipt(dead)
            case .onlyAtCatchUp:
                return "Made \u{201C}\(name)\u{201D} \u{2014} \(notes) joined; it collects "
                    + "only when it catches up (no tagging or starring brings a note in by its rule)."
            }
        case .none:
            return "Made \u{201C}\(name)\u{201D} \u{2014} it starts empty; give it a rule "
                + "(Edit Rule\u{2026}) and it will collect."
        case .malformed:
            return "Made \u{201C}\(name)\u{201D} \u{2014} it starts empty and won\u{2019}t "
                + "collect until the rule is fixed."
        }
    }

    static let bindUnavailable =
        "Only a gathering binds into a book \u{2014} right-click one on the Bookcase."
    static let spawnUnavailable =
        "A book is made from a gathering \u{2014} right-click one on the Bookcase."
}

/// **THE BIND SHEET** — the shelf's menu item presents it, and the teaching
/// offer opens it (VX-616 retired the book navigator's "+ new chapter" road).
/// It decides nothing itself: it reports (`onConfirm`) and composition acts.
struct BindIntoBookSheet: View {
    let offer: BindOffer
    /// Reports the press WITH the owned-notes choice (13i-c U3 — the limb).
    let onConfirm: (Operations.BindOwnedNotes) -> Void
    /// The limb's choice — LEAVE OUT by default (P-13ic-4).
    @State private var ownedNotes: Operations.BindOwnedNotes = .leaveOut

    @Environment(ThemeStore.self) private var themeStore: ThemeStore?
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    private var tokens: VoiceTokens {
        themeStore?.tokens(for: scheme) ?? .fallback(for: scheme)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(BindCopy.title(offer.reading.name))
                .font(tokens.heading)
                .foregroundStyle(tokens.ink)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            ChromeNotice(
                tokens: tokens,
                text: BindCopy.explanation(
                    count: memberCount, hearsActs: BindCopy.hearsActs(offer.reading), promise: offer.promise),
                ink: tokens.ink, lines: 10)
            if !offer.ownedElsewhere.isEmpty {
                ownedLimb
            }
            HStack {
                Spacer()
                Button(tokens.chromeLabel("Cancel")) { dismiss() }
                    .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                Button(tokens.chromeLabel(BindCopy.confirm)) {
                    onConfirm(ownedNotes)
                    dismiss()
                }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .primary))
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(16)
        .frame(width: 460, alignment: .leading)
        .background(tokens.surface)
        #if DEBUG
        .onAppear { record() }
        .onChange(of: ownedNotes) { _, _ in record() }
        #endif
    }

    /// The members the bind will make under the current choice.
    private var memberCount: Int {
        BindCopy.memberCount(
            shown: offer.count, owned: offer.ownedElsewhere.count, choice: ownedNotes)
    }

    /// THE OWNED-NOTES LIMB: the notes listed with their owners, and the
    /// two-way choice (leave out · copy in), each said whole.
    private var ownedLimb: some View {
        VStack(alignment: .leading, spacing: 6) {
            ChromeNotice(tokens: tokens, text: BindCopy.ownedLead, ink: tokens.ink, lines: 2)
            ScrollView {
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(Array(offer.ownedElsewhere.enumerated()), id: \.offset) { _, note in
                        // A note's title is her prose — never `chromeLabel`'d.
                        Text("\u{00B7} " + BindCopy.ownedLine(note))
                            .font(tokens.small)
                            .foregroundStyle(tokens.ink)
                            .lineLimit(2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .frame(maxHeight: 140)
            HStack(spacing: 6) {
                VoicedChip(
                    tokens: tokens, text: BindCopy.leaveOutChoice, on: ownedNotes == .leaveOut,
                    action: { ownedNotes = .leaveOut }, lines: 1)
                VoicedChip(
                    tokens: tokens, text: BindCopy.copyInChoice, on: ownedNotes == .copyIn,
                    action: { ownedNotes = .copyIn }, lines: 1)
            }
            ChromeNotice(
                tokens: tokens,
                text: ownedNotes == .copyIn ? BindCopy.copyInMeans : BindCopy.leaveOutMeans,
                lines: 3)
        }
    }

    #if DEBUG
    private func record() {
        BindDoorProbe.shown = .init(
            readingID: offer.reading.id, count: offer.count,
            title: BindCopy.title(offer.reading.name),
            body: BindCopy.explanation(
                count: memberCount, hearsActs: BindCopy.hearsActs(offer.reading), promise: offer.promise),
            confirm: BindCopy.confirm,
            owned: offer.ownedElsewhere.map(BindCopy.ownedLine),
            ownedChoice: ownedNotes)
    }
    #endif
}

// MARK: - MAKE A BOOK FROM THIS GATHERING — the spawn sheet (13i-c U3)

/// **THE SPAWN SHEET'S ITEM** (13i-c U3 — her item (i): the spawn OFFERS the
/// outflow choice, prefilled). Carries everything the sheet shows — the
/// gathering, the suggested name, the wing's live tags and the PREFILL — so
/// the sheet reads only its item (the `BindOffer` lesson).
struct SpawnOffer: Identifiable, Equatable {
    let source: Reading
    let defaultName: String
    /// The gathering's wing's live tags — the chooser's choices.
    let tags: [Tag]
    /// `ShelfViewModel.spawnPrefill`: the rule's POSITIVE tags, live-filtered.
    let prefill: [String]
    /// What the new book can do with the rule (VX-1295); nil = the rule's
    /// heard terms alone (`BindCopy.hearsActs`).
    var promise: BindCopy.Promise? = nil

    var id: String { source.id }

    static func load(_ session: AppSession, gathering: Reading) async -> SpawnOffer {
        let read = try? await session.database.read { db in
            (try Queries.allTags(db).filter { $0.wingId == gathering.wingId },
             try ShelfViewModel.spawnPrefill(db, gathering: gathering),
             try Queries.ruleStanding(db, querySpec: gathering.querySpec))
        }
        return SpawnOffer(
            source: gathering, defaultName: BindCopy.spawnDefaultName(gathering.name),
            tags: read?.0 ?? [], prefill: read?.1 ?? [],
            promise: BindCopy.promise(read?.2, querySpec: gathering.querySpec))
    }
}

/// The spawn's sheet: the name, the truth per the rule's state, and the
/// OUTFLOW CHOOSER prefilled with the rule's positive tags, editable before
/// the mint. It decides nothing — it reports the name and the chosen set.
struct SpawnBookSheet: View {
    let offer: SpawnOffer
    let onConfirm: (_ name: String, _ outflow: [String]) -> Void

    @State private var name: String
    @State private var outflow: OutflowDraft
    @Environment(ThemeStore.self) private var themeStore: ThemeStore?
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    init(offer: SpawnOffer, onConfirm: @escaping (_ name: String, _ outflow: [String]) -> Void) {
        self.offer = offer
        self.onConfirm = onConfirm
        _name = State(initialValue: offer.defaultName)
        _outflow = State(initialValue: OutflowDraft(offer.prefill))
    }

    private var tokens: VoiceTokens {
        themeStore?.tokens(for: scheme) ?? .fallback(for: scheme)
    }

    private func label(_ id: String) -> String {
        RuleEditorCopy.tag(path: offer.tags.first { $0.id == id }?.path)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(BindCopy.spawnTitle(offer.source.name))
                .font(tokens.heading)
                .foregroundStyle(tokens.ink)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            TextField("Name", text: $name)
            ChromeNotice(
                tokens: tokens,
                text: BindCopy.spawnMessage(for: RuleGrammar.read(offer.source.querySpec), promise: offer.promise),
                ink: tokens.ink, lines: 6)
            Rectangle().fill(tokens.line).frame(height: 1)
            OutflowChooser(tokens: tokens, draft: $outflow, tags: offer.tags, label: label)
            ChromeNotice(tokens: tokens, text: BindCopy.spawnOutflowNote, lines: 2)
            HStack {
                Spacer()
                Button(tokens.chromeLabel("Cancel")) { dismiss() }
                    .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                    .keyboardShortcut(.cancelAction)
                Button(tokens.chromeLabel(BindCopy.spawnConfirm)) {
                    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    onConfirm(trimmed.isEmpty ? offer.defaultName : trimmed, outflow.ids)
                    dismiss()
                }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .primary))
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(16)
        .frame(width: 480, alignment: .leading)
        .background(tokens.surface)
        #if DEBUG
        .onAppear { record() }
        .onChange(of: outflow) { _, _ in record() }
        #endif
    }

    #if DEBUG
    private func record() {
        SpawnSheetProbe.shown = .init(
            sourceID: offer.source.id, name: name, outflow: outflow.ids.map(label))
    }
    #endif
}

#if DEBUG
/// **THE BIND DOOR, AS A TEST ORACLE** (13i-b U3 — F-U2-3's pin). Two halves:
/// the shelf's door function, published by the mounted shelf (its `@State`
/// is unreachable from outside — the `TrashConfirmEdgeTests` note), and what
/// the presented sheet promised, recorded on appear. DEBUG only; the shipping
/// door carries none of it.
@MainActor
enum BindDoorProbe {
    struct Shown: Equatable {
        var readingID: String
        var count: Int
        var title = ""
        var body = ""
        var confirm = ""
        /// 13i-c U3 — the owned-notes limb as drawn (empty when absent).
        var owned: [String] = []
        var ownedChoice: Operations.BindOwnedNotes = .leaveOut
    }

    static var openShelfDoor: ((Reading) -> Void)?
    static var shown: Shown?
}

/// **WHAT THE MOUNTED SPAWN SHEET OFFERED** (13i-c U3): the prefilled
/// outflow, as drawn. DEBUG only.
@MainActor
enum SpawnSheetProbe {
    struct Shown: Equatable {
        var sourceID: String
        var name: String
        var outflow: [String]
    }

    static var shown: Shown?
}
#endif
