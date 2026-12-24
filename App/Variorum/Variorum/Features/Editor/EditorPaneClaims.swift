//
//  EditorPaneClaims.swift
//  Variorum
//
//  **What Write's editor claims because its pane is the live one** — and lets
//  go of when it stops being, whether or not the editor goes away. The app has
//  one live editor (`EditorRouter.active`, `.editing`), one answer to "where is
//  the carried block on your screen", one keyboard; an editor may stand on
//  screen beside another without being any of them.
//
//  An editor that WAITS is shown and takes nothing: its text view is not
//  editable, a drop is refused where the pointer is, Find's replacements are
//  not applied, and ⌘S — which AppKit offers to every view in the window, not to
//  the one with the keyboard — passes it by. Its page, its caret and selection,
//  its find bar and its typing history stay exactly as they were: nothing here
//  touches the text, the layout or the undo stack.
//
//  The verdict is `PaneMount.kind`'s, handed down by the pane host and pushed
//  here by the representable that builds the text view (a model never reads an
//  environment). An editor with no pane host above it is live.
//

import AppKit
import Foundation
import SwiftUI

/// Lifetime: the model owns this strongly; the back-reference is `unowned`
/// (`EditorSurfaceController`'s posture).
@MainActor
final class EditorPaneClaims {
    private unowned let model: EditorViewModel

    /// The pane's verdict, as this editor last heard it.
    private(set) var paneIsLive = true
    /// The pane has stopped being live with an act of hers still landing (a
    /// typed Return waiting its turn, a divide between its flush and its
    /// rewrite, the keys typed behind either): those land first, on a surface
    /// that will still take them.
    private var herActsAreLanding = false
    /// This editor's answer to "where is the carried block on your screen".
    private var placeProbe: UUID?
    /// The pane's own word on whether something in it holds the keyboard.
    weak var paneKeyboard: PaneKeyboard?

    init(model: EditorViewModel) {
        self.model = model
    }

    /// May an edit reach this editor's text at all? The note's own seal is
    /// asked beside this, never here (`EditorViewModel.surfaceIsEditable`).
    var takesEdits: Bool { paneIsLive || herActsAreLanding }

    private var routers: (editors: EditorRouter, commands: CommandRouter) {
        (model.session.editorRouter, model.session.commandRouter)
    }

    // MARK: - The verdict

    /// The pane the editor is born in, read by the representable that builds
    /// its text view — before the text view is attached, so an editor born in a
    /// pane that waits claims nothing for a beat.
    func follow(_ environment: EnvironmentValues) {
        paneKeyboard = environment.paneKeyboard
        follow(live: environment.paneMount.isLive)
    }

    /// The pane's verdict, at every change after.
    func follow(live: Bool) {
        guard live != paneIsLive else { return }
        paneIsLive = live
        guard let textView = model.textView else { return }  // `surfaceAttached` reads the verdict
        textView.isWaiting = !live
        if live {
            claim(textView)
            showEditability(textView)
            // The caret context says which editor she is in, and where: a click
            // that woke this pane moved the caret before anyone was listening.
            model.updateCaretContext()
            // A click may have woken the pane by its title, a comment or the
            // find field, and that is where she is typing.
            if paneKeyboard?.isHeldHere != true { takeKeyboard(textView) }
        } else {
            letGo()
            model.closeWhatStandsOverThePage()
            landHerWork(textView)
        }
    }

    // MARK: - The surface's own life

