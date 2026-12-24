//
//  StructuralFlight.swift
//  Variorum (Mac)
//
//  **One structural act lands at a time, per NOTE.** A divide, a merge, a
//  delete — any act that rewrites a note's rows — flushes the note's typing,
//  runs its operation, and only then shows the result. A keystroke recorded
//  between the flush and the operation would autosave the block's OLD text over
//  the rows the operation just wrote: the same words, twice. Every surface that
//  can start such an act takes this latch first, and refuses while it is up.
//
//  It is the NOTE's and not the surface's because the hazard is the note's: the
//  rows and the autosave pipeline are shared by every surface that shows the
//  note (Write and its take panel, a board, a book's live note beside the same
//  note in another pane). It lives on the one object those surfaces already
//  share, the note's `AutosaveCoordinator` — so it exists exactly as long as
//  the pipeline it protects. The phone keeps its own latch (`MobileStructural`).
//

import Foundation
import Observation

@MainActor
@Observable
final class StructuralFlight {
    /// An act is landing on this note. Observed: a board's panes freeze on it.
    private(set) var isUp = false

    @ObservationIgnored private var others: [UUID: @MainActor () -> Void] = [:]

    /// Takes the latch, or answers `false` when an act is already landing —
    /// asked and taken in one step, so two surfaces can never both pass.
    func begin() -> Bool {
        guard !isUp else { return false }
        isUp = true
        return true
    }

    /// The act is over: the surface that flew it settles first (`settling`),
    /// then every OTHER surface watching the note hears that it may — each held
    /// something back for the flight (a projection, the header's editability,
    /// the idle clock) and has no end of its own to let it go at.
    func land(from surface: UUID? = nil, settling: () -> Void = {}) {
        guard isUp else { return }
        isUp = false
        settling()
        for (token, act) in others where token != surface { act() }
    }

    /// A surface that holds things back during a flight asks to hear its end.
    func onLanding(_ act: @escaping @MainActor () -> Void) -> UUID {
        let token = UUID()
        others[token] = act
        return token
    }

    func stopListening(_ token: UUID) {
        others[token] = nil
    }
}
