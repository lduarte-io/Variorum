//
//  StarsModel.swift
//  Variorum (Mac)
//
//  Phase 13f, W4 — STARS (her sitting ruling, round 3: *"stars = a synced
//  `setting` list + a Starred sidebar section … up to 5 notes or books,
//  star/unstar via context menu + ⌘K, section at the sidebar's top"*; the
//  cap went 5 → 15 at her #112(b) ruling and was RETIRED at VX-643, her
//  2026-10-28 word — the section scrolls, and there is no count to meet).
//
//  A star is STORE state, not window state — it is synced, it outlives the
//  session, and both windows show the same list. So unlike the Open strip
//  (which hangs off the window's `WorkspaceModel`) this model observes the
//  core's starred union — the synced `setting` list plus every book starred
//  by its own `reading.starred` column — as Starred in the sidebar shows it
//  standing in her wing (`Queries.sidebarStarred`: this wing's, or every
//  wing's taking part, by her Starred choice — VX-1087) beside the
//  store-wide star set every star door answers from, and writes through the
//  runner. Every DECISION is the core's (`Operations.setStarred`'s order
//  and self-heal; which rows show); this holds the observed list, hands the
//  surfaces one door value, and speaks the operations layer's real refusal
//  (P-2).
//

import Foundation
import GRDB  // AsyncValueObservation iteration
import Observation
import SwiftUI
import VariorumCore

@MainActor
@Observable
final class StarsModel {
    @ObservationIgnored let session: AppSession

    /// The rows Starred shows, in her one star order, already filtered to
    /// LIVE targets by the core's read rule — so a deleted note's star simply
    /// is not here. Each row says the wing its thing lives in.
    private(set) var items: [Queries.StarredItem] = []
    /// The wing the rows were read standing in — what tells the standing
    /// wing's rows (the normal ★) from another wing's (its colour). Set with
    /// the rows, so a face never pairs a new wing with the old list.
    private(set) var standing = ""
    /// Every live star in the store, every wing's — what a star door answers
    /// from, so a row of a note starred in a wing the list does not show says
    /// Unstar and un-stars it. Set with the rows.
    private(set) var starredTargets: Set<StarTarget> = []
    private(set) var lastError: String?

    init(session: AppSession) {
        self.session = session
    }

    /// Held: Starred as the sidebar shows it, standing in her wing — ∝ the
    /// stars she keeps, never the corpus (VX-643's P1 check, `StarsP1Tests`,
    /// `StarredAcrossWingsTests`; the Open list's class — a list of her own
    /// deliberate acts, scrolling in its window of 7). The one read holds
    /// her Starred choice and each wing's switch beside the stars, so a choice
    /// flipped here or on another device, or a star arriving by sync, redraws
    /// the list; the shell restarts this task when the wing switches.
    func start() async {
        let wing = session.wing.currentID
        do {
            for try await value in session.database.observe({ db in
                try Queries.sidebarStars(db, standing: wing)
            }) {
                standing = wing
                items = value.shown
                starredTargets = value.starred
            }
        } catch is CancellationError {
        } catch {
            lastError = String(describing: error)
        }
    }

    /// The wing a row's thing lives in when that is ANOTHER wing than the one
    /// the list was read standing in; nil for the standing wing's rows.
    func otherWing(of item: Queries.StarredItem) -> String? {
        StarredRowFace.otherWing(item, standing: standing)
    }

    /// The notes Starred shows — what "Hide starred notes from Open" keeps out
    /// of Open: a note is hidden there only while its row is in Starred as
    /// shown (VX-589's display filter, `SidebarLayout.OpenListStarredFilter`).
    var shownNoteIDs: [String] {
        items.filter { $0.target.kind == .post }.map(\.target.id)
    }

    /// Whether a thing is starred in the store — never whether Starred shows
    /// it (`shownNoteIDs` is that).
    func isStarred(_ target: StarTarget) -> Bool {
        starredTargets.contains(target)
    }

    /// Star or un-star, and SPEAK whatever the operations layer answers
    /// (P-2 — a target deleted under her press refuses in words; no count
    /// refuses since VX-643).
    func toggle(_ target: StarTarget) async {
        let starred = isStarred(target)
        do {
            try await session.runner.run { ops in
                try ops.setStarred(target, starred: !starred)
            }
            lastError = nil
        } catch {
            lastError = OpsRefusalCopy.message(for: error)
            session.status.refuse(OpsRefusalCopy.message(for: error))
        }
    }

    /// The names the section renders, in the shape the app's ONE naming
    /// brain takes (`WorkspaceNaming.label`) — so a starred untitled note
    /// reads "Untitled" exactly as it does in the Open strip and the back
    /// chip, and no second fallback exists to drift from it.
    var titles: [String: String] {
        var out: [String: String] = [:]
        for item in items {
            if let name = item.name { out[item.target.id] = name }
        }
        return out
    }
}

// MARK: - The door (one value, every surface)

