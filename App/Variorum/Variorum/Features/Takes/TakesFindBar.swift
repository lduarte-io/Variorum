//
//  TakesFindBar.swift
//  Variorum
//
//  18l-c UNIT U7 — the Takes board's FIND BAR (the design brief's decision 1:
//  *"⌘F in Takes opens a find bar in the shipped bar's visual grammar (field ·
//  "N of M" count · next/prev with ⏎/⇧⏎ and ⌘G/⇧⌘G · Esc closes, focus
//  returns to the board, her place kept). No replace field."*). The Write
//  bar is AppKit's `NSTextFinder`, which a board of panes has no text view to
//  host — so this is the board's own bar, in the app's chrome vocabulary
//  (`Theme/VoiceControls.swift`), reading every word from the registry or
//  `TakesFindCopy`. Rendering and gestures only: every rule is the
//  controller's (`TakesFindController`).
//

import AppKit
import SwiftUI

struct TakesFindBar: View {
    let find: TakesFindController
    let tokens: VoiceTokens
    @State private var text = ""
    @FocusState private var fieldFocused: Bool

    var body: some View {
        HStack(spacing: 8) {
            Text(tokens.chromeLabel("find"))
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
            TextField(TakesFindCopy.fieldPrompt, text: $text)
                .textFieldStyle(.plain)
                .font(tokens.small)
                .focused($fieldFocused)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(tokens.line, lineWidth: 1))
                .frame(maxWidth: 300)
                // TK(macOS 27.0.1; pin: TakesFindBoardTests.aKeptShiftReturnStepsBack — pins the consequence; the fact is the probe notes/plans/vx-1170/probes/currentevent-probe.swift.txt)
                // ⏎ steps forward, ⇧⏎ back — the Write bar's keys. The field
                // KEEPS the keyboard, so ⏎ keeps stepping (decision 1).
                // The ⇧ is read off the EVENT that fired this submit — for a
                // kept key the hold is sending again, that event
                // (`replaying`); otherwise the Return keyDown,
                // `NSApp.currentEvent`. A key sent again through
                // `NSApp.sendEvent` (or a window's `sendEvent`) is never made
                // the current event, which stays the last one taken from the
                // queue, so the hold's event is read first. The event's flags
                // carry what was pressed WITH the key, so a quick ⇧-tap, a key
                // repeat or a macro cannot lose the release race. The class
                // property reads the LIVE session state and loses it: under
                // a transient synthetic ⇧⏎ it read no shift and the step
                // went FORWARD (the U7 ladder round 1's sanity item; runs
                // 090640 red · 093149 green; revert-verified 094111). Live
                // state stays the fallback for a submit no event fired.
                // The field's words become the query FIRST: keys reaching the
                // field in one burst — kept after ⌘F and sent to it together
                // (`TakesFindKeyHold`), or a queue of real keys — reach ⏎ or
                // Esc before any update of this bar has run its `onChange`.
                .onSubmit {
                    find.setQuery(text)
                    let flags = find.keyHold.replaying?.modifierFlags
                        ?? NSApp.currentEvent?.modifierFlags ?? NSEvent.modifierFlags
                    if flags.contains(.shift) { find.previous() } else { find.next() }
                }
                // Esc closes; the keyboard goes back to the live take.
                .onExitCommand {
                    find.setQuery(text)
                    find.close()
                }
                .help(TakesFindCopy.fieldPrompt)
            Text(tokens.chromeLabel(find.countFace))
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .monospacedDigit()
                .lineLimit(1)
            Button("◀") { find.previous() }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                .disabled(find.matches.isEmpty)
                .help(Self.previousHelp)
            Button("▶") { find.next() }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                .disabled(find.matches.isEmpty)
                .help(Self.nextHelp)
            // Decision 3 — her ruling's toggle, default ON (the chip grammar
            // the wash chip speaks: its state in its own words).
            VoicedChip(
                tokens: tokens, text: Self.scopeChipText(on: find.chosenOnly),
                on: find.chosenOnly
            ) { find.toggleScope() }
                .help(Self.scopeHelp)
            Spacer(minLength: 0)
            Button(tokens.chromeLabel("done")) { find.close() }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                .help("Close the find bar (Esc) — back to the take you're in")
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 4)
        .background(tokens.wash)
        .onAppear {
            text = find.query
            fieldFocused = true
        }
        .task { await askAgainIfTheRequestDidNotLand() }
        // Only while the bar is up: a closing bar's last update must not put
        // its field's words back over a query set after it closed (keys kept
        // behind Esc land there).
        .onChange(of: text) { _, new in if find.isPresented { find.setQuery(new) } }
        // The query can change off the field — keys kept after ⌘F landing
        // there (`TakesFindKeyHold`) — and the field shows it.
        .onChange(of: find.query) { _, new in if text != new { text = new } }
        .onChange(of: fieldFocused, initial: true) { _, focused in find.fieldFocusChanged(focused) }
        // ⌘F while the bar is open takes the field again.
        .onChange(of: find.fieldFocusRequests) { _, _ in fieldFocused = true }
        .recordTakesFindBar(
            count: find.countFace, chosenOnly: find.chosenOnly,
            chip: Self.scopeChipText(on: find.chosenOnly),
            currentOffScope: find.currentMatch.map { !$0.onShownTake } ?? false)
    }

    // MARK: - The field's one more ask

    /// How often the bar looks whether its field took the keyboard: it looks
    /// twice and asks again at the second look, after the first request has
    /// been carried out.
    static let lookInterval: Duration = .milliseconds(40)
    static let looks = 2
    /// The whole check's length — a pin staging her click waits past it.
    static var askAgainBound: Duration { lookInterval * looks }

    /// **The bar's focus request can be carried out against the wrong view.**
    /// When the update that inserts the bar also re-lays the article's lazy
    /// column, SwiftUI's focus bridge can hand the request to a READ pane (it
    /// takes the first view in its platform subtree that accepts first
    /// responder), or carry it out against nothing at all — and the field
    /// never holds the keyboard.
    /// So the bar looks at its field twice after appearing and, if at the
    /// second look the field does not hold the keyboard, asks ONCE more. A click
    /// of hers since the bar appeared is her moving the keyboard on purpose
    /// and cancels the ask; a key does not — a character typed while a read
    /// pane held the keyboard went nowhere, and she pressed ⌘F to type here
    /// (A-1170-17).
    private func askAgainIfTheRequestDidNotLand() async {
        let clicks = PointerDownsSince()
        defer { clicks.stop() }
        for look in 1...Self.looks {
            try? await Task.sleep(for: Self.lookInterval)
            if Task.isCancelled || fieldFocused || clicks.arrived { return }
            if look == Self.looks {
                fieldFocused = true
                return
            }
        }
    }

    // MARK: - The bar's words (registry-sourced where the registry speaks)

    static var nextHelp: String {
        CapabilityRegistry.capability(.findNext).menuTitle() + " — or ⏎ in the field"
    }

    static var previousHelp: String {
        CapabilityRegistry.capability(.findPrevious).menuTitle() + " — or ⇧⏎ in the field"
    }

    static func scopeChipText(on: Bool) -> String {
        TakesFindCopy.scopeChip + (on ? ": on" : ": off")
    }

    static let scopeHelp = "On: each block's chosen take only. Off: every take on the "
        + "board — a block whose other takes match says so, and stepping to one opens its fan."
}

