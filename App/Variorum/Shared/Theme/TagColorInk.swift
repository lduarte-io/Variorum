//
//  TagColorInk.swift
//  Variorum (Shared — both platforms' token layer)
//
//  The one place a tag's colour becomes an ink (VX-1109, VX-1150). The
//  column holds a default's name or a custom `#RRGGBB` (core's
//  `Domain/TagColor.swift`, `TagColorChoice`); this file maps either to a
//  colour for each appearance, beside `PaletteDerivation`'s family. The voice
//  changes no ink: one ink per colour per appearance clears its floor in BOTH
//  voices.
//
//  ── THE METHOD (one rule for the defaults and for her own colour) ────────
//  A seed's hue and saturation are kept and its lightness is stepped away
//  from the backdrop in 0.005 steps — darker in light, lighter in dark,
//  `PaletteDerivation`'s own correction — until the pill's label clears the
//  floors below over EVERY ground a pill can sit on in that appearance; a
//  seed that already clears is its own ink. `readableInk` is that rule.
//
//  ── THE TWELVE DEFAULTS ──────────────────────────────────────────────────
//  Data, made once by the method and held as numbers, so a palette added
//  later can never move a default under her; the ink pins measure every one
//  against the real resolver, and a voice or palette that moves turns them
//  red rather than leaving a pill that no longer reads. Seeds (light · dark):
//    sea    #3E8C77 · #7CC2AE    clay   #B8673F · #D9946F
//    ochre  #A8841F · #D6B45A    plum   #8C5C99 · #B993C4
//    slate  #5E7A8F · #9DB3C4    rose   #B05A6E · #D891A2
//      (the round-2 mockup's, `notes/plans/vx-1036/mockup-3-round-2.html`)
//    brick  #B8393A · #E87B70    sand   #A08A6E · #CDB998
//    moss   #4F8A43 · #9BC48A    lagoon #2696A8 · #68C6D6
//    cobalt #2F5CCF · #85A3F0    iris   #7350C4 · #A48FEE
//      (the hue gaps the first six left — PROVISIONAL P-1151-B3-2)
//  Every dark seed cleared as it stood; the light seeds were stepped darker.
//
//  ── A CUSTOM COLOUR ──────────────────────────────────────────────────────
//  Her hex runs through `readableInk` at resolve time (memoized per value and
//  appearance), so the swatch and every pill wear an ink that reads, and the
//  hex field keeps her literal value (P-1151-B3-3).
//
//  ── THE FLOORS ───────────────────────────────────────────────────────────
//  The pill's label is drawn in the ink on the pill's own fill (the ink at
//  `fillOpacity` over whatever it sits on — the wash precedent: Study's wash
//  is its accent at 0.12). Over every ROOM, PAPER and CARD, both voices,
//  every preset palette: `PaletteDerivation.contrastFloor` (4.5:1, WCAG AA
//  for body text). Over the selection WASH (a selected row): 3:1 (AA for
//  large text and UI marks) — the wash is a transient state's ground, and
//  holding it to 4.5 too takes the light inks to near-black. A CUSTOM
//  palette's room is her own hex and is not enumerable; its derivation's
//  rooms sit at the presets' lightness.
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

    /// A default's ink in one appearance — 24-bit sRGB, pure, so the floor is
    /// measured from these numbers.
    static func value(_ token: TagColor, dark: Bool) -> UInt32 {
        switch (token, dark) {
        case (.sea, false): return 0x2C6354
        case (.clay, false): return 0x854A2D
        case (.ochre, false): return 0x6E5614
        case (.plum, false): return 0x724B7C
        case (.slate, false): return 0x475C6C
        case (.rose, false): return 0x8C4354
        case (.brick, false): return 0xA13233
        case (.sand, false): return 0x675744
        case (.moss, false): return 0x396431
        case (.lagoon, false): return 0x19626E
        case (.cobalt, false): return 0x2A53BA
        case (.iris, false): return 0x6640BD
        case (.sea, true): return 0x7CC2AE
        case (.clay, true): return 0xD9946F
        case (.ochre, true): return 0xD6B45A
        case (.plum, true): return 0xB993C4
        case (.slate, true): return 0x9DB3C4
        case (.rose, true): return 0xD891A2
        case (.brick, true): return 0xE87B70
        case (.sand, true): return 0xCDB998
        case (.moss, true): return 0x9BC48A
        case (.lagoon, true): return 0x68C6D6
        case (.cobalt, true): return 0x85A3F0
        case (.iris, true): return 0xA48FEE
        }
    }

    /// Any choice's ink in one appearance: a default's from the table, a
    /// custom colour's derived over the appearance's grounds (memoized).
    @MainActor
    static func value(_ choice: TagColorChoice, dark: Bool) -> UInt32 {
        switch choice {
        case .token(let token):
            return value(token, dark: dark)
        case .custom(let seed):
            let key = CustomKey(seed: seed & 0xFFFFFF, dark: dark)
            if let ink = customInks[key] { return ink }
            let ink = readableInk(key.seed, dark: dark, over: grounds(dark: dark))
            customInks[key] = ink
            return ink
        }
    }

    /// The choice's ink as a colour, for the faces (main-actor, as the token
    /// layer's `Color(hex:)` is).
    @MainActor
    static func color(_ choice: TagColorChoice, dark: Bool) -> Color {
        Color(hex: value(choice, dark: dark))
    }

    /// A default's ink as a colour.
    @MainActor
    static func color(_ token: TagColor, dark: Bool) -> Color {
        Color(hex: value(token, dark: dark))
    }

    /// Her custom seed AS SHE CHOSE IT — what the colour well shows (the hex
    /// field shows the same value as text); every pill wears the derived ink.
    @MainActor
    static func literal(_ seed: UInt32) -> Color {
        Color(hex: seed & 0xFFFFFF)
    }

    /// A colour as opaque 24-bit sRGB (what the colour panel hands the well,
    /// clamped into sRGB; an alpha is ignored — a tag's colour is opaque).
    @MainActor
    static func srgb(_ color: Color) -> UInt32 {
        let resolved = color.resolve(in: EnvironmentValues())
        func byte(_ component: Float) -> UInt32 {
            UInt32((min(max(Double(component), 0), 1) * 255).rounded())
        }
        return (byte(resolved.red) << 16) | (byte(resolved.green) << 8) | byte(resolved.blue)
    }

    // MARK: - The grounds a pill can sit on

    /// One appearance's grounds, opaque 24-bit sRGB: the rooms, papers and
    /// cards (the 4.5 floor) and the selection washes (the 3 floor) of both
    /// voices under the default palette and every preset.
    nonisolated struct Grounds: Equatable, Sendable {
        var surfaces: [UInt32]
        var washes: [UInt32]
    }

    /// Read from the real resolver once per appearance — the same tokens
    /// every surface draws, so a custom ink is measured against exactly what
    /// the defaults' pins measure. A translucent token (Study's wash) is laid
    /// on the voice's paper, where the eye reads it.
    @MainActor
    static func grounds(dark: Bool) -> Grounds {
        if let cached = groundsCache[dark] { return cached }
        var surfaces = Set<UInt32>(), washes = Set<UInt32>()
        for voice in [ThemeVoice.terminal, .study] {
            for palette in ThemePalette.allCases {
                let tokens = VoiceTokens.resolve(voice: voice, palette: palette, tint: .none, dark: dark)
                let paper = opaque(tokens.surface, on: 0xFFFFFF)
                surfaces.insert(opaque(tokens.room, on: paper))
                surfaces.insert(paper)
                surfaces.insert(opaque(tokens.card, on: paper))
                washes.insert(opaque(tokens.wash, on: paper))
            }
        }
        let grounds = Grounds(surfaces: surfaces.sorted(), washes: washes.sorted())
        groundsCache[dark] = grounds
        return grounds
    }

    // MARK: - The rule

    /// **The method, as code**: the seed itself if its label clears both
    /// floors over every ground; else its hue and saturation at a lightness
    /// stepped 0.005 at a time away from the grounds until it does. Bounded:
    /// black clears every light ground and white every dark one, so the walk
    /// always ends; deterministic, so two devices draw one ink.
    static func readableInk(_ seed: UInt32, dark: Bool, over grounds: Grounds) -> UInt32 {
        if clears(seed, over: grounds) { return seed }
        let base = HSL(seed)
        let step = dark ? 0.005 : -0.005
        var lightness = base.lightness
        for _ in 0..<202 {
            lightness = min(max(lightness + step, 0), 1)
            let candidate = base.at(lightness: lightness, saturationCap: 1)
            if clears(candidate, over: grounds) { return candidate }
        }
        return dark ? 0xFFFFFF : 0x000000
    }

    /// Does a label in `ink` clear the floors over every ground?
    static func clears(_ ink: UInt32, over grounds: Grounds) -> Bool {
        worstContrast(ink, over: grounds.surfaces) >= contrastFloor
            && worstContrast(ink, over: grounds.washes) >= washFloor
    }

    /// The lowest label contrast over a set of grounds (∞ for none).
    static func worstContrast(_ ink: UInt32, over grounds: [UInt32]) -> Double {
        grounds.map { labelContrast(ink: ink, on: $0) }.min() ?? .infinity
    }

    /// **The pill's label contrast**: the ink on its own fill (the ink at
    /// `fillOpacity`) over `ground` — the one measure the rule and its pins
    /// share.
    static func labelContrast(ink: UInt32, on ground: UInt32) -> Double {
        PaletteDerivation.contrast(ink, over(ink, alpha: fillOpacity, ground))
    }

    /// `top` at `alpha` over the opaque `bottom`, per sRGB channel.
    static func over(_ top: UInt32, alpha: Double, _ bottom: UInt32) -> UInt32 {
        var out: UInt32 = 0
        for shift: UInt32 in [16, 8, 0] {
            let t = Double((top >> shift) & 0xFF), b = Double((bottom >> shift) & 0xFF)
            out |= UInt32((t * alpha + b * (1 - alpha)).rounded()) << shift
        }
        return out
    }

    // MARK: - Memo

    nonisolated private struct CustomKey: Hashable {
        let seed: UInt32
        let dark: Bool
    }

    @MainActor private static var customInks: [CustomKey: UInt32] = [:]
    @MainActor private static var groundsCache: [Bool: Grounds] = [:]

    /// A token colour as opaque sRGB laid on `paper` (a translucent token is
    /// what it reads as there).
    @MainActor
    private static func opaque(_ color: Color, on paper: UInt32) -> UInt32 {
        let value = srgb(color)
        let alpha = Double(color.resolve(in: EnvironmentValues()).opacity)
        return alpha >= 0.999 ? value : over(value, alpha: alpha, paper)
    }
}