/// The star door as a row surface sees it: is this thing starred, and
/// toggle it. ONE value threaded to the four surfaces that render the door
/// (the Open strip, the Library catalog, the Pool, the shelf's book rows),
/// so the word on the menu item is derived in exactly one place and cannot
/// drift between them.
@MainActor
struct StarDoor {
    let isStarred: (StarTarget) -> Bool
    let toggle: (StarTarget) -> Void

    /// "Star" / "Unstar" — a state-dependent label derived from the
    /// registry-declared act, the `undoMenuTitle(for:)` shape. The registry
    /// declares the ACT once ("Toggle Star", which is what ⌘K types); a row
    /// says which direction it would go, because on a row that is the only
    /// legible wording.
    func title(for target: StarTarget) -> String {
        StarCopy.rowTitle(starred: isStarred(target))
    }
}

// MARK: - Vocabulary + the pure target rule

nonisolated enum StarCopy {
    /// The registry's ONE verb (menu title, ⌘K row).
    static let verb = "Toggle Star"
    static let starRow = "Star"
    static let unstarRow = "Unstar"
    static let sectionHeader = "Starred"
    /// The section's own glyph, and the row's un-star button.
    static let glyph = "\u{2605}"

    static func rowTitle(starred: Bool) -> String { starred ? unstarRow : starRow }

    /// What ⌘K answers where nothing starrable is open. The shelf, the
    /// library, the pool and the recovery surface are places, not things.
    static let unavailableNote =
        "Open a note or a book to star it — a star points at one of those, "
        + "and the Starred list sits at the top of the sidebar."

    static let rowHelp = "Un-star this — it leaves the Starred list; nothing else changes."

    /// Another wing's row's ★, hovered: its wing first — the row dot's own
    /// words (P-1086-A-4) — then the door.
    static func rowHelp(inWing wing: String) -> String {
        WingCopy.rowDotLabel(wing) + "\n" + rowHelp
    }

    /// …and read by VoiceOver: the star, and its wing.
    static func rowLabel(inWing wing: String) -> String {
        glyph + " " + WingCopy.rowDotLabel(wing)
    }
}

/// **Starred's row face across wings** (VX-1087; R-1036-25, P-1086-A-4): the
/// standing wing's rows wear the normal ★; another wing's ★ wears that wing's
/// colour, and its hover and VoiceOver name the wing. Nothing else on the row
/// says the wing — no name, no dot.
@MainActor
enum StarredRowFace {
    /// The row's wing when it is not the standing one.
    nonisolated static func otherWing(_ item: Queries.StarredItem, standing: String) -> String? {
        guard let wing = item.wingID, wing != standing else { return nil }
        return wing
    }

    /// The ★'s ink: `tokens.star`, or another wing's colour through the token
    /// layer (`TagColorInk`). With no wings model (a harness mount) every
    /// row wears the normal star.
    static func ink(
        _ item: Queries.StarredItem, standing: String, wings: WingsModel?,
        tokens: VoiceTokens, dark: Bool
    ) -> Color {
        guard let wing = otherWing(item, standing: standing), let wings else { return tokens.star }
        return TagColorInk.color(wings.color(of: wing), dark: dark)
    }

    /// The ★'s hover.
    static func help(_ item: Queries.StarredItem, standing: String, wings: WingsModel?) -> String {
        guard let wing = otherWing(item, standing: standing), let wings else { return StarCopy.rowHelp }
        return StarCopy.rowHelp(inWing: wings.name(of: wing))
    }

    /// What VoiceOver reads for another wing's ★ (nil: the standing wing's
    /// row keeps the star's own label).
    static func accessibilityLabel(
        _ item: Queries.StarredItem, standing: String, wings: WingsModel?
    ) -> String? {
        guard let wing = otherWing(item, standing: standing), let wings else { return nil }
        return StarCopy.rowLabel(inWing: wings.name(of: wing))
    }
}

/// WHAT ⌘K STARS: the thing the focused pane is showing, or nothing.
///
/// Pure, and separate from the model, for the reason `MembershipChip.ascend`
/// is a named call: the palette's target is a RULE, and a rule inside a
/// closure is a rule no test can keep.
nonisolated enum StarTargeting {
    static func target(for selection: SidebarSelection?) -> StarTarget? {
        switch selection {
        case .post(let id): return .post(id)
        case .reading(let id): return .reading(id)
        // A place is not a thing you can star — and neither is a scraps
        // container (the Open strip's notes-only scope, round 7.2, applied
        // to the same question).
        case .shelf, .library, .poolPosts, .blocks, .archived, .recovery, .pool, .tag, nil:
            return nil
        // VX-440 batch 1: a saved moment is not a thing you star — it is its
        // note's past (star the note).
        case .noteVersion:
            return nil
        }
    }

    /// The mirror: where a starred row navigates to. The Starred rows are
    /// ordinary tagged List rows, so this is what their tag carries.
    static func selection(for target: StarTarget) -> SidebarSelection {
        switch target.kind {
        case .post: return .post(target.id)
        case .reading: return .reading(target.id)
        }
    }
}
