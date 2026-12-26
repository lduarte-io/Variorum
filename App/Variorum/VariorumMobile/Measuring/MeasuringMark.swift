//
//  MeasuringMark.swift
//  VariorumMobile
//
//  VM-297 — THE MARK THAT STAYS ON SCREEN. This file is compiled into the
//  measuring build only (`MEASURING_BUILD`, the phone target's Debug
//  configuration on the measuring branch): a small plate, so this app is never
//  mistaken for the author's own.
//
//  WHAT IT READS is one word at a time (`MeasuringMarkWord`), said by
//  `MeasuringSentences`: that this is the measuring build while Record is off,
//  that it records while Record is on, that it could not listen, a visit's cue, "Now"
//  or "Again", or, once no note is open, that the pass just left does not count and its
//  row's spare is to be done, "Do the spare". The record tells it at each change
//  (`MeasuringRecord.tellTheMark`); it asks nobody and keeps no clock.
//
//  A CUE HAS A PLATE OF ITS OWN, made and laid out with the window and hidden. The
//  moment a cue marks is a moment that is timed, so showing one is writes of
//  `isHidden` and nothing else: no SwiftUI update, no layout, and none on the way
//  back, since the first plate keeps its word meanwhile. The window is never key and
//  is hit by nothing, so the keyboard, the selection and the page do not notice.
//
//  ONE PASSTHROUGH WINDOW OVER THE APP'S SCENE, the shape of the phone's
//  message line (`MobileMessageLineHost`): a higher window level draws above
//  every sheet, cover and alert the app's own window presents, which an overlay
//  on the app's root could not. It differs from the message line in three ways:
//  · it answers NO touch anywhere (the window's `hitTest` is nil and its user
//    interaction is off), so whatever is under it is touched as if it were not
//    there;
//  · it is raised from the SCENE's own notices and not from a view in the app's
//    tree, so it stands before any library opens (the words card, the lobby),
//    and the tree the later measurements read is today's, view for view;
//  · it is never taken down while its scene lives.
//
//  WHERE IT SITS. In the status bar's strip, at the trailing edge, its foot on
//  the safe area's top. A page's content starts below that line, so the mark
//  covers none of it; the keyboard rises from the other end of the screen, and
//  iOS keeps the keyboard above every app window, so the top is where a mark
//  can stay while she types. Its size is fixed at the default text size, so a
//  larger setting never pushes it down over a page.
//
//  THE LOOK is this phone's own (`MobileLookChoice`), read when the scene comes
//  to the front: the ink as the plate, the accent as a cue's, and the room as the
//  words, so it reads on every ground. A palette changed in Settings reaches the
//  mark the next time the app comes to the front; light and dark reach it at once
//  (`MobileAppearanceController` writes every window as it becomes visible and
//  at each change).
//

#if MEASURING_BUILD

import SwiftUI
import UIKit
import VariorumCore

/// What the mark reads.
nonisolated enum MeasuringMarkWord: Equatable, Sendable {
    /// Record is off.
    case build
    case recording
    /// Record is on, and the last visit that ended could not put its listener on, so what stands of it is the page's true
    /// difference alone. It stands until a visit that listens begins.
    case notListening
    /// The moment the open note waits for has come.
    case now
    /// The held writer was let go.
    case again
    /// The pass just left does not count. It stands while no note is open, when nothing is timed, so it is on the first plate.
    case spare

    /// Those that stand for a moment of a visit, over "Recording".
    static let cues: [MeasuringMarkWord] = [.now, .again]
    var isACue: Bool { Self.cues.contains(self) }
}

@MainActor
enum MeasuringMark {
    private static var observers: [any NSObjectProtocol] = []
    private static var window: MeasuringMarkWindow?
    /// What it reads now, or will as it comes up.
    private(set) static var word = MeasuringMarkWord.build

    /// The mark as it stands now, for a simulator run to describe (`MeasuringRehearsal`).
    static var standing: UIWindow? { window }

    /// Listens for the app's scene and shows the mark over it. Called once, from the measuring start, before UIKit
    /// connects the scene. `willEnterForeground` comes ahead of `didActivate` at a launch as at a return, so the mark is
    /// up before the scene is active; `didActivate` is the belt.
    static func putUp() {
        guard observers.isEmpty else { return }
        observers = [UIScene.willEnterForegroundNotification, UIScene.didActivateNotification].map { name in
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { note in
                guard let scene = note.object as? UIWindowScene else { return }
                // UIKit posts both on the main thread, and with no queue the observer runs on the posting thread.
                MainActor.assumeIsolated { show(over: scene) }
            }
        }
    }

    /// Where no mark stands (before the scene, and always in a test runner's host) the word is only remembered.
    static func read(_ next: MeasuringMarkWord) {
        word = next
        (window?.rootViewController as? MeasuringMarkController)?.read(next)
    }

