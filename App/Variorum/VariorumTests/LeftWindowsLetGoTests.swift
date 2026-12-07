//
//  LeftWindowsLetGoTests.swift
//  VariorumTests
//
//  The pins of `.leftWindowsLetGo` (`LeftWindowsLetGo.swift`). The cross-test pins — one test
//  leaves a mount, the next finds it released — are red without the teardown: a window that
//  lived through awaited turns is held by the runner's never-popped main-thread pool, and with
//  it its hosting view and model (measured; `notes/plans/vx-1261/unit-2-leftovers.md`). The rule
//  pins call the sweep directly, so they hold its ownership and class rules on both sides of
//  that revert.
//
//  Only weak references and tags cross from one test to the next: nothing here keeps a window,
//  a view or a model alive on its own.
//

import AppKit
import Foundation
import SwiftUI
import Testing
@testable import Variorum

@MainActor
private final class LeftRecord {
    static let shared = LeftRecord()
    final class Weak { weak var object: AnyObject?; init(_ o: AnyObject?) { object = o } }
    var windows: [String: Weak] = [:]
    var hostings: [String: Weak] = [:]
    var models: [String: Weak] = [:]

    func isReleased(_ tag: String) -> Bool {
        hostings[tag]?.object == nil && models[tag]?.object == nil
    }
    func contentOfLiveWindow(_ tag: String) -> NSView? {
        (windows[tag]?.object as? NSWindow)?.contentView
    }
}

@Observable private final class LeftModel { var n = 0 }

@MainActor private final class LeftFlag { var value = false }

private struct LeftFace: View {
    let model: LeftModel
    var body: some View {
        Text("left \(model.n)").frame(width: 320, height: 160)
    }
}

/// A test-bundle window class (the class rule's third arm).
private final class LeftTestWindow: NSWindow {}

@MainActor
private enum LeftMount {
    /// A window the common way: a hosting view and its model, ordered in, three awaited turns
    /// (so the runner's pool holds it), then ordered out and closed with its content kept.
    /// Returns nothing: every reference ends here but the record's weak ones.
    static func leave(_ tag: String) async {
        let window = NSWindow(
            contentRect: NSRect(x: 80, y: 80, width: 320, height: 160),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let model = LeftModel()
        let hosting = NSHostingView(rootView: LeftFace(model: model))
        hosting.frame = NSRect(x: 0, y: 0, width: 320, height: 160)
        window.contentView = hosting
        window.orderFrontRegardless()
        for _ in 0..<3 {
            model.n += 1
            await HostedEventWait.turn(window, hosting)
        }
        LeftRecord.shared.windows[tag] = .init(window)
        LeftRecord.shared.hostings[tag] = .init(hosting)
        LeftRecord.shared.models[tag] = .init(model)
        window.orderOut(nil)
        window.close()
    }

    enum Kind { case window, panel, testClass }

    /// A plain window made synchronously, off every display, with a plain view as content,
    /// left visible.
    static func plain(_ kind: Kind = .window) -> NSWindow {
        let rect = NSRect(x: -20_000, y: -20_000, width: 200, height: 120)
        let window: NSWindow = switch kind {
        case .window: NSWindow(contentRect: rect, styleMask: [.titled], backing: .buffered, defer: false)
        case .panel: NSPanel(contentRect: rect, styleMask: [.titled], backing: .buffered, defer: false)
        case .testClass: LeftTestWindow(contentRect: rect, styleMask: [.titled], backing: .buffered, defer: false)
        }
        window.isReleasedWhenClosed = false
        window.contentView = NSView(frame: NSRect(x: 0, y: 0, width: 200, height: 120))
        window.orderFrontRegardless()
        return window
    }
}

@MainActor
@Suite("The hosted tests let go of the windows they leave", .serialized, .leftWindowsLetGo)
struct LeftWindowsLetGoTests {
    // MARK: - Across tests: red without the teardown