    func surfaceAttached(_ textView: EditorTextView) {
        textView.isWaiting = !paneIsLive
        // **AND AGAIN WHEN THIS VIEW REACHES THE SCREEN.** `active` means
        // "the last text view to attach", and in the book's Outline that is
        // the wrong object: SwiftUI realizes the focused note's
        // `InlineEditorSurface` twice (~40 ms apart, two models, no
        // `dismantleNSView`), and the SECOND is a projection-less orphan
        // whose view never enters a window (measured —
        // `EditorTextView.onWindowChange`). Holding `active`, it would be
        // asked to `finalizeWork()` by the quit and lock doors; a shadow has
        // no pending text, answers nil, and the note's OPEN TAIL — which only
        // `finalizeWork()` crystallizes — could be lost to a quit inside the
        // idle interval.
        //
        // The claim on window entry: the real view reaches the window a few
        // milliseconds later and takes `active` back, and the orphan can
        // never take it. A view leaving its window does NOT relinquish
        // (letting go is the verdict's and the teardown's), so a re-parent or
        // a window close cannot blank the router behind a live editor's back.
        textView.onWindowChange = { [weak self, weak textView] in
            guard let self, let textView, textView.window != nil, paneIsLive else { return }
            routers.editors.active = model
        }
        if paneIsLive {
            claim(textView)
        } else {
            textView.isEditable = false
        }
    }

    /// The surface is torn down: everything claimed goes, and the window-entry
    /// claim with it — a model that has let go must not re-take `active` if its
    /// view is re-parented on the way out.
    func surfaceLeft() {
        letGo()
        model.textView?.onWindowChange = nil
    }

    private func claim(_ textView: EditorTextView) {
        // The DETAIL editor answers "where is the carried block on your
        // screen?" when a mode switch asks. The inline book/pool
        // editor does not — it scrolls inside its host's scroll view and owns
        // no viewport of its own (the `revealLanding` rule, one door over).
        if model.scrollView != nil, placeProbe == nil {
            placeProbe = routers.commands.registerBlockPlaceProbe {
                [weak model] in model?.carriedBlockPlace()
            }
        }
        textView.onCommitShortcut = { [weak model] in model?.commitCaretVariant() }
        routers.editors.active = model
    }

    private func letGo() {
        if let placeProbe {
            routers.commands.unregisterBlockPlaceProbe(placeProbe)
            self.placeProbe = nil
        }
        model.textView?.onCommitShortcut = nil
        if routers.editors.active === model { routers.editors.active = nil }
        if routers.editors.editing === model { routers.editors.editing = nil }
    }

    // MARK: - What only the live editor says

    /// THIS is the editor under the caret — the fact the sidebar's note box
    /// builds its bar from (`EditorRouter.editing`, whose comment has the
    /// measured reason it is not `active`). Assigned only on a change, so a
    /// caret walking inside one block writes nothing and wakes nobody.
    func sayTheCaretIsHere() {
        guard paneIsLive, routers.editors.editing !== model else { return }
        routers.editors.editing = model
    }

    /// Every landing that puts her in this editor takes the keyboard through
    /// here. Answers false where the text view has no window yet.
    @discardableResult
    func takeKeyboard(_ textView: NSTextView) -> Bool {
        guard paneIsLive else { return true }
        guard let window = textView.window else { return false }
        window.makeFirstResponder(textView)
        return true
    }

    // MARK: - What she had not finished

    /// The structural flight holds the surface shut by itself and re-reads this
    /// at its end.
    private func showEditability(_ textView: EditorTextView) {
        guard !model.structuralInFlight else { return }
        textView.isEditable = model.surfaceIsEditable
    }

    /// Her acts, then her typing, then the open tail's block: what leaving
    /// lands, landed as the pane starts to wait. No leaving savepoint: the note
    /// is still shown.
    private func landHerWork(_ textView: EditorTextView) {
        herActsAreLanding = model.hasActsUnderWay
        showEditability(textView)
        Task { [model] in  // strongly: her words outlive the pane
            if herActsAreLanding {
                // An approved replacement has no flight yet: it takes the latch
                // inside its own task.
                if let replacing = model.findReplaceTask { await replacing.value }
                await model.awaitActsAtRest()
                herActsAreLanding = false
                showEditability(textView)
            }
            await model.landTyping()
        }
    }
}
