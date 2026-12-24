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
//  every drag in the app to the same rule.
//

import SwiftUI
import UniformTypeIdentifiers

nonisolated struct NoteDragToken: Codable, Transferable, Sendable, Equatable {
    let noteID: String

    static let contentType = UTType(exportedAs: "io.lduarte.variorum.note-item")

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: contentType)
    }
}
