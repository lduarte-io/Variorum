//
//  TakesFindKeyHold.swift
//  Variorum
//
//  **The keys typed after ⌘F reach the find field.** Between ⌘F and the
//  moment the bar's field holds the keyboard there is a gap: when ⌘F waited
//  in the queue behind a long render, the letters queued behind it are
//  dispatched before the bar exists — into the take that holds the keyboard;
//  when ⌘F is handled at once, the bar's focus request can land a turn or two
//  later, or on a read pane, and the letters typed meanwhile are lost.
//
//  THE HOLD: armed inside ⌘F's own handling (`TakesFindController.open()`), a
//  local monitor — the `PageTurnKeyMonitor` door shape, alive only while the
//  hold is — keeps every key-down the field would type or act on, and ⌘V, as
//  the raw event, in order; every other ⌘ and ⌃ chord passes untouched. When
//  the field holds the keyboard the kept events are sent again through the
//  app's ordinary road (`NSApp.sendEvent`: the other monitors, key
//  equivalents, then the field's `keyDown` and its own input context), so a
//  dead key or an input method composes in the field, ⌘V pastes there, and
//  ⏎, ⇧⏎ and Esc act as the field's keys on the words typed before them
//  (the bar makes its field's words the query before it acts). They go one
//  at a time; a key that leaves the field without the keyboard (Esc closing
//  the bar) is the last one sent. Where the hold ends without the field —
//  her click, the bound, the bar closing, the board or its window leaving,
//  the window or the app losing the keyboard — and for the keys after that
//  last one, the kept keys land in the find's query: nothing typed after ⌘F
//  is dropped or reaches a take (`notes/plans/vx-1170/fw3-fix.md`).
//

import AppKit
import Carbon
import SwiftUI

