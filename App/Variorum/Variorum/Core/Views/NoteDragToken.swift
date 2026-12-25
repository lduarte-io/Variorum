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
    /// Tells every window's Bookcase that this note's row is being dragged: the
    /// row and the book it is dropped on can stand in two of them, and a drop
    /// target may read what it is handed only as it is dropped, never while it
    /// is held.
    @MainActor static func announce(_ noteID: String) {
        NotificationCenter.default.post(
            name: .variorumNoteInFlight, object: nil, userInfo: ["noteID": noteID])
    }
}

extension View {
    /// **A dragged note's row says which note it carries, while it is dragged.**
    /// By the drag's SESSION, never by the closure that makes `draggable`'s
    /// payload: SwiftUI keeps a row's payload for its next drag and does not run
    /// that closure again, while a session speaks at every drag, as it begins
    /// and all through the hold (`notes/plans/vx-1361/walk-2-note-row-light.md`).
    /// Its end says nothing: it can come after another row's drag has begun.
    func saysNoteInFlight(_ noteID: String) -> some View {
        onDragSessionUpdated { session in
            switch session.phase {
            case .initial, .active: NoteDragToken.announce(noteID)
            default: break
            }
        }
    }
}

extension Notification.Name {
    /// A note's row is being dragged (`userInfo["noteID"]`), said again and
    /// again while it is.
    static let variorumNoteInFlight = Notification.Name("variorumNoteInFlight")
}
