import Foundation
import MCP
import Testing

@testable import VariorumMCP

// **NO AI ROAD DELETES A TAG** (VX-1328; R-1186-8 — deleting a tag is the
// author's alone, beside Private, Seal and Own, whose columns
// `MCPHersAloneSupport` keeps across every library-edit call). Two nets:
//
// - the SOURCE: no code line of the door (`Sources/VariorumMCP`) or of its
//   operations (`Sources/VariorumCore/Operations/Operations+MCP*.swift`) names
//   what deletes a tag: `deleteTag`, `deleteUnusedTags`, their one body
//   `writeTagDeletion`, and `moveWingContents`;
// - the CATALOG: no declared tool's name pairs a delete with a tag, and every
//   sentence a tool's description or input schema says about deleting a tag
//   says it is the author's.
//
// A guard of an absence, green on both sides by design: the mutations the
// batch record names (a `deleteTag` call written into a door source; a
// description offering "deletes the tag") turn each net red.

/// The repo root, from this file's own path (Tests/VariorumMCPTests/…).
private let repoRoot = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

/// Every string inside a JSON value (keys and values).
private func strings(in json: Any) -> [String] {
    switch json {
    case let text as String: return [text]
    case let array as [Any]: return array.flatMap(strings(in:))
    case let object as [String: Any]: return object.keys.map { $0 } + object.values.flatMap(strings(in:))
    default: return []
    }
}

@Suite("VX-1328 — no AI road deletes a tag")
struct MCPTagDeletionHersAloneTests {
    /// What deletes a tag: the two acts and the delete's one body
    /// (`Operations+Tag.swift`), and Move Everything, which retires a wing's
    /// whole vocabulary (`Operations+WingBookMove.swift`; hers by MCPSpec).
    static let deletingActs = ["deleteTag", "deleteUnusedTags", "writeTagDeletion", "moveWingContents"]

    /// The door's sources and its operations' files.
    static func doorSources() throws -> [URL] {
        let door = repoRoot.appendingPathComponent("Sources/VariorumMCP")
        let operations = repoRoot.appendingPathComponent("Sources/VariorumCore/Operations")
        let walker = try #require(FileManager.default.enumerator(at: door, includingPropertiesForKeys: nil))
        let doorFiles = walker.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
        let opsFiles = try FileManager.default.contentsOfDirectory(at: operations, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.hasPrefix("Operations+MCP") && $0.pathExtension == "swift" }
        return doorFiles + opsFiles
    }

    /// The code lines (comments left out) of `source` that name `act` as a
    /// whole word. The boundary is the SIMPLE one (a word character beside a
    /// non-word one): Swift Regex's default follows Unicode word segmentation,
    /// which reads `ops.deleteTag` as ONE word (a `.` between letters does not
    /// break it), so `\b` would never match before a call's name.
    static func namings(of act: String, in source: String) -> [Int] {
        source.components(separatedBy: "\n").enumerated().compactMap { index, line in
            let code = line.components(separatedBy: "//").first ?? ""
            let trimmed = code.trimmingCharacters(in: .whitespaces)
            guard !trimmed.hasPrefix("*"), !trimmed.hasPrefix("///") else { return nil }
            let pattern = (try? Regex("\\b\(act)\\b"))?.wordBoundaryKind(.simple)
            guard let pattern, code.contains(pattern) else { return nil }
            return index + 1
        }
    }

    @Test func noDoorSourceCallsAnActThatDeletesATag() throws {
        let files = try Self.doorSources()
        #expect(files.count > 60, "the walk reads the door's sources and its operations: \(files.count)")
        #expect(files.contains { $0.lastPathComponent == "MCPWriteTools.swift" })
        #expect(files.contains { $0.lastPathComponent == "Operations+MCPCarriage.swift" })
        var found: [String] = []
        for file in files {
            let source = try String(contentsOf: file, encoding: .utf8)
            for act in Self.deletingActs {
                for line in Self.namings(of: act, in: source) { found.append("\(file.lastPathComponent):\(line) \(act)") }
            }
        }
        #expect(found.isEmpty, "an AI road names an act that deletes a tag: \(found)")
    }

    /// The net's own teeth: a code line naming the act is found, a comment is not.
    @Test func theSourceNetFindsACallAndPassesOverAComment() {
        #expect(Self.namings(of: "deleteTag", in: "        try ops.deleteTag(id)") == [1])
        #expect(Self.namings(of: "deleteTag", in: "    /// `deleteTag` is hers alone.\n// deleteTag") == [])
        #expect(Self.namings(of: "deleteTag", in: "let x = deleteTagPlan") == [], "a longer name is another word")
    }

    /// A sentence that offers deleting a tag — a delete word with a tag as its
    /// object.
    static func offersDeletingATag(_ sentence: String) -> Bool {
        sentence.contains(#/(?i)\b(delete|deletes|deleting|purge|purges|purging)\s+(a\s+|the\s+|this\s+|that\s+|its\s+|every\s+|each\s+)?tags?\b/#)
    }

    @Test func noToolOffersToDeleteATag() throws {
        for declaration in MCPToolCatalog.all {
            let words = Set(declaration.name.split(separator: "_").map(String.init))
            #expect(!(words.contains("tag") || words.contains("tags"))
                    || words.isDisjoint(with: ["delete", "purge", "erase", "destroy"]),
                    "\(declaration.name) names a tag's deletion")
            let data = try JSONEncoder().encode(declaration.tool)
            let json = try JSONSerialization.jsonObject(with: data)
            for text in strings(in: json) {
                for sentence in text.components(separatedBy: ". ") where Self.offersDeletingATag(sentence) {
                    #expect(sentence.contains("the author"),
                            "\(declaration.name) speaks of deleting a tag without saying it is the author's: \(sentence)")
                }
            }
        }
        // The net's own teeth.
        #expect(Self.offersDeletingATag("This tool deletes the tag and its lanes."))
        #expect(Self.offersDeletingATag("and deleting a tag is the author's alone"))
        #expect(!Self.offersDeletingATag("Delete a note (the Trash, 30 days)."))
    }
}
