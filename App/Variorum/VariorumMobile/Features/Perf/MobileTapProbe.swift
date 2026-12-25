//
//  MobileTapProbe.swift
//  VariorumMobile
//
//  WHAT ONE TAP SETS OFF, COUNTED — it counts in Debug builds only, and is off
//  there until a test turns it on. `MobileTiming` times the capture box from the
//  caret to the keyboard; it cannot say what the app did in between, nor see the
//  finger. This can, for a test: one record per tap, holding
//
//  · every run of the shell's body, of the closure that builds the three pages
//    (`shellPages` — the shell reads its keyboard and its size in there, so a
//    size change runs it without the body), of each root page's body, of the
//    shelf's split and of the capture box's body, each with its time, and the
//    height it worked with where the site hands one; and every time the shell
//    turned a route into a note's screen;
//  · the finger's down and up by the touch's own timestamps, the moment a field
//    took the caret, the keyboard announced, up, told to leave and gone, and a
//    note's words put into its page — all on one clock, so a tap that waited
//    behind a busy main thread shows its wait;
//  · what the app's own recorder (`AppTiming`) took meanwhile: the box's spans, a
//    note's last build to its words, the editors built;
//  · for a UI test, every stretch in which the main thread did not come to rest.
//
//  In a Release build what is compiled of this file is the sites' names
//  (`MobileTapSite`) and `MobileTapProbe` with `ran`, whose body is empty: a
//  counted site is one empty call there, which a build made with coverage
//  counters still counts. The app's behaviour never depends on it.
//
//  It ACTS in one place, and only when a UI test presses it: the app has no door
//  that puts a keyboard away while the capture box keeps its words, so the probe
//  has one (`TapKeyboardAway`), there only under the UI test's launch.
//
//  It LENDS one field, and only to a launch that asks for it by name: a plain text
//  field on the app's window and outside the shell's views (`TapBareField`), for a
//  test that lays the shell's fields beside one with nothing of the shell around it.
//
//  A test in the app's own process turns it on with `start()` and reads
//  `snapshot()`. A UI test launches the app with `launchKey` in its environment
//  and reads the same snapshot as the value of one accessibility element. The
//  record: `notes/plans/fixes/vm-296-capture-box-lags.md` §10.
//

import QuartzCore
import UIKit
import UIKit.UIGestureRecognizerSubclass
import VariorumCore

