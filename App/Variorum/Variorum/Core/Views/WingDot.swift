//
//  WingDot.swift
//  Variorum (Mac) — Core/Views (the masthead ▾ list on both hosts, ⌘L's sheet
//  and Settings ▸ Wings draw it)
//
//  **A wing's colour dot** (VX-1088, P-1086-A-4): the legend for the colour a
//  wing wears elsewhere. Its ink is the wing's colour through the token layer
//  (`TagColorInk`) for the appearance it is drawn in — never a literal. The
//  dot names nothing: the row beside it already names the wing, so it is
//  hidden from VoiceOver.
//
//  A menu draws an image in one ink (a template) unless the image says it is
//  not one, so the ▾ list's dot is an `NSImage` drawn by hand, marked
//  non-template, that resolves its ink against the appearance it is drawn in;
//  a menu row carries one image, so a row's mark (the pending glyph or the
//  shared icon — `WingSwitcherMenu.rowMark`) is drawn after the dot in the
//  same image, in the label ink.
//

import AppKit
import SwiftUI
import VariorumCore

enum WingDot {
    /// The dot's diameter.
    static let diameter: CGFloat = 8
    /// The menu image's height (the menu's own small-icon line).
    static let menuHeight: CGFloat = 12
    /// The gap between the dot and a mark.
    static let markGap: CGFloat = 4

    /// **The ▾ list's image for one wing**: the dot, then the mark when there
    /// is one. Non-template, so the menu keeps its colour.
    @MainActor
    static func menuImage(_ color: TagColorChoice, mark: String?) -> NSImage {
        let light = NSColor(TagColorInk.color(color, dark: false))
        let dark = NSColor(TagColorInk.color(color, dark: true))
        let symbol = mark.flatMap { NSImage(systemSymbolName: $0, accessibilityDescription: nil) }?
            .withSymbolConfiguration(NSImage.SymbolConfiguration(paletteColors: [.labelColor]))
        let markWidth = symbol.map { $0.size.width * menuHeight / max($0.size.height, 1) } ?? 0
        let width = diameter + (symbol == nil ? 0 : markGap + markWidth)
        let image = NSImage(size: NSSize(width: width, height: menuHeight), flipped: false) { rect in
            let isDark = NSAppearance.currentDrawing().bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            (isDark ? dark : light).setFill()
            NSBezierPath(ovalIn: NSRect(
                x: 0, y: (rect.height - diameter) / 2, width: diameter, height: diameter)).fill()
            if let symbol {
                symbol.draw(in: NSRect(x: diameter + markGap, y: 0, width: markWidth, height: rect.height))
            }
            return true
        }
        image.isTemplate = false
        return image
    }
}

/// **The dot as a view** — ⌘L's sheet and Settings ▸ Wings.
struct WingDotView: View {
    let color: TagColorChoice
    var diameter: CGFloat = WingDot.diameter
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Circle()
            .fill(TagColorInk.color(color, dark: scheme == .dark))
            .frame(width: diameter, height: diameter)
            .accessibilityHidden(true)
    }
}
