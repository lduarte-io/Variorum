//
//  PublishPresenter.swift
//  Variorum (Mac)
//
//  How a window shows Publish…'s sheet, as it shows Export Working Copy…'s: a
//  door names a note on its own window's `ShellRouter`, and `publishing(…)`, on
//  `RootView` and on `NoteWindowView`, adopts the request, runs the act's first
//  half and shows the sheet. The save panel opens once the sheet has gone.
//

import SwiftUI
import VariorumCore

// MARK: - The door a view inside a window presses

/// This window's road to the sheet, for a menu that holds a note and no router.
nonisolated struct PublishDoor: Equatable, Sendable {
    private let router: ShellRouter

    init(router: ShellRouter) { self.router = router }

    @MainActor
    func open(_ postID: String) {
        router.publishRequest = ShellRouter.PublishRequest(postID: postID, token: UUID())
    }

    /// The same window's door is the same door, so a window drawing itself again
    /// leaves the views that read it alone.
    static func == (one: PublishDoor, other: PublishDoor) -> Bool { one.router === other.router }
}

private struct PublishDoorKey: EnvironmentKey {
    static let defaultValue: PublishDoor? = nil
}

extension EnvironmentValues {
    /// Nil where no window put one (a harness mount): the menus then draw no
    /// Publish… (P-2).
    var publishDoor: PublishDoor? {
        get { self[PublishDoorKey.self] }
        set { self[PublishDoorKey.self] = newValue }
    }
}

// MARK: - The window's half

extension View {
    /// The window shows Publish…'s sheet for whatever note its router is asked
    /// for, and hands every view in it the door that asks.
    func publishing(session: AppSession, router: ShellRouter, windowID: UUID, theme: ThemeStore) -> some View {
        modifier(PublishPresenter(session: session, router: router, windowID: windowID, theme: theme))
    }
}

/// Who shows the sheet for one press, decided apart from any window.
@MainActor
enum PublishPresentation {
    /// The model for the window's own sheet. Nil when Write's take panel took
    /// it, and nil once a refusal has been spoken.
    ///
    /// While the take panel is up in this window it is a sheet over the note,
    /// and one of the window's own would wait unseen behind it. The panel then
    /// shows this one over itself, by the road the ⌘K palette takes. Where that
    /// road is taken already, by the palette or by another sheet handed over
    /// the same way, the press is answered in words (P-2).
    static func adopt(
        postID: String, session: AppSession, window: UUID, memory: PublishMemoryStore,
        sheetIsUp: @MainActor () -> Bool, compose: @MainActor (PublishModel) -> PaletteOverPanel
    ) async -> PublishModel? {
        // Asked before the read, and again after it: something can open meanwhile.
        if let refusal = refusal(session, window, sheetIsUp()) {
            session.status.refuse(refusal)
            return nil
        }
        guard let offer = await PublishAct.offer(postID: postID, session: session, memory: memory) else { return nil }
        if let refusal = refusal(session, window, sheetIsUp()) {
            session.status.refuse(refusal)
            return nil
        }
        let model = PublishModel(offer)
        return session.commandRouter.presentPaletteOverWriteTakesPanel(compose(model), inWindow: window) ? nil : model
    }

    private static func refusal(_ session: AppSession, _ window: UUID, _ sheetIsUp: Bool) -> String? {
        if sheetIsUp { return PublishCopy.alreadyOpen }
        return session.commandRouter.paletteOverWriteTakesPanel(inWindow: window)
            ? PublishCopy.somethingOverTheTakes : nil
    }
}

private struct PublishPresenter: ViewModifier {
    let session: AppSession
    let router: ShellRouter
    let windowID: UUID
    let theme: ThemeStore

    @State private var sheet: PublishModel?
    /// The one on show: `sheet` is nil by the time the sheet has gone. It holds
    /// the note, so it is let go with the sheet.
    @State private var shown: PublishModel?
    /// A press is being answered. A second one meanwhile asks for the same.
    @State private var isOpening = false

    func body(content: Content) -> some View {
        content
            .environment(\.publishDoor, PublishDoor(router: router))
            .sheet(item: $sheet, onDismiss: {
                let gone = shown
                shown = nil
                finish(gone)
            }) { face($0) }
            .onChange(of: router.publishRequest) { _, request in
                guard let request else { return }
                router.publishRequest = nil
                guard !isOpening else { return }
                isOpening = true
                Task { @MainActor in
                    await open(request.postID)
                    isOpening = false
                }
            }
    }

    private func face(_ model: PublishModel) -> some View {
        PublishSheet(model: model).environment(theme)
    }

    private func open(_ postID: String) async {
        let model = await PublishPresentation.adopt(
            postID: postID, session: session, window: windowID, memory: .live,
            sheetIsUp: { sheet != nil },
            compose: { model in
                PaletteOverPanel(view: AnyView(face(model)), afterDismiss: { finish(model) })
            })
        guard let model else { return }
        shown = model
        sheet = model
    }

    private func finish(_ model: PublishModel?) {
        guard let model, let order = model.order else { return }
        Task { @MainActor in
            await PublishAct.publish(order, of: model.offer, session: session, memory: .live)
        }
    }
}
