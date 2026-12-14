//
//  MobileSurfaceWaits.swift
//  VariorumMobileTests
//
//  **The hosted surfaces' wait for an EVENT.** A mounted test that settles a
//  fixed count of turns after an act is guessing how long the act takes: a
//  sheet's slide, a push, a store read and its re-render. These waits name
//  the event instead, turn the surface the harness's own way (the 20-ms
//  sleep, the yield, the forced layout pass) until it holds, and then until
//  the surface holds across one more turn with no finite animation in flight
//  — quiet only ever AFTER the event, never in its place. One wall-clock
//  bound, `StoreMoment.bound`; an event not seen within it fails BY NAME at
//  the wait's call site and ends the test there, apart from the claim.
//
//  The verb is `StoreMoment`'s: `StoreMoment.until` waits on the bare main
//  actor, `surface.until` on a mounted surface. `whether` is for a road with
//  a fallback after it; `noWait` stands where no event is needed (a
//  duplicate, or an effect the next line reads synchronously); `expectChange`
//  is armed before an act whose road writes a CHANGED value.
//
//  **What the waits read, and why no product clock is in it.** `.tree` is the
//  visible accessibility tree (each element's label, value, traits and frame,
//  in order) and the presented chain; `.drawn` adds every layer's MODEL frame,
//  opacity and hidden flag. A caret blinks and a spinner turns on animations
//  that repeat forever and leave the model layer alone, so neither is read;
//  the sublayers of a text input are left out of `.drawn` and of the
//  animation check besides, since a caret may also blink on a timer of its
//  own. Anything else an audit reports moving is traced before it is called
//  early.
//
//  **The knobs, read once, off in every ordinary run, passed by no gate,
//  skill or scheme** (each reaches the host only as `TEST_RUNNER_<NAME>` on
//  an explicit command line):
//  · `VARIORUM_PHONE_FIXED_SETTLE=1` — the switch: every wait runs the fixed
//    settle it replaced, and every `.bodyWaits` mount its 20 turns — before
//    and after on one product set;
//  · `VARIORUM_PHONE_WAIT_AUDIT=1` — after every `until`, `whether` and
//    `noWait`, the surface turns on for the site's old turns and an issue is
//    recorded by name at the first turn whose read moved;
//  · `VARIORUM_PHONE_WAIT_STORE_HOLD=<ms>|never` — a wait that names the
//    store its event comes through first holds that store's writer (below);
//  · `VARIORUM_PHONE_WAIT_ANIMATION_SPEED=<speed>` — every mounted window's
//    root layer runs at that speed (0.2 late; 0 never): UIKit's transitions
//    run in this window's Core Animation time and complete only at their
//    animation's end. SwiftUI's in-process animations do not run on it.
//
//  The site-by-site account is `notes/plans/vx-1324/unit-1b-phone-conversion.md`.
//

import Dependencies
import Foundation
import Observation
import SwiftUI
import Testing
import UIKit
import VariorumCore

// MARK: - The vocabulary's words

/// What must hold across one more turn once the event holds.
enum SurfaceSettle: Equatable {
    /// The visible accessibility tree and the presented chain.
    case tree
    /// `.tree`, plus every layer of the window — for a frame or pixel read.
    case drawn
}

/// How a mount settles before its body runs.
enum SurfaceMount: Equatable {
    /// The harness's 20 fixed turns — every caller that names no load.
    case turns
    /// No turns: the body's first act is a wait for its view's own load. A
    /// read before that wait records an issue by name.
    case bodyWaits
}

/// The knobs (the header), read once.
nonisolated enum SurfaceWaitKnobs {
    enum StoreHold: Equatable {
        case late(milliseconds: Int)
        case never
    }

    static let fixedSettle = env("VARIORUM_PHONE_FIXED_SETTLE") == "1"
    static let audit = env("VARIORUM_PHONE_WAIT_AUDIT") == "1"
    static let storeHold: StoreHold? = {
        switch env("VARIORUM_PHONE_WAIT_STORE_HOLD") {
        case nil: return nil
        case "never": return .never
        case let value?: return Int(value).map { .late(milliseconds: $0) }
        }
    }()
    static let animationSpeed: Float? = env("VARIORUM_PHONE_WAIT_ANIMATION_SPEED").flatMap { Float($0) }

    private static func env(_ name: String) -> String? {
        ProcessInfo.processInfo.environment[name]
    }
}

