//
//  BookListView.swift
//  Variorum (Mac)
//
//  **VX-1084 — the book's List mode** (the VX-1036 run, batch 3). Her words
//  (sitting 2): *"the library already has a nice setup for looking what notes
//  are present and being able to add tags. maybe we just need to bring this
//  library esque view into book somehow?"* — then R-1036-29 ("List as a fifth
//  mode") and R-1036-38 ("List is rows only; outline is the cards"). The face
//  is the round-2 mockup's frame 9 (9a the weekly gathering, 9c a chaptered
//  book).
//
//  What lives here (P-9 — the List's own concerns, never more of the book's
//  view model):
//  - `BookListRows` (its own file) — the List's groups, PURE: the Outline's own row assembly
//    (`BookOutlineRows` — chapters in order, empty ones kept, "unfiled" last;
//    a gathering's tag-path headings) regrouped under headings with counts.
//    The ENTRIES are the book's (`BookViewModel.entries`): its order — the
//    dial's look or the book's own, pinned notes floating within their chapter
//    — its members only, its 300-note window. Nothing is re-decided here.
//  - `BookListModel` — the rows' edited stamps: ONE held read over the
//    window's notes (`Queries.noteEditedStamps`), and only while List shows.
//  - `BookListView` — the face: the Library's own List face and note row
//    (`LibraryListFace`, `CatalogNoteLine` — one shared row, never a copy, in
//    `Core/Views`), on the Library's lazy-column engine (rows realized ∝ the
//    viewport — P1/P3), the headings with their counts and the chapter's own
//    "+ new note" (the declared `.newNoteInChapter`, handed in by the book).
//
//  NOT taken from the Library (BL-2): its search field (the book's 🔍
//  stays), its scope and view pickers, its own sort (the book's dial governs).
//

import GRDB
import SwiftUI
import VariorumCore

// (The rows' pure assembly, `BookListRows`, is its own file — `BookListRows.swift`.)

// MARK: - The rows' stamps (the List's one held read)

@MainActor
@Observable
final class BookListModel {
    /// Each listed note's EDITED stamp (stored ISO), by note id — the
    /// Library row's own stamp (`COALESCE(last_touched_at, created_at)`).
    private(set) var edited: [String: String] = [:]

    /// The read, HELD while the List shows (its `.task(id:)` runs it and
    /// cancels it when the window's notes change or the List leaves). ∝ the
    /// window's notes. The note-id lookup is by TEXT key, so the observation's
    /// region is the `container` table's selected columns — a write to ANY
    /// note wakes it, not only to the listed ones (the VX-1036 ladder's R3-5);
    /// each wake re-reads only the window, and an unchanged answer is dropped
    /// (`adopt`). A keystroke in another pane moves a stamp — that is the
    /// point of the stamp.
    func track(session: AppSession, postIDs: [String]) async {
        guard !postIDs.isEmpty else {
            adopt([:])
            return
        }
        do {
            for try await stamps in session.database.observe({ db in
                try Queries.noteEditedStamps(db, noteIDs: postIDs)
            }) {
                adopt(stamps)
            }
        } catch {
            // Cancellation (the window moved, the List left) or a refusal: the
            // stamps in hand stay until the next read.
        }
    }

    /// Internal so a pin drives it by hand. A superseded read's late delivery
    /// never lands.
    func adopt(_ stamps: [String: String]) {
        guard !Task.isCancelled else { return }
        if stamps != edited { edited = stamps }
    }

    /// **VX-1105 — the panel beside the List is open** (the Library's info
    /// panel, `BookListPanel.swift`): a row click opens it on the List's
    /// selection (`selectRow(_:on:)`), its Close closes it and keeps the
    /// selection, leaving List closes it, and it closes itself when it has
    /// nothing to show (`BookListPanel.staysOpen`).
    private(set) var panelOpen = false

    func openPanel() { if !panelOpen { panelOpen = true } }
    func closePanel() { if panelOpen { panelOpen = false } }

