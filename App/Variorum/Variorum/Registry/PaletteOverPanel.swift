//
//  PaletteOverPanel.swift
//  Variorum (Mac)
//
//  ⌘K over Write's take panel (R-982-3): the window composes its ONE palette
//  and decides, once, at the request, who presents it — the take panel
//  attached in this window, over itself, or the window's own sheet. The
//  decision reads the router's attachment, never a broadcast (P-4); the panel
//  renders what it is handed and never constructs, holds or calls the
//  palette's model (`notes/plans/fixes/vx-982-editor-take-panel-fixes.md`).
//

import SwiftUI

/// How a picked row's act is held until the palette's sheet has gone — the
/// one sequencing point over the panel: a surface the act presents (History,
/// comments, the label sheet) is asked for only once no sheet is dismissing.
typealias PalettePickDeferral = (@escaping @MainActor () -> Void) -> Void

/// A ⌘K palette the window composed, handed to Write's take panel to present
/// over itself. The panel renders `view` and calls `afterDismiss` once its
/// sheet has gone; nothing in it names the palette's model.
struct PaletteOverPanel: Identifiable {
    let id = UUID()
    let view: AnyView
    let afterDismiss: @MainActor () -> Void
}

/// One presentation's picked act, held until `run` (the panel's dismissal).
final class DeferredPalettePick {
    private var act: (@MainActor () -> Void)?

    func hold(_ act: @escaping @MainActor () -> Void) {
        self.act = act
    }

    func run() {
        let act = self.act
        self.act = nil
        act?()
    }
}

/// Where one ⌘K request presents.
enum PalettePresentation: Equatable {
    /// A palette is already up — over a panel or as the window's sheet — and
    /// ⌘K does nothing.
    case alreadyUp
    /// The take panel attached in this window presents it over itself — at
    /// once, or once a sheet of the panel's own has gone.
    case overPanel
    /// No take panel in this window took it: the window presents its own sheet.
    case root
}

/// THE decision, made once per request from the router's state.
enum PaletteAdoption {
    /// `compose` builds the window's palette with the given pick deferral; the
    /// window's own sheet composes it with none.
    static func adopt(
        router: CommandRouter, window: UUID?, rootPaletteOpen: Bool,
        compose: (_ deferPick: @escaping PalettePickDeferral) -> AnyView
    ) -> PalettePresentation {
        if paletteIsUp(router: router, window: window, rootPaletteOpen: rootPaletteOpen) { return .alreadyUp }
        let pick = DeferredPalettePick()
        let palette = PaletteOverPanel(view: compose(pick.hold), afterDismiss: pick.run)
        return router.presentPaletteOverWriteTakesPanel(palette, inWindow: window) ? .overPanel : .root
    }

    /// Whether this window's ⌘K palette is up — its own sheet, or over a take
    /// panel. ⌘K then does nothing, and the window's sidebar field drives
    /// nothing.
    static func paletteIsUp(router: CommandRouter, window: UUID?, rootPaletteOpen: Bool) -> Bool {
        rootPaletteOpen || router.paletteOverWriteTakesPanel(inWindow: window)
    }
}
