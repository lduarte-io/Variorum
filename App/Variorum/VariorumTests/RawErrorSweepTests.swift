//
//  RawErrorSweepTests.swift
//  VariorumTests
//
//  **Every line of the Mac app that can show an error's own text is on a named
//  list, and no other line may** (VX-1362). An error's own text is a Swift
//  case's name with its ids in it, or the store's own words with their SQL:
//  "Refused: sectionNotFound(id: …)", "SQLite error 1: no such table: …". A
//  face says a sentence instead (`OpsRefusalCopy.macPlainWords(for:)`).
//
//  What is looked for, in every Swift file of the Mac app's own folder, comment
//  lines blanked: a line that describes, reflects or interpolates an error or
//  asks for its localized description; and a call of a home of words whose last
//  resort is the error's own text. What each line found is stands in `entries`:
//  the file, the spelling, how many, and its kind. A line no entry allows
//  fails. So does a count that is off, either way: a new line beside a listed
//  one, or an entry whose line has been closed. The kinds that can reach a face
//  belong to VX-1434, which takes its entries off as it closes them.
//
//  NOT SEEN HERE: the callers of a function that wraps one of these homes (the
//  wrapper's own line is what the list names), and text made in the shared
//  sources, which the phone reads too.
//
//  RED ON OLD: `everyRawErrorSiteIsNamed`, by twenty-six issues. Seventeen are
//  the lines that wrote an error's text at the Bookcase's, the book page's, the
//  membership chip's and the import's doors; eight are those doors' calls of
//  `ReadingsViewModel.message`, whose last resort is raw; one is a call of the
//  table in `ShelfViewModel` over its named count.
//

import Foundation
import Testing

@Suite("VX-1362 — every line that can show an error's own text is named")
struct RawErrorSweepTests {

    // MARK: - What is looked for

    /// How a line writes an error's own text, or calls a home that can end in it.
    private enum Spelling: String, CaseIterable, Sendable {
        case described = "String(describing:"
        case reflected = "String(reflecting:"
        case localized = ".localizedDescription"
        case interpolated = "an error inside a string"
        case table = "OpsRefusalCopy.message"
        case deletion = "DeletionRefusal.words / .fallback"
        case versions = "VersionActs.words"
        case books = "ReadingsViewModel.message"
        case tags = "TagsViewModel.message"

        var pattern: String {
            switch self {
            case .described: #"\bString\s*\(\s*describing\s*:"#
            case .reflected: #"\bString\s*\(\s*reflecting\s*:"#
            case .localized: #"\.\s*localizedDescription\b"#
            case .interpolated: #"\\\(\s*(?:error|failure)\s*\)"#
            case .table: #"\bOpsRefusalCopy\s*\.\s*message\b"#
            case .deletion: #"\bDeletionRefusal\s*\.\s*(?:words|fallback)\b"#
            case .versions: #"\bVersionActs\s*\.\s*words\b"#
            case .books: #"\bReadingsViewModel\s*\.\s*message\b"#
            case .tags: #"\bTagsViewModel\s*\.\s*message\b"#
            }
        }
    }

    /// One place in the sources: its line's words, up to the closing bracket of
    /// a call the match opens, whitespace squeezed.
    private struct Site: Sendable {
        let file: String
        let line: Int
        let spelling: Spelling
        let words: String
    }

    /// What a listed line is.
    private enum Kind: String, Sendable {
        // VX-1434 closes these.
        case face = "shows on a face"
        case undrawn = "kept in a model, drawn by no view"
        case passedOn = "passes on a line an export made"
        case rawHome = "calls a home that can end in the error's own text"
        // These stay.
        case wordedCase = "calls such a home with a case that has its sentence"
        case systemReason = "the system's own reason, which the face promises"
        case log = "a log line, or an outcome only a log reads"
        case noError = "no error: a task's key or a type's name"

        /// The ticket that owes the line a sentence.
        var ticket: String? {
            switch self {
            case .face, .undrawn, .passedOn, .rawHome: "VX-1434"
            case .wordedCase, .systemReason, .log, .noError: nil
            }
        }
    }

    private struct Entry: Sendable {
        let file: String
        let spelling: Spelling
        let kind: Kind
        var count = 1
        /// A phrase of the line, where one file holds two kinds of one spelling.
        var holding: String?
    }