    private static func show(over scene: UIWindowScene) {
        guard scene.session.role == .windowApplication else { return }
        let look = MobileLookChoice.remembered(.standard).over(MobileShellRouter.placeholder)
        if let window, window.windowScene === scene {
            (window.rootViewController as? MeasuringMarkController)?.wear(look)
            window.isHidden = false
            return
        }
        // A scene iOS let go of takes its window with it: a new scene gets a new mark.
        let fresh = MeasuringMarkWindow(windowScene: scene)
        fresh.windowLevel = .normal + 2  // above the app's window and the message line's (.normal + 1)
        fresh.isUserInteractionEnabled = false
        fresh.backgroundColor = .clear
        fresh.isOpaque = false
        fresh.rootViewController = MeasuringMarkController(look: look, word: word)
        // Visible, never key: `isHidden = false`, not makeKeyAndVisible.
        fresh.isHidden = false
        window = fresh
    }
}

/// The mark's window: never key, so the focused text keeps the keyboard, and hit by nothing.
final class MeasuringMarkWindow: UIWindow {
    override var canBecomeKey: Bool { false }
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { nil }
}

/// The mark's root: a clear view over the whole screen with the plates in the status bar's strip, one of them showing.
final class MeasuringMarkController: UIViewController {
    private let host: UIHostingController<MeasuringMarkView>
    private let cues: [MeasuringCuePlate]
    private var word: MeasuringMarkWord

    init(look: Queries.ThemeSettings, word: MeasuringMarkWord) {
        // A cue stands over "Recording" alone.
        host = UIHostingController(rootView: MeasuringMarkView(look: look, word: word.isACue ? .recording : word))
        cues = MeasuringMarkWord.cues.map { MeasuringCuePlate($0, look: look) }
        self.word = word
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        // The plate stands INSIDE the safe area's top inset: without this the hosted view would be pushed out of it.
        host.safeAreaRegions = []
        host.sizingOptions = .intrinsicContentSize
        host.view.backgroundColor = .clear
        addChild(host)
        place(host.view)
        host.didMove(toParent: self)
        for cue in cues { place(cue) }
        show()
    }

    /// Every plate has its foot and its trailing edge in the one place.
    private func place(_ plate: UIView) {
        plate.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(plate)
        NSLayoutConstraint.activate([
            plate.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            plate.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -PhoneMetrics.Space.s8),
        ])
    }

    /// Takes this phone's look as it stands now.
    func wear(_ look: Queries.ThemeSettings) {
        host.rootView.look = look
        for cue in cues { cue.wear(look) }
    }

    func read(_ word: MeasuringMarkWord) {
        self.word = word
        // Written only where it is another: a write of the same word would be a SwiftUI update as a cue goes back.
        if !word.isACue, host.rootView.word != word { host.rootView.word = word }
        show()
    }

    private func show() {
        host.view.isHidden = word.isACue
        for cue in cues { cue.isHidden = cue.word != word }
    }

    // The phone app is portrait-only (the message line's overlay says the same).
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
}

/// A cue's plate: its word in the room's colour on the accent, in the type of the first plate. UIKit's own label, whose
/// showing is one write of `isHidden`.
final class MeasuringCuePlate: UIView {
    let word: MeasuringMarkWord
    private let label = UILabel()

    init(_ word: MeasuringMarkWord, look: Queries.ThemeSettings) {
        self.word = word
        super.init(frame: .zero)
        isHidden = true
        layer.cornerRadius = PhoneMetrics.Radius.small
        layer.cornerCurve = .continuous
        label.text = MeasuringSentences.mark(word)
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor),
            label.bottomAnchor.constraint(equalTo: bottomAnchor),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: PhoneMetrics.Space.s8),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -PhoneMetrics.Space.s8),
        ])
        wear(look)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    func wear(_ look: Queries.ThemeSettings) {
        let light = VoiceTokens.resolve(settings: look, dark: false)
        let dark = VoiceTokens.resolve(settings: look, dark: true)
        label.font = PhoneType.uiFont(
            .sectionHeader, voice: look.voice,
            compatibleWith: UITraitCollection(preferredContentSizeCategory: .large))
        label.textColor = Self.pair(light: UIColor(light.room), dark: UIColor(dark.room))
        backgroundColor = Self.pair(light: UIColor(light.accent), dark: UIColor(dark.accent))
    }

    /// From its two resolved values, off the main actor: UIKit may resolve it from any thread.
    private nonisolated static func pair(light: UIColor, dark: UIColor) -> UIColor {
        UIColor { $0.userInterfaceStyle == .dark ? dark : light }
    }
}

/// The first plate: the words in the room's colour on the ink's, at the phone's own 13 pt semibold role.
struct MeasuringMarkView: View {
    var look: Queries.ThemeSettings
    var word: MeasuringMarkWord
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let tokens = VoiceTokens.resolve(settings: look, dark: scheme == .dark)
        Text(MeasuringSentences.mark(word))
            .phoneType(.sectionHeader, tokens)
            .foregroundStyle(tokens.room)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, PhoneMetrics.Space.s8)
            .background(
                tokens.ink,
                in: RoundedRectangle(cornerRadius: PhoneMetrics.Radius.small, style: .continuous))
            .dynamicTypeSize(.large)
    }
}

#endif
