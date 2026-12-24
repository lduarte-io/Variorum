//
//  MobileTapProbe.swift
//  VariorumMobile
//
//  WHAT ONE TAP SETS OFF, COUNTED — Debug builds only, and off until a test
//  turns it on. `MobileTiming` times the capture box from the caret to the
//  keyboard; it cannot say what the app did in between, nor see the finger. This
//  can, for a test: one record per tap, holding
//
//  · every run of the shell's body, of the closure that builds the three pages
//    (`shellPages` — the shell reads its keyboard and its size in there, so a
//    size change runs it without the body), of each root page's body, of the
//    shelf's split and of the capture box's body, each with its time, and the
//    height it worked with where the site hands one;
//  · the finger's down and up by the touch's own timestamps, the moment a field
//    took the caret, and the keyboard's will-show and did-show — all on one
//    clock, so a tap that waited behind a busy main thread shows its wait.
//
//  In a Release build `ran` is empty, so a counted site costs nothing and
//  nothing else here is compiled. The app's behaviour never depends on it.
//
//  Two readers: `MobileCaptureBoxTapTests` (in process, `snapshot()`), and
//  `MobileCaptureBoxTapUITests`, which launches the app with `launchKey` in its
//  environment and reads the same snapshot as the value of one accessibility
//  element. The record: `notes/plans/fixes/vm-296-capture-box-lags.md` §10.
//

import QuartzCore
import UIKit
import UIKit.UIGestureRecognizerSubclass
import VariorumCore

/// A counted site. `shellPages` and `shelfSplit` are the closures of the two
/// size readers; the rest are view bodies.
nonisolated enum MobileTapSite: String, CaseIterable, Sendable {
    case shellBody
    case shellPages
    case starredBody
    case shelfBody
    case shelfSplit
    case boxBody
    case libraryBody
}

@MainActor
enum MobileTapProbe {
    /// The one line at a counted site: it ran, now. `value` is the height it
    /// worked with, evaluated only while the probe is on.
    @inline(__always)
    static func ran(_ site: MobileTapSite, _ value: @autoclosure () -> CGFloat? = nil) {
        #if DEBUG
        guard isOn else { return }
        note(site, value: value())
        #endif
    }
}

#if DEBUG

/// One tap, as a reader gets it: every time in milliseconds from the finger's
/// touch-down (or from `begin()`, where no finger is). The UI test decodes the
/// same shape from its JSON, so a renamed key is renamed there too.
nonisolated struct MobileTapSnapshot: Codable, Sendable {
    struct Run: Codable, Sendable {
        var site: String
        var ms: Double
        var value: Double?
    }

    /// Where in the tap a run fell.
    enum Stage: String, CaseIterable, Sendable {
        /// Before the field took the caret.
        case beforeCaret
        /// The caret → the keyboard announced (will-show).
        case caret
        /// Announced → up (did-show).
        case rise
        /// Up → the last run.
        case settle
    }

    /// Which record this is, counting from the probe's start.
    var tap: Int
    /// `Moment`'s names; a moment that never came is absent.
    var moments: [String: Double]
    /// Site → stage → runs. Every site and stage is present, a zero included.
    var counts: [String: [String: Int]]
    /// The runs in order.
    var runs: [Run]
    /// How long ago the last run (or the record's start) was.
    var quietMS: Double
    /// The app's own "tap the box → keyboard up", when this tap recorded one.
    var appSpanMS: Double?
    /// Every run since the probe started, whichever record it fell in.
    var totals: [String: Int]

    /// The runs of `site` from the caret on: what taking the caret and the
    /// keyboard's arrival set off.
    func fromCaret(_ site: MobileTapSite) -> Int {
        count(site, .caret) + count(site, .rise) + count(site, .settle)
    }

    func count(_ site: MobileTapSite, _ stage: Stage) -> Int {
        counts[site.rawValue]?[stage.rawValue] ?? 0
    }

    func moment(_ moment: MobileTapProbe.Moment) -> Double? { moments[moment.rawValue] }
}

