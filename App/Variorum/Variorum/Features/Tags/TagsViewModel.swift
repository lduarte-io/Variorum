//
//  TagsViewModel.swift
//  Variorum
//
//  Tag management (Phase 10 Step 5 — brief item 3): the hierarchical
//  taxonomy's CRUD faces over the Phase 2 operations. Chrome only — the
//  operations layer enforces name validity, path uniqueness, and the
//  subtree rewrite (`renameTag`); refusals surface as messages, never
//  silence (the 9d fire-and-speak posture).
//

import Foundation
import GRDB // AsyncValueObservation iteration
import Observation
import VariorumCore

@MainActor
@Observable
final class TagsViewModel {
    @ObservationIgnored private let session: AppSession

    private(set) var tags: [Tag] = []
    /// **VX-1109 — the listed vocabulary's colours** (`TagColorBook`), built
    /// once per delivery in `adopt` and handed to every pill in the window
    /// (RootView's `\.tagColorBook`), so a colour chosen in Settings reaches
    /// the one-shot rows (the Library's, the Pool's) with no re-read. It moves
    /// only when a colour or the vocabulary does — never on a keystroke (the
    /// observation reads `tag` and `wing` alone).
    private(set) var colorBook = TagColorBook.empty
    /// **VX-838 (the VX-828 run, batch E; R-828-2) — the wing `tags` IS**: its
    /// id and its display name, adopted with the list from ONE read, so a
    /// face naming the wing ("Tags — in ‹wing›", Settings ▸ Tags' header) can
    /// never name a wing other than the one listed — and a rename of that
    /// wing re-titles it live (the read watches the `wing` table too).
    private(set) var shownWing = ShownWing(id: "", name: WingWords.home)
    private(set) var lastError: String?

    nonisolated struct ShownWing: Equatable, Sendable {
        let id: String
        let name: String
    }

    /// One read's answer: the wing's vocabulary and the wing's name.
    nonisolated struct Listing: Equatable, Sendable {
        let tags: [Tag]
        let wingName: String
    }

    init(session: AppSession) {
        self.session = session
    }

    /// Runs for the view's lifetime. The taxonomy is author-scale metadata
    /// (cost ∝ tag count — the unbounded pool/tray precedent).
    ///
    /// 13i-d U5: the CURRENT WING's vocabulary (R-13ia-1 — tags are per-wing),
    /// read ONCE at the start: the wing is fixed for this run, so **every host
    /// keys its task on the wing** (`.task(id: session.wing.currentID)`) and a
    /// switch restarts it. RootView always did; Settings ▸ Tags did not — a
    /// plain `.task` ran once per window, pinned to the wing at open (VX-838,
    /// her "my settings tab stays stale on the tags for the previous wing").
    func start() async {
        let wingID = session.wing.currentID
        do {
            for try await value in session.database.observe({ db in
                Listing(
                    tags: try Queries.allTags(db, wingID: wingID),
                    wingName: try Queries.wingName(db, id: wingID, home: WingWords.home)
                        ?? WingWords.home)
            }) {
                adopt(value.tags, wing: ShownWing(id: wingID, name: value.wingName))
            }
        } catch is CancellationError {
        } catch {
            lastError = String(describing: error)
        }
    }

    /// Internal so tests drive the listing deterministically. `wing` nil keeps
    /// the shown wing (the older pins' road).
    ///
    /// VX-889: a listing of ANOTHER wing clears the gathering checks in the
    /// same adopt that moves `shownWing` — a check is never carried onto
    /// another wing's same-path twin. A re-list of the SAME wing (a new tag,
    /// the wing renamed) keeps them.
    func adopt(_ new: [Tag], wing: ShownWing? = nil) {
        tags = new
        let book = TagColorBook(new)
        if book != colorBook { colorBook = book }
        if let wing {
            listedWingID = wing.id
            if wing != shownWing {
                if wing.id != shownWing.id { gatheringChecks = [] }
                shownWing = wing
            }
        }
    }

    /// The wing a listing has named, once one has landed (nil for a model no
    /// listing has reached — a host that only mints).
    @ObservationIgnored private var listedWingID: String?

    /// Indent depth for the tree presentation (path components below root).
    func depth(of tag: Tag) -> Int {
        tag.path.reduce(0) { $0 + ($1 == "/" ? 1 : 0) }
    }

    /// A root tag is born in the wing this model LISTS — the list she is
    /// looking at, even in a switch's gesture window, before the new list
    /// lands (VX-960) — or, where no listing has landed, the current wing; a
    /// child in its parent's (the op's own rule).
    func createTag(parentID: String?, name: String) async {
        let wing = parentID == nil ? (listedWingID ?? session.wing.currentID) : nil
        await run { ops in _ = try ops.createTag(parent: parentID, name: name, wingID: wing) }
    }

    func renameTag(_ id: String, to newName: String) async {
        await run { ops in try ops.renameTag(id, newName: newName) }
    }

