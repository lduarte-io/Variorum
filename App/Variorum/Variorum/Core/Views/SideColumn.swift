//
//  SideColumn.swift
//  Variorum (Mac)
//
//  **A side column of our own beside a host's content**: one row
//  (`SideColumnRow`) of the content and, while `shown`, a 1-pt divider in the
//  voice's `line` and a panel at a remembered, clamped width.
//
//  Never the system's `.inspector`: it draws its divider in a KEY window only, so
//  with another window in front the boundary between the content and the panel is
//  gone. Here both are drawn by us, in every window state; `controlActiveState`
//  cannot take them.
//
//  The divider is the app's one seam (`SeamGrip`), and the width it is dragged to
//  is remembered per host. The panel slides and fades, which needs the HOST to
//  change `shown` inside an animated transaction: a container-level
//  `.animation(value:)` does not carry a transition through an `@Observable` or
//  `@State` change.
//
//  One component with an `edge` serves both sides: the divider, the grip, the
//  remembered width, the row and the transition do not depend on the side. What
//  mirrors is the drag's arithmetic, inside the one width brain
//  (`SideColumnLayout.draggedWidthFromLeading`), where a pin holds the two halves
//  against each other.
//

import SwiftUI

/// The width rule, pure (pinned): the remembered width when she has
/// dragged one, else the ideal — clamped to the minimum, the maximum, and
/// the room that leaves the host's content its own floor.
nonisolated enum SideColumnLayout {
    /// What the host's content keeps beside the panel, whatever is dragged.
    static let contentMinimum: CGFloat = 320
    static let maximum: CGFloat = 640

    /// How wide the panel stands in a row that has `total` to give. `maximum`
    /// is a ceiling a host may LOWER: the note's panels want the 640 above; the
    /// book's navigator wants less, because a chapter list dragged half the
    /// window wide is not a chapter list.
    static func width(
        remembered: Double, ideal: CGFloat, minimum: CGFloat, total: CGFloat,
        maximum: CGFloat = SideColumnLayout.maximum
    ) -> CGFloat {
        let wanted = remembered > 0 ? CGFloat(remembered) : ideal
        // No room named (the row is asked how wide it would like to be): what
        // was asked for, still inside the host's own floor and ceiling.
        guard total > 0 else { return min(max(wanted, minimum), maximum) }
        let room = max(minimum, total - contentMinimum)
        return min(max(wanted, minimum), min(maximum, room))
    }

    /// What a DRAG of a trailing panel remembers: the width the pointer asks
    /// for (the room right of it), clamped by the rule above — and never a
    /// proposal at or below zero. `width` reads ≤ 0 as "nothing remembered" and
    /// answers with the IDEAL, so a panel dragged narrow would snap wide the
    /// moment the pointer crossed the window's edge; past the edge a drag means
    /// the minimum.
    static func draggedWidth(
        pointerX: CGFloat, total: CGFloat, ideal: CGFloat, minimum: CGFloat,
        maximum: CGFloat = SideColumnLayout.maximum
    ) -> CGFloat {
        width(remembered: Double(max(minimum, total - pointerX)),
              ideal: ideal, minimum: minimum, total: total, maximum: maximum)
    }

    /// The mirror, for a LEADING panel: the pointer's x IS the panel's width —
    /// the room LEFT of it. Everything else is the same rule, the floor under a
    /// drag past the edge included, which is why it lives here and not at a call
    /// site: for every pointer x, leading(x) == trailing(total − x)
    /// (`OutlineRoomTests.theLeadingDragMirrorsTheTrailingOneAboutTheColumn`).
    static func draggedWidthFromLeading(
        pointerX: CGFloat, total: CGFloat, ideal: CGFloat, minimum: CGFloat,
        maximum: CGFloat = SideColumnLayout.maximum
    ) -> CGFloat {
        width(remembered: Double(max(minimum, pointerX)),
              ideal: ideal, minimum: minimum, total: total, maximum: maximum)
    }
}

