//
//  NoteRowClickModifiers.swift
//  Variorum (Mac)
//
//  **The modifiers a row click carried** — moved here from the Library's
//  `NoteRowSelection.swift` by VX-1096 (the VX-1101 run, batch 2), verbatim
//  and by the same name: the shared note row's click shell
//  (`CatalogNoteRowShell`, in `CatalogNoteLine.swift`) hands one to every
//  host — the Library's rows, a book's List — and the book's Arrivals review
//  reads it too, so it belongs in the shared home rather than in one feature.
//  The rules that READ it (`NoteRowIntent`, `NoteRowSelection` — what a click
//  means for the Library's pick) stay the Library's.
//

#if canImport(AppKit)
import AppKit
#endif
import Foundation

/// The modifiers a row click carried. A value of our own rather than
/// `NSEvent.ModifierFlags` so the rules below are pure and testable, with the
/// one impure read named and isolated in `current`.
nonisolated struct NoteRowClickModifiers: Equatable, Sendable {
    var command = false
    var shift = false

    static let none = NoteRowClickModifiers()
    static let command_ = NoteRowClickModifiers(command: true)
    static let shift_ = NoteRowClickModifiers(shift: true)

    #if canImport(AppKit)
    /// **THE ONE IMPURE LINE.** SwiftUI's `onTapGesture` never reports
    /// modifiers, and layering `TapGesture().modifiers(.command)` on top of an
    /// existing tap makes the answer depend on gesture-priority ordering — two
    /// mechanisms deciding one question. `NSEvent.modifierFlags` is the
    /// keyboard's current state, read synchronously inside the click's own
    /// handling, which is when it is true.
    @MainActor
    static var current: NoteRowClickModifiers {
        let flags = NSEvent.modifierFlags
        return NoteRowClickModifiers(
            command: flags.contains(.command), shift: flags.contains(.shift))
    }
    #endif
}