/// A counted site. `shellPages` and `shelfSplit` are the closures of the two
/// size readers; `noteScreen` is the shell making a note's screen from its route,
/// which the navigation stack asks for when it chooses, so `shellPages` does not
/// say how often or when; the rest are view bodies.
nonisolated enum MobileTapSite: String, CaseIterable, Sendable {
    case shellBody
    case shellPages
    case starredBody
    case shelfBody
    case shelfSplit
    case boxBody
    case libraryBody
    case noteScreen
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

    /// One keyboard notice, by `Moment`'s names, and where it leaves the
    /// keyboard's top.
    struct KeyboardNotice: Codable, Sendable {
        var name: String
        var ms: Double
        var top: Double?
    }

    /// A stretch in which the main thread did not come to rest: nothing the app
    /// draws by itself moves in it. One already under way when the finger came
    /// down starts below zero.
    struct Hold: Codable, Sendable {
        var ms: Double
        var length: Double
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
    /// Every keyboard notice in order. A keyboard sent away and called back
    /// posts each more than once; `moments` keeps the first.
    var keyboard: [KeyboardNotice]
    /// The holds of a frame or longer, in order.
    var held: [Hold]
    /// How long ago the last run (or the record's start) was.
    var quietMS: Double
    /// The app's own spans this record took, by the recorder's names, in ms.
    var appSpans: [String: Double]
    /// Editors the app counted built since the record began.
    var editorsBuilt: Int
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
        case keyboardWillHide
        case keyboardDidHide
        /// A note's words are in its page and not drawn yet
        /// (`MobileTiming.noteRendered`). A note opened for writing asks for the
        /// caret next, in the same turn, so this parts what comes before that call
        /// from the call itself.
        case noteWordsInPage
    }

    /// The launch environment's switch (a UI test's): there with any value, the probe
    /// is on; with `bareFieldValue`, the window has the bare field too.
    static let launchKey = "VARIORUM_TAP_PROBE"
    static let bareFieldValue = "bare-field"
    /// The readout element's identifier.
    static let readoutID = "tap-probe"
    /// The identifier of the element that puts the keyboard away.
    static let keyboardAwayID = "tap-probe-keyboard-away"
    /// The bare field's identifier.
    static let bareFieldID = "tap-probe-bare-field"
    /// A record keeps this many runs and no more, so an app left running under
    /// the probe never grows without bound; `totals` still counts past it.
    private static let mostRuns = 4096
    /// A hold shorter than a frame at 60 a second costs none, and is not kept.
    private static let oneFrame: CFTimeInterval = 1.0 / 60
    /// The app's own spans a record hands on.
    private static let appSeries: [AppTimingSeries] =
        [.boxTapToKeyboard, .boxFile, .boxOpenToNote, .boxOpenToKeyboard, .noteOpenToScreen]

    private struct Record {
        var number = 0
        var origin: CFTimeInterval = 0
        var moments: [Moment: CFTimeInterval] = [:]
        var runs: [(site: MobileTapSite, at: CFTimeInterval, value: CGFloat?)] = []
        var keyboard: [(moment: Moment, at: CFTimeInterval, top: CGFloat?)] = []
        var held: [(from: CFTimeInterval, to: CFTimeInterval)] = []
        /// The app's own recorder, as it stood when the record began.
        var appBefore: TimingSnapshot<AppTimingSeries, AppTimingCounter>?
    }

    private(set) static var isOn = false
    private static var record = Record()
    private static var totals: [MobileTapSite: Int] = [:]
    private static var ears: TapEars?
    private static var rest: RestWatch?

    /// Turns the probe on when the launch asked for it (a UI test's launch).
    static func startIfAsked(environment: [String: String] = ProcessInfo.processInfo.environment) {
        guard let asked = environment[launchKey] else { return }
        start(watchingTheScreen: true, lendingABareField: asked == bareFieldValue)
    }

    /// Turns the probe on. `watchingTheScreen` adds the finger's watch and the
    /// readout element to the app's window, and the main thread's watch; an
    /// in-process test needs none of them. `lendingABareField` lays the bare field on
    /// that window as well.
    static func start(watchingTheScreen: Bool = false, lendingABareField: Bool = false) {
        guard !isOn else { return }
        isOn = true
        totals = [:]
        record = Record()
        begin()
        ears = TapEars(watchingTheScreen: watchingTheScreen, bareField: lendingABareField ? TapBareField() : nil)
        rest = watchingTheScreen ? RestWatch() : nil
    }

    static func stop() {
        isOn = false
        ears = nil
        rest = nil
    }

    /// A new record, from `origin` (now when none is given).
    static func begin(at origin: CFTimeInterval = CACurrentMediaTime()) {
        var next = Record()
        next.number = record.number + 1
        next.origin = origin
        next.runs.reserveCapacity(256)
        next.appBefore = AppTiming.recorder.snapshot()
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

    /// A keyboard notice, kept in order beside the first-of-each `moments`.
    fileprivate static func keyboardSaid(_ moment: Moment, top: CGFloat?) {
        guard isOn, record.keyboard.count < mostRuns else { return }
        record.keyboard.append((moment, CACurrentMediaTime(), top))
    }

    /// The main thread worked from `from` to `to` without coming to rest.
    fileprivate static func held(from: CFTimeInterval, to: CFTimeInterval) {
        guard isOn, to - from >= oneFrame, record.held.count < mostRuns else { return }
        record.held.append((from, to))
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

        let app = AppTiming.recorder.snapshot()
        var spans: [String: Double] = [:]
        for series in appSeries {
            let before = record.appBefore?.stats(series)?.count ?? 0
            if let taken = app.stats(series), taken.count > before { spans[series.rawValue] = taken.last }
        }

        return MobileTapSnapshot(
            tap: record.number,
            moments: Dictionary(uniqueKeysWithValues: record.moments.map { ($0.key.rawValue, ms($0.value)) }),
            counts: counts,
            runs: record.runs.map { .init(site: $0.site.rawValue, ms: ms($0.at), value: $0.value.map(Double.init)) },
            keyboard: record.keyboard.map {
                .init(name: $0.moment.rawValue, ms: ms($0.at), top: $0.top.map(Double.init))
            },
            held: record.held.map { .init(ms: ms($0.from), length: (($0.to - $0.from) * 1000 * 100).rounded() / 100) },
            quietMS: ((now - (record.runs.last?.at ?? record.origin)) * 1000).rounded(),
            appSpans: spans,
            editorsBuilt: app.counter(.editorBuilt) - (record.appBefore?.counter(.editorBuilt) ?? 0),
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
/// test — the app's window arriving, which gets the finger's watch, the readout
/// and the element that puts the keyboard away. Selector observation: the system
/// removes it with this object.
@MainActor
private final class TapEars: NSObject {
    private let watchingTheScreen: Bool
    private weak var watched: UIWindow?
    private let readout = TapReadout(frame: CGRect(x: 0, y: 0, width: 8, height: 8))
    private let finger = TapFingerWatch()
    // 2 to 18 pt from the left edge and 300 to 316 pt down: above any keyboard, and in
    // the window only under the UI test's launch. The pages' rows start 8 pt in, so a
    // row lying at that height has its first points under this: a test that presses it
    // there puts the keyboard away and never reaches the row.
    private let keyboardAway = TapKeyboardAway(frame: CGRect(x: 2, y: 300, width: 16, height: 16))
    private let bareField: TapBareField?

    init(watchingTheScreen: Bool, bareField: TapBareField?) {
        self.watchingTheScreen = watchingTheScreen
        self.bareField = bareField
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
        center.addObserver(
            self, selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification, object: nil)
        center.addObserver(
            self, selector: #selector(keyboardDidHide(_:)),
            name: UIResponder.keyboardDidHideNotification, object: nil)
        if watchingTheScreen {
            center.addObserver(
                self, selector: #selector(windowBecameKey(_:)),
                name: UIWindow.didBecomeKeyNotification, object: nil)
        }
    }

    @objc private func tookTheCaret() { MobileTapProbe.mark(.caret) }

    @objc private func keyboardWillShow(_ note: Notification) { hear(.keyboardWillShow, note, marks: Self.covers(note)) }
    @objc private func keyboardDidShow(_ note: Notification) { hear(.keyboardDidShow, note, marks: Self.covers(note)) }
    @objc private func keyboardWillHide(_ note: Notification) { hear(.keyboardWillHide, note, marks: true) }
    @objc private func keyboardDidHide(_ note: Notification) { hear(.keyboardDidHide, note, marks: true) }

    /// Every notice is kept in order; `marks`: it may be the record's moment too.
    private func hear(_ moment: MobileTapProbe.Moment, _ note: Notification, marks: Bool) {
        MobileTapProbe.keyboardSaid(moment, top: Self.end(of: note)?.minY)
        if marks { MobileTapProbe.mark(moment) }
    }

    private static func end(of note: Notification) -> CGRect? {
        note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
    }

    /// Whether a real part of the screen is under it: with a hardware keyboard
    /// attached iOS announces one that stays below the screen's foot.
    private static func covers(_ note: Notification) -> Bool {
        guard let end = end(of: note), let screen = note.object as? UIScreen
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
        window.addSubview(keyboardAway)
        if let bareField { window.addSubview(bareField) }
    }
}

/// When the main run loop woke, and when it next went to sleep: what lies between
/// is one hold — events, SwiftUI's update, layout, and the commit that shows them,
/// which the loop runs just before it sleeps (hence the first and last places in
/// its order). It wakes nothing: it only hears the loop's own turns.
@MainActor
private final class RestWatch {
    private var wokeAt: CFTimeInterval?
    private var observers: [CFRunLoopObserver] = []

    init() {
        listen(.afterWaiting, order: .min) { $0.wokeAt = CACurrentMediaTime() }
        listen(.beforeWaiting, order: .max) { watch in
            if let woke = watch.wokeAt { MobileTapProbe.held(from: woke, to: CACurrentMediaTime()) }
            watch.wokeAt = nil
        }
    }

    isolated deinit {
        for observer in observers { CFRunLoopObserverInvalidate(observer) }
    }

    private func listen(
        _ activity: CFRunLoopActivity, order: CFIndex, _ act: @escaping @MainActor (RestWatch) -> Void
    ) {
        let observer = CFRunLoopObserverCreateWithHandler(nil, activity.rawValue, true, order) { [weak self] _, _ in
            MainActor.assumeIsolated {
                if let self { act(self) }
            }
        }
        guard let observer else { return }
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .commonModes)
        observers.append(observer)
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

/// Pressed, it asks whatever field in the app's window holds the caret to give it
/// up, and nothing else: it files nothing and goes nowhere, so the capture box is
/// left as it would be by any keyboard put away with words in it. It draws nothing.
private final class TapKeyboardAway: UIControl {
    override init(frame: CGRect) {
        super.init(frame: frame)
        isAccessibilityElement = true
        accessibilityIdentifier = MobileTapProbe.keyboardAwayID
        accessibilityLabel = "Tap probe: put the keyboard away"
        accessibilityTraits = .button
        addTarget(self, action: #selector(pressed), for: .touchUpInside)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    @objc private func pressed() { window?.endEditing(false) }
}

/// A text field with nothing set on it but its place and its name: no SwiftUI, no focus
/// of the app's, no page. It is in the app's own window, so the shell still hears the
/// keyboard it raises; a window of its own would take the key from the app's, and the
/// app's next field would pay for taking it back.
private final class TapBareField: UITextField {
    init() {
        // Under the shelf's few rows and above any keyboard. The open capture box passes
        // under it, and a row lying at this height cannot be pressed.
        super.init(frame: CGRect(x: 60, y: 330, width: 280, height: 34))
        borderStyle = .roundedRect
        accessibilityIdentifier = MobileTapProbe.bareFieldID
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }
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
