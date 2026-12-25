//
//  PaneVerdictTests.swift
//  VariorumTests
//
//  The one verdict and the one ring, as arithmetic: whether the panes beside
//  the live one wait or draw the read tier never changes how many are live
//  (one, in the key window; none elsewhere), and a board that is held has no
//  live pane and picks its ring up again from what its pane shows.
//

import Foundation
import Testing
import VariorumCore
@testable import Variorum

@Suite("A pane's one verdict, with its neighbours waiting")
struct PaneVerdictTests {
    private static let rows: [[PaneID]] = (1...5).map { count in (0..<count).map { PaneID("pane-\($0)") } }

    @Test func exactlyOnePaneIsLiveAndTheOthersWait() {
        for panes in Self.rows {
            for focused in panes {
                let kinds = panes.map { PaneMount.kind(of: $0, focused: focused, othersWait: true) }
                #expect(kinds.filter { $0 == .live }.count == 1)
                #expect(kinds.filter { $0 == .waiting }.count == panes.count - 1)
                #expect(PaneMount.kind(of: focused, focused: focused, othersWait: true) == .live)
                #expect(PaneMount.liveCount(panes: panes, focused: focused) == 1,
                        "the count answers for either way of keeping the others")
            }
        }
    }

    @Test func aWindowThatIsNotKeyMountsNothingWhateverItKeeps() {
        for wait in [false, true] {
            for pane in [PaneID.primary, PaneID("other")] {
                #expect(PaneMount.kind(
                    of: pane, focused: .primary, windowIsKey: false, othersWait: wait) == .readCheap)
            }
        }
    }

    @Test func aWaitingPaneHoldsItsSurfaceAndIsNotLive() {
        #expect(PaneMount.Kind.live.isLive && PaneMount.Kind.live.mountsSurface)
        #expect(!PaneMount.Kind.waiting.isLive && PaneMount.Kind.waiting.mountsSurface)
        #expect(!PaneMount.Kind.readCheap.isLive && !PaneMount.Kind.readCheap.mountsSurface)
    }

    /// The input is the workspace's own: one window's choice is no other's. A
    /// workspace nobody asked keeps no waiting surface; the app asks for every
    /// window (`ShellRouter.workspace`).
    @MainActor @Test func whetherPanesWaitIsEachWorkspacesOwn() {
        let one = WorkspaceModel(), other = WorkspaceModel()
        for workspace in [one, other] {
            workspace.select(.post("a"))
            workspace.openBeside(.post("b"))
        }
        #expect(one.mount(of: .primary, windowIsKey: true) == .readCheap, "off unless asked for")
        one.keepsWaitingSurfaces = true
        #expect(one.mount(of: .primary, windowIsKey: true) == .waiting)
        #expect(one.mount(of: one.focusedPane, windowIsKey: true) == .live)
        #expect(one.mount(of: .primary, windowIsKey: false) == .readCheap)
        #expect(other.mount(of: .primary, windowIsKey: true) == .readCheap)
    }
}

@Suite("A held board has no live pane, and takes its ring up again")
struct PaneAuthorityHoldTests {
    private static let pane = PaneTextAuthority.PaneKey(columnID: "c", blockID: "b", variantID: "v")
    private static let other = PaneTextAuthority.PaneKey(columnID: "c", blockID: "b2", variantID: "v2")
    /// Every keystroke of hers has landed: the answer an authority is handed.
    private static func landed(_ variantID: String) -> Bool { false }

    private func ringing(showing text: String = "as it stood") -> PaneTextAuthority {
        var authority = PaneTextAuthority()
        authority.focus(Self.pane, showing: text)
        return authority
    }

    @Test func aHeldRingIsRememberedAndNotLive() {
        var authority = ringing()
        authority.hold()
        #expect(!authority.isLive(Self.pane))
        #expect(authority.ring == nil, "nothing here is live")
        #expect(authority.livePane == Self.pane, "and its place is kept")
        authority.release(showing: "as it stood")
        #expect(authority.isLive(Self.pane))
        #expect(!authority.isLive(Self.pane, sealed: true), "a seal still says no by itself")
    }

    /// A click that wakes a pane moves the ring before the verdict arrives.
    @Test func aFocusMadeWhileHeldIsTheOneThatIsLiveAfterwards() {
        var authority = ringing()
        authority.hold()
        #expect(authority.focus(Self.other, showing: "there") == .migrated(from: Self.pane))
        #expect(!authority.isLive(Self.other))
        authority.release(showing: "there")
        #expect(authority.isLive(Self.other) && !authority.isLive(Self.pane))
    }

    /// Her ruling's own bound: a ring ends only when its words are changed under
    /// her typing. A held pane is a read pane — it takes the new words, and the
    /// ring is still there when she comes back.
    @Test func wordsWrittenElsewhereWhileHeldNeverEndTheRing() {
        var authority = ringing()
        authority.hold()
        #expect(authority.settle(isPending: Self.landed, liveIncoming: "changed elsewhere") == nil)
        #expect(!authority.confirmsOutsideWrite(
            Self.pane, storedText: "changed elsewhere", isPending: Self.landed))
        authority.release(showing: "changed elsewhere")
        #expect(authority.isLive(Self.pane))
        #expect(authority.shownText(variantID: "v", storeText: "changed elsewhere") == "changed elsewhere",
                "her next key is built on the words the pane shows, never on the ones it held before")
        #expect(authority.settle(isPending: Self.landed, liveIncoming: "changed elsewhere") == nil)
        #expect(authority.settle(isPending: Self.landed, liveIncoming: "and again") == Self.pane,
                "live again, the rule is the rule")
    }

    /// A write suspected just before the pane stopped being live is not
    /// confirmed against a pane that has since become a read pane.
    @Test func aSuspicionRaisedBeforeTheHoldDoesNotEndItAfterwards() throws {
        var authority = ringing()
        let named = authority.settle(isPending: Self.landed, liveIncoming: "changed elsewhere")
        let suspect = try #require(named)
        authority.hold()
        #expect(!authority.confirmsOutsideWrite(
            suspect, storedText: "changed elsewhere", isPending: Self.landed))
    }

    @Test func releasingWhatIsNotHeldChangesNothing() {
        var authority = ringing()
        authority.bufferEdited(variantID: "v", text: "as she typed it")
        let before = authority
        authority.release(showing: "something else")
        #expect(authority == before)
    }
}
