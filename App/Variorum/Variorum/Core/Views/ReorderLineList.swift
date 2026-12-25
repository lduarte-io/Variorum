//
//  ReorderLineList.swift
//  Variorum (Mac) — Core/Views (the shared Mac-chrome home)
//
//  **A short list a drag puts in order, with a lit line where the row will
//  land** — the app's drag mechanic (R-1233-18) for the lists a sheet holds:
//  Gathering Settings ▸ Lanes and New Gathering's lanes. The chapters' road
//  (R19's insertion bar, the navigator's end zone) in one component:
//
//  · each row is its own drop target and names the GAP BEFORE it; an end
//    zone under the last row names the gap after it;
//  · while a row of THIS list is in flight over a target, a 2-pt line in the
//    ring ink stands in that gap — centred between the two rows, or under the
//    last row for the end — and only where the drop would change the order
//    (the false-offer rule: the dragged row's own two gaps light nothing, and
//    a drop there moves nothing; how the image leaves is AppKit's);
//  · the drag's image is a compact chip of the row's name at the grab point
//    (`ChipDragSource`), never the row;
//  · the drop hands `move(from, before:)` to the host, which writes it.
//
//  The line is an overlay that takes no hits, so nothing moves under the
//  pointer while a row is held. The row's twins (Move Up / Move Down) are the
//  host's, on the row's own menu (`menu`), through the capability registry.
//  (`notes/plans/vx-1232/batch-3-sheets-and-field.md`.)
//

import SwiftUI
import UniformTypeIdentifiers

/// **A row in flight** — which list it left and which row it is. A custom
/// exported type (declared in the bundle's `UTExportedTypeDeclarations`), so
/// only this component's targets take it: a text field the drag passes over
/// is never offered words.
nonisolated struct ReorderRowToken: Codable, Transferable, Sendable, Equatable {
    let listID: String
    let index: Int

    static let contentType = UTType(exportedAs: "io.lduarte.variorum.reorder-row")

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: contentType)
    }
}

/// **The order rule, pure** (pinned): a list of `count` rows has `count + 1`
/// gaps — gap `g` is the slot before row `g`, gap `count` the slot after the
/// last row.
nonisolated enum ReorderGaps {
    /// Whether dropping row `from` into `gap` changes the order: never the
    /// row's own two gaps (before it and after it).
    static func changes(from: Int, gap: Int, count: Int) -> Bool {
        (0..<count).contains(from) && (0...count).contains(gap) && gap != from && gap != from + 1
    }

    /// The row a drop into `gap` lands before — nil for the end.
    static func before(gap: Int, count: Int) -> Int? {
        gap >= count ? nil : max(0, gap)
    }

    /// **The order after the row at `index` moves before `before`** (nil —
    /// last); nil where that changes nothing (its own two gaps) or `index`
    /// names no row. A `before` past either end is held to it.
    static func moved<T>(_ items: [T], from index: Int, before: Int?) -> [T]? {
        guard items.indices.contains(index) else { return nil }
        let gap = before.map { min(max(0, $0), items.count) } ?? items.count
        guard changes(from: index, gap: gap, count: items.count) else { return nil }
        var new = items
        let item = new.remove(at: index)
        new.insert(item, at: gap > index ? gap - 1 : gap)
        return new
    }

    /// Move Up / Move Down — nil at the edge.
    static func moved<T>(_ items: [T], at index: Int, up: Bool) -> [T]? {
        let target = up ? index - 1 : index + 1
        guard items.indices.contains(index), items.indices.contains(target) else { return nil }
        var new = items
        new.swapAt(index, target)
        return new
    }
}

/// **One list's drag, as it stands** — the row a drag of THIS list began on,
/// and the gap it targets now. Observed, so the line re-renders on a change.
@MainActor
@Observable
final class ReorderLineState {
    /// This list's name on its rows' tokens: a row of another list never acts
    /// here.
    @ObservationIgnored let listID = UUID().uuidString
    private(set) var dragging: Int?
    private(set) var target: Int?

    /// A drag began on row `index`: called as the row's payload is made, so at
    /// its first drag, and it may not be at the next (`NoteDragToken`). Returns
    /// the row's token.
    func began(_ index: Int) -> ReorderRowToken {
        dragging = index
        if target != nil { target = nil }
        return ReorderRowToken(listID: listID, index: index)
    }

    /// A target's hover changed. A target replaces whatever stood; leaving
    /// clears only the target IT set (each row is its own drop, so the next
    /// row's arrival may come before this row's departure).
    func targeted(_ gap: Int, _ on: Bool) {
        if on {
            if target != gap { target = gap }
        } else if target == gap {
            target = nil
        }
    }

