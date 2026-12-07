//
//  BookListPanelTests.swift
//  VariorumTests (Mac)
//
//  **VX-1105 — the book's List shows the selected note beside it, as the
//  Library does** (the VX-1101 run, batch 2). Her words: *"list: unlike the
//  library, it's not bringing up the contents of the note in a sidebar. that's
//  one of the main functionalities that I wanted, so I'd add that."*; the shape
//  RULED as a set: *"list panel as library's: yes, that's fine."*
//
//  A ruled Improvement, so state and geometry pins (not red-on-old):
//    · the RULE, pure — which note the panel shows, and when an open panel
//      closes itself;
//    · the List's model — a row's act selects and opens; Close keeps the
//      selection;
//    · MOUNTED, the whole book in a real window (the List mounted pins' rig):
//      a row's act shows the panel with that note's title and text, a second
//      row swaps it, the panel's own Close hides it and keeps the selection,
//      another mode hides it, a carried selection shows none, the selected
//      note's departure closes it for good, a dial look and a title edit keep
//      it, and its own Open is the book's one open door (Write);
//    · the WIDTH, both voices, the default window down to the navigator's
//      floor: the panel takes the Library's width over the List pane's own,
//      stands whole on the window, and its Close with it — the list gives way.
//
//  The row's CLICK is the act `BookListModel.selectRow(_:on:)` the row calls
//  (`BookListView.row`); a real click on the whole List under the rig's event
//  pump is the catalog's hang class (the List suites' own note), so the
//  mounted pins press the act and the panel's own doors (`InfoPanelOracle`).
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

private func panelEntry(_ id: String, _ title: String) -> Queries.ReadingEntry {
    Queries.ReadingEntry(postID: id, title: title, entryDate: nil, sectionPath: nil)
}

// MARK: - The rule (pure)

@Suite("VX-1105 — the List panel's rule (pure)", .leftWindowsLetGo)
struct BookListPanelRuleTests {
    @Test func thePanelShowsTheSelectionOnlyWhileOpenAndListed() {
        let entries = [panelEntry("a", "alpha"), panelEntry("b", "beta")]
        #expect(BookListPanel.shownNote(open: true, selected: "b", entries: entries)?.postID == "b",
                "open, the selection listed: the panel shows it")
        #expect(BookListPanel.shownNote(open: false, selected: "b", entries: entries) == nil,
                "closed: no panel, whatever is selected (a carried selection, after Close)")
        #expect(BookListPanel.shownNote(open: true, selected: nil, entries: entries) == nil,
                "nothing selected: no panel")
        #expect(BookListPanel.shownNote(open: true, selected: "gone", entries: entries) == nil,
                "a note that left the entries (deleted, archived, removed, out of the window): no panel")
        #expect(BookListPanel.shownNote(open: true, selected: "a", entries: [])?.postID == nil)
    }

    @Test func anOpenPanelClosesItselfOnlyWhenItHasNothingToShow() {
        let entries = [panelEntry("a", "alpha"), panelEntry("b", "beta")]
        #expect(BookListPanel.staysOpen(open: true, selected: "a", entries: entries))
        #expect(!BookListPanel.staysOpen(open: true, selected: nil, entries: entries),
                "a navigator chapter row clears the selection: the panel closes")
        #expect(!BookListPanel.staysOpen(open: true, selected: "gone", entries: entries),
                "the note left: the panel closes")
        // A re-order (a dial pick) or a renamed title is the same note, listed.
        let reordered = [panelEntry("b", "beta, renamed"), panelEntry("a", "alpha")]
        #expect(BookListPanel.staysOpen(open: true, selected: "a", entries: reordered))
        #expect(BookListPanel.shownNote(open: true, selected: "b", entries: reordered)?.displayTitle
                == "beta, renamed", "the panel's title is the entry's — a rename shows")
    }
}

// MARK: - The List's model (state)

