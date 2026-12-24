//
//  MobileLibraryView.swift
//  VariorumMobile
//
//  Mobile Stage 3, batch 1 — the Library tab (M7): everything, newest
//  first; search over the standing catalog scope; the bookless filter
//  (the Pool's phone home); the "+ new note" minting door. Voiced chrome
//  in the mockup's register; reading is cheap (P3 — no live editor
//  here).
//

import SwiftUI
import VariorumCore

struct MobileLibraryView<TabBar: View>: View {
    @Bindable var model: MobileLibraryViewModel
    /// The scraps area's model (parity C3 — the third filter's listing;
    /// constructed by the shell beside this view's own model).
    @Bindable var scraps: MobileScrapsModel
    /// The starred set (parity C3): the note rows' star door — the ONE
    /// model the shell threads to every surface with the door.
    @Bindable var stars: MobileStarsModel
    /// **The books listing's model — the SHELF's own, threaded here** (the
    /// filter batch, her #92(a): *"filtering to 'books' lists her books
    /// themselves as openable rows"*).
    ///
    /// It is the SAME instance the Shelf holds, deliberately: `bookshelf` +
    /// the daily designation ride one held observation there
    /// and both tab stacks stay alive by design (`MobileLivenessAuthority` —
    /// *"nothing about visibility ever fires `onDisappear`"*), so a second
    /// model would be a second observation over rows the app is already
    /// watching. Reusing it is also what keeps the row FACES from forking:
    /// `rowName`/`rowMeta` are `MobileShelfFaces`, never a second rule.
    ///
    /// *(The 6c "nothing shared" ruling is about the two RECOVERY rooms'
    /// message slots — an act in one speaking in the other. Nothing here acts:
    /// the Library's book rows open a book and nothing else, so this model's
    /// error and receipt slots are never written from this surface.)*
    ///
    /// **Consequence, stated so nobody re-derives it:** the held observation
    /// belongs to the SHELF root's `.task`, not to this view — one loop for
    /// one model, whichever surface is wearing it. In the app that root is
    /// always mounted, so the rows are there before she can reach this filter;
    /// a harness that mounts THIS view alone must drive the model the way the
    /// app does (`start()` + `refreshTags()`), and the geometry/behaviour pins
    /// do exactly that. A second `start()` here would run a second loop
    /// writing identical values and double `observationTicks`, which
    /// `MobileShelfPerfTests` reads.
    let books: MobileShelfViewModel
    let tokens: VoiceTokens
    /// VM-56 — the wing the phone stands in, named (her SW-1: the wing's
    /// name is the title on every root); nil while unknown.
    var wingName: String? = nil
    /// VM-225 — the wing's name in the path line is the interim wing door
    /// (the shell opens the list); nil in harness use draws the plain line.
    var onWingDoor: (() -> Void)? = nil
    /// The bar's place at the foot (VM-253: the shell hands its reserved place
    /// and draws the one bar over it, outside the band; a harness hands nothing).
    @ViewBuilder let tabBar: () -> TabBar
    let onOpen: (MobileRoute) -> Void
    /// **The Two-rooms doors** (batch 6c — her QUESTIONS #84 ruling). Batch
    /// 4's single `onOpenRecovery` opened a screen holding both states; it
    /// is now two destinations, and the Library is where both doors live:
    /// the path line's 🗑 and the listing's narrowed trailing row. Both nil
    /// in harness/preview use.
    var onOpenTrash: (() -> Void)?
    var onOpenArchive: (() -> Void)?
    /// **VM-68 — the Library is ON SCREEN** (the shell's fact: drawn at all —
    /// the current page, or revealed by a band drag — with its stack at its
    /// root). Its listings are HELD only while this is true; hidden, nothing
    /// is read on a write, and becoming true re-asks. True by default, so a
    /// harness that mounts this view alone gets the shown Library it mounted.
    var isOnScreen: Bool = true