/// The panel, its line and the host's content, laid out in one pass.
///
/// **The panel's width comes from the width this row is OFFERED, and it is
/// decided in here.** A width measured off the row and read back is fed by the
/// row's own overflow: content too wide for its share widens the row, and a
/// wider row widens the panel. Beside content that is only as wide as a cut
/// label lets it be, every new panel then gives the content another width and
/// no pass is the last: the main thread never comes back (VX-1435;
/// `SideColumnRestsTests`). So nothing that is drawn reads a measured width.
///
/// The row is as wide as its parts, so content that will not fit still makes it
/// wider than it was offered.
private struct SideColumnRow: Layout {
    let edge: HorizontalEdge
    let remembered: Double
    let ideal: CGFloat
    let minimum: CGFloat
    let maximum: CGFloat

    enum Part { case content, line, panel }
    struct PartKey: LayoutValueKey { static let defaultValue = Part.content }

    private func part(_ part: Part, _ subviews: Subviews) -> LayoutSubview? {
        subviews.first { $0[PartKey.self] == part }
    }

    /// What the panel and its line take of `offered`, and what is left for the
    /// content. No offer (nil) is a question about the ideal: the panel at the
    /// width it was asked for, the content at its own.
    private func shares(
        of offered: CGFloat?, _ subviews: Subviews
    ) -> (panel: CGFloat, line: CGFloat, content: CGFloat?) {
        let line = part(.line, subviews)?.sizeThatFits(.unspecified).width ?? 0
        let panel = part(.panel, subviews) == nil ? 0 : SideColumnLayout.width(
            remembered: remembered, ideal: ideal, minimum: minimum,
            // Offered nothing at all, the panel is at its least.
            total: offered.map { max($0, 1) } ?? 0, maximum: maximum)
        return (panel, line, offered.map { max(0, $0 - panel - line) })
    }

    func sizeThatFits(
        proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
    ) -> CGSize {
        let shares = shares(of: proposal.width, subviews)
        let content = part(.content, subviews)?.sizeThatFits(
            ProposedViewSize(width: shares.content, height: proposal.height)) ?? .zero
        let panel = part(.panel, subviews)?.sizeThatFits(
            ProposedViewSize(width: shares.panel, height: proposal.height)) ?? .zero
        return CGSize(
            width: shares.panel + shares.line + content.width,
            height: max(content.height, panel.height))
    }

    func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
    ) {
        let shares = shares(of: proposal.width, subviews)
        let content = max(0, bounds.width - shares.panel - shares.line)
        func place(_ part: Part, at x: CGFloat, _ width: CGFloat?) {
            self.part(part, subviews)?.place(
                at: CGPoint(x: bounds.minX + x, y: bounds.midY), anchor: .leading,
                proposal: ProposedViewSize(width: width, height: proposal.height))
        }
        switch edge {
        case .leading:
            place(.panel, at: 0, shares.panel)
            place(.line, at: shares.panel, shares.line)
            place(.content, at: shares.panel + shares.line, shares.content)
        case .trailing:
            place(.content, at: 0, shares.content)
            place(.line, at: content, shares.line)
            place(.panel, at: content + shares.line, shares.panel)
        }
    }
}

struct SideColumn<Content: View, Panel: View>: View {
    let tokens: VoiceTokens
    /// Whether the panel stands. The host changes this INSIDE an animated
    /// transaction so the column's presence slides + fades.
    let shown: Bool
    /// The `@AppStorage` key the dragged width is remembered under — one
    /// per host; it doubles as the column's coordinate-space name.
    let widthKey: String
    /// **WHAT this column is showing** — the book's or note's id. It is not
    /// storage and not layout: it is the DEBUG seam oracle's key, and it is
    /// required rather than defaulted because `widthKey` alone is one name for
    /// every book or note (`SeamGeometry`). A host that genuinely has one
    /// instance passes a stable name of its own.
    let subjectKey: String
    /// Which side the panel stands on. The content slot is always the host's
    /// own body, whichever side that leaves it.
    var edge: HorizontalEdge = .trailing
    var ideal: CGFloat = 420
    var minimum: CGFloat = 280
    /// The ceiling — the width brain's shared 640 unless a host lowers it.
    var maximum: CGFloat = SideColumnLayout.maximum
    /// Where the divider stands, for a host whose DEBUG oracle records it;
    /// called with nil when the column closes.
    var onDividerFrame: ((CGRect?) -> Void)? = nil
    @ViewBuilder let content: () -> Content
    @ViewBuilder let panel: () -> Panel