/// The hold's pure rules.
nonisolated enum TakesFindKeyHoldRule {
    /// What the hold does with one event while it holds.
    enum Verdict: Equatable, Sendable {
        case keep
        case passThrough
        case endByPointer
    }

    /// What one kept key does to the find's query where it lands without the
    /// field.
    enum Typed: Equatable, Sendable {
        case text(String)
        case deleteBackward
        case deleteForward
        case other
    }

    /// One kept key, as the event carried it.
    struct KeyStroke: Equatable, Sendable {
        var characters: String
        var keyCode: UInt16
        var modifiers: NSEvent.ModifierFlags
        var pasted: String? = nil
        /// Whether the hold kept this key as ⌘V.
        var isPaste = false
    }

    static let deleteBackwardKeyCode: UInt16 = 51
    static let deleteForwardKeyCode: UInt16 = 117

    /// A key-down in the hold's window is kept unless it carries ⌘ or ⌃ —
    /// letters, ⇧ and ⌥ (dead keys), ⌫, ⏎, Esc, arrows are the field's keys.
    /// Of the chords only ⌘V is kept (`key` is the event's characters
    /// ignoring modifiers): in the gap its meaning is pasting the search
    /// term, and passed through it would paste into the take that holds the
    /// keyboard (A-1170-32). Every other chord is the menu's or the system's
    /// and passes (⌘S, ⌘Z, another ⌘F). A mouse-down in any window is her
    /// click: it ends the hold and passes. Everything else passes untouched.
    static func verdict(
        type: NSEvent.EventType, modifiers: NSEvent.ModifierFlags, inHoldWindow: Bool,
        key: String? = nil
    ) -> Verdict {
        switch type {
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            return .endByPointer
        case .keyDown:
            guard inHoldWindow else { return .passThrough }
            if modifiers.intersection([.command, .control]).isEmpty { return .keep }
            return isPaste(modifiers: modifiers, key: key) ? .keep : .passThrough
        default:
            return .passThrough
        }
    }

    /// ⌘V exactly — ⇧⌘V and ⌥⌘V are other commands.
    static func isPaste(modifiers: NSEvent.ModifierFlags, key: String?) -> Bool {
        modifiers.intersection([.command, .control, .option, .shift]) == .command
            && key?.lowercased() == "v"
    }

    /// One key's effect on the query: its produced characters when they are
    /// text (no control character, none of AppKit's function-key characters),
    /// ⌫ and ⌦ by their key codes, anything else nothing.
    static func typed(characters: String, keyCode: UInt16) -> Typed {
        if keyCode == deleteBackwardKeyCode { return .deleteBackward }
        if keyCode == deleteForwardKeyCode { return .deleteForward }
        let isText = !characters.isEmpty && characters.unicodeScalars.allSatisfy { scalar in
            scalar.properties.generalCategory != .control && !(0xF700...0xF8FF).contains(scalar.value)
        }
        return isText ? .text(characters) : .other
    }

    /// The kept keys' effects in order. A dead key's event carries no
    /// characters, so off the field a dead key is composed with the key after
    /// it by the keyboard layout's own table (`layout`, a `uchr`) — ⌥e then e
    /// is "é", an accent with nothing after it lands as itself, ⌫ takes back
    /// an accent still waiting. An input method's own composition is not the
    /// layout's: its keys land as the characters they carried. With no table,
    /// every key lands as its own characters. A kept ⌘V types the words the
    /// pasteboard held when it was kept, exactly as they are (nothing when it
    /// held none), after any accent still waiting.
    static func typed(_ strokes: [KeyStroke], layout: Data?) -> [Typed] {
        var out: [Typed] = []
        var deadState: UInt32 = 0
        var waitingDeadKey: KeyStroke?
        func landTheWaitingAccent() {
            defer {
                deadState = 0
                waitingDeadKey = nil
            }
            guard let layout, let waiting = waitingDeadKey else { return }
            var none: UInt32 = 0
            if let accent = translate(waiting, layout: layout, deadState: &none, deadKeys: false),
               !accent.isEmpty {
                out.append(typed(characters: accent, keyCode: waiting.keyCode))
            }
        }
        for stroke in strokes {
            if stroke.isPaste {
                landTheWaitingAccent()
                if let pasted = stroke.pasted, !pasted.isEmpty { out.append(.text(pasted)) }
                continue
            }
            if let layout, waitingDeadKey != nil || stroke.characters.isEmpty {
                if stroke.keyCode == deleteBackwardKeyCode, waitingDeadKey != nil {
                    deadState = 0
                    waitingDeadKey = nil
                    continue
                }
                let accentWaiting = waitingDeadKey != nil
                if let produced = translate(stroke, layout: layout, deadState: &deadState, deadKeys: true) {
                    // TK(macOS 27.0.1; pin: TakesFindKeyHoldTests.aDeadKeyComposesWithTheKeyAfterItOffTheField)
                    // `UCKeyTranslate` leaves the dead-key state non-zero after it
                    // completes a composition (65536 on the U.S. layout), so an
                    // accent is waiting only while the last translation produced
                    // nothing; one that produced characters clears it. A key that
                    // does not compose with the waiting accent produces the accent
                    // followed by its own output (⌥e then ⏎ is "´\r"), and another
                    // dead key produces the first accent alone and waits in its
                    // turn (⌥e then ⌥u is "´", ⌥u waiting) — the probe
                    // `notes/plans/vx-1170/probes/r3f-deadkeys-probe.swift.txt`.
                    if produced.isEmpty {
                        waitingDeadKey = stroke
                        continue
                    }
                    deadState = 0
                    waitingDeadKey = nil
                    guard accentWaiting else {
                        out.append(typed(characters: produced, keyCode: stroke.keyCode))
                        continue
                    }
                    if stroke.characters.isEmpty {
                        // Another dead key: what it produced is the accent it
                        // ended; translated from rest, it may wait in its turn.
                        out.append(typed(characters: produced, keyCode: stroke.keyCode))
                        var fresh: UInt32 = 0
                        if let own = translate(stroke, layout: layout, deadState: &fresh, deadKeys: true) {
                            if own.isEmpty {
                                deadState = fresh
                                waitingDeadKey = stroke
                            } else {
                                out.append(typed(characters: own, keyCode: stroke.keyCode))
                            }
                        }
                        continue
                    }
                    var rest: UInt32 = 0
                    let own = translate(stroke, layout: layout, deadState: &rest, deadKeys: true) ?? ""
                    if !own.isEmpty, produced.count > own.count, produced.hasSuffix(own) {
                        // The accent, then the key as it acts alone.
                        out.append(.text(String(produced.dropLast(own.count))))
                        out.append(typed(characters: stroke.characters, keyCode: stroke.keyCode))
                    } else {
                        out.append(typed(characters: produced, keyCode: stroke.keyCode))
                    }
                    continue
                }
            }
            out.append(typed(characters: stroke.characters, keyCode: stroke.keyCode))
        }
        landTheWaitingAccent()
        return out
    }

    private static func translate(
        _ stroke: KeyStroke, layout: Data, deadState: inout UInt32, deadKeys: Bool
    ) -> String? {
        var carbon = 0
        if stroke.modifiers.contains(.shift) { carbon |= shiftKey }
        if stroke.modifiers.contains(.option) { carbon |= optionKey }
        if stroke.modifiers.contains(.capsLock) { carbon |= alphaLock }
        let modifierState = UInt32((carbon >> 8) & 0xFF)
        return layout.withUnsafeBytes { raw -> String? in
            guard let table = raw.baseAddress?.assumingMemoryBound(to: UCKeyboardLayout.self) else { return nil }
            let capacity = 8
            var length = 0
            var characters = [UniChar](repeating: 0, count: capacity)
            let status = UCKeyTranslate(
                table, stroke.keyCode, UInt16(kUCKeyActionDown), modifierState, UInt32(LMGetKbdType()),
                deadKeys ? 0 : OptionBits(kUCKeyTranslateNoDeadKeysMask), &deadState,
                capacity, &length, &characters)
            guard status == noErr else { return nil }
            return String(utf16CodeUnits: characters, count: length)
        }
    }

    /// The query the kept keys make where they land without the field: typed
    /// as the field types them the moment it takes the keyboard — its words
    /// all selected, so the first character (or ⌫, or ⌦) replaces them. A key
    /// that is not text (⏎, Esc, Tab, an arrow) does nothing there: it would
    /// act on a field that does not hold the keyboard.
    static func query(_ query: String, typing keys: [Typed]) -> String {
        var text = query
        var selected = !query.isEmpty
        for key in keys {
            switch key {
            case .text(let typed):
                text = selected ? typed : text + typed
                selected = false
            case .deleteBackward:
                if selected { text = "" } else if !text.isEmpty { text.removeLast() }
                selected = false
            case .deleteForward:
                if selected { text = "" }
                selected = false
            case .other:
                continue
            }
        }
        return text
    }

    /// The selected keyboard layout's key table, or nil (an input source with
    /// none).
    static func currentLayoutData() -> Data? {
        guard let source = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
              let raw = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData)
        else { return nil }
        return Unmanaged<CFData>.fromOpaque(raw).takeUnretainedValue() as Data
    }
}