    @State private var query = ""
    /// VM-47 (the walk's W-C2): whether the search field holds the keyboard —
    /// so a page she is not on can give it back (`pageShowing`).
    @FocusState private var searchFocused: Bool
    /// Whether this root's page is the one on screen (the shell's band; true
    /// outside a shell).
    @Environment(\.mobilePageShowing) private var pageShowing
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// **VM-259 — the listing's own scroll, read for the top** (the slim line):
    /// the scroll's memory, held here, its one observed fact the slim/full flag.
    @State private var giveWay = MobileTopGiveWayTracker()
    /// **The full top's height** — measured off the full top itself (its rows
    /// at the current text size), so the listing keeps exactly that room at its
    /// head and the full top lies over the paper's start as it did when it sat
    /// above it. It never changes as the top gives way (the full top keeps its
    /// layout while hidden), so condensing moves no row and no scroll offset.
    @State private var fullTopHeight: CGFloat = 0

    var body: some View {
        let _ = MobileTapProbe.ran(.libraryBody)
        // VM-68: the listings' one task key (the shown question, and whether
        // the Library is on screen) and the scraps' — both stand down while
        // the Library is hidden.
        let hold = model.hold(onScreen: isOnScreen)
        let holdsScraps = isOnScreen && model.filter == .scraps
        // VM-259: the slim line while the list has scrolled on (her pick B).
        let slim = giveWay.slim
        VStack(spacing: 0) {
            // VM-259 (her pick B): the full top — the wing line, the search
            // field, the filter row — lies OVER the listing's head rather than
            // above it, so as she scrolls on it can give way to the one slim
            // line without moving a row: the listing keeps the full top's room
            // at its head (`fullTopHeight`), the top slides off and the slim
            // line takes the band's top. Chrome only — the listing, its hold
            // and its pages are exactly what they were (VM-68). The chrome is
            // declared FIRST, so assistive reading still starts at the top line
            // (a stack is read in its declared order), and drawn over the
            // listing by its z-index.
            ZStack(alignment: .top) {
                ZStack(alignment: .top) {
                    fullTop(slim: slim)
                    if slim {
                        slimLine
                            .transition(.opacity)
                    }
                }
                .animation(.easeOut(duration: 0.22), value: slim)
                .zIndex(1)
                listing
            }
            // VM-61: the Library's error, its delete line and a star refusal
            // speak on the shell's one line (`MobileMessageLine`), never here.
            tabBar()
        }
        .background(tokens.room.ignoresSafeArea())
        // VM-47 (the walk's W-A1, redone): the strips beyond the shell's band —
        // the path line's room above, the bar's room below.
        .mobileEdgeGrounds(top: tokens.room, bottom: tokens.room)
        // VM-68: ONE task holds the listing the filter shows, and only while
        // the Library is on screen; it restarts when the question changes —
        // the sort (parity C3 — a way of looking; nothing is written), the
        // filter, the wing — or the Library comes back on screen, whose first
        // fetch is the return's re-ask (`MobileLibraryViewModel.hold(_:)`).
        .task(id: hold) { await model.hold(hold) }
        // The scraps observation's lifecycle lives HERE (FIX-C3c): the
        // section's body is flat lazy-row content now, so its task
        // moved to stable chrome — it runs while the Scraps filter
        // shows and cancels when the filter leaves, exactly the old
        // section-task lifecycle. VM-68: and while the Library is on
        // screen — hidden, it stands down with the note listings.
        .task(id: holdsScraps) {
            if holdsScraps { await scraps.start() }
        }
        // VM-57: a standing query re-asks when the wing changes.
        .task(id: [model.wingID, query]) { await model.search(query) }
        // PR1's confirm — a real `@Bindable` projection (§15's trap (a))
        // AND `presenting:`, which is the half batch 4 was missing: without
        // it the note to delete was read back AFTER SwiftUI's dismissal had
        // cleared it, so this door confirmed and deleted NOTHING (batch
        // 4.5b's BLOCKER; the rule is at
        // `MobileLibraryViewModel.deleteNotePresented`).
        .alert(
            MobileEditorViewModel.deleteNoteConfirmTitle,
            isPresented: $model.deleteNotePresented,
            presenting: model.pendingDeleteNote
        ) { item in
            Button(tokens.chromeLabel("Delete"), role: .destructive) {
                let model = model
                Task { await model.confirmDeleteNote(item) }
            }
            Button(tokens.chromeLabel("Cancel"), role: .cancel) {}
        } message: { _ in
            Text(MobileEditorViewModel.deleteNoteConfirmDetail)
        }
    }

