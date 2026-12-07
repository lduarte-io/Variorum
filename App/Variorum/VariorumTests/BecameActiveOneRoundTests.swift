//
//  BecameActiveOneRoundTests.swift
//  VariorumTests
//
//  VX-1110 Unit B, B3 — one became-active round per click into the app (notes/plans/vx-1110/batch-b.md; the
//  brief is notes/plans/fixes/vx-1110-mac-always-syncing.md, "The brief — UNIT B").
//
//  The mechanism (traced, T2 §1 R1): the became-active hook was a SwiftUI `.onReceive` on the MAIN window's
//  content, so every main window carried its own subscription and one click into the app asked for one round per
//  main window — the second landing mid-round as the follow-up. The fix: ONE subscription at the app's scope
//  (`BecameActiveSync`, made once by the app delegate), none in any window.
//
//  RED ON OLD: B3-2 is red on the pre-fix tree (the `.onReceive` sits in `mainWindowContent`); B3-1 names the new
//  type (compile-red there). Mac app suite: built with `xcodebuild build-for-testing`, RUN in the stage window.
//

import AppKit
import Foundation
import SwiftUI
import Testing
@testable import Variorum

@MainActor
@Suite("VX-1110 B3 — one became-active round per click into the app", .serialized, .leftWindowsLetGo)
struct BecameActiveOneRoundTests {
    @MainActor
    private final class Asks {
        var count = 0
    }

    private func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
    }

    /// A real window the size of a main window, hosting a stand-in for its content.
    private func mountMainSizeWindow(_ index: Int) -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(x: 60 + 40 * index, y: 60, width: 1_270, height: 840),
            styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(rootView: Text("main window \(index)").frame(width: 1_270, height: 840))
        hosting.frame = NSRect(x: 0, y: 0, width: 1_270, height: 840)
        window.contentView = hosting
        window.orderFront(nil)
        for _ in 0..<3 {
            hosting.layoutSubtreeIfNeeded()
            window.displayIfNeeded()
            pump()
        }
        return window
    }

    /// **B3-1.** With two main-size windows standing beside the app-scope subscriber, one `didBecomeActive` asks
    /// for exactly one round; a second activation, one more. (Posted on a private center: the real one would also
    /// reach this host's own app delegate.)
    @Test func oneActivationAsksForOneRoundHoweverManyMainWindowsStand() {
        let center = NotificationCenter()
        let asks = Asks()
        let subscriber = BecameActiveSync(center: center) { asks.count += 1 }
        let windows = [mountMainSizeWindow(0), mountMainSizeWindow(1)]
        defer {
            for window in windows {
                window.contentView = nil
                window.orderOut(nil)
                window.close()
            }
        }

        center.post(name: NSApplication.didBecomeActiveNotification, object: NSApp)
        #expect(asks.count == 1, "one activation, one round — two main windows stand")
        center.post(name: NSApplication.didBecomeActiveNotification, object: NSApp)
        #expect(asks.count == 2, "each activation asks once")
        center.post(name: NSApplication.didResignActiveNotification, object: NSApp)
        #expect(asks.count == 2, "leaving the app asks for nothing")
        withExtendedLifetime(subscriber) {}
    }

    /// **B3-2 — RED ON OLD.** The composition: no scene's content in `VariorumApp.swift` subscribes to the app
    /// becoming active (a main window's content is instantiated once per window); the delegate makes exactly one
    /// `BecameActiveSync`, whose trigger is the services' `triggerSync()`; and no other app file asks for a sync
    /// round on activation.
    @Test func theCompositionHoldsOneAppScopeSubscriptionAndNoneInAnyWindow() throws {
        let app = try Self.code("Variorum/VariorumApp.swift")
        #expect(!app.contains("didBecomeActiveNotification"),
                "no window's content subscribes to the app becoming active")

        let delegate = try Self.code("Variorum/VariorumAppDelegate.swift")
        #expect(delegate.components(separatedBy: "= BecameActiveSync").count - 1 == 1,
                "the delegate makes the one app-scope subscription")
        #expect(delegate.contains("services?.sync.triggerSync()"), "…whose trigger asks the services for a round")

        for file in try Self.swiftFiles(in: ["Variorum", "Shared"]) where file != "Variorum/BecameActiveSync.swift" {
            let code = try Self.code(file)
            guard code.contains("didBecomeActiveNotification") else { continue }
            for door in ["triggerSync", "roundNow", "flush()", ".trigger()"] {
                #expect(!code.contains(door), "\(file) asks for a sync round (\(door)) on activation")
            }
        }
    }

    // MARK: - Source helpers (the `MCPAsksWaitTests` idiom)

    private static var appRoot: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    /// A source file under `App/Variorum/`, comments stripped.
    private static func code(_ relative: String) throws -> String {
        let text = try String(contentsOf: appRoot.appending(path: relative), encoding: .utf8)
        return text.split(separator: "\n", omittingEmptySubsequences: false)
            .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
            .joined(separator: "\n")
    }

    /// Every Swift file under the named folders of `App/Variorum/`, relative to it.
    private static func swiftFiles(in folders: [String]) throws -> [String] {
        var files: [String] = []
        for folder in folders {
            let root = appRoot.appending(path: folder)
            let walker = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)
            while let url = walker?.nextObject() as? URL {
                guard url.pathExtension == "swift" else { continue }
                files.append(folder + "/" + String(url.path.dropFirst(root.path.count + 1)))
            }
        }
        return files
    }
}
