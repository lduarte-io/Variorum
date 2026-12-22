//
//  LeftWindowsCoverage.swift
//  VariorumTests
//
//  The source scan behind `LeftWindowsCoverageTests`: which files of the hosted target make a
//  window, and which of their tests no suite carrying `.leftWindowsLetGo` encloses. It reads
//  Swift source as bytes with comments and string literals blanked, follows the braces each
//  declaration opens, and compiles or runs nothing.
//
//  A file MAKES A WINDOW when its code calls `NSWindow(` or `NSPanel(`, or the initializer of a
//  window class the target declares (generic or not, and every class below one: `W<Int>(…)`),
//  or an implicit `.init(…)` whose window type the code beside it names — a type annotation
//  `: T =` just before it, or the window initializer's own first label (`contentRect:`,
//  `contentViewController:`) — or when it names a HELPER: a top-level declaration (a type, an
//  extension's type, a global function, or a global `let` or `var` such as a stored closure)
//  whose body, signature or initializer does one of those — followed to a fixed point. A
//  non-private helper reaches every file that names it, so a rig declared in one file reaches
//  every file that uses it; a private one reaches only its own file, where a non-private
//  declaration that calls it becomes a helper in its turn. Every test in such a file is COVERED
//  when the test itself, or a suite around it, carries the trait; a suite named in the scan's
//  opt-outs is let through.
//
//  What the scan does not see: an implicit `.init(…)` whose type only a return type, a
//  parameter or an assignment elsewhere names, called with labels of the class's own
//  (`func make() -> TestWindow { .init() }`); a window made through a metatype or a type alias.
//

import Foundation

enum LeftWindowsCoverage {
    /// The trait's spelling in a suite's or a test's attribute.
    static let traitName = "leftWindowsLetGo"

    /// Where the trait belongs for an uncovered test: the outermost suite around it, in the
    /// file that declares that suite (or the free test function itself).
    struct Target: Hashable, Comparable, CustomStringConvertible {
        let file: String
        let suite: String
        var description: String { "`\(suite)` in \(file)" }
        static func < (a: Target, b: Target) -> Bool { (a.file, a.suite) < (b.file, b.suite) }
    }

    struct Uncovered: Hashable, CustomStringConvertible {
        let file: String
        let test: String
        /// The enclosing types, outermost first; empty for a free test function.
        let chain: [String]
        let target: Target
        var description: String {
            "\(file): `\(test)`" + (chain.isEmpty ? "" : " in `\(chain.joined(separator: "."))`")
                + " — put .\(LeftWindowsCoverage.traitName) on \(target)"
        }
    }

    struct Report {
        var windowFiles: Set<String> = []
        var helpers: Set<String> = []
        var uncovered: [Uncovered] = []
        /// Files whose braces do not balance once comments and literals are blanked.
        var unparsed: [String] = []
        /// Every declared type, by qualified name (the opt-outs must name one).
        var declaredTypes: Set<String> = []
        var targets: [Target] { Set(uncovered.map(\.target)).sorted() }
    }

    // MARK: - Reading a file