    // MARK: VX-1108 — the rows' AI marks

    /// **Who reaches each listed note now** (the ONE shared icon on the
    /// List's rows — her words: *"in the library view it should show which
    /// items in the book have the AI mark"*): `Queries.mcpNoteReaches` over the
    /// window's notes — the List's rows, the book's 300-note window it loads
    /// whole into one lazy column (the Book Panel's own bound; the stamps'
    /// read holds over the same ids) — held while the List shows. The read's
    /// own gate: no approved client, or no live grant with the open book off,
    /// and not one note is read (VX-272, P1).
    private(set) var reach: [String: [MCPPlaceReach]] = [:]
    /// **Each listed note's Private mark** (the closed eye beside the icon):
    /// `Queries.privateMarksDrawn` over the same ids — drawn only while a
    /// client is approved (R-878-K3; the gated read).
    private(set) var privateMarks: [String: Queries.PrivateMark] = [:]

    func holdReach(session: AppSession, ids: [String]) async {
        await MCPRowReach.hold(session, { try Queries.mcpNoteReaches($0, noteIDs: ids) }) { [weak self] value in
            self?.adoptReach(value)
        }
    }

    func holdPrivateMarks(session: AppSession, ids: [String]) async {
        await PrivateMarkHold.notes(session, ids) { [weak self] value in
            self?.adoptPrivateMarks(value)
        }
    }

    /// Internal so a pin drives them by hand; an unchanged answer is dropped
    /// (the rows re-draw only when a mark moved).
    func adoptReach(_ value: [String: [MCPPlaceReach]]) {
        if value != reach { reach = value }
    }

    func adoptPrivateMarks(_ value: [String: Queries.PrivateMark]) {
        if value != privateMarks { privateMarks = value }
    }
}

// MARK: - The face

/// The words the List's own chrome says (public copy).
nonisolated enum BookListCopy {
    static let rowHelp = "Click to select this note; double-click or \u{23CE} opens it in the full editor"
}

struct BookListView<ChapterDoor: View>: View {
    let session: AppSession
    let model: BookViewModel
    let structure: BookStructureModel
    let tags: BookCardTagsModel
    let list: BookListModel
    let tokens: VoiceTokens
    /// The note-title menu's asks and roads (VX-802 — the book views' one menu).
    let noteDoors: BookNoteTitleDoors
    let noteRoads: BookNoteRoads
    /// The row's badge — the book's own badge family (`BookView.ownershipBadge`).
    let badge: (String) -> OwnershipBadgeFace.Badge?
    /// The book's ONE open door (`BookView.openInWrite` — Write at her block).
    let onOpen: (String) -> Void
    /// A chapter's own "+ new note" — the declared `.newNoteInChapter`'s
    /// renderer, built by the book (its fences and words are the book's).
    @ViewBuilder let chapterDoor: (ReadingSection) -> ChapterDoor
    /// VX-1037 (L-7) — a lane's own "+ new note" on its heading, built by the
    /// book (the lane mint's fence and words are the book's); nil draws none.
    var laneDoor: ((Queries.LaneHeading) -> AnyView)? = nil
    /// VX-1037 (L-8) — a lane heading's right-click, built by the book.
    var laneMenu: ((Queries.LaneHeading) -> AnyView)? = nil

    /// ⏎ opens the selected note while the List holds the keyboard.
    @FocusState private var holdsKeys: Bool
    /// VX-1109: the window's live tag colours — a heading that names a tag
    /// wears its chosen ink.
    @Environment(\.tagColorBook) private var colorBook
    @Environment(\.colorScheme) private var scheme