    @AppStorage private var remembered: Double
    /// The width the row took, for the DRAG alone (`SideColumnRow` says why
    /// nothing drawn may read it): a box, so writing it redraws nothing.
    @MainActor
    private final class Taken { var width: CGFloat = 0 }
    @State private var taken = Taken()
    #if DEBUG
    /// This column's own name in the DEBUG seam oracle: the same note or book
    /// open in two windows is two columns on ONE `SeamGeometry` key, so each
    /// seam registers as itself and takes only its own rectangles with it.
    @State private var oracleOwner = UUID()
    #endif

    init(
        tokens: VoiceTokens, shown: Bool, widthKey: String, subjectKey: String,
        edge: HorizontalEdge = .trailing,
        ideal: CGFloat = 420, minimum: CGFloat = 280,
        maximum: CGFloat = SideColumnLayout.maximum,
        onDividerFrame: ((CGRect?) -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder panel: @escaping () -> Panel
    ) {
        self.tokens = tokens
        self.shown = shown
        self.widthKey = widthKey
        self.subjectKey = subjectKey
        self.edge = edge
        self.ideal = ideal
        self.minimum = minimum
        self.maximum = maximum
        self.onDividerFrame = onDividerFrame
        self.content = content
        self.panel = panel
        _remembered = AppStorage(wrappedValue: 0, widthKey)
    }

    var body: some View {
        SideColumnRow(
            edge: edge, remembered: remembered, ideal: ideal, minimum: minimum, maximum: maximum
        ) {
            if edge == .leading, shown {
                sidePanel
                // The seam's own rule 2 (`SeamGrip`), the host's to keep:
                // later siblings sit above earlier ones, so without this the
                // CONTENT (the prose column in Outline, the page in Read)
                // wins every point right of the line and half of the grip is
                // dead.
                divider.zIndex(1)
            }
            // A host whose content claims a MEASURE by `layoutPriority` does so
            // INSIDE its own body (Outline's prose column beside its click-out
            // margins). This slot only says "take the rest"; it never re-wraps
            // the content in a container of its own, so the priority inside
            // still decides.
            content()
                .frame(maxWidth: .infinity)
            if edge == .trailing, shown {
                // The mirror: here it is the PANEL that is drawn after the
                // seam and would take the grip's right half.
                divider.zIndex(1)
                sidePanel
            }
        }
        .coordinateSpace(name: widthKey)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { taken.width = $0 }
        #if DEBUG
        .onDisappear { SeamGeometry.release(owner: oracleOwner) }
        #endif
        .onChange(of: shown) { _, now in
            if !now { onDividerFrame?(nil) }
        }
    }

    /// The panel, filling the width the row gives it and sliding in from its
    /// own side (the host animates the `shown` change).
    private var sidePanel: some View {
        panel()
            .frame(minWidth: 0, maxWidth: .infinity)
            .layoutValue(key: SideColumnRow.PartKey.self, value: .panel)
            .transition(
                .move(edge: edge == .leading ? .leading : .trailing)
                    .combined(with: .opacity))
    }

    /// Our boundary: the shared seam (`SeamGrip` says what makes it draggable),
    /// a 1-pt line in the voice's `line`, drawn in every window state.
    private var divider: some View {
        SeamGrip(
            tokens: tokens,
            space: widthKey,
            onDrag: { location in
                guard taken.width > 0 else { return }
                // The one width brain, either side.
                remembered = Double(
                    edge == .leading
                        ? SideColumnLayout.draggedWidthFromLeading(
                            pointerX: location.x, total: taken.width,
                            ideal: ideal, minimum: minimum, maximum: maximum)
                        : SideColumnLayout.draggedWidth(
                            pointerX: location.x, total: taken.width,
                            ideal: ideal, minimum: minimum, maximum: maximum))
            },
            help: "Drag to give the panel more or less room",
            frameSpace: .named(widthKey),
            onLineFrame: { frame in
                onDividerFrame?(frame)
                #if DEBUG
                SeamGeometry.recordLine(
                    SeamGeometry.key(widthKey, subject: subjectKey), frame, owner: oracleOwner)
                #endif
            },
            onGripFrame: { frame in
                #if DEBUG
                SeamGeometry.recordGrip(
                    SeamGeometry.key(widthKey, subject: subjectKey), frame, owner: oracleOwner)
                #endif
            })
            .layoutValue(key: SideColumnRow.PartKey.self, value: .line)
    }
}
