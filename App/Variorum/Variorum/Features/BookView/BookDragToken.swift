//
//  BookDragToken.swift
//  Variorum
//
//  **A book's own drags carry a DECLARED type** — a note or a chapter dragged
//  on a book's page, its navigator or its List. The payload's words stay the
//  book's own (`BookStructureModel.BookDrag.payload`, read by the one
//  dispatcher), but they travel inside a type of the app's own, never as
//  plain text: plain text is taken by every text receiver on the Mac — the
//  sidebar's import, an editor, the Snippets area — which would mint a note
//  or type words out of a drag that meant to move a note in its book. The
//  Book Panel's and the reorder lists' tokens are the precedent
//  (`BookPanelDragToken`, `ReorderRowToken`); the type is declared in
//  `VariorumInfo.plist` (`DragTypeDeclarationTests`).
//

import SwiftUI
import UniformTypeIdentifiers

nonisolated struct BookDragToken: Codable, Transferable, Sendable, Equatable {
    /// The model the drag left (`BookStructureModel.modelID`) — the
    /// `ReorderRowToken.listID` shape: a book's targets act only on their own
    /// model's drags, so another window's page of the same book never acts
    /// on one.
    let modelID: String
    /// The book's own payload (`BookStructureModel.BookDrag.payload`).
    let payload: String

    static let contentType = UTType(exportedAs: "io.lduarte.variorum.book-item")

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: contentType)
    }
}

extension View {
    /// **A book's drag source** — the page's cards and chapter headings, the
    /// navigator's rows, a laned gathering's List rows: `token` is made when
    /// the drag BEGINS (it records the thing in flight —
    /// `BookStructureModel.postDragPayload`), and only the book's own
    /// targets take it (`LaneDropTarget`). The drag's session END, wherever
    /// the release fell, calls `ended` (`BookStructureModel.dragEnded`): the
    /// flight is over.
    func bookDrag(
        _ token: @autoclosure @escaping () -> BookDragToken, ended: @escaping @MainActor () -> Void
    ) -> some View {
        draggable(token())
            .onDragSessionUpdated { session in
                if case .ended = session.phase { ended() }
            }
    }
}
