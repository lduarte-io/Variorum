//
//  LeftWindowsCoverageTests.swift
//  VariorumTests
//
//  `.leftWindowsLetGo` reaches only the suites that carry it, and a test that leaves a window
//  in a suite without it is never let go: its window keeps its content for the rest of the run
//  (`LeftWindowsLetGo.swift`). So the coverage is pinned by a source scan (`LeftWindowsCoverage`):
//  every test in a file that makes a window — itself or through a rig another file declares —
//  sits in a suite that carries the trait, or fails here by name. The scan's own rules are
//  pinned on small sources first, so a scan that stopped seeing windows cannot pass the target.
//
//  The ignored `scratchpad/` folder is not scanned: its throwaway probes never reach a commit.
//

import Foundation
import Testing

@Suite("Every test in a file that makes a window lets go of what it leaves")
struct LeftWindowsCoverageTests {
    /// A suite that must keep a window across its tests, by its qualified name, with why.
    /// Each is let through the scan and listed in the scan's line.
    static let optOuts: [String: String] = [:]

    @Test func everyTestThatCanMakeAWindowSitsInASuiteThatLetsItGo() throws {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let files = LeftWindowsCoverage.sources(in: folder, skipping: ["scratchpad/"])
        try #require(files.count > 500, "premise: the scan reads the target's sources at \(folder.path) (\(files.count) read)")
        let report = LeftWindowsCoverage.scan(files, optOuts: Set(Self.optOuts.keys))
        print("left-windows coverage: \(files.count) files, \(report.windowFiles.count) make a window, "
            + "\(report.helpers.count) helpers, opt-outs \(Self.optOuts.isEmpty ? "none" : Self.optOuts.map { "\($0.key) (\($0.value))" }.sorted().joined(separator: "; "))")
        #expect(report.windowFiles.count > 200, "premise: the scan finds the target's window-making files (\(report.windowFiles.count))")
        #expect(report.unparsed.isEmpty, "the scan could not follow the braces of \(report.unparsed)")
        for name in Self.optOuts.keys.sorted() {
            #expect(report.declaredTypes.contains(name), "the opt-out `\(name)` names no suite of the target")
        }
        #expect(report.uncovered.isEmpty, """
            \(report.uncovered.count) test(s) in files that make a window sit in no suite carrying \
            .\(LeftWindowsCoverage.traitName); put it on \(report.targets.count) suite(s): \
            \(report.targets.prefix(40).map(\.description).joined(separator: "; "))\
            \(report.targets.count > 40 ? " …" : "")
            """)
    }

    // MARK: - The scan's own rules, on small sources

    private static func scan(_ files: [String: String], optOuts: Set<String> = []) -> LeftWindowsCoverage.Report {
        LeftWindowsCoverage.scan(files.sorted { $0.key < $1.key }.map { ($0.key, $0.value) }, optOuts: optOuts)
    }

    private static let makes = "_ = NSWindow(contentRect: .zero, styleMask: [], backing: .buffered, defer: false)"

    @Test func aWindowInASuiteWithoutTheTraitIsNamedAndOneWithItIsNot() {
        let report = Self.scan([
            "A.swift": "@Suite(\"a\", .serialized) struct ATests { @Test func a() { \(Self.makes) } }",
            "B.swift": "@MainActor\n@Suite(\"b\", .serialized, .leftWindowsLetGo)\nstruct BTests {\n  @Test func b() { \(Self.makes) }\n}",
            "C.swift": "struct CTests { @Test func c() { _ = NSPanel.init(contentRect: .zero, styleMask: [], backing: .buffered, defer: false) } }",
        ])
        #expect(report.windowFiles == ["A.swift", "B.swift", "C.swift"])
        #expect(report.uncovered.map(\.test).sorted() == ["a", "c"])
        #expect(report.targets.map(\.description) == ["`ATests` in A.swift", "`CTests` in C.swift"])
    }

    @Test func aWindowNamedOnlyInACommentOrAStringMakesNone() {
        let report = Self.scan([
            "D.swift": #"""
                // NSWindow(contentRect:) is how the others do it
                /* NSPanel( */
                let words = "NSWindow(" + #"NSPanel("#
                let block = """
                    { NSWindow( {
                    """
                struct DTests { @Test func d() { _ = words; _ = block } }
                """#,
        ])
        #expect(report.windowFiles.isEmpty)
        #expect(report.unparsed.isEmpty, "a literal's braces are not code")
    }

    @Test func aRigInAnotherFileReachesTheSuitesThatUseItAndAPrivateOneDoesNot() {
        let report = Self.scan([
            "Rig.swift": "enum SharedRig { static func mount() { \(Self.makes) } }",
            "Uses.swift": "struct UsesTests { @Test func u() { SharedRig.mount() } }",
            "Twice.swift": "func mountTwice() { SharedRig.mount(); SharedRig.mount() }",
            "UsesTwice.swift": "struct UsesTwiceTests { @Test func t() { mountTwice() } }",
            "Own.swift": "private enum LocalRig { static func m() { \(Self.makes) } }\nstruct OwnTests { @Test func o() { LocalRig.m() } }",
            "Namesake.swift": "private enum LocalRig { static func m() {} }\nstruct NamesakeTests { @Test func n() { LocalRig.m() } }",
            "Window.swift": "final class TestWindow: NSWindow {}\nfinal class TestWindowTwo: TestWindow {}",
            "Sub.swift": "struct SubTests { @Test func s() { _ = TestWindowTwo(contentRect: .zero, styleMask: [], backing: .buffered, defer: false) } }",
        ])
        #expect(report.windowFiles == ["Own.swift", "Rig.swift", "Sub.swift", "Twice.swift", "Uses.swift", "UsesTwice.swift"],
                "a rig reaches its users, a rig's users' rigs reach theirs, a private rig stays in its file, and the target's own window classes count")
        #expect(report.uncovered.map(\.test).sorted() == ["o", "s", "t", "u"])
    }

    /// A rig whose window a private maker of its own file makes still reaches the files that
    /// use it; the private maker's name reaches no other file.
    @Test func aRigThatMakesItsWindowThroughAPrivateMakerReachesItsUsers() {
        let report = Self.scan([
            "Rig.swift": "private func make() { \(Self.makes) }\nenum SharedRig { static func mount() { make() } }",
            "Uses.swift": "struct UsesTests { @Test func u() { SharedRig.mount() } }",
            "Namesake.swift": "private func make() {}\nstruct NamesakeTests { @Test func n() { make() } }",
        ])
        #expect(report.windowFiles == ["Rig.swift", "Uses.swift"],
                "the rig reaches its user through its own file's private maker, and the maker's name stays in that file")
        #expect(report.uncovered.map(\.test) == ["u"])
    }

    /// A generic window class is a window class, and so is every class below one; constructing
    /// either, with or without `.init`, makes a window. A generic class that is no window makes
    /// none.
    @Test func aGenericWindowClassAndEveryClassBelowOneMakeAWindow() {
        let report = Self.scan([
            "Classes.swift": "final class GenericWindow<T: Hashable>: NSWindow {}\nfinal class BelowGeneric: GenericWindow<Int> {}\nfinal class Box<T> {}",
            "Generic.swift": "struct GenericTests { @Test func g() { _ = GenericWindow<Int>(contentRect: .zero, styleMask: [], backing: .buffered, defer: false) } }",
            "GenericInit.swift": "struct GenericInitTests { @Test func i() { _ = GenericWindow<[String: Int]>.init(contentRect: .zero, styleMask: [], backing: .buffered, defer: false) } }",
            "Below.swift": "struct BelowTests { @Test func b() { _ = BelowGeneric(contentRect: .zero, styleMask: [], backing: .buffered, defer: false) } }",
            "Boxed.swift": "struct BoxedTests { @Test func x() { _ = Box<Int>() } }",
        ])
        #expect(report.windowFiles == ["Below.swift", "Generic.swift", "GenericInit.swift"],
                "a generic window class and a class below one are window classes; a generic class that is none is not")
        #expect(report.uncovered.map(\.test).sorted() == ["b", "g", "i"])
    }

    /// A top-level `let` or `var` that makes a window — a stored closure, a global initialized
    /// with one — is a rig: every file that names it makes a window. A private one reaches only
    /// its own file, and a binding that makes no window reaches none.
    @Test func aTopLevelBindingThatMakesAWindowReachesTheFilesThatNameIt() {
        let report = Self.scan([
            "Closure.swift": "let makeOne = { \(Self.makes) }",
            "CallsClosure.swift": "struct CallsClosureTests { @Test func c() { makeOne() } }",
            "Global.swift": "var sharedWindow = NSWindow(contentRect: .zero, styleMask: [], backing: .buffered, defer: false)",
            "NamesGlobal.swift": "struct NamesGlobalTests { @Test func n() { _ = sharedWindow } }",
            "Own.swift": "private let makeHere = { \(Self.makes) }\nstruct OwnTests { @Test func o() { makeHere() } }",
            "Namesake.swift": "private let makeHere = { _ = 1 }\nstruct NamesakeTests { @Test func s() { makeHere() } }",
            "Quiet.swift": "let utc = { TimeZone(identifier: \"UTC\")! }\nstruct QuietTests { @Test func q() { _ = utc() } }",
        ])
        #expect(report.windowFiles == ["CallsClosure.swift", "Closure.swift", "Global.swift", "NamesGlobal.swift", "Own.swift"],
                "a binding that makes a window reaches the files that name it; a private one stays in its file")
        #expect(report.uncovered.map(\.test).sorted() == ["c", "n", "o"])
    }

    /// An implicit `.init(…)` makes a window when the code beside it names a window type: a
    /// type annotation `: T =` just before it, or a window initializer's own first label
    /// wherever its type comes from. The same `.init` on another type, or on an expression
    /// (`self.init`), makes none.
    @Test func anInitializerOnAWindowTypeTheCodeBesideItNamesMakesAWindow() {
        let report = Self.scan([
            "Window.swift": "final class TestWindow: NSWindow { convenience init() { self.init(contentRect: .zero, styleMask: [], backing: .buffered, defer: false) } }",
            "Annotated.swift": "struct AnnotatedTests { @Test func a() { let w: NSWindow = .init(contentViewController: NSViewController()); _ = w } }",
            "Optional.swift": "struct OptionalTests { @Test func p() { let w: AppKit.TestWindow? = .init(); _ = w } }",
            "Returned.swift": "func makeWindow() -> NSPanel {\n    return .init(contentRect: .zero, styleMask: [], backing: .buffered, defer: false)\n}",
            "CallsReturned.swift": "struct CallsReturnedTests { @Test func r() { _ = makeWindow() } }",
            "Argument.swift": "struct ArgumentTests { @Test func g() { host(.init(contentRect: .zero, styleMask: [], backing: .buffered, defer: false)) } }",
            "Other.swift": "struct OtherTests { @Test func o() { let r: CGRect = .init(x: 0, y: 0, width: 1, height: 1); let s = NSSize.init(width: 1, height: 1); _ = (r, s) } }",
        ])
        #expect(report.windowFiles == ["Annotated.swift", "Argument.swift", "CallsReturned.swift", "Optional.swift", "Returned.swift"],
                "an implicit initializer on a window type the code beside it names makes a window; on another type it makes none")
        #expect(report.uncovered.map(\.test).sorted() == ["a", "g", "p", "r"])
    }

    @Test func aSuiteAroundTheTestCoversItWhereverItIsDeclared() {
        let report = Self.scan([
            "Outer.swift": "@Suite(.leftWindowsLetGo) struct OuterTests { @Suite struct Inner { @Test func nested() { \(Self.makes) } } }",
            "Declared.swift": "@Suite(.serialized, .leftWindowsLetGo) struct DeclaredTests {}",
            "Extended.swift": "extension DeclaredTests { @Test func extended() { \(Self.makes) } }",
            "Bare.swift": "struct BareTests {}",
            "ExtendsBare.swift": "extension BareTests { @Test func bare() { \(Self.makes) } }",
            "Free.swift": "@Test func free() { \(Self.makes) }\n@Test(.leftWindowsLetGo) func freeCovered() { \(Self.makes) }",
        ])
        #expect(report.uncovered.map(\.test).sorted() == ["bare", "free"])
        #expect(report.targets.map(\.description).sorted() == ["`BareTests` in Bare.swift", "`func free` in Free.swift"],
                "the trait belongs on the extended suite's own declaration")
    }

    @Test func anOptOutLetsItsSuiteThrough() {
        let files = ["Kept.swift": "struct KeptTests { @Test func k() { \(Self.makes) } }"]
        #expect(Self.scan(files).uncovered.count == 1)
        #expect(Self.scan(files, optOuts: ["KeptTests"]).uncovered.isEmpty)
    }
}
