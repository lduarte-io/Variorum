//
//  BookLanes.swift
//  Variorum
//
//  VX-1037 — the lanes FACES (the VX-1085 run, batch 4; the design record
//  `notes/plans/vx-1036-organizing-inside-a-book.md` §4f over §4d over §4b
//  L-1…L-10; her rulings R-1036-3…6, -31, -32, -41).
//
//  A laned gathering's surfaces draw what the ONE order home already resolved
//  (`Queries.assembleReading` — each entry's `laneIndex` and `alsoLanes`, the
//  page grouped lane by lane, the unfiled trailing): this brain never decides
//  where a note files, it only lays the resolved entries under the lanes'
//  headings (`Queries.gatheringLanes` — every lane, the EMPTY ones too, whose
//  heading the entries cannot carry). Pure, pinned.
//
//  A lane heading lives in the CHAPTER-ANCHOR namespace under a key no section
//  id can take (`lane-N` — section ids are UUIDs), so every road that lands,
//  follows or names a chapter — the chapter reveal, the viewed follower, the
//  navigator's mark, the position words — takes a lane the same way.
//

import Foundation
import SwiftUI
import VariorumCore

nonisolated enum BookLanes {
    // MARK: - The lane's key in the chapter namespace

    static let keyPrefix = "lane-"

    /// The key a lane heading answers to where a chapter's section id would
    /// stand (`Row.chapterAnchor(key)`, the viewed pair's `sectionID`, the
    /// navigator row's scroll identity).
    static func key(_ index: Int) -> String { keyPrefix + String(index) }

    /// The lane a key names (nil for a real chapter's section id).
    static func index(ofKey key: String) -> Int? {
        guard key.hasPrefix(keyPrefix) else { return nil }
        return Int(key.dropFirst(keyPrefix.count))
    }

    // MARK: - The groups (L-1, L-4, L-9)

    /// One heading's notes: a lane (every one, the empty ones too — R-1036-41)
    /// or, `lane == nil`, the trailing "unfiled" group.
    struct Group: Equatable, Sendable {
        let lane: Queries.LaneHeading?
        let entries: [Queries.ReadingEntry]

        /// The heading's key in the chapter namespace (nil for unfiled).
        var key: String? { lane.map { BookLanes.key($0.index) } }
    }

    /// **The page under its lanes**: every lane in lane order, each with the
    /// notes the assembly filed under it in the page's own order; then the
    /// unfiled, only while it holds a note (L-9). An entry whose lane names no
    /// heading here — the lane set changing under the page, the two
    /// observations a beat apart — files unfiled for that beat, never dropped.
    static func grouped(
        entries: [Queries.ReadingEntry], lanes: [Queries.LaneHeading]
    ) -> [Group] {
        let known = Set(lanes.map(\.index))
        var byLane: [Int: [Queries.ReadingEntry]] = [:]
        var unfiled: [Queries.ReadingEntry] = []
        for entry in entries {
            if let index = entry.laneIndex, known.contains(index) {
                byLane[index, default: []].append(entry)
            } else {
                unfiled.append(entry)
            }
        }
        var groups = lanes.map { Group(lane: $0, entries: byLane[$0.index] ?? []) }
        if !unfiled.isEmpty { groups.append(Group(lane: nil, entries: unfiled)) }
        return groups
    }

    /// **Book and Read's sections** (L-4: "a lane opens a section as a chapter
    /// does"; an empty lane is skipped there): each lane HOLDING notes as a
    /// display section named for the lane and keyed in the chapter namespace,
    /// the unfiled as the chapterless group. The sections are DISPLAY values
    /// for the read-only surfaces' own grouping (their headings, their
    /// openings, their anchors) — never a row, never handed to a chapter act.
    static func readGroups(
        entries: [Queries.ReadingEntry], lanes: [Queries.LaneHeading], readingID: String
    ) -> [(section: ReadingSection?, entries: [Queries.ReadingEntry])] {
        grouped(entries: entries, lanes: lanes).compactMap { group in
            guard let lane = group.lane else { return (nil, group.entries) }
            guard !group.entries.isEmpty else { return nil }
            return (displaySection(lane, readingID: readingID), group.entries)
        }
    }

    /// A lane as the read-only surfaces' grouping value (`readGroups`).
    static func displaySection(_ lane: Queries.LaneHeading, readingID: String) -> ReadingSection {
        ReadingSection(
            id: key(lane.index), readingId: readingID, name: lane.name,
            position: key(lane.index), createdAt: .distantPast, updatedAt: .distantPast)
    }

    // MARK: - The general doors' lane (L-7)

    /// **The lane a general mint door fills on a laned gathering** (L-7: "the
    /// gathering's general '+ new note' makes the note in the lane of the note
    /// she is on; with none, as today"): that note's lane as the assembly filed
    /// it; nil — no note, a note not on the page, an UNFILED note — is the
    /// shipped mint.
    static func mintLane(onNote postID: String?, entries: [Queries.ReadingEntry]) -> Int? {
        guard let postID else { return nil }
        return entries.first { $0.postID == postID }?.laneIndex
    }

    // MARK: - "also:" (L-5, R-1036-6)

    /// The LATER lanes a note also matches, by name, in lane order — the
    /// assembly's own `alsoLanes`, named by the headings read.
    static func alsoNames(
        _ entry: Queries.ReadingEntry, lanes: [Queries.LaneHeading]
    ) -> [String] {
        entry.alsoLanes.compactMap { index in lanes.first { $0.index == index }?.name }
    }

    /// The one quiet mark — "also: thursday", "also: thursday, friday" — nil
    /// when the note matches no later lane. Never drawn twice: a note files
    /// once (first lane wins) and wears this once.
    static func alsoLine(_ names: [String]) -> String? {
        names.isEmpty ? nil : "also: " + names.joined(separator: ", ")
    }
}