    // MARK: - The list

    private static func named(
        _ spelling: Spelling, _ kind: Kind, _ files: KeyValuePairs<String, Int>
    ) -> [Entry] {
        files.map { Entry(file: "\($0.key).swift", spelling: spelling, kind: kind, count: $0.value) }
    }

    private static let groups: [[Entry]] = [
        // Lines that write an error's text.
        named(.described, .face, [
            "BlockTOCView": 4, "BlockTagViews": 2, "BookRowMenu": 3, "CanvasViewModel": 3,
            "CommitsFaceModel": 1, "ExportModel": 3, "FolderView": 1, "LibraryCatalogModel": 4,
            "LibraryCatalogPaging": 1, "LibrarySearchRouting": 1, "LibraryViewModel": 6,
            "LineageFaceModel": 1, "MCPDoor": 1, "PoolPostsView": 3, "PoolSection": 3,
            "ReadingsViewModel": 1, "ReferencesViewModel": 4, "SnippetsSurface": 3,
            "TagsViewModel": 3, "TimelineView": 1, "TrayPanel": 4,
        ]),
        [Entry(file: "ShelfViewModel.swift", spelling: .described, kind: .undrawn, count: 4,
               holding: "lastError = String(describing: error)")],
        named(.described, .undrawn, ["StarsModel": 1]),
        named(.described, .log, [
            "BirthFurnitureSeeders": 4, "CommentsPanel": 2, "JournalSegmentationClearing": 2,
            "ScaleFixture": 1, "ShellActions": 4, "TutorialSeeder": 2,
        ]),
        named(.described, .noError, [
            "BookSettingsSheet": 5, "PageMoveTrace": 1, "SidebarSectionWindow": 1,
        ]),
        named(.reflected, .log, ["OpsRefusalCopy": 1]),
        named(.localized, .systemReason, [
            "DataSafetyModel": 2, "DiffView": 1, "ICloudDriveOffer": 1, "NoteExport": 1,
        ]),
        named(.interpolated, .face, [
            "BlocksAreaView": 1, "CompareBoardView": 2, "EditorViewModel": 5, "MCPPaneCopy": 1,
            "ReadPostViewModel": 2, "TakesViewModel": 2,
        ]),
        [Entry(file: "ShellActions.swift", spelling: .interpolated, kind: .face, count: 3, holding: #"\(error)"#),
         Entry(file: "ShellActions.swift", spelling: .interpolated, kind: .passedOn, count: 2, holding: #"\(failure)"#)],

        // Calls of the operations' table, whose last resort is "Refused: ‹case›"
        // or the error described. `MCPDoor`'s is the wire's hook.
        named(.table, .rawHome, [
            "AppSettingsView": 4, "BlockTOCView": 11, "BookArchived": 2, "BookArrivals": 4,
            "BookFilterBar": 2, "BookIndexEditModel": 1, "BookIndexView": 1, "BookLanes": 2,
            "BookNoteTitleMenu": 2, "BookSettingsSheet": 2, "BookStateDoors": 1,
            "CanvasViewModel": 9, "CommentsPanel": 1, "CompareBoardView": 8, "CopyForAI": 1,
            "DocumentImportCopy": 1, "DuplicateBook": 1, "EditorViewModel": 1, "EntryDateShift": 1,
            "MCPDoor": 1, "MembershipChip": 2, "MembershipChoice": 2, "NoteDuplicate": 1,
            "NoteExport": 1, "PaletteSettingsRow": 1, "PrivateMark": 1, "PrivateMarkView": 2,
            "QuickEntryBar": 1, "QuickNoteView": 1, "ReadingsViewModel": 1, "RuleEditor": 5,
            "ShelfViewModel": 1, "ShellActions": 6, "StarsModel": 2, "TagsViewModel": 1,
            "TakeClipboard": 1, "TakesViewModel": 1, "TrayPanel": 1, "WingsModel+Mac": 1,
        ]),
        worded(.table, [
            "BookRowMenu", "CanvasViewModel", "CompareBoardView", "EditorViewModel",
            "MembershipChoice", "TakesViewModel", "WingDestinationSheet",
        ]),
        [Entry(file: "ReadingsViewModel.swift", spelling: .table, kind: .wordedCase,
               holding: "OpsRefusalCopy.message(for: op)")],

        // Calls of the deletion's and the saved versions' words, whose last
        // resort is "That couldn't be done — ‹case›."
        named(.deletion, .rawHome, [
            "ArchivedView": 1, "CommitsFaceModel": 6, "LibraryViewModel": 1, "LineageFaceModel": 2,
            "NoteDeletion": 2, "NoteVersionsPane": 1, "PoolSection": 2, "RecoveryView": 6,
            "SnippetsSurface": 4, "TrayPanel": 2,
        ]),
        named(.versions, .rawHome, [
            "CompareBoardView": 1, "EditorViewModel": 1, "NoteVersionPage": 1, "NoteVersionsPane": 1,
            "TakesViewModel": 1,
        ]),

        // Calls of the books' and the tags' words, which end in the table's.
        named(.books, .rawHome, ["BookRowMenu": 3, "BookStateDoors": 1, "PoolPostsView": 2]),
        worded(.books, ["BookStateDoors", "BookStructureModel"]),
        named(.tags, .rawHome, [
            "BookCardTags": 2, "LibraryCatalogTagActs": 6, "MastheadTagCluster": 1, "PoolPostsView": 2,
            "QuickEntryBar": 1, "QuickNoteView": 1, "RemoveFromBook": 1, "SnippetsSurface": 1,
            "TagsViewModel": 2,
        ]),
    ]

    /// One call each that hands the home a case written on the spot.
    private static func worded(_ spelling: Spelling, _ files: [String]) -> [Entry] {
        files.map { Entry(file: "\($0).swift", spelling: spelling, kind: .wordedCase, holding: "OperationError.") }
    }

    private static let entries: [Entry] = groups.flatMap { $0 }

    // MARK: - The finder

    /// Every Swift file of the Mac app's own folder, comment lines blanked (line
    /// numbers kept).
    private static func macSources() throws -> [(name: String, text: String)] {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumTests
            .deletingLastPathComponent()  // App/Variorum
            .appendingPathComponent("Variorum", isDirectory: true)
        let walker = try #require(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil))
        var out: [(name: String, text: String)] = []
        for case let file as URL in walker where file.pathExtension == "swift" {
            out.append((file.lastPathComponent, uncommented(try String(contentsOf: file, encoding: .utf8))))
        }
        return out
    }

    private static func uncommented(_ source: String) -> String {
        source.components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces).hasPrefix("//") ? "" : $0 }
            .joined(separator: "\n")
    }

    private static func sites(in files: [(name: String, text: String)]) throws -> [Site] {
        var out: [Site] = []
        for spelling in Spelling.allCases {
            let regex = try NSRegularExpression(pattern: spelling.pattern)
            for file in files {
                let whole = NSRange(file.text.startIndex..., in: file.text)
                for match in regex.matches(in: file.text, range: whole) {
                    let range = try #require(Range(match.range, in: file.text))
                    out.append(Site(
                        file: file.name,
                        line: file.text[..<range.lowerBound].count(where: { $0 == "\n" }) + 1,
                        spelling: spelling,
                        words: words(of: file.text, around: range)))
                }
            }
        }
        return out
    }

    private static func words(of text: String, around range: Range<String.Index>) -> String {
        let start = text[..<range.lowerBound].lastIndex(of: "\n").map { text.index(after: $0) } ?? text.startIndex
        var end = range.upperBound
        if end < text.endIndex, text[end] == "(" {
            var depth = 0
            while end < text.endIndex {
                if text[end] == "(" { depth += 1 }
                if text[end] == ")" { depth -= 1 }
                end = text.index(after: end)
                if depth == 0 { break }
            }
        } else {
            end = text[end...].firstIndex(of: "\n") ?? text.endIndex
        }
        return text[start..<end].split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// The sites no entry allows, and the entries whose count is off. An entry
    /// that holds a phrase is asked before the one for the file's other lines.
    private static func compare(
        _ sites: [Site], with entries: [Entry]
    ) -> (unnamed: [Site], miscounted: [String]) {
        var counts = [Int](repeating: 0, count: entries.count)
        var unnamed: [Site] = []
        for site in sites {
            let its = entries.indices.filter { entries[$0].file == site.file && entries[$0].spelling == site.spelling }
            let phrased = its.first { index in
                guard let phrase = entries[index].holding else { return false }
                return site.words.contains(phrase)
            }
            if let entry = phrased ?? its.first(where: { entries[$0].holding == nil }) {
                counts[entry] += 1
            } else {
                unnamed.append(site)
            }
        }
        let miscounted = entries.indices.filter { counts[$0] != entries[$0].count }.map { index -> String in
            let entry = entries[index]
            return "\(entry.file) has \(counts[index]) of \(entry.spelling.rawValue)"
                + (entry.holding.map { " holding `\($0)`" } ?? "")
                + ", \(entry.count) named (\(entry.kind.rawValue)\(entry.kind.ticket.map { ", \($0)" } ?? ""))"
        }
        return (unnamed, miscounted)
    }

    // MARK: - The pins

    /// **RED ON OLD.**
    @Test func everyRawErrorSiteIsNamed() throws {
        let files = try Self.macSources()
        #expect(files.count > 300, "the walk reaches the Mac app's sources (\(files.count) files)")
        let answer = Self.compare(try Self.sites(in: files), with: Self.entries)
        for site in answer.unnamed {
            Issue.record("""
                \(site.file):\(site.line) can show an error's own text: `\(site.words)`. A face says a \
                sentence: `OpsRefusalCopy.macPlainWords(for:)` for an act, `ReadingsViewModel.plainWords(_:)` \
                where the books' own words come first. A log line or a system's reason goes on the list.
                """)
        }
        for entry in answer.miscounted {
            Issue.record("""
                \(entry). One more is a new line that can show an error's own text; one fewer is a line \
                that was closed, and its entry goes with it.
                """)
        }
    }

    /// The guard: the finder sees every spelling, reads no comment, and a new
    /// line, a second line beside a listed one and a closed line each disagree
    /// with the list.
    @Test func theFinderBites() throws {
        let sample = #"""
            lastError = String(describing: error)
            log.notice("\(String(reflecting: error))")
            note = error.localizedDescription
            status = "Save failed: \(error)"
            status = "Export failed: \( failure )"
            refuse(OpsRefusalCopy.message(for: error))
            refuse(OpsRefusalCopy.message(
                for: OperationError.lockedPost(id: postID)))
            refuse(DeletionRefusal.words(error, act: .delete))
            refuse(DeletionRefusal.fallback(error))
            refuse(VersionActs.words(error, seal: .mac))
            refuse(ReadingsViewModel.message(error))
            apply(wording: TagsViewModel.message)
            // lastError = String(describing: error)
                /// It used to say `OpsRefusalCopy.message(for: error)`.
            refuse(OpsRefusalCopy.macPlainWords(for: error))
            refuse("\(name) couldn't take it: \(reason)")
            """#
        let found = try Self.sites(in: [("Sample.swift", Self.uncommented(sample))])
            .sorted { ($0.line, $0.spelling.rawValue) < ($1.line, $1.spelling.rawValue) }
        #expect(found.map(\.line) == [1, 2, 3, 4, 5, 6, 7, 9, 10, 11, 12, 13])
        #expect(found.map(\.spelling) == [
            .described, .reflected, .localized, .interpolated, .interpolated, .table, .table,
            .deletion, .deletion, .versions, .books, .tags,
        ])
        try #require(found.count == 12)
        #expect(found[6].words == "refuse(OpsRefusalCopy.message( for: OperationError.lockedPost(id: postID))",
                "a call is read to its closing bracket, over the line's end: \(found[6].words)")

        let table = Array(found[5...6])
        let list = [
            Entry(file: "Sample.swift", spelling: .table, kind: .rawHome),
            Entry(file: "Sample.swift", spelling: .table, kind: .wordedCase, holding: "OperationError."),
        ]
        let agreed = Self.compare(table, with: list)
        #expect(agreed.unnamed.isEmpty && agreed.miscounted.isEmpty, "both lines are named, each by its own entry")
        #expect(Self.compare(table + [found[0]], with: list).unnamed.map(\.line) == [1], "a new line is unnamed")
        #expect(Self.compare(table + [table[0]], with: list).miscounted.count == 1, "a second line beside a listed one")
        #expect(Self.compare([table[1]], with: list).miscounted.count == 1, "a closed line's entry")
    }
}
