//
//  NoLiteralColourTests.swift
//  VariorumTests
//
//  18j (her R-Q12) — **the grep pin the dark walk earns.** A literal colour
//  in a voiced surface is the one thing that CANNOT follow an appearance,
//  a voice or a palette: it is the same value on black paper as on white.
//  Every dark defect this batch found was a colour that did not come from
//  the token layer, and the cheapest guarantee that the next one cannot
//  ship is a walk of the source itself.
//
//  P-8 already said it in words (*"feature code never holds a literal
//  color"*, `VoiceTokens`' own header). This makes it fail the suite.
//
//  THE RULE: no `Color(hex:)` and no literal system hue (`.red`, `.orange`,
//  `Color.white`, …) in the Mac app's views — with a NAMED allow-list, each
//  entry carrying the decision that put it there. An allow-list entry is
//  cheap to add and impossible to add silently, which is the point.
//

import Foundation
import Testing

@Suite("No literal colour outside the token layer (18j)")
struct NoLiteralColourTests {
    static var appRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumTests
            .deletingLastPathComponent()  // App/Variorum
    }

    /// Files that may hold a literal colour, each with the decision that
    /// allows it. Nothing else may.
    ///
    /// 1. **The three TK2 fallback CANARY banners** (`EditorView`,
    ///    `ReadPostView`, `PaneSurface`): white on red when TextKit 2
    ///    silently downgrades — TEXTKIT2_NOTES §4's third defensive
    ///    practice. `VoiceControls`' own doc already names them: *"a
    ///    build-integrity alarm aimed at a developer, deliberately the
    ///    loudest thing the app can draw"*. Voicing them would soften a
    ///    signal whose whole job is to be impossible to miss.
    /// 2. **`SharedPageStyle`** needs no entry: it lives in `Shared/Theme/`,
    ///    which this walk does not scan (`scannedRoots`). Its system warning
    ///    colour carries a recorded decision in its own text: *"Warning/error
    ///    COLORS stay the system semantic ones in both arms — the LK canon has
    ///    no warning token, and honesty outranks palette."* The system
    ///    semantics are appearance-adaptive either way.
    /// 3. **`DataSafetyPane`** — its staleness warnings are that same class
    ///    (where the tone IS an alarm the pane already wears `alarmVoice()`).
    /// 4. **`VoiceControls`** — THE chrome vocabulary: where `alarmVoice()`
    ///    and its siblings are defined, and where the canary exemption is
    ///    written down.
    static let allowed: Set<String> = [
        "Features/Editor/EditorView.swift",
        "Features/ReadTier/ReadPostView.swift",
        "Surface/PaneSurface.swift",
        "Theme/VoiceControls.swift",
        "Features/Settings/DataSafetyPane.swift",
    ]

    /// **Forms allowed in ONE file each, with the decision** (an allow-list
    /// by FORM, so the rest of the file stays under the pin): the two hashed
    /// IDENTITY hues of the stable-colour family — `LineageStripe` (same
    /// block, same colour, forever) and `TagChipColor` (same tag path, same
    /// hue) — DERIVE a hue from an id rather than choosing one, carry their
    /// own dark arm, and cannot come from the token layer by their nature.
    /// `CalloutPalette` is the third (by form, not a whole-file allowance, so
    /// the rest of the decor file stays under the pin): the five callout
    /// names' washes are a legitimate table of values with an explicit DARK
    /// arm for every name, which keeps the fully-black room readable (R51),
    /// and the `NSColor(srgbRed:` in `CalloutPalette.color(_:dark:)` is the
    /// table's ONE component builder — the file's only banned form.
    static let allowedForms: [String: Set<String>] = [
        "Features/Takes/TakesShared.swift": ["Color(hue:"],
        "Features/Tags/NoteTagChips.swift": ["Color(hue:"],
        "Features/Editor/BlockDecor.swift": ["srgbRed:"],
    ]

    /// `Shared/Theme/` is the token layer itself (and `SharedPageStyle`'s
    /// home) — the one place a colour VALUE belongs.
    static let scannedRoots = ["Variorum"]

    private static let hues = [
        "white", "black", "red", "orange", "yellow", "green",
        "blue", "gray", "grey", "purple", "pink", "brown", "mint", "teal",
    ]

    private static func swiftFiles(under root: URL) -> [URL] {
        guard let walker = FileManager.default.enumerator(
            at: root, includingPropertiesForKeys: nil) else { return [] }
        return walker.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
    }

    /// `return .red` / `return .red.opacity(…)` — the hue must END at the
    /// identifier boundary, or `return .redo` (the editor's undo-hint chord)
    /// reads as a colour (the first run of this widening found exactly that
    /// false positive beside the four real ones in `DiffView`).
    private static func returnsBare(_ hue: String, in text: String) -> Bool {
        let needle = "return .\(hue)"
        guard let range = text.range(of: needle) else { return false }
        guard range.upperBound < text.endIndex else { return true }
        let next = text[range.upperBound]
        return !(next.isLetter || next.isNumber || next == "_")
    }

    /// A line is code (not a comment or a doc line) for this pin's purpose.
    private static func isCode(_ line: String) -> Bool {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        return !trimmed.hasPrefix("//") && !trimmed.hasPrefix("///") && !trimmed.hasPrefix("*")
    }

    /// A colour built from COMPONENTS is the same literal wearing another
    /// spelling — and the one the `Color(hex:)` check misses
    /// (`CalloutPalette` is exactly this shape): AppKit's and UIKit's
    /// spellings, and SwiftUI's own.
    private static let componentForms = [
        "srgbRed:", "calibratedRed:", "calibratedWhite:",
        "NSColor(white:", "NSColor(red:", "UIColor(red:",
        "Color(hue:", "Color(white:", "Color(red:",
        "Color(.sRGB", "Color(.displayP3",
    ]

    /// The modifier forms: `.foregroundStyle(.red)` and friends.
    private static let modifiers = [
        "foregroundStyle", "foregroundColor", "fill",
        "background", "stroke", "tint",
    ]

    /// **The walk's gate: one compiled pattern holding every spelling a line
    /// check looks for** — `Color(hex:`, each component form (the forms one
    /// file may hold included, so it is a superset of every file's), `Color.`
    /// and each modifier before a hue, `return .` before a hue, a hue before
    /// `.opacity(` — each built from the same lists the line checks read.
    /// A line check appends an offender only for a line containing one of
    /// those spellings, so a file the pattern does not match adds none; a
    /// file it matches is read line by line, exactly as the checks read it.
    static func anySpelling() throws -> NSRegularExpression {
        func either(_ words: [String]) -> String {
            "(?:" + words.map(NSRegularExpression.escapedPattern(for:)).joined(separator: "|") + ")"
        }
        let escaped = NSRegularExpression.escapedPattern(for:)
        let hue = either(hues)
        let spellings = [escaped("Color(hex:")] + componentForms.map(escaped) + [
            escaped("Color.") + hue,
            either(modifiers) + escaped("(.") + hue + escaped(")"),
            escaped("return .") + hue,
            escaped(".") + hue + escaped(".opacity("),
        ]
        return try NSRegularExpression(pattern: spellings.joined(separator: "|"))
    }

    /// `VARIORUM_SCANS_ONE_BY_ONE=1`: the walk reads every file line by line —
    /// the like-for-like measure on one product set; off in every ordinary
    /// run, passed by no gate.
    static let oneByOne = ProcessInfo.processInfo.environment["VARIORUM_SCANS_ONE_BY_ONE"] == "1"

    /// The walk of one root: the files it read and the offending lines, in
    /// the files' walk order and each file's line order. `gated: false`
    /// reads every file line by line (the road the gate stands in front of).
    static func walk(
        _ root: URL, allowed: Set<String>, allowedForms: [String: Set<String>], gated: Bool = true
    ) throws -> (scanned: Int, offenders: [String]) {
        let gate = try anySpelling()
        var offenders: [String] = []
        var scanned = 0
        for file in swiftFiles(under: root) {
            let relative = file.path.replacingOccurrences(
                of: root.path + "/", with: "")
            if allowed.contains(relative) { continue }
            scanned += 1
            let source = try String(contentsOf: file, encoding: .utf8)
            if gated, gate.firstMatch(in: source, range: NSRange(source.startIndex..., in: source)) == nil {
                continue
            }
            for (index, line) in source.split(
                separator: "\n", omittingEmptySubsequences: false).enumerated()
            where isCode(String(line)) {
                let text = String(line)
                let allowedHere = allowedForms[relative] ?? []
                if text.contains("Color(hex:") {
                    offenders.append("\(relative):\(index + 1) — Color(hex:)")
                }
                for form in componentForms
                where text.contains(form) && !allowedHere.contains(form) {
                    offenders.append("\(relative):\(index + 1) — \(form)")
                }
                for hue in hues where text.contains("Color.\(hue)") {
                    offenders.append("\(relative):\(index + 1) — Color.\(hue)")
                }
                for hue in hues {
                    for modifier in modifiers where text.contains("\(modifier)(.\(hue))") {
                        offenders.append("\(relative):\(index + 1) — .\(modifier)(.\(hue))")
                    }
                }
                // 18j ladder round 1, R1-2 — the two spellings the walk
                // above let through on the very surface the brief named
                // (`DiffView`): a hue RETURNED bare from a helper
                // (`return .red`) and a hue CHAINED into a modifier
                // (`.red.opacity(0.08)`). A `.shadow(color: .black…)` is
                // exempt with its reason: a shadow is black on any paper,
                // and the views that draw one zero it on the black room.
                for hue in hues {
                    if returnsBare(hue, in: text) {
                        offenders.append("\(relative):\(index + 1) — return .\(hue)")
                    } else if text.contains(".\(hue).opacity("), !text.contains("shadow(color:") {
                        offenders.append("\(relative):\(index + 1) — .\(hue).opacity(")
                    }
                }
            }
        }
        return (scanned, offenders)
    }

    @Test func noViewPaintsALiteralColour() throws {
        var offenders: [String] = []
        var scanned = 0
        for rootName in Self.scannedRoots {
            let root = Self.appRoot.appendingPathComponent(rootName)
            #expect(FileManager.default.fileExists(atPath: root.path), "root missing: \(rootName)")
            let walked = try Self.walk(
                root, allowed: Self.allowed, allowedForms: Self.allowedForms, gated: !Self.oneByOne)
            scanned += walked.scanned
            offenders += walked.offenders
        }
        #expect(scanned > 100, "the walk must actually reach the app's views (\(scanned) files)")
        #expect(offenders.isEmpty, """
            A literal colour cannot follow an appearance, a voice or a palette — \
            it is the same value on black paper as on white (P-8; 18j's dark walk). \
            Use a `VoiceTokens` slot, or `.alarmVoice()` / `.positiveVoice()` where \
            the host holds no tokens. If the literal is genuinely right, add the \
            file to this pin's allow-list WITH the decision that allows it.
            \(offenders.joined(separator: "\n"))
            """)
    }

    /// The token layer holds the values, and it holds them in ONE place —
    /// `Shared/Theme/`. **The rest of `Shared/`** (`EditorBrain`,
    /// `MarkdownFace`, `SampleLibrary`, the custody and sync faces both
    /// platforms compile) is a root the walk above does not scan, so this
    /// pin walks it for the VALUE spellings — a hex or a component-built
    /// colour — with no allow-list at all: a value there belongs in
    /// `Shared/Theme`. *(18j ladder round 1, R1-6: this test used to assert
    /// only that two files EXISTED under `Shared/Theme`, which pinned
    /// nothing; it is green today because nothing outside the token layer
    /// holds a value.)*
    @Test func theHexValuesLiveOnlyInTheSharedTokenLayer() throws {
        let shared = Self.appRoot.appendingPathComponent("Shared")
        let tokenLayer = shared.appendingPathComponent("Theme").path + "/"
        #expect(FileManager.default.fileExists(atPath: tokenLayer))
        var offenders: [String] = []
        var scanned = 0
        for file in Self.swiftFiles(under: shared) where !file.path.hasPrefix(tokenLayer) {
            scanned += 1
            let relative = file.path.replacingOccurrences(of: shared.path + "/", with: "")
            let source = try String(contentsOf: file, encoding: .utf8)
            for (index, line) in source.split(
                separator: "\n", omittingEmptySubsequences: false).enumerated()
            where Self.isCode(String(line)) {
                let text = String(line)
                for form in ["Color(hex:", "srgbRed:", "calibratedRed:", "calibratedWhite:",
                             "NSColor(white:", "NSColor(red:", "UIColor(red:", "UIColor(white:",
                             "Color(hue:", "Color(white:", "Color(red:",
                             "Color(.sRGB", "Color(.displayP3"]
                where text.contains(form) {
                    offenders.append("\(relative):\(index + 1) — \(form)")
                }
            }
        }
        #expect(scanned > 40, "the walk must reach the shared code (\(scanned) files)")
        #expect(offenders.isEmpty, """
            A colour VALUE outside `Shared/Theme` is a second token layer. Move it \
            into `VoiceTokens`/`PaletteDerivation`, or a named slot on the tokens.
            \(offenders.joined(separator: "\n"))
            """)
    }
}
