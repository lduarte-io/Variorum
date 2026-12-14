//
//  TakesFindKeyHold.swift
//  Variorum
//
//  The find bar's key hold: the keys typed after ⌘F, until the bar's field
//  holds the keyboard.
//

import AppKit
import SwiftUI

/// The hold's pure rules.
nonisolated enum TakesFindKeyHoldRule {
    /// What the hold does with one event while it holds.
    enum Verdict: Equatable, Sendable {
        case keep
        case passThrough
        case endByPointer
    }

    /// What one kept key does to the find's query where it lands without the
    /// field.
    enum Typed: Equatable, Sendable {
        case text(String)
        case deleteBackward
        case deleteForward
        case other
    }

    /// One kept key, as the event carried it.
    struct KeyStroke: Equatable, Sendable {
        var characters: String
        var keyCode: UInt16
        var modifiers: NSEvent.ModifierFlags
    }

    static let deleteBackwardKeyCode: UInt16 = 51
    static let deleteForwardKeyCode: UInt16 = 117

    static func verdict(
        type: NSEvent.EventType, modifiers: NSEvent.ModifierFlags, inHoldWindow: Bool
    ) -> Verdict {
        .passThrough
    }

    static func typed(characters: String, keyCode: UInt16) -> Typed { .other }

    static func typed(_ strokes: [KeyStroke], layout: Data?) -> [Typed] { [] }

    static func query(_ query: String, typing keys: [Typed]) -> String { query }

    static func currentLayoutData() -> Data? { nil }
}

/// The hold's door.
@MainActor
final class TakesFindKeyHold {
    static var bound: Duration { TakesFindBar.askAgainBound * 10 }

    #if DEBUG
    static var monitorsInstalled = 0
    #endif

    weak var window: NSWindow?
    var center: NotificationCenter = .default
    var fieldHoldsKeyboard: () -> Bool = { false }
    var landInQuery: ([TakesFindKeyHoldRule.Typed]) -> Void = { _ in }
    var layout: () -> Data? = { TakesFindKeyHoldRule.currentLayoutData() }

    private(set) var keysKept = 0
    private(set) var keysHandedToTheField = 0
    private(set) var keysLandedInTheQuery = 0

    var isHolding: Bool { false }

    func arm() {}

    func fieldTookTheKeyboard() {}

    func end() {}
}
