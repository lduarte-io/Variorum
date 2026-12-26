//
//  WaitingGuardTests.swift
//  VariorumTests
//
//  Two guards of a pane that waits, each by itself: Find's own gate, and the
//  place a surface reads when it is BORN waiting (its window stops being the
//  key one and is key again). Each case here goes red when its one guard is
//  taken out and every other stands — what a pin of the whole pane cannot say,
//  because something else also stops an ordinary Replace, and a page is put
//  back whether or not her caret is.
//

import AppKit
import Foundation
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("Each guard of a waiting pane, by itself", .serialized, .leftWindowsLetGo)
struct WaitingGuardTests {
    /// The ordinary Replace types into the page, and a waiting page takes no
    /// typing. Replace All in Every Take writes the takes themselves, through an
    /// operation: Find's gate is what stands between it and a note that waits.
    @Test func replaceAllInEveryTakeReachesNoTakeOfANoteThatWaits() async throws {
        try await withEditor(seedBlocks: ["The cat sat."]) { h in
            let slot = try #require(try h.storeSlots().first)
            let take = try h.session.operations.branchVariant(slot.blockID, from: try #require(slot.variantID))
            try h.session.operations.autosave(take.id, text: "Another cat.", charDelta: 12)
            try h.reload()
            @MainActor func takes() throws -> [String] {
                try h.database.read { try Queries.blockFan($0, blockID: slot.blockID).map(\.workingText).sorted() }
            }
            /// The finder's own question, with the act armed as its door arms it.
            @MainActor func replaceAllInEveryTake() async {
                h.model.takesScopeArmed = true
                _ = h.textView.shouldReplaceCharactersForFinder(
                    [NSValue(range: NSRange(location: 4, length: 3))], with: ["dog"])
                await h.model.findReplaceTask?.value
            }

            h.model.claims.follow(live: false)
            await replaceAllInEveryTake()
            #expect(try takes() == ["Another cat.", "The cat sat."], "a take was written in a note that waits")
            #expect(h.model.statusMessage == nil, "and nothing is said of it: \(h.model.statusMessage ?? "")")

            h.model.claims.follow(live: true)
            await replaceAllInEveryTake()
            #expect(try takes() == ["Another dog.", "The dog sat."], "the same act, in the live pane")
        }
    }

    /// Her place in a note is read from the active note's current block, which
    /// is not the waiting note's: a surface born waiting reads this run's memory
    /// of its own note instead. Without that the page still comes back (it is
    /// kept apart), and her caret, her ring or her row does not. Only the modes that
    /// arrive on a block: Lenses and Compare take no ring on arriving
    /// (`TakesChoreographer.landingEnabled` is the Takes board's), so they read
    /// nobody's place.
    @Test(arguments: [PostMode.write, .takes, .read, .blocks])
    func aSurfaceBornWaitingStandsWhereSheWasInItsNote(_ mode: PostMode) async throws {
        try await SplitWorld.withStore(voice: .terminal) { session in
            let a = try SplitWorld.seed(session, title: "The first note", mark: "A", count: 24, fanned: true)
            let b = try SplitWorld.seed(session, title: "The second note", mark: "B", count: 24, fanned: true)
            defer { SplitWorld.forget([a, b], session) }
            let registry = WindowRegistry(), router = ShellRouter()
            let (window, hosting) = SplitWorld.mount(
                session: session, router: router, registry: registry, size: SplitFit.laptop.size)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let shell = SplitShell(
                session: session, router: router, window: window, hosting: hosting, fit: .laptop, a: a, b: b)
            try await shell.openSplit()

            // Her place in A: the fourth block, seven letters in.
            await shell.activate(0)
            let mine = a.blocks[3], caret = NSRange(location: a.ranges[3].location + 7, length: 0)
            try #require(shell.editor(in: 0)).setSelectedRange(caret)
            await shell.rest(0.3)
            #expect(session.commandRouter.placeThisRun(in: a.id)?.blockID == mine, "the premise: her place is known")
            if mode != .write { await shell.setMode(mode, in: 0) }
            await shell.activate(1)
            try #require(shell.editor(in: 1)).setSelectedRange(NSRange(location: b.ranges[1].location, length: 0))
            await shell.rest(0.3)

            // Another window has the keyboard, and then this one again.
            let key = try #require(registry.activeWindowID), other = UUID()
            registry.register(other, router: ShellRouter(), kind: .full)
            registry.noteKey(other)
            await shell.wait("no editor in a window that is not key") {
                SplitShell.views(EditorTextView.self, in: hosting).filter { $0.window != nil }.isEmpty
            }
            #if DEBUG
            if mode == .blocks {
                // The record keeps the row a workbench that has left wrote, and
                // another writes only when its own row changes: what is read at the
                // end has to be the word of the one born waiting.
                let record = BlocksWorkbenchOracle.reader(session.debugProbeScope)
                #expect(record.focusedBlockID == mine, "the premise: the workbench she used lit her row")
                record.reset()
            }
            #endif
            registry.noteKey(key)
            await shell.wait("the editor in B again") { shell.editor(in: 1) != nil }
            await shell.rest(1.6)
            #expect(session.commandRouter.activePostID == b.id, "the premise: A's surface was born waiting")

            if mode == .write {
                #expect(shell.editor(in: 0)?.selectedRange() == caret, "waiting, her caret is where she left it")
            }
            await shell.activate(0)
            await shell.rest(0.6)
            switch mode {
            case .write:
                #expect(shell.editor(in: 0)?.selectedRange() == caret)
            case .takes:
                let ring = shell.livePanes(in: 0).first?.identifier?.rawValue ?? "no live pane"
                let hers = try await session.database.read { try Queries.blockFan($0, blockID: mine).map(\.id) }
                #expect(hers.contains { ring.hasSuffix("|\($0)") }, "the ring is on \(ring)")
            #if DEBUG
            case .read:
                #expect(ReadModeOracle.selectedBlockID == mine)
            case .blocks:
                #expect(BlocksWorkbenchOracle.reader(session.debugProbeScope).focusedBlockID == mine)
            #endif
            default:
                Issue.record("no reading for \(mode.rawValue)")
            }
            #expect(session.commandRouter.focusedBlock?.blockID == mine, "and the app says so too")
        }
    }
}