    private var groups: [BookListRows.Group] {
        BookListRows.groups(rows: BookView.outlineRows(structure: structure, entries: model.entries))
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    controls
                    if model.entries.isEmpty {
                        LibraryListRow {
                            // VX-45: the one empty-state home.
                            Text(BookEmptyStateCopy.line(for: structure.reading))
                                .font(tokens.small)
                                .foregroundStyle(tokens.muted)
                        }
                    }
                    ForEach(groups) { group in
                        Section {
                            ForEach(group.entries, id: \.postID) { entry in
                                row(entry)
                            }
                            // The Library's 20 pt between a group's last row
                            // and the next heading.
                            sectionGap(group)
                        } header: {
                            if let heading = group.heading {
                                header(heading)
                                    .id(group.id)
                            }
                        }
                    }
                    // The window's road ("show 300 more ›"), as the book's
                    // other modes draw it.
                    BookWindowLine(tokens: tokens, model: model)
                        .padding(.horizontal, LibraryListFace.rowInsets.leading)
                }
                .padding(.bottom, LibraryListFace.bottomInset)
            }
            .libraryListScrollReader()
            .background(tokens.surface)
            .focusable()
            .focusEffectDisabled()
            .focused($holdsKeys)
            .onKeyPress(.return) {
                guard let selected = model.listSelectedPostID,
                      model.entries.contains(where: { $0.postID == selected })
                else { return .ignored }
                onOpen(selected)
                return .handled
            }
            .onAppear {
                // The keyboard is the List's (for ⏎) only in the focused pane
                // — a split's other book never takes it.
                if model.paneFocused { holdsKeys = true }
                takeReveal(proxy)
                takeChapterReveal(proxy)
            }
            .onChange(of: model.pendingReveal) { _, _ in takeReveal(proxy) }
            // A reveal that arrived before the book's first rows waits for them.
            .onChange(of: model.entries.isEmpty) { _, _ in takeReveal(proxy) }
            .onChange(of: model.pendingChapterReveal) { _, _ in takeChapterReveal(proxy) }
        }
        // The rows' edited stamps — held only while the List shows.
        .task(id: model.entries.map(\.postID)) {
            await list.track(session: session, postIDs: model.entries.map(\.postID))
        }
        // VX-1108: the rows' AI marks — who reaches each listed note, and its
        // Private mark — held over the SAME ids (the window's notes) while the
        // List shows, through the gated reads (nothing past the grants store
        // while no client is approved).
        .task(id: model.entries.map(\.postID)) {
            await list.holdReach(session: session, ids: model.entries.map(\.postID))
        }
        .task(id: model.entries.map(\.postID)) {
            await list.holdPrivateMarks(session: session, ids: model.entries.map(\.postID))
        }
        // VX-576: the rows' ＋ popovers order their suggestions most-used
        // first — the counts read once whenever the List starts showing tags.
        .task(id: tags.position != .hidden) {
            guard tags.position != .hidden else { return }
            tags.readUses(session: session, wingID: structure.reading?.wingId ?? "")
        }
    }

    /// The List's one line of its own chrome: the book's tags switch (the
    /// same positions as the Outline's — R-1036-39; VX-1103, re-ruled: the
    /// middle one wherever the reading's rule places notes), at the trailing end.
    private var controls: some View {
        HStack(spacing: 8) {
            Spacer(minLength: 0)
            BookTagsSwitch(
                tokens: tokens, position: tags.position, kind: structure.reading?.kind,
                querySpec: structure.reading?.querySpec,
                choose: { tags.setPosition($0) })
        }
        .padding(.horizontal, LibraryListFace.rowInsets.leading)
        .padding(.top, LibraryListFace.topInset)
        .padding(.bottom, 4)
        // VX-1111's DEBUG oracle: where the switch's row stands in the List's
        // own scroll (it is the first item of the scrolled content) — only on
        // a List a pin measures (`BookListProbe.measures`).
        .bookListControlsProbe(model.readingID)
    }

    private func header(_ heading: BookListRows.Heading) -> some View {
        let title: String
        var door: AnyView?
        // A heading that names a tag — a tag-path section, a one-tag lane —
        // wears that tag's chosen colour (VX-1134).
        let titleInk = TagNameInk.chosen(heading.kind.namedTag, book: colorBook, dark: scheme == .dark)
        // VX-1037 (L-6): a laned gathering's lane headings and its "unfiled"
        // take the same drop as the Outline's (the book's one dispatcher).
        var drop: (site: BookStructureModel.PostDropSite, key: String)?
        switch heading.kind {
        case .chapter(let section):
            title = tokens.chromeLabel(section.name)
            door = AnyView(chapterDoor(section))
        case .unfiled:
            title = tokens.chromeLabel(BookPanelCopy.unfiled)
        case .tagPath(let path):
            title = tokens.chromeLabel(path)
        case .lane(let lane):
            // VX-1037 (L-4, R-1036-41): a lane's heading with its count, the
            // empty ones too, and its own "+ new note" (`laneDoor`, the book's).
            title = tokens.chromeLabel(lane.name)
            door = laneDoor?(lane)
            drop = (.chapter(BookLanes.key(lane.index)), BookLanes.key(lane.index))
        }
        if case .unfiled = heading.kind, structure.lanesActive { drop = (.unfiled, "unfiled") }
        return LibraryListHeader(title: title, count: heading.count, trailing: door, titleInk: titleInk)
            .contextMenu {
                if case .lane(let lane) = heading.kind, let laneMenu { laneMenu(lane) }
            }
            .modifier(laneTarget(drop))
    }

    /// **VX-1037 (L-6) — a lane drop target in List**: the book's one
    /// dispatcher, lit only where the move can work for the note in flight
    /// (the false-offer rule); nil `drop` leaves the view untouched. A lane's
    /// heading lights too while the note hovers one of that lane's rows
    /// (`rowDropHover` — VX-1230): its line under the name says where the
    /// drop moves the note, as on the page.
    private func laneTarget(
        _ drop: (site: BookStructureModel.PostDropSite, key: String)?,
        line: LaneDropTarget.LineSeat = .underName
    ) -> LaneDropTarget {
        LaneDropTarget(
            tokens: tokens, enabled: drop != nil,
            lit: drop.map {
                (laneDropTarget == $0.key || rowDropHover?.key == $0.key)
                    && structure.dropLights($0.site, entries: model.entries)
            } ?? false,
            accept: { items in
                guard let drop else { return false }
                return structure.acceptDrop(
                    items, chapter: .end, post: drop.site,
                    entries: model.entries, viewOrder: model.viewOrder)
            },
            targeted: { targeted in
                guard let key = drop?.key else { return }
                if targeted {
                    laneDropTarget = key
                } else if laneDropTarget == key {
                    laneDropTarget = nil
                }
            },
            line: line,
            probe: drop.map {
                LaneDropSite(readingID: model.readingID, face: .list, name: $0.key, site: $0.site)
            })
    }

    /// The room between a group and the next heading. Under an EMPTY lane's
    /// heading it is all the room that heading has, so its drop moves the note
    /// into that lane (VX-1146 — the lane move is "a drag under another lane's
    /// heading") and its right-click is that lane's, as on the page (one rule
    /// on both faces: a region acts for the lane its drop moves a note into);
    /// every other group's gap draws as it always did.
    @ViewBuilder
    private func sectionGap(_ group: BookListRows.Group) -> some View {
        if group.entries.isEmpty, case .lane(let lane)? = group.heading?.kind {
            let key = BookLanes.key(lane.index)
            Color.clear
                .frame(height: LibraryListFace.sectionGap)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .contextMenu { if let laneMenu { laneMenu(lane) } }
                .modifier(laneTarget((.chapter(key), "room-" + key), line: .roomTop))
        } else {
            Color.clear.frame(height: LibraryListFace.sectionGap)
        }
    }

    /// VX-1037: the List heading (or an empty lane's room) under a lane drag.
    @State private var laneDropTarget: String?

    /// **VX-1230 — the row a note in flight hovers**, and the key of the lane
    /// its drop moves the note into (the row's own lane). Kept by the row's
    /// id, so a hover passing from one row of a lane to the next never clears
    /// the lane's light whichever of the two hover acts arrives first.
    private struct RowDropHover: Equatable {
        let postID: String
        let key: String
    }

    @State private var rowDropHover: RowDropHover?

    /// **VX-1230 — a lane's row takes the drop** (R-1233-8: the List accepts
    /// the drop among a lane's notes, the note then standing where the
    /// gathering's order puts it): a note dropped on any row of a lane moves
    /// into THAT lane through the page's own road — the lane's own site to the
    /// book's one dispatcher, so the ask when a tag beyond the lanes' own
    /// would come off, the receipt and the one ⌥⌘Z are the heading's; onto a
    /// row of its own lane it is the heading's quiet nothing. The row itself
    /// draws no line: while the move can work, the lane's heading lights its
    /// line under the name and the lane's rows on screen wear the quiet lit
    /// outline (`rowDropOutline` — PROVISIONAL P-1232-B2-2). Only on a laned
    /// gathering; a book's List is untouched.
    private func rowDropTarget(_ entry: Queries.ReadingEntry) -> LaneDropTarget {
        let lane = BookListRows.rowLane(entry)
        return LaneDropTarget(
            tokens: tokens, enabled: structure.lanesActive, lit: false,
            accept: { items in
                structure.acceptDrop(
                    items, chapter: .end, post: lane.site,
                    entries: model.entries, viewOrder: model.viewOrder)
            },
            targeted: { targeted in
                if targeted {
                    rowDropHover = RowDropHover(postID: entry.postID, key: lane.key)
                } else if rowDropHover?.postID == entry.postID {
                    rowDropHover = nil
                }
            },
            probe: LaneDropSite(
                readingID: model.readingID, face: .list, name: BookListRows.rowDropName(entry.postID),
                site: lane.site))
    }

    /// **The quiet lit outline** a row wears while a note in flight hovers a
    /// row of its lane and the move there can work (VX-1230; PROVISIONAL
    /// P-1232-B2-2): the row pick's own shape and inset (`LibraryListRowPick`)
    /// in the lit line's ink, softened — so a lit target is under her eyes
    /// even where the lane's heading has scrolled away. It takes no hits.
    @ViewBuilder
    private func rowDropOutline(_ entry: Queries.ReadingEntry) -> some View {
        let lane = BookListRows.rowLane(entry)
        if structure.lanesActive, rowDropHover?.key == lane.key,
           structure.dropLights(lane.site, entries: model.entries) {
            RoundedRectangle(cornerRadius: 6)
                .stroke(tokens.ring.opacity(0.5), lineWidth: 1)
                .padding(.horizontal, 6)
                .padding(.vertical, 1)
                .laneDropLineProbe(LaneDropSite(
                    readingID: model.readingID, face: .list, name: BookListRows.rowDropName(entry.postID),
                    site: lane.site))
                .allowsHitTesting(false)
        }
    }

    private func row(_ entry: Queries.ReadingEntry) -> some View {
        BookListNoteRow(
            session: session, entry: entry, tokens: tokens, tags: tags, list: list,
            selected: model.listSelectedPostID == entry.postID,
            badge: badge(entry.postID), structure: structure,
            noteDoors: noteDoors, noteRoads: noteRoads,
            onSelect: {
                holdsKeys = true
                // VX-1105: the click selects AND shows the note beside the
                // List — the Library's click, animated as its is (the panel's
                // column slides in; a swap fades inside the panel).
                withAnimation(LibraryPanelLayout.animation) {
                    list.selectRow(entry.postID, on: model)
                }
            },
            onOpen: {
                model.noteListSelection(entry.postID)
                onOpen(entry.postID)
            })
            // VX-1037 (mockup-3 frame 9b): in a laned gathering a row drags
            // its note to another lane's heading (the Outline's same retag).
            .modifier(LaneDragSource(
                enabled: structure.lanesActive,
                payload: { [structure] in structure.postDragPayload(entry.postID) }))
            // VX-1230: and takes a note's drop — the move into its own lane.
            .modifier(rowDropTarget(entry))
            .overlay { rowDropOutline(entry) }
            // VX-1111's DEBUG oracle: the row's top in the List's own scroll —
            // only on a List a pin measures (`BookListProbe.measures`).
            .bookListRowTopProbe(entry.postID, book: model.readingID)
            .id(BookListRows.noteAnchor(entry.postID))
    }

    /// **A note the book was asked to land on** (a click-over carried here, a
    /// navigator note row, a reveal from outside): once the List's entries
    /// hold it, it is SELECTED and brought into view, and the request is
    /// spent. A note the List does not hold (outside its window) drops the
    /// request once the entries have arrived; before they do, it waits.
    private func takeReveal(_ proxy: ScrollViewProxy) {
        guard let postID = model.pendingReveal, !model.entries.isEmpty else { return }
        model.consumeReveal()
        guard model.entries.contains(where: { $0.postID == postID }) else { return }
        model.noteListSelection(postID)
        withAnimation(.easeInOut(duration: 0.2)) {
            proxy.scrollTo(BookListRows.noteAnchor(postID), anchor: .center)
        }
    }

    /// A navigator chapter row: the chapter's heading at the top.
    private func takeChapterReveal(_ proxy: ScrollViewProxy) {
        guard let sectionID = model.pendingChapterReveal else { return }
        model.consumeChapterReveal()
        withAnimation(.easeInOut(duration: 0.2)) {
            proxy.scrollTo(BookOutlineRows.Row.chapterAnchor(sectionID), anchor: .top)
        }
    }
}

