//
//  TakesPreProjectionFaceTests.swift
//  VariorumTests
//
//  VX-792 — a return to Takes must not show the empty-state face ("Nothing
//  here yet — make the first block here, or start writing.") on a full note
//  before its projection arrives (it showed for ~0.3–0.4 s), nor, in margin
//  grid, a header reading "style: stack" meanwhile.
//
//  THE TRACED MECHANISM: the board mounts a BARE model, whose projection is
//  `Queries.TakesProjection()` — no slots, fan style `.stack` — until the
//  observation's first value lands on the view's `.task`, after the first
//  layout. The article drew the empty-state face on `slots.isEmpty` alone, and
//  the header's `style:` menu read `projection.fanStyle`: both spoke the
//  placeholder as if it were the note.
//
//  The ruled face (P-1170-1): before the projection has arrived
//  the board draws the bare page — no empty-state sentence, no placeholder —
//  and the sentence appears only once the projection has said the note holds
//  no block; the header speaks the library's stored fan style from its first
//  frame.
//
//  The pre-projection frames are HELD deterministically: a frame drawn with no
//  main-queue hop lays out and displays the board but cannot run its `.task`
//  (TEXTKIT2 §3, the VX-246 harness fact), so the projection cannot arrive
//  until the pin awaits. The faces are read through the DEBUG oracles
//  (`TakesEmptyStateDoors`, `TakesHeaderFanStyle`) — a SwiftUI label is drawn,
//  not mounted.
//
//  RED ON THE PRE-FIX TREE: the empty-state doors are recorded before the
//  projection, and the header's first spoken style is `.stack`.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-792 — before its projection the Takes board says nothing it has not read (mounted)", .serialized, .leftWindowsLetGo)
struct TakesPreProjectionFaceTests {
    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    /// One frame with NO main-queue hop: SwiftUI lays the board out and draws
    /// it, but the view's `.task` — the projection's observation — cannot run.
    private func drawOnly(_ window: NSWindow, _ hosting: NSView) {
        hosting.layoutSubtreeIfNeeded()
        window.layoutIfNeeded()
        window.displayIfNeeded()
        pump()
    }

    /// One turn of the app's loop, the `.task` included.
    private func turn(_ window: NSWindow, _ hosting: NSView) async {
        drawOnly(window, hosting)
        await Task.yield()
        try? await Task.sleep(for: .milliseconds(20))
    }