@MainActor
@Suite("VX-1105 — the List panel's state on the List's model", .serialized, .leftWindowsLetGo)
struct BookListPanelStateTests {
    @Test func aRowsActSelectsAndOpensAndCloseKeepsTheSelection() async throws {
        try await withMintLandingBook(posts: 3) { session, db, readingID, postIDs, _ in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { try Queries.assembleReading($0, readingID: readingID) })
            let list = BookListModel()
            #expect(!list.panelOpen, "a fresh List shows no panel")
            list.selectRow(postIDs[1], on: model)
            #expect(model.listSelectedPostID == postIDs[1], "the row's act selects (the box's note)")
            #expect(list.panelOpen, "…and opens the panel")
            list.selectRow(postIDs[2], on: model)
            #expect(model.listSelectedPostID == postIDs[2] && list.panelOpen, "another row: still open, on it")
            list.closePanel()
            #expect(!list.panelOpen, "Close hides it")
            #expect(model.listSelectedPostID == postIDs[2], "…and keeps the selection")
            list.closePanel()
            #expect(!list.panelOpen, "idempotent")
        }
    }
}

// MARK: - Mounted

/// The open door's landings a mounted book asked for.
@MainActor
private final class PanelLandings {
    var landings: [BookOpenDoor.Landing] = []
}

@MainActor
@Suite("VX-1105 — the List panel, mounted", .serialized, .leftWindowsLetGo)
struct BookListPanelMountedTests {
    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(
        _ window: NSWindow, _ hosting: NSView, until predicate: () -> Bool = { false }, maxTurns: Int = 200
    ) async {
        for _ in 0..<maxTurns {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
            if predicate() { return }
        }
    }

    private func entries(_ db: AppDatabase, _ readingID: String) async throws -> [Queries.ReadingEntry] {
        try await db.read { try Queries.assembleReading($0, readingID: readingID) }
    }

    private func blockIDs(_ db: AppDatabase, of postID: String) async throws -> [String] {
        try await db.read { try Queries.renderPost($0, containerID: postID).map(\.blockID) }
    }

    /// The whole book in a real window, in List, with the List's model and the
    /// open door's road handed in.
    private func mountList(
        _ session: AppSession, _ db: AppDatabase, _ readingID: String,
        before: (BookViewModel) -> Void = { _ in },
        _ body: @MainActor (BookViewModel, BookStructureModel, BookListModel, PanelLandings, NSWindow, NSView)
            async throws -> Void
    ) async throws {
        #if DEBUG
        InfoPanelOracle.reset()
        BookListPanelProbe.reset()
        BookListProbe.reset()
        #endif
        let model = BookViewModel(session: session, readingID: readingID)
        await model.adopt(try await entries(db, readingID))
        before(model)
        let structure = BookStructureModel(session: session, readingID: readingID)
        structure.adopt(try await db.read { db in
            .init(
                reading: try Queries.reading(db, id: readingID),
                sections: try Queries.readingSections(db, readingID: readingID),
                deletedSections: [],
                assignments: try Queries.sectionAssignments(db, readingID: readingID))
        })
        structure.mode = .list
        let list = BookListModel()
        let landings = PanelLandings()
        let window = NSWindow(
            contentRect: NSRect(x: 60, y: 60, width: 1100, height: 700),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .aqua)
        defer {
            window.orderOut(nil)
            window.contentView = nil
            window.close()
        }
        let hosting = NSHostingView(
            rootView: BookView(
                session: session, readingID: readingID, model: model, structure: structure,
                onOpenSearchHit: { landings.landings.append($0) },
                list: list)
                .environment(ThemeStore(session: session)))
        hosting.frame = NSRect(x: 0, y: 0, width: 1100, height: 700)
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        await settle(window, hosting, until: { !BookListProbe.appeared.isEmpty })
        try await body(model, structure, list, landings, window, hosting)
    }

