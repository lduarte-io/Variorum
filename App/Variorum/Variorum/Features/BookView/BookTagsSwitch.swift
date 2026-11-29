//
//  BookTagsSwitch.swift
//  Variorum (Mac)
//
//  **VX-1038 (T-5 / R-1036-39) — the per-book tags switch's face**: a chip
//  beside "expand all · collapse all", three positions wherever a rule places
//  notes — hidden (the default) · non-rule tags · all tags — and two on a book
//  with no rule (VX-1103, re-ruled: hidden · all tags). Her words (sitting 3):
//  *"I like showing the tags that aren't part of the rule of where it is as an
//  option, to minimize visual clutter"*; the dialog's pick, "Third position on
//  the switch". A value and a closure (the model is `BookCardTagsModel`), so
//  the face renders without a store. One of the four faces §4f names as
//  existing only in words — shown to her at the run's walk (R-1036-47 waived it
//  to the morning checklist).
//

import SwiftUI
import VariorumCore

// MARK: - The switch's face (T-5 / R-1036-39; VX-1103)

/// The words the switch says (public copy, sentence case; Terminal lowers its
/// chrome). **VX-1103 — her ruling: "move forward with "non-rule tags""**
/// ("other tags" — rejected: "it needs to make immediate sense"), **re-ruled
/// 2026-11-28: "books that colect by a rule should not show tags that are a
/// rule tag"** — so the middle row is offered on a gathering AND on a book
/// that collects by a rule. The chip reads "tags: hidden / non-rule / all"
/// (the chip's short form, PROVISIONAL P-1101-B1-1), the menu "Hidden ·
/// Non-rule tags · All tags".
nonisolated enum BookTagsSwitchCopy {
    static let label = "tags"
    static func chip(_ position: BookTagsShown) -> String {
        switch position {
        case .hidden: "\(label): hidden"
        case .otherTags: "\(label): non-rule"
        case .allTags: "\(label): all"
        }
    }
    static func row(_ position: BookTagsShown) -> String {
        switch position {
        case .hidden: "Hidden"
        case .otherTags: "Non-rule tags"
        case .allTags: "All tags"
        }
    }
    /// **What is true where it is drawn** (VX-1103): where a rule places notes
    /// (`BookTagsShown.rulePlacesNotes`) a gathering's names the middle
    /// position in its words, a book's in the book's (PROVISIONAL P-1101-B3-3
    /// — the wording); where none does — a book with no rule, and since the
    /// VX-1101 ladder's R1-8 a reading whose rule names no tag (a star-only
    /// gathering) — the line never mentions a position it does not offer.
    static func help(on kind: ReadingKind, rulePlacesNotes: Bool) -> String {
        switch (kind, rulePlacesNotes) {
        case (.gathering, true):
            "Show each note\u{2019}s tags on its card \u{2014} all of them, or the non-rule tags "
                + "only (every tag but the ones that place the note in this gathering). "
                + "A way of looking: remembered for this gathering on this Mac."
        case (.gathering, false):
            "Show each note\u{2019}s tags on its card. "
                + "A way of looking: remembered for this gathering on this Mac."
        case (.book, true):
            "Show each note\u{2019}s tags on its card \u{2014} all of them, or the non-rule tags "
                + "only (every tag but the ones this book\u{2019}s rule collects by). "
                + "A way of looking: remembered for this book on this Mac."
        case (.book, false):
            "Show each note\u{2019}s tags on its card. "
                + "A way of looking: remembered for this book on this Mac."
        }
    }
}

/// **The per-book switch** — a chip beside "expand all · collapse all" (the
/// round-1 mockup's seat, grown to three values — R-1036-39). A menu of the
/// positions its reading OFFERS (VX-1103, re-ruled — `BookTagsShown.offered(
/// rulePlacesNotes:)` over the one fact `rulePlacesNotes(querySpec:)`:
/// three where a rule places notes, two where none does) with the native
/// checkmark (an inline picker — the Index `group ▾`'s idiom; not `VoicedMenu`,
/// whose `.fixedSize()` the Index control declined for the same column). A way
/// of looking: undeclared in the registry, as the Index's grouping and the
/// dial's looks are.
struct BookTagsSwitch: View {
    let tokens: VoiceTokens
    /// The book's STORED position, and the act that chooses one
    /// (`BookCardTagsModel.setPosition` — remembered per book, this Mac).
    let position: BookTagsShown
    /// The reading's kind (the help line's words) and its stored rule
    /// (`reading.query_spec` — the one column the fact reads,
    /// `BookTagsShown.rulePlacesNotes`). Nil kind is the book's row not yet
    /// here: the switch draws no position then (`drawn`).
    let kind: ReadingKind?
    let querySpec: String?
    let choose: (BookTagsShown) -> Void

    /// **What the switch DRAWS** — the positions its menu offers, the chip's
    /// position and its help line — asked of the core rule, never decided per
    /// view (P-1).
    nonisolated struct Drawn: Equatable, Sendable {
        var offered: [BookTagsShown]
        var shown: BookTagsShown
        var help: String
    }

    /// **nil until the reading's row is here** (the VX-1101 ladder's R1-9):
    /// before it lands nothing says whether a rule places notes, and a guess
    /// drew a remembered middle position on a gathering or a ruled book as
    /// "tags: all", then flipped it to "tags: non-rule" when the row arrived.
    /// The mode row's dial waits for the row for the same reason (VX-896, the
    /// VX-914 ladder's F1). Pure, so a pin reads it without a window.
    nonisolated static func drawn(
        position: BookTagsShown, kind: ReadingKind?, querySpec: String?
    ) -> Drawn? {
        guard let kind else { return nil }
        let ruled = BookTagsShown.rulePlacesNotes(querySpec: querySpec)
        return Drawn(
            offered: BookTagsShown.offered(rulePlacesNotes: ruled),
            shown: position.shown(rulePlacesNotes: ruled),
            help: BookTagsSwitchCopy.help(on: kind, rulePlacesNotes: ruled))
    }

