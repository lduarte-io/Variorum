//
//  BookListPanel.swift
//  Variorum (Mac)
//
//  **VX-1105 — the book's List shows the selected note beside it, as the
//  Library does** (the VX-1101 run, batch 2). Her words: *"list: unlike the
//  library, it's not bringing up the contents of the note in a sidebar. that's
//  one of the main functionalities that I wanted, so I'd add that."* — and,
//  on the shape the orchestrator stated to her, *"list panel as library's:
//  yes, that's fine."*
//
//  The panel is the Library's own (`LibraryInfoPanel`, moved to the shared
//  home for this second host): the note's title, ONE calm facts line, ONE
//  Open door and the rendered text on the `FlowParagraph` tier — read-only,
//  one read per selection (P3: no editor is mounted for it). What lives here
//  (P-9 — the List's own concerns, never more of the book's view model):
//  - `BookListPanel` — the rule, PURE: which note the panel shows (the List's
//    selection, while the panel is open and the note is one of the window's
//    entries), and whether an open panel stays open;
//  - `BookListPanelHost` — the face: the List and, beside it, the divider and
//    the panel as ONE group sliding in from the trailing edge, at the
//    Library's width rule over the List pane's own width (the panel takes
//    its width first; the LIST gives way, never the panel).
//  The panel's open/closed state is the List's model's (`BookListModel`).
//

import SwiftUI
import VariorumCore

// MARK: - The rule

nonisolated enum BookListPanel {
    /// **The note the panel shows**: the List's selected note, while the
    /// panel is open and that note is one of the window's entries — so the
    /// panel never shows a note that left (deleted, archived, removed from the
    /// book, out of the 300-note window: none of them is an entry). nil — no
    /// panel.
    static func shownNote(
        open: Bool, selected: String?, entries: [Queries.ReadingEntry]
    ) -> Queries.ReadingEntry? {
        guard open, let selected else { return nil }
        return entries.first { $0.postID == selected }
    }

    /// **Whether an open panel stays open** once its answer is read: it
    /// CLOSES when it has nothing to show — the selection gone (a navigator
    /// chapter row clears it) or left the entries — so a later selection that
    /// is not a row click (a navigator note row, a reveal) never brings it
    /// back; only a row click opens it.
    static func staysOpen(open: Bool, selected: String?, entries: [Queries.ReadingEntry]) -> Bool {
        shownNote(open: open, selected: selected, entries: entries) != nil
    }
}

// MARK: - The List's half of the state

extension BookListModel {
    /// **A row's click** (R1-4's click model, unchanged — the title included):
    /// the note becomes the List's selection (the sidebar box's, the bottom
    /// bar's place) AND the panel beside the List opens on it. The one act
    /// the row calls, so a pin drives exactly what a click does.
    func selectRow(_ postID: String, on model: BookViewModel) {
        model.noteListSelection(postID)
        openPanel()
    }
}

// MARK: - The face

/// The List and, beside it, the panel. Composed by `BookView` around the
/// List's own face (`BookListView`, with the page-foot receipt on it — the
/// receipt's home and the bottom bar below are unchanged).
struct BookListPanelHost<Content: View>: View {
    let session: AppSession
    let model: BookViewModel
    let list: BookListModel
    let tokens: VoiceTokens
    /// The book's ONE open door (`BookView.openInWrite` — Write at her
    /// block): the panel's Open takes it, as the row's double-click and ⏎ do.
    let onOpen: (String) -> Void
    @ViewBuilder let content: () -> Content

    /// The List pane's own width — what the Library's rule divides.
    @State private var paneWidth: CGFloat = 0