// MARK: - The faces' words (sentence case; no word capitalised for emphasis)

/// The lanes faces' words — one home (the receipts and the confirm that every
/// platform could speak are `LaneMoveCopy`'s, in the shared refusal home).
nonisolated enum BookLanesCopy {
    /// A lane heading's hover on the Outline's page (a chapter heading's twin).
    static let headingHelp = "Put this lane at the top of the page"
    /// A navigator lane row's hover.
    static let navigatorRowHelp = "Show this lane"
    /// `.moveNoteToLane`'s verb (the menu's "Move to Lane ▸") and its note.
    static let moveVerb = "Move to Lane"
    static let moveUnavailableNote =
        "Move to Lane moves a note between a gathering's lanes \u{2014} right-click a note in a gathering that has lanes."
    /// The Move to Lane ▸ menu's row for the trailing group.
    static let unfiledRow = "unfiled"
    /// `.newNoteInLane`'s verb and note; the heading door's word (the
    /// chapter's own).
    static let mintVerb = "New Note in This Lane"
    static let mintUnavailableNote =
        "A note is made in a lane from that lane\u{2019}s \u{201C}+\u{201D} \u{2014} its heading, its navigator row or its list heading."
    static let mintWord = "+ new note"
    /// The lane "+"'s hover — what the note will wear and where it lands, or
    /// why there can't be one (the planner's own words).
    static func mintHelp(_ face: GatheringMintFace?, lane: String) -> String {
        guard let face else { return "A new note made in \(lane)" }
        if let blocker = face.blocker { return blocker.reason }
        let tags = face.tagPaths.map { "#\($0)" }.joined(separator: " ")
        switch (face.tagPaths.isEmpty, face.star) {
        case (false, false): return "A new note tagged \(tags), in \(lane)"
        case (false, true): return "A new note tagged \(tags) and starred, in \(lane)"
        case (true, true): return "A new note, starred, in \(lane)"
        case (true, false): return "A new note in \(lane)"
        }
    }
    /// The "also:" mark's hover — why the note files where it does.
    static let alsoHelp = "This note also matches these lanes \u{2014} it files under the first one in lane order"
}

// MARK: - The lane move's door (L-6, R-1036-31/-32/-41)

/// **THE LANE MOVE, AS A DOOR** — one act behind every renderer (Move to
/// Lane ▸ on the note-title menus and the Index row's ⋯, a drag under another
/// lane's heading on the navigator, the page or the List): it runs
/// `Operations.moveNoteToLane` (the destination's tags on, the source lane's
/// off, ONE ⌥⌘Z entry "Move to Lane"), speaks the receipt naming the tags,
/// and where the destination leaves out a tag the note wears it ASKS first,
/// naming the tag (R-1036-32): her yes re-runs the act allowing exactly
/// those tags, her no changes nothing. A refusal is the planner's own reason
/// through the one table (`OpsRefusalCopy`). Owned by the book's structure
/// model (Move to Chapter's `structure.assign` precedent), its own type so
/// that model does not grow (P-9). It also holds the drag in flight, so a
/// heading under the cursor lights only where the move can work (the
/// false-offer rule — the Bookcase's `headerDropLights` idiom): the dragged
/// note is recorded where its payload is made, and the planner is read for
/// that ONE note over the gathering's lanes (∝ the lanes, P1).
@MainActor
@Observable
final class LaneMoveDoor {
    @ObservationIgnored let session: AppSession
    let readingID: String

