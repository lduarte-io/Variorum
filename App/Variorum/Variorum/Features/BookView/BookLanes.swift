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

    // MARK: - The room under an empty lane's heading (VX-1146)

    /// The air a heading stands under on the Outline's page — a chapter
    /// heading's, a lane heading's and "unfiled"'s alike.
    static let headingAir: CGFloat = 28

    /// **Whose drop the room under an EMPTY lane's heading takes, on the
    /// Outline's page.** The lane move is "a drag under another lane's
    /// heading"; under a lane holding notes that room is its notes, each a
    /// target for its lane. Under an EMPTY lane the room is the next heading's
    /// air (or, at the page's end, nothing), so that air takes the EMPTY lane's
    /// drop, and a page that ends on an empty lane draws a room of the same
    /// height after it. Pure, over the one row source.
    struct EmptyLaneRooms: Equatable {
        /// Per heading row (a lane's, "unfiled"'s): the empty lane right above
        /// it, whose drop the heading's air takes.
        var airAbove: [String: Queries.LaneHeading] = [:]
        /// The empty lane the page ends on — the end room's.
        var end: Queries.LaneHeading?
    }

    static func emptyLaneRooms(rows: [BookOutlineRows.Row]) -> EmptyLaneRooms {
        var rooms = EmptyLaneRooms()
        // The lane whose heading is the row just above, while it holds no note.
        var emptyAbove: Queries.LaneHeading?
        for row in rows {
            switch row {
            case .lane(let lane):
                if let emptyAbove { rooms.airAbove[row.id] = emptyAbove }
                emptyAbove = lane
            case .unfiledHeading:
                if let emptyAbove { rooms.airAbove[row.id] = emptyAbove }
                emptyAbove = nil
            case .chapter, .tagHeading, .note:
                emptyAbove = nil
            }
        }
        rooms.end = emptyAbove
        return rooms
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

    /// **The face a general mint door wears** (ladder round 1, O-F2 — P-2: a
    /// door wears the face of the act its press runs). On a laned gathering the
    /// general doors mint into the lane of the note she is on (`mintLane`), so
    /// they wear THAT lane's face (`structure.laneMints` — greyed with its words
    /// where that lane cannot take a note); with no lane resolved — no lanes, no
    /// note, an unfiled note — the gathering's own face, the shipped mint's.
    static func generalMintFace(
        lane: Int?, laneMints: [Int: GatheringMintFace], gathering: GatheringMintFace?
    ) -> GatheringMintFace? {
        guard let lane, let face = laneMints[lane] else { return gathering }
        return face
    }

    // MARK: - "also:" (L-5, R-1036-6)

    /// The LATER lanes a note also matches, by name, in lane order — the
    /// assembly's own `alsoLanes`, named by the headings read.
    static func alsoNames(
        _ entry: Queries.ReadingEntry, lanes: [Queries.LaneHeading]
    ) -> [String] {
        entry.alsoLanes.compactMap { index in lanes.first { $0.index == index }?.name }
    }

    /// **A one-tag lane's tag** (VX-1109 — her R-1085-4: the colour shows on
    /// "lane headings whose lane is a one-tag lane"): the tag a lane's rule is
    /// exactly (`.tag(id)` — the lane that "reads as its tag", L-1), whatever
    /// she named it; nil for any longer rule. Its headings wear that tag's
    /// chosen colour (`TagChipTint.chosen(tagID:)`).
    static func oneTagID(_ lane: GatheringLanes.Lane) -> String? {
        if case .tag(let id) = lane.rule { return id }
        return nil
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
    // L-8 — making and changing lanes (the verbs are the registry's; Title
    // Case as every menu item in the app; their receipts sentence case).
    static let renameVerb = "Rename Lane\u{2026}"
    static let editRuleVerb = "Edit Rule\u{2026}"
    static let moveUpVerb = "Move Up"
    static let moveDownVerb = "Move Down"
    static let removeVerb = "Remove Lane"
    static let addVerb = "Add Lane"
    static let familyVerb = "A Lane for Each Tag Under\u{2026}"
    static let editNote = "Lanes are made and changed in the gathering\u{2019}s settings, or on a lane heading\u{2019}s right-click."
    /// The settings sheet's words (sentence case).
    static let section = "Lanes"
    static let none = "No lanes \u{2014} the notes stand in one run."
    static let editDoor = "edit\u{2026}"
    static let removeDoor = "remove"
    static let addDoor = "+ add lane"
    static let familyDoor = "a lane for each tag under\u{2026}"
    static let aRuleRow = "a rule\u{2026}"
    static let renameTitle = "Rename lane"
    static let renameField = "Name"
    static let renameConfirm = "Rename"
    static let cancel = "Cancel"
    /// A lanes list's grip (Gathering Settings, New Gathering): a row drags
    /// into another place.
    static let dragHelp = "Drag to put this lane in another place"
    /// A lane row: "‹name› — ‹the rule as a sentence›".
    static func row(name: String, rule: String) -> String { "\(name) \u{2014} \(rule)" }
    /// The same row as runs: the rule's tag terms carry their tags, and the
    /// NAME carries `nameTag` — a one-tag lane's tag, the colour its headings
    /// wear (P-1151-B4-1); joined, they are `row`.
    static func rowRuns(name: String, nameTag: TagRef?, rule: [TagWordsRun]) -> [TagWordsRun] {
        [TagWordsRun(text: name, tag: nameTag), .words(" \u{2014} ")] + rule
    }
    static func removedLane(_ name: String) -> String {
        "Removed the lane \u{201C}\(name)\u{201D} \u{2014} no note was untagged."
    }
    static func addedFamily(count: Int, family: String) -> String {
        "Added \(count) \(count == 1 ? "lane" : "lanes"), one for each tag under #\(family)."
    }
    /// New Gathering's quick path chip.
    static func quickPathChip(on: Bool) -> String { on ? "a lane for each tag: on" : "a lane for each tag: off" }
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
        guard dragged != postID else {
            #if DEBUG
            LaneDropTrace.note("begin \(LaneDropTrace.short(postID)) kept lit=\(lit.count)")
            #endif
            return payload
        }
        #if DEBUG
        LaneDropTrace.note("begin \(LaneDropTrace.short(postID)) fresh (was \(dragged.map(LaneDropTrace.short) ?? "-"))")
        #endif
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
            guard let self, !Task.isCancelled, self.dragged == postID else {
                #if DEBUG
                LaneDropTrace.note("lit \(LaneDropTrace.short(postID)) dropped (stale)")
                #endif
                return
            }
            self.lit = lit
            #if DEBUG
            LaneDropTrace.note("lit \(LaneDropTrace.short(postID)) \(lit.map(LaneDropTrace.destination).sorted())")
            #endif
        }
        return payload
    }

    /// Whether a target for `destination` lights for the note in flight (only
    /// a `.plan` — a move that can work, the R-1036-32 ask included). A drag
    /// that is not a lane move (nothing recorded) lights nothing.
    func lights(_ destination: GatheringLanes.Destination) -> Bool {
        dragged != nil && lit.contains(destination)
    }

    /// The flight is over: a drop landed, or the drag's session ended
    /// (`BookStructureModel.dragEnded`, the source's `onDragSessionUpdated`).
    func endDrag() {
        #if DEBUG
        LaneDropTrace.note("end drag \(dragged.map(LaneDropTrace.short) ?? "-")")
        #endif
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
                #if DEBUG
                LaneDropTrace.note("move \(LaneDropTrace.short(postID)) → \(LaneDropTrace.destination(destination)): already there")
                #endif
                if !quietIfThere { session.status.refuse(LaneMoveCopy.alreadyThere(lane: laneName)) }
                return
            }
            #if DEBUG
            LaneDropTrace.note("move \(LaneDropTrace.short(postID)) → \(LaneDropTrace.destination(destination)): moved")
            #endif
            session.status.receipt(LaneMoveCopy.moved(
                lane: move.laneName ?? laneName, added: move.addedPaths, removed: move.removedPaths))
        } catch OperationError.laneMoveRemovesTags(_, _, let tagIDs) {
            #if DEBUG
            LaneDropTrace.note("move \(LaneDropTrace.short(postID)) → \(LaneDropTrace.destination(destination)): asks")
            #endif
            // R-1036-32 — ask first, naming the tags (their paths, read now).
            let paths = (try? await session.database.read { db in
                try Queries.tagPaths(db, ids: tagIDs)
            }) ?? [:]
            ask = Ask(
                postID: postID, destination: destination,
                sentence: LaneMoveCopy.asksFirst(lane: laneName, removing: tagIDs.compactMap { paths[$0] }),
                tagIDs: tagIDs)
        } catch {
            #if DEBUG
            LaneDropTrace.note("move \(LaneDropTrace.short(postID)) → \(LaneDropTrace.destination(destination)): refused")
            #endif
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

/// **A book page's drop target** — a lane heading's (the navigator's row, the
/// page's heading, the List's heading, and the trailing group's — and the room
/// under an EMPTY lane's heading, `EmptyLaneRooms`), a chapter heading's (the
/// page's heading and the navigator's row), a note's row (a page card or open
/// note's header, a navigator row) and a chaptered book's end zone: the drop
/// goes to the book's one dispatcher (`BookStructureModel.acceptDrop`), and the
/// target wears the drop line only while `lit` — where the drop would act for
/// the thing in flight (the false-offer rule; in a book, `BookDropLine` says
/// where the line stands). Its hit area is its whole frame, never its
/// glyphs: a host that draws no background (List's heading at rest) takes the
/// drop across its row (VX-1146). `enabled` false leaves the view untouched
/// (a List heading that takes no drop).
///
/// **The lit line stands under the name of the lane or chapter the drop moves
/// the note into** (`LineSeat`; R-1151-12, R-1233-13): a heading target that
/// reaches up into the air above it would otherwise draw its line under the
/// previous group's last note, where it reads as that group's end. A chapter
/// in flight lands before its heading, and its line stands there.
struct LaneDropTarget: ViewModifier {
    /// Where the lit line draws.
    enum LineSeat: Equatable {
        /// A heading: its name is the target's last line, so the line hangs
        /// from the target's foot, below it.
        case underName
        /// A room under an EMPTY lane's heading: its top already stands just
        /// under that lane's name, so the line hangs from the room's top,
        /// inside it.
        case roomTop
        /// A chapter heading under a CHAPTER in flight: the chapter lands
        /// before this heading, so the line stands at the top of the heading's
        /// reach — the gap after the previous chapter (R19's insertion bar).
        case beforeHeading
        /// A note's row, or a book's end zone: the thing lands right above
        /// it, so the line stands at the target's top edge.
        case aboveRow

        /// The edge the line hangs from.
        var alignment: Alignment { self == .underName ? .bottom : .top }
    }

    let tokens: VoiceTokens
    var enabled = true
    let lit: Bool
    let accept: ([BookDragToken]) -> Bool
    let targeted: (Bool) -> Void
    var line: LineSeat = .underName
    /// How far below its seat's edge the line draws — a target that reaches
    /// up over the gap above it (a book's end zone) draws its line where the
    /// gap ends, as a heading's does.
    var lineInset: CGFloat = 0
    /// Where this target stands, for the DEBUG drop-region oracle
    /// (`LaneDropProbe`); nil records nothing.
    var probe: LaneDropSite? = nil

    #if DEBUG
    /// The target's name in the live drop trace (`LaneDropTrace`).
    /// A lane key or a room's name as it stands (`lane-2`, `air-lane-3`); a
    /// row's or a chapter's id shortened.
    private var traceName: String {
        guard let probe else { return "target" }
        let name: String
        if probe.name.hasPrefix("row-") {
            name = "row-" + LaneDropTrace.short(String(probe.name.dropFirst(4)))
        } else if probe.name.hasPrefix("note-") {
            name = "note-" + LaneDropTrace.short(String(probe.name.dropFirst(5)))
        } else if probe.name.count > 20 {
            name = "chapter-" + LaneDropTrace.short(probe.name)
        } else {
            name = probe.name
        }
        return probe.face.rawValue + "/" + name
    }
    #endif

    @ViewBuilder
    func body(content: Content) -> some View {
        if enabled {
            content
                .contentShape(Rectangle())
                // The book's own drags only (`BookDragToken`): no other
                // drag in the app — a lens block, a Library row, a file's
                // text — ever lights a book's target.
                .dropDestination(for: BookDragToken.self) { dragged, _ in
                    let accepted = accept(dragged)
                    #if DEBUG
                    LaneDropTrace.note("drop \(traceName) \(LaneDropTrace.payload(dragged.map(\.payload))) → \(accepted)")
                    #endif
                    return accepted
                } isTargeted: { on in
                    #if DEBUG
                    LaneDropTrace.note("hover \(traceName) \(on ? "on" : "off")")
                    #endif
                    targeted(on)
                }
                .overlay(alignment: line.alignment) {
                    if lit {
                        Rectangle().fill(tokens.ring).frame(height: 2)
                            .laneDropLineProbe(probe)
                            .padding(.top, lineInset)
                            // A ZERO-HEIGHT frame on the seat's edge, its content
                            // top-aligned: the line hangs DOWN from that edge —
                            // under a heading, just under the name, clear of its
                            // descenders. (An explicit `alignmentGuide` inside
                            // this overlay's conditional content did not take:
                            // the line drew inside the foot, pinned red by
                            // `LaneDropLineTests`.)
                            .frame(height: 0, alignment: .top)
                            .allowsHitTesting(false)
                    }
                }
                .laneDropProbe(probe, accept: accept, targeted: targeted)
        } else {
            content
        }
    }
}

/// **Where a lane drop target stands** — its book, its face, its own name
/// there (a heading's key; a room's own name) and what a drop on it means to
/// the one dispatcher. Read only by the DEBUG oracle (`LaneDropProbe`).
struct LaneDropSite: Equatable {
    enum Face: String, Equatable, Sendable { case page, navigator, list }
    let readingID: String
    let face: Face
    let name: String
    let site: BookStructureModel.PostDropSite

    /// A note row's name in a book (a page card or open note's header, a
    /// navigator row).
    static func noteName(_ postID: String) -> String { "note-" + postID }
    /// A chaptered book's end zone (the page's and the navigator's).
    static let endName = "end"
    /// A chaptered book's "unfiled" heading (its line only: it takes no drop).
    static let unfiledHeadingName = "unfiled-heading"
}

extension View {
    /// The DEBUG drop-region oracle's recorder (`LaneDropProbe`); nothing in
    /// a Release build.
    @ViewBuilder
    func laneDropProbe(
        _ site: LaneDropSite?, accept: @escaping ([BookDragToken]) -> Bool,
        targeted: @escaping (Bool) -> Void
    ) -> some View {
        #if DEBUG
        if let site {
            modifier(LaneDropProbeRecorder(site: site, accept: accept, targeted: targeted))
        } else {
            self
        }
        #else
        self
        #endif
    }

    /// The DEBUG recorder of where a target's LIT line draws
    /// (`LaneDropProbe.line`); nothing in a Release build.
    @ViewBuilder
    func laneDropLineProbe(_ site: LaneDropSite?) -> some View {
        #if DEBUG
        if let site {
            modifier(LaneDropLineRecorder(site: site))
        } else {
            self
        }
        #else
        self
        #endif
    }
}

#if DEBUG
/// **WHERE EACH LANE DROP TARGET STANDS, AS A TEST ORACLE.** A SwiftUI
/// `dropDestination` cannot be driven by a synthetic drag in this host (no
/// fake dragging info reaches it), so a pin asks the next best facts: which
/// target's frame holds a point on the face, what a drop there means, the
/// target's own drop act — the closure the real drop would call — its hover
/// act (the closure a drag's arrival and departure call), and where its lit
/// line draws while it is lit. Frames are in the window's SwiftUI space
/// (`.global`), comparable within one face.
@MainActor
enum LaneDropProbe {
    struct Region {
        let site: LaneDropSite
        var frame: CGRect
        let accept: ([BookDragToken]) -> Bool
        let targeted: (Bool) -> Void
    }

    /// Keyed by the target's site AND its view's own token, so a target's
    /// view leaving never withdraws the view that replaced it.
    private static var store = OwnedRegistrations<String, Region>()
    /// The lit lines standing now, keyed as the targets are.
    private static var lines = OwnedRegistrations<String, (site: LaneDropSite, frame: CGRect)>()

    static func key(_ site: LaneDropSite, _ token: UUID) -> String {
        "\(site.readingID)|\(site.face.rawValue)|\(site.name)|\(token)"
    }

    /// Every target standing on `face` of `readingID`'s book.
    static func regions(_ readingID: String, _ face: LaneDropSite.Face) -> [Region] {
        store.current.values.filter { $0.site.readingID == readingID && $0.site.face == face }
    }

    /// The target named `name` on that face, if it stands.
    static func region(_ readingID: String, _ face: LaneDropSite.Face, named name: String) -> Region? {
        regions(readingID, face).first { $0.site.name == name }
    }

    /// The target whose frame holds `point` on that face (the smallest, were
    /// two ever to overlap); nil where no target stands.
    static func region(at point: CGPoint, _ readingID: String, _ face: LaneDropSite.Face) -> Region? {
        regions(readingID, face)
            .filter { $0.frame.contains(point) }
            .min { $0.frame.width * $0.frame.height < $1.frame.width * $1.frame.height }
    }

    /// The lit line of the target named `name` on that face, while it draws.
    static func line(_ readingID: String, _ face: LaneDropSite.Face, named name: String) -> CGRect? {
        lines.current.values.first {
            $0.site.readingID == readingID && $0.site.face == face && $0.site.name == name
        }?.frame
    }

    static func record(
        _ site: LaneDropSite, token: UUID, frame: CGRect,
        accept: @escaping ([BookDragToken]) -> Bool, targeted: @escaping (Bool) -> Void, owner: UUID
    ) {
        store.publish(
            Region(site: site, frame: frame, accept: accept, targeted: targeted),
            for: key(site, token), owner: owner)
    }

    static func withdraw(_ site: LaneDropSite, token: UUID, owner: UUID) {
        store.withdraw(key(site, token), owner: owner)
    }

    static func recordLine(_ site: LaneDropSite, token: UUID, frame: CGRect, owner: UUID) {
        lines.publish((site, frame), for: key(site, token), owner: owner)
    }

    static func withdrawLine(_ site: LaneDropSite, token: UUID, owner: UUID) {
        lines.withdraw(key(site, token), owner: owner)
    }

    /// A `BookView` leaving: its own targets and lines only.
    static func release(owner: UUID) {
        store.release(owner: owner)
        lines.release(owner: owner)
    }

    /// A pin's door, unconditional.
    static func forgetAll() {
        store.forgetAll()
        lines.forgetAll()
    }
}

private struct LaneDropProbeRecorder: ViewModifier {
    let site: LaneDropSite
    let accept: ([BookDragToken]) -> Bool
    let targeted: (Bool) -> Void
    @Environment(\.debugOracleOwner) private var owner
    @State private var token = UUID()

    func body(content: Content) -> some View {
        let owner = owner ?? DebugOracleOwner.unowned
        content
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { [token] frame in
                LaneDropProbe.record(
                    site, token: token, frame: frame, accept: accept, targeted: targeted, owner: owner)
            }
            .onDisappear { LaneDropProbe.withdraw(site, token: token, owner: owner) }
    }
}

private struct LaneDropLineRecorder: ViewModifier {
    let site: LaneDropSite
    @Environment(\.debugOracleOwner) private var owner
    @State private var token = UUID()

    func body(content: Content) -> some View {
        let owner = owner ?? DebugOracleOwner.unowned
        content
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { [token] frame in
                LaneDropProbe.recordLine(site, token: token, frame: frame, owner: owner)
            }
            .onDisappear { LaneDropProbe.withdrawLine(site, token: token, owner: owner) }
    }
}
#endif

/// **A List row's drag** in a laned gathering (mockup-3 frame 9b — "the drop
/// is the same retag as the Outline's"): the row drags its note with the
/// payload that records it in flight (`BookStructureModel.postDragPayload`).
/// Elsewhere the List's rows stay as they ship — no drag.
struct LaneDragSource: ViewModifier {
    let enabled: Bool
    let payload: () -> BookDragToken
    /// The drag's session ended (`BookStructureModel.dragEnded`).
    let ended: @MainActor () -> Void

    @ViewBuilder
    func body(content: Content) -> some View {
        if enabled {
            content.bookDrag(payload(), ended: ended)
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

// MARK: - Making and changing lanes (L-8)

/// **The lane set's edits, pure** (L-8: reorder, rename, remove, add a one-tag
/// lane, the "a lane for each tag under ‹family›" quick start, and New
/// Gathering's quick path). Each answers the WHOLE new set (the column holds
/// the ordered set whole — L-2; `setGatheringLanes` writes it), nil where the
/// edit would change nothing (a door that cannot act is not drawn — P-2).
/// Removing a lane never untags (the standing law for rules — the lanes are
/// display and order only).
nonisolated enum GatheringLaneEdits {
    static func renamed(_ lanes: [GatheringLanes.Lane], at index: Int, to name: String) -> [GatheringLanes.Lane]? {
        guard lanes.indices.contains(index) else { return nil }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        var new = lanes
        new[index].name = trimmed.isEmpty ? nil : trimmed
        return new == lanes ? nil : new
    }

    /// **Rename Lane…'s field** (ladder round 1, O-F5 — B4-6's idiom): the
    /// text it opens with is HER name only (empty for an unnamed lane), and the
    /// lane's display name is the placeholder — so an unedited Rename writes
    /// nothing and a one-tag lane keeps reading as its tag (L-1), following a
    /// later rename of the tag.
    static func renameField(_ lane: Queries.LaneHeading) -> (text: String, placeholder: String) {
        (lane.lane.name ?? "", lane.name)
    }

    /// Move Up / Move Down — nil at the edge (the reorder lists' one rule,
    /// `ReorderGaps`).
    static func moved(_ lanes: [GatheringLanes.Lane], at index: Int, up: Bool) -> [GatheringLanes.Lane]? {
        ReorderGaps.moved(lanes, at: index, up: up)
    }

    /// The settings sheet's drag: `index` lands before `before` (nil — last);
    /// nil where the set would read the same (`ReorderGaps.moved`, the
    /// reorder lists' one rule).
    static func moved(
        _ lanes: [GatheringLanes.Lane], from index: Int, before: Int?
    ) -> [GatheringLanes.Lane]? {
        guard let new = ReorderGaps.moved(lanes, from: index, before: before), new != lanes else { return nil }
        return new
    }

    static func removed(_ lanes: [GatheringLanes.Lane], at index: Int) -> [GatheringLanes.Lane]? {
        guard lanes.indices.contains(index) else { return nil }
        var new = lanes
        new.remove(at: index)
        return new
    }

    /// "+ add lane"'s quick path — a one-tag lane, name unset (it reads as its
    /// tag — L-1); nil when that one-tag lane is already there.
    static func appendingTagLane(
        _ lanes: [GatheringLanes.Lane], tagID: String, survivors: [String: String] = [:]
    ) -> [GatheringLanes.Lane]? {
        guard !lanes.contains(where: { hasOneTagLane($0, for: tagID, survivors: survivors) }) else { return nil }
        return lanes + [GatheringLanes.Lane(rule: .tag(tagID))]
    }

    /// "a lane for each tag under ‹family›" — a one-tag lane per child, in the
    /// order given, skipping children that already have one; nil when none
    /// would be added. Appended to the set as STORED.
    static func appendingFamily(
        _ lanes: [GatheringLanes.Lane], childTagIDs: [String], survivors: [String: String] = [:]
    ) -> [GatheringLanes.Lane]? {
        let fresh = childTagIDs.filter { id in
            !lanes.contains { hasOneTagLane($0, for: id, survivors: survivors) }
        }
        guard !fresh.isEmpty else { return nil }
        return lanes + fresh.map { GatheringLanes.Lane(rule: .tag($0)) }
    }

    /// A one-tag lane already files by `tagID` — its stored id, or a copy a
    /// sync fold retired whose survivor it is (`survivors`: stored id → live
    /// root, `BookSettingsModel.tagRoots`; VX-1335).
    static func hasOneTagLane(
        _ lane: GatheringLanes.Lane, for tagID: String, survivors: [String: String]
    ) -> Bool {
        guard case .tag(let id) = lane.rule else { return false }
        return (survivors[id] ?? id) == tagID
    }

    /// **What "+ add lane" offers** (ladder round 1, O-F4 — P-2, AppSpec §12: a
    /// door that cannot act is not drawn): the wing's tags, in the order given,
    /// less every tag whose one-tag lane is already there (its press would
    /// change nothing — `appendingTagLane` answers nil).
    static func addableTags(
        _ tags: [VariorumCore.Tag], lanes: [GatheringLanes.Lane], survivors: [String: String] = [:]
    ) -> [VariorumCore.Tag] {
        tags.filter { appendingTagLane(lanes, tagID: $0.id, survivors: survivors) != nil }
    }

    /// **What "a lane for each tag under…" offers** (O-F4): each tag with
    /// children, in the order given, with the children it would add — offered
    /// only while some child has no lane yet (`appendingFamily` answers nil
    /// once every child has one, so its row is not drawn).
    static func addableFamilies(
        _ tags: [VariorumCore.Tag], lanes: [GatheringLanes.Lane], survivors: [String: String] = [:]
    ) -> [(family: VariorumCore.Tag, children: [String])] {
        tags.compactMap { family in
            let children = tags.filter { $0.parentId == family.id }.map(\.id)
            guard !children.isEmpty, appendingFamily(lanes, childTagIDs: children, survivors: survivors) != nil
            else { return nil }
            return (family, children)
        }
    }

    /// **New Gathering's quick path**: a rule of two or more tags,
    /// picked in order — all of them or any of them — offers one lane per tag
    /// in that order: the tags' ids; nil for any other rule (the offer is not
    /// drawn). A lane per tag needs "any of these" (R-1151-14), which the
    /// offer's press switches to (`RuleEditorModel.turnLanePerTag`).
    static func quickPathTagIDs(_ term: RuleTerm?) -> [String]? {
        let terms: [RuleTerm]
        switch term {
        case .or(let group)?, .and(let group)?: terms = group
        default: return nil
        }
        guard terms.count >= 2 else { return nil }
        let ids = terms.compactMap { term -> String? in
            if case .tag(let id) = term, !id.isEmpty { return id }
            return nil
        }
        return ids.count == terms.count ? ids : nil
    }

    /// **New Gathering's lanes in her order** (VX-1275): the ids of `order`
    /// still picked, in her order, then every picked id she has not placed,
    /// in the order picked — so a tag picked or dropped after she arranged
    /// the list keeps the rest where she put them. A permutation of `picked`
    /// (picked ids are distinct — one term per tag).
    static func arranged(_ picked: [String], order: [String]) -> [String] {
        let kept = order.filter(picked.contains)
        return kept + picked.filter { !kept.contains($0) }
    }

    /// A lane rule asks for a NAME when made (L-8 item 4, PROVISIONAL): any
    /// rule but a single tag (a one-tag lane reads as its tag).
    static func asksForName(_ term: RuleTerm?) -> Bool {
        guard let term else { return false }
        if case .tag = term { return false }
        return true
    }
}

/// **The lane set's acts** (L-8) — each writes the whole new set through
/// `setGatheringLanes` (undo-less, her door's class — the rule editor Save's;
/// the Lanes section's rows are hers to put back), and speaks a receipt where
/// one says something the page does not.
extension BookStructureModel {
    /// The stored lanes, in order (what an edit starts from).
    var laneValues: [GatheringLanes.Lane] { lanes.map(\.lane) }

    func writeLanes(_ new: [GatheringLanes.Lane]?, receipt: String? = nil) async {
        guard let new else { return }
        let readingID = readingID
        do {
            try await session.runner.run { ops in try ops.setGatheringLanes(readingID, lanes: new) }
            if let receipt { session.status.receipt(receipt) }
        } catch {
            session.status.refuse(OpsRefusalCopy.message(for: error))
        }
    }

    func renameLane(_ index: Int, to name: String) async {
        await writeLanes(GatheringLaneEdits.renamed(laneValues, at: index, to: name))
    }

    func moveLane(_ index: Int, up: Bool) async {
        await writeLanes(GatheringLaneEdits.moved(laneValues, at: index, up: up))
    }

    func moveLane(_ index: Int, before target: Int?) async {
        await writeLanes(GatheringLaneEdits.moved(laneValues, from: index, before: target))
    }

    func removeLane(_ index: Int) async {
        let name = lanes.first { $0.index == index }?.name ?? ""
        await writeLanes(
            GatheringLaneEdits.removed(laneValues, at: index),
            receipt: BookLanesCopy.removedLane(name))
    }

    func addTagLane(_ tagID: String) async {
        await writeLanes(GatheringLaneEdits.appendingTagLane(laneValues, tagID: tagID))
    }

    func addLanesForFamily(_ childTagIDs: [String], family: String) async {
        guard let new = GatheringLaneEdits.appendingFamily(laneValues, childTagIDs: childTagIDs) else { return }
        await writeLanes(new, receipt: BookLanesCopy.addedFamily(count: new.count - laneValues.count, family: family))
    }
}