/// **A write seen, armed before the act.** Seen once a property `read`
/// touches is set to a CHANGED value. The toolchain's `@Observable` setter
/// skips its notification when an `Equatable` (or object) property is set to
/// an equal value, so a re-read that answers what is drawn is never seen —
/// a test cannot wait on a write that changes nothing (pinned both ways in
/// `MobileSurfaceWaitsTests`).
final class SurfaceChange: Sendable {
    private let box = LockIsolated(false)

    var seen: Bool { box.value }

    @MainActor
    static func arm(_ read: () -> Void) -> SurfaceChange {
        let change = SurfaceChange()
        withObservationTracking {
            read()
        } onChange: {
            change.box.setValue(true)
        }
        return change
    }
}

// MARK: - What a surface keeps for its waits

/// One surface's waits: the mount's promise, the reads the guard watches,
/// and what its summary line says.
@MainActor
final class SurfaceWaitState {
    var mount: SurfaceMount = .turns
    /// Where the mount was written — the guard's issue and the summary line.
    var mountSite: SourceLocation?
    /// Inside a wait (a predicate's own reads are not "before the wait").
    var depth = 0
    /// The surface is being torn down (its tree check reads freely).
    var closing = false
    /// Every `until` and `whether` called, under the switch too.
    var calls = 0
    /// The waits that returned: their event, seconds and turns.
    var made: [(event: String, seconds: Double, turns: Int)] = []
    var audited = 0
    var moved = 0
    private var guardReported = false

    /// **The mount's guard.** A `.bodyWaits` body promised that its first act
    /// is a wait for its view's own load; a read before any wait reads a tree
    /// whose load may not have landed, so it is said by name, once.
    func noteRead() {
        guard mount == .bodyWaits, depth == 0, calls == 0, !closing, !guardReported,
              let site = mountSite
        else { return }
        guardReported = true
        Issue.record(
            "READ BEFORE THE MOUNT'S WAIT — this mount is `.bodyWaits`, so its body's first act must be a wait for its view's own load",
            sourceLocation: site)
    }

    /// The test's one line, only when it waited at least once.
    func summaryLine() -> String? {
        guard calls > 0 else { return nil }
        let label = mountSite.map { "\($0.fileID):\($0.line)" } ?? "a bare surface"
        if SurfaceWaitKnobs.fixedSettle {
            return "[phone waits] \(label) · \(calls) waits · the fixed settles (the switch)"
        }
        guard !made.isEmpty else { return nil }
        let total = made.reduce(0) { $0 + $1.seconds }
        let turns = made.map(\.turns).sorted()
        let slowest = made.max { $0.seconds < $1.seconds }
        return "[phone waits] \(label) · \(made.count) waits · \(String(format: "%.2f", total)) s"
            + " · turns median \(turns[turns.count / 2]) max \(turns.last ?? 0)"
            + " · slowest \(slowest.map { "\($0.event) \(String(format: "%.3f", $0.seconds)) s" } ?? "—")"
            + (SurfaceWaitKnobs.audit ? " · audited \(audited), moved after the wait \(moved)" : "")
    }

    /// The end of the surface's life: the guard stands down; the line prints.
    func finish() {
        closing = true
        if let line = summaryLine() { print(line) }
    }
}

// MARK: - What a surface offers the waits

@MainActor
protocol WaitedSurface: AnyObject {
    var window: UIWindow { get }
    /// The controller the surface's view is hosted in.
    var waitHost: UIViewController { get }
    /// The view whose accessibility tree is on screen.
    var waitTreeRoot: UIView { get }
    var waits: SurfaceWaitState { get }
    /// The harness's own turns (`settle(1)` is one).
    func settle(_ turns: Int) async
}

extension HostedSurface: WaitedSurface {
    var waitHost: UIViewController { host }

    /// What `visibleElements` walks: a presented sheet's tree, else the root's.
    var waitTreeRoot: UIView {
        if let presented = host.presentedViewController, !(presented is UIAlertController) {
            return presented.view
        }
        return host.view
    }
}

extension SceneHostedSurface: WaitedSurface {
    var waitHost: UIViewController { host }
    /// What `elements` walks.
    var waitTreeRoot: UIView { host.view }
}

// MARK: - The waits

