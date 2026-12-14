//
//  SettingsAccentInkTests.swift
//  VariorumTests
//
//  VX-1185 — a selection mark in Settings wears the voice's accent, never
//  the system's. Settings sets `.tint(tokens.accent)` at its root, so the
//  system controls inside it (toggles, checkboxes, pickers) take the voice's
//  accent; but `Color.accentColor` is the APP's accent colour — on macOS the
//  system accent (blue), whatever the voice and whatever `.tint` says — so a
//  ring drawn with it (the palette row's chosen swatch) drew blue in both
//  voices. Settings' own faces read their accent from the voice's tokens.
//
//  THE RULE, walked over the source (the dead-vocabulary pin's form): no
//  code line of a Settings face reads the system accent (`accentColor`,
//  `controlAccentColor`). The faces: every file in `Features/Settings/` and
//  Settings ▸ MCP's (`Features/MCP/MCPPane*.swift`). RED ON OLD:
//  `PaletteSettingsRow.swift`'s chosen-swatch ring.
//

import Foundation
import Testing

@Suite("VX-1185 — Settings' selection marks wear the voice's accent")
struct SettingsAccentInkTests {
    /// `…/App/Variorum/Variorum` (this file's folder's sibling).
    private static var appSources: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumTests
            .deletingLastPathComponent()  // App/Variorum
            .appendingPathComponent("Variorum")
    }

    /// The system accent's spellings (case-sensitive: identifiers).
    static let systemAccent = ["accentColor", "controlAccentColor"]

    /// A line is code (not a comment or a doc line).
    static func isCode(_ line: String) -> Bool {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        return !trimmed.hasPrefix("//") && !trimmed.hasPrefix("*")
    }

    static func readsSystemAccent(_ line: String) -> Bool {
        isCode(line) && systemAccent.contains { line.contains($0) }
    }

    private func settingsFaces() -> [URL] {
        let fm = FileManager.default
        let settings = Self.appSources.appendingPathComponent("Features/Settings")
        let mcp = Self.appSources.appendingPathComponent("Features/MCP")
        let inSettings = (try? fm.contentsOfDirectory(at: settings, includingPropertiesForKeys: nil)) ?? []
        let inMCP = (try? fm.contentsOfDirectory(at: mcp, includingPropertiesForKeys: nil)) ?? []
        return (inSettings + inMCP.filter { $0.lastPathComponent.hasPrefix("MCPPane") })
            .filter { $0.pathExtension == "swift" }
    }

    @Test func noSettingsFaceDrawsASelectionMarkInTheSystemAccent() throws {
        let files = settingsFaces()
        #expect(files.count > 15, "the walk reaches the Settings faces (\(files.count) files)")
        #expect(files.contains { $0.lastPathComponent == "PaletteSettingsRow.swift" },
                "the palette row is among them")
        #expect(files.contains { $0.lastPathComponent == "MCPPane.swift" }, "Settings ▸ MCP is among them")
        var offenders: [String] = []
        for file in files {
            let source = try String(contentsOf: file, encoding: .utf8)
            for (index, line) in source.split(separator: "\n", omittingEmptySubsequences: false).enumerated()
            where Self.readsSystemAccent(String(line)) {
                offenders.append("\(file.lastPathComponent):\(index + 1) — \(line.trimmingCharacters(in: .whitespaces))")
            }
        }
        #expect(offenders.isEmpty, """
            A Settings face reads the system accent (macOS blue, whatever the voice) — draw it from \
            the voice's tokens (`theme.tokens(for:)`, the pane's `tokens`):
            \(offenders.joined(separator: "\n"))
            """)
    }

    /// The matcher fires on the shipped form and spares comments and the
    /// voice's own token.
    @Test func theMatcherFiresOnTheSystemAccentOnly() {
        #expect(Self.readsSystemAccent(".strokeBorder(chosen ? Color.accentColor : .clear, lineWidth: 2)"))
        #expect(Self.readsSystemAccent("let ring = NSColor.controlAccentColor"))
        #expect(!Self.readsSystemAccent("// never `Color.accentColor`, the system's accent"))
        #expect(!Self.readsSystemAccent(".strokeBorder(chosen ? theme.tokens(for: scheme).accent : .clear)"))
    }
}