    /// **The listing** — every row on the paper, under the full top's room at
    /// its head (VM-259), its scroll read for the top (`mobileTopGivesWay`;
    /// while the search field holds the keyboard the top stays whole).
    private var listing: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                // VM-259: the full top's room at the listing's head — the
                // full top lies over it (an empty band, never heard).
                Color.clear
                    .frame(height: fullTopHeight)
                    .accessibilityHidden(true)
                if let hits = model.hits {
                    hitRows(hits)
                } else if model.filter == .scraps {
                    // The scraps area (parity C3): standalone blocks
                    // with their tags, and the mint door.
                    MobileScrapsSection(model: scraps, tokens: tokens)
                } else if model.filter == .books {
                    // #92(a): her books themselves, as openable rows.
                    bookRows
                } else {
                    // Notes — and, under `.all`, her books INTERLEAVED
                    // with them (#93(b)'s union).
                    listingRows
                    // The Archived room's door belongs under a NOTE
                    // listing — it opens archived NOTES (books CAN
                    // archive since 13i-e; the room's BOOKS group is
                    // the owed face, VM-6 (4d)), so it does not trail
                    // the books or scraps listings.
                    // **The rule is this BRANCH**, not a guard inside
                    // the row: the two listings that are not note
                    // listings are rendered above, so a clause on
                    // `filter` here could never be false (the cold
                    // review's m3 — a dead guard reads as a rule and
                    // is not one).
                    archiveRow
                }
            }
            .padding(.horizontal, 8)
        }
        // VM-51 (R-47-1, "prose should not be on the tint"): her rows,
        // previews and search passages on the paper; the path line, the
        // field, the filter row and the tab bar stay on the room.
        .background(tokens.surface)
        // VM-259: the listing's own scroll decides the top — never the
        // listing's hold, its pages or its question.
        .mobileTopGivesWay(giveWay, holdOpen: searchFocused)
    }

    /// **The full top** (VM-255's line, the search field, the filter row) on the
    /// room, measured for the listing's head. Condensed (VM-259), it slides up
    /// off the band's top and fades — under Reduce Motion it only fades — and
    /// is neither touched nor heard; its layout stands, so its height and the
    /// listing's head never move.
    private func fullTop(slim: Bool) -> some View {
        VStack(spacing: 0) {
            pathLine
            searchField
            filterRow
        }
        .background(tokens.room)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { fullTopHeight = $0 }
        .offset(y: slim && !reduceMotion ? -fullTopHeight : 0)
        .opacity(slim ? 0 : 1)
        .allowsHitTesting(!slim)
        .accessibilityHidden(slim)
    }

    /// **The slim line** (VM-259, her pick B): the wing door, the standing
    /// filter as a word, the search glyph — which re-opens the full top and puts
    /// the keyboard in its field — and New Note; ONE 44 pt line where the wing
    /// line stood, its hairline over the list running under it. The trash, the
    /// gear and the filters are one nudge up (or the glyph) away.
    private var slimLine: some View {
        MobileRootTopLine(
            tokens: tokens, wing: wingName, onWingDoor: onWingDoor,
            standing: MobileStandingWord.filter(model.filter, tokens: tokens), edge: true
        ) {
            MobileSearchGlyphDoor(tokens: tokens) { openSearch() }
            newNoteDoor
        }
        .background(tokens.room)
    }

    /// The search glyph's act: the full top back, then the keyboard in its
    /// field (the next turn, once the field is on screen and touchable again).
    private func openSearch() {
        giveWay.reopen()
        Task { @MainActor in searchFocused = true }
    }

    /// **THE ARCHIVE ROOM'S DOOR — the trailing row, NARROWED** (batch 6c;
    /// batch 4's `recoveryRow`). It is the listing's own last row, the
    /// `+ new book` precedent: a list of notes ends with the way to the
    /// notes that left it — and a row is a real Button, a door a pin can
    /// drive (§15's trap (b)), which a `Menu` item is not.
    ///
    /// **What changed is what it CLAIMS.** It said `RecoveryCopy.surfaceName`
    /// — *"Archived & Deleted"* — and opened a screen holding both. Under
    /// Two rooms it says **Archived** and opens only the archive: *"it no
    /// longer claims deletion"*, which is the whole reason that awkward
    /// two-noun name existed. Deletion's door is the path line's 🗑.
    @ViewBuilder
    private var archiveRow: some View {
        if let onOpenArchive {
            Button(action: onOpenArchive) {
                HStack {
                    Text(tokens.chromeLabel(MobileRecoveryDoors.archiveLabel))
                        .phoneType(.control, tokens)
                        .foregroundStyle(tokens.accent)
                    Spacer()
                }
                .padding(.vertical, 11)
                .padding(.horizontal, 12)
                .phoneHitArea(alignment: .leading)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(MobileRecoveryDoors.archiveLabel)
        }
    }

    /// **The top line** (VM-255 — her four changes): the wing's name ALONE, the
    /// wing door (R-260-1 — the page word left; the bar's chip says Library);
    /// trailing, the Trash's door — HERE ONLY ("let's just only show the trash
    /// icon within library"; batch 6c gave it to this line, the analogue of her
    /// Mac B1 ruling) in the Mac's trash glyph, the Mac's writing glyph for New
    /// Note (P33: the Bookcase's twin), and the Settings gear (S-260-1).
    private var pathLine: some View {
        // VM-50: the Bookcase's twin — the same controls, the same one 44 pt
        // line (icon buttons, hit areas touching). VM-259: every root's line is
        // ONE face (`MobileRootTopLine`), full or slim.
        // VM-225: the name is the wing door's (`MobileWingPath`).
        MobileRootTopLine(tokens: tokens, wing: wingName, onWingDoor: onWingDoor) {
            if let onOpenTrash {
                MobileTrashDoor(tokens: tokens, act: onOpenTrash)
            }
            newNoteDoor
            MobileSettingsGear(tokens: tokens)
        }
    }

    /// The root's New Note door — one act on both lines, full and slim (mint,
    /// then open for writing).
    private var newNoteDoor: some View {
        MobileNewNoteGlyphDoor(tokens: tokens) {
            Task {
                if let postID = await model.newNote() {
                    onOpen(.note(postID, focus: true))
                }
            }
        }
    }

    private var searchField: some View {
        TextField(phonePlaceholder: tokens.chromeLabel("Search notes, books…"), text: $query, tokens: tokens)
            .textFieldStyle(.plain)
            .phoneField(tokens)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            // VM-47 (the walk's W-C2): a page that is not on screen never holds
            // the keyboard. When the tab road pops this stack back to its root
            // while the page slides away (P-47-19), the framework hands the
            // field it covered back its first responder; the field gives it up
            // at once while hidden, and on leaving the screen. On the screen —
            // a Back from her hit — that restoration stands, as before.
            .focused($searchFocused)
            .onChange(of: searchFocused) { _, focused in
                if focused && !pageShowing { searchFocused = false }
                // VM-259: the field she types into is never folded away — a
                // focus however it came (her tap at rest, the slim line's search
                // glyph, a restoration at Back) keeps the full top up.
                else if focused { giveWay.reopen() }
            }
            .onChange(of: pageShowing) { _, showing in
                if !showing { searchFocused = false }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
    }

    /// **all · books · notes · bookless · scraps** — her #85's kind doors
    /// joining the provenance ones, through the ONE filter brain
    /// (`MobileFilterRow`, which the Archive room renders too: *"Archived …
    /// needs the same filters that the regular library has"*).
    ///
    /// The sort rides the trailing slot as a GLYPH (#92(b) — *"the width
    /// budget gives at the SORT"*), and its **availability rule is
    /// unchanged**: `.all` only. Bookless keeps the core query's own order,
    /// scraps are pointer-ordered, books order as the SHELF orders (starred
    /// first, then a–z — `MobileShelfViewModel.orderedBooks`, VM-83), and
    /// `.notes` shows the note HALF of `.all`'s union in `.all`'s own order,
    /// so a sort door on any of them could not mean what it says.
    /// *(PROVISIONAL, logged: `.notes` is ordered by the sort `.all` is set
    /// to and cannot change it — one line if she wants the door there too.
    /// The union — her #93(b) — sharpened this rather than settling it: the
    /// two doors no longer name one SET, but they still share one ORDER.)*
    private var filterRow: some View {
        MobileFilterRow(
            doors: MobileListingFilter.libraryDoors,
            selection: model.filter,
            tokens: tokens,
            select: { model.filter = $0 },
            trailing: {
                if model.filter == .all {
                    sortMenu
                }
            })
    }

    /// The four standing stamps (entry date · created · last touched · last
    /// meaningful edit), newest first — **the menu is byte-unchanged; only its
    /// door shrank** (#92(b)). The full verb and the current stamp moved into
    /// the accessibility label, so what an assistive reader hears is strictly
    /// more than the old text door said.
    private var sortMenu: some View {
        Menu {
            ForEach(MobileLibraryViewModel.sortOptions, id: \.self) { option in
                Button {
                    model.setSort(option)
                } label: {
                    if option == model.sort {
                        Label(MobileLibraryViewModel.sortWord(option),
                              systemImage: "checkmark")
                    } else {
                        Text(MobileLibraryViewModel.sortWord(option))
                    }
                }
            }
        } label: {
            Image(systemName: MobileSortDoor.symbol)
                .phoneType(.meta, tokens)
                .foregroundStyle(tokens.accent)
                // VM-49: 44 tall; its width stays the glyph's (#92(b)'s
                // budget — the full 44 × 44 is the Library's sort, VM-90).
                .frame(minHeight: PhoneMetrics.touchMinimum)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(
            MobileSortDoor.label(
                sortWord: MobileLibraryViewModel.sortWord(model.sort)))
    }

    /// **BOOKS AS ROWS** — her #92(a): *"filtering to 'books' lists her books
    /// themselves as openable rows"*, and the Library becomes the surface that
    /// really does hold everything.
    ///
    /// **The faces are the SHELF's, through the existing brain** — never a
    /// second row-rendering rule: `rowName` is `MobileShelfFaces.name` (the
    /// stored name plus the finished " ✓" state) and `rowMeta` is
    /// `MobileShelfFaces.meta` (LK5's order — count · tags · daily). The order
    /// is `MobileShelfViewModel.orderedBooks`, so a book sits where the Shelf puts it.
    /// A row opens the book's CONTENTS, which is exactly what the Shelf's row
    /// does (P35's ruled inversion).
    ///
    /// **What a row deliberately does NOT carry:** the Shelf row's long-press
    /// acts (pin · star · delete). This is a LISTING, not a second shelf — and
    /// duplicating three acts is duplicating three confirms and two message
    /// slots. Recorded as a call in the batch record.
    @ViewBuilder
    private var bookRows: some View {
        let windowed = model.windowedBooks(books.orderedBooks)
        if windowed.rows.isEmpty {
            Text(tokens.chromeLabel(MobileListingFilter.noBooksLine))
                .phoneType(.meta, tokens)
                .foregroundStyle(tokens.phone.muted)
                .padding(.vertical, 24)
                .accessibilityLabel(MobileListingFilter.noBooksLine)
        }
        ForEach(windowed.rows, id: \.reading.id) { book in
            bookRow(book)
        }
        booksTruncationLine(windowed)
    }

    /// **ONE BOOK ROW, ONE RULE** — rendered identically under the `.books`
    /// door and inside `.all`'s union (#93(b)), because a book that read two
    /// ways depending on which door found it would be exactly the second
    /// row-rendering rule this batch refused to grow.
    ///
    /// The faces are the SHELF's (`MobileShelfFaces` through the shelf
    /// model), and each is computed ONCE per row — the cold review's n7: a
    /// body that asked `rowName`/`rowMeta` twice made a smart book pay two
    /// JSON decodes of its query spec on every evaluation, and the Shelf's
    /// own row already computes once.
    private func bookRow(_ book: Queries.ShelfBook) -> some View {
        let name = books.rowName(for: book)
        let meta = books.rowMeta(for: book)
        return Button {
            onOpen(.book(book.reading.id))
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(tokens.chromeLabel(name))
                    .phoneType(.rowTitle, tokens)
                    .foregroundStyle(
                        book.reading.locked ? tokens.accent : tokens.ink)
                    .lineLimit(1)
                Spacer(minLength: 12)
                Text(tokens.chromeLabel(meta))
                    .phoneType(.meta, tokens)
                    .foregroundStyle(tokens.phone.muted)
                    .lineLimit(1)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .phoneHitArea(alignment: .leading)
        }
        .buttonStyle(.plain)
        // Plain, and it carries the META as well as the name — an
        // explicit label REPLACES the one SwiftUI would compose from the
        // row's children, so a name-only label would have dropped the
        // count and tags out of the accessibility tree while the Shelf's
        // own rows still spoke them (measured; the rule is
        // `MobileShelfFaces.spokenRow`).
        .accessibilityLabel(MobileShelfFaces.spokenRow(name: name, meta: meta))
    }

    /// **THE BOOKS LISTING'S TRUNCATION SENTENCE — TWO NUMBERS** (the cold
    /// review's m4). The filterless rooms say *"Showing the first N."*
    /// because their windows sit over a probe (`window + 1`) and the total is
    /// genuinely unknown. This listing's is not: the books arrive WHOLE
    /// (`Queries.bookshelf` takes no limit — author-scale by core's own
    /// contract) and the window is a RENDER window, so the exact total is in
    /// hand and its same-surface neighbour, the scraps area, already speaks
    /// the two-number form. Saying less than is known is the omission this
    /// fixes.
    @ViewBuilder
    private func booksTruncationLine(
        _ windowed: (rows: [Queries.ShelfBook], truncated: Bool)
    ) -> some View {
        if windowed.truncated {
            let marker = MobileRoomListing.truncationMarker(
                shown: windowed.rows.count, of: books.orderedBooks.count)
            Text(tokens.chromeLabel(marker))
                .phoneType(.meta, tokens)
                .foregroundStyle(tokens.phone.muted)
                .padding(.vertical, 16)
                .padding(.horizontal, 12)
                .accessibilityLabel(marker)
        }
    }

    /// **THE LISTING — notes, and under `.all` HER BOOKS WITH THEM**
    /// (#93(b), verbatim: *"All should be a book + notes union - otherwise it
    /// just doesn't make sense"*).
    ///
    /// The interleave is the model's pure brain (`MobileLibraryViewModel
    /// .union` — the stamp mapping is PROVISIONAL and recorded there); what
    /// this body does is render each kind through the row rule it already
    /// had. Under `.notes` and `.bookless` the book set is empty, so those
    /// doors show exactly what they showed before.
    ///
    /// The books half keeps the `.books` filter's own WINDOW, and its
    /// truncation sentence rides the union too — a book that is not loaded is
    /// not loaded under either door.
    ///
    /// **VM-68 — the NOTE half is a page, never a cap** (it used to cut
    /// silently at 200): a note row coming on screen near the end of what is
    /// listed asks for the next page (`rowAppeared`), so every note is
    /// reachable by scrolling. No marker and no button — the rows simply
    /// continue, the Mac Library's own precedent.
    @ViewBuilder
    private var listingRows: some View {
        let shelved: (rows: [Queries.ShelfBook], truncated: Bool) =
            model.filter == .all
            ? model.windowedBooks(books.orderedBooks)
            : (rows: [], truncated: false)
        // Act 0 (main-side, carried across the VM-5 merge): the Library had
        // NO empty state at all — an empty store showed a path line, a
        // search field, a filter row and nothing else, which reads as a
        // broken app rather than a new one. Under the union listing the
        // guard also requires the BOOKS half empty — under `.all` with books
        // present, "no notes yet" over real rows would lie (`.books` renders
        // via bookRows and never reaches this body — the round-1 NIT 2).
        // Only the plain listing speaks; the Scraps filter has its own
        // line, and a search's "Nothing found." is a different fact.
        // **VM-5 whole-round pass, MINOR 2:** WHICH line is the model's pure
        // rule (`emptyListing`) — the trio is a claim about the STORE, so the
        // Bookless door over notes that are all in books says its own line
        // instead of "No notes yet." (The old `filter != .scraps` clause is
        // gone with the guard: this body never runs under Scraps, and the
        // rule answers nil there anyway.)
        switch model.emptyListing(booksShown: shelved.rows.count) {
        case .storeEmpty?:
            VStack(spacing: 6) {
                Text(tokens.chromeLabel(MobileEmptyStoreCopy.noNotes))
                // VM-255: the door is the writing glyph now, so the line SHOWS
                // it — the door's own symbol, never a word it no longer wears —
                // and says its name to an assistive reader.
                Text("\(Image(systemName: MobileNewNoteDoor.symbol)) \(tokens.chromeLabel(MobileEmptyStoreCopy.noNotesDoorTail))")
                    .accessibilityLabel(tokens.chromeLabel(MobileEmptyStoreCopy.noNotesDoor))
                Text(tokens.chromeLabel(MobileEmptyStoreCopy.signIn))
                    .foregroundStyle(tokens.phone.muted)
            }
            .phoneType(.meta, tokens)
            .foregroundStyle(tokens.phone.muted)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        case .noBookless?:
            // The books listing's empty-line shape (`bookRows`), and its
            // accessibility rule: the plain sentence, never voice-cased.
            Text(tokens.chromeLabel(MobileListingFilter.noBooklessLine))
                .phoneType(.meta, tokens)
                .foregroundStyle(tokens.phone.muted)
                .padding(.vertical, 24)
                .accessibilityLabel(MobileListingFilter.noBooklessLine)
        case nil:
            EmptyView()
        }
        ForEach(model.rows(books: shelved.rows)) { row in
            switch row {
            case .note(let item): noteRow(item)
            case .book(let book): bookRow(book)
            }
        }
        booksTruncationLine(shelved)
    }

    private func noteRow(_ item: Queries.TimelineItem) -> some View {
        Button {
            onOpen(.note(item.postID, focus: false))
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(MobileLibraryViewModel.rowTitle(item))
                    .phoneType(.rowTitle, tokens)
                    .foregroundStyle(tokens.ink)
                    .lineLimit(1)
                Spacer(minLength: 12)
                if let day = item.entryDate {
                    Text(day)
                        .phoneType(.meta, tokens)
                        .foregroundStyle(tokens.phone.muted)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .phoneHitArea(alignment: .leading)
        }
        .buttonStyle(.plain)
        // VM-68: near the end of what is listed, the next page is asked for.
        .onAppear {
            if let listing = model.shownListing { model.rowAppeared(item.postID, in: listing) }
        }
        // Star (parity C3, her ruling 10): the note row's long-press
        // — the Mac's own row-menu placement, the phone's grammar.
        .contextMenu {
            let target = StarTarget.post(item.postID)
            Button(tokens.chromeLabel(
                MobileStarsModel.doorTitle(starred: stars.isStarred(target)))) {
                let stars = stars
                let model = model
                Task {
                    await stars.toggle(target, from: .library)
                    // VM-64 ladder round 2, finding 1: a ★ can move a Bookless
                    // row past the first page out of (or into) the loose class.
                    model.rowStarLanded()
                }
            }
            // Delete the note (round 2 batch 4 — PR1): the row's
            // long-press, beside Star, the phone's established
            // row-menu grammar. Move to Trash; the model confirms.
            Button(
                tokens.chromeLabel(MobileEditorViewModel.deleteNoteTitle),
                role: .destructive
            ) {
                model.requestDeleteNote(item)
            }
        }
    }

    @ViewBuilder
    private func hitRows(_ hits: [Queries.CatalogHit]) -> some View {
        if hits.isEmpty {
            Text(tokens.chromeLabel("Nothing found."))
                .phoneType(.meta, tokens)
                .foregroundStyle(tokens.phone.muted)
                .padding(.vertical, 24)
        }
        ForEach(Array(hits.enumerated()), id: \.offset) { _, hit in
            if let route = MobileLibraryViewModel.destination(for: hit) {
                Button {
                    onOpen(route)
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(hit.title)
                            .phoneType(.rowTitle, tokens)
                            .foregroundStyle(tokens.ink)
                            .lineLimit(1)
                        Spacer(minLength: 12)
                        Text(tokens.chromeLabel(hitDetail(hit)))
                            .phoneType(.meta, tokens)
                            .foregroundStyle(tokens.phone.muted)
                            .lineLimit(1)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .phoneHitArea(alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func hitDetail(_ hit: Queries.CatalogHit) -> String {
        switch hit.kind {
        case .book: return hit.detail ?? "book"
        case .post: return hit.detail ?? "note"
        case .block: return hit.detail.map { "block · \($0)" } ?? "block"
        }
    }
}