    /// The source's drag session moved on: its END, wherever the release
    /// fell, ends the drag.
    func dragSessionUpdated(_ phase: DragSession.Phase) {
        guard case .ended = phase else { return }
        ended()
    }

    func ended() {
        if dragging != nil { dragging = nil }
        if target != nil { target = nil }
    }

    /// The gap the line stands in — nil while no row of this list is in
    /// flight, nothing is targeted, or the drop would change nothing.
    func litGap(count: Int) -> Int? {
        guard let dragging, let target,
              ReorderGaps.changes(from: dragging, gap: target, count: count) else { return nil }
        return target
    }

    /// **The drop**: the token's row into `gap`, when it is THIS list's and
    /// the order changes. Ends the drag either way; true when `move` ran.
    func accept(
        _ tokens: [ReorderRowToken], gap: Int, count: Int, move: (Int, Int?) -> Void
    ) -> Bool {
        defer { ended() }
        guard let token = tokens.first, token.listID == listID,
              ReorderGaps.changes(from: token.index, gap: gap, count: count) else { return false }
        move(token.index, ReorderGaps.before(gap: gap, count: count))
        return true
    }
}

/// The list's two measures.
nonisolated enum ReorderLineMetrics {
    /// The end zone's height: with two rows it is the only target that moves
    /// the first one down, so it is a comfortable target, not a hairline.
    static let endZone: CGFloat = 16
    static let lineThickness: CGFloat = 2
}

/// **The list.** `count` rows drawn by `row`, each dragged by its chip
/// (`chipTitle`), each carrying `menu` as its right-click (the drag's twins);
/// a drop calls `move(from, before)` (`before` nil — last). `maxHeight`, when
/// given, holds the list to that height and scrolls past it.
struct ReorderLineList<Row: View, RowMenu: View>: View {
    let tokens: VoiceTokens
    let count: Int
    let chipTitle: (Int) -> String
    let move: (Int, Int?) -> Void
    /// The air between two rows; the line stands in its middle.
    var rowGap: CGFloat = 8
    /// The height the list grows to before it scrolls (nil — never scrolls).
    var maxHeight: CGFloat? = nil
    /// The list's name in the DEBUG oracle (`ReorderLineProbe`); nil records
    /// nothing.
    var probe: String? = nil
    @ViewBuilder let row: (Int) -> Row
    @ViewBuilder let menu: (Int) -> RowMenu

    @State private var state = ReorderLineState()
    @State private var contentHeight: CGFloat = 0

    var body: some View {
        if let maxHeight {
            ScrollView(.vertical) {
                rows
                    // Room for the line's upper half over the first row's
                    // gap, inside the scroll view's clip.
                    .padding(.top, ReorderLineMetrics.lineThickness / 2)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(height: min(contentHeight, maxHeight))
        } else {
            rows
        }
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(0..<count, id: \.self) { index in
                row(index)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, rowGap / 2)
                    .contentShape(Rectangle())
                    .modifier(ChipDragSource(payload: { state.began(index) }) {
                        DragTitleChip(title: chipTitle(index), voiced: false, font: tokens.small, tokens: tokens)
                    })
                    .onDragSessionUpdated { state.dragSessionUpdated($0.phase) }
                    .contextMenu { menu(index) }
                    .modifier(gapTarget(index))
                    #if DEBUG
                    .modifier(ReorderLineRowRecorder(name: probe, index: index))
                    #endif
            }
            Color.clear
                .frame(height: ReorderLineMetrics.endZone)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .modifier(gapTarget(count))
        }
    }

    private func gapTarget(_ gap: Int) -> ReorderGapTarget {
        ReorderGapTarget(
            tokens: tokens, state: state, gap: gap, count: count, move: move, probe: probe)
    }
}

/// One gap's drop: the row's (the gap before it) or the end zone's. Its line
/// stands centred on the target's top edge — the middle of the gap between
/// two rows, or just under the last row for the end zone.
private struct ReorderGapTarget: ViewModifier {
    let tokens: VoiceTokens
    let state: ReorderLineState
    let gap: Int
    let count: Int
    let move: (Int, Int?) -> Void
    let probe: String?

