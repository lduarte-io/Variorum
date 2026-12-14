//
//  TakesCalloutGlyphTests.swift
//  VariorumTests
//
//  **VX-783 — a callout's leading glyph on the Takes board is ONE grapheme**
//  (SurfaceContracts › The note: "a callout's leading glyph is one grapheme";
//  her R-13u3-4). Write draws the FIRST grapheme of whatever is stored
//  (`BlockDecor.leadingGlyph`, the rule's one home): the emoji door keeps one
//  grapheme, but a value stored before that guard, or arriving from another
//  device, may hold more.
//
//  THE TRACED MECHANISM (`notes/plans/vx-1170/unit-7-small-finds.md`):
//  `TakesCalloutFrame` drew the stored string whole.
//
//  The pin mounts the real board with four callout blocks — a stored glyph of
//  two graphemes, one grapheme of several scalars, one plain grapheme, and no
//  glyph — and reads what each frame's overlay was handed from the DEBUG
//  oracle `TakesCalloutGlyph`, which landed with this pin so the pre-fix
//  frame reports its drawing too. RED ON OLD by the behavioural revert (the
//  frame drawing the stored string): the two-grapheme block reads "💡★". The
//  other three lines are guards, green on both sides: a single grapheme is
//  drawn whole however many scalars it holds, and a frame with no glyph draws
//  none.
//

import AppKit
import Dependencies
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

#if DEBUG

@MainActor
private func glyphPump(_ seconds: TimeInterval = 0.03) {
    RunLoop.main.run(until: Date().addingTimeInterval(seconds))
}

@MainActor
private func glyphSettle(
    _ window: NSWindow, _ hosting: NSView,
    until predicate: () -> Bool, maxTurns: Int = 60
) async {
    for _ in 0..<maxTurns {
        hosting.layoutSubtreeIfNeeded()
        window.layoutIfNeeded()
        window.displayIfNeeded()
        glyphPump()
        await Task.yield()
        try? await Task.sleep(for: .milliseconds(20))
        if predicate() { return }
    }
}

@MainActor
@Suite("VX-783 — the Takes board draws a callout's glyph as one grapheme", .serialized, .leftWindowsLetGo)
struct TakesCalloutGlyphTests {
    @Test func aStoredGlyphOfTwoGraphemesIsDrawnAsItsFirstOnTheTakesBoard() async throws {
        await HostLaunchSettle.wait()
        let pin = TerminalMetricsPin()
        defer { pin.restore() }
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
        let suiteName = "TakesCalloutGlyph-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }
        try await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 783))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            try ops.setThemeVoice(.terminal)
            try ops.setFanStyle(.stack)
            let post = try ops.createPost(title: "callout glyph fixture")
            // Stored exactly as given — the operation keeps whatever arrives,
            // as a value from before the door's guard or from the phone does.
            let two = try ops.newBlock(in: post.id, text: "Two graphemes stored.")
            try ops.setBlockPresentation(two.block.id, BlockPresentation(color: "violet", emoji: "💡★"))
            let scalars = try ops.newBlock(in: post.id, text: "One grapheme of several scalars.")
            try ops.setBlockPresentation(scalars.block.id, BlockPresentation(color: "blue", emoji: "👍🏽"))
            let one = try ops.newBlock(in: post.id, text: "One plain grapheme.")
            try ops.setBlockPresentation(one.block.id, BlockPresentation(color: "sand", emoji: "★"))
            let none = try ops.newBlock(in: post.id, text: "A frame with no glyph.")
            try ops.setBlockPresentation(none.block.id, BlockPresentation(color: "violet", emoji: nil))

            let model = TakesViewModel(session: session, postID: post.id, defaults: defaults)
            model.adopt(try await db.read { [postID = post.id] in
                try Queries.takesProjection($0, post: postID)
            })
            #expect(model.calloutFrame(two.block.id)?.emoji == "💡★",
                    "fixture: the stored glyph holds two graphemes")
            #expect("💡★".count == 2 && "👍🏽".count == 1,
                    "fixture: the arms are the grapheme counts they name")

            let scope = session.debugProbeScope
            TakesCalloutGlyph.reset(scope)
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: 1200, height: 800),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let hosting = NSHostingView(rootView: TakesBoardView(
                session: session, postID: post.id, model: model))
            hosting.frame = NSRect(x: 0, y: 0, width: 1200, height: 800)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            defer {
                model.teardown()
                window.orderOut(nil)
                window.close()
            }
            await glyphSettle(window, hosting, until: {
                TakesCalloutGlyph.glyph(blockID: two.block.id, in: scope) != nil
                    && TakesCalloutGlyph.glyph(blockID: scalars.block.id, in: scope) != nil
                    && TakesCalloutGlyph.glyph(blockID: one.block.id, in: scope) != nil
            })
            await glyphSettle(window, hosting, until: { false }, maxTurns: 6)

            // THE RULE (red on the pre-fix frame: "💡★").
            #expect(TakesCalloutGlyph.glyph(blockID: two.block.id, in: scope) == "💡",
                    """
                    a stored glyph of two graphemes is drawn as its first, as Write draws it \
                    (drawn: \(TakesCalloutGlyph.glyph(blockID: two.block.id, in: scope) ?? "nothing"))
                    """)
            // THE GUARDS (green on both sides).
            #expect(TakesCalloutGlyph.glyph(blockID: scalars.block.id, in: scope) == "👍🏽",
                    "one grapheme of several scalars is drawn whole")
            #expect(TakesCalloutGlyph.glyph(blockID: one.block.id, in: scope) == "★",
                    "one plain grapheme is drawn as stored")
            #expect(TakesCalloutGlyph.glyph(blockID: none.block.id, in: scope) == nil,
                    "a frame with no glyph draws none")
            #expect(model.calloutFrame(none.block.id) != nil,
                    "…while its frame stands (the guard reads a framed block, not a plain one)")
        }
    }
}

#endif
