//
//  PlainImportDrop.swift
//  Variorum (Mac)
//
//  **The plain import's drop**: a file from Finder, or words from another app.
//  It LIGHTS only while what is held would import something — an item whose own
//  type is plain text (a `.md`, a `.txt`, words). A picture or a folder is
//  taken all the same, so that the door refuses it by name, and lights nothing
//  (AppSpec §12's false-offer rule). What only the file's name or its contents
//  tell — a source file, plain text by type and not one of the door's
//  extensions; an empty file — is not known during the hold: it lights, and the
//  drop refuses it.
//

import SwiftUI
import UniformTypeIdentifiers

struct PlainImportDrop: DropDelegate {
    @Binding var lit: Bool
    /// Whether the door has anywhere to put what it reads; where it has not,
    /// nothing lights and the drop says so.
    var offers = true
    /// The door: what the drop does with what it carried, and whether it took it.
    let take: @MainActor ([NSItemProvider]) -> Bool

    static let types: [UTType] = [.fileURL, .plainText]

    func validateDrop(info: DropInfo) -> Bool {
        info.hasItemsConforming(to: Self.types)
    }

    func dropEntered(info: DropInfo) {
        // TK(macOS 27.0.1; pin: SidebarImportDropTests.theColumnLightsWhileADropThereWouldImport)
        // A text file is plain text here: it comes as its own content type.
        lit = offers && info.hasItemsConforming(to: [.plainText])
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .copy)
    }

    func dropExited(info: DropInfo) {
        lit = false
    }

    func performDrop(info: DropInfo) -> Bool {
        lit = false
        return take(info.itemProviders(for: Self.types))
    }
}