extension MobileTapProbe {
    /// The moments a record keeps, the first of each.
    nonisolated enum Moment: String, CaseIterable, Sendable {
        /// The finger, by the touch's own timestamps…
        case touchDown
        /// …and when the app came to handle it: the gap is the tap's wait.
        case touchDownHandled
        case touchUp
        /// A field took the caret.
        case caret
        case keyboardWillShow
        case keyboardDidShow
    }

    /// The launch environment's switch (a UI test's).
    static let launchKey = "VARIORUM_TAP_PROBE"
    /// The readout element's identifier.
    static let readoutID = "tap-probe"
    /// A record keeps this many runs and no more, so an app left running under
    /// the probe never grows without bound; `totals` still counts past it.
    private static let mostRuns = 4096

    private struct Record {
        var number = 0
        var origin: CFTimeInterval = 0
        var moments: [Moment: CFTimeInterval] = [:]
        var runs: [(site: MobileTapSite, at: CFTimeInterval, value: CGFloat?)] = []
        /// The app's own span series, as it stood when the record began.
        var appSpansBefore = 0
    }

    private(set) static var isOn = false
    private static var record = Record()
    private static var totals: [MobileTapSite: Int] = [:]
    private static var ears: TapEars?

    /// Turns the probe on when the launch asked for it (a UI test's launch).
    static func startIfAsked(environment: [String: String] = ProcessInfo.processInfo.environment) {
        guard environment[launchKey] != nil else { return }
        start(watchingTheScreen: true)
    }

    /// Turns the probe on. `watchingTheScreen` adds the finger's watch and the
    /// readout element to the app's window; an in-process test needs neither.
    static func start(watchingTheScreen: Bool = false) {
        guard !isOn else { return }
        isOn = true
        totals = [:]
        record = Record()
        begin()
        ears = TapEars(watchingTheScreen: watchingTheScreen)
    }

    static func stop() {
        isOn = false
        ears = nil
    }

    /// A new record, from `origin` (now when none is given).
    static func begin(at origin: CFTimeInterval = CACurrentMediaTime()) {
        var next = Record()
        next.number = record.number + 1
        next.origin = origin
        next.runs.reserveCapacity(256)
        next.appSpansBefore = appSpans?.count ?? 0
        record = next
    }

    static func mark(_ moment: Moment, at time: CFTimeInterval = CACurrentMediaTime()) {
        guard isOn, record.moments[moment] == nil else { return }
        record.moments[moment] = time
    }

    private static func note(_ site: MobileTapSite, value: CGFloat?) {
        totals[site, default: 0] += 1
        guard record.runs.count < mostRuns else { return }
        record.runs.append((site, CACurrentMediaTime(), value))
    }

    private static var appSpans: TimingStats? {
        AppTiming.recorder.snapshot().stats(.boxTapToKeyboard)
    }

    /// The current record, read whole. It changes nothing.
    static func snapshot() -> MobileTapSnapshot {
        let now = CACurrentMediaTime()
        func ms(_ time: CFTimeInterval) -> Double { ((time - record.origin) * 1000 * 100).rounded() / 100 }

        let caret = record.moments[.caret] ?? .infinity
        // The keyboard can be announced inside the turn that hands the caret
        // over, before the field says it has it: never a negative stage.
        let announced = max(caret, record.moments[.keyboardWillShow] ?? .infinity)
        let up = max(announced, record.moments[.keyboardDidShow] ?? .infinity)

        var counts: [String: [String: Int]] = [:]
        for site in MobileTapSite.allCases {
            counts[site.rawValue] = Dictionary(
                uniqueKeysWithValues: MobileTapSnapshot.Stage.allCases.map { ($0.rawValue, 0) })
        }
        for run in record.runs {
            let stage: MobileTapSnapshot.Stage =
                run.at < caret ? .beforeCaret : run.at < announced ? .caret : run.at < up ? .rise : .settle
            counts[run.site.rawValue]?[stage.rawValue, default: 0] += 1
        }

        var appSpan: Double?
        if let spans = appSpans, spans.count > record.appSpansBefore { appSpan = spans.retained.last }

        return MobileTapSnapshot(
            tap: record.number,
            moments: Dictionary(uniqueKeysWithValues: record.moments.map { ($0.key.rawValue, ms($0.value)) }),
            counts: counts,
            runs: record.runs.map { .init(site: $0.site.rawValue, ms: ms($0.at), value: $0.value.map(Double.init)) },
            quietMS: ((now - (record.runs.last?.at ?? record.origin)) * 1000).rounded(),
            appSpanMS: appSpan,
            totals: Dictionary(uniqueKeysWithValues: MobileTapSite.allCases.map { ($0.rawValue, totals[$0] ?? 0) }))
    }

