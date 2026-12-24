//
//  MobileCaptureBoxTapTests.swift
//  VariorumMobileTests
//
//  **WHAT ONE TAP INTO THE CAPTURE BOX SETS OFF, COUNTED IN PROCESS.** The real
//  shell in a real key window, the box's real field taking the caret, a keyboard
//  stood in, and `MobileTapProbe`'s record of what ran: the shell's body, the
//  closure that builds its three pages, each page's body, the shelf's split, the
//  box's body. The record is `notes/plans/fixes/vm-296-capture-box-lags.md`
//  (§3.4 the road as traced by reading; §10.2 this instrument).
//
//  **ITS COUNTS ARE NOT TO BE USED, AND IT FAILS EVERY TIME IT IS RUN.** A real
//  software keyboard rises beside the stand-in here, in every tap, and its layout
//  passes are counted with the stand-in's. The test hears it (`RealKeyboardEar`)
//  and fails itself on it. The counts that stand are `MobileCaptureBoxTapUITests`',
//  taken with the real keyboard alone. This one is of use again once nothing but
//  the stand-in rises in it.
//
//  **IT RECORDS; IT ASSERTS NO COUNT.** The only assertions keep the instrument
//  honest: every site is alive, the box took the caret, the stand-in reached the
//  layout, no real keyboard rose beside it, every series has a sample for each
//  tap. The counts come out as greppable lines:
//    `VM296-TAP|hosted|<arm>|<series>|n=<runs>|median=…|min=…|max=…|count`
//  and one timeline a run (`VM296-TAP|hosted|<arm>|timeline|…`).
//
//  ## The keyboard is stood in, and what that does not reproduce
//
//  A finger cannot be driven in this host, and the keyboard is meant to be the
//  stand-in alone.
//  · The caret: `becomeFirstResponder()` on the field's own backing text view —
//    UIKit's focus road, which the box's `@FocusState`, its report to the model
//    and the shelf's split all follow (`accessibilityActivate()` answers false on
//    this field — `MobileShelfLayoutTests.focusingTheRealFieldOpensTheBox`).
//  · The keyboard: a bottom safe-area inset on the hosting controller, which
//    shrinks the room the shell's reader sees, and the keyboard's own
//    notifications, which wake the shell's real `MobileKeyboardFloorProbe` — so
//    the shell's two state writes come from where the app's come from, and the
//    `heldKeyboard` seam is not used.
//  · The real keyboard is NOT kept down by it: the simulator's hardware keyboard,
//    attached from inside the test's own process (`attachTheHardwareKeyboard()`),
//    does not stop a focused field from raising the software one.
//  · NOT the keyboard's own region: a screen that ignores the keyboard (Write)
//    would shrink here too, so this stands in for the three roots only. NOT the
//    real gaps: the wait before the rise and its length are the constants below;
//    `MobileCaptureBoxTapUITests` reads the real ones.
//
//  Two arms: the inset arriving AT ONCE, with no frames in it, the arm whose count
//  could be asserted if the stand-in were alone; and ANIMATED over the keyboard's
//  length, which shows whether a body runs once for the change or once for every
//  frame.
//
//  ## Gated
//
//  `TEST_RUNNER_VM296_TAP=1`, alone: it posts keyboard notifications to the whole
//  process and sets the simulator's hardware keyboard, which another suite in the
//  same run would feel. An ordinary run skips it (Swift Testing counts skipped
//  tests in its "N tests passed" line).
//

import Foundation
import SwiftUI
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

private let tapCountsAsked = ProcessInfo.processInfo.environment["VM296_TAP"] != nil

@MainActor
@Suite(
    "VM-296 — what one tap into the capture box sets off (counted, not judged; gated: TEST_RUNNER_VM296_TAP=1)",
    .serialized,
    .enabled(if: tapCountsAsked,
             "posts keyboard notifications to the whole process — set TEST_RUNNER_VM296_TAP=1 and run it alone"))
struct MobileCaptureBoxTapTests {
    private static let runs = 5
    /// What a tap on the shelf can run: no note is open here, so the shell makes
    /// no note's screen.
    private static let sites = MobileTapSite.allCases.filter { $0 != .noteScreen }