/// **One note's row** — the Library's own List row (`CatalogNoteLine` in its
/// click shell, on the List face's insets and separator), fed the book's facts:
/// the title the book gives the note, the day she stated, the tags behind the
/// book's switch (`BookCardTagsModel.pills(for:)` — THE read seam; hidden
/// draws no cards and no ＋), the edited stamp at the trailing edge, the book's
/// badge, the AI marks a Library row wears (VX-1108 — the waiting ask, the
/// shared icon and the Private eye, from the List's held reads), and the
/// pick's wash on the selected note. Internal (not private) so
/// the ladder's R1-4 pin mounts ONE row alone in a real window and clicks it
/// for real — the `CatalogNoteRowShell` pin's shape (`BookListTitleClickTests`).
struct BookListNoteRow: View {
    let session: AppSession
    let entry: Queries.ReadingEntry
    let tokens: VoiceTokens
    let tags: BookCardTagsModel
    let list: BookListModel
    let selected: Bool
    let badge: OwnershipBadgeFace.Badge?
    let structure: BookStructureModel
    let noteDoors: BookNoteTitleDoors
    let noteRoads: BookNoteRoads
    let onSelect: () -> Void
    let onOpen: () -> Void
    #if DEBUG
    /// This row's name in `BookListProbe.appeared` (its teardown takes only
    /// its own).
    @State private var probeOwner = UUID()
    #endif