    /// The snapshot as the readout element's value.
    static func snapshotText() -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let bytes = try? encoder.encode(snapshot()) else { return "" }
        return String(decoding: bytes, as: UTF8.self)
    }
}

/// What the probe hears: a field taking the caret, the keyboard, and — for a UI
/// test — the app's window arriving, which gets the finger's watch and the
/// readout. Selector observation: the system removes it with this object.
@MainActor
private final class TapEars: NSObject {
    private let watchingTheScreen: Bool
    private weak var watched: UIWindow?
    private let readout = TapReadout(frame: CGRect(x: 0, y: 0, width: 8, height: 8))
    private let finger = TapFingerWatch()

    init(watchingTheScreen: Bool) {
        self.watchingTheScreen = watchingTheScreen
        super.init()
        let center = NotificationCenter.default
        // The box's wrapping field is a text view underneath, the Library's
        // search a text field: both say when they take the caret.
        for name in [UITextView.textDidBeginEditingNotification, UITextField.textDidBeginEditingNotification] {
            center.addObserver(self, selector: #selector(tookTheCaret), name: name, object: nil)
        }
        center.addObserver(
            self, selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification, object: nil)
        center.addObserver(
            self, selector: #selector(keyboardDidShow(_:)),
            name: UIResponder.keyboardDidShowNotification, object: nil)
        if watchingTheScreen {
            center.addObserver(
                self, selector: #selector(windowBecameKey(_:)),
                name: UIWindow.didBecomeKeyNotification, object: nil)
        }
    }

    @objc private func tookTheCaret() { MobileTapProbe.mark(.caret) }

    @objc private func keyboardWillShow(_ note: Notification) {
        if Self.covers(note) { MobileTapProbe.mark(.keyboardWillShow) }
    }

    @objc private func keyboardDidShow(_ note: Notification) {
        if Self.covers(note) { MobileTapProbe.mark(.keyboardDidShow) }
    }

    /// Whether a real part of the screen is under it: with a hardware keyboard
    /// attached iOS announces one that stays below the screen's foot.
    private static func covers(_ note: Notification) -> Bool {
        guard let end = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let screen = note.object as? UIScreen
        else { return true }
        return end.minY < screen.bounds.maxY - 100
    }

    /// The first key window is the app's own; the message line's overlay and
    /// the keyboard's are never key before it.
    @objc private func windowBecameKey(_ note: Notification) {
        guard watchingTheScreen, watched == nil, let window = note.object as? UIWindow else { return }
        watched = window
        window.addGestureRecognizer(finger)
        window.addSubview(readout)
    }
}

/// One accessibility element whose value is written when it is asked for, never
/// when something happens: a tap being counted causes no update of it.
private final class TapReadout: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isAccessibilityElement = true
        accessibilityIdentifier = MobileTapProbe.readoutID
        accessibilityLabel = "Tap probe"
        accessibilityTraits = .staticText
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override var accessibilityValue: String? {
        get { MobileTapProbe.snapshotText() }
        set {}
    }
}

/// Sees the finger and does nothing else: it never recognizes, delays, cancels
/// or prevents, so the touch reaches the page exactly as it would without it.
private final class TapFingerWatch: UIGestureRecognizer {
    private var following = false

    init() {
        super.init(target: nil, action: nil)
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        guard !following, let touch = touches.first else { return }
        following = true
        MobileTapProbe.begin(at: touch.timestamp)
        MobileTapProbe.mark(.touchDown, at: touch.timestamp)
        MobileTapProbe.mark(.touchDownHandled)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        if let touch = touches.first { MobileTapProbe.mark(.touchUp, at: touch.timestamp) }
        state = .failed
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) { state = .failed }

    override func reset() { following = false }

    override func canPrevent(_ other: UIGestureRecognizer) -> Bool { false }
    override func canBePrevented(by other: UIGestureRecognizer) -> Bool { false }
}

#endif