    init(session: AppSession, readingID: String) {
        self.session = session
        self.readingID = readingID
    }

    /// The R-1036-32 ask while it is up (an alert cannot hang off a menu item
    /// or a drop; the book hosts it — `.laneMoveAsk`).
    struct Ask: Identifiable, Equatable {
        let id = UUID()
        let postID: String
        let destination: GatheringLanes.Destination
        let sentence: String
        let tagIDs: [String]
    }

    var ask: Ask?

    /// The note being dragged, and the destinations its move can work for
    /// (read once, when the drag begins; empty until the read lands).
    @ObservationIgnored private(set) var dragged: String?
    private(set) var lit: Set<GatheringLanes.Destination> = []
    @ObservationIgnored private var lightRead: Task<Void, Never>?

    /// The drag's payload (`BookStructureModel.BookDrag.post`), and the record
    /// of it — SwiftUI evaluates a drag's payload when the drag BEGINS, so this
    /// is where the targets learn what is in flight. `destinations` are the
    /// gathering's lanes and the trailing group, read for this note alone.
    func beginDrag(_ postID: String, destinations: [GatheringLanes.Destination]) -> String {
        let payload = BookStructureModel.BookDrag.post(postID).payload
        guard dragged != postID else { return payload }
        dragged = postID
        lit = []
        lightRead?.cancel()
        guard !destinations.isEmpty else { return payload }
        let readingID = readingID
        lightRead = Task { [weak self, session] in
            let lit = (try? await session.database.read { db in
                Set(try destinations.filter { destination in
                    if case .plan? = try Queries.laneMoveOutcome(
                        db, readingID: readingID, postID: postID, to: destination) { return true }
                    return false
                })
            }) ?? []
            guard let self, !Task.isCancelled, self.dragged == postID else { return }
            self.lit = lit
        }
        return payload
    }

    /// Whether a target for `destination` lights for the note in flight (only
    /// a `.plan` — a move that can work, the R-1036-32 ask included). A drag
    /// that is not a lane move (nothing recorded) lights nothing.
    func lights(_ destination: GatheringLanes.Destination) -> Bool {
        dragged != nil && lit.contains(destination)
    }

    /// A drop landed: the flight is over. (A cancelled drag leaves its record
    /// until the next drag overwrites it — SwiftUI gives no drag-ended signal;
    /// the record is read only while a target is under the cursor.)
    func endDrag() {
        dragged = nil
        lit = []
        lightRead?.cancel()
        lightRead = nil
    }

    /// **The act.** `laneName` is the destination as the face names it (nil —
    /// the trailing group). `quietIfThere`: a drop onto the lane the note is
    /// already in stays a quiet nothing (the drop's "already satisfied" rule);
    /// a menu row that did nothing says so.
    func move(
        _ postID: String, to destination: GatheringLanes.Destination, laneName: String?,
        allowing: Set<String> = [], quietIfThere: Bool = false
    ) async {
        let readingID = readingID
        do {
            let move = try await session.runner.run { ops in
                try ops.moveNoteToLane(postID, in: readingID, to: destination, allowRemoving: allowing)
            }
            if move.alreadyThere {
                if !quietIfThere { session.status.refuse(LaneMoveCopy.alreadyThere(lane: laneName)) }
                return
            }
            session.status.receipt(LaneMoveCopy.moved(
                lane: move.laneName ?? laneName, added: move.addedPaths, removed: move.removedPaths))
        } catch OperationError.laneMoveRemovesTags(_, _, let tagIDs) {
            // R-1036-32 — ask first, naming the tags (their paths, read now).
            let paths = (try? await session.database.read { db in
                try Queries.tagPaths(db, ids: tagIDs)
            }) ?? [:]
            ask = Ask(
                postID: postID, destination: destination,
                sentence: LaneMoveCopy.asksFirst(lane: laneName, removing: tagIDs.compactMap { paths[$0] }),
                tagIDs: tagIDs)
        } catch {
            session.status.refuse(OpsRefusalCopy.message(for: error))
        }
    }

