//
//  LibraryInfoPanel+Library.swift
//  Variorum (Mac)
//
//  **VX-1105 (the VX-1101 run, batch 2) — the Library's half of its info
//  panel.** The panel itself moved to the shared home
//  (`Core/Views/LibraryInfoPanel.swift`) when the book's List became its
//  second host; the shared home names no feature type, so what is the
//  Library's alone stayed here, every name kept:
//  - the catalog's INIT (`init(session:hit:…)`): its call site reads exactly
//    as before — it maps the catalog's hit to the panel's `Subject` and hands
//    the panel the book arm's read;
//  - the BOOK arm's two reads (`LibraryPreview.book` / `outline`), moved here
//    verbatim: they compose the navigator's rows (`BookOutlineRows`,
//    `BookStructureModel.grouped` — the book feature's), and the Library is
//    the only host that shows a book;
//  - the catalog's DEBUG frame oracle (`LibraryPanelOracle`), its probe slots
//    and its probe modifier, moved here verbatim — the frames are the
//    catalog's, in its own named space. Its two "shown" logs live beside the
//    panel now (`InfoPanelOracle`); the names here forward to them.
//

import GRDB
import SwiftUI
import VariorumCore

// MARK: - The catalog's init

extension LibraryInfoPanel {
    /// The Library catalog's panel: its hit, its ⌘-click pick, and the book
    /// arm's read — the init its call site has always used.
    init(
        session: AppSession, hit: Queries.CatalogHit, multiCount: Int = 0,
        onOpen: @escaping () -> Void, onOpenBookAt: ((String) -> Void)? = nil,
        onClose: @escaping () -> Void
    ) {
        self.init(
            session: session, subject: Subject(hit), multiCount: multiCount,
            onOpen: onOpen, onOpenBookAt: onOpenBookAt, onClose: onClose,
            bookRead: { db, id in try LibraryPreview.book(db, id: id) })
    }
}

extension LibraryInfoPanel.Subject {
    /// The three facts of a catalog hit the panel reads.
    init(_ hit: Queries.CatalogHit) {
        self.init(kind: hit.kind, id: hit.id, title: hit.title)
    }
}

// MARK: - The book arm's read (the navigator's rows)

nonisolated extension LibraryPreview {
    static func book(_ db: Database, id: String) throws -> BookPreview? {
        guard let reading = try Reading.fetchOne(db, key: id) else { return nil }
        var preview = BookPreview()
        preview.kind = reading.kind
        preview.finished = reading.locked
        // The book's OWN three reads (`BookStructureModel` + `BookViewModel`),
        // grouped by the book's own rule — the panel invents no order.
        let entries = try Queries.assembleReading(db, readingID: id)
        let sections = try Queries.readingSections(db, readingID: id)
        preview.notes = entries.count
        preview.chapters = sections.count
        let rows: [BookOutlineRows.Row]
        // VX-1037: a laned gathering lists under its lanes, the book view's
        // own row source (`BookOutlineRows.rows(lanes:entries:)`).
        let lanes = try Queries.gatheringLanes(db, readingID: id)
        if !lanes.isEmpty {
            rows = BookOutlineRows.rows(lanes: lanes, entries: entries)
        } else if reading.kind == .book, !sections.isEmpty {
            let assignments = try Queries.sectionAssignments(db, readingID: id)
            rows = BookOutlineRows.rows(grouped: BookStructureModel.grouped(
                entries: entries, sections: sections, assignments: assignments))
        } else {
            rows = BookOutlineRows.rows(flat: entries)
        }
        preview.rows = outline(rows: rows)
        return preview
    }

    /// The navigator's rows → the panel's rows. Pure: row 8's collapse (a
    /// chapter whose ONE note says its name shows ONE row that opens the
    /// note) and the chapter's first-note door are decided here, pinned.
    static func outline(rows: [BookOutlineRows.Row]) -> [OutlineRow] {
        var result: [OutlineRow] = []
        var i = 0
        while i < rows.count {
            switch rows[i] {
            case .chapter(let section):
                // The chapter's notes are the `.note` rows that follow it.
                var notes: [Queries.ReadingEntry] = []
                var j = i + 1
                while j < rows.count, case .note(let entry) = rows[j] {
                    notes.append(entry)
                    j += 1
                }
                let collapsed = BookOutlineRows.noteLineCollapsesIntoChapter(
                    section: section, entries: notes)
                result.append(.chapter(
                    id: section.id, name: section.name,
                    opensPostID: notes.first?.postID, collapsed: collapsed))
                if !collapsed {
                    for entry in notes {
                        result.append(.note(
                            postID: entry.postID, title: entry.displayTitle, indented: true))
                    }
                }
                i = j
            case .unfiledHeading:
                result.append(.heading(id: "unfiled", name: "unfiled"))
                i += 1
            case .tagHeading(let path, let ordinal, _):
                result.append(.heading(id: "path-\(ordinal)", name: path))
                i += 1
            case .lane(let lane):
                result.append(.heading(id: rows[i].id, name: lane.name))
                i += 1
            case .note(let entry):
                // A note under a heading (unfiled / a tag path) or in a flat
                // book: indented under a heading, flush in a flat book.
                let underHeading: Bool = {
                    guard let last = result.last else { return false }
                    switch last {
                    case .heading, .chapter: return true
                    case .note(_, _, let indented): return indented
                    }
                }()
                result.append(.note(
                    postID: entry.postID, title: entry.displayTitle, indented: underHeading))
                i += 1
            }
        }
        return result
    }
}

// MARK: - The DEBUG oracle (what the pins read)