    /// Leaves a mount the common way. Inside its own test nothing is emptied: the teardown
    /// runs only when the test has ended.
    @Test func aTestLeavesAMountWithItsContent() async {
        await LeftMount.leave("left-by-a-test")
        for _ in 0..<3 { await Task.yield() }
        #expect(!LeftRecord.shared.isReleased("left-by-a-test"),
                "inside its own test the left mount keeps its hosting view and model")
        #expect(LeftRecord.shared.contentOfLiveWindow("left-by-a-test") != nil,
                "inside its own test the left window keeps its content")
    }

    /// The test after it finds that mount released: its hosting view and its model are gone,
    /// and its window, if the runner still holds it, is empty.
    @Test func theNextTestFindsItReleased() throws {
        try #require(LeftRecord.shared.hostings["left-by-a-test"] != nil,
                     "premise: the test that leaves the mount ran first (run the whole suite)")
        #expect(LeftRecord.shared.hostings["left-by-a-test"]?.object == nil,
                "the left window's hosting view was released when the test that left it ended")
        #expect(LeftRecord.shared.models["left-by-a-test"]?.object == nil,
                "the left window's model was released when the test that left it ended")
        #expect(LeftRecord.shared.contentOfLiveWindow("left-by-a-test") == nil,
                "the left window, where the runner still holds it, holds no content")
    }

    /// Each case of a parameterized test is its own test: every other case's mount is released
    /// by the time a case runs, whatever order the cases run in.
    @Test(arguments: [1, 2, 3])
    func eachCaseIsLetGoBeforeTheNext(_ k: Int) async {
        for j in [1, 2, 3] where j != k && LeftRecord.shared.hostings["case-\(j)"] != nil {
            #expect(LeftRecord.shared.isReleased("case-\(j)"),
                    "case \(k): case \(j)'s mount was released when case \(j) ended")
        }
        await LeftMount.leave("case-\(k)")
    }

    // MARK: - The scope itself: when the test throws

    /// The teardown runs when the test throws too, and the error still reaches the runner.
    @Test func aTestThatThrowsIsLetGoAndItsErrorStands() async throws {
        struct Thrown: Error {}
        let test = try #require(Test.current, "premise: a test is running")
        await #expect(throws: Thrown.self, "the scope rethrows the test's own error") {
            try await LeftWindowsLetGo().provideScope(for: test, testCase: Test.Case.current) { @MainActor in
                await LeftMount.leave("left-by-a-throw")
                throw Thrown()
            }
        }
        try #require(LeftRecord.shared.hostings["left-by-a-throw"] != nil,
                     "premise: the throwing body left its mount")
        #expect(LeftRecord.shared.isReleased("left-by-a-throw"),
                "a test that throws has what it left released all the same")
    }

    // MARK: - One test at a time

    /// A test that enters the scope while another test is inside one is stopped by name before
    /// its body runs (either test's sweep would empty the other's windows). A test running beside
    /// this one runs in no task of this test's scope; that task is made here by construction —
    /// `inside` unset — while this test's own scope is open. A scope opened from inside this
    /// test is this test's own, and is let in.
    @Test func aSecondTestEnteringWhileOneIsInsideIsStoppedByName() async throws {
        let test = try #require(Test.current, "premise: a test is running")
        try #require(LeftWindowsLetGo.inside, "premise: this test runs inside the trait's scope")
        let refused = await #expect(throws: LeftWindowsLetGo.AnotherTestInside.self,
                                    "a second test is stopped at the scope's door") {
            try await LeftWindowsLetGo.$inside.withValue(false) {
                try await LeftWindowsLetGo().provideScope(for: test, testCase: nil) {
                    Issue.record("the second test's body ran while another test was inside")
                }
            }
        }
        #expect(refused?.inside == [String(describing: test.id)], "it names the test inside")
        #expect(refused?.description.contains("leftWindowsLetGo") == true, "it names the trait")
        let ran = LeftFlag()
        try await LeftWindowsLetGo().provideScope(for: test, testCase: Test.Case.current) { @MainActor in
            ran.value = true
        }
        #expect(ran.value, "a scope opened from inside the running test is let in")
    }

    // MARK: - The rules: which windows the sweep takes (it is called directly here)

    /// A window that existed when the test began is never touched; a new one is emptied and
    /// ordered out.
    @Test func aWindowThatExistedBeforeIsNeverTouched() {
        let existing = LeftMount.plain()
        let existingContent = existing.contentView
        let before = LeftWindows.snapshot()
        let new = LeftMount.plain()
        LeftWindows.letGo(bornAfter: before)
        #expect(existing.contentView === existingContent && existing.isVisible,
                "a window from before the test keeps its content and stays where it was")
        #expect(new.contentView == nil && !new.isVisible, "a window the test made is emptied and ordered out")
        existing.orderOut(nil)
    }

    /// Exactly NSWindow, NSPanel or a class of this test bundle are the test's; every other
    /// class of window — SwiftUI's scene, sheet and popover windows, the status bar's, the
    /// app's — is not, by name.
    @Test func onlyWindowsOfTheTestsOwnClassesAreTheTests() throws {
        for name in ["SwiftUI.AppKitWindow", "NSStatusBarWindow"] {
            try #require(NSClassFromString(name) != nil, "premise: the host has the \(name) class")
        }
        #expect(LeftWindows.isTestMade(className: "NSWindow"))
        #expect(LeftWindows.isTestMade(className: "NSPanel"))
        #expect(LeftWindows.isTestMade(className: NSStringFromClass(LeftTestWindow.self)),
                "a window class this test bundle defines is the test's")
        for name in ["SwiftUI.AppKitWindow", "NSStatusBarWindow", "_NSPopoverWindow", "NSColorPanel", "NSSavePanel",
                     "NotAClassAnywhere"] {
            #expect(!LeftWindows.isTestMade(className: name), "\(name) is not the test's")
        }
    }

    /// The sweep empties a new NSWindow, NSPanel and test-bundle window, and leaves a new window
    /// of any other class exactly as it was — here a real one: an `NSPopover`'s own window.
    @Test func theSweepTakesOnlyTheTestsOwnClasses() async throws {
        let anchor = LeftMount.plain()
        let before = LeftWindows.snapshot()
        let popover = NSPopover()
        popover.behavior = .applicationDefined
        let controller = NSViewController()
        controller.view = NSView(frame: NSRect(x: 0, y: 0, width: 160, height: 80))
        popover.contentViewController = controller
        popover.show(relativeTo: anchor.contentView!.bounds, of: anchor.contentView!, preferredEdge: .maxY)
        var shown: NSWindow?
        let deadline = Date().addingTimeInterval(HostedEventWait.bound)
        repeat {
            await HostedEventWait.turn(anchor, anchor.contentView!)
            shown = NSApp.windows.first { !before.contains(ObjectIdentifier($0)) && $0.parent === anchor }
        } while shown == nil && Date() < deadline
        let popoverWindow = try #require(shown, "premise: the popover's own window appeared within \(HostedEventWait.bound) s")
        try #require(!LeftWindows.isTestMade(popoverWindow),
                     "premise: the popover's window (\(popoverWindow.className)) is of another class")
        let popoverContent = popoverWindow.contentView
        let plain = LeftMount.plain()
        let panel = LeftMount.plain(.panel)
        let own = LeftMount.plain(.testClass)
        LeftWindows.letGo(bornAfter: before)
        #expect(plain.contentView == nil, "an NSWindow the test made is emptied")
        #expect(panel.contentView == nil, "an NSPanel the test made is emptied")
        #expect(own.contentView == nil, "a window of a class this test bundle defines is emptied")
        #expect(popoverWindow.contentView === popoverContent && popoverWindow.isVisible,
                "a window of another class is left exactly as it was")
        #expect(anchor.contentView != nil, "the window the popover hangs from existed before, and is untouched")
        popover.close()
        anchor.orderOut(nil)
    }

    /// A sheet still attached to a left window is ended before the window is emptied.
    @Test func aSheetStillAttachedIsEnded() async throws {
        let before = LeftWindows.snapshot()
        let parent = LeftMount.plain()
        // Kept for the turns after the sweep, which empties the parent.
        let content = try #require(parent.contentView, "premise: the parent has content")
        let sheet = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 160, height: 80),
                             styleMask: [.titled], backing: .buffered, defer: false)
        sheet.isReleasedWhenClosed = false
        parent.beginSheet(sheet) { _ in }
        // Turns for the sheet's presentation to run; the premise is read after them, by name.
        for _ in 0..<3 { await HostedEventWait.turn(parent, content) }
        try #require(parent.attachedSheet === sheet, "premise: the sheet is attached")
        LeftWindows.letGo(bornAfter: before)
        #expect(parent.contentView == nil && sheet.contentView == nil, "both windows were emptied")
        // AppKit takes the ended sheet off on its own passes: the wait is for that, by name.
        let detached = await HostedEventWait.until(parent, content) { parent.attachedSheet == nil }
        try #require(detached, """
            the wait for the sheet to come off its parent expired: still attached \
            \(Int(HostedEventWait.bound)) s after the sweep
            """)
    }
}
