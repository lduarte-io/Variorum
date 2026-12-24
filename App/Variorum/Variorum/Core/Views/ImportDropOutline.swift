//
//  ImportDropOutline.swift
//  Variorum (Mac) — Core/Views (the shared Mac-chrome home)
//
//  **The lit outline of a surface that takes a whole import drop** — the
//  Bookcase's board, the sidebar's column. The surface draws it over itself
//  while its own drop target says a drag it would take is held there, and only
//  then (AppSpec §12's false-offer rule: an outline lights only where the drop
//  would act). It takes no hits.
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