    private func withNote(
        blocks: Int, style: FanStyle?,
        _ body: @MainActor (AppSession, String) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 792))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            if let style { try session.operations.setFanStyle(style) }
            let post = try session.operations.createPost(title: "a note returned to")
            for i in 0..<blocks {
                let minted = try session.operations.newBlock(
                    in: post.id, text: "Paragraph \(i + 1) of the note she comes back to.")
                if i % 3 == 0 {
                    let take = try session.operations.branchVariant(minted.block.id, from: minted.variant.id)
                    try session.operations.autosave(
                        take.id, text: "Paragraph \(i + 1), another way.", charDelta: 12)
                }
            }
            try await body(session, post.id)
        }
    }

    /// The host's theme store, started and landed — the app's own posture: the
    /// store runs from launch, so it has the library's settings before any
    /// board mounts.
    private func landedTheme(
        _ session: AppSession, until: @MainActor (Queries.ThemeSettings) -> Bool
    ) async -> (ThemeStore, Task<Void, Never>) {
        let theme = ThemeStore(session: session)
        let observing = Task { await theme.start() }
        let deadline = Date().addingTimeInterval(3)
        while !until(theme.settings), Date() < deadline {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
        }
        return (theme, observing)
    }

    private func mount(
        _ session: AppSession, _ postID: String, _ model: TakesViewModel, _ theme: ThemeStore
    ) -> (NSWindow, NSView) {
        let window = NSWindow(
            contentRect: NSRect(x: 60, y: 60, width: 1100, height: 700),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(
            rootView: TakesBoardView(session: session, postID: postID, model: model).environment(theme))
        hosting.frame = NSRect(x: 0, y: 0, width: 1100, height: 700)
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        return (window, hosting)
    }

    private func close(_ window: NSWindow, _ model: TakesViewModel) {
        window.contentView = nil
        model.teardown()
        window.orderOut(nil)
        window.close()
    }

    /// **A full note in margin grid, returned to:** until its projection lands
    /// the board draws the bare page — the empty-state face never appears —
    /// and its header says "margin grid" from its first frame, never "stack".
    @Test func aFullNoteIsTheBarePageUntilItsProjectionAndItsHeaderSaysTheStoredStyle() async throws {
        try await withNote(blocks: 12, style: .marginGrid) { session, postID in
            let (theme, observing) = await landedTheme(session) { $0.fanStyle == .marginGrid }
            defer { observing.cancel() }
            #expect(theme.settings.fanStyle == .marginGrid,
                    "premise: the host's theme store holds the library's stored style")
            TakesEmptyStateDoors.reset()
            TakesHeaderFanStyle.reset()
            let model = TakesViewModel(session: session, postID: postID)
            let (window, hosting) = mount(session, postID, model, theme)
            defer { close(window, model) }

            // The pre-projection frames, held.
            for _ in 0..<6 { drawOnly(window, hosting) }
            #expect(!model.loaded, "premise: the board is drawn and its projection has not arrived")
            #expect(TakesEmptyStateDoors.rendered.isEmpty,
                    """
                    before its projection the board claims no emptiness — the bare page \
                    (red on the pre-fix tree: \(TakesEmptyStateDoors.rendered) on a 12-block note)
                    """)
            #expect(TakesHeaderFanStyle.shown[postID]?.first == .marginGrid,
                    """
                    the header speaks the stored style from its first frame \
                    (red on the pre-fix tree: \(TakesHeaderFanStyle.shown[postID] ?? []))
                    """)

            // The projection lands.
            let deadline = Date().addingTimeInterval(5)
            repeat { await turn(window, hosting) } while !model.loaded && Date() < deadline
            for _ in 0..<4 { await turn(window, hosting) }
            #expect(model.loaded && model.projection.slots.count == 12,
                    "non-vacuity: the projection arrived with the note's twelve blocks")
            #expect(TakesEmptyStateDoors.rendered.isEmpty,
                    "a note with blocks never showed the empty-state face (\(TakesEmptyStateDoors.rendered))")
            let spoken = TakesHeaderFanStyle.shown[postID] ?? []
            #expect(!spoken.isEmpty && !spoken.contains(.stack) && spoken.last == .marginGrid,
                    "the header never said a style the note is not in (\(spoken))")
        }
    }

    /// **A note that truly holds no block** still says so — once the
    /// projection has said so, and not before. Stack (the unset setting), so
    /// the arriving projection may equal the placeholder field for field: the
    /// face must still follow the projection's arrival itself.
    @Test func aNoteWithNoBlockSaysSoOnceItsProjectionHasArrived() async throws {
        try await withNote(blocks: 0, style: nil) { session, postID in
            let (theme, observing) = await landedTheme(session) { _ in true }
            defer { observing.cancel() }
            TakesEmptyStateDoors.reset()
            TakesHeaderFanStyle.reset()
            let model = TakesViewModel(session: session, postID: postID)
            let (window, hosting) = mount(session, postID, model, theme)
            defer { close(window, model) }

            for _ in 0..<6 { drawOnly(window, hosting) }
            #expect(!model.loaded, "premise: the board is drawn and its projection has not arrived")
            #expect(TakesEmptyStateDoors.rendered.isEmpty,
                    """
                    the empty-state face waits for the projection — nothing is said until something \
                    is known (red on the pre-fix tree: \(TakesEmptyStateDoors.rendered))
                    """)

            let deadline = Date().addingTimeInterval(5)
            repeat { await turn(window, hosting) } while !model.loaded && Date() < deadline
            for _ in 0..<4 { await turn(window, hosting) }
            #expect(model.loaded && model.projection.slots.isEmpty,
                    "non-vacuity: the projection arrived and the note holds no block")
            #expect(TakesEmptyStateDoors.rendered == [.newBlock, .write],
                    "the empty note says so once its projection has (\(TakesEmptyStateDoors.rendered))")
        }
    }
}
