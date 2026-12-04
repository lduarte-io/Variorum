//
//  TagColourSheetTests.swift
//  VariorumTests (Mac)
//
//  VX-1150 — the swatch sheet she looks at before ruling on the twelve
//  (P-1151-B3-2): `notes/plans/vx-1151/tag-colours.html`, GENERATED from the
//  real tables (`TagColorInk`, `VoiceTokens.resolve`) — never hand-edited.
//  Regenerate: `TEST_RUNNER_VARIORUM_TAG_COLOUR_SHEET=1 xcodebuild test …
//  -only-testing:VariorumTests/TagColourSheetTests`. The same switch holds
//  the committed file to the generator's output; it is off by default
//  because the sheet is a run's record (the look she ruled from), so a later
//  ink, palette or voice change never fails a build over a record. Always on:
//  the generator names every default with both its inks.
//

import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

/// The sheet's generator: pure string building over the token layer's
/// numbers (no date, no machine detail — the same tree makes the same bytes).
@MainActor
enum TagColourSheet {
    /// The palettes the sheet shows: a store's default, the voices' own, and
    /// three bold presets.
    static let palettes: [(ThemePalette, String)] = [
        (.seaglass, "sea-glass — a store's default"),
        (.default, "Classic — the voices' own colours"),
        (.cobaltAndTangerine, "cobalt & tangerine"),
        (.roseAndMoss, "rose & moss"),
        (.butterAndCobalt, "butter & cobalt"),
    ]

    /// Six custom hexes and what the rule makes of them.
    static let customSamples: [UInt32] = [0xFFFF00, 0x0000FF, 0x808080, 0xF5F0E8, 0x000000, 0xE91E63]

    static func hex(_ value: UInt32) -> String { String(format: "#%06X", value & 0xFFFFFF) }

    static func rgba(_ value: UInt32, _ alpha: Double) -> String {
        String(format: "rgba(%d,%d,%d,%.2f)", (value >> 16) & 0xFF, (value >> 8) & 0xFF, value & 0xFF, alpha)
    }

    /// One pill: the label in the ink on the ink's own fill and hairline —
    /// `TagChipCard`'s recipe, composited by the page over its ground.
    static func pill(_ name: String, ink: UInt32) -> String {
        "<span class=\"pill\" style=\"color:\(hex(ink));background:\(rgba(ink, TagColorInk.fillOpacity));"
            + "border-color:\(rgba(ink, TagColorInk.borderOpacity))\">\(name)</span>"
    }

    static func swatch(_ value: UInt32) -> String {
        "<span class=\"dot\" style=\"background:\(hex(value))\"></span>"
    }

    static func panel(voice: ThemeVoice, palette: ThemePalette, dark: Bool) -> String {
        let tokens = VoiceTokens.resolve(voice: voice, palette: palette, tint: .none, dark: dark)
        let room = TagColorInk.srgb(tokens.room), paper = TagColorInk.srgb(tokens.surface)
        let ink = TagColorInk.srgb(tokens.ink)
        func run(on ground: String) -> String {
            let cells = TagColor.allCases.map { token in
                let value = TagColorInk.value(token, dark: dark)
                return "<span class=\"cell\">\(swatch(value))\(pill(token.rawValue, ink: value))</span>"
            }
            return "<div class=\"run\"><span class=\"where\" style=\"color:\(hex(ink))\">\(ground)</span>"
                + cells.joined() + "</div>"
        }
        let title = "\(voice.rawValue) · \(dark ? "dark" : "light")"
        return "<div class=\"panel\" style=\"background:\(hex(room))\">"
            + "<div class=\"label\" style=\"color:\(hex(ink))\">\(title)</div>"
            + run(on: "room")
            + "<div class=\"paper\" style=\"background:\(hex(paper))\">\(run(on: "paper"))</div>"
            + "</div>"
    }

    static func twelveTable() -> String {
        var rows: [String] = []
        for token in TagColor.allCases {
            var cells = ["<td>\(token.rawValue)</td>"]
            for dark in [false, true] {
                let ink = TagColorInk.value(token, dark: dark)
                let grounds = TagColorInk.grounds(dark: dark)
                cells.append("<td>\(swatch(ink)) <code>\(hex(ink))</code></td>")
                cells.append(String(format: "<td>%.2f · %.2f</td>",
                                    TagColorInk.worstContrast(ink, over: grounds.surfaces),
                                    TagColorInk.worstContrast(ink, over: grounds.washes)))
            }
            rows.append("<tr>" + cells.joined() + "</tr>")
        }
        return "<table><tr><th>default</th><th>light ink</th><th>light: worst on rooms, papers, cards · on the wash</th>"
            + "<th>dark ink</th><th>dark: worst on rooms, papers, cards · on the wash</th></tr>"
            + rows.joined() + "</table>"
    }

