//
//  WorkingCopyExportSheet.swift
//  Variorum (Mac)
//
//  Export Working Copy…'s sheet, and how a window shows it.
//
//  The WINDOW presents: a door names a note on its own window's `ShellRouter`,
//  and `workingCopyExport(…)`, on `RootView` and on `NoteWindowView`, adopts the
//  request, asks the act for the numbers and shows the sheet. A door inside a
//  view reaches that router through the environment (`WorkingCopyDoor`), so the
//  sheet opens in the window the door was pressed in. The save panel opens once
//  the sheet has gone.
//

import SwiftUI
import VariorumCore

// MARK: - What the sheet holds

/// The numbers and the two ticks, never the note's text. Both ticks start on at
/// every open, and nothing of a choice is remembered.
@MainActor
@Observable
final class WorkingCopyExportModel: Identifiable {
    let offer: WorkingCopyExport.Offer
    var contents = VariorumFile.Contents.everything
    /// Set by Export…, and read once the sheet has gone. Nil is a cancel.
    private(set) var chosen: VariorumFile.Contents?

    init(_ offer: WorkingCopyExport.Offer) { self.offer = offer }

    /// Whether the tick changes the file, the other standing as it is. One that
    /// changes nothing is greyed.
    var commentsAdd: Bool { offer.counts.commentsAddSomething(withHistory: contents.history) }
    var historyAdds: Bool { offer.counts.historyAddsSomething }

    func choose() { chosen = contents }
}

// MARK: - The sheet

struct WorkingCopyExportSheet: View {
    @Bindable var model: WorkingCopyExportModel

    @Environment(ThemeStore.self) private var themeStore: ThemeStore?
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    private typealias Copy = WorkingCopyExportCopy

    private var tokens: VoiceTokens {
        themeStore?.tokens(for: scheme) ?? .fallback(for: scheme)
    }

    var body: some View {
        let counts = model.offer.counts
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(Copy.title)
                    .font(tokens.heading)
                    .foregroundStyle(tokens.ink)
                    .lineLimit(1)
                prose(Copy.lead(noteTitle: model.offer.title), lines: 3)
            }
            section(Copy.alwaysHeader) { prose(Copy.always(lenses: counts.lenses)) }
            section(Copy.choiceHeader) {
                tick(
                    Copy.commentsTick, says: Copy.comments(counts, withHistory: model.contents.history),
                    adds: model.commentsAdd, isOn: $model.contents.comments)
                tick(
                    Copy.historyTick, says: Copy.history(counts), adds: model.historyAdds,
                    isOn: $model.contents.history)
                VStack(alignment: .leading, spacing: 4) {
                    prose(Copy.historyIs)
                    prose(Copy.otherLibraryThins)
                }
                .padding(.leading, 20)
            }
            section(Copy.neverHeader) { prose(Copy.never) }
            HStack {
                Button(tokens.chromeLabel(Copy.cancel)) { dismiss() }
                    .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button(tokens.chromeLabel(Copy.export)) {
                    model.choose()
                    dismiss()
                }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .primary))
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(16)
        .frame(width: 520, alignment: .leading)
        .background(tokens.surface)
    }

    private func section(_ header: String, @ViewBuilder _ content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(tokens.chromeLabel(header))
                .font(tokens.small)
                .foregroundStyle(tokens.ink)
                .lineLimit(1)
            content()
        }
    }

    private func prose(_ words: String, lines: Int = 5) -> some View {
        Text(words)
            .font(tokens.small)
            .foregroundStyle(tokens.muted)
            .lineLimit(lines)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// One tick and what it adds. Its line greys while it is off, and while it
    /// adds nothing, when there is nothing to press either.
    private func tick(_ name: String, says: String, adds: Bool, isOn: Binding<Bool>) -> some View {
        let counted = adds && isOn.wrappedValue
        return Toggle(isOn: isOn) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(name)
                    .foregroundStyle(counted ? tokens.ink : tokens.faint)
                    .lineLimit(1)
                Text("\u{00B7} \(says)")
                    .foregroundStyle(counted ? tokens.muted : tokens.faint)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(tokens.small)
        }
        .toggleStyle(.checkbox)
        .disabled(!adds)
    }
}

// MARK: - The door a view inside a window presses

/// This window's road to the sheet, for a menu that holds a note and no router.
nonisolated struct WorkingCopyDoor: Equatable, Sendable {
    private let router: ShellRouter

    init(router: ShellRouter) { self.router = router }

    @MainActor
    func open(_ postID: String) {
        router.workingCopyRequest = ShellRouter.WorkingCopyRequest(postID: postID, token: UUID())
    }

    /// The same window's door is the same door, so a window drawing itself again
    /// leaves the views that read it alone.
    static func == (one: WorkingCopyDoor, other: WorkingCopyDoor) -> Bool { one.router === other.router }
}

