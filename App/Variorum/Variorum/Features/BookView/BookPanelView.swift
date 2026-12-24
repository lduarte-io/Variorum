//
//  BookPanelView.swift
//  Variorum (Mac)
//
//  13i-d U2 — THE BOOK PANEL's face: the note's book as a table of contents
//  in the note's side column (the tray / scraps / references room), the open
//  note marked. Her design — the identity brief's round 5; the reasoning and
//  every rule behind it are in `BookPanelModel.swift`.
//
//  ── THE IDIOM ─────────────────────────────────────────────────────────────
//  The book NAVIGATOR's own (her "clean, and I like it"): chapter rows with
//  the grip and the accent name at the chapter pitch, note rows at the note
//  pitch, nested under their chapter, the voice's selection marker on the
//  open note, "unfiled" over the stragglers — `BookNavigatorLayout`'s
//  numbers, so the panel and the navigator are one grammar at two sizes.
//

import SwiftUI
import VariorumCore

struct BookPanelView: View {
    /// P-1's declared ⇔ rendered walk. The row MENUS carry the five structure
    /// doors (each a drag's twin) and the remove/release door; INLINE, a row's
    /// click is the ascent and a gathering's "remove #tag" its honest door.
    static let contextMenuCapabilities: [CapabilityID] = [
        .fileNoteInChapter, .moveNoteUpInBook, .moveNoteDownInBook,
        .moveChapterUpInBook, .moveChapterDownInBook, .removeFromBook,
        // VX-803 (A-808-12 (h)): Pin to Top / Unpin on the note menu.
        .pinNoteInBook,
    ]
    static let surfaceCapabilities: [CapabilityID] = [.openBookAtNote, .removeRuleTag]
        // 13n-c U4: a note row's pending-ask glyph (the book TOC's rows).
        + MCPAskGlyph.surfaceCapabilities
        // VX-268: the ONE shared icon on a note row and its popover's doors.
        + MCPSharedIcon.surfaceCapabilities
        // VX-831: the Private mark on a note row and on the shown book (its
        // via-book door is the ascent, `.openBookAtNote`, already the row's).
        + [.markNotePrivate, .markBookPrivate]

    let session: AppSession
    let postID: String
    /// The note detail's membership observation (row 104's model), handed
    /// down — the panel never reads the note's books a second time.
    let membership: NoteMembershipModel
    var recentBookIDs: [String] = []
    var onClose: (() -> Void)?

    @State private var model: BookPanelModel
    @State private var gatheringsOpen = false
    @State private var wornTags: [String: [VariorumCore.Tag]] = [:]
    /// The row a drag hovers (`BookPanelBrain.dropLine` says where its line
    /// stands).
    @State private var dropTarget: String?
    /// The book whose table of contents has been brought to the open note
    /// (once per book — a later delivery never yanks her scroll).
    @State private var revealedIn: String?
    @Environment(ThemeStore.self) private var themeStore: ThemeStore?
    @Environment(\.colorScheme) private var scheme

    init(
        session: AppSession, postID: String, membership: NoteMembershipModel,
        recentBookIDs: [String] = [], onClose: (() -> Void)? = nil
    ) {
        self.init(
            session: session, postID: postID, membership: membership,
            model: BookPanelModel(session: session, postID: postID),
            recentBookIDs: recentBookIDs, onClose: onClose)
    }

    /// The pins' seam (VX-281 ladder R1-5): a model the harness drives by
    /// hand — the `PoolPostsView` / `LibraryCatalogView` shape. VX-354:
    /// `gatheringsOpen` — the gatherings line's open state to mount with (a
    /// pin can't press it in-process; the panel always opens collapsed).
    init(
        session: AppSession, postID: String, membership: NoteMembershipModel,
        model: BookPanelModel, recentBookIDs: [String] = [], onClose: (() -> Void)? = nil,
        gatheringsOpen: Bool = false
    ) {
        self.session = session
        self.postID = postID
        self.membership = membership
        self.recentBookIDs = recentBookIDs
        self.onClose = onClose
        _model = State(initialValue: model)
        _gatheringsOpen = State(initialValue: gatheringsOpen)
    }

    private var tokens: VoiceTokens {
        themeStore?.tokens(for: scheme) ?? .fallback(for: scheme)
    }