/// The hold's door: one local monitor and the window's and the app's
/// notifications, installed when ⌘F arms the hold and removed the moment it
/// ends — nothing listens while find is not opening.
@MainActor
final class TakesFindKeyHold {
    /// How long the hold waits for the field: the bar's whole check
    /// (`askAgainBound`) ten times over, 800 ms — about twice the slowest
    /// measured road from ⌘F to the field (the first update behind a render,
    /// the bar's check, the update that carries out its one more ask). A
    /// bound that runs out while the bar's request for its field has not yet
    /// been carried out is followed by ONE more of the same length
    /// (`boundRanOut`).
    static var bound: Duration { TakesFindBar.askAgainBound * 10 }

    #if DEBUG
    /// How many holds are listening right now (a pin reads it).
    static var monitorsInstalled = 0
    #endif

    /// The board's window, written by the board (`WindowReader`): the hold
    /// keeps only its keys and watches only it.
    weak var window: NSWindow?
    var center: NotificationCenter = .default
    /// Whether the find field holds the keyboard — the bar's focus report.
    var fieldHoldsKeyboard: () -> Bool = { false }
    /// Where kept keys land when the hold ends without the field.
    var landInQuery: ([TakesFindKeyHoldRule.Typed]) -> Void = { _ in }
    /// The key table a dead key is composed with off the field.
    var layout: () -> Data? = { TakesFindKeyHoldRule.currentLayoutData() }
    /// The pasteboard's words, read when a ⌘V is kept — what it lands off the
    /// field.
    var pasteboardText: () -> String? = { NSPasteboard.general.string(forType: .string) }
    /// Whether the find bar is up — the bound's re-check reads it.
    var barIsPresented: () -> Bool = { false }

    /// Seams a pin reads: keys kept, handed to the field, landed in the query.
    private(set) var keysKept = 0
    private(set) var keysHandedToTheField = 0
    private(set) var keysLandedInTheQuery = 0
    /// How often the bound ran out while the hold held.
    private(set) var boundsRanOut = 0
    /// The kept event being sent to the field right now, nil otherwise — a
    /// key sent again is never `NSApp.currentEvent`, so the field's ⏎ reads
    /// its ⇧ here (`TakesFindBar`'s submit).
    private(set) var replaying: NSEvent?

