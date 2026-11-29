//
//  TagColorDoor.swift
//  Variorum (Mac)
//
//  VX-1109 (the VX-1085 run, batch 5) — her R-1085-4: a colour for each tag,
//  *"chosen in Settings (tag management's home)"*. Each Settings ▸ Tags row
//  carries one swatch: the tag's chosen colour, or a dashed ring for none. It
//  opens the round-2 mockup's swatch popover (`notes/plans/vx-1036/
//  mockup-3-round-2.html` — the swatches over their names, the chosen one
//  ringed): the six tokens of the one family and "none". A pick writes that
//  ONE tag row (`TagsViewModel.setTagColor` → `Operations.setTagColor`); the
//  pane's listing is live, so the swatch, and every pill in every window,
//  follow.
//
//  Its own file because `AppSettingsView` is a long file and a door that
//  arrives inside a pane is how a pane becomes a god file (P-9 —
//  `PaletteSettingsRow`'s precedent). The swatches are the token layer's own
//  inks (`TagColorInk`), never a second spelling.
//

import SwiftUI
import VariorumCore

struct TagColorDoor: View {
    let tag: Tag
    /// The pick — the host writes it (the model's no-op guard and the op's).
    let onPick: (TagColor?) -> Void

    @State private var open = false
    @Environment(\.colorScheme) private var scheme

    /// **The seven choices, in the popover's order**: the family, then none.
    /// Data, so the face and its pin read one list.
    static let choices: [TagColor?] = TagColor.allCases.map { Optional($0) } + [nil]

    /// What the row wears: its stored token, read through the one rule (an
    /// unknown token reads as none — `TagColor(stored:)`).
    private var current: TagColor? { TagColor(stored: tag.color) }

    var body: some View {
        Button {
            open = true
        } label: {
            swatch(current, size: 12)
                .frame(width: 16, height: 16)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .help(TagManagerCopy.colourHelp(name: tag.name, current: current))
        .accessibilityLabel(CapabilityRegistry.capability(.setTagColor).verb)
        .accessibilityValue(TagManagerCopy.colourName(current))
        .popover(isPresented: $open, arrowEdge: .bottom) { choicesFace }
    }

    private var choicesFace: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(TagManagerCopy.colourTitle(name: tag.name))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            HStack(alignment: .top, spacing: 12) {
                ForEach(Array(Self.choices.enumerated()), id: \.offset) { _, choice in
                    choiceButton(choice)
                }
            }
        }
        .padding(12)
        // P-8: the popover's labels state their own line policy.
        .lineLimit(1)
        .fixedSize()
    }

    private func choiceButton(_ choice: TagColor?) -> some View {
        let chosen = choice == current
        return Button {
            open = false
            onPick(choice)
        } label: {
            VStack(spacing: 5) {
                swatch(choice, size: 14)
                    .overlay(
                        Circle()
                            .strokeBorder(chosen ? Color.accentColor : .clear, lineWidth: 2)
                            .padding(-3))
                Text(TagManagerCopy.colourName(choice))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .fixedSize()
            }
            .frame(minWidth: 26)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(TagManagerCopy.choiceHelp(choice))
        .accessibilityLabel(TagManagerCopy.colourName(choice))
        .accessibilityAddTraits(chosen ? [.isSelected] : [])
    }

    /// A choice's swatch: the token's ink in this appearance, or — for none —
    /// a dashed ring (the tag keeps its own hue).
    @ViewBuilder
    private func swatch(_ choice: TagColor?, size: CGFloat) -> some View {
        if let choice {
            Circle()
                .fill(TagColorInk.color(choice, dark: scheme == .dark))
                .frame(width: size, height: size)
        } else {
            Circle()
                .strokeBorder(Color.secondary, style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
                .frame(width: size, height: size)
        }
    }
}
