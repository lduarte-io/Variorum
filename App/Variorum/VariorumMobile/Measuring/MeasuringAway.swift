//
//  MeasuringAway.swift
//  VariorumMobile
//
//  VM-297 — THE APP PUT AWAY AND BROUGHT BACK, as iOS tells the recorded note's own
//  scene. This file is compiled into the measuring build only (`MEASURING_BUILD`, the
//  phone target's Debug configuration on the measuring branch).
//
//  The scene's notices are heard by the record itself, so the app's own background road
//  is as it was. While the app is away the record begins nothing on the library: a
//  rows' reading waits for the return, and so does an order to the writer's trace. What
//  it does do then is write its lines to the file, waiting, at iOS's word that the app
//  is put away and again each time a save has settled: the leaving's saves come after
//  that word, and there may be no later moment.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, 6.2, D-4 and row 1a++.)
//

#if MEASURING_BUILD

import UIKit

nonisolated enum MeasuringAppMove: Equatable, Sendable {
    case leavingTheScreen
    case putAway
    case comingBack
    case back
    case filesGoOutOfReach

    var words: String {
        switch self {
        case .leavingTheScreen: "the app is about to leave the screen"
        case .putAway: "THE APP IS PUT AWAY"
        case .comingBack: "the app is coming back"
        case .back: "THE APP IS BACK"
        case .filesGoOutOfReach: "iOS says that protected files are about to go out of reach"
        }
    }
}

/// Hears the five notices from its making to its end, and passes each on with the scene it is of.
@MainActor
final class MeasuringAwayEar: NSObject {
    private let tell: @MainActor (_ move: MeasuringAppMove, _ scene: UIScene?) -> Void

    init(
        on notices: NotificationCenter, tell: @escaping @MainActor (_ move: MeasuringAppMove, _ scene: UIScene?) -> Void
    ) {
        self.tell = tell
        super.init()
        let heard: [(Selector, Notification.Name)] = [
            (#selector(leavingTheScreen), UIScene.willDeactivateNotification),
            (#selector(putAway), UIScene.didEnterBackgroundNotification),
            (#selector(comingBack), UIScene.willEnterForegroundNotification),
            (#selector(back), UIScene.didActivateNotification),
            (#selector(filesGoOutOfReach), UIApplication.protectedDataWillBecomeUnavailableNotification),
        ]
        // The notification center drops an observer of this kind by itself when the observer goes.
        for (selector, name) in heard { notices.addObserver(self, selector: selector, name: name, object: nil) }
    }

    @objc private func leavingTheScreen(_ notice: Notification) { tell(.leavingTheScreen, notice.object as? UIScene) }
    @objc private func putAway(_ notice: Notification) { tell(.putAway, notice.object as? UIScene) }
    @objc private func comingBack(_ notice: Notification) { tell(.comingBack, notice.object as? UIScene) }
    @objc private func back(_ notice: Notification) { tell(.back, notice.object as? UIScene) }
    @objc private func filesGoOutOfReach(_ notice: Notification) { tell(.filesGoOutOfReach, nil) }
}

#endif