    @Test(arguments: StandInKeyboard.Rise.allCases)
    func whatATapSetsOff(rise: StandInKeyboard.Rise) async throws {
        try await withEditorWorld { session, _ in
            try await Self.seed(session)
            StandInKeyboard.attachTheHardwareKeyboard()
            MobileTapProbe.start()
            defer { MobileTapProbe.stop() }

            let router = MobileShellRouter()
            try await withSceneSurface(
                MobileShellView(session: session, services: nil, router: router), dark: false
            ) { surface in
                await surface.settle(60)
                let mounted = await atRest()
                for site in Self.sites {
                    #expect((mounted.totals[site.rawValue] ?? 0) > 0,
                            "\(site.rawValue) never ran as the shell mounted — a dead counter")
                }
                let restingPages = try #require(Self.pagesHeight(mounted), "the pages' height at rest")

                // THE CONTROL: the same shell, nothing touched.
                MobileTapProbe.begin()
                await idle(.seconds(1))
                let untouched = MobileTapProbe.snapshot()
                TapLines.series("hosted", rise.rawValue, "untouched-1s all sites", [Double(untouched.runs.count)])

                let field = try #require(Self.boxField(in: surface.window), "the box's real field is mounted")
                let keyboard = StandInKeyboard(window: surface.window, host: surface.host, rise: rise)
                let real = RealKeyboardEar()

                var taps: [MobileTapSnapshot] = []
                for run in 1...Self.runs {
                    MobileTapProbe.begin()
                    #expect(field.becomeFirstResponder(), "run \(run): the field takes the caret")
                    await idle(StandInKeyboard.announcedAfter)
                    keyboard.announce()
                    await idle(StandInKeyboard.length)
                    keyboard.arrive()
                    let tap = await atRest()
                    taps.append(tap)

                    #expect(router.quickNote.isFocused, "run \(run): the box told the shelf it has the caret")
                    let pages = Self.pagesHeight(tap)
                    #expect((pages ?? restingPages) <= restingPages - 100, """
                        run \(run): the stand-in never reached the layout — the pages' height at rest \(restingPages), \
                        last built at \(String(describing: pages))
                        """)
                    let foot = surface.onScreen("Bookcase")?.accessibilityFrame.maxY
                    TapLines.timeline("hosted", rise.rawValue, run: run, tap,
                                      note: "keyboard top \(keyboard.top), the bar's foot \(foot.map { "\($0)" } ?? "unread")")

                    field.resignFirstResponder()
                    keyboard.leave()
                    _ = await atRest()
                }

                #expect(real.rose == 0, """
                    INCONCLUSIVE: a real keyboard rose \(real.rose) times beside the stand-in — its layout passes are in \
                    these counts too
                    """)
                var short: [String] = []
                @MainActor func series(_ name: String, _ samples: [Double]) {
                    TapLines.series("hosted", rise.rawValue, name, samples)
                    if samples.count < Self.runs { short.append("\(name): \(samples.count) of \(Self.runs)") }
                }
                for site in Self.sites {
                    // A record without the site, or without one of its stages, gives no sample: never a 0
                    // that nothing counted.
                    let counted = taps.filter {
                        $0.counts[site.rawValue]?.count == MobileTapSnapshot.Stage.allCases.count
                    }
                    series("\(site.rawValue) caret-to-rest", counted.map { Double($0.fromCaret(site)) })
                    for stage in MobileTapSnapshot.Stage.allCases {
                        series("\(site.rawValue) \(stage.rawValue)", counted.map { Double($0.count(site, stage)) })
                    }
                }
                #expect(short.isEmpty, "INCONCLUSIVE: series short of their samples — \(short.joined(separator: " · "))")
            }
        }
    }

    // MARK: - The world and the surface

    /// A lived-in library: enough books to reach the shelf's cap, some notes, a
    /// few stars, so each page has rows to build.
    private static func seed(_ session: AppSession) async throws {
        try await session.runner.run { ops in
            for index in 1...12 { _ = try ops.createReading(name: "Volume \(index)", kind: .book) }
            for index in 1...20 {
                let note = try ops.importPost(title: "Note \(index)", text: "A line of note \(index).").container
                if index <= 3 { try ops.setStarred(.post(note.id), starred: true) }
            }
        }
    }

    /// The box's backing text view: SwiftUI draws a wrapping field through a
    /// `UITextView`, and no root holds another.
    private static func boxField(in window: UIWindow) -> UITextView? {
        func walk(_ view: UIView) -> UITextView? {
            if let field = view as? UITextView { return field }
            return view.subviews.lazy.compactMap(walk).first
        }
        return walk(window)
    }

    /// The height the shell last built its pages at.
    private static func pagesHeight(_ snapshot: MobileTapSnapshot) -> Double? {
        snapshot.runs.last { $0.site == MobileTapSite.shellPages.rawValue }?.value
    }

    /// The run loop for a while, untouched: no forced layout, so what is counted
    /// is what the app's own turns do.
    private func idle(_ duration: Duration) async { try? await Task.sleep(for: duration) }

    /// The record once nothing has run for 600 ms (or after 6 s, whose snapshot
    /// then says how recently something did).
    private func atRest() async -> MobileTapSnapshot {
        await idle(.milliseconds(600))
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: .seconds(6))
        while MobileTapProbe.snapshot().quietMS < 600, clock.now < deadline { await idle(.milliseconds(50)) }
        return MobileTapProbe.snapshot()
    }
}

// MARK: - The stand-in

/// A software keyboard's two effects made by hand: the room it takes, and what it
/// announces (the suite's header says what that leaves out).
@MainActor
struct StandInKeyboard {
    nonisolated enum Rise: String, CaseIterable, Sendable {
        case atOnce = "at-once"
        case animated
    }

    /// A phone keyboard with its candidate strip, the home indicator's strip
    /// included.
    static let height: CGFloat = 336
    /// The caret → the announcement, and the announcement → up.
    static let announcedAfter: Duration = .milliseconds(20)
    static let length: Duration = .milliseconds(250)
    /// Marks the stand-in's own posts, so a real keyboard's are told apart.
    nonisolated static let mark = "VM296StandIn"

    let window: UIWindow
    let host: UIViewController
    let rise: Rise

    var top: CGFloat { window.bounds.maxY - Self.height }

    /// Announced: the notifications first, then the room taken, as UIKit does.
    func announce() {
        post(UIResponder.keyboardWillChangeFrameNotification, up: true)
        post(UIResponder.keyboardWillShowNotification, up: true)
        let inset = Self.height - window.safeAreaInsets.bottom
        switch rise {
        case .atOnce:
            host.additionalSafeAreaInsets.bottom = inset
        case .animated:
            // 7: the keyboard's own curve.
            UIView.animate(withDuration: Self.length / .seconds(1), delay: 0, options: .init(rawValue: 7 << 16)) {
                host.additionalSafeAreaInsets.bottom = inset
                host.view.layoutIfNeeded()
            }
        }
    }

    func arrive() {
        post(UIResponder.keyboardDidChangeFrameNotification, up: true)
        post(UIResponder.keyboardDidShowNotification, up: true)
    }

    func leave() {
        post(UIResponder.keyboardWillHideNotification, up: false)
        host.additionalSafeAreaInsets.bottom = 0
        post(UIResponder.keyboardDidHideNotification, up: false)
    }

    private func post(_ name: Notification.Name, up: Bool) {
        let shown = CGRect(x: 0, y: top, width: window.bounds.width, height: Self.height)
        let hidden = shown.offsetBy(dx: 0, dy: Self.height)
        NotificationCenter.default.post(name: name, object: window.screen, userInfo: [
            UIResponder.keyboardFrameBeginUserInfoKey: NSValue(cgRect: up ? hidden : shown),
            UIResponder.keyboardFrameEndUserInfoKey: NSValue(cgRect: up ? shown : hidden),
            UIResponder.keyboardAnimationDurationUserInfoKey: NSNumber(value: Self.length / .seconds(1)),
            UIResponder.keyboardAnimationCurveUserInfoKey: NSNumber(value: 7),
            UIResponder.keyboardIsLocalUserInfoKey: NSNumber(value: true),
            Self.mark: true,
        ])
    }

    /// The simulator's hardware keyboard attached (GraphicsServices' setter, the UI
    /// tests' road the other way). Called from inside the test's own process it does
    /// NOT keep the software keyboard down: one still rises for the focused field.
    static func attachTheHardwareKeyboard() {
        typealias Setter = @convention(c) (Bool, Int32) -> Void
        guard let handle = dlopen("/System/Library/PrivateFrameworks/GraphicsServices.framework/GraphicsServices", RTLD_NOW),
              let symbol = dlsym(handle, "GSEventSetHardwareKeyboardAttached") else { return }
        unsafeBitCast(symbol, to: Setter.self)(true, 0)
    }
}

/// Counts the keyboards that rose and were not the stand-in's: UIKit's own,
/// covering a real part of the screen.
@MainActor
private final class RealKeyboardEar: NSObject {
    private(set) var rose = 0

    override init() {
        super.init()
        NotificationCenter.default.addObserver(
            self, selector: #selector(didShow(_:)), name: UIResponder.keyboardDidShowNotification, object: nil)
    }

    @objc private func didShow(_ note: Notification) {
        guard note.userInfo?[StandInKeyboard.mark] == nil,
              let end = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let screen = note.object as? UIScreen, end.minY < screen.bounds.maxY - 100
        else { return }
        rose += 1
    }
}

// MARK: - The lines

/// The one greppable shape the run's record lifts the counts from.
private enum TapLines {
    static func series(_ road: String, _ leg: String, _ name: String, _ samples: [Double]) {
        func whole(_ value: Double) -> String { String(format: value == value.rounded() ? "%.0f" : "%.1f", value) }
        print("VM296-TAP|\(road)|\(leg)|\(name)|n=\(samples.count)|median=\(whole(VM64Perf.median(samples)))"
            + "|min=\(whole(samples.min() ?? 0))|max=\(whole(samples.max() ?? 0))|count")
    }

    /// Every run in order, in ms from the record's start, with the height a
    /// size reader worked with; the moments beside it.
    static func timeline(_ road: String, _ leg: String, run: Int, _ tap: MobileTapSnapshot, note: String) {
        let moments = tap.moments.sorted { $0.value < $1.value }
            .map { "\($0.key) \(String(format: "%.1f", $0.value))" }
        let runs = tap.runs.map { run in
            "\(String(format: "%.1f", run.ms)) \(run.site)" + (run.value.map { String(format: "(%.0f)", $0) } ?? "")
        }
        print("VM296-TAP|\(road)|\(leg)|timeline|run=\(run)|\(note)|\(moments.joined(separator: ", "))"
            + "|\(runs.joined(separator: ", "))")
    }
}
