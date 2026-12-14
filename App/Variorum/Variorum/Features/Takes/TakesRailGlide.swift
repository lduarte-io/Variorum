//
//  TakesRailGlide.swift
//  Variorum (Mac)
//
//  **The margin rail's engagement GLIDES the article column** (R-982-8). In
//  margin grid the article's composition is wider by the rail's room while the
//  rail is engaged (`TakesBoardView.railEngaged` → `articleMeasure`, whose doc
//  states the rule), and the composition is centred, so its left edge moves by
//  half that room whenever the rail engages or lets go. The rule and the places
//  are the board's, unchanged; this file draws the MOVE as a glide, not a jump.
//
//  How, and why each part must stay so:
//  - LAYOUT takes the new measure at once. The rail is laid out inside the
//    measure, so a measure that lagged behind it would squeeze the prose and
//    re-wrap every pane on the way.
//  - What glides is a render-time translation (`TakesRailGlideEffect`): the
//    column is drawn from where its old measure put it to where the new one has
//    laid it out, while `shown` animates toward `measure`. At rest the two are
//    equal and it draws nothing. Panes move; none changes width.
//  - KEYED ON THE ENGAGEMENT FACT ALONE: the animation is put on the
//    transaction by `.transaction(value: engaged)`, so a scroll, a ring move, a
//    window resize or the rail's own width changing never glides through it.
//  - SCOPED TO THE GLIDE: that transaction is also marked, and everything
//    inside the column drops a marked animation — the rows, the rail's cards
//    and the header's controls change exactly as they always have, at once. An
//    animation the glide did not start (the note's side column opening) carries
//    no mark and passes through untouched.
//  - EVERY READER MOVES TOGETHER: the header's control line and the article
//    both lay out the measure through ONE modifier (`TakesRailGlideColumn`),
//    and the comment faces ride the article's rows.
//  - A NOTE'S FIRST SHOWING never glides: before its first projection the
//    board does not know the note's fan style, so the rail's "engagement" in
//    the update that brings it is the board learning the note, not a move she
//    sees — the column is drawn at its place. A glide there would also move
//    the rows' reported frames while the entry landing aims at them, and the
//    landing would spend its in-storm re-aims chasing it (A-1170-15).
//  - Reduce Motion: no animation — the column moves at once.
//

import SwiftUI
#if DEBUG
import Synchronization
#endif

nonisolated enum TakesRailGlide {
    /// **The glide's motion** — the note's side column's own
    /// (`PostDetailView.panelAnimation`): room opening beside the prose moves
    /// it the same way there. None under Reduce Motion (P-982-3).
    @MainActor
    static func animation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : PostDetailView.panelAnimation
    }

    /// **The glide's motion for an engagement change on the board**: none when
    /// the change arrives with the note's FIRST showing (`firstShowing` — the
    /// update that brings the board the note's first projection), and none
    /// under Reduce Motion; otherwise the glide.
    @MainActor
    static func animation(reduceMotion: Bool, firstShowing: Bool) -> Animation? {
        firstShowing ? nil : animation(reduceMotion: reduceMotion)
    }

    /// **How far the column is drawn from where it is laid out** — the leading
    /// edge the `shown` measure would give it, less the one the laid-out
    /// `measure` gives it (positive draws it to the right). Zero at rest, and
    /// zero whenever neither measure leaves the board any centring room.
    static func offset(boardWidth: CGFloat, measure: CGFloat, shown: CGFloat) -> CGFloat {
        TakesBoardView.articleColumnLeading(boardWidth: boardWidth, measure: shown)
            - TakesBoardView.articleColumnLeading(boardWidth: boardWidth, measure: measure)
    }

    /// What the rail engaging or letting go does to the transaction the column
    /// sees: the glide's animation (nil under Reduce Motion — the move is then
    /// at once, whatever else was animating), and the mark that keeps it to
    /// the glide. A transaction that disables animations is left alone.
    static func engage(_ transaction: inout Transaction, animation: Animation?) {
        guard !transaction.disablesAnimations else { return }
        transaction.animation = animation
        transaction.isTakesRailGlide = true
    }

    /// What the column's CONTENTS see: the glide's animation never reaches
    /// them; any other animation passes through.
    static func keepContentsStill(_ transaction: inout Transaction) {
        if transaction.isTakesRailGlide { transaction.animation = nil }
    }
}