    /// The file's bytes with every comment and string literal blanked to spaces (newlines and
    /// byte offsets kept).
    static func code(_ text: String) -> [UInt8] {
        var b = Array(text.utf8)
        let n = b.count
        var i = 0
        func blank(_ from: Int, _ to: Int) {
            var k = from
            while k < to && k < n { if b[k] != 10 { b[k] = 32 }; k += 1 }
        }
        while i < n {
            let c = b[i]
            if c == 47, i + 1 < n, b[i + 1] == 47 {                      // // to the line's end
                var j = i
                while j < n && b[j] != 10 { j += 1 }
                blank(i, j); i = j; continue
            }
            if c == 47, i + 1 < n, b[i + 1] == 42 {                      // /* … */, nested
                var j = i + 2, depth = 1
                while j < n && depth > 0 {
                    if b[j] == 47, j + 1 < n, b[j + 1] == 42 { depth += 1; j += 2; continue }
                    if b[j] == 42, j + 1 < n, b[j + 1] == 47 { depth -= 1; j += 2; continue }
                    j += 1
                }
                blank(i, j); i = j; continue
            }
            if c == 35 || c == 34 {                                       // "…", """…""", #"…"#
                var hashes = 0, j = i
                while j < n && b[j] == 35 { hashes += 1; j += 1 }
                guard j < n, b[j] == 34 else { i = max(j, i + 1); continue }
                let multi = j + 2 < n && b[j + 1] == 34 && b[j + 2] == 34
                let quotes = multi ? 3 : 1
                j += quotes
                func closes(at k: Int) -> Bool {
                    for q in 0..<quotes where k + q >= n || b[k + q] != 34 { return false }
                    for h in 0..<hashes where k + quotes + h >= n || b[k + quotes + h] != 35 { return false }
                    return true
                }
                while j < n {
                    if hashes == 0 && b[j] == 92 { j += 2; continue }     // an escaped character
                    if !multi && b[j] == 10 { break }
                    if closes(at: j) { j += quotes + hashes; break }
                    j += 1
                }
                blank(i, j); i = j; continue
            }
            i += 1
        }
        return b
    }

