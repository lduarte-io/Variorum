//
//  BookTagsSwitch.swift
//  Variorum (Mac)
//
//  **VX-1038 (T-5 / R-1036-39) — the per-book tags switch's face**: a chip
//  beside "expand all · collapse all", three positions on a gathering — hidden
//  (the default) · non-rule tags · all tags — and two on a book (VX-1103:
//  hidden · all tags). Her words (sitting 3): *"I like showing the tags that
//  aren't part of the rule of where it is as an option, to minimize visual
//  clutter"*; the dialog's pick, "Third position on the switch". A value and a
//  closure (the model is `BookCardTagsModel`), so the face renders without a
//  store. One of the four faces §4f names as existing only in words — shown to
//  her at the run's walk (R-1036-47 waived it to the morning checklist).
//

import SwiftUI
import VariorumCore

// MARK: - The switch's face (T-5 / R-1036-39; VX-1103)

/// The words the switch says (public copy, sentence case; Terminal lowers its
/// chrome). **VX-1103 — her ruling: "move forward with "non-rule tags" … and
/// yes, it should only appear on gatherings"** ("other tags" — rejected: "it
/// needs to make immediate sense"). The chip reads "tags: hidden / non-rule /
/// all" (the chip's short form, PROVISIONAL P-1101-B1-1), the menu "Hidden ·
/// Non-rule tags · All tags" — the middle row only on a gathering.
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
    /// **What is true for the kind it is drawn on** (VX-1103): a gathering's
    /// names the middle position in its words; a book's never mentions a
    /// position it does not offer.
    static func help(on kind: ReadingKind) -> String {
        switch kind {
        case .gathering:
            "Show each note\u{2019}s tags on its card \u{2014} all of them, or the non-rule tags "
                + "only (every tag but the ones that place the note in this gathering). "
                + "A way of looking: remembered for this gathering on this Mac."
        case .book:
            "Show each note\u{2019}s tags on its card. "
                + "A way of looking: remembered for this book on this Mac."
        }
    }
}

/// **The per-book switch** — a chip beside "expand all · collapse all" (the
/// round-1 mockup's seat, grown to three values — R-1036-39). A menu of the
/// positions the reading's kind OFFERS (VX-1103 — `BookTagsShown.offered(on:)`:
/// a gathering's three, a book's two) with the native checkmark (an inline
/// picker — the Index `group ▾`'s idiom; not `VoicedMenu`, whose `.fixedSize()`
/// the Index control declined for the same column). A way of looking:
/// undeclared in the registry, as the Index's grouping and the dial's looks are.
struct BookTagsSwitch: View {
    let tokens: VoiceTokens
    /// The book's STORED position, and the act that chooses one
    /// (`BookCardTagsModel.setPosition` — remembered per book, this Mac).
    let position: BookTagsShown
    /// The reading's kind — what the switch offers and what a stored position
    /// shows (`BookTagsShown.offered(on:)` / `shown(on:)`). Nil before the
    /// book's row lands: a book's two, which is also what the page draws until
    /// a gathering's rule is read (`BookCardTagsModel.pills(for:)`).
    let kind: ReadingKind?
    let choose: (BookTagsShown) -> Void

    private var readingKind: ReadingKind { kind ?? .book }

    var body: some View {
        // VX-1103: the face renders what the rule offers and shows — never a
        // per-view decision (P-1). Reading rewrites nothing; a pick stores.
        let shown = position.shown(on: readingKind)
        let selection = Binding<BookTagsShown>(get: { shown }, set: { choose($0) })
        Menu {
            Picker(BookTagsSwitchCopy.label, selection: selection) {
                ForEach(BookTagsShown.offered(on: readingKind), id: \.self) { position in
                    Text(tokens.chromeLabel(BookTagsSwitchCopy.row(position))).tag(position)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            Text(tokens.chromeLabel(BookTagsSwitchCopy.chip(shown)))
                .font(tokens.small)
                .foregroundStyle(shown == .hidden ? tokens.muted : tokens.accent)
                .lineLimit(1)
                .padding(.horizontal, 7)
                .padding(.vertical, 1)
                .overlay(Capsule().stroke(shown == .hidden ? tokens.line : tokens.accent.opacity(0.5), lineWidth: 1))
                .fixedSize()
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        // P-8: the chip is a one-line label — its line policy stated at the
        // site the `fixedSize` sizes, not only on the label's own text.
        .lineLimit(1)
        .fixedSize()
        .help(BookTagsSwitchCopy.help(on: readingKind))
    }
}

