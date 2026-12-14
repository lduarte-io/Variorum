//
//  TagColorDoor.swift
//  Variorum (Mac)
//
//  Settings ▸ Tags' colour door (R-1151-4). Each row carries one swatch
//  showing the colour the tag WEARS — its chosen colour's ink, or, with none
//  chosen, its own hue inside a dashed ring. It opens the selector: the twelve
//  defaults in two rows of six around the wheel, none, a custom swatch, a hex
//  field and the system colour panel's well. The current choice reads as
//  selected at a glance — a ring in the label ink and its name in the label
//  ink — and carries the selected trait. A settled pick writes that ONE tag
//  row (`TagsViewModel.setTagColor` → `Operations.setTagColor`); the draft,
//  its settling, the popover's hold while the colour panel edits the well, and
//  ⎋'s abandon are `TagColorSelector`'s. The pane's listing is live, so the
//  swatch, and every pill in every window, follow.
//
//  The door itself is Tag-free (`ColorChoiceDoor` — a title, the stored
//  choice, the ink "none" wears, its words, the write): Settings ▸ Wings'
//  cards open the same popover over the same brain (VX-1088), and
//  `TagColorDoor` is the tag's wrapper around it.
//
//  Its own file because `AppSettingsView` is a long file and a door that
//  arrives inside a pane is how a pane becomes a god file (P-9 —
//  `PaletteSettingsRow`'s precedent). Every colour drawn here is the token
//  layer's (`TagColorInk`, `TagChipColor`), never a second spelling.
//

import AppKit
import SwiftUI
import VariorumCore

/// What one swatch draws.
nonisolated enum TagSwatchFace: Equatable, Sendable {
    /// Filled with the chosen colour's ink.
    case chosen(TagColorChoice)
    /// The tag's own hue (no colour chosen), inside a dashed ring.
    case own(path: String)
    /// A dashed ring with nothing inside (the custom swatch before a colour
    /// is drafted).
    case empty
}

struct TagColorDoor: View {
    let tag: Tag
    /// The pick — the host writes it (the model's no-op guard and the op's).
    let onPick: (TagColorChoice?) -> Void

    /// **The defaults in the popover's two rows**, around the wheel (the
    /// door's own list — `ColorChoiceDoor.rows`).
    static let rows: [[TagColor]] = ColorChoiceDoor.rows

    /// **Every choice a press can settle**, in reading order: the twelve,
    /// then none (the custom swatch settles the draft).
    static let choices: [TagColorChoice?] = ColorChoiceDoor.choices

    /// What the row's swatch draws for a tag: the colour it wears (VX-1149).
    static func rowFace(_ tag: Tag) -> TagSwatchFace {
        TagColorChoice(stored: tag.color).map(TagSwatchFace.chosen) ?? .own(path: tag.path)
    }

    /// What the row wears: its stored choice, read through the one rule.
    private var current: TagColorChoice? { TagColorChoice(stored: tag.color) }

    /// The Tag-free door, told the tag's words, its own hue for "none" and
    /// its id for the pins' probe.
    var body: some View {
        let path = tag.path
        ColorChoiceDoor(
            title: TagManagerCopy.colourTitle(name: tag.name),
            stored: current,
            noneInk: { TagChipColor.color(forPath: path, dark: $0) },
            noneHelp: TagManagerCopy.choiceHelp(nil),
            help: TagManagerCopy.colourHelp(name: tag.name, current: current),
            accessibilityLabel: CapabilityRegistry.capability(.setTagColor).verb,
            accessibilityValue: TagManagerCopy.colourDescription(current),
            probeKey: tag.id,
            onPick: onPick)
    }
}