private struct WorkingCopyDoorKey: EnvironmentKey {
    static let defaultValue: WorkingCopyDoor? = nil
}

extension EnvironmentValues {
    /// Nil where no window put one (a harness mount): the menus then draw no
    /// Export Working Copy… (P-2).
    var workingCopyDoor: WorkingCopyDoor? {
        get { self[WorkingCopyDoorKey.self] }
        set { self[WorkingCopyDoorKey.self] = newValue }
    }
}

// MARK: - The window's half

extension View {
    /// The window shows Export Working Copy…'s sheet for whatever note its
    /// router is asked for, and hands every view in it the door that asks.
    func workingCopyExport(
        session: AppSession, router: ShellRouter, windowID: UUID, theme: ThemeStore
    ) -> some View {
        modifier(WorkingCopyExportPresenter(session: session, router: router, windowID: windowID, theme: theme))
    }
}

/// Who shows the sheet for one press, decided apart from any window.
@MainActor
enum WorkingCopyExportPresentation {
    /// The model for the window's own sheet. Nil when Write's take panel took
    /// it, and nil once a refusal has been spoken.
    ///
    /// While the take panel is up in this window it is a sheet over the note,
    /// and one of the window's own would wait unseen behind it. The panel then
    /// shows this one over itself, by the road the ⌘K palette takes. Where that
    /// road is taken already, by the palette or by another sheet handed over
    /// the same way, the press is answered in words (P-2), as Publish…'s is.
    static func adopt(
        postID: String, session: AppSession, window: UUID,
        sheetIsUp: @MainActor () -> Bool, compose: @MainActor (WorkingCopyExportModel) -> PaletteOverPanel
    ) async -> WorkingCopyExportModel? {
        // Asked before the read, and again after it: something can open meanwhile.
        if let refusal = refusal(session, window, sheetIsUp()) {
            session.status.refuse(refusal)
            return nil
        }
        guard let offer = await WorkingCopyExport.offer(postID: postID, session: session) else { return nil }
        if let refusal = refusal(session, window, sheetIsUp()) {
            session.status.refuse(refusal)
            return nil
        }
        let model = WorkingCopyExportModel(offer)
        return session.commandRouter.presentPaletteOverWriteTakesPanel(compose(model), inWindow: window) ? nil : model
    }

    private static func refusal(_ session: AppSession, _ window: UUID, _ sheetIsUp: Bool) -> String? {
        if sheetIsUp { return WorkingCopyExportCopy.alreadyOpen }
        return session.commandRouter.paletteOverWriteTakesPanel(inWindow: window)
            ? WorkingCopyExportCopy.somethingOverTheTakes : nil
    }
}

private struct WorkingCopyExportPresenter: ViewModifier {
    let session: AppSession
    let router: ShellRouter
    let windowID: UUID
    let theme: ThemeStore

    @State private var sheet: WorkingCopyExportModel?
    /// The one last shown: `sheet` is nil by the time the sheet has gone.
    @State private var shown: WorkingCopyExportModel?
    /// A press is being answered. A second one meanwhile asks for the same.
    @State private var isOpening = false

    func body(content: Content) -> some View {
        content
            .environment(\.workingCopyDoor, WorkingCopyDoor(router: router))
            .sheet(item: $sheet, onDismiss: { finish(shown) }) { face($0) }
            .onChange(of: router.workingCopyRequest) { _, request in
                guard let request else { return }
                router.workingCopyRequest = nil
                guard !isOpening else { return }
                isOpening = true
                Task { @MainActor in
                    await open(request.postID)
                    isOpening = false
                }
            }
    }

    private func face(_ model: WorkingCopyExportModel) -> some View {
        WorkingCopyExportSheet(model: model).environment(theme)
    }

    private func open(_ postID: String) async {
        let model = await WorkingCopyExportPresentation.adopt(
            postID: postID, session: session, window: windowID,
            sheetIsUp: { sheet != nil },
            compose: { model in
                PaletteOverPanel(view: AnyView(face(model)), afterDismiss: { finish(model) })
            })
        guard let model else { return }
        shown = model
        sheet = model
    }

    private func finish(_ model: WorkingCopyExportModel?) {
        guard let model, let contents = model.chosen else { return }
        Task { @MainActor in
            await WorkingCopyExport.export(postID: model.offer.postID, contents: contents, session: session)
        }
    }
}