    var body: some View {
        #if DEBUG
        let _ = BookListProbe.rowBodies += 1
        #endif
        let pills = tags.pills(for: entry.postID)
        LibraryListRow {
            CatalogNoteRowShell(
                postID: entry.postID,
                onClick: { _ in onSelect() },
                onDoubleClick: onOpen,
                recordsLibraryProbe: false
            ) {
                CatalogNoteLine(
                    tokens: tokens, title: entry.displayTitle,
                    date: entry.entryDate,
                    tags: pills ?? [], allTags: tags.vocabulary,
                    // The VX-1036 ladder's R1-4 (BL-3, the row's own hover):
                    // the title has NO tap of its own here, so the row's one
                    // click brain hears it — one click selects, a double opens.
                    // (Handing the open act opened the note on one click; a
                    // select act would have left a double-click on the title
                    // selecting twice and never opening — a child's tap beats
                    // the row's single AND double.)
                    onTitleTap: nil,
                    onApply: { tags.apply($0, to: entry.postID, session: session) },
                    onRemove: { tags.remove($0, from: entry.postID, session: session) },
                    stamp: CatalogRowStampFace(subject: .edited, stamp: list.edited[entry.postID]),
                    badge: badge, badgePostID: entry.postID,
                    // VX-1108 — the AI marks, exactly as a Library row wears
                    // them (the shared line's own faces and laws: the icon and
                    // the eye draw only for an approved client's world, under
                    // the `ai_marks` switch, dimmed while the server is off,
                    // and are doors): a waiting ask, who reaches the note, and
                    // its Private mark — each from the List's held reads.
                    askTarget: .note(entry.postID),
                    reach: list.reach[entry.postID] ?? [],
                    privateMark: PrivateMarkFace.note(list.privateMarks[entry.postID])
                        .map { PrivateMarkDoor(mark: $0, subjectID: entry.postID, session: session) },
                    showsTags: pills != nil,
                    tagUses: tags.uses,
                    // N2: what the note wears — under "other tags" more than
                    // the row shows (the placing tags), never suggested again.
                    appliedPaths: tags.appliedPaths(entry.postID),
                    // VX-1037 (L-5): "also: thursday" after the title, as on
                    // the outline card's title line — never drawn twice.
                    titleMark: structure.lanesActive
                        ? BookLanes.alsoLine(BookLanes.alsoNames(entry, lanes: structure.lanes))
                        : nil,
                    titleMarkHelp: BookLanesCopy.alsoHelp)
            }
        } background: {
            LibraryListRowPick(tokens: tokens, picked: false, subject: selected)
        }
        .help(BookListCopy.rowHelp)
        // VX-802: the book views' one note-title menu.
        .contextMenu {
            BookNoteTitleMenu(
                structure: structure, postID: entry.postID, title: entry.displayTitle,
                pinned: entry.pinned, doors: noteDoors, roads: noteRoads,
                currentLane: BookStructureModel.destination(of: entry))
        }
        #if DEBUG
        .onAppear { BookListProbe.recordAppeared(entry.postID, owner: probeOwner) }
        .onDisappear { BookListProbe.withdrawAppeared(entry.postID, owner: probeOwner) }
        #endif
    }
}