/// **The colour door, Tag-free** (VX-1088 — Settings ▸ Tags' rows through
/// `TagColorDoor`, Settings ▸ Wings' cards): a swatch showing the colour a
/// thing wears — its chosen colour's ink, or, with none chosen, the colour it
/// falls back to inside a dashed ring — opening the selector popover over the
/// one brain (`TagColorSelector`). The host hands in the popover's title, the
/// stored choice, the ink "none" wears, its words, and the write.
struct ColorChoiceDoor: View {
    /// The popover's heading.
    let title: String
    /// The choice as stored (nil = none chosen).
    let stored: TagColorChoice?
    /// The ink the swatch wears with none chosen, per appearance (dark?).
    let noneInk: (Bool) -> Color
    /// The none cell's hover — what "none" falls back to.
    let noneHelp: String
    /// The swatch's hover.
    let help: String
    let accessibilityLabel: String
    let accessibilityValue: String
    /// The pins' handle on this door (`TagColorDoorProbe`, DEBUG).
    let probeKey: String
    /// The pick — the host writes it.
    let onPick: (TagColorChoice?) -> Void

    /// The open popover's brain; nil while it is closed.
    @State private var selector: TagColorSelector?
    /// The open popover's well, so every close road lets the panel go itself.
    @State private var wellHandle = TagColorWell.Handle()
    @Environment(\.colorScheme) private var scheme

    /// **The defaults in the popover's two rows**, around the wheel. Data, so
    /// the face and its pin read one list.
    static let rows: [[TagColor]] = [Array(TagColor.allCases.prefix(6)), Array(TagColor.allCases.dropFirst(6))]

    /// **Every choice a press can settle**, in reading order: the twelve,
    /// then none (the custom swatch settles the draft).
    static let choices: [TagColorChoice?] = TagColor.allCases.map { .token($0) } + [nil]

    /// What one swatch draws.
    private enum Face {
        /// Filled with the chosen colour's ink.
        case chosen(TagColorChoice)
        /// None chosen: the fallback ink inside a dashed ring.
        case fallback
        /// A dashed ring with nothing inside (the custom swatch before a
        /// colour is drafted).
        case empty
    }

    private var dark: Bool { scheme == .dark }