    /// A row's act shows the panel beside the List with THAT note's title and
    /// its rendered text; a second row swaps the note.
    @Test func aRowClickShowsTheNoteBesideTheListAndASecondRowSwapsIt() async throws {
        #if DEBUG
        try await withMintLandingBook(posts: 6, chapters: 2) { session, db, readingID, postIDs, _ in
            try await mountList(session, db, readingID) { model, _, list, _, window, hosting in
                #expect(BookListPanelProbe.panelFrame == nil, "the premise: no panel before a click")
                let first = postIDs[1]
                list.selectRow(first, on: model)
                let blocks = try await blockIDs(db, of: first)
                await settle(window, hosting, until: {
                    InfoPanelOracle.shownSubject?.id == first
                        && Set(InfoPanelOracle.shownBlockIDs).isSuperset(of: blocks)
                })
                #expect(InfoPanelOracle.shownSubject == LibraryInfoPanel.Subject.note(id: first, title: "note 1"),
                        "the panel shows the clicked note, by the title the book gives it")
                #expect(Set(InfoPanelOracle.shownBlockIDs).isSuperset(of: blocks),
                        "…and its rendered text (every block realized)")
                let panel = try #require(BookListPanelProbe.panelFrame, "the panel stands beside the List")
                let pane = try #require(BookListPanelProbe.paneFrame)
                #expect(abs(panel.maxX - pane.maxX) <= 1, "on the List's RIGHT (\(panel) in \(pane))")

                let second = postIDs[4]
                InfoPanelOracle.shownBlockIDs = []
                list.selectRow(second, on: model)
                let secondBlocks = try await blockIDs(db, of: second)
                await settle(window, hosting, until: {
                    InfoPanelOracle.shownSubject?.id == second
                        && Set(InfoPanelOracle.shownBlockIDs).isSuperset(of: secondBlocks)
                })
                #expect(InfoPanelOracle.shownSubject == LibraryInfoPanel.Subject.note(id: second, title: "note 4"), "another row swaps it")
                #expect(Set(InfoPanelOracle.shownBlockIDs).isSuperset(of: secondBlocks))
            }
        }
        #endif
    }

    /// The panel's OWN Close hides it and leaves the selection; the next row
    /// click shows it again.
    @Test func thePanelsCloseHidesItAndKeepsTheSelection() async throws {
        #if DEBUG
        try await withMintLandingBook(posts: 4) { session, db, readingID, postIDs, _ in
            try await mountList(session, db, readingID) { model, _, list, _, window, hosting in
                list.selectRow(postIDs[2], on: model)
                await settle(window, hosting, until: { InfoPanelOracle.closeDoor != nil })
                let close = try #require(InfoPanelOracle.closeDoor, "the panel drew its Close")
                close()
                await settle(window, hosting, until: { BookListPanelProbe.panelFrame == nil })
                #expect(BookListPanelProbe.panelFrame == nil, "Close hides the panel")
                #expect(!list.panelOpen)
                #expect(model.listSelectedPostID == postIDs[2], "…and keeps the selection")
                list.selectRow(postIDs[2], on: model)
                await settle(window, hosting, until: { BookListPanelProbe.panelFrame != nil })
                #expect(InfoPanelOracle.shownSubject?.id == postIDs[2], "the next row click shows it again")
            }
        }
        #endif
    }

    /// Leaving List hides it; coming back with the note still selected shows
    /// none until her next row click.
    @Test func anotherModeHidesItAndComingBackShowsNoneUntilARowClick() async throws {
        #if DEBUG
        try await withMintLandingBook(posts: 4) { session, db, readingID, postIDs, _ in
            try await mountList(session, db, readingID) { model, structure, list, _, window, hosting in
                list.selectRow(postIDs[1], on: model)
                await settle(window, hosting, until: { BookListPanelProbe.panelFrame != nil })
                #expect(BookListPanelProbe.panelFrame != nil, "the premise: the panel shows")
                structure.mode = .outline
                await settle(window, hosting, until: { InfoPanelOracle.shownSubject == nil })
                #expect(InfoPanelOracle.shownSubject == nil && BookListPanelProbe.panelFrame == nil,
                        "another mode: no panel")
                #expect(!list.panelOpen, "leaving List closed it")
                structure.mode = .list
                await settle(window, hosting, until: { !BookListProbe.appeared.isEmpty })
                await settle(window, hosting, maxTurns: 20)
                #expect(model.listSelectedPostID == postIDs[1], "the selection came back with List")
                #expect(BookListPanelProbe.panelFrame == nil && InfoPanelOracle.shownSubject == nil,
                        "…and no panel until her next row click")
            }
        }
        #endif
    }

    /// Arriving in List with a note already selected (B3-11's carried
    /// selection) shows no panel.
    @Test func aCarriedSelectionShowsNoPanel() async throws {
        #if DEBUG
        try await withMintLandingBook(posts: 4) { session, db, readingID, postIDs, _ in
            try await mountList(session, db, readingID, before: { $0.noteListSelection(postIDs[3]) }) {
                model, _, list, _, window, hosting in
                await settle(window, hosting, maxTurns: 20)
                #expect(model.listSelectedPostID == postIDs[3], "the premise: a carried selection")
                #expect(!list.panelOpen && BookListPanelProbe.panelFrame == nil, "no panel until a row click")
            }
        }
        #endif
    }

    /// The selected note leaving the book's entries closes the panel — and a
    /// later selection that is not a row click (a navigator note row) does
    /// not bring it back.
    @Test func theSelectedNotesDepartureClosesItForGood() async throws {
        #if DEBUG
        try await withMintLandingBook(posts: 4) { session, db, readingID, postIDs, _ in
            try await mountList(session, db, readingID) { model, _, list, _, window, hosting in
                let leaving = postIDs[2]
                list.selectRow(leaving, on: model)
                await settle(window, hosting, until: { InfoPanelOracle.shownSubject?.id == leaving })
                #expect(InfoPanelOracle.shownSubject?.id == leaving, "the premise: the panel shows it")
                _ = try session.operations.removePostFromReading(leaving, from: readingID)
                // Hosted `.task` callbacks don't fire under the test host: the
                // book's rows are handed to the model by hand.
                await model.adopt(try await entries(db, readingID))
                await settle(window, hosting, until: { BookListPanelProbe.panelFrame == nil })
                #expect(BookListPanelProbe.panelFrame == nil && InfoPanelOracle.shownSubject == nil,
                        "the note left the book: the panel closes")
                #expect(!list.panelOpen, "…for good")
                model.noteListSelection(postIDs[0])   // the navigator's note row in List
                await settle(window, hosting, maxTurns: 20)
                #expect(BookListPanelProbe.panelFrame == nil, "a navigator selection never reopens it")
            }
        }
        #endif
    }

    /// A dial look (the order changes, the note stays) and a title edit
    /// elsewhere keep the panel open — the title follows.
    @Test func aDialLookAndATitleEditKeepItOpen() async throws {
        #if DEBUG
        try await withMintLandingBook(posts: 4) { session, db, readingID, postIDs, _ in
            try await mountList(session, db, readingID) { model, _, list, _, window, hosting in
                let shown = postIDs[1]
                list.selectRow(shown, on: model)
                await settle(window, hosting, until: { InfoPanelOracle.shownSubject?.id == shown })
                model.viewOrder = Queries.ReadingOrder(field: .createdAt, direction: .desc)
                await settle(window, hosting, maxTurns: 20)
                #expect(InfoPanelOracle.shownSubject?.id == shown && list.panelOpen, "a dial look keeps it")
                try session.operations.renameContainer(shown, title: "note 1, renamed")
                await model.adopt(try await entries(db, readingID))
                await settle(window, hosting, until: { InfoPanelOracle.shownSubject?.title == "note 1, renamed" })
                #expect(InfoPanelOracle.shownSubject == LibraryInfoPanel.Subject.note(id: shown, title: "note 1, renamed"),
                        "a title edit elsewhere keeps it, and its title follows")
                #expect(list.panelOpen)
            }
        }
        #endif
    }

    /// The panel's Open is the book's ONE open door: Write, at the note.
    @Test func thePanelsOpenIsTheBooksOneOpenDoor() async throws {
        #if DEBUG
        try await withMintLandingBook(posts: 3) { session, db, readingID, postIDs, _ in
            try await mountList(session, db, readingID) { model, _, list, landings, window, hosting in
                list.selectRow(postIDs[0], on: model)
                await settle(window, hosting, until: { InfoPanelOracle.openDoor != nil })
                let open = try #require(InfoPanelOracle.openDoor, "the panel drew its Open")
                open()
                await settle(window, hosting, until: { !landings.landings.isEmpty })
                #expect(landings.landings.map(\.postID) == [postIDs[0]], "the book's open door, once")
                #expect(landings.landings.first?.mode == .write, "…landing in Write")
            }
        }
        #endif
    }
}

