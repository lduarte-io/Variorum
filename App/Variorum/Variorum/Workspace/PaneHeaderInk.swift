//
//  PaneHeaderInk.swift
//  Variorum (Mac)
//
//  **Which pane is the active one is said by ink alone** (P-1397-1,
//  PROVISIONAL): two notes side by side wear the same header at the same size,
//  the active one's in the voice's full ink and the waiting one's in its muted
//  ink. Roles of the voice's own tokens and nothing else — no size, no border,
//  no colour of its own — so a change of pane moves nothing.
//
//  The header is the pane's context bar and its masthead. What keeps its own
//  colour there is what a colour MEANS: a tag's pill, the shared-with-AI and
//  Private marks, an open field's accent.
//

import SwiftUI

extension VoiceTokens {
    /// The header's words.
    func headerInk(_ pane: PaneMount.Kind) -> Color { pane == .waiting ? muted : ink }

    /// The header's lit doors.
    func headerAccent(_ pane: PaneMount.Kind) -> Color { pane == .waiting ? muted : accent }

    /// A title standing in for a name the note does not have (its day) is muted
    /// in the active pane already, so where the pane waits it steps down once
    /// more: an unnamed note says which pane is active as a named one does.
    func headerStandIn(_ pane: PaneMount.Kind) -> Color { pane == .waiting ? faint : muted }
}