extension WaitedSurface {
    /// **Turns until `landed` holds, then until the surface holds across one
    /// more turn with no finite animation in flight.** `turns` is the fixed
    /// settle this wait replaced: the switch's road and the audit's span.
    /// `store` names the store the event comes through (the store hold's
    /// hook). `floor` is a product's own declared animation length, waited
    /// before anything else where `.drawn` cannot see that animation (said
    /// beside the site). `value` is a model value the next line reads that a
    /// measured geometry feeds, held with the rest.
    func until(
        _ event: String, old turns: Int, settle: SurfaceSettle = .tree,
        through store: AppDatabase? = nil, after floor: Duration? = nil,
        holding value: (() -> AnyHashable)? = nil,
        within bound: Duration = StoreMoment.bound,
        sourceLocation: SourceLocation = #_sourceLocation,
        _ landed: () -> Bool
    ) async throws {
        waits.calls += 1
        if SurfaceWaitKnobs.fixedSettle {
            await self.settle(turns)
            return
        }
        let held = store.flatMap { SurfaceWait.holdTheStore($0, for: event, sourceLocation: sourceLocation) }
        let outcome = await SurfaceWait.run(
            self, event, settle: settle, floor: floor, holding: value,
            limit: .bound(bound), checks: .all, landed)
        let landedInTime = outcome.failure == nil
        try #require(landedInTime, "\(outcome.failure ?? "")", sourceLocation: sourceLocation)
        waits.made.append((event, outcome.seconds, outcome.turns))
        if let held {
            print("[phone waits hold] \(event) · waited \(String(format: "%.3f", outcome.seconds)) s · the store held \(held)")
        }
        if SurfaceWaitKnobs.audit, let read = outcome.read {
            await SurfaceWait.audit(
                self, event, old: turns, settle: settle, holding: value, returned: read,
                sourceLocation: sourceLocation)
        }
    }

    /// **A road with a fallback after it.** True as soon as the event holds
    /// and the surface held; otherwise it spends exactly its old turns, as
    /// the fixed settle did, and answers false. Never fails.
    func whether(
        _ event: String, old turns: Int, settle: SurfaceSettle = .tree,
        sourceLocation: SourceLocation = #_sourceLocation,
        _ landed: () -> Bool
    ) async -> Bool {
        waits.calls += 1
        if SurfaceWaitKnobs.fixedSettle {
            await self.settle(turns)
            return landed()
        }
        let outcome = await SurfaceWait.run(
            self, event, settle: settle, floor: nil, holding: nil,
            limit: .turns(turns), checks: .all, landed)
        guard let read = outcome.read else { return false }
        waits.made.append((event, outcome.seconds, outcome.turns))
        if SurfaceWaitKnobs.audit {
            await SurfaceWait.audit(
                self, event, old: turns, settle: settle, holding: nil, returned: read,
                sourceLocation: sourceLocation)
        }
        return true
    }

    /// **A fixed settle no event needs** — the wait before it covered it, or
    /// the next line reads an effect the act made synchronously. Nothing in
    /// an ordinary run; its old turns under the switch; and under the audit,
    /// the surface watched for those turns like any wait's.
    func noWait(
        old turns: Int, _ reason: String, settle: SurfaceSettle = .tree,
        sourceLocation: SourceLocation = #_sourceLocation
    ) async {
        if SurfaceWaitKnobs.fixedSettle {
            await self.settle(turns)
            return
        }
        guard SurfaceWaitKnobs.audit else { return }
        let now = SurfaceWait.read(self, settle, holding: nil)
        await SurfaceWait.audit(
            self, "no wait (\(reason))", old: turns, settle: settle, holding: nil, returned: now,
            sourceLocation: sourceLocation)
    }

    /// Armed BEFORE an act: seen once a property `read` touches CHANGES.
    func expectChange(_ read: () -> Void) -> SurfaceChange {
        SurfaceChange.arm(read)
    }
}

// MARK: - The machinery

@MainActor
enum SurfaceWait {
    /// What a wait requires. Every call site requires all three; the helper's
    /// own probe takes one away to show each is what makes a wait wait.
    nonisolated struct Checks: OptionSet {
        let rawValue: Int
        static let event = Checks(rawValue: 1)
        static let animations = Checks(rawValue: 2)
        static let quiet = Checks(rawValue: 4)
        static let all: Checks = [.event, .animations, .quiet]
    }

    nonisolated enum Limit {
        /// A wall-clock bound: the event not seen within it is a failure.
        case bound(Duration)
        /// A count of turns: the old settle's, for a road with a fallback.
        case turns(Int)
    }

