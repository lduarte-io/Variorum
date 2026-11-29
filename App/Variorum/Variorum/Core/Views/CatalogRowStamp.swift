//
//  CatalogRowStamp.swift
//  Variorum (Mac)
//
//  **The note row's muted trailing stamp — one face, every row** (18h batch 1
//  built it in the Library's `LibraryTimeFace.swift`; VX-1096, the VX-1101
//  run, batch 2, moved it here). The note row the Library and a book's List
//  both draw (`CatalogNoteLine`) lives in the shared home since VX-1036, but
//  its stamp, the stamp's value and the click's modifiers still lived in
//  `Features/Library` — so an edit to a Library-only file could silently
//  change the book's List (the VX-1036 ladder's R3-3). They moved here with
//  every name kept: `LibrarySortFace.RowStamp` is a typealias of
//  `CatalogRowStampFace`, and every call site and pin reads unchanged.
//
//  What moved, verbatim: the stamp's value (`CatalogRowStampFace`, née
//  `LibrarySortFace.RowStamp`), the stamp's face (`CatalogRowStamp`), and the
//  DEBUG words oracle the face writes (`CatalogStampOracle`, its two
//  recorders and their `View` doors — the card's flip door rides with the
//  oracle it registers in). The sort vocabulary itself (`LibrarySortFace` —
//  which stamp a row shows under which sort, `rowStamps(_:for:)`) and the
//  Notes card's pair (`CatalogCardStamps`) stay the Library's.
//
//  The WORDS themselves are `TimeStampFace`'s (core `Domain`) — one brain
//  for the Library's rows, the note masthead's stamp and 18d's facts line.
//

import Foundation
import SwiftUI
import VariorumCore

/// What a row's trailing stamp IS: the subject and the stored value
/// together, from the one hit the row is drawing.
///
/// Handed out as a pair rather than as two calls so a renderer cannot
/// pick the subject from one sort and the value from another — the
/// mismatch would read as a confident lie ("created today" over an edit
/// stamp), which is the worst failure a date face can have.
///
/// (Named `LibrarySortFace.RowStamp` until VX-1096; that name is a typealias
/// of this one.)
nonisolated struct CatalogRowStampFace: Equatable {
    let subject: TimeStampFace.Subject
    /// nil ⇒ this row has no such stamp (a book or block hit), and the
    /// face draws nothing.
    let stamp: String?
}

// MARK: - The row's stamp

/// A note row's muted trailing stamp: *edited today 1:33 AM* · *created
/// Sep 9* · *dated yesterday*, whichever the sort is about, with the whole
/// fact on hover.
///
/// Nothing is drawn when the row has no such stamp (a book or block hit, a
/// column that is not a stamp) — a face draws nothing rather than a lie.
/// `lineLimit(1)` beside `fixedSize` is load-bearing chrome law (P-8, the
/// wedged-window class).
struct CatalogRowStamp: View {
    let tokens: VoiceTokens
    /// The subject and its stored value, from `LibrarySortFace.rowStamp` —
    /// one value so the two can never disagree.
    let face: CatalogRowStampFace
    /// "now", for the relative rule (the `SidebarNoteBox` convention:
    /// defaulted here, injected by a pin so the pin holds the rule and not
    /// the machine's clock).
    var now: Date = Date()
    /// The DEBUG baseline probe, the `NoteTagsRow` convention: a prefix on
    /// the rows pinned for alignment (`LibraryRowAlignmentTests`), nil
    /// elsewhere — `baselineProbe` itself no-ops on a nil id.
    var baselineProbePrefix: String?
    var baselineProbeSpace: String = ""
    /// Which slot of the row this stamp is — `note.stamp` by default (the
    /// trailing one 18h shipped); the List row's beside-the-title day passes
    /// `date`, so the shipped alignment pin's `note.stamp` keeps meaning what
    /// it measured.
    var baselineProbeName: String = "stamp"
    /// The DEBUG words oracle: the note this stamp is about, and which slot
    /// it fills. Both nil off the pinned surfaces (KnownIssues row 53: an
    /// oracle is keyed by its SUBJECT, never global).
    var oracleKey: String?
    var oracleSlot: String = ""
    /// One clause appended to the tooltip where a click does something (the
    /// small card's flipping stamp) — the words are `LibrarySortFace`'s.
    var helpSuffix: String?

    var body: some View {
        if let words = TimeStampFace.stamp(face.subject, iso: face.stamp, now: now) {
            let whole = TimeStampFace.tooltip(face.subject, iso: face.stamp) ?? words
            Text(tokens.chromeLabel(words))
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
                .fixedSize()
                .help(helpSuffix.map { "\(whole) \u{2014} \($0)" } ?? whole)
                .baselineProbe(
                    baselineProbePrefix.map { "\($0).\(baselineProbeName)" },
                    in: baselineProbeSpace)
                .recordCatalogStamp(oracleKey, slot: oracleSlot, words: words)
        }
    }
}

// MARK: - The DEBUG words oracle (the `TakesCellChrome` pattern)