#if DEBUG
/// **The List's realization oracle** (the Library's `LibraryPagedNotesProbe`
/// pattern): how many note-row bodies were evaluated, and which rows stand
/// realized now — a pin holds both to the viewport, never the book (P1/P3).
///
/// **VX-1111 — and where the List's rows and its switch stand** in the List's
/// own scroll (`.scrollView` space: 0 is the page's top edge): each realized
/// note row's top, by note, and the switch's row's frame, by book. 18k C4's
/// rule through its one type: registered under the book's token (read by
/// environment — `debugOracleOwner`), a row de-realizing withdraws only its
/// own entry, and a book leaving releases its own (`BookOutlineGeometry
/// .release`).
///
/// **Only on a List a pin MEASURES** (the stage's B1-S2): with the two
/// geometry probes on EVERY List's rows, `BookListMountedTests/aRevealSelects
/// TheNoteAndIsSpent` went red — the animated reveal selected its far note but
/// never realized its row — and the probes were the batch's only change a
/// List draws. So they attach only to a List whose book a pin has registered
/// (`measuredBooks` — keyed by the book, so a pin in a parallel suite never
/// turns them on under another suite's List): every other List, every other
/// pin's, draws exactly the row the shipped List draws.
///
/// **The realized rows name themselves**
/// (`Core/Views/DebugOracleOwnership.swift`): keyed by note ids every
/// `.incrementing` world mints again, a closed List's late `onDisappear` —
/// another window's, or an earlier test's — must not take a live List's row
/// out of `appeared`.
@MainActor
enum BookListProbe {
    static var rowBodies = 0
    private static var appearedStore = OwnedRegistrations<String, Bool>()
    /// The notes whose rows stand realized now, in any List.
    static var appeared: Set<String> { Set(appearedStore.current.keys) }