    /// One turn's read, as a list of lines: equal when every line is.
    nonisolated struct Read: Equatable {
        let lines: [String]

        /// The first line that differs, for a failure's text.
        func difference(to other: Read) -> String {
            let index = zip(lines, other.lines).firstIndex { $0 != $1 } ?? min(lines.count, other.lines.count)
            let before = index < lines.count ? lines[index] : "—"
            let after = index < other.lines.count ? other.lines[index] : "—"
            return "line \(index) of \(lines.count)/\(other.lines.count): \(before) → \(after)"
        }
    }

    nonisolated struct Outcome {
        /// What the wait returned on; nil when it did not land.
        var read: Read?
        var turns: Int
        var seconds: Double
        /// Said when a bound expired; nil otherwise.
        var failure: String?
    }

    static func run(
        _ surface: any WaitedSurface, _ event: String, settle: SurfaceSettle,
        floor: Duration?, holding value: (() -> AnyHashable)?, limit: Limit, checks: Checks,
        _ landed: () -> Bool
    ) async -> Outcome {
        surface.waits.depth += 1
        defer { surface.waits.depth -= 1 }
        let clock = ContinuousClock()
        let start = clock.now
        var previous: Read?
        var turns = 0
        var eventHeld = false
        var inFlight: [String] = []
        while true {
            await surface.settle(1)
            turns += 1
            let now = read(surface, settle, holding: value)
            eventHeld = !checks.contains(.event) || landed()
            inFlight = checks.contains(.animations) ? finiteAnimations(in: surface.window.layer) : []
            let floorPassed = floor.map { clock.now >= start.advanced(by: $0) } ?? true
            if eventHeld && inFlight.isEmpty && floorPassed {
                if !checks.contains(.quiet) || now == previous {
                    return Outcome(read: now, turns: turns, seconds: seconds(since: start, clock), failure: nil)
                }
                previous = now
            } else {
                previous = nil
            }
            switch limit {
            case .turns(let most):
                if turns >= most {
                    return Outcome(read: nil, turns: turns, seconds: seconds(since: start, clock), failure: nil)
                }
            case .bound(let bound):
                if clock.now >= start.advanced(by: bound) {
                    let failure = "WAIT EXPIRED — \(event): not seen within \(bound)"
                        + " — the event held: \(eventHeld ? "yes" : "no");"
                        + " finite animations in flight: \(inFlight.count)"
                        + (inFlight.isEmpty ? "" : " (\(inFlight.prefix(4).joined(separator: ", ")))") + ";"
                        + " presented: \(presentedChain(surface));"
                        + " the surface \(previous == nil ? "had not held" : "held once") over \(turns) turns"
                    return Outcome(read: nil, turns: turns, seconds: seconds(since: start, clock), failure: failure)
                }
            }
        }
    }

    /// The audit: turning on for the site's old turns, an issue by name at
    /// the first turn whose read differs from the one the wait returned on.
    static func audit(
        _ surface: any WaitedSurface, _ event: String, old turns: Int, settle: SurfaceSettle,
        holding value: (() -> AnyHashable)?, returned: Read, sourceLocation: SourceLocation
    ) async {
        surface.waits.audited += 1
        for _ in 0..<max(turns, 1) {
            await surface.settle(1)
            let now = read(surface, settle, holding: value)
            if now != returned {
                surface.waits.moved += 1
                Issue.record(
                    "\(event): MOVED after the wait returned — \(returned.difference(to: now))",
                    sourceLocation: sourceLocation)
                return
            }
        }
    }

    /// The surface as `settle` reads it.
    static func read(_ surface: any WaitedSurface, _ settle: SurfaceSettle, holding value: (() -> AnyHashable)?) -> Read {
        var lines: [String] = []
        for element in HostedSurface<EmptyView>.elements(of: surface.waitTreeRoot) {
            lines.append("\(element.accessibilityLabel ?? "∅") | \(element.accessibilityValue ?? "")"
                + " | \(element.accessibilityTraits.rawValue) | \(element.accessibilityFrame)")
        }
        lines.append("presented: \(presentedChain(surface))")
        if settle == .drawn { layerLines(surface.window.layer, into: &lines) }
        if let value { lines.append("holding: \(value())") }
        return Read(lines: lines)
    }