    /// **Settings ▸ Tags' colour door** (VX-1150): one tag ROW's
    /// colour (never its subtree) through `Operations.setTagColor`. No-op
    /// guarded on the canonical stored string, the op's own guard spelled once
    /// more here so a pick of the colour it already wears never reaches the
    /// runner; no undo entry (the door puts it back). A refusal (the tag died
    /// under the popover) speaks through `lastError`, the pane's line.
    func setTagColor(_ id: String, _ color: TagColorChoice?) async {
        if let tag = tags.first(where: { $0.id == id }), tag.color == color?.stored { return }
        await run { ops in try ops.setTagColor(id, color) }
    }

    /// Deletes the tag AND its subtree (the op's contract); the per-tag
    /// trigger tombstones applications.
    func deleteTag(_ id: String) async {
        await run { ops in try ops.deleteTag(id) }
    }

    // MARK: - VX-889 — Make a Gathering… (the VX-913 run, B2)

    /// **The boxes checked for Make a Gathering…** — PATHS of the vocabulary
    /// listed (`tags`, the shown wing's). Held here beside the list and its
    /// wing, so the request below can pair them with the wing they were
    /// checked in.
    private(set) var gatheringChecks: Set<String> = []

    func setGatheringCheck(_ path: String, _ on: Bool) {
        if on { gatheringChecks.insert(path) } else { gatheringChecks.remove(path) }
    }

    /// **What the pane's door hands the sheet, SNAPSHOTTED at the press**:
    /// the checked paths and the wing whose vocabulary they are (`shownWing`
    /// — the wing the list IS). ONE value names the wing for the sheet's name
    /// guard and its mint (`PromoteTagsSheet.mint`).
    nonisolated struct GatheringRequest: Identifiable, Equatable, Sendable {
        let wingID: String
        let paths: [String]
        var id: String { ([wingID] + paths).joined(separator: "\n") }
    }

    /// The request at the door's press — nil while nothing is checked (the
    /// door is greyed then).
    func gatheringRequest() -> GatheringRequest? {
        gatheringChecks.isEmpty
            ? nil
            : GatheringRequest(wingID: shownWing.id, paths: gatheringChecks.sorted())
    }

    // MARK: - VX-840 — the unused-tags sweep (the VX-828 run, batch E)

    /// **The shown wing's UNUSED tags, live** — every tag of the wing vx-809's
    /// brain calls unworn (`Queries.unusedTags`; a Trash-held wearer keeps a
    /// tag in use, P-828-3), path order. Settings ▸ Tags' door counts it and
    /// its sheet lists it. Held only while the pane is up (its own keyed task);
    /// the observation's region never wakes on a keystroke (P1).
    private(set) var unused: [Tag] = []

    /// **The wing `unused` lists** — set with each delivery, so until a
    /// switch's new listing lands it still names the wing of the tags listed
    /// (the app's current wing has already moved). nil before any listing has
    /// landed. A row's own `wingId` is no stand-in: Home's listing also holds
    /// a dangling wing's tags, whose stored wing is the dead one.
    @ObservationIgnored private(set) var unusedWingID: String?

    /// Runs while the pane shows, keyed on the wing like `start()` — the wing
    /// is read once, so the host restarts it on a switch.
    func startUnused() async {
        let wingID = session.wing.currentID
        do {
            for try await value in session.database.observeUnusedTags(wingID: wingID) {
                unusedWingID = wingID
                if value != unused { unused = value }
            }
        } catch is CancellationError {
        } catch {
            lastError = String(describing: error)
        }
    }

    /// **The lanes the sweep's tags are named by** (VX-1157) — one read of
    /// `wingID`'s lanes, taken when the sheet opens (a snapshot, like its
    /// boxes). The pane hands the wing its boxes were listed in
    /// (`unusedWingID`, taken at the same press), so the lines and the boxes
    /// name one wing even in a switch's gap. A failed read names no lane and
    /// says so on the pane's line.
    func laneTagUses(wingID: String) async -> [Queries.LaneTagUse] {
        do {
            return try await session.database.read { try Queries.laneTagUses($0, wingID: wingID) }
        } catch {
            lastError = Self.message(error)
            return []
        }
    }

    /// **The sweep's act** — `Operations.deleteUnusedTags` (ONE write, ONE
    /// stamp, ONE "Delete Unused Tags" entry; confirmed ∩ still-unused inside
    /// the write). Answers how many tags went — 0 when a race left nothing to
    /// take (nothing was written) — or nil when the act threw (`lastError`
    /// holds the operations layer's words). The pane speaks the outcome.
    func deleteUnusedTags(_ ids: [String]) async -> Int? {
        do {
            let taken = try await session.runner.run { ops in try ops.deleteUnusedTags(ids) }
            lastError = nil
            return taken.count
        } catch {
            lastError = Self.message(error)
            return nil
        }
    }