    static func recordAppeared(_ postID: String, owner: UUID) {
        appearedStore.publish(true, for: postID, owner: owner)
    }

    static func withdrawAppeared(_ postID: String, owner: UUID) {
        appearedStore.withdraw(postID, owner: owner)
    }

    /// The books whose List carries the geometry probes — a pin's own
    /// registration, made before it mounts and removed when it is done.
    static var measuredBooks: Set<String> = []
    static func measures(_ readingID: String) -> Bool { measuredBooks.contains(readingID) }

    private static var rowTopStore = OwnedRegistrations<String, CGFloat>()
    private static var controlsFrameStore = OwnedRegistrations<String, CGRect>()
    /// Each realized note row's top, by note id.
    static var rowTops: [String: CGFloat] { rowTopStore.current }
    /// The switch's row (the List's `controls`), by book id.
    static var controlsFrames: [String: CGRect] { controlsFrameStore.current }

    static func recordRowTop(_ postID: String, _ top: CGFloat, owner: UUID) {
        rowTopStore.publish(top, for: postID, owner: owner)
    }

    static func withdrawRowTop(_ postID: String, owner: UUID) {
        rowTopStore.withdraw(postID, owner: owner)
    }

    static func recordControls(_ readingID: String, _ frame: CGRect, owner: UUID) {
        controlsFrameStore.publish(frame, for: readingID, owner: owner)
    }

