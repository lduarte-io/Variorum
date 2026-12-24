//
//  BookcaseDropLight.swift
//  Variorum (Mac)
//
//  **What a drag lights on the Bookcase** — the shelf names (the strip's chips,
//  the starred word, the ⋯ panel's rows) and the book rows, in the app's drop
//  ink (`ring`, 2 pt: every drag's line). Two faces: an outline around the
//  thing the drop goes INTO, and a line in the gap a dragged shelf lands in.
//  Neither takes hits, and neither moves anything.
//
//  A book's drag shows its title at the pointer, on opaque paper about 32 pt
//  tall and often wider than a shelf's name (`DragTitleChip`). So a name's
//  outline stands clear of the name above and below: wherever on the name the
//  pointer is, the title does not cover both of its edges.
//

import SwiftUI

/// The shelf name a drag lights, and how.
enum BookcaseDropLight: Equatable {
    /// The drop goes into this shelf (or stars the book).
    case into(String)
    /// The dragged shelf lands right before this one.
    case before(String)

    var key: String {
        switch self {
        case .into(let key), .before(let key): key
        }
    }

    /// What stands after `key`'s hover changed: its light while the drop there
    /// would act; leaving puts out only the light it set (each name is its own
    /// target, so the next one's arrival may come first).
    static func after(
        _ standing: BookcaseDropLight?, over key: String, hovering: Bool, lights: Bool, shelfInFlight: Bool
    ) -> BookcaseDropLight? {
        guard hovering, lights else { return standing?.key == key ? nil : standing }
        return shelfInFlight ? .before(key) : .into(key)
    }
}

enum BookcaseDropLightMetrics {
    static let line: CGFloat = 2
    /// How far a chip's light reaches past the chip.
    static let besideChip: CGFloat = 4
    static let aboveChip: CGFloat = 7
}

/// A strip chip's light.
struct ChipDropLight: View {
    let light: BookcaseDropLight?
    let key: String
    let tokens: VoiceTokens

    var body: some View {
        Group {
            if light == .into(key) {
                RoundedRectangle(cornerRadius: QuietFill.corner + BookcaseDropLightMetrics.besideChip)
                    .strokeBorder(tokens.ring, lineWidth: BookcaseDropLightMetrics.line)
                    .padding(.horizontal, -BookcaseDropLightMetrics.besideChip)
            } else if light == .before(key) {
                // The middle of the gap before the chip.
                Rectangle()
                    .fill(tokens.ring)
                    .frame(width: BookcaseDropLightMetrics.line)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .offset(x: -(BookcaseStrip.chipSpacing + BookcaseDropLightMetrics.line) / 2)
            }
        }
        .padding(.vertical, -BookcaseDropLightMetrics.aboveChip)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// A ⋯ panel row's light: the rows are stacked, so a shelf's line lies along
/// the row's top.
struct ShelfRowDropLight: View {
    let light: BookcaseDropLight?
    let key: String
    let tokens: VoiceTokens

    var body: some View {
        Group {
            if light == .into(key) {
                BookRowDropLight(tokens: tokens)
            } else if light == .before(key) {
                Rectangle()
                    .fill(tokens.ring)
                    .frame(height: BookcaseDropLightMetrics.line)
                    .frame(maxHeight: .infinity, alignment: .top)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The outline around a whole row a drop goes into.
struct BookRowDropLight: View {
    let tokens: VoiceTokens

    var body: some View {
        RoundedRectangle(cornerRadius: 6)
            .strokeBorder(tokens.ring, lineWidth: BookcaseDropLightMetrics.line)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