    var body: some View {
        let readings = membership.readings(for: postID)
        let books = BookPanelBrain.switcherBooks(readings, recentlyVisited: recentBookIDs)
        let shown = BookPanelBrain.shownBook(
            readings, chosen: model.chosenBookID, recentlyVisited: recentBookIDs)
        VStack(alignment: .leading, spacing: 8) {
            header(shown, books: books)
            if let shown {
                contents(shown)
            } else {
                Text(tokens.chromeLabel(BookPanelCopy.inNoBook))
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            gatheringsLine(membership.gatherings(for: postID))
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(tokens.surface)
        // The shown book's contents, held while it shows — a switch restarts.
        .task(id: shown?.id) {
            if let id = shown?.id { await model.observe(bookID: id) }
        }
        // VX-268: who reaches the listed notes — held over the entry ids.
        .task(id: model.entryIDs(for: shown?.id)) {
            await model.holdReach(model.entryIDs(for: shown?.id))
        }
        // VX-354: who reaches the readings the panel names — the shown book,
        // and the gatherings while their names are drawn.
        .task(id: namedReadings(shown)) {
            await model.holdReadingReach(namedReadings(shown))
        }
        // VX-831: the Private marks of the same notes and the same named
        // readings — drawn only while a client is approved (R-878-K3).
        .task(id: model.entryIDs(for: shown?.id)) {
            await model.holdPrivateMarks(model.entryIDs(for: shown?.id))
        }
        .task(id: namedReadings(shown)) {
            await model.holdReadingPrivateMarks(namedReadings(shown))
        }
    }

    /// VX-354 — the readings whose marks the panel draws now (the pure
    /// `BookPanelBrain.markedReadings` over what is on screen).
    private func namedReadings(_ shown: Reading?) -> [String] {
        BookPanelBrain.markedReadings(
            shown: shown?.id, gatherings: membership.gatherings(for: postID).map(\.id),
            gatheringsOpen: gatheringsOpen)
    }

    // MARK: - The header (the switcher atop, for a shared note)

    @ViewBuilder
    private func header(_ shown: Reading?, books: [Reading]) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            if let shown, books.count > 1 {
                VoicedMenu(tokens: tokens, label: shown.name, role: .secondary) {
                    // An inline picker: the menu's native checkmark marks the
                    // book on show (U1's order-menu lesson).
                    Picker("", selection: Binding(
                        get: { shown.id },
                        set: { model.chosenBookID = $0 })
                    ) {
                        ForEach(books, id: \.id) { book in
                            // 13i-e U2: an archived book named "(archived)".
                            Text(BookArchiveCopy.name(book)).tag(book.id)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                .help(BookPanelCopy.switcherHelp)
            } else if let shown {
                Text(shown.name)
                    .font(tokens.heading)
                    .foregroundStyle(tokens.ink)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            // VX-354: the shown book wears its marks, as its Bookcase row does.
            if let shown { readingMarks(shown) }
            Spacer(minLength: 4)
            if let onClose {
                Button(BookPanelCopy.close) { onClose() }
                    .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
            }
        }
        if let shown, let state = BookPanelCopy.stateWords(shown) {
            Text(tokens.chromeLabel(state))
                .font(tokens.small)
                .foregroundStyle(tokens.faint)
                .lineLimit(1)
        }
    }

    // MARK: - The table of contents

    @ViewBuilder
    private func contents(_ book: Reading) -> some View {
        if let snapshot = model.snapshot(for: book.id) {
            let groups = model.groups(for: book.id)
            let lines = BookPanelBrain.lines(groups)
            // Where a drag's line stands, once per body (the book's one rule).
            let lit = dropTarget.flatMap { hovered in
                lines.first { $0.id == hovered }.flatMap { line in
                    BookPanelBrain.dropLine(
                        model.inFlight, over: BookPanelBrain.dropSite(of: line), lines: lines,
                        groups: groups, entries: snapshot.entries, sections: snapshot.sections,
                        manualOrder: snapshot.reading?.sortField == .manual,
                        frozen: (snapshot.reading ?? book).locked)
                }
            }
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: BookNavigatorLayout.rowSpacing) {
                        ForEach(lines) { line in
                            lineView(line, book: book, snapshot: snapshot, groups: groups, lit: lit)
                                .id(line.id)
                        }
                        if snapshot.truncated {
                            Text(tokens.chromeLabel(BookPanelCopy.windowed(BookPanelModel.entryWindow)))
                                .font(tokens.small)
                                .foregroundStyle(tokens.faint)
                                .lineLimit(2)
                                .padding(.top, 8)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.basedOnSize)
                // The open note, brought into view once per book — never a
                // second landing mechanism, just the panel's own scroll.
                .onAppear { reveal(in: book.id, lines: lines, proxy: proxy) }
                .onChange(of: book.id) { _, _ in reveal(in: book.id, lines: lines, proxy: proxy) }
            }
        } else {
            Spacer(minLength: 0)
        }
    }

    private func reveal(in bookID: String, lines: [BookPanelBrain.Line], proxy: ScrollViewProxy) {
        guard revealedIn != bookID else { return }
        let target = lines.first { line in
            switch line {
            case .note(let entry, _): entry.postID == postID
            case .chapter(_, let collapsed): collapsed?.postID == postID
            case .unfiled: false
            }
        }
        guard let target else { return }
        revealedIn = bookID
        proxy.scrollTo(target.id, anchor: .center)
    }

    @ViewBuilder
    private func lineView(
        _ line: BookPanelBrain.Line, book: Reading, snapshot: BookPanelModel.Snapshot,
        groups: [BookPanelBrain.Group], lit: BookPanelBrain.DropLine?
    ) -> some View {
        switch line {
        case .chapter(let section, let collapsed):
            chapterRow(section, collapsed: collapsed, line: line, book: book,
                       snapshot: snapshot, groups: groups, lit: lit)
        case .unfiled:
            Text(tokens.chromeLabel(BookPanelCopy.unfiled))
                .font(tokens.small.weight(.semibold))
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
                .frame(maxWidth: .infinity, minHeight: BookNavigatorLayout.chapterRowHeight,
                       alignment: .leading)
                .contentShape(Rectangle())
                .panelDropSite(line.id, target: $dropTarget, lit: lit, tokens: tokens) { dragged in
                    model.accept(dragged, onto: .unfiled, in: book)
                }
        case .note(let entry, let indented):
            noteRow(entry, indented: indented, line: line, book: book,
                    snapshot: snapshot, groups: groups, lit: lit)
        }
    }

    private func chapterRow(
        _ section: ReadingSection, collapsed: Queries.ReadingEntry?, line: BookPanelBrain.Line,
        book: Reading, snapshot: BookPanelModel.Snapshot, groups: [BookPanelBrain.Group],
        lit: BookPanelBrain.DropLine?
    ) -> some View {
        // VX-356: the open note's mark on its collapsed chapter row — decided
        // by the voice (`BookPanelBrain.chapterRowMark`, pinned).
        let mark = BookPanelBrain.chapterRowMark(
            line, openPostID: postID, selectionMarker: tokens.selectionMarker)
        // VX-21: only where a row can be placed by hand (manual order).
        let gripDrawn = BookPanelBrain.chapterGripDrawn(
            chapterCount: snapshot.sections.count,
            manualOrder: snapshot.reading?.sortField == .manual)
        return Button {
            // A collapsed one-note chapter row IS the note's row (row 8):
            // its click is that note's click-through. A plain heading is a
            // heading — its menu and its drag are its doors.
            if let collapsed { model.open(book: book, at: collapsed.postID) }
        } label: {
            HStack(spacing: 4) {
                // A lone chapter's grip is not drawn (#184(b)) — by OPACITY in
                // a slot every chapter row keeps, so the names never shift as
                // the chapter count crosses 1↔2 (the B2 ladder's NIT-3; the
                // Bookcase grip column's own idiom).
                Text("\u{283F}")
                    .font(tokens.small)
                    .foregroundStyle(tokens.faint)
                    .opacity(gripDrawn ? 1 : 0)
                    .accessibilityHidden(!gripDrawn)
                    #if DEBUG
                    .onAppear { BookPanelGripProbe.drawn[section.id] = gripDrawn }
                    .onChange(of: gripDrawn) { _, now in BookPanelGripProbe.drawn[section.id] = now }
                    #endif
                if case .glyph = mark { marker }
                Text(tokens.chromeLabel(section.name))
                    .font(tokens.small.weight(.semibold))
                    // VX-356: INK on the fill (the navigator's own rule —
                    // the accent name on an accent fill falls under the
                    // selected-row floor); the accent everywhere else.
                    .foregroundStyle(BookNavigatorLayout.chapterNameInk(tokens, viewed: mark == .fill))
                    .lineLimit(1)
                // VX-330: a collapsed row IS its note's row — the note's marks.
                noteMarks(for: line)
            }
            .frame(maxWidth: .infinity, minHeight: BookNavigatorLayout.chapterRowHeight,
                   alignment: .leading)
            // VX-356: in a voice with no glyph (Study), the open note's
            // collapsed chapter row wears the navigator's viewed-chapter face —
            // the accent fill behind the row (VX-562's token composition). An
            // OVERLAY behind the words, never a rendering attribute; inside the
            // row's own frame (the grip slot is its leading air), so no row,
            // word or scroll geometry moves.
            .background {
                if mark == .fill {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(BookNavigatorLayout.viewedChapterFill(tokens))
                }
            }
            .contentShape(Rectangle())
            #if DEBUG
            .onAppear { BookPanelMarkProbe.drawn[section.id] = mark }
            .onChange(of: mark) { _, now in BookPanelMarkProbe.drawn[section.id] = now }
            #endif
        }
        .buttonStyle(.plain)
        .help(collapsed.map { _ in BookPanelCopy.openHelp(book: book.name) } ?? "")
        .contextMenu {
            chapterMenu(section, book: book, snapshot: snapshot)
            if let collapsed {
                Divider()
                noteMenu(collapsed.postID, book: book, snapshot: snapshot, groups: groups)
            }
        }
        .draggable(model.dragToken(.chapter(section.id)))
        .onDragSessionUpdated { session in
            if case .ended = session.phase { model.dragEnded() }
        }
        .panelDropSite(line.id, target: $dropTarget, lit: lit, tokens: tokens) { dragged in
            model.accept(dragged, onto: .chapter(section.id), in: book)
        }
    }

    private func noteRow(
        _ entry: Queries.ReadingEntry, indented: Bool, line: BookPanelBrain.Line,
        book: Reading, snapshot: BookPanelModel.Snapshot, groups: [BookPanelBrain.Group],
        lit: BookPanelBrain.DropLine?
    ) -> some View {
        let isThis = entry.postID == postID
        return Button {
            model.open(book: book, at: entry.postID)
        } label: {
            HStack(spacing: 2) {
                if isThis { marker }
                Text(entry.displayTitle)
                    .font(isThis ? tokens.small.weight(.semibold) : tokens.small)
                    .foregroundStyle(isThis ? tokens.ink : tokens.muted)
                    .lineLimit(1)
                    .truncationMode(.tail)
                // VX-803 (A-808-12 (i)): the navigator's mark, one size smaller
                // in grammar — a pinned note's muted pin.
                PinMark(pinned: entry.pinned, tokens: tokens)
                noteMarks(for: line)
            }
            .padding(.leading, indented ? 10 : 0)
            .frame(maxWidth: .infinity, minHeight: BookNavigatorLayout.noteRowHeight,
                   alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(isThis
              ? BookPanelCopy.thisNoteHelp + " \u{2014} " + BookPanelCopy.openHelp(book: book.name)
              : BookPanelCopy.openHelp(book: book.name))
        .contextMenu { noteMenu(entry.postID, book: book, snapshot: snapshot, groups: groups) }
        .draggable(model.dragToken(.note(entry.postID)))
        .onDragSessionUpdated { session in
            if case .ended = session.phase { model.dragEnded() }
        }
        .panelDropSite(line.id, target: $dropTarget, lit: lit, tokens: tokens) { dragged in
            model.accept(dragged, onto: .note(entry.postID), in: book)
        }
    }

    /// **The two MCP marks a row that stands for a note wears** (the note
    /// `BookPanelBrain.markedNote` names — the ONE decision): VX-268's ONE
    /// shared icon (nothing when nobody reaches it), then 13n-c U4's waiting
    /// ask — the Bookcase's order. Each is its own button, so the row's open
    /// never fires for them (U3's nested-icon proof, VX-281 R1-5's click
    /// pins). **VX-330:** the collapsed one-note chapter row is its note's row,
    /// so it wears this same pair from the same reads — the note's reach is
    /// already one of `entryIDs` (the hold is unchanged; nothing new is read).
    /// **VX-831:** the Private mark sits between the two (the masthead's
    /// order — shared, Private, a waiting ask), from the entry ids' own held
    /// marks; the collapsed one-note chapter row wears it by the same rule.
    @ViewBuilder
    private func noteMarks(for line: BookPanelBrain.Line) -> some View {
        if let noteID = BookPanelBrain.markedNote(line) {
            MCPSharedIcon(reaches: model.reach[noteID] ?? [], tokens: tokens)
            PrivateMarkView(
                door: PrivateMarkFace.note(model.privateMarks[noteID])
                    .map { PrivateMarkDoor(mark: $0, subjectID: noteID, session: session) },
                tokens: tokens)
            MCPAskGlyph(.note(noteID), tokens: tokens)
        }
    }

    /// **VX-354 — the two MCP marks a READING the panel names wears** (the
    /// header's shown book; each listed gathering) — the Bookcase row's pair,
    /// in its order: VX-268's ONE shared icon, from the reach the model holds
    /// through each kind's ONE rule (`decide` for a book, `decideGathering`
    /// for a gathering — a note or book grant never icons a gathering,
    /// R-VX185-1; nothing read while no client is approved, VX-272), then
    /// 13n-c U4's waiting ask on it. Since VX-549 a gathering is a grant
    /// scope and an ask may name one; it keys as its READING (`.book(id)` —
    /// `MCPAskQueue.target`, PROVISIONAL MB-17), so this one glyph marks a
    /// waiting ask on a gathering exactly as on a book, as on the Bookcase.
    /// Each mark is its own button: the name's own press never fires for them.
    /// **VX-831:** a BOOK's own Private mark between the two (a gathering
    /// never wears it — the facts never name one).
    @ViewBuilder
    private func readingMarks(_ reading: Reading) -> some View {
        MCPSharedIcon(reaches: model.readingReach[reading.id] ?? [], tokens: tokens)
        PrivateMarkView(
            door: PrivateMarkFace.book(model.privateReadingMarks[reading.id])
                .map { PrivateMarkDoor(mark: $0, subjectID: reading.id, subjectName: reading.name, session: session) },
            tokens: tokens)
        MCPAskGlyph(.book(reading.id), tokens: tokens)
    }

    /// The open note's mark — the voice's own selection marker (the
    /// navigator's), in the accent; Study's empty marker leaves the weight
    /// and the ink to say it on a note row, and the fill on a collapsed
    /// chapter row, whose name has no weight or ink to spare (VX-356 —
    /// `BookPanelBrain.chapterRowMark`).
    @ViewBuilder private var marker: some View {
        if !tokens.selectionMarker.isEmpty {
            Text(tokens.selectionMarker.trimmingCharacters(in: .whitespaces))
                .font(tokens.small.weight(.bold))
                .foregroundStyle(tokens.accent)
        }
    }

    // MARK: - The row menus (each drag's twin; the remove door)

    @ViewBuilder
    private func noteMenu(
        _ notePostID: String, book: Reading, snapshot: BookPanelModel.Snapshot,
        groups: [BookPanelBrain.Group]
    ) -> some View {
        if !snapshot.sections.isEmpty {
            Menu(CapabilityRegistry.capability(.fileNoteInChapter).verb) {
                ForEach(snapshot.sections, id: \.id) { section in
                    Button(section.name) {
                        Task { await model.file(notePostID, in: book, chapter: section.id) }
                    }
                }
                Divider()
                Button(BookPanelCopy.noChapter) {
                    Task { await model.file(notePostID, in: book, chapter: nil) }
                }
            }
        }
        let manual = snapshot.reading?.sortField == .manual
        // VX-803 (A-808-12 (h)): the row's own pin, from the entry the order came from.
        let pinned = snapshot.entries.first { $0.postID == notePostID }?.pinned ?? false
        Button(PinNoteCopy.verb(pinned: pinned)) {
            Task {
                await PinNoteDoor.setPinned(
                    session: session, postID: notePostID, book: book, pinned: !pinned)
            }
        }
        if BookPanelBrain.noteMove(notePostID, up: true, groups: groups, manualOrder: manual) != nil {
            Button(CapabilityRegistry.capability(.moveNoteUpInBook).verb) {
                Task { await model.move(notePostID, in: book, up: true) }
            }
        }
        if BookPanelBrain.noteMove(notePostID, up: false, groups: groups, manualOrder: manual) != nil {
            Button(CapabilityRegistry.capability(.moveNoteDownInBook).verb) {
                Task { await model.move(notePostID, in: book, up: false) }
            }
        }
        Divider()
        // §20: one act, the book's word ("Release from This Book" on an
        // owned book — the note goes back to the Pool, whole).
        Button(RemoveFromBookCopy.verb(owned: book.owned)) {
            Task { await model.remove(notePostID, from: book) }
        }
    }

    @ViewBuilder
    private func chapterMenu(
        _ section: ReadingSection, book: Reading, snapshot: BookPanelModel.Snapshot
    ) -> some View {
        if BookPanelBrain.chapterMove(section.id, up: true, sections: snapshot.sections) != nil {
            Button(CapabilityRegistry.capability(.moveChapterUpInBook).verb) {
                Task { await model.moveChapter(section.id, in: book, up: true) }
            }
        }
        if BookPanelBrain.chapterMove(section.id, up: false, sections: snapshot.sections) != nil {
            Button(CapabilityRegistry.capability(.moveChapterDownInBook).verb) {
                Task { await model.moveChapter(section.id, in: book, up: false) }
            }
        }
    }

    // MARK: - "appears in N gatherings" (names on click — §15, ruled)

    @ViewBuilder
    private func gatheringsLine(_ gatherings: [Reading]) -> some View {
        if let line = BookPanelCopy.gatheringsLine(count: gatherings.count) {
            VStack(alignment: .leading, spacing: 4) {
                Divider().overlay(tokens.line)
                Button {
                    gatheringsOpen.toggle()
                    if gatheringsOpen {
                        Task { wornTags = await model.wornRuleTags(gatherings) }
                    }
                } label: {
                    Text(tokens.chromeLabel(line + (gatheringsOpen ? " \u{25BE}" : " \u{25B8}")))
                        .font(tokens.small)
                        .foregroundStyle(tokens.muted)
                        .lineLimit(1)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(BookPanelCopy.gatheringsHelp)
                if gatheringsOpen {
                    ForEach(gatherings, id: \.id) { gathering in
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Button(gathering.name) {
                                model.open(book: gathering, at: postID)
                            }
                            .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .primary))
                            .help(BookPanelCopy.openGatheringHelp(gathering.name))
                            // VX-354: the gathering's marks, right after its
                            // name (the Bookcase row's seat).
                            readingMarks(gathering)
                            Spacer(minLength: 4)
                            // §20: a gathering holds no membership — its
                            // honest door is the tag the note wears.
                            ForEach(wornTags[gathering.id] ?? [], id: \.id) { tag in
                                Button(RemoveFromBookCopy.removeTagRowWord(path: tag.path)) {
                                    Task {
                                        await model.removeTag(tag, from: gathering)
                                        wornTags = await model.wornRuleTags(
                                            membership.gatherings(for: postID))
                                    }
                                }
                                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                                .help(RemoveFromBookCopy.removeTagHelp(gathering: gathering.name))
                            }
                        }
                    }
                }
            }
        }
    }
}

#if DEBUG
/// VX-21: whether each mounted chapter row DRAWS its ⠿ grip (the slot is
/// always laid out; the opacity is the drawing), keyed by the chapter's id —
/// the probe pattern (`BookFilterProbe`), so a pin reads what the panel drew
/// rather than what the brain would say.
@MainActor
enum BookPanelGripProbe {
    static var drawn: [String: Bool] = [:]
}

/// VX-356: the open-note mark each mounted chapter row DRAWS, keyed by the
/// chapter's id (the grip probe's pattern) — so a pin reads what the panel
/// drew in a voice, not only what the brain would say.
@MainActor
enum BookPanelMarkProbe {
    static var drawn: [String: BookPanelBrain.OpenNoteMark] = [:]
}
#endif

// MARK: - The panel's drop site (its private token only)

private struct PanelDropSite: ViewModifier {
    let lineID: String
    @Binding var target: String?
    /// Where the drag's line stands now (`BookPanelBrain.dropLine`); this
    /// row draws it when it names this row.
    let lit: BookPanelBrain.DropLine?
    let tokens: VoiceTokens
    /// The panel's drop handler (`BookPanelModel.accept`): true when the drop
    /// is the panel's to run.
    let onDrop: @MainActor ([BookPanelDragToken]) -> Bool

    func body(content: Content) -> some View {
        content
            .dropDestination(for: BookPanelDragToken.self) { items, _ in
                onDrop(items)
            } isTargeted: { targeted in
                hover(targeted)
            }
            // The insertion hairline, where the thing in flight lands: above
            // this row, or just under it (under a chapter's name, or under the
            // last row for the end) — and nowhere the drop would change nothing.
            .overlay(alignment: .top) {
                if lit == .above(lineID) {
                    Rectangle().fill(tokens.ring).frame(height: 2)
                        #if DEBUG
                        .panelDropLineProbe(BookPanelDropProbe.lineName(above: lineID))
                        #endif
                }
            }
            .overlay(alignment: .bottom) {
                if lit == .below(lineID) {
                    Rectangle().fill(tokens.ring).frame(height: 2)
                        #if DEBUG
                        .panelDropLineProbe(BookPanelDropProbe.lineName(below: lineID))
                        #endif
                        // A zero-height frame on the row's foot, its content
                        // top-aligned: the line hangs DOWN from that edge.
                        .frame(height: 0, alignment: .top)
                        .allowsHitTesting(false)
                }
            }
            .panelDropProbe(lineID, accept: onDrop, targeted: hover)
    }

    private func hover(_ targeted: Bool) {
        if targeted {
            target = lineID
        } else if target == lineID {
            target = nil
        }
    }
}

#if DEBUG
/// **WHERE EACH PANEL ROW STANDS AS A DROP TARGET, AS A TEST ORACLE** — the
/// book page's `LaneDropProbe` for the Book Panel's rows: a SwiftUI
/// `dropDestination` cannot be driven by a synthetic drag in the test host,
/// so a pin reads each row's frame, drives its own hover and drop acts (the
/// closures the real drag calls), and reads where its lit line draws. Keyed
/// by the row's line id (note and chapter ids are unique per store).
@MainActor
enum BookPanelDropProbe {
    struct Region {
        let lineID: String
        var frame: CGRect
        let accept: @MainActor ([BookPanelDragToken]) -> Bool
        let targeted: (Bool) -> Void
    }

    static var regions: [String: Region] = [:]
    /// The lit lines standing now: `above:<line id>` / `below:<line id>`.
    static var lines: [String: CGRect] = [:]

    static func lineName(above lineID: String) -> String { "above:" + lineID }
    static func lineName(below lineID: String) -> String { "below:" + lineID }
}

private struct PanelDropProbeRecorder: ViewModifier {
    let lineID: String
    let accept: @MainActor ([BookPanelDragToken]) -> Bool
    let targeted: (Bool) -> Void

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                BookPanelDropProbe.regions[lineID] = .init(
                    lineID: lineID, frame: frame, accept: accept, targeted: targeted)
            }
            .onDisappear { BookPanelDropProbe.regions[lineID] = nil }
    }
}

private struct PanelDropLineRecorder: ViewModifier {
    let name: String

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                BookPanelDropProbe.lines[name] = frame
            }
            .onDisappear { BookPanelDropProbe.lines[name] = nil }
    }
}
#endif

private extension View {
    /// The DEBUG panel drop-region oracle's recorder; nothing in Release.
    @ViewBuilder
    func panelDropProbe(
        _ lineID: String, accept: @escaping @MainActor ([BookPanelDragToken]) -> Bool,
        targeted: @escaping (Bool) -> Void
    ) -> some View {
        #if DEBUG
        modifier(PanelDropProbeRecorder(lineID: lineID, accept: accept, targeted: targeted))
        #else
        self
        #endif
    }

    /// The DEBUG recorder of where a panel row's LIT line draws.
    @ViewBuilder
    func panelDropLineProbe(_ name: String) -> some View {
        #if DEBUG
        modifier(PanelDropLineRecorder(name: name))
        #else
        self
        #endif
    }
}

private extension View {
    func panelDropSite(
        _ lineID: String, target: Binding<String?>, lit: BookPanelBrain.DropLine?, tokens: VoiceTokens,
        onDrop: @escaping @MainActor ([BookPanelDragToken]) -> Bool
    ) -> some View {
        modifier(PanelDropSite(lineID: lineID, target: target, lit: lit, tokens: tokens, onDrop: onDrop))
    }
}