    var body: some View {
        Button {
            open()
        } label: {
            swatch(stored.map(Face.chosen) ?? .fallback, size: 12)
                .frame(width: 16, height: 16)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .help(help)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(accessibilityValue)
        .popover(
            isPresented: Binding(get: { selector != nil }, set: { if !$0 { close() } }),
            arrowEdge: .bottom
        ) {
            if let selector {
                selectorFace(selector)
                    // A popover closes on a click outside it, and the colour
                    // panel is outside it: held open while the panel edits
                    // the well (a non-transient popover), transient otherwise.
                    .interactiveDismissDisabled(selector.holdsOpen)
                    // ⎋, heard before the popover's own close, so it can be
                    // told from a click away: it abandons the draft.
                    .background(EscapeKeyReader { cancel() })
            }
        }
        // Another window or device moved the stored choice under an open
        // popover.
        .onChange(of: stored) { _, stored in
            selector?.storedChanged(stored)
        }
        // The door itself leaving (a pane switch, the row deleted, the window
        // closing — reachable while the popover is held, since a held
        // popover's outside click still lands) closes the popover as a click
        // away does: a drafted colour settles once (P-1151-R2-1).
        .onDisappear { close() }
        #if DEBUG
        .onAppear { TagColorDoorProbe.doors[probeKey] = .init(open: { open() }, selector: { selector }) }
        .onDisappear { TagColorDoorProbe.doors[probeKey] = nil }
        #endif
    }

    // MARK: - Opening and closing

    /// The row's swatch, pressed. While the popover is open the press changes
    /// nothing: the swatch is outside the popover, so a held popover lets the
    /// press land here, and a fresh selector would drop the draft unwritten
    /// and stop holding while the panel still edits the well (P-1151-R4-1).
    private func open() {
        guard selector == nil else { return }
        let pick = onPick
        selector = TagColorSelector(stored: stored, wellStart: wellStart) { pick($0) }
    }

    /// The popover is going (a click away, or the door itself leaving): an
    /// unsettled draft settles (or not) once; the selector goes inert, so a
    /// late change from the colour panel writes nothing; and the well lets the
    /// panel go — when the door itself leaves, the popover's content is not
    /// torn down with it (measured: the well stayed the panel's), so the
    /// well's own teardown cannot be the one road.
    private func close() {
        selector?.dismiss()
        selector = nil
        wellHandle.letGo()
    }

    /// ⎋: the popover closes and its draft is abandoned (P-1151-R1-2).
    private func cancel() {
        selector?.cancel()
        selector = nil
        wellHandle.letGo()
    }

    /// A press settled the pick: the popover closes behind it.
    private func closeIfSettled(_ selector: TagColorSelector) {
        guard !selector.isOpen else { return }
        self.selector = nil
        wellHandle.letGo()
    }

    // MARK: - The popover

    private func selectorFace(_ selector: TagColorSelector) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(Self.rows.enumerated()), id: \.offset) { _, row in
                    HStack(alignment: .top, spacing: 8) {
                        ForEach(row, id: \.self) { token in
                            choiceButton(selector, .token(token))
                        }
                    }
                }
            }
            HStack(alignment: .top, spacing: 8) {
                choiceButton(selector, nil)
                customButton(selector)
                hexEntry(selector)
            }
            if let line = selector.line {
                Text(line)
                    .font(.caption)
                    .alarmVoice()
                    .lineLimit(2)
                    .frame(width: Self.lineWidth, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        // P-8: the popover's labels state their own line policy.
        .lineLimit(1)
        .fixedSize()
    }

    /// The width of the popover's two rows — what its one line wraps within.
    private static let cellWidth: CGFloat = 44
    private static let lineWidth: CGFloat = cellWidth * 6 + 8 * 5

    /// A default or none: its swatch over its name, the selected one ringed
    /// and named in the label ink.
    private func choiceButton(_ selector: TagColorSelector, _ choice: TagColorChoice?) -> some View {
        let selected = selector.selected == choice
        let face = choice.map(Face.chosen) ?? .fallback
        return Button {
            selector.pick(choice)
            closeIfSettled(selector)
        } label: {
            cell(face, name: TagManagerCopy.colourName(choice), selected: selected)
        }
        .buttonStyle(.plain)
        .help(choice == nil ? noneHelp : TagManagerCopy.choiceHelp(choice))
        .accessibilityLabel(TagManagerCopy.colourName(choice))
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }

    /// Her own colour: the drafted (or stored) custom colour's ink, else an
    /// empty ring. A press settles the draft.
    private func customButton(_ selector: TagColorSelector) -> some View {
        let face = selector.customValue.map { Face.chosen(.custom($0)) } ?? .empty
        let selected = selector.customSelected
        let value = selector.customValue.map { TagColorChoice.custom($0) }
        return Button {
            selector.pickCustom()
            closeIfSettled(selector)
        } label: {
            cell(face, name: TagManagerCopy.customName, selected: selected)
        }
        .buttonStyle(.plain)
        .help(TagManagerCopy.customHelp)
        .accessibilityLabel(value.map(TagManagerCopy.colourDescription) ?? TagManagerCopy.customName)
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }

    /// The hex field (her literal value; ⏎ settles) and the well that opens
    /// the system colour panel and fills it.
    private func hexEntry(_ selector: TagColorSelector) -> some View {
        HStack(spacing: 6) {
            TextField(
                TagManagerCopy.hexFieldLabel,
                text: Binding(get: { selector.hexText }, set: { selector.hexEdited($0) }),
                prompt: Text(TagManagerCopy.hexPrompt))
                .labelsHidden()
                .textFieldStyle(.roundedBorder)
                .font(.caption.monospaced())
                .frame(width: 84)
                .onSubmit {
                    selector.submitHex()
                    closeIfSettled(selector)
                }
                .accessibilityLabel(TagManagerCopy.hexFieldLabel)
            TagColorWell(
                value: selector.wellValue,
                onChange: { selector.wellChanged($0) },
                onActive: { selector.wellActivity($0) },
                handle: wellHandle)
                // P-8: the well draws no text, but every bare `fixedSize`
                // states a line policy.
                .lineLimit(1)
                .fixedSize()
                .help(TagManagerCopy.wellHelp)
                .accessibilityLabel(TagManagerCopy.wellHelp)
        }
        .padding(.top, 2)
    }

    /// Where the well starts with no custom colour: the ink worn now.
    private var wellStart: UInt32 {
        stored.map { TagColorInk.value($0, dark: dark) } ?? TagColorInk.srgb(noneInk(dark))
    }

    /// One cell: the swatch, its selected ring, its name.
    private func cell(_ face: Face, name: String, selected: Bool) -> some View {
        VStack(spacing: 5) {
            swatch(face, size: 16)
                .overlay(
                    Circle()
                        .strokeBorder(selected ? Color.primary : .clear, lineWidth: 2)
                        .padding(-4))
                .padding(4)
            Text(name)
                .font(.caption)
                .fontWeight(selected ? .semibold : .regular)
                .foregroundStyle(selected ? .primary : .secondary)
                .lineLimit(1)
                .fixedSize()
        }
        .frame(minWidth: Self.cellWidth)
        .contentShape(Rectangle())
    }

    /// A swatch: a chosen colour's ink; the fallback ink inside a dashed ring;
    /// or the dashed ring alone.
    @ViewBuilder
    private func swatch(_ face: Face, size: CGFloat) -> some View {
        switch face {
        case .chosen(let choice):
            Circle()
                .fill(TagColorInk.color(choice, dark: dark))
                .frame(width: size, height: size)
        case .fallback:
            Circle()
                .fill(noneInk(dark))
                .padding(size * 0.2)
                .overlay(
                    Circle().strokeBorder(Color.secondary, style: StrokeStyle(lineWidth: 1, dash: [2, 2])))
                .frame(width: size, height: size)
        case .empty:
            Circle()
                .strokeBorder(Color.secondary, style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
                .frame(width: size, height: size)
        }
    }
}

#if DEBUG
/// **The mounted colour doors, for pins** (the `MintGatheringProbe`
/// pattern): each standing door's own swatch press and its open popover's
/// brain, by tag id.
@MainActor
enum TagColorDoorProbe {
    struct Door {
        /// The row swatch's act — what its button performs.
        let open: () -> Void
        /// The open popover's brain; nil while it is closed.
        let selector: () -> TagColorSelector?
    }

    static var doors: [String: Door] = [:]
}
#endif

// MARK: - The well and ⎋

/// **The popover's colour well** — AppKit's own `NSColorWell`, so the selector
/// hears when the system colour panel starts and stops editing it (the
/// popover holds open meanwhile) and the well lets go of the panel when the
/// popover closes (the panel stays open, inert for this tag — P-1151-B3-5).
/// Its colours cross through the token layer's one conversion (`TagColorInk`).
struct TagColorWell: NSViewRepresentable {
    /// The colour it shows (the draft, the custom colour, or where it starts).
    let value: UInt32
    /// The panel moved it (continuous — every step of a drag).
    let onChange: (UInt32) -> Void
    /// The panel started (true) or stopped (false) editing it.
    let onActive: (Bool) -> Void
    /// The host's handle on the well, so its own close can let the panel go.
    var handle: Handle?

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> Well {
        // `init(frame:)`, never `init(style:)`: that one is AppKit's class
        // factory, which builds a plain `NSColorWell` whatever class it is
        // called on — none of `Well`'s overrides would run, so the popover
        // would never hear the panel take the well.
        let well = Well(frame: .zero)
        well.colorWellStyle = .default
        well.supportsAlpha = false
        well.isContinuous = true
        well.color = NSColor(TagColorInk.literal(value))
        well.target = context.coordinator
        well.action = #selector(Coordinator.changed(_:))
        let coordinator = context.coordinator
        well.onActive = { [weak coordinator] active in coordinator?.parent.onActive(active) }
        handle?.well = well
        return well
    }

    func updateNSView(_ well: Well, context: Context) {
        context.coordinator.parent = self
        // Only a real difference is set: the panel's own change already
        // stands in the well, and setting it back would be a second change.
        if TagColorInk.srgb(Color(nsColor: well.color)) != value & 0xFFFFFF {
            well.color = NSColor(TagColorInk.literal(value))
        }
    }

    /// The popover closed: the panel stops editing this well, silently.
    static func dismantleNSView(_ well: Well, coordinator: Coordinator) {
        well.onActive = nil
        if well.isActive { well.deactivate() }
    }

    /// **The host's handle on its popover's well** — held weakly; the door
    /// keeps one and every close road asks it to let the panel go, silently
    /// (the selector is already closed, so the well's report is ignored).
    @MainActor
    final class Handle {
        weak var well: NSColorWell?

        func letGo() {
            guard let well, well.isActive else { return }
            well.deactivate()
        }
    }

    final class Coordinator: NSObject {
        var parent: TagColorWell

        init(_ parent: TagColorWell) {
            self.parent = parent
        }

        @objc func changed(_ sender: NSColorWell) {
            parent.onChange(TagColorInk.srgb(Color(nsColor: sender.color)))
        }
    }

    /// A well that says when the panel takes it and lets it go: AppKit
    /// activates it on her press and deactivates it when another well takes
    /// the panel; the panel CLOSING lets it go too (observed here, so the
    /// popover's hold can never outlive the panel).
    final class Well: NSColorWell {
        var onActive: ((Bool) -> Void)?
        private var panelClosing: NSObjectProtocol?

        override func activate(_ exclusive: Bool) {
            super.activate(exclusive)
            if panelClosing == nil {
                panelClosing = NotificationCenter.default.addObserver(
                    forName: NSWindow.willCloseNotification, object: NSColorPanel.shared, queue: .main
                ) { [weak self] _ in
                    MainActor.assumeIsolated {
                        guard let self, self.isActive else { return }
                        self.deactivate()
                    }
                }
            }
            onActive?(true)
        }

        override func deactivate() {
            super.deactivate()
            if let panelClosing { NotificationCenter.default.removeObserver(panelClosing) }
            panelClosing = nil
            onActive?(false)
        }
    }
}

/// **⎋ in the open colour popover, heard before the popover's own close** —
/// a key-down monitor that acts only on ⎋ the popover will be delivered and
/// takes it there, so the face can tell ⎋ (abandon the draft) from a click
/// away (keep it) and closes the popover itself, held or not. Whose key it
/// is, is `CommentPanelKeys.delivers`: a popover's window is a child of the
/// window it hangs from, which stays key, so the keyboard addresses her ⎋ to
/// that parent, never to the popover's own window.
struct EscapeKeyReader: NSViewRepresentable {
    let onEscape: () -> Void

    /// ⎋ with no command, option or control held. Pure; pinned.
    nonisolated static func isEscape(keyCode: UInt16, modifiers: NSEvent.ModifierFlags) -> Bool {
        keyCode == 53 && modifiers.intersection([.command, .option, .control]).isEmpty
    }

    func makeNSView(context: Context) -> ReaderView {
        ReaderView(onEscape: onEscape)
    }

    func updateNSView(_ view: ReaderView, context: Context) {
        view.onEscape = onEscape
    }

    static func dismantleNSView(_ view: ReaderView, coordinator: ()) {
        view.stop()
    }

    final class ReaderView: NSView {
        var onEscape: () -> Void
        private var monitor: Any?
        private var hostClosing: NSObjectProtocol?

        init(onEscape: @escaping () -> Void) {
            self.onEscape = onEscape
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("not used") }

        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if window == nil { stop() } else { start() }
        }

        private func start() {
            guard monitor == nil else { return }
            // A dismissed popover's content is never torn down, so its
            // closing ends the listening (`LibraryWhenKeyMonitor`'s road).
            hostClosing = NotificationCenter.default.addObserver(
                forName: NSPopover.willCloseNotification, object: nil, queue: .main
            ) { [weak self] note in
                // Read before the hop: the notification is not Sendable.
                let closing = note.object as? NSPopover
                MainActor.assumeIsolated {
                    guard let self, let window = self.window,
                          CommentPanelHostWatcher.isHost(closing, ofPanelIn: window)
                    else { return }
                    self.stop()
                }
            }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self, let window = self.window,
                      EscapeKeyReader.isEscape(keyCode: event.keyCode, modifiers: event.modifierFlags),
                      CommentPanelKeys.delivers(
                          toPanelIn: window, keyWindow: NSApp.keyWindow, eventWindow: event.window)
                else { return event }
                self.onEscape()
                return nil
            }
        }

        func stop() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
            if let hostClosing { NotificationCenter.default.removeObserver(hostClosing) }
            hostClosing = nil
        }
    }
}