    /// Her yes: the same act, allowing exactly the tags the ask named.
    func confirm(_ ask: Ask, laneName: String?) async {
        self.ask = nil
        await move(ask.postID, to: ask.destination, laneName: laneName, allowing: Set(ask.tagIDs))
    }
}

// MARK: - The drop targets and drag sources (L-6)

/// **A lane heading's drop** (the navigator's row, the page's heading, the
/// List's heading, and the trailing group's): the drop goes to the book's one
/// dispatcher (`BookStructureModel.acceptDrop`), and the heading wears the
/// drop bar only while `lit` — targeted AND the move can work for the note in
/// flight (the false-offer rule). `enabled` false leaves the view untouched
/// (a book's, or a gathering's without lanes).
struct LaneDropTarget: ViewModifier {
    let tokens: VoiceTokens
    var enabled = true
    let lit: Bool
    let accept: ([String]) -> Bool
    let targeted: (Bool) -> Void

    @ViewBuilder
    func body(content: Content) -> some View {
        if enabled {
            content
                .dropDestination(for: String.self) { items, _ in accept(items) } isTargeted: { targeted($0) }
                .overlay(alignment: .top) {
                    if lit {
                        Rectangle().fill(tokens.ring).frame(height: 2)
                    }
                }
        } else {
            content
        }
    }
}

/// **A List row's drag** in a laned gathering (mockup-3 frame 9b — "the drop
/// is the same retag as the Outline's"): the row drags its note with the
/// payload that records it in flight (`BookStructureModel.postDragPayload`).
/// Elsewhere the List's rows stay as they ship — no drag.
struct LaneDragSource: ViewModifier {
    let enabled: Bool
    let payload: () -> String

    @ViewBuilder
    func body(content: Content) -> some View {
        if enabled {
            content.draggable(payload())
        } else {
            content
        }
    }
}

// MARK: - The ask's host (R-1036-32)

extension View {
    /// Hosts the lane move's ask on the book (an alert cannot hang off a menu
    /// item or a drop): "Moving to tuesday takes #done off." — her yes moves
    /// and takes the named tags off (the same act, allowing exactly them), her
    /// no changes nothing.
    func laneMoveAsk(
        _ door: LaneMoveDoor, laneName: @escaping (GatheringLanes.Destination) -> String?
    ) -> some View {
        alert(
            door.ask?.sentence ?? "",
            isPresented: Binding(
                get: { door.ask != nil },
                set: { if !$0 { door.ask = nil } }),
            presenting: door.ask
        ) { ask in
            Button(LaneMoveCopy.askYes) {
                Task { await door.confirm(ask, laneName: laneName(ask.destination)) }
            }
            Button(LaneMoveCopy.askNo, role: .cancel) { door.ask = nil }
        }
    }
}

// MARK: - A new note in a lane (L-7, N-1)

/// **A lane's own "+"** — the page heading's "+ new note", the List heading's,
/// and the navigator row's faint "+" (`compact`): a new note born wearing what
/// the gathering's rule AND the lane's need, landed in that lane live with the
/// caret in it (the book's one mint act — `.newNoteInLane`). ALWAYS drawn
/// (the gathering mint door's idiom, R-VX214-3): where the two rules cannot
/// both hold — an earlier lane would catch the note, a lane NOT the gathering
/// contradicts — it greys, and its hover says why in the planner's own words
/// (`GatheringMint.Blocker.reason`, the op's refusal too).
struct LaneMintDoor: View {
    let tokens: VoiceTokens
    let word: String
    let lane: Queries.LaneHeading
    let face: GatheringMintFace?
    var compact = false
    let act: () -> Void

    var body: some View {
        let ready = face != nil && face?.blocker == nil
        Button(action: act) {
            Text(compact ? word : tokens.chromeLabel(word))
                .font(tokens.small)
                .foregroundStyle(ready ? (compact ? tokens.faint : tokens.muted) : tokens.faint)
                .lineLimit(1)
                .fixedSize()
                .frame(width: compact ? BookNavigatorLayout.chapterDoorRoom : nil, alignment: .center)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!ready)
        .opacity(ready ? 1 : 0.6)
        .help(BookLanesCopy.mintHelp(face, lane: lane.name))
    }
}
