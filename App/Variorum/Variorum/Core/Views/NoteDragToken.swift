//
//  NoteDragToken.swift
//  Variorum (Mac) — Core/Views (the shared Mac-chrome home)
//
//  **A note's row in flight** — what the Library's and the Pool's rows drag,
//  and what the Bookcase's book row takes. The note's id travels inside a type
//  of the app's own, never as plain text: a `String` payload exports
//  `public.utf8-plain-text`, which every text receiver on the Mac takes, so
//  the id would be typed into a note's words, or minted as a note or a snippet
//  by the sidebar's import and the Snippets area. The type is declared in
//  `VariorumInfo.plist` (`DragTypeDeclarationTests`); `DragPayloadTests` holds
//  the app's drags to the same rule and names the ones that still break it.
//

import Foundation
import SwiftUI
import UniformTypeIdentifiers

nonisolated struct NoteDragToken: Codable, Transferable, Sendable, Equatable {
    let noteID: String

    static let contentType = UTType(exportedAs: "io.lduarte.variorum.note-item")

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: contentType)
    }
}

extension NoteDragToken {
    /// **The token of a drag that begins now.** `draggable` makes its payload
    /// when the drag BEGINS, never while a row draws, so this is the one moment
    /// anyone can learn which note is in flight: a target cannot read a payload
    /// while it is held. Every window hears it, since the row and the book it
    /// is dropped on stand in two of them.
    @MainActor static func began(_ noteID: String) -> NoteDragToken {
        announce(noteID)
        return NoteDragToken(noteID: noteID)
    }

    /// Tells every window's Bookcase that this note's row is being dragged.
    @MainActor static func announce(_ noteID: String) {
        NotificationCenter.default.post(
            name: .variorumNoteInFlight, object: nil, userInfo: ["noteID": noteID])
    }
}

extension Notification.Name {
    /// A note's row is being dragged (`userInfo["noteID"]`).
    static let variorumNoteInFlight = Notification.Name("variorumNoteInFlight")
}