#if DEBUG
/// What a note row's time slots actually DREW, keyed by the note (row 53's
/// rule: an oracle keyed by its subject, never a global singleton), and what
/// a click on a small card's one stamp does. Idempotent across re-renders —
/// a slot writes its own words, so a body that runs twice records once.
@MainActor enum CatalogStampOracle {
    static var shown: [String: [String: String]] = [:]
    static var flip: [String: @MainActor () -> Void] = [:]

    /// **WHO wrote each slot** (13u4 UNIT S2 — `KnownIssuesAndTechDebt`
    /// row 51's second edge: *"`CatalogStampOracle.forget` on `onDisappear`
    /// where SwiftUI does not order a departing card's `onDisappear` before
    /// a successor's `onAppear` (a recycled card could leave its own slot
    /// empty)"*). SwiftUI's teardown order is not a thing a test can force,
    /// which is why the fix is structural rather than a wait: a registrant
    /// names itself, and `forget` clears only what that registrant still
    /// owns. A late teardown from the card it replaced is then a no-op
    /// instead of an empty slot under a drawn stamp.
    private static var owners: [String: [String: UUID]] = [:]
    private static var flipOwners: [String: UUID] = [:]

    static func record(_ key: String?, slot: String, words: String, owner: UUID) {
        guard let key, !slot.isEmpty else { return }
        shown[key, default: [:]][slot] = words
        owners[key, default: [:]][slot] = owner
    }

    /// Forget this note's slots — called before a pin's mount so a stale
    /// report cannot satisfy it. (The 17q ladder's R1-4: this used to claim
    /// the card called it on its way out; nothing did, and `shown` grew a
    /// row per note ever rendered. Each STAMP now forgets its own slot on
    /// `onDisappear` — `forget(_:slot:)` — and the flip door tears itself
    /// down the same way, so the oracle holds exactly what is on screen.)
    static func reset(_ key: String) {
        shown[key] = nil
        flip[key] = nil
        owners[key] = nil
        flipOwners[key] = nil
    }

    /// One stamp leaving the screen forgets its own slot — an arrangement
    /// swap or a slot standing down clears exactly its words and leaves the
    /// others (the 18h ladder's R3-10 hygiene, the half 17q missed) — **and
    /// only when it still OWNS that slot** (13u4 UNIT S2, row 51's second
    /// edge: a successor that has already recorded its own words keeps
    /// them).
    static func forget(_ key: String?, slot: String, owner: UUID) {
        guard let key, !slot.isEmpty, owners[key]?[slot] == owner else { return }
        shown[key]?[slot] = nil
        owners[key]?[slot] = nil
        if shown[key]?.isEmpty == true { shown[key] = nil }
        if owners[key]?.isEmpty == true { owners[key] = nil }
    }

    /// The small card's flip door, and its teardown — the same ownership
    /// rule, for the same reason: a recycled card must not unwire the door
    /// its successor just wired.
    static func registerFlip(
        _ key: String, owner: UUID, _ door: @escaping @MainActor () -> Void
    ) {
        flip[key] = door
        flipOwners[key] = owner
    }

    static func releaseFlip(_ key: String, owner: UUID) {
        guard flipOwners[key] == owner else { return }
        flip[key] = nil
        flipOwners[key] = nil
    }
}
#endif

#if DEBUG
/// The two DEBUG registrations are `ViewModifier`s rather than chained
/// closures for ONE reason (13u4 UNIT S2 — row 51's second edge): a
/// modifier can hold `@State`, and the token that says WHO is registering
/// has to be minted once per view identity. A chained `onAppear` has
/// nowhere to keep one.
private struct CatalogStampRecorder: ViewModifier {
    let key: String?
    let slot: String
    let words: String
    @State private var owner = UUID()

    func body(content: Content) -> some View {
        content
            .onAppear { CatalogStampOracle.record(key, slot: slot, words: words, owner: owner) }
            .onChange(of: words) { _, new in
                CatalogStampOracle.record(key, slot: slot, words: new, owner: owner)
            }
            .onDisappear { CatalogStampOracle.forget(key, slot: slot, owner: owner) }
    }
}

private struct CatalogStampFlipDoor: ViewModifier {
    let postID: String
    let flip: @MainActor () -> Void
    @State private var owner = UUID()

    func body(content: Content) -> some View {
        content
            .onAppear { CatalogStampOracle.registerFlip(postID, owner: owner, flip) }
            .onDisappear { CatalogStampOracle.releaseFlip(postID, owner: owner) }
    }
}
#endif

extension View {
    /// The DEBUG words-oracle write (a no-op outside DEBUG, and on any stamp
    /// that was given no key).
    @ViewBuilder
    func recordCatalogStamp(_ key: String?, slot: String, words: String) -> some View {
        #if DEBUG
        modifier(CatalogStampRecorder(key: key, slot: slot, words: words))
        #else
        self
        #endif
    }

    /// The DEBUG flip door (a no-op outside DEBUG): a pin clicks the small
    /// card's stamp the way `MastheadStamp`'s pin clicks the masthead's.
    @ViewBuilder
    func catalogStampFlipDoor(
        _ postID: String, _ flip: @escaping @MainActor () -> Void
    ) -> some View {
        #if DEBUG
        modifier(CatalogStampFlipDoor(postID: postID, flip: flip))
        #else
        self
        #endif
    }
}
