//
//  LeftWindowsLetGo.swift
//  VariorumTests
//
//  THE TEARDOWN EVERY SUITE THAT MAKES A WINDOW CARRIES: `.leftWindowsLetGo`.
//
//  Why it exists (measured; the record is `notes/plans/vx-1261/unit-2-leftovers.md`): a hosted
//  run happens inside one pass of the app's event loop, and the main thread's innermost
//  autorelease pool is not popped while it runs. While a test awaits, AppKit's per-pass window
//  work autoreleases every window of the app into that pool, so a window that existed while its
//  test awaited outlives the test (three awaited yields in the measured cases; fewer was not
//  measured) — closed or not, every reference the test held dropped or not — and keeps its
//  content view, and with it the SwiftUI graph, its models and their
//  `@AppStorage` subscriptions. Those left graphs answer every later change they subscribe to:
//  a standard-defaults write that changes a key they hold, an appearance change. With a few
//  dozen suites' leftovers standing, one such write takes most of a second. A test cannot drain
//  that pool (it is not the test's); it can empty a left window: `contentView = nil` frees the
//  hosting view and all it holds, and the empty shell left in the pool reacts to nothing.
//
//  What it does, once per test function and once per case of a parameterized one: it notes the
//  app's windows before the test, and after it — when the test throws too — it takes every
//  window that did not exist before and whose class is exactly `NSWindow` or `NSPanel` or a
//  class of this test bundle: it ends any sheet still attached to it, orders it out and sets its
//  content to nil. It neither closes nor releases the window itself (the runner's pool keeps the
//  shell), and its own reads run in a pool of their own so they add nothing to the runner's.
//
//  What it never touches: a window that existed when the test began, whoever made it; and every
//  other class of window — SwiftUI's sheets, popovers and scenes, the status-bar and text-input
//  windows, the app's own. So what the APP's windows hold stays exactly as the runner leaves it
//  (the dismissed comments hosts `CommentPanelReleaseTests` reads keep their panels). The sweep
//  records nothing and expects nothing: a test's verdict is its own. The hosted scheme runs one
//  test at a time, which is what makes "new since the test began" the test's own; a test that
//  enters the scope while another test's is open is stopped by name before its body runs
//  (`LeftWindowsLetGo.AnotherTestInside`).
//
//  Its coverage is pinned: `LeftWindowsCoverageTests` fails by name for any test in a file the
//  scan reads as making a window when no suite around it carries the trait. The scan does not see
//  a generic window class, a top-level closure that makes a window or an initializer called on an
//  inferred type (`LeftWindowsCoverage`'s header says why).
//

import AppKit
import Foundation
import Testing
@testable import Variorum

/// `@Suite(…, .leftWindowsLetGo)`. Recursive: a suite's nested suites carry it too, and its
/// scope runs around each test function — around each case of a parameterized one.
struct LeftWindowsLetGo: TestTrait, SuiteTrait, TestScoping {
    var isRecursive: Bool { true }

    /// True in the task running inside one of this trait's scopes and in the tasks it starts,
    /// so a scope opened from inside a running test is that test's own; a second test running
    /// beside it is in no such task.
    @TaskLocal static var inside = false

    /// A test that entered the scope while another test's scope was open.
    struct AnotherTestInside: Error, CustomStringConvertible {
        let entering: String
        let inside: [String]
        var description: String {
            "`.leftWindowsLetGo`: \(entering) entered its scope while \(inside.joined(separator: ", ")) "
                + "was inside one. The trait empties, at a test's end, every window of the test's own "
                + "classes born since the test began, so it holds only while one test runs at a time "
                + "in a host; this test was stopped before its body ran."
        }
    }

    func provideScope(
        for test: Test, testCase: Test.Case?,
        performing function: @concurrent @Sendable () async throws -> Void
    ) async throws {
        let name = String(describing: test.id)
        let nested = Self.inside
        let (before, token) = try await MainActor.run { try LeftWindows.enterScope(name, nested: nested) }
        do {
            try await Self.$inside.withValue(true) { try await function() }
        } catch {
            await MainActor.run { LeftWindows.letGo(bornAfter: before); LeftWindows.leaveScope(token) }
            throw error
        }
        await MainActor.run { LeftWindows.letGo(bornAfter: before); LeftWindows.leaveScope(token) }
    }
}

extension Trait where Self == LeftWindowsLetGo {
    /// Every window of the test's own classes that a test made is emptied when the test ends.
    static var leftWindowsLetGo: Self { Self() }
}

@MainActor
enum LeftWindows {
    /// The test inside each open scope, by the scope's token.
    private static var scopes: [Int: String] = [:]
    private static var lastToken = 0

    /// Opens a scope for `test`: the app's windows now, and the scope's token. A test that
    /// enters from outside every open scope (`nested` false) while one is open is a second
    /// test running beside it, and is refused by name.
    static func enterScope(_ test: String, nested: Bool) throws -> (Set<ObjectIdentifier>, Int) {
        if !nested, !scopes.isEmpty {
            throw LeftWindowsLetGo.AnotherTestInside(
                entering: test, inside: scopes.sorted { $0.key < $1.key }.map(\.value))
        }
        // Each test's world starts with no remembered pane heights: test worlds mint the
        // same take ids (`.incrementing`), so one test's measured panes would otherwise be
        // "remembered" by the next test's first mount (`PaneHeightMemory`).
        if !nested { PaneHeightMemory.forgetAll() }
        lastToken += 1
        scopes[lastToken] = test
        return (snapshot(), lastToken)
    }

    static func leaveScope(_ token: Int) {
        scopes[token] = nil
    }

    /// The app's windows right now, by identity (never a reference: a snapshot keeps nothing
    /// alive). A window freed during the test whose address a new window then takes reads as
    /// old — the safe side: it is left alone.
    static func snapshot() -> Set<ObjectIdentifier> {
        autoreleasepool { Set(NSApp.windows.map(ObjectIdentifier.init)) }
    }

    /// Empties every window born after `before` that a test made.
    static func letGo(bornAfter before: Set<ObjectIdentifier>) {
        autoreleasepool {
            for window in NSApp.windows
            where !before.contains(ObjectIdentifier(window)) && isTestMade(window) {
                endSheets(on: window)
                window.orderOut(nil)
                if window.contentView != nil { window.contentView = nil }
            }
        }
    }

    /// Exactly `NSWindow` or `NSPanel`, or a class this test bundle defines. Read through
    /// `className`, which key-value observing's class swap leaves as the declared class.
    static func isTestMade(_ window: NSWindow) -> Bool {
        isTestMade(className: window.className)
    }

    static func isTestMade(className name: String) -> Bool {
        if name == "NSWindow" || name == "NSPanel" { return true }
        guard let declared = NSClassFromString(name) else { return false }
        return Bundle(for: declared) == testBundle
    }

    private static let testBundle = Bundle(for: LeftWindowsBundleMarker.self)

    /// A sheet still attached (and any sheet of that sheet), ended innermost first.
    private static func endSheets(on window: NSWindow) {
        var chain: [NSWindow] = []
        var parent = window
        while let sheet = parent.attachedSheet, chain.count < 8 {
            chain.append(sheet)
            parent = sheet
        }
        for index in chain.indices.reversed() {
            (index == 0 ? window : chain[index - 1]).endSheet(chain[index])
        }
    }
}

/// Names this test bundle for `LeftWindows.isTestMade`.
private final class LeftWindowsBundleMarker: NSObject {}
