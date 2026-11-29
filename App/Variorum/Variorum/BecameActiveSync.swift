//
//  BecameActiveSync.swift
//  Variorum
//
//  VX-1110 B3 — ONE became-active round per click into the app (notes/plans/vx-1110/batch-b.md).
//
//  A click into the app (⌘-Tab, the Dock, a click on any window) asks for one sync round: the occasion when another
//  device's writing should arrive. The hook used to sit on the MAIN window's content, which every main window
//  instantiates — so with two main windows one activation asked for two rounds, the second landing mid-round as the
//  follow-up (T2 §1, R1). This is the hook at the app's scope instead: ONE subscription, made once by the app
//  delegate (`VariorumAppDelegate.applicationDidFinishLaunching`), calling its trigger once per activation however
//  many windows are open. The trigger is the services' `triggerSync()`, which keeps every gate it has (the restore
//  hold, the chain, the occasion before the round); with the library locked there are no services and it asks
//  for nothing.
//

import AppKit
import Combine

@MainActor
final class BecameActiveSync {
    private var subscription: AnyCancellable?

    /// Subscribes once to `NSApplication.didBecomeActiveNotification` on `center` (the default center in the app;
    /// a private one in the pins). AppKit posts it on the main thread.
    init(center: NotificationCenter = .default, trigger: @escaping @MainActor () -> Void) {
        subscription = center.publisher(for: NSApplication.didBecomeActiveNotification)
            .sink { _ in
                MainActor.assumeIsolated { trigger() }
            }
    }
}