    var body: some View {
        // VX-1103: the face renders what the rule offers and shows — never a
        // per-view decision (P-1). Reading rewrites nothing; a pick stores.
        if let drawn = Self.drawn(position: position, kind: kind, querySpec: querySpec) {
            switchMenu(drawn)
        } else {
            // R1-9: no position until the row is here — the chip's own box,
            // drawn invisibly, so the line it sits on keeps its height (the
            // List's controls row holds nothing else); no menu, no help, no
            // record, nothing to read or press.
            chip(.hidden)
                .hidden()
                .accessibilityHidden(true)
        }
    }

    private func switchMenu(_ drawn: Drawn) -> some View {
        let selection = Binding<BookTagsShown>(get: { drawn.shown }, set: { choose($0) })
        return Menu {
            Picker(BookTagsSwitchCopy.label, selection: selection) {
                ForEach(drawn.offered, id: \.self) { position in
                    Text(tokens.chromeLabel(BookTagsSwitchCopy.row(position))).tag(position)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            chip(drawn.shown)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        // P-8: the chip is a one-line label — its line policy stated at the
        // site the `fixedSize` sizes, not only on the label's own text.
        .lineLimit(1)
        .fixedSize()
        .help(drawn.help)
        .bookTagsSwitchProbe(offered: drawn.offered, shown: drawn.shown)
    }

    private func chip(_ shown: BookTagsShown) -> some View {
        Text(tokens.chromeLabel(BookTagsSwitchCopy.chip(shown)))
            .font(tokens.small)
            .foregroundStyle(shown == .hidden ? tokens.muted : tokens.accent)
            .lineLimit(1)
            .padding(.horizontal, 7)
            .padding(.vertical, 1)
            .overlay(Capsule().stroke(shown == .hidden ? tokens.line : tokens.accent.opacity(0.5), lineWidth: 1))
            .fixedSize()
    }
}

#if DEBUG
/// **VX-1103 re-ruled — what the switch DREW** (DEBUG only): the positions
/// its menu offers and the chip's position, as last drawn — so a mounted pin
/// can say what each host's switch offers without opening an `NSMenu`. One
/// switch draws at a time in a book (the Outline's title row, or the List's
/// top), so the last drawing is the host on screen. A pin's `forget` resets it.
///
/// **18k C4's rule, through its one type** (the VX-1101 ladder's R1-4): the
/// last drawing is registered under its book's token (`BookView.oracleOwner`,
/// read by environment — `debugOracleOwner`), the most recent registrant
/// answers, and a book leaving releases ONLY its own (`BookOutlineGeometry
/// .release`) — so a second window's book neither overwrites the first's
/// answer for good nor takes it down on leaving. (Before: no owner, last
/// writer wins, a departed window's drawing the answer.)
@MainActor
enum BookTagsSwitchProbe {
    /// One drawing of the switch: what its menu offered and its chip showed.
    nonisolated struct Drawing: Equatable, Sendable {
        var offered: [BookTagsShown]
        var shown: BookTagsShown
    }

    private static var last = OwnedSlot<Drawing>()
    static var offered: [BookTagsShown]? { last.value?.offered }
    static var shown: BookTagsShown? { last.value?.shown }

    static func record(_ drawing: Drawing, owner: UUID) {
        last.publish(drawing, owner: owner)
        drawings.append(drawing)
    }

    /// A book leaving: its own drawing, and nothing another window's book
    /// still answers for. (The LOG below is not a registration — it stays.)
    static func release(owner: UUID) { last.release(owner: owner) }
    /// **The VX-1101 ladder's R1-9 — EVERY drawing, in order** (appended on
    /// appear and on each change): an append-only LOG, not a registration
    /// (18k C4 — no owner's teardown can erase another's lines), bounded like
    /// every DEBUG log (`DebugOracleLog`). So a pin can say what the switch
    /// drew on its way to its answer — a position drawn from a kind not yet
    /// known included.
    static var drawings: [Drawing] = [] {
        didSet { DebugOracleLog.bound(&drawings) }
    }

    /// A PIN's door, unconditional (a pin owns nothing).
    static func forget() {
        last.forget()
        drawings = []
    }
}

/// A modifier rather than bare `onAppear`/`onChange`, because it must READ its
/// owning book from the environment (`TakeCardGeometryProbe`'s own reason).
private struct BookTagsSwitchProbeRecorder: ViewModifier {
    let drawing: BookTagsSwitchProbe.Drawing
    @Environment(\.debugOracleOwner) private var owner

    func body(content: Content) -> some View {
        content
            .onAppear { BookTagsSwitchProbe.record(drawing, owner: owner ?? DebugOracleOwner.unowned) }
            .onChange(of: drawing) { _, now in
                BookTagsSwitchProbe.record(now, owner: owner ?? DebugOracleOwner.unowned)
            }
    }
}
#endif

private extension View {
    /// The DEBUG probe's recorder — a no-op outside DEBUG.
    @ViewBuilder
    func bookTagsSwitchProbe(offered: [BookTagsShown], shown: BookTagsShown) -> some View {
        #if DEBUG
        self.modifier(BookTagsSwitchProbeRecorder(drawing: .init(offered: offered, shown: shown)))
        #else
        self
        #endif
    }
}