/// Whether a mouse-down has reached the app since this was made — the bar's
/// one-more-ask gate. A local monitor sees every mouse-down the app
/// dispatches; it lives only for the bar's bounded check. Any window's click
/// counts, so the gate errs toward leaving the keyboard where she put it.
@MainActor
private final class PointerDownsSince {
    private(set) var arrived = false
    private var monitor: Any?

    init() {
        monitor = NSEvent.addLocalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        ) { [weak self] event in
            MainActor.assumeIsolated { self?.arrived = true }
            return event
        }
    }

    func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
    }
}

// MARK: - The off-scope marker (R-18l-10's first half)

/// With "only chosen takes" OFF, a block whose OTHER takes hold matches says
/// so — in the margin beside its fan badge (the badge vocabulary, VoiceTokens
/// only), never over the prose (her R-Q2: nothing is drawn over a take's
/// pane). Nothing expands until she steps there.
struct TakesFindOffScopeMarker: View {
    let blockID: String
    let count: Int
    let tokens: VoiceTokens

    var body: some View {
        Text(tokens.chromeLabel(TakesFindCopy.offScopeMarker(count)))
            .font(tokens.small)
            .foregroundStyle(tokens.muted)
            // P-8: a chrome `fixedSize` text always carries a `lineLimit`.
            .lineLimit(1)
            .fixedSize()
            .help("Matches on takes this block isn't showing — step to one (⌘G) to open its fan")
            .recordTakesFindMarker(blockID: blockID, words: TakesFindCopy.offScopeMarker(count))
    }
}

// MARK: - DEBUG oracles (what the bar and the markers actually rendered)