// MARK: - The width (both voices)

@MainActor
@Suite("VX-1105 — the List panel's width: the Library's rule, whole on the window", .serialized, .leftWindowsLetGo)
struct BookListPanelWidthTests {
    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(_ window: NSWindow, _ hosting: NSView, turns: Int = 30, until done: () -> Bool = { false }) async {
        for _ in 0..<turns {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
            if done() { return }
        }
    }

    /// **The panel takes its width first and stays whole.** The default
    /// window down past the navigator's floor (the navigator at its floor —
    /// the remembered width put back as found): the panel's width is the
    /// Library's rule over the List pane's own width, it ends inside the
    /// window, it never draws under its floor while the pane can hold one,
    /// and its Close stands inside it — the list column, never the panel,
    /// gives way.
    @Test(arguments: [ThemeVoice.terminal, .study])
    func thePanelTakesItsWidthFirstAndStaysWholeOnTheWindow(voice: ThemeVoice) async throws {
        #if DEBUG
        let defaults = UserDefaults.standard
        let remembered = defaults.object(forKey: BookNavigatorLayout.widthKey)
        defer {
            if let remembered { defaults.set(remembered, forKey: BookNavigatorLayout.widthKey) }
            else { defaults.removeObject(forKey: BookNavigatorLayout.widthKey) }
        }
        defaults.set(Double(BookNavigatorLayout.minimumWidth), forKey: BookNavigatorLayout.widthKey)
        try await withMintLandingBook(posts: 8, chapters: 2) { session, db, readingID, postIDs, _ in
            try session.operations.setThemeVoice(voice)
            let theme = ThemeStore(session: session)
            let observing = Task { await theme.start() }
            defer { observing.cancel() }
            InfoPanelOracle.reset()
            BookListPanelProbe.reset()
            BookListProbe.reset()
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { try Queries.assembleReading($0, readingID: readingID) })
            let structure = BookStructureModel(session: session, readingID: readingID)
            structure.adopt(try await db.read { db in
                .init(
                    reading: try Queries.reading(db, id: readingID),
                    sections: try Queries.readingSections(db, readingID: readingID),
                    deletedSections: [],
                    assignments: try Queries.sectionAssignments(db, readingID: readingID))
            })
            structure.mode = .list
            let list = BookListModel()
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: 1100, height: 700),
                styleMask: [.titled, .resizable], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.appearance = NSAppearance(named: .aqua)
            defer {
                window.orderOut(nil)
                window.contentView = nil
                window.close()
            }
            let hosting = NSHostingView(
                rootView: BookView(
                    session: session, readingID: readingID, model: model, structure: structure, list: list)
                    .environment(theme))
            hosting.frame = NSRect(x: 0, y: 0, width: 1100, height: 700)
            window.contentView = hosting
            window.orderFrontRegardless()
            await settle(window, hosting, until: { theme.settings.voice == voice && !BookListProbe.appeared.isEmpty })
            #expect(theme.settings.voice == voice, "the premise: the voice")
            list.selectRow(postIDs[3], on: model)
            await settle(window, hosting, until: { BookListPanelProbe.panelFrame != nil })

