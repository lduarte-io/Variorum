//
//  MobileSurfaceWaitsTests.swift
//  VariorumMobileTests
//
//  **The event waits' own pins** (`MobileSurfaceWaits.swift`). A wait returns
//  as soon as its event holds; an event that arrives late is waited for; an
//  event that never comes fails by name at the wait, within the bound; a
//  transition — a UIKit sheet, a UIKit push, a SwiftUI fade, a SwiftUI spring
//  — has ended when a wait over it returns; a write is seen when it changes
//  a value and not when it writes an equal one; a `.bodyWaits` body that
//  reads before its first wait is said by name. Each is shown red against a
//  variant of the wait with the one check that makes it hold taken away
//  (`notes/plans/vx-1324/probes/u1b-waits-probe.swift.txt`).
//

import Foundation
import Observation
import SwiftUI
import Testing
import UIKit

/// The pins' world: a flag, a listing, a line that fades, a line that moves,
/// and a navigation path.
@MainActor
@Observable
final class WaitPinModel {
    var flag = false
    var rows: [Int] = [1, 2]
    var shown = true
    var offset: CGFloat = 0
    var path: [Int] = []
}

struct WaitPinView: View {
    @Bindable var model: WaitPinModel

    var body: some View {
        NavigationStack(path: $model.path) {
            VStack(spacing: 20) {
                Text(model.flag ? "flag up" : "flag down")
                if model.shown {
                    Text("the fading line").transition(.opacity)
                }
                Text("the moving line").offset(x: model.offset)
            }
            .navigationDestination(for: Int.self) { value in
                Text("pushed \(value)")
            }
        }
    }
}

@MainActor
enum WaitPinReads {
    /// Every layer of the window at rest: its presentation where the model
    /// says (a UIKit transition moves the presentation, never the model).
    static func movingLayers(in layer: CALayer) -> [String] {
        var moving: [String] = []
        collect(layer, into: &moving)
        return moving
    }

    private static func collect(_ layer: CALayer, into moving: inout [String]) {
        if let presentation = layer.presentation(),
           presentation.frame != layer.frame || presentation.opacity != layer.opacity {
            moving.append("\(type(of: layer)) \(presentation.frame) → \(layer.frame)")
        }
        for sublayer in layer.sublayers ?? [] { collect(sublayer, into: &moving) }
    }

    static func frame(_ surface: HostedSurface<WaitPinView>, _ label: String) -> CGRect? {
        surface.element(labeled: label)?.accessibilityFrame
    }
}

@MainActor
@Suite("The hosted surfaces' event waits — their own pins", .serialized)
struct MobileSurfaceWaitsTests {
    // MARK: - (a) As soon as the event holds

    @Test func aWaitReturnsAsSoonAsItsEventHolds() async throws {
        let model = WaitPinModel()
        model.flag = true
        try await withHostedSurface(WaitPinView(model: model), mount: .bodyWaits) { surface in
            try await surface.until("the flag drawn", old: 40) {
                surface.visibleLabels.contains("flag up")
            }
            let turns = try #require(surface.waits.made.last?.turns)
            #expect(turns <= 3, "a held event and a held surface take two turns, three at most — took \(turns)")
        }
    }

    // MARK: - (b) A late event is waited for

    @Test func anEventThatArrivesLateIsWaitedFor() async throws {
        let model = WaitPinModel()
        try await withHostedSurface(WaitPinView(model: model), mount: .bodyWaits) { surface in
            let clock = ContinuousClock()
            let start = clock.now
            Task {
                try? await Task.sleep(for: .milliseconds(300))
                model.flag = true
            }
            try await surface.until("the flag drawn, late", old: 40) {
                surface.visibleLabels.contains("flag up")
            }
            let waited = clock.now - start
            #expect(model.flag, "the wait returned on its event")
            #expect(waited >= .milliseconds(300), "the wait waited for the late event (\(waited))")
        }
    }

    // MARK: - (c) An event that never comes fails by name at the wait

    @Test func anEventThatNeverComesFailsByNameAtTheWait() async throws {
        let model = WaitPinModel()
        try await withHostedSurface(WaitPinView(model: model), mount: .bodyWaits) { surface in
            try await surface.until("the tree drawn", old: 20) { surface.visibleLabels.contains("flag down") }
            try await withKnownIssue("the wait expires and says so by name, at the wait") {
                try await surface.until("an event that never comes", old: 1, within: .milliseconds(400)) {
                    false
                }
            } matching: { issue in
                issue.comments.contains {
                    $0.rawValue.contains("WAIT EXPIRED — an event that never comes: not seen within")
                }
            }
        }
    }

    // MARK: - (d) A transition has ended when the wait returns

    /// A UIKit sheet: the event is only "presented"; the wait's animation
    /// check is what holds it until the slide ends.
    @Test func aSheetsSlideHasEndedWhenTheWaitReturns() async throws {
        let model = WaitPinModel()
        try await withHostedSurface(WaitPinView(model: model), mount: .bodyWaits) { surface in
            try await surface.until("the tree drawn", old: 20) { surface.visibleLabels.contains("flag down") }
            let sheet = UIHostingController(rootView: Text("the sheet"))
            surface.host.present(sheet, animated: true)
            try await surface.until("the sheet presented", old: 40) {
                surface.host.presentedViewController === sheet
            }
            #expect(!sheet.isBeingPresented, "the presentation has completed")
            let moving = WaitPinReads.movingLayers(in: surface.window.layer)
            #expect(moving.isEmpty, "nothing still moves: \(moving.prefix(3))")
        }
    }

