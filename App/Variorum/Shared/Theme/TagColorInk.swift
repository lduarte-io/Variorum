//
//  TagColorInk.swift
//  Variorum (Shared — both platforms' token layer)
//
//  VX-1109 (the VX-1085 run, batch 5) — her R-1085-4: *"a synced nullable
//  `tag.color` column holding a THEME-TOKEN name (the callout-frame precedent
//  — no literal colour outside the token layer) … the colour shows wherever a
//  tag pill or tag name renders."* The column stores a `TagColor` token
//  (core's `Domain/GatheringLanes.swift` — the one fixed family, data); THIS
//  file is the one place a token becomes a colour, beside `PaletteDerivation`'s
//  family, for both appearances. The voice changes no ink: one ink per token
//  per appearance clears its floor in BOTH voices (measured by the pin).
//
//  ── WHERE THE SIX INKS CAME FROM ─────────────────────────────────────────
//  The seeds are the round-2 mockup's wing-colour tokens
//  (`notes/plans/vx-1036/mockup-3-round-2.html`: sea #3E8C77 · clay #B8673F ·
//  ochre #A8841F · plum #8C5C99 · slate #5E7A8F · rose #B05A6E in light,
//  #7CC2AE · #D9946F · #D6B45A · #B993C4 · #9DB3C4 · #D891A2 in dark) — the
//  family VX-1088's wing colours will share. Measured against the app's own
//  tables, the mockup's LIGHT inks read only 2.4–3.5:1 on the bold palettes'
//  light rooms (a mid-tone made for white paper), so each light ink is the
//  mockup's colour stepped DARKER by `PaletteDerivation`'s own correction (the
//  seed's hue and saturation kept, lightness moved in 0.005 steps away from
//  the backdrop) until it clears the floor below; the dark seeds already
//  cleared it and are the mockup's exactly. Data, not a rule run at resolve
//  time: the backdrops a pill can sit on are the voices' static sets under
//  every palette, and `TagColorInkTests` measures every one of them through
//  the real resolver — a voice or a palette that moves turns that pin red
//  rather than leaving a pill that no longer reads.
//
//  ── THE FLOORS ───────────────────────────────────────────────────────────
//  The pill's label is drawn in the ink on the pill's own fill (the ink at
//  `fillOpacity` over whatever it sits on — the wash precedent: Study's wash
//  is its accent at 0.12). Over every ROOM, PAPER and CARD, both voices,
//  every preset palette, light and dark: `PaletteDerivation.contrastFloor`
//  (4.5:1, WCAG AA for body text — readability first). Over the selection
//  WASH (a selected row): 3:1 (AA for large text and UI marks) — the wash is
//  a transient state's ground, and holding it to 4.5 too took the light inks
//  to near-black. A CUSTOM palette's room is her own hex and is not
//  enumerable; its derivation's rooms sit at the presets' lightness.
//

import SwiftUI
import VariorumCore

nonisolated enum TagColorInk {
    /// The pill's fill: its ink at this opacity (`TagChipCard`'s, which every
    /// tag pill has always worn — the hashed hue's too).
    static let fillOpacity: Double = 0.12
    /// The pill's hairline border: its ink at this opacity.
    static let borderOpacity: Double = 0.45

    /// The label's floor over every room, paper and card (AA body text).
    static let contrastFloor = PaletteDerivation.contrastFloor
    /// The label's floor over the selection wash (AA large text / UI marks).
    static let washFloor = 3.0

    /// The token's ink in one appearance — 24-bit sRGB, pure, so the floor is
    /// measured from these numbers.
    static func value(_ token: TagColor, dark: Bool) -> UInt32 {
        switch (token, dark) {
        case (.sea, false): return 0x2C6354
        case (.clay, false): return 0x854A2D
        case (.ochre, false): return 0x6E5614
        case (.plum, false): return 0x724B7C
        case (.slate, false): return 0x475C6C
        case (.rose, false): return 0x8C4354
        case (.sea, true): return 0x7CC2AE
        case (.clay, true): return 0xD9946F
        case (.ochre, true): return 0xD6B45A
        case (.plum, true): return 0xB993C4
        case (.slate, true): return 0x9DB3C4
        case (.rose, true): return 0xD891A2
        }
    }

    /// The token's ink as a colour, for the faces (main-actor, as the token
    /// layer's `Color(hex:)` is).
    @MainActor
    static func color(_ token: TagColor, dark: Bool) -> Color {
        Color(hex: value(token, dark: dark))
    }
}
