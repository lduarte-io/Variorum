//
//  SeamGrip.swift
//  Variorum (Mac)
//
//  **THE DRAGGABLE SEAM — one line, one wide grip, one cursor rule.** Three parts,
//  and they are inseparable: take one away and the seam is hard to hit or shows
//  the text view's I-beam.
//
//   1. **The grip is a real layout participant, 14 pt wide**, a ZStack
//      SIBLING of the 1-pt line rather than an `.overlay` of it. An overlay
//      has no frame of its own to reason about.
//   2. **The seam hit-tests ABOVE its neighbour** — the host puts
//      `.zIndex(1)` on it, because in a row later siblings sit above
//      earlier ones, so without it the neighbour drawn after the seam wins
//      every point on ITS side of the line and half the grip is dead. (Which
//      half depends on the seam's edge: a trailing panel's grip loses its
//      right half to the panel; a LEADING panel's grip loses its right half
//      to the content — the prose column, the page. Either way, half.)
//   3. **The cursor is `.pointerStyle(.columnResize)`**, not
//      `NSCursor.push()` on `.onHover`. The window re-sets the pointer from
//      the view under it on every mouse-moved event, so a pushed cursor
//      loses to the text view's own cursor rects the moment the pointer moves
//      inside the grip (measured; the roads that fail are written out at
//      `ShellSplit`).
//
//  It is ONE component so that no seam can be drawn with only some of them.
//
//  What the seam does NOT own: the arithmetic. It reports where the pointer
//  is, in the host's own coordinate space, and the host decides what that
//  means (a sidebar width, a panel width, a split fraction). That is why one
//  component serves seams whose maths have nothing in common.
//

import SwiftUI

struct SeamGrip: View {
    /// The honest line she sees.
    static let lineWidth: CGFloat = 1
    /// The target she aims at.
    static let width: CGFloat = 14

    let tokens: VoiceTokens
    /// The coordinate space a drag reports in — the host's own, declared by
    /// the host on the container the arithmetic is relative to.
    let space: String
    /// A drag, at `location` in that space. The host does the arithmetic.
    let onDrag: (CGPoint) -> Void
    var help: String = "Drag to resize"
    /// The SHELL seam's line runs under the window's toolbar band, where the
    /// two columns' grounds run, or the window's own white shows through the
    /// gap. The GRIP deliberately does not: a resize drag under the toolbar
    /// band would be another gesture. Every other seam lives inside the detail
    /// and wants neither.
    var lineRunsUnderTheTopBand: Bool = false
    /// Where the DEBUG oracles want their rectangles measured. `.global` for
    /// the shell (its pin compares against the window); a named space for a
    /// seam inside a surface.
    var frameSpace: CoordinateSpace = .global
    var onLineFrame: ((CGRect) -> Void)? = nil
    var onGripFrame: ((CGRect) -> Void)? = nil

    var body: some View {
        ZStack {
            line
            Rectangle()
                .fill(Color.clear)
                .frame(width: Self.width)
                .contentShape(Rectangle())
                // (3) The supported way to say this inside a SwiftUI
                // hierarchy — nothing pushed, so nothing left unbalanced.
                .pointerStyle(.columnResize)
                .gesture(
                    DragGesture(coordinateSpace: .named(space))
                        .onChanged { onDrag($0.location) })
                .onGeometryChange(for: CGRect.self) {
                    $0.frame(in: frameSpace)
                } action: { onGripFrame?($0) }
        }
        // (1) The seam occupies the LINE's width in its host's stack; the
        // grip overhangs it on both sides, which is the whole point.
        .frame(width: Self.lineWidth)
        .help(help)
    }

    @ViewBuilder private var line: some View {
        let rule = Rectangle()
            .fill(tokens.line)
            .frame(width: Self.lineWidth)
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: frameSpace)
            } action: { onLineFrame?($0) }
        if lineRunsUnderTheTopBand {
            rule.ignoresSafeArea(.container, edges: .top)
        } else {
            rule
        }
    }
}

#if DEBUG
/// **The seam oracle** — every `SeamGrip` outside the shell reports here (the
/// shell's keeps `ShellGeometry`). "The grip is wide, centred on the line, and
/// reaches into both sides" is a claim about two rectangles, so a pin reads
/// rectangles.
///
/// **Keyed by the FAMILY *and its SUBJECT*.** The family alone (`widthKey`) is
/// one `@AppStorage` constant for every book or note, so seams of other windows
/// and other suites would write the same two entries, and both failures are
/// real: both rectangles from elsewhere make a green pin about someone else's
/// window; one makes a spurious red, because "centred on the line" would compare
/// two windows. The subject is the book's or note's id, as in the oracles beside
/// this one (`BookIndexGeometry.columnFrames`, `ReadModeOracle.indexColumnFrames`).
@MainActor
enum SeamGeometry {
    /// The one key rule, so a view and a pin can never spell it differently.
    static func key(_ family: String, subject: String) -> String {
        "\(family)|\(subject)"
    }

    // **…and by who drew it.** The family and subject name the SEAM; they do
    // not name the WINDOW. The same note or book in two windows is two seams on
    // one key, so each seam's host registers as itself (a `SideColumn`'s own
    // token; the shell's pane divider under its window's id) and takes only its
    // own with it (`Core/Views/DebugOracleOwnership.swift`).
    private static var lineStore = OwnedRegistrations<String, CGRect>()
    private static var gripStore = OwnedRegistrations<String, CGRect>()

    static var lineFrames: [String: CGRect] { lineStore.current }
    static var gripFrames: [String: CGRect] { gripStore.current }

    static func recordLine(_ key: String, _ frame: CGRect, owner: UUID) {
        lineStore.publish(frame, for: key, owner: owner)
        onLine?(key, frame)
    }

    /// A pin's ear on every line, called as it is drawn at a new place, inside
    /// the layout that moved it. A row that never comes to rest calls it without
    /// end and keeps the main thread, so only a listener in here can count the
    /// turns and stop them. nil outside a pin.
    static var onLine: ((_ key: String, _ frame: CGRect) -> Void)?

    static func recordGrip(_ key: String, _ frame: CGRect, owner: UUID) {
        gripStore.publish(frame, for: key, owner: owner)
    }

    /// A seam's host leaving: its own rectangles, and no other window's.
    static func release(owner: UUID) {
        lineStore.release(owner: owner)
        gripStore.release(owner: owner)
    }

    /// A pin clears ITS OWN seam and no other: `onGeometryChange` republishes
    /// only on CHANGE, so a seam still mounted elsewhere would never come back
    /// if every subject were wiped. Unconditional for that one key — a pin owns
    /// nothing.
    static func forget(_ key: String) {
        lineStore.forget(key)
        gripStore.forget(key)
    }
}
#endif