    static func isIdentStart(_ c: UInt8) -> Bool { (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 95 }
    static func isIdent(_ c: UInt8) -> Bool { isIdentStart(c) || (c >= 48 && c <= 57) }

    struct Decl {
        let kind: String
        let name: String
        let attributes: String
        let isPrivate: Bool
        let qualified: String
    }

    struct Parsed {
        /// For each window-making call or helper name in the file, its top-level declaration
        /// (nil outside any).
        var windowMakers: [Decl?] = []
        var tests: [(name: String, attributes: String, chain: [Decl])] = []
        var types: [Decl] = []
        var balanced = true
    }

    static let modifiers: Set<String> = [
        "private", "fileprivate", "internal", "public", "open", "package", "final", "nonisolated",
        "static", "override", "required", "convenience", "indirect", "mutating", "nonmutating",
        "lazy", "weak", "unowned", "dynamic", "distributed", "consuming", "borrowing",
    ]
    static let typeKinds: Set<String> = ["struct", "class", "enum", "actor", "extension", "protocol"]
    static let notANameAfterClass: Set<String> = ["func", "var", "let", "subscript", "init", "deinit", "case", "typealias"]

    /// One pass over a file's code: the declarations that open braces, every `@Test` with the
    /// types around it, and the window-making calls and helper names.
    static func parse(_ b: [UInt8], windowClasses: Set<String>, helpers: Set<String>) -> Parsed {
        var out = Parsed()
        let n = b.count
        var i = 0
        var stack: [Decl?] = []              // each open brace, with the declaration it opened
        var pendingAttributes: [String] = []
        var pendingPrivate = false
        var pendingDecl: Decl?
        var pendingTest: String?             // a @Test attribute waiting for its `func`
        var previous: UInt8 = 0              // the last non-space byte

        func skipSpace(_ from: Int) -> Int {
            var k = from
            while k < n && (b[k] == 32 || b[k] == 9 || b[k] == 10 || b[k] == 13) { k += 1 }
            return k
        }
        func word(at from: Int, dotted: Bool = false) -> (String, Int) {
            var e = from
            while e < n && (isIdent(b[e]) || (dotted && b[e] == 46)) { e += 1 }
            return (String(decoding: b[from..<e], as: UTF8.self), e)
        }
        func isWindowType(_ name: String) -> Bool {
            name == "NSWindow" || name == "NSPanel" || windowClasses.contains(name)
        }
        /// `<…>` opening at `from`, balanced: the index just past its `>`; nil when what opens
        /// there is no generic argument list.
        func pastGenericArguments(_ from: Int) -> Int? {
            guard from < n, b[from] == 60 else { return nil }
            var depth = 0, k = from
            while k < n && k - from < 300 {
                let x = b[k]
                if x == 45, k + 1 < n, b[k + 1] == 62 { k += 2; continue }         // ->
                if x == 60 { depth += 1 } else if x == 62 { depth -= 1; if depth == 0 { return k + 1 } }
                else if !(isIdent(x) || " \t\n\r.,?![]:()&".utf8.contains(x)) { return nil }
                k += 1
            }
            return nil
        }
        /// The index of the last byte before `from` that is not space (or -1).
        func backOverSpace(_ from: Int) -> Int {
            var k = from
            while k >= 0 && (b[k] == 32 || b[k] == 9 || b[k] == 10 || b[k] == 13) { k -= 1 }
            return k
        }
        /// `.init(` opening at `open`, its dot at `dot`, makes a window when it is an implicit
        /// member (no expression before the dot) and the code beside it names the type: its first
        /// argument label is a window initializer's own, or a type annotation `: T =` stands just
        /// before it naming a window type.
        func impliedWindowInit(dot: Int, open: Int) -> Bool {
            var k = backOverSpace(dot - 1)
            if k >= 0 && isIdent(b[k]) {
                var s = k
                while s > 0 && isIdent(b[s - 1]) { s -= 1 }
                let before = String(decoding: b[s...k], as: UTF8.self)
                guard ["return", "in", "try", "await"].contains(before) else { return false }
            } else if k >= 0 && ")]>?!".utf8.contains(b[k]) {
                return false
            }
            let (label, labelEnd) = word(at: skipSpace(open + 1))
            if ["contentRect", "contentViewController"].contains(label),
               skipSpace(labelEnd) < n, b[skipSpace(labelEnd)] == 58 { return true }
            guard k >= 1, b[k] == 61, !"=!<>+-*/%&|^~".utf8.contains(b[k - 1]) else { return false }
            k = backOverSpace(k - 1)
            if k >= 0 && (b[k] == 63 || b[k] == 33) { k = backOverSpace(k - 1) }   // T? / T!
            if k >= 0 && b[k] == 62 {                                               // T<…>
                var depth = 0
                while k >= 0 {
                    if b[k] == 62 { depth += 1 } else if b[k] == 60 { depth -= 1; if depth == 0 { break } }
                    k -= 1
                }
                k = backOverSpace(k - 1)
            }
            guard k >= 0, isIdent(b[k]) else { return false }
            var s = k
            while s > 0 && isIdent(b[s - 1]) { s -= 1 }
            let type = String(decoding: b[s...k], as: UTF8.self)
            k = backOverSpace(s - 1)
            while k >= 0 && b[k] == 46 {                                            // Module.T
                k = backOverSpace(k - 1)
                while k >= 0 && isIdent(b[k]) { k -= 1 }
                k = backOverSpace(k)
            }
            return k >= 0 && b[k] == 58 && isWindowType(type)
        }

        while i < n {
            let c = b[i]
            if c == 32 || c == 10 || c == 9 || c == 13 { i += 1; continue }
            if c == 64, i + 1 < n, isIdentStart(b[i + 1]) {             // @Attribute(…)
                let (name, nameEnd) = word(at: i + 1, dotted: true)
                var j = nameEnd
                let k = skipSpace(j)
                if k < n && b[k] == 40 {
                    var depth = 0, m = k
                    repeat {
                        if b[m] == 40 { depth += 1 } else if b[m] == 41 { depth -= 1 }
                        m += 1
                    } while m < n && depth > 0
                    j = m
                }
                let text = String(decoding: b[i..<j], as: UTF8.self)
                if name == "Test" { pendingTest = text } else { pendingAttributes.append(text) }
                previous = b[j - 1]
                i = j
                continue
            }
            if isIdentStart(c) {
                let (w, j) = word(at: i)
                let afterDot = previous == 46
                var k = skipSpace(j)
                if !afterDot, isWindowType(w), let past = pastGenericArguments(k) { k = skipSpace(past) }  // W<T>
                var calls = k < n && b[k] == 40
                if !calls, k + 1 < n, b[k] == 46, word(at: k + 1).0 == "init" {      // X.init(
                    let p = skipSpace(k + 5)
                    calls = p < n && b[p] == 40
                }
                let makes = afterDot
                    ? w == "init" && calls && impliedWindowInit(dot: backOverSpace(i - 1), open: k)
                    : (calls && isWindowType(w)) || helpers.contains(w)
                if makes {
                    // Outside every brace, a top-level binding's initializer and a function's
                    // signature belong to that declaration.
                    let writing = pendingDecl.flatMap { ["func", "let", "var"].contains($0.kind) ? $0 : nil }
                    out.windowMakers.append(stack.first ?? writing)
                }
                if !afterDot && modifiers.contains(w) {
                    if w == "private" || w == "fileprivate" { pendingPrivate = true }
                    previous = b[j - 1]
                    i = j
                    continue
                }
                if !afterDot && (typeKinds.contains(w) || (stack.isEmpty && ["func", "let", "var"].contains(w))) {
                    let (name, e) = word(at: k, dotted: w == "extension")
                    if let first = name.utf8.first, isIdentStart(first), !notANameAfterClass.contains(name) {
                        let enclosing = stack.compactMap { $0 }.last
                        let qualified = (w == "extension" || w == "func" || enclosing == nil)
                            ? name : "\(enclosing!.qualified).\(name)"
                        pendingDecl = Decl(kind: w, name: name, attributes: pendingAttributes.joined(separator: " "),
                                           isPrivate: pendingPrivate, qualified: qualified)
                        if w == "func", let test = pendingTest {
                            out.tests.append((name, test, []))
                            pendingTest = nil
                        }
                        pendingAttributes = []
                        pendingPrivate = false
                        previous = b[e - 1]
                        i = e
                        continue
                    }
                }
                if !afterDot && w == "func", let test = pendingTest {
                    out.tests.append((word(at: k).0, test, stack.compactMap { $0 }))
                    pendingTest = nil
                }
                pendingAttributes = []
                pendingPrivate = false
                previous = b[j - 1]
                i = j
                continue
            }
            if c == 123 {                                                // {
                if let d = pendingDecl, typeKinds.contains(d.kind) { out.types.append(d) }
                stack.append(pendingDecl)
                pendingDecl = nil
            } else if c == 125 {                                         // }
                if stack.isEmpty { out.balanced = false } else { stack.removeLast() }
            } else if c == 59 {                                          // ; — no body follows
                pendingDecl = nil
            }
            pendingAttributes = []
            pendingPrivate = false
            previous = c
            i += 1
        }
        if !stack.isEmpty { out.balanced = false }
        return out
    }

    /// "A.B.C" → ["A", "A.B", "A.B.C"].
    static func prefixes(of dotted: String) -> [String] {
        let parts = dotted.split(separator: ".").map(String.init)
        return parts.indices.map { parts[...$0].joined(separator: ".") }
    }

    // MARK: - The whole target

    /// Every Swift source under `folder` (subfolders included) as (path relative to it, text),
    /// except paths that start with one of `skipping`.
    static func sources(in folder: URL, skipping skip: Set<String>) -> [(String, String)] {
        var found: [(String, String)] = []
        guard let walk = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil) else { return [] }
        for case let url as URL in walk where url.pathExtension == "swift" {
            let relative = String(url.standardizedFileURL.path.dropFirst(folder.standardizedFileURL.path.count + 1))
            if skip.contains(where: { relative.hasPrefix($0) }) { continue }
            if let text = try? String(contentsOf: url, encoding: .utf8) { found.append((relative, text)) }
        }
        return found.sorted { $0.0 < $1.0 }
    }