    /// A push (SwiftUI's stack, UIKit's navigation transition).
    @Test func aPushHasEndedWhenTheWaitReturns() async throws {
        let model = WaitPinModel()
        try await withHostedSurface(WaitPinView(model: model), mount: .bodyWaits) { surface in
            try await surface.until("the tree drawn", old: 20) { surface.visibleLabels.contains("flag down") }
            model.path.append(1)
            try await surface.until("the push", old: 40, settle: .drawn) {
                surface.visibleLabels.contains("pushed 1")
            }
            let moving = WaitPinReads.movingLayers(in: surface.window.layer)
            #expect(moving.isEmpty, "nothing still moves: \(moving.prefix(3))")
        }
    }

    /// A SwiftUI fade of one second: the event (the model's flag) holds at
    /// once, so only `.drawn`'s layer read can hold the wait to the fade's end.
    /// Red here means `.drawn` cannot see SwiftUI's in-process opacity, and the
    /// sites that read after such a fade keep the product's own declared
    /// length as a floor (`until(after:)`).
    @Test func aSwiftUIFadeHasEndedWhenADrawnWaitReturns() async throws {
        let model = WaitPinModel()
        try await withHostedSurface(WaitPinView(model: model), mount: .bodyWaits) { surface in
            try await surface.until("the tree drawn", old: 20) { surface.visibleLabels.contains("the fading line") }
            let clock = ContinuousClock()
            let start = clock.now
            withAnimation(.linear(duration: 1.0)) { model.shown = false }
            try await surface.until("the line faded", old: 60, settle: .drawn) { !model.shown }
            let waited = clock.now - start
            #expect(waited >= .milliseconds(900), "the wait outlasted the 1-s fade (\(waited))")
            #expect(!surface.visibleLabels.contains("the fading line"), "the faded line has left the tree")
        }
    }

    /// A SwiftUI spring: after the wait, nothing the tree or the layers hold
    /// moves any more.
    @Test func aSwiftUISpringHasEndedWhenTheWaitReturns() async throws {
        let model = WaitPinModel()
        try await withHostedSurface(WaitPinView(model: model), mount: .bodyWaits) { surface in
            try await surface.until("the tree drawn", old: 20) { surface.visibleLabels.contains("the moving line") }
            withAnimation(.spring(duration: 0.8)) { model.offset = 120 }
            try await surface.until("the line moved", old: 60) { model.offset == 120 }
            let atReturn = WaitPinReads.frame(surface, "the moving line")
            #expect(WaitPinReads.movingLayers(in: surface.window.layer).isEmpty, "no layer still moves")
            await surface.settle(20)
            #expect(WaitPinReads.frame(surface, "the moving line") == atReturn,
                    "the line stood where the wait returned (\(String(describing: atReturn)))")
        }
    }

    // MARK: - (e) A write is seen when it changes a value, and only then

    /// **A canary on the toolchain.** The `@Observable` setter skips its
    /// notification when an `Equatable` property is set to an equal value, so
    /// a re-read that answers what is drawn is no event a test can wait on.
    /// The day the equal half is red, an equal write has become an event and
    /// the sites kept fixed for want of one can be looked at again.
    @Test func aChangedWriteIsSeenAndAnEqualOneIsNot() {
        let model = WaitPinModel()
        let equal = SurfaceChange.arm { _ = model.rows }
        model.rows = [1, 2]
        #expect(!equal.seen, "an equal write was seen — the toolchain's @Observable now notifies on an equal value")

        let changed = SurfaceChange.arm { _ = model.rows }
        model.rows = [1, 2, 3]
        #expect(changed.seen, "a changed write must be seen")
    }

    // MARK: - (f) The mount's guard

    @Test func aBodyThatReadsBeforeItsMountsWaitIsSaidByName() async throws {
        let model = WaitPinModel()
        try await withKnownIssue("a `.bodyWaits` body read before its first wait") {
            try await withHostedSurface(WaitPinView(model: model), mount: .bodyWaits) { surface in
                _ = surface.visibleLabels
                try await surface.until("the tree drawn", old: 20) { surface.visibleLabels.contains("flag down") }
            }
        } matching: { issue in
            issue.comments.contains { $0.rawValue.contains("READ BEFORE THE MOUNT'S WAIT") }
        }
    }

    // MARK: - `whether`, the road with a fallback

    @Test func whetherAnswersAtTheEventOrAfterItsOldTurns() async throws {
        let model = WaitPinModel()
        model.flag = true
        try await withHostedSurface(WaitPinView(model: model), mount: .bodyWaits) { surface in
            try await surface.until("the tree drawn", old: 20) { surface.visibleLabels.contains("flag up") }
            #expect(await surface.whether("a road that works", old: 30) { surface.visibleLabels.contains("flag up") })
            let clock = ContinuousClock()
            let start = clock.now
            #expect(await surface.whether("a road that does nothing", old: 5) { false } == false)
            #expect(clock.now - start >= .milliseconds(100), "it spent its five old turns (20-ms sleeps each)")
        }
    }
}
