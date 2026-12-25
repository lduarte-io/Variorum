//
//  ImportDropOutline.swift
//  Variorum (Mac) — Core/Views (the shared Mac-chrome home)
//
//  **The lit outline of a surface that takes a whole import drop** — the
//  Bookcase's board, the sidebar's column, the Snippets listing. The surface
//  draws it over itself while its own drop target says that a drag it would
//  take is held there, and only then. It takes no hits.
//

import SwiftUI

struct ImportDropOutline: View {
    let tokens: VoiceTokens

    var body: some View {
        RoundedRectangle(cornerRadius: 6)
            .strokeBorder(tokens.accent.opacity(0.6), lineWidth: 1.5)
            .padding(6)
            .allowsHitTesting(false)
    }
}