    private func run(_ body: @escaping @Sendable (Operations) throws -> Void) async {
        do {
            try await session.runner.run(body)
            lastError = nil
        } catch {
            lastError = Self.message(error)
        }
    }

    /// Refusal copy for every tag face: the tag faces' own sentences (a bad
    /// name, a duplicate path, a tag gone), and every other operations-layer
    /// refusal in the shared table's words — the Mac's own arms first, else
    /// the table, else the Mac's shipped last resort (the phone's plain
    /// sentence stays off the Mac; `VM62MacRefusalWordsPinTests`).
    static func message(_ error: Error) -> String {
        // A failure that is no operations refusal speaks the Mac's own words
        // for it where they exist, else the shared plain fallback, its raw
        // detail going to the log — never the error's text on a face
        // (VX-1196).
        guard let op = error as? OperationError else {
            return OpsRefusalCopy.macWords(for: error) ?? OpsRefusalCopy.sentence(for: error, roads: .mac)
        }
        switch op {
        case .invalidTagName:
            return "Tag names can't be empty or contain “/”."
        case .duplicateTagPath(let path):
            return "A tag named “\(path)” already exists."
        case .tagNotFound:
            return "That tag no longer exists."
        default:
            return OpsRefusalCopy.macWords(for: op) ?? OpsRefusalCopy.message(for: op, roads: .mac)
        }
    }
}

/// The per-post tag editor (apply/remove — brief item 3's application
/// half): every toggle is exactly one Phase 2 operation.
@MainActor
@Observable
final class TagAssignmentViewModel {
    @ObservationIgnored private let session: AppSession
    let postID: String

    private(set) var allTags: [Tag] = []
    private(set) var appliedTagIDs: Set<String> = []
    private(set) var lastError: String?

    init(session: AppSession, postID: String) {
        self.session = session
        self.postID = postID
    }

    /// One-shot load (the sheet is short-lived; a live observation would be
    /// ceremony for a modal).
    func load() async {
        do {
            // 13i-d U5: the NOTE's own wing's vocabulary (a tag of another
            // wing does not exist in this note's library).
            let (tags, applied) = try await session.database.read { [postID] db in
                (try Queries.allTags(
                    db, wingID: try Queries.effectiveWing(db, ofPost: postID) ?? ""),
                 try Queries.postTags(db, postID: postID))
            }
            allTags = tags
            appliedTagIDs = Set(applied.map(\.id))
        } catch {
            lastError = String(describing: error)
        }
    }

    func isApplied(_ tagID: String) -> Bool {
        appliedTagIDs.contains(tagID)
    }

    /// 13b Stage 3, 3D (N24 — her words: "I want to be able to freely type
    /// tags in to a book, not just have to select from already created
    /// tags"): TYPE-TO-CREATE. A typed path ("life/goals/2024") walks the
    /// live taxonomy for its deepest existing prefix, creates the missing
    /// remainder through the EXISTING taxonomy ops (`createTag` per
    /// segment — the subtree path stays the op layer's), and applies the
    /// LEAF to the post — all in ONE serialized runner turn, so a racing
    /// duplicate refuses through the op's own guard. Already-applied
    /// leaves no-op politely. Returns the leaf's path on success (the
    /// field clears on it).
    ///
    /// **THE RULE ITSELF NOW LIVES IN `Shared/TypedTagPath.swift`** (13u4
    /// UNIT C1 — the KnownIssues forked-brains row's touch rule: *"any Mac
    /// phase touching one of these brains hoists it THEN"*, and the fix is
    /// always a HOIST, never a patch). It was mirrored onto the phone at
    /// the parity round's C3 and was therefore living twice; both platforms
    /// consume the one brain now. What stays HERE is exactly what belongs
    /// to this face: the sheet's re-sync and the Mac's own refusal copy.
    @discardableResult
    func applyTypedPath(_ raw: String) async -> String? {
        switch await TypedTagPath.apply(raw, toPost: postID, session: session) {
        case .nothingTyped:
            lastError = TypedTagPath.emptyMessage
            return nil
        case .refused(let error):
            lastError = TagsViewModel.message(error)
            return nil
        case .applied(let leafPath):
            await load()  // re-sync the sheet's rows (the new tag + check)
            lastError = nil
            return leafPath
        }
    }

    /// Apply or remove — exactly the Phase 2 op, then re-sync local state.
    func toggle(_ tagID: String) async {
        do {
            let post = postID
            if isApplied(tagID) {
                try await session.runner.run { ops in
                    try ops.removeTag(tagID, fromPost: post)
                }
                appliedTagIDs.remove(tagID)
            } else {
                try await session.runner.run { ops in
                    _ = try ops.applyTag(tagID, toPost: post)
                }
                appliedTagIDs.insert(tagID)
            }
            lastError = nil
        } catch {
            lastError = TagsViewModel.message(error)
        }
    }
}
