import Foundation
import Testing

/// **Nothing in this code base reads SQLite's memory statistics** — the rule that lets
/// `CSQLiteMemoryStatistics` turn them off for the whole process
/// (`Sources/CSQLiteMemoryStatistics/MemoryStatisticsOff.c`). With them off, the interfaces SQLite
/// lists "become non-operational": the counters read zero and the heap limits limit nothing, with
/// no error. So a reader turns them back on in that target first, and this walk refuses one
/// anywhere else.
///
/// What the walk reads: every Swift, C and Objective-C file under `Sources/` and `App/` (the code
/// that ships, and the app's hosted tests), every line that is not a comment. What it looks for:
/// the statistics and heap-limit interfaces, their 32-bit forms, and the two heap-limit pragmas.
/// `sqlite3_db_status` (per-connection pager counters, which the setting leaves working) is not
/// one of them. What it leaves out, and why:
/// - the C target itself — the one place a reader may live, beside the call it would undo;
/// - hidden and `DerivedData` folders — ignored build output, where GRDB's and SQLCipher's own
///   checkouts sit;
/// - `Tests/`, by not walking it: `SQLiteMemoryStatisticsTests` reads the counters ON PURPOSE, to
///   prove them off, and this file names the readers to find them. The positive control runs the
///   same matcher over that test file, so a matcher that stopped seeing readers goes red rather
///   than passing an empty walk.
@Suite("Nothing in the code base reads SQLite's memory statistics (VX-941)")
struct SQLiteMemoryStatisticsSourcePinTests {
    /// `…/Tests/VariorumCoreTests/<this file>` → the repo root.
    private static var repoRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumCoreTests
            .deletingLastPathComponent()  // Tests
            .deletingLastPathComponent()  // repo
    }

    static let roots = ["Sources", "App"]

    /// The readers' one legal home, relative to the repo root.
    static let cTarget = "Sources/CSQLiteMemoryStatistics"

    static let sourceExtensions: Set<String> = ["swift", "c", "h", "m", "mm"]

    /// A reader named in code: SQLite's statistics and heap-limit interfaces, then the pragmas.
    static let reader =
        #"\bsqlite3_(memory_used|memory_highwater|status(64)?|soft_heap_limit(64)?|hard_heap_limit(64)?)\b"#
        + #"|\b(soft|hard)_heap_limit\b"#

    private static func isComment(_ line: Substring) -> Bool {
        let trimmed = line.drop { $0 == " " || $0 == "\t" }
        return trimmed.hasPrefix("//") || trimmed.hasPrefix("*") || trimmed.hasPrefix("/*")
    }

    /// `relative:line` for every non-comment line of `relative` that names a reader.
    private static func readers(in relative: String) throws -> [String] {
        let text = try String(contentsOf: repoRoot.appendingPathComponent(relative), encoding: .utf8)
        // Every alternative of `reader` contains one of these, so a file holding neither cannot
        // match; the expression is compiled per call, so it runs only on files that might.
        guard text.contains("sqlite3_") || text.contains("heap_limit") else { return [] }
        var found: [String] = []
        for (index, line) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated()
        where !isComment(line) && line.range(of: reader, options: .regularExpression) != nil {
            found.append("\(relative):\(index + 1)")
        }
        return found
    }

    /// Every source file the walk reads under `root`, relative to the repo root.
    private static func sourceFiles(under root: String) -> [String] {
        let base = repoRoot.appendingPathComponent(root)
        guard let walker = FileManager.default.enumerator(
            at: base, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles])
        else { return [] }
        var files: [String] = []
        for case let url as URL in walker {
            let relative = root + "/" + String(url.path.dropFirst(base.path.count + 1))
            if (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true {
                if url.lastPathComponent == "DerivedData" || relative == cTarget {
                    walker.skipDescendants()
                }
                continue
            }
            if sourceExtensions.contains(url.pathExtension) { files.append(relative) }
        }
        return files
    }

    /// **No reader under `Sources/` or `App/` outside the C target.**
    @Test func nothingInSourcesOrAppReadsTheStatistics() throws {
        var offenders: [String] = []
        for root in Self.roots {
            let files = Self.sourceFiles(under: root)
            #expect(!files.isEmpty, "non-vacuity: the walk read nothing under \(root)/")
            for file in files { offenders += try Self.readers(in: file) }
        }
        #expect(
            offenders.isEmpty,
            "SQLite's memory statistics are off for the whole process, so these read zero or limit nothing — turn them back on in \(Self.cTarget) first: \(offenders)")
    }

    /// **The positive control: the matcher sees the deliberate reader the walk leaves out.**
    @Test func theMatcherSeesTheDeliberateReader() throws {
        let found = try Self.readers(in: "Tests/VariorumCoreTests/SQLiteMemoryStatisticsTests.swift")
        #expect(!found.isEmpty, "the matcher no longer sees the statistics pin's sqlite3_status64 calls")
    }
}
