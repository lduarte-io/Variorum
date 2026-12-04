//
//  TagColorSelector.swift
//  Variorum (Mac)
//
//  The brain behind one open colour popover in Settings ▸ Tags (VX-1150,
//  R-1151-4): the twelve defaults, none, a hex field and the system colour
//  panel's well. It holds the DRAFT — what the hex field and the well say —
//  and decides when a pick SETTLES, so the store is written once per settled
//  pick and never by the panel's continuous changes (S1: tiny writes, not a
//  stream of them). Its own file so the face stays chrome (P-9).
//
//  A pick settles on: a swatch press (a default, none, or custom with a
//  colour drafted), ⏎ in the hex field, or the popover closing with a
//  drafted colour that differs from the tag's — a click away. ⎋ closes it and
//  abandons the draft (PROVISIONAL P-1151-R1-2). Nothing settles after the
//  popover closed: the system colour panel is a floating window that can
//  outlive it, and a change arriving from it then is ignored.
//
//  While the panel edits the well, the popover is HELD open (`holdsOpen`): a
//  popover closes on a click outside it, and the panel is outside it — without
//  the hold, her first click in the panel closed the popover and every
//  adjustment after it was lost.
//

import Foundation
import Observation
import VariorumCore

@MainActor
@Observable
final class TagColorSelector {
    /// The tag's colour as stored, as this popover last knew it.
    private(set) var stored: TagColorChoice?
    /// The hex field's text — her literal value, as typed or as the well set it.
    private(set) var hexText: String
    /// A custom colour drafted in the field or the well and not yet settled.
    private(set) var draft: TagColorChoice?
    /// The popover's one line: a malformed hex's refusal, or the custom
    /// swatch's ask when nothing is drafted.
    private(set) var line: String?
    /// False once the popover settled or closed — nothing writes after.
    private(set) var isOpen = true
    /// True while the system colour panel edits this popover's well — from
    /// her press on the well until the well lets go (the panel closed,
    /// another well took it, the popover closed).
    private(set) var wellActive = false

    /// The face holds the popover open — no close on a click outside it —
    /// while the panel edits the well.
    var holdsOpen: Bool { isOpen && wellActive }

    /// What the well shows before anything is drafted (the host's choice —
    /// the colour the tag wears now).
    @ObservationIgnored private let wellStart: UInt32
    @ObservationIgnored private let write: (TagColorChoice?) -> Void

    /// `write` is the host's ONE road to the store (the pane's
    /// `TagsViewModel.setTagColor`).
    init(
        stored: TagColorChoice?, wellStart: UInt32 = 0,
        write: @escaping (TagColorChoice?) -> Void
    ) {
        self.stored = stored
        self.hexText = stored?.hex.map { "#" + $0 } ?? ""
        self.wellStart = wellStart & 0xFFFFFF
        self.write = write
    }

    /// What reads as selected: the live draft while there is one, else the
    /// tag's own colour (nil = none).
    var selected: TagColorChoice? { draft ?? stored }

    /// Whether the custom swatch reads as selected.
    var customSelected: Bool {
        if case .custom = selected { return true }
        return false
    }

    /// The colour the custom swatch and the well show: the draft, else the
    /// tag's custom colour; nil when neither exists.
    var customValue: UInt32? {
        if case .custom(let value) = draft { return value }
        if case .custom(let value) = stored { return value }
        return nil
    }

    /// The colour the well shows: the custom colour, else where it started.
    var wellValue: UInt32 { customValue ?? wellStart }

    // MARK: - Drafting (never a write)

    /// She typed in the hex field: a colour drafts at once (the live
    /// preview); anything else leaves no draft. The line clears — it named
    /// text that is no longer there.
    func hexEdited(_ text: String) {
        guard isOpen else { return }
        hexText = text
        line = nil
        draft = TagColorChoice(hex: text)
    }

    /// The system colour panel moved: the draft and the field follow; the
    /// store does not. The panel handing back exactly what the well already
    /// shows, before anything was drafted, is an echo, not a pick — so opening
    /// the panel never turns a default into a custom colour. After the
    /// popover closed, nothing happens at all.
    func wellChanged(_ value: UInt32) {
        guard isOpen else { return }
        if draft == nil, value & 0xFFFFFF == wellValue { return }
        let choice = TagColorChoice.custom(value & 0xFFFFFF)
        draft = choice
        hexText = "#" + (choice.hex ?? "")
        line = nil
    }

    /// The well became (or stopped being) the one the colour panel edits.
    /// Nothing holds after the popover closed.
    func wellActivity(_ active: Bool) {
        wellActive = isOpen && active
    }

    // MARK: - Settling (one write)

    /// A default or none, pressed: it settles and the popover closes.
    func pick(_ choice: TagColorChoice?) {
        guard isOpen else { return }
        settle(choice)
    }

    /// ⏎ in the hex field: a colour settles; a malformed hex speaks the line
    /// and writes nothing (the popover stays, so she can correct it); an
    /// empty field says how to make a colour, as the custom swatch does.
    func submitHex() {
        guard isOpen else { return }
        guard let typed = TagColorChoice(hex: hexText) else {
            line = hexText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? TagManagerCopy.customNeedsAColour
                : TagManagerCopy.hexRefusal(hexText)
            return
        }
        settle(typed)
    }

    /// The custom swatch, pressed: the draft settles; with nothing drafted it
    /// says how to make one (a malformed field speaks its refusal instead).
    func pickCustom() {
        guard isOpen else { return }
        if let draft {
            settle(draft)
        } else if case .custom = stored {
            settle(stored)
        } else if hexText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            line = TagManagerCopy.customNeedsAColour
        } else {
            line = TagManagerCopy.hexRefusal(hexText)
        }
    }

    /// The popover closed without a pick: a drafted colour that differs from
    /// the tag's settles; anything else (no draft, a malformed field) writes
    /// nothing. After this, the selector is inert.
    func dismiss() {
        guard isOpen else { return }
        isOpen = false
        wellActive = false
        if let draft, draft != stored { write(draft) }
    }

    /// ⎋: the popover closes and the draft is ABANDONED — nothing writes
    /// (PROVISIONAL P-1151-R1-2: ⎋ is the platform's cancel; a click away
    /// keeps the draft, `dismiss`). After this, the selector is inert.
    func cancel() {
        guard isOpen else { return }
        isOpen = false
        wellActive = false
        draft = nil
        line = nil
    }

    /// The tag's row moved under the open popover (another window, another
    /// device): what reads as stored follows, the draft stays hers.
    func storedChanged(_ choice: TagColorChoice?) {
        guard isOpen else { return }
        stored = choice
    }

    private func settle(_ choice: TagColorChoice?) {
        isOpen = false
        wellActive = false
        draft = nil
        if choice != stored { write(choice) }
        stored = choice
    }
}