    /// The target's own window classes: every `class X: NSWindow` or `: NSPanel`, and their
    /// subclasses, to a fixed point.
    static func windowClasses(in codes: [[UInt8]]) -> Set<String> {
        let texts = codes.map { String(decoding: $0, as: UTF8.self) }
        var found: Set<String> = []
        var grew = true
        while grew {
            grew = false
            for text in texts {
                var search = text.startIndex
                while let r = text.range(of: "class ", range: search..<text.endIndex) {
                    search = r.upperBound
                    let rest = text[r.upperBound...].prefix(200)
                    let name = rest.prefix { $0.isLetter || $0.isNumber || $0 == "_" }
                    guard !name.isEmpty else { continue }
                    var after = rest.dropFirst(name.count).drop { $0 == " " }
                    if after.first == "<" {                              // class W<T>: NSWindow
                        guard let past = pastGenericParameters(after) else { continue }
                        after = past.drop { $0 == " " }
                    }
                    guard after.first == ":" else { continue }
                    let parent = after.dropFirst().drop { $0 == " " }.prefix { $0.isLetter || $0.isNumber || $0 == "_" }
                    if parent == "NSWindow" || parent == "NSPanel" || found.contains(String(parent)),
                       found.insert(String(name)).inserted { grew = true }
                }
            }
        }
        return found
    }