    static func withdrawControls(_ readingID: String, owner: UUID) {
        controlsFrameStore.withdraw(readingID, owner: owner)
    }

    /// A book leaving: its own entries, every one, and nothing else.
    static func release(owner: UUID) {
        rowTopStore.release(owner: owner)
        controlsFrameStore.release(owner: owner)
    }

    static func reset() {
        rowBodies = 0
        appearedStore.forgetAll()
    }

    /// A PIN's door, unconditional (a pin owns nothing).
    static func forgetGeometry() {
        rowTopStore.forgetAll()
        controlsFrameStore.forgetAll()
    }
}

/// Modifiers rather than bare `onGeometryChange`s, because they must READ
/// their owning book from the environment (`BookListPanelProbeRecorder`'s
/// reason).
private struct BookListRowTopRecorder: ViewModifier {
    let postID: String
    @Environment(\.debugOracleOwner) private var owner

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .scrollView).minY } action: {
                BookListProbe.recordRowTop(postID, $0, owner: owner ?? DebugOracleOwner.unowned)
            }
            .onDisappear {
                BookListProbe.withdrawRowTop(postID, owner: owner ?? DebugOracleOwner.unowned)
            }
    }
}

private struct BookListControlsRecorder: ViewModifier {
    let readingID: String
    @Environment(\.debugOracleOwner) private var owner

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .scrollView) } action: {
                BookListProbe.recordControls(readingID, $0, owner: owner ?? DebugOracleOwner.unowned)
            }
            .onDisappear {
                BookListProbe.withdrawControls(readingID, owner: owner ?? DebugOracleOwner.unowned)
            }
    }
}
#endif

extension View {
    /// Report this List row's top to the List's DEBUG oracle — only on a List
    /// a pin measures (`BookListProbe.measures`); a no-op outside DEBUG.
    @ViewBuilder
    func bookListRowTopProbe(_ postID: String, book readingID: String) -> some View {
        #if DEBUG
        if BookListProbe.measures(readingID) {
            self.modifier(BookListRowTopRecorder(postID: postID))
        } else {
            self
        }
        #else
        self
        #endif
    }

    /// Report the List's switch row's frame to the List's DEBUG oracle — only
    /// on a List a pin measures (`BookListProbe.measures`); a no-op outside
    /// DEBUG.
    @ViewBuilder
    func bookListControlsProbe(_ readingID: String) -> some View {
        #if DEBUG
        if BookListProbe.measures(readingID) {
            self.modifier(BookListControlsRecorder(readingID: readingID))
        } else {
            self
        }
        #else
        self
        #endif
    }
}