    func body(content: Content) -> some View {
        content
            .dropDestination(for: ReorderRowToken.self) { tokens, _ in
                state.accept(tokens, gap: gap, count: count, move: move)
            } isTargeted: { on in
                state.targeted(gap, on)
            }
            .overlay(alignment: .top) {
                if state.litGap(count: count) == gap {
                    Rectangle()
                        .fill(tokens.ring)
                        .frame(height: ReorderLineMetrics.lineThickness)
                        #if DEBUG
                        .modifier(ReorderLineLineRecorder(name: probe))
                        #endif
                        // A ZERO-HEIGHT frame on the target's top edge: the
                        // line is centred ON the edge, so it stands in the
                        // middle of the gap, placed by layout.
                        .frame(height: 0)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            #if DEBUG
            .modifier(ReorderLineGapRecorder(
                name: probe, gap: gap,
                targeted: { state.targeted(gap, $0) },
                accept: { state.accept($0, gap: gap, count: count, move: move) },
                begin: { state.began($0) }))
            #endif
    }
}

#if DEBUG
/// **WHERE EACH GAP OF A REORDER LIST STANDS, AS A TEST ORACLE.** A SwiftUI
/// `dropDestination` cannot be driven by a synthetic drag in the test host,
/// so a pin asks the next best facts: each gap target's frame, its hover act
/// (the closure a drag's arrival and departure call), its drop act (the
/// closure a real drop calls), the act a drag's start calls (`begin`), each
/// row's frame, and where the lit line draws while it is lit. Keyed by the
/// probe scope in the environment (`debugProbeScope`) and the list's name.
/// Frames are in the window's SwiftUI space (`.global`).
@MainActor
enum ReorderLineProbe {
    struct Gap {
        var frame: CGRect
        let targeted: (Bool) -> Void
        let accept: ([ReorderRowToken]) -> Bool
        let begin: (Int) -> ReorderRowToken
    }

    private(set) static var gaps: [String: Gap] = [:]
    private(set) static var rows: [String: CGRect] = [:]
    private(set) static var lines: [String: CGRect] = [:]

    static func key(_ scope: String, _ name: String) -> String { "\(scope)|\(name)" }

    /// Gap `gap` of the list `name` in `scope`, while it stands.
    static func gap(_ scope: String, _ name: String, _ gap: Int) -> Gap? {
        gaps["\(key(scope, name))|\(gap)"]
    }

    /// Row `index`'s frame (the row with its half-gaps).
    static func row(_ scope: String, _ name: String, _ index: Int) -> CGRect? {
        rows["\(key(scope, name))|\(index)"]
    }

    /// The lit line's frame, while one draws.
    static func line(_ scope: String, _ name: String) -> CGRect? {
        lines[key(scope, name)]
    }

    static func recordGap(_ full: String, _ value: Gap) { gaps[full] = value }
    static func withdrawGap(_ full: String) { gaps[full] = nil }
    static func recordRow(_ full: String, _ frame: CGRect) { rows[full] = frame }
    static func withdrawRow(_ full: String) { rows[full] = nil }
    static func recordLine(_ full: String, _ frame: CGRect) { lines[full] = frame }
    static func withdrawLine(_ full: String) { lines[full] = nil }

    /// A pin's door, unconditional.
    static func forgetAll() {
        gaps = [:]
        rows = [:]
        lines = [:]
    }
}

private struct ReorderLineGapRecorder: ViewModifier {
    let name: String?
    let gap: Int
    let targeted: (Bool) -> Void
    let accept: ([ReorderRowToken]) -> Bool
    let begin: (Int) -> ReorderRowToken
    @Environment(\.debugProbeScope) private var scope

    @ViewBuilder
    func body(content: Content) -> some View {
        if let name {
            let full = "\(ReorderLineProbe.key(scope, name))|\(gap)"
            content
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                    ReorderLineProbe.recordGap(
                        full, .init(frame: frame, targeted: targeted, accept: accept, begin: begin))
                }
                .onDisappear { ReorderLineProbe.withdrawGap(full) }
        } else {
            content
        }
    }
}

private struct ReorderLineRowRecorder: ViewModifier {
    let name: String?
    let index: Int
    @Environment(\.debugProbeScope) private var scope

    @ViewBuilder
    func body(content: Content) -> some View {
        if let name {
            let full = "\(ReorderLineProbe.key(scope, name))|\(index)"
            content
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                    ReorderLineProbe.recordRow(full, $0)
                }
                .onDisappear { ReorderLineProbe.withdrawRow(full) }
        } else {
            content
        }
    }
}

private struct ReorderLineLineRecorder: ViewModifier {
    let name: String?
    @Environment(\.debugProbeScope) private var scope

    @ViewBuilder
    func body(content: Content) -> some View {
        if let name {
            let full = ReorderLineProbe.key(scope, name)
            content
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                    ReorderLineProbe.recordLine(full, $0)
                }
                .onDisappear { ReorderLineProbe.withdrawLine(full) }
        } else {
            content
        }
    }
}
#endif