#if DEBUG
/// A hosted board builds no accessibility tree in the test host (measured at
/// 17p batch a), and SwiftUI `Text` is drawn rather than mounted — so the bar
/// and the markers DECLARE what they render, and the face pins read the
/// declaration (the `TakesCellChrome` pattern). Not DEBUG-scoped per session:
/// the find is one board at a time in every pin that reads it, and each pin
/// resets first.
///
/// Every record names the bar or marker that drew it, and a teardown takes
/// only its own (`Core/Views/DebugOracleOwnership.swift`): the bar slot is
/// process-wide and the markers are keyed by block ids every `.incrementing`
/// world mints again, so a closed board's late `onDisappear` — another
/// window's, or an earlier test's — would otherwise erase a live board's
/// record.
@MainActor
enum TakesFindFaces {
    struct Bar: Equatable {
        var count: String
        var chosenOnly: Bool
        var chip: String
        /// The current match sits on a take its block is not showing.
        var currentOffScope = false
    }

    private static var barSlot = OwnedSlot<Bar>()
    private static var markerStore = OwnedRegistrations<String, String>()
    private static var markerFrameStore = OwnedRegistrations<String, CGRect>()

    static var bar: Bar? { barSlot.value }
    static var markers: [String: String] { markerStore.current }
    /// Where each marker is drawn, in window space (SwiftUI's `.global`) — the
    /// pin that holds it OUT of the prose (her R-Q2) reads the x.
    static var markerFrames: [String: CGRect] { markerFrameStore.current }

    static func recordBar(_ bar: Bar, owner: UUID) { barSlot.publish(bar, owner: owner) }

    static func releaseBar(owner: UUID) { barSlot.release(owner: owner) }

    static func recordMarker(_ words: String, blockID: String, owner: UUID) {
        markerStore.publish(words, for: blockID, owner: owner)
    }

    static func recordMarkerFrame(_ frame: CGRect, blockID: String, owner: UUID) {
        markerFrameStore.publish(frame, for: blockID, owner: owner)
    }

    static func withdrawMarker(_ blockID: String, owner: UUID) {
        markerStore.withdraw(blockID, owner: owner)
        markerFrameStore.withdraw(blockID, owner: owner)
    }

    /// A PIN's door, unconditional (a pin owns nothing).
    static func reset() {
        barSlot.forget()
        markerStore.forgetAll()
        markerFrameStore.forgetAll()
    }
}

/// The bar's record, as a modifier so its owner token is minted once per
/// view identity.
private struct TakesFindBarRecorder: ViewModifier {
    let face: TakesFindFacesKey
    @State private var owner = UUID()

    func body(content: Content) -> some View {
        content
            .onChange(of: face, initial: true) { _, face in
                TakesFindFaces.recordBar(
                    .init(
                        count: face.count, chosenOnly: face.chosenOnly, chip: face.chip,
                        currentOffScope: face.currentOffScope),
                    owner: owner)
            }
            .onDisappear { TakesFindFaces.releaseBar(owner: owner) }
    }
}

/// A marker's record, the same shape.
private struct TakesFindMarkerRecorder: ViewModifier {
    let blockID: String
    let words: String
    @State private var owner = UUID()

    func body(content: Content) -> some View {
        content
            .onChange(of: words, initial: true) { _, words in
                TakesFindFaces.recordMarker(words, blockID: blockID, owner: owner)
            }
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                TakesFindFaces.recordMarkerFrame(frame, blockID: blockID, owner: owner)
            }
            .onDisappear { TakesFindFaces.withdrawMarker(blockID, owner: owner) }
    }
}
#endif

extension View {
    @ViewBuilder
    func recordTakesFindBar(
        count: String, chosenOnly: Bool, chip: String, currentOffScope: Bool
    ) -> some View {
        #if DEBUG
        self.modifier(TakesFindBarRecorder(face: TakesFindFacesKey(
            count: count, chosenOnly: chosenOnly, chip: chip, currentOffScope: currentOffScope)))
        #else
        self
        #endif
    }

    @ViewBuilder
    func recordTakesFindMarker(blockID: String, words: String) -> some View {
        #if DEBUG
        self.modifier(TakesFindMarkerRecorder(blockID: blockID, words: words))
        #else
        self
        #endif
    }
}

/// The bar oracle's change key (Equatable, so the record moves only when a
/// rendered word does).
private struct TakesFindFacesKey: Equatable {
    let count: String
    let chosenOnly: Bool
    let chip: String
    let currentOffScope: Bool
}