            var faults: [String] = []
            for width: CGFloat in [1100, 900, 760, 640, 560, 480] {
                window.setContentSize(NSSize(width: width, height: 700))
                hosting.frame = NSRect(x: 0, y: 0, width: width, height: 700)
                await settle(window, hosting)
                guard let panel = BookListPanelProbe.panelFrame,
                      let pane = BookListPanelProbe.paneFrame,
                      let close = InfoPanelOracle.closeFrame
                else {
                    faults.append("\(width): the panel or its Close was not measured")
                    continue
                }
                print("[VX-1105 panel] \(voice) · window \(width) · pane \(pane) · panel \(panel) · close \(close)")
                // The group is the 1-pt divider + the panel.
                let wanted = LibraryPanelLayout.width(total: pane.width) + 1
                if abs(panel.width - wanted) > 1 {
                    faults.append("\(width): the group is \(panel.width) wide, the rule says \(wanted)")
                }
                if panel.maxX > width + 0.5 { faults.append("\(width): the panel ends at \(panel.maxX), past the window") }
                if panel.minX < pane.minX - 0.5 { faults.append("\(width): the panel starts before its pane") }
                if pane.width - 1 >= LibraryPanelLayout.minimum, panel.width - 1 < LibraryPanelLayout.minimum - 0.5 {
                    faults.append("\(width): the panel is \(panel.width - 1), under its floor")
                }
                if close.maxX > panel.maxX + 0.5 || close.minX < panel.minX - 0.5 || close.maxX > width + 0.5 {
                    faults.append("\(width): the Close (\(close)) stands outside the panel or the window")
                }
            }
            #expect(faults.isEmpty, "\(voice): \(faults)")
        }
        #endif
    }
}