    private var monitor: Any?
    private var watchers: [NSObjectProtocol] = []
    /// A kept key: the raw event, whether the hold kept it as ⌘V (decided once,
    /// by the verdict), and the pasteboard's words read when it did.
    private typealias Kept = (event: NSEvent, isPaste: Bool, pasted: String?)
    private var kept: [Kept] = []
    private var expiry: Task<Void, Never>?
    private var handOverQueued = false
    /// Who held the window's keyboard when the hold armed: while it still
    /// does, the bar's request for its field has not been carried out.
    private weak var responderAtArm: NSResponder?
    private var heldOnPastTheBound = false

    var isHolding: Bool { monitor != nil }

    /// A hold freed while it holds ends on its way out, so no monitor
    /// outlives it.
    isolated deinit {
        end()
    }

    /// ⌘F: start holding (armed again while holding, the bound starts over) —
    /// on the board's own window only: a board in no window has no keys to
    /// hold, and a hold on another window would never hear its board go.
    func arm() {
        guard let window else { return }
        if !isHolding {
            monitor = NSEvent.addLocalMonitorForEvents(
                matching: [.keyDown, .leftMouseDown, .rightMouseDown, .otherMouseDown]
            ) { [weak self] event in
                guard let self else { return event }
                return self.consumes(event) ? nil : event
            }
            #if DEBUG
            Self.monitorsInstalled += 1
            #endif
            watch(window)
            responderAtArm = window.firstResponder
            heldOnPastTheBound = false
        }
        startTheBound()
    }

    private func startTheBound() {
        expiry?.cancel()
        expiry = Task { @MainActor [weak self] in
            try? await Task.sleep(for: Self.bound)
            guard !Task.isCancelled else { return }
            self?.boundRanOut()
        }
    }

    /// The field took the keyboard: the kept keys go to it on the next turn,
    /// outside the update that reported the focus. Until then the hold keeps
    /// holding, so a key typed meanwhile joins the end of the line.
    func fieldTookTheKeyboard() {
        guard isHolding, !handOverQueued else { return }
        handOverQueued = true
        Task { @MainActor [weak self] in
            self?.handOverQueued = false
            self?.handToTheField()
        }
    }

    /// Ends the hold where the field does not hold the keyboard: the kept keys
    /// land in the find's query.
    func end() {
        land(stop())
    }

    /// Kept keys the field never received land in the query, typed as the
    /// field would have typed them.
    private func land(_ events: [Kept]) {
        guard !events.isEmpty else { return }
        keysLandedInTheQuery += events.count
        let strokes = events.map {
            TakesFindKeyHoldRule.KeyStroke(
                characters: $0.event.characters ?? "", keyCode: $0.event.keyCode,
                modifiers: $0.event.modifierFlags, pasted: $0.pasted, isPaste: $0.isPaste)
        }
        landInQuery(TakesFindKeyHoldRule.typed(strokes, layout: layout()))
    }

    private func consumes(_ event: NSEvent) -> Bool {
        let key = event.type == .keyDown ? event.charactersIgnoringModifiers : nil
        switch TakesFindKeyHoldRule.verdict(
            type: event.type, modifiers: event.modifierFlags, inHoldWindow: event.window === window,
            key: key
        ) {
        case .keep:
            let isPaste = TakesFindKeyHoldRule.isPaste(modifiers: event.modifierFlags, key: key)
            kept.append((event, isPaste, isPaste ? pasteboardText() : nil))
            keysKept += 1
            return true
        case .passThrough:
            return false
        case .endByPointer:
            end()
            return false
        }
    }

    /// TK(macOS 27.0.1; pin: TakesFindKeyHoldTests.whenTheFieldTakesTheKeyboardTheKeptKeysAreTypedThereInOrder)
    /// A local monitor runs inside `NSApp.sendEvent` — the most recently
    /// added first, and an event one consumes never reaches the others — so
    /// the hold, added at ⌘F, keeps a key before the app's longer-lived
    /// monitors see it, and a kept event sent again takes the whole ordinary
    /// road once. The hand-over starts only while the find field's editor
    /// really holds the window's keyboard; otherwise the hold keeps holding.
    /// The kept events go one at a time, and once one takes the keyboard away
    /// from the field it started with — Esc closing the bar, a Tab moving the
    /// window's one field editor on to another text field — the rest are
    /// never sent after it: they land in the query (P-1170-6).
    private func handToTheField() {
        guard isHolding, let field = fieldHoldingTheWindowsKeyboard() else { return }
        let events = stop()
        for (index, kept) in events.enumerated() {
            keysHandedToTheField += 1
            replaying = kept.event
            NSApp.sendEvent(kept.event)
            replaying = nil
            let rest = index + 1
            if rest < events.count, fieldHoldingTheWindowsKeyboard() !== field {
                land(Array(events[rest...]))
                return
            }
        }
    }