    static func customTable() -> String {
        var rows: [String] = []
        for seed in customSamples {
            var cells = ["<td>\(swatch(seed)) <code>\(hex(seed))</code></td>"]
            for dark in [false, true] {
                let ink = TagColorInk.value(.custom(seed), dark: dark)
                let tokens = VoiceTokens.resolve(voice: .study, palette: .seaglass, tint: .none, dark: dark)
                let paper = TagColorInk.srgb(tokens.surface)
                cells.append("<td style=\"background:\(hex(paper))\">\(swatch(ink)) "
                    + "\(pill("custom", ink: ink)) <code style=\"color:\(hex(TagColorInk.srgb(tokens.ink)))\">\(hex(ink))</code></td>")
            }
            rows.append("<tr>" + cells.joined() + "</tr>")
        }
        return "<table><tr><th>her hex (the field and the well show this)</th>"
            + "<th>light ink — the swatch and every pill</th><th>dark ink</th></tr>" + rows.joined() + "</table>"
    }

    static func html() -> String {
        var body: [String] = []
        body.append("<h1>Tag colours — the twelve defaults and custom inks</h1>")
        body.append("<p class=\"note\">Generated from the app's own tables by <code>TagColourSheetTests</code> — "
            + "never hand-edited. The names and hues are provisional, for your look. Every ink clears 4.5:1 "
            + "for its label on every room, paper and card of both voices under every palette, and 3:1 on the "
            + "selection wash.</p>")
        body.append("<h2>The twelve</h2>")
        body.append(twelveTable())
        for (palette, name) in palettes {
            body.append("<h2>\(name)</h2><div class=\"grid\">")
            for dark in [false, true] {
                for voice in [ThemeVoice.study, .terminal] {
                    body.append(panel(voice: voice, palette: palette, dark: dark))
                }
            }
            body.append("</div>")
        }
        body.append("<h2>Custom colours</h2>")
        body.append("<p class=\"note\">Her hex is kept as she typed it; the pills wear an ink derived from it — "
            + "its hue and saturation, its lightness stepped until the label reads (shown on Study's paper "
            + "under the sea-glass).</p>")
        body.append(customTable())
        let style = """
            body{font:14px -apple-system,system-ui,sans-serif;margin:24px;color:#222;background:#fafafa}
            h1{font-size:20px}h2{font-size:16px;margin-top:28px}
            .note{color:#555;max-width:900px}
            table{border-collapse:collapse;margin:8px 0}td,th{border:1px solid #ddd;padding:6px 10px;text-align:left;font-size:13px}
            .grid{display:grid;grid-template-columns:1fr 1fr;gap:10px}
            .panel{padding:12px;border-radius:8px;border:1px solid #ccc}
            .label{font-size:12px;margin-bottom:6px}
            .paper{padding:8px;border-radius:6px;margin-top:8px}
            .run{display:flex;flex-wrap:wrap;gap:8px;align-items:center}
            .where{font-size:11px;width:40px}
            .cell{display:inline-flex;align-items:center;gap:4px}
            .dot{display:inline-block;width:12px;height:12px;border-radius:50%;vertical-align:middle}
            .pill{font-size:12px;padding:1px 7px;border:1px solid;border-radius:3px}
            code{font-size:12px}
            """
        return "<!DOCTYPE html>\n<html lang=\"en\"><head><meta charset=\"utf-8\">"
            + "<title>Tag colours — the twelve defaults</title><style>\(style)</style></head><body>\n"
            + body.joined(separator: "\n") + "\n</body></html>\n"
    }

    /// The committed sheet's place in the repo.
    static var committedURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumTests
            .deletingLastPathComponent()  // App/Variorum
            .deletingLastPathComponent()  // App
            .deletingLastPathComponent()  // the repo
            .appendingPathComponent("notes/plans/vx-1151/tag-colours.html")
    }
}

@MainActor
@Suite("VX-1150 — the tag colour sheet is generated from the real tables", .serialized)
struct TagColourSheetTests {
    /// Opt-in: writes the sheet into the repo.
    @Test(.enabled(if: ProcessInfo.processInfo.environment["VARIORUM_TAG_COLOUR_SHEET"] == "1"))
    func writeTheSheet() throws {
        try TagColourSheet.html().write(to: TagColourSheet.committedURL, atomically: true, encoding: .utf8)
    }

    /// Opt-in, with the writer: the committed sheet IS the generator's output
    /// — generated, never hand-edited — at the moment the sheet is made.
    @Test(.enabled(if: ProcessInfo.processInfo.environment["VARIORUM_TAG_COLOUR_SHEET"] == "1"))
    func theCommittedSheetIsTheGeneratorsOutput() throws {
        let committed = try String(contentsOf: TagColourSheet.committedURL, encoding: .utf8)
        #expect(committed == TagColourSheet.html(), "regenerate the sheet (this file's header says how)")
    }

    /// The generator names every default with both its inks, from the live
    /// tables.
    @Test func theSheetNamesEveryDefaultWithBothInks() {
        let generated = TagColourSheet.html()
        for token in TagColor.allCases {
            #expect(generated.contains(">\(token.rawValue)</span>"))
            for dark in [false, true] {
                #expect(generated.contains(TagColourSheet.hex(TagColorInk.value(token, dark: dark))))
            }
        }
    }
}