    /// Each presented controller, its class and whether it is coming or going.
    static func presentedChain(_ surface: any WaitedSurface) -> String {
        var parts: [String] = []
        var controller = surface.waitHost.presentedViewController
        while let next = controller {
            parts.append("\(type(of: next))\(next.isBeingPresented ? " (coming)" : "")\(next.isBeingDismissed ? " (going)" : "")")
            controller = next.presentedViewController
        }
        return parts.isEmpty ? "nothing" : parts.joined(separator: " → ")
    }

    /// A text input's own layers: its caret may blink on a timer of its own.
    private static func isTextInput(_ layer: CALayer) -> Bool {
        guard let view = layer.delegate as? UIView else { return false }
        return view is UITextInput
    }

    private static func layerLines(_ layer: CALayer, into lines: inout [String]) {
        lines.append("\(type(of: layer)) \(layer.frame) \(layer.opacity) \(layer.isHidden)")
        if isTextInput(layer) { return }
        for sublayer in layer.sublayers ?? [] { layerLines(sublayer, into: &lines) }
    }

    /// The window's FINITE animations still running: a sheet's slide, a push,
    /// an alert's own come and go. An animation that repeats forever (a caret,
    /// a spinner) is not one; a finished one kept by `fillMode` is not running.
    static func finiteAnimations(in layer: CALayer) -> [String] {
        var found: [String] = []
        collectFinite(layer, into: &found)
        return found
    }

    private static func collectFinite(_ layer: CALayer, into found: inout [String]) {
        for key in layer.animationKeys() ?? [] {
            if let animation = layer.animation(forKey: key), isRunning(animation, on: layer) {
                found.append("\(key) on \(type(of: layer))")
            }
        }
        if isTextInput(layer) { return }
        for sublayer in layer.sublayers ?? [] { collectFinite(sublayer, into: &found) }
    }

    private static func isRunning(_ animation: CAAnimation, on layer: CALayer) -> Bool {
        let count = animation.repeatCount
        guard count.isFinite, count < Float.greatestFiniteMagnitude,
              animation.repeatDuration.isFinite, animation.duration.isFinite
        else { return false }
        // Core Animation's own default for a duration of 0.
        let once = animation.duration > 0 ? animation.duration : 0.25
        let cycles = count > 0 ? Double(count) : 1
        let total = max(once * cycles * (animation.autoreverses ? 2 : 1), animation.repeatDuration)
        // Not yet committed: its clock starts at the next commit.
        if animation.beginTime == 0 { return true }
        let now = layer.convertTime(CACurrentMediaTime(), from: nil)
        return now < animation.beginTime + total
    }

    /// **The store hold, by construction.** One job holds the store's writer
    /// for the hold's length; the main thread waits until that job holds it,
    /// so no main-actor job — the act's own task, spawned by the activation
    /// or started by a view's `.task` at the mount, which runs only at the
    /// wait's first await — can reach the writer first. Every store job the
    /// act then enqueues queues behind the held one, so its event is late by
    /// the hold (`late`) or never seen within the bound (`never`; the job lets
    /// go two seconds after the bound, by itself). The held-back leg shows the
    /// premise: every held wait waits at least the hold's length. A held wait
    /// that returns sooner is a site whose act reached the store before its
    /// wait began; it is traced, not averaged. Answers what was held, or nil.
    static func holdTheStore(
        _ db: AppDatabase, for event: String, sourceLocation: SourceLocation
    ) -> String? {
        guard let hold = SurfaceWaitKnobs.storeHold else { return nil }
        let seconds: Double
        let said: String
        switch hold {
        case .late(let milliseconds):
            seconds = Double(milliseconds) / 1000
            said = "\(milliseconds) ms"
        case .never:
            seconds = Double(StoreMoment.bound.components.seconds) + 2
            said = "past the bound"
        }
        let entered = DispatchSemaphore(value: 0)
        let release = DispatchSemaphore(value: 0)
        DispatchQueue.global().async {
            _ = try? db.writeWithoutTransaction { _ in
                entered.signal()
                release.wait()
            }
        }
        DispatchQueue.global().asyncAfter(deadline: .now() + seconds) { release.signal() }
        guard entered.wait(timeout: .now() + 2) == .success else {
            Issue.record("the store hold could not take the writer within 2 s — \(event)", sourceLocation: sourceLocation)
            return nil
        }
        return said
    }

    private static func seconds(since start: ContinuousClock.Instant, _ clock: ContinuousClock) -> Double {
        let elapsed = clock.now - start
        return Double(elapsed.components.seconds) + Double(elapsed.components.attoseconds) / 1e18
    }
}