    /// The text field whose editor holds the window's keyboard while the bar
    /// reports its field focused (the field editor's delegate), or nil. The
    /// window has ONE field editor, shared by every text field in it, so the
    /// hand-over compares the field, never only that a field editor holds it.
    private func fieldHoldingTheWindowsKeyboard() -> AnyObject? {
        guard fieldHoldsKeyboard(), let editor = window?.firstResponder as? NSTextView,
              editor.isFieldEditor, let field = editor.delegate
        else { return nil }
        return field
    }

    /// The bound ran out. If the main thread stalled past it before the update
    /// that carries the bar's request for its field out — the bar up, no click (a
    /// click ends the hold), the request not yet carried out — landing the keys
    /// in the query now would put them in the field before it takes the keyboard,
    /// and the field selects its words as it takes it: her next key would replace
    /// them. So the hold holds on once more: the update that carries the request
    /// out lets the field's report hand the keys over as on every road, and the
    /// re-check comes one bound later — the same road's length again — landing
    /// them in the query if the field has still not taken the keyboard. A stall
    /// past that too lands them, and the field's late focus selects them
    /// (P-1170-6).
    private func boundRanOut() {
        guard isHolding else { return }
        boundsRanOut += 1
        if !heldOnPastTheBound, theFieldsRequestIsStillOutstanding() {
            heldOnPastTheBound = true
            startTheBound()
            return
        }
        handToTheField()
        end()
    }

    /// The bar is up, the field does not hold the keyboard, and the keyboard
    /// is still where it was at ⌘F — no update has carried the bar's request
    /// for its field out.
    private func theFieldsRequestIsStillOutstanding() -> Bool {
        guard barIsPresented(), !fieldHoldsKeyboard(), let window, let atArm = responderAtArm
        else { return false }
        return window.firstResponder === atArm
    }

    private func watch(_ window: NSWindow) {
        let ends: [(Notification.Name, AnyObject?)] = [
            (NSWindow.willCloseNotification, window),
            (NSWindow.didResignKeyNotification, window),
            (NSApplication.didResignActiveNotification, nil),
        ]
        watchers = ends.map { name, object in
            center.addObserver(forName: name, object: object, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.end() }
            }
        }
    }

    /// Removes the monitor and the watchers and gives back the kept events.
    private func stop() -> [Kept] {
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
            #if DEBUG
            Self.monitorsInstalled -= 1
            #endif
        }
        for watcher in watchers { center.removeObserver(watcher) }
        watchers = []
        expiry?.cancel()
        expiry = nil
        let events = kept
        kept = []
        return events
    }

    /// The board's half: a view behind the whole board (its background, sized
    /// to the board and never a click target) that tells the hold its window,
    /// and ends the hold when the board leaves it.
    struct WindowReader: NSViewRepresentable {
        let hold: TakesFindKeyHold

        func makeNSView(context: Context) -> ReaderView {
            let view = ReaderView()
            view.hold = hold
            return view
        }

        func updateNSView(_ nsView: ReaderView, context: Context) {
            nsView.hold = hold
        }

        final class ReaderView: NSView {
            var hold: TakesFindKeyHold?

            /// Never a click target: it stands behind the whole board.
            override func hitTest(_ point: NSPoint) -> NSView? { nil }

            override func viewDidMoveToWindow() {
                super.viewDidMoveToWindow()
                guard let hold else { return }
                if let window {
                    hold.window = window
                    return
                }
                // The board left its window — inside the view update that
                // unmounts it, where landing the kept keys would write the
                // find's query. They land on the next main-queue turn
                // instead, unless the board is back in a window by then
                // (SwiftUI can move a view out and back within one pass).
                Task { @MainActor [weak self, weak hold] in
                    guard let hold, self?.window == nil else { return }
                    hold.end()
                    hold.window = nil
                }
            }
        }
    }
}