#if DEBUG
/// What the library's panel and its host actually laid out — frames in the
/// catalog view's own named space (`LibraryCatalogView.probeSpace`; a
/// `.global` read inside a macOS `ScrollView` answers in the scroll view's
/// space — batch C's lesson), and what the preview rendered.
@MainActor
enum LibraryPanelOracle {
    // **18k UNIT C4 — the frames NAME THEIR OWNER** (the rule and its
    // reasons: `Core/Views/DebugOracleOwnership.swift`): the mounted
    // catalog's `oracleOwner`, which its probes read by environment and which
    // the catalog releases when it leaves. The six were bare statics every
    // mounted catalog overwrote — after one window closed they were ITS
    // rectangles (measured red, `DebugOracleTwoWindowTests`). Read names and
    // shapes unchanged.
    private static var frameStore = OwnedRegistrations<LibraryProbeSlot, CGRect>()

    /// The catalog view's own frame (the host's size).
    static var rootFrame: CGRect? { frameStore[.root] }
    /// OUR divider between the list and the panel — the boundary that must
    /// hold when the window is inactive (row 34).
    static var dividerFrame: CGRect? { frameStore[.divider] }
    static var panelFrame: CGRect? { frameStore[.panel] }
    /// The message row (a receipt or an error) — laid out, never overlaid
    /// (F's (a)).
    static var messageFrame: CGRect? { frameStore[.message] }
    static var quickEntryFrame: CGRect? { frameStore[.quickEntry] }
    /// VX-175: the controls row (search · scope · mode · sort · when) and its
    /// search field — the row must fit the list column, the field never a
    /// sliver (`LibraryControlsGeometryTests`).
    static var controlsFrame: CGRect? { frameStore[.controls] }
    static var searchFieldFrame: CGRect? { frameStore[.searchField] }
    /// P-U3-5: the sort slot — never wider than the stable widest the row
    /// counts it at, and always one line.
    static var sortSlotFrame: CGRect? { frameStore[.sortSlot] }
    /// VX-350: the 🔍 door — inside the row only in its collapsed class.
    static var searchToggleFrame: CGRect? { frameStore[.searchToggle] }
    /// A book row's LINE — its width must span the row (row 33 (a)).
    static var bookLineFrame: CGRect? { frameStore[.bookLine] }
    /// 17y B1 (k): the capped books region (only when the books are split
    /// off) and the list that carries the notes.
    static var booksRegionFrame: CGRect? { frameStore[.booksRegion] }
    static var notesRegionFrame: CGRect? { frameStore[.notesRegion] }
    /// Each NOTE row's frame by post id — so a pin can click a row for
    /// real (ladder R1-2: the row-click brain's timing pin).
    static var noteRowFrames: [String: CGRect] {
        var rows: [String: CGRect] = [:]
        for (slot, frame) in frameStore.current {
            if case .noteRow(let id) = slot { rows[id] = frame }
        }
        return rows
    }
    /// The blocks the note preview realized, in appearance order — the
    /// shared panel's log (`InfoPanelOracle`, VX-1105), by its old name.
    static var shownBlockIDs: [String] {
        get { InfoPanelOracle.shownBlockIDs }
        set { InfoPanelOracle.shownBlockIDs = newValue }
    }
    /// The outline rows the book preview realized (the same kind of log).
    static var shownOutlineRowIDs: [String] {
        get { InfoPanelOracle.shownOutlineRowIDs }
        set { InfoPanelOracle.shownOutlineRowIDs = newValue }
    }

    static func record(_ slot: LibraryProbeSlot, _ frame: CGRect, owner: UUID) {
        frameStore.publish(frame, for: slot, owner: owner)
    }

    /// A catalog leaving: its own frames, and no other window's.
    static func release(owner: UUID) { frameStore.release(owner: owner) }

    /// A PIN's door, unconditional (a pin owns nothing).
    static func reset() {
        frameStore.forgetAll()
        InfoPanelOracle.reset()
    }
}
#endif

/// What a library geometry probe reports — the slot a frame belongs to.
/// Always compiled (the modifier's signature names it); the oracle that
/// stores the frames is DEBUG-only.
enum LibraryProbeSlot: Hashable {
    case root, divider, panel, message, quickEntry, bookLine
    /// VX-175: the controls row and its search field; P-U3-5: the sort slot
    /// (the `sort ▾` door, or the search's `order ▾` door while she searches —
    /// VX-820).
    case controls, searchField, sortSlot
    /// VX-350: the 🔍 door the field collapses to at a narrow width.
    case searchToggle
    case noteRow(String)
    /// 17y B1 (k): the capped books List and the list beside it.
    case booksRegion, notesRegion
}

extension View {
    /// Report this view's frame in the catalog's named space to the DEBUG
    /// oracle; a no-op outside DEBUG.
    @ViewBuilder
    func libraryGeometryProbe(_ slot: LibraryProbeSlot) -> some View {
        #if DEBUG
        self.modifier(LibraryGeometryProbe(slot: slot))
        #else
        self
        #endif
    }
}

#if DEBUG
/// 18k C4: a modifier rather than a bare `onGeometryChange`, because it must
/// READ its owning catalog from the environment (`TakeCardGeometryProbe`'s
/// own reason) — the rectangle is that catalog's, and goes when it does.
private struct LibraryGeometryProbe: ViewModifier {
    let slot: LibraryProbeSlot
    @Environment(\.debugOracleOwner) private var owner

    func body(content: Content) -> some View {
        content.onGeometryChange(for: CGRect.self) {
            $0.frame(in: .named(LibraryCatalogView.probeSpace))
        } action: { frame in
            LibraryPanelOracle.record(slot, frame, owner: owner ?? DebugOracleOwner.unowned)
        }
    }
}
#endif
