//
//  WingsPaneDrag.swift
//  Variorum (Mac)
//
//  **Settings ▸ Wings' reorder drag** (VX-1088; her rule that every drag
//  shows a line where it will drop). The Open list's idiom, copied in
//  behaviour (`Features/Library/OpenListDrag.swift` — its pure gap rule,
//  `SidebarLayout.OpenListDrop`, is read, never edited): each card offers TWO
//  half-card drops split at its midline — the upper half the slot before it,
//  the lower half the slot after it — so the two halves of one boundary name
//  ONE gap and the 2-pt line never flickers; an end zone under the last card
//  names the last slot; the dragged card's own slots offer nothing (no line,
//  no move); the halves and the line live only while THIS pane's own drag is
//  in flight. The drop writes through the one place operation
//  (`WingsModel.place`), and the cards redraw from the store.
//
//  Cards are not one height (a name wraps, Home has no doors), so the line
//  is placed from the cards' measured frames, never a pitch: centred in the
//  gap between the two cards it names, half a gap above the first card,
//  half a gap below the last.
//

import SwiftUI
import UniformTypeIdentifiers
import VariorumCore

/// **The drag's payload** — the wing and the pane its drag began in (a drop
/// acts only on its own pane's drag).
nonisolated struct WingCardDragToken: Codable, Transferable, Sendable {
    let wingID: String
    let paneID: String

    static let contentType = UTType(exportedAs: "io.lduarte.variorum.wing-card")

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: contentType)
    }
}

/// **The pure rule** — where a drop lands and where its line is drawn.
nonisolated enum WingsPaneDrop {
    /// Which of the pane's drops a drag targets.
    enum Target: Equatable, Sendable {
        /// A card's upper half (or the card itself): the slot before it.
        case before(String)
        /// A card's lower half: the slot after it.
        case after(String)
        /// The end zone under the last card.
        case end

        func hover(in rows: [String]) -> SidebarLayout.OpenListDrop.Hover? {
            switch self {
            case .before(let id): rows.firstIndex(of: id).map { .before($0) }
            case .after(let id): rows.firstIndex(of: id).map { .after($0) }
            case .end: .end
            }
        }
    }

    /// The line's thickness — the Open list's 2-pt line.
    static let lineThickness = SidebarLayout.OpenListDrop.lineThickness
    /// The end zone's height under the last card.
    static let endZoneHeight: CGFloat = 28

    /// **The gap a target names among `rows`, when a drop there would move
    /// the dragged wing** — nil for the dragged card's own two gaps, a card
    /// no longer listed, or a drag not of this list.
    static func gap(_ target: Target, rows: [String], dragged: String) -> Int? {
        guard let hover = target.hover(in: rows), let from = rows.firstIndex(of: dragged),
              let gap = SidebarLayout.OpenListDrop.gap(for: hover, rows: rows.count)
        else { return nil }
        return SidebarLayout.OpenListDrop.destination(gap: gap, dragged: from, rows: rows.count)
    }

    /// **The operation's placement for a drop** — right before the card the
    /// gap opens onto, or right after the last card; nil where nothing moves.
    static func placement(_ target: Target, rows: [String], dragged: String) -> WingOrder.Placement? {
        guard let gap = gap(target, rows: rows, dragged: dragged) else { return nil }
        return gap < rows.count ? .before(rows[gap]) : rows.last.map { .after($0) }
    }

    /// **The line's top, in the cards' own space** — nil where none is drawn.
    /// `frames` are the cards' frames in `rows`' order.
    static func lineTop(
        _ target: Target?, rows: [String], dragged: String?, frames: [CGRect], spacing: CGFloat
    ) -> CGFloat? {
        guard let target, let dragged, frames.count == rows.count, !frames.isEmpty,
              let gap = gap(target, rows: rows, dragged: dragged)
        else { return nil }
        let y: CGFloat
        if gap == 0 {
            y = frames[0].minY - spacing / 2
        } else if gap >= frames.count {
            y = frames[frames.count - 1].maxY + spacing / 2
        } else {
            y = (frames[gap - 1].maxY + frames[gap].minY) / 2
        }
        return y - lineThickness / 2
    }
}

/// **The pane's drag, as it stands** — which card a drag of THIS pane's
/// began on, and which drop it targets. Observed, so the line re-renders.
@MainActor
@Observable
final class WingsPaneDragState {
    /// This pane's name on its drags' payload.
    @ObservationIgnored let paneID = UUID().uuidString
    /// The wing a drag of this pane's began on; nil when none is in flight.
    private(set) var dragging: String?
    /// The drop the drag targets now.
    private(set) var target: WingsPaneDrop.Target?

    func began(_ wingID: String) {
        dragging = wingID
        if target != nil { target = nil }
    }

    /// A drop's `isTargeted` changed: a target replaces whatever stood; an
    /// un-target clears only the target IT set.
    func targeted(_ which: WingsPaneDrop.Target, _ isTargeted: Bool) {
        if isTargeted {
            if target != which { target = which }
        } else if target == which {
            target = nil
        }
    }

    /// The source's drag session moved on — its end ends the drag.
    func dragSessionUpdated(_ phase: DragSession.Phase) {
        guard case .ended = phase else { return }
        ended()
    }

    func ended() {
        if dragging != nil { dragging = nil }
        if target != nil { target = nil }
    }

    /// Whether this pane's drag is in flight among `rows` (its card still drawn).
    func dragInFlight(among rows: [String]) -> Bool {
        dragging.map(rows.contains) ?? false
    }

    /// The release on `target`: the placement it names for the token's wing,
    /// when the drag began in THIS pane and the move changes something.
    func placement(
        _ tokens: [WingCardDragToken], onto target: WingsPaneDrop.Target, rows: [String]
    ) -> (wingID: String, placement: WingOrder.Placement)? {
        ended()
        guard let token = tokens.first, token.paneID == paneID,
              let placement = WingsPaneDrop.placement(target, rows: rows, dragged: token.wingID)
        else { return nil }
        return (token.wingID, placement)
    }
}