    var body: some View {
        let shown = BookListPanel.shownNote(
            open: list.panelOpen, selected: model.listSelectedPostID, entries: model.entries)
        HStack(spacing: 0) {
            // The LIST yields when the room is short (the Library's VX-350
            // rule): the panel takes its width first and the list column
            // takes what is left, down to nothing, keeping its leading edge.
            content()
                .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                .clipped()
            if let shown {
                // The divider and the panel are ONE transitioning group (the
                // Library's ladder R1-17), sliding in from the trailing edge.
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(tokens.line)
                        .frame(width: 1)
                    LibraryInfoPanel(
                        session: session,
                        subject: .note(id: shown.postID, title: shown.displayTitle),
                        onOpen: { onOpen(shown.postID) },
                        onClose: {
                            withAnimation(LibraryPanelLayout.animation) { list.closePanel() }
                        },
                        // A book's List shows notes only.
                        bookRead: nil)
                        .frame(width: LibraryPanelLayout.width(total: paneWidth))
                }
                .bookListPanelProbe(.panel)
                .transition(LibraryPanelLayout.transition)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { paneWidth = $0 }
        .bookListPanelProbe(.pane)
        // The panel follows the selection and closes when it has nothing to
        // show: the host asks the pure rule (`BookListPanel.staysOpen`) and
        // closes when it answers false — never a re-derivation of its own.
        .onChange(of: shown?.postID) { _, _ in
            if !BookListPanel.staysOpen(
                open: list.panelOpen, selected: model.listSelectedPostID, entries: model.entries) {
                list.closePanel()
            }
        }
        // Leaving List (another mode, another book, the window) closes it, so
        // arriving in List — a carried selection included — shows none until
        // her next row click (the Library's own posture).
        .onDisappear { list.closePanel() }
    }
}

// MARK: - The DEBUG oracle

/// What a List panel probe reports.
enum BookListPanelSlot: Hashable {
    /// The List pane (the List and the panel beside it).
    case pane
    /// The divider-and-panel group.
    case panel
}

#if DEBUG
/// **Where the List's pane and its panel stand, in window space** (`.global`;
/// neither is inside a scroll view). A slot is withdrawn when its view leaves,
/// so an absent panel reads nil.
///
/// **18k C4's rule, through its one type** (the VX-1101 ladder's R1-4): each
/// frame is registered under its book's token (`BookView.oracleOwner`, read by
/// environment — `debugOracleOwner`), a probe leaving withdraws ONLY its own
/// book's entry, and a book leaving releases its own (`BookOutlineGeometry
/// .release`). Before, every disappear cleared the slot whoever wrote it — the
/// cross-clear arm C4 names: a second window's List leaving took the first's
/// panel with it.
@MainActor
enum BookListPanelProbe {
    private static var store = OwnedRegistrations<BookListPanelSlot, CGRect>()
    static var frames: [BookListPanelSlot: CGRect] { store.current }
    static var paneFrame: CGRect? { store[.pane] }
    static var panelFrame: CGRect? { store[.panel] }

    static func record(_ slot: BookListPanelSlot, _ frame: CGRect, owner: UUID) {
        store.publish(frame, for: slot, owner: owner)
    }

    static func withdraw(_ slot: BookListPanelSlot, owner: UUID) {
        store.withdraw(slot, owner: owner)
    }

    /// A book leaving: its own entries, every one, and nothing else.
    static func release(owner: UUID) { store.release(owner: owner) }

    /// A PIN's door, unconditional (a pin owns nothing).
    static func reset() { store.forgetAll() }
}

/// A modifier rather than a bare `onGeometryChange`, because it must READ its
/// owning book from the environment (`TakeCardGeometryProbe`'s own reason).
private struct BookListPanelProbeRecorder: ViewModifier {
    let slot: BookListPanelSlot
    @Environment(\.debugOracleOwner) private var owner

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                BookListPanelProbe.record(slot, $0, owner: owner ?? DebugOracleOwner.unowned)
            }
            .onDisappear {
                BookListPanelProbe.withdraw(slot, owner: owner ?? DebugOracleOwner.unowned)
            }
    }
}
#endif

extension View {
    /// Report this view's window-space frame to the List panel's DEBUG
    /// oracle; a no-op outside DEBUG.
    @ViewBuilder
    func bookListPanelProbe(_ slot: BookListPanelSlot) -> some View {
        #if DEBUG
        self.modifier(BookListPanelProbeRecorder(slot: slot))
        #else
        self
        #endif
    }
}