/// **Whether a board had laid its note out before the current update** — the
/// `firstShowing` fact `TakesRailGlide.animation(reduceMotion:firstShowing:)`
/// reads, held by the board as an unobserved reference so that recording it
/// causes no update of its own.
@MainActor
final class FirstShowingLatch {
    var before = false
}

nonisolated private struct TakesRailGlideMark: TransactionKey {
    static let defaultValue = false
}

extension Transaction {
    /// The transaction carries the rail glide's animation (`TakesRailGlide.engage`).
    nonisolated var isTakesRailGlide: Bool {
        get { self[TakesRailGlideMark.self] }
        set { self[TakesRailGlideMark.self] = newValue }
    }
}

/// **The glide itself** — a horizontal translation of the column from where
/// `shown` would place it to where `measure` has laid it out. Only `shown`
/// animates; `size` is the width the column is centred in.
nonisolated struct TakesRailGlideEffect: GeometryEffect {
    var measure: CGFloat
    var shown: CGFloat
    /// The DEBUG oracle's key (`TakesRailGlideOracle`); unused outside DEBUG.
    var oracleKey: String = ""

    var animatableData: CGFloat {
        get { shown }
        set { shown = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        let x = TakesRailGlide.offset(boardWidth: size.width, measure: measure, shown: shown)
        #if DEBUG
        TakesRailGlideOracle.note(oracleKey, offset: x)
        #endif
        return ProjectionTransform(CGAffineTransform(translationX: x, y: 0))
    }
}

/// **The article's column — the measure's one layout road** for every reader
/// that draws it (the header's control line, the article): at most `measure`
/// wide, centred in the board less its side padding, drawn through the glide,
/// which `engaged` changing starts.
struct TakesRailGlideColumn: ViewModifier {
    let measure: CGFloat
    let engaged: Bool
    /// The glide's motion, decided by the host (`TakesRailGlide.animation`).
    let animation: Animation?
    /// Which reader this is — the DEBUG oracle's key.
    let part: String
    #if DEBUG
    @Environment(\.debugProbeScope) private var scope
    #endif

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: measure, alignment: .leading)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, TakesBoardView.articleSidePadding)
            .transaction { transaction in TakesRailGlide.keepContentsStill(&transaction) }
            .modifier(TakesRailGlideEffect(measure: measure, shown: measure, oracleKey: oracleKey))
            .transaction(value: engaged) { transaction in
                TakesRailGlide.engage(&transaction, animation: animation)
            }
    }

    private var oracleKey: String {
        #if DEBUG
        return "\(scope)|\(part)"
        #else
        return ""
        #endif
    }
}

#if DEBUG
/// **What the glide DREW, per column** (DEBUG — the pins' read): the offset
/// furthest from zero drawn since the last reset, the last one drawn, and how
/// many draws. Written from `effectValue`, which is not main-actor isolated,
/// so behind a lock. Keys are `<probe scope>|<part>`; a pin resets its own
/// scope before it reads.
nonisolated enum TakesRailGlideOracle {
    struct Seen: Equatable, Sendable {
        var peak: CGFloat = 0
        var last: CGFloat = 0
        var draws = 0
    }

    private static let table = Mutex<[String: Seen]>([:])
    /// Bounded like every DEBUG oracle: a long session never accretes a key
    /// per board forever.
    private static let cap = 256

    static func note(_ key: String, offset: CGFloat) {
        table.withLock { table in
            if table[key] == nil, table.count >= cap { table = [:] }
            var entry = table[key] ?? Seen()
            if abs(offset) > abs(entry.peak) { entry.peak = offset }
            entry.last = offset
            entry.draws += 1
            table[key] = entry
        }
    }

    static func seen(_ key: String) -> Seen? {
        table.withLock { $0[key] }
    }

    static func reset(_ scope: String) {
        table.withLock { table in
            table = table.filter { !$0.key.hasPrefix(scope + "|") }
        }
    }
}
#endif
