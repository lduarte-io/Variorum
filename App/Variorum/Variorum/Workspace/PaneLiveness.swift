//
//  PaneLiveness.swift
//  Variorum (Mac)
//
//  **How a surface learns whether its pane is the live one.** `PaneMount.kind`
//  is the one verdict; `PaneHost` hands it to everything the pane holds, once,
//  as an environment value. A surface that claims something the app has one of —
//  the detail registration, a routed-command handler, the live editor's slot,
//  the keyboard, the one live ring — claims it because this says `.live`, and
//  lets it go when this stops saying so, whether or not the surface goes away.
//  Nothing below the pane host asks the question again from focus, from the
//  window's key-ness, or from being mounted.
//

import SwiftUI

private struct PaneMountKey: EnvironmentKey {
    /// A surface with no pane host above it (a sheet's own content, a pin's
    /// bare mount) is the only one there is.
    static let defaultValue = PaneMount.Kind.live
}

private struct PaneKeyboardKey: EnvironmentKey {
    static let defaultValue: PaneKeyboard? = nil
}

extension EnvironmentValues {
    var paneMount: PaneMount.Kind {
        get { self[PaneMountKey.self] }
        set { self[PaneMountKey.self] = newValue }
    }

    /// The pane's own word on whether something in it holds the keyboard; nil
    /// where no pane host stands above.
    var paneKeyboard: PaneKeyboard? {
        get { self[PaneKeyboardKey.self] }
        set { self[PaneKeyboardKey.self] = newValue }
    }
}

extension View {
    /// Tells a surface whether its pane is the live one: when it appears, and
    /// at every change while it stays. A surface that goes away lets go in its
    /// own `onDisappear`, as it would with one pane.
    func followsPaneLiveness(_ follow: @escaping (_ live: Bool) -> Void) -> some View {
        modifier(PaneLivenessFollower(follow: follow))
    }
}

private struct PaneLivenessFollower: ViewModifier {
    @Environment(\.paneMount) private var paneMount
    let follow: (Bool) -> Void

    func body(content: Content) -> some View {
        content
            .onAppear { follow(paneMount.isLive) }
            .onChange(of: paneMount.isLive) { _, live in follow(live) }
    }
}

// MARK: - The keyboard moves with the verdict

/// **Whether something in this pane holds the window's keyboard.** A pane whose
/// surfaces stay on screen would keep it where AppKit left it — a title being
/// renamed, a comment, a find field — and the next key would land in the pane
/// she just left; so a pane that starts to wait lets it go. And a surface that
/// becomes the live one takes it only where nothing in its pane holds it
/// already. Asked by RECTANGLE because that
/// is all a pane is (`PaneFocusClick`'s rule): the thing holding the keyboard
/// belongs to the pane its page stands in, a field scrolled out of view
/// included.
@MainActor
final class PaneKeyboard {
    fileprivate weak var view: NSView?

    var isHeldHere: Bool {
        guard let view, let window = view.window,
              let holder = window.firstResponder as? NSView, holder.window === window,
              // The window's own hosting view holds it for SwiftUI's focusable
              // things, wherever they stand: that names no pane.
              !view.isDescendant(of: holder)
        else { return false }
        var page: NSView = holder
        var ancestor = holder.superview
        while let next = ancestor {
            if next is NSScrollView { page = next }
            ancestor = next.superview
        }
        let stands = page.convert(page.bounds, to: nil)
        return view.convert(view.bounds, to: nil).contains(CGPoint(x: stands.midX, y: stands.midY))
    }

    func letGo() {
        guard isHeldHere else { return }
        view?.window?.makeFirstResponder(nil)
    }
}

/// The pane's rectangle, for `PaneKeyboard`: draws nothing, takes no click.
struct PaneKeyboardReader: NSViewRepresentable {
    let keyboard: PaneKeyboard

    func makeNSView(context: Context) -> NSView {
        let view = RectangleView()
        keyboard.view = view
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) { keyboard.view = nsView }

    private final class RectangleView: NSView {
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
}