    /// What follows a balanced `<…>` at the start of `text`; nil when it does not close.
    static func pastGenericParameters(_ text: Substring) -> Substring? {
        var depth = 0
        var previous: Character = " "
        for index in text.indices {
            let ch = text[index]
            if ch == "<" { depth += 1 }
            else if ch == ">" && previous != "-" {
                depth -= 1
                if depth == 0 { return text[text.index(after: index)...] }
            }
            previous = ch
        }
        return nil
    }

    static func scan(_ files: [(String, String)], optOuts: Set<String> = []) -> Report {
        var report = Report()
        let codes = files.map { ($0.0, code($0.1)) }
        let classes = windowClasses(in: codes.map(\.1))
        // The window files and the helpers, to a fixed point. A private window-maker is a
        // helper of its own file only.
        var parsed: [String: Parsed] = [:]
        var fileHelpers: [String: Set<String>] = [:]
        var grew: Bool
        repeat {
            grew = false
            for (name, bytes) in codes {
                let p = parse(bytes, windowClasses: classes,
                              helpers: report.helpers.union(fileHelpers[name, default: []]))
                parsed[name] = p
                if !p.windowMakers.isEmpty, report.windowFiles.insert(name).inserted { grew = true }
                for top in p.windowMakers {
                    guard let top else { continue }
                    let helper = top.kind == "extension" ? prefixes(of: top.name)[0] : top.name
                    if top.isPrivate {
                        if fileHelpers[name, default: []].insert(helper).inserted { grew = true }
                    } else if report.helpers.insert(helper).inserted {
                        grew = true
                    }
                }
            }
        } while grew
        // The suites that carry the trait, by qualified name.
        var carriers: Set<String> = []
        var declaredIn: [String: String] = [:]
        for (name, p) in parsed.sorted(by: { $0.key < $1.key }) {
            if !p.balanced { report.unparsed.append(name) }
            for t in p.types where t.kind != "extension" {
                report.declaredTypes.insert(t.qualified)
                if declaredIn[t.qualified] == nil { declaredIn[t.qualified] = name }
                if t.attributes.contains(traitName) { carriers.insert(t.qualified) }
            }
        }
        for file in report.windowFiles.sorted() {
            guard let p = parsed[file] else { continue }
            for test in p.tests where !test.attributes.contains(traitName) {
                let covered = test.chain.contains { d in
                    d.kind == "extension"
                        ? prefixes(of: d.qualified).contains(where: carriers.contains)
                        : d.attributes.contains(traitName)
                }
                let chain = test.chain.map(\.qualified)
                if covered || chain.contains(where: { prefixes(of: $0).contains(where: optOuts.contains) }) { continue }
                let target: Target
                if let outer = test.chain.first {
                    let suite = outer.kind == "extension" ? prefixes(of: outer.qualified)[0] : outer.qualified
                    target = Target(file: outer.kind == "extension" ? (declaredIn[suite] ?? file) : file, suite: suite)
                } else {
                    target = Target(file: file, suite: "func \(test.name)")
                }
                report.uncovered.append(Uncovered(file: file, test: test.name, chain: chain, target: target))
            }
        }
        return report
    }
}
