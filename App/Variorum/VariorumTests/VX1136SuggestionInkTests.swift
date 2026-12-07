//
//  VX1136SuggestionInkTests.swift
//  VariorumTests (Mac)
//
//  VX-1136 — a tag suggestion list's row for a tag with NO chosen colour
//  draws the tag's hashed hue in the appearance the list is drawn in. Both
//  lists (the "+" popover's `TagChipAdder` and `TagInlineField`) draw their
//  rows' words through `TagSuggestionText`, so this pin draws that view.
//
//  ORACLE: the row is drawn off-screen and compared byte for byte with the
//  same words drawn by a plain `Text` in the expected ink — the one tint
//  (`TagChipTint.color`) for THIS appearance. The two appearances' inks are
//  first shown to draw differently, so a row wearing the other appearance's
//  hue cannot pass by accident.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1136 — the suggestion lists' rows wear their own appearance", .serialized, .leftWindowsLetGo)
struct VX1136SuggestionInkTests {
    private static let dates = Date(timeIntervalSince1970: 1_782_864_000)

    private static func tag(_ path: String, color: String? = nil) -> VariorumCore.Tag {
        Tag(id: "t-\(path)", name: TagChipLabel.leaf(of: path), path: path, color: color,
            createdAt: dates, updatedAt: dates)
    }

    /// One drawing, on the list's own card (the inline field's and the
    /// popover's rows both sit on a voice surface).
    private static func draw(
        _ view: some View, tokens: VoiceTokens, dark: Bool, book: TagColorBook = .empty
    ) throws -> Data {
        let framed = view
            .padding(6)
            .background(tokens.card)
            .environment(\.tagColorBook, book)
        let image = try #require(ChipInk.render(framed, dark: dark))
        return try #require(image.dataProvider?.data as Data?)
    }

    /// The same words in a given ink — the oracle's reference.
    private static func words(_ path: String, tokens: VoiceTokens, ink: Color) -> some View {
        Text(tokens.chromeLabel(path))
            .font(tokens.small)
            .foregroundStyle(ink)
            .lineLimit(1)
    }

    @Test(arguments: [ThemeVoice.terminal, .study], [false, true])
    func anUncolouredRowWearsTheHashedHueOfItsOwnAppearance(voice: ThemeVoice, dark: Bool) throws {
        let tokens = VoiceTokens.resolve(voice: voice, dark: dark)
        let plain = Self.tag("life/goals")
        let expected = try Self.draw(
            Self.words(plain.path, tokens: tokens, ink: TagChipColor.color(forPath: plain.path, dark: dark)),
            tokens: tokens, dark: dark)
        let otherAppearance = try Self.draw(
            Self.words(plain.path, tokens: tokens, ink: TagChipColor.color(forPath: plain.path, dark: !dark)),
            tokens: tokens, dark: dark)
        #expect(expected != otherAppearance, "the oracle can tell the two appearances' hues apart")

        let row = try Self.draw(TagSuggestionText(tokens: tokens, tag: plain), tokens: tokens, dark: dark)
        #expect(row == expected,
                "\(voice) \(dark ? "dark" : "light"): an uncoloured suggestion row wears its own appearance's hue")
        #expect(row != otherAppearance)
    }

    /// A tag WITH a chosen colour wears that colour's ink for the appearance,
    /// from the window's book first and its own row second — as before.
    @Test(arguments: [false, true])
    func aChosenColourRowWearsItsInk(dark: Bool) throws {
        let tokens = VoiceTokens.resolve(voice: .study, dark: dark)
        let sea = Self.tag("week/monday", color: "sea")
        let expected = try Self.draw(
            Self.words(sea.path, tokens: tokens, ink: TagColorInk.color(.sea, dark: dark)),
            tokens: tokens, dark: dark)
        #expect(try Self.draw(TagSuggestionText(tokens: tokens, tag: sea), tokens: tokens, dark: dark) == expected)
        let viaBook = try Self.draw(
            TagSuggestionText(tokens: tokens, tag: Self.tag("week/monday")),
            tokens: tokens, dark: dark, book: TagColorBook([sea]))
        #expect(viaBook == expected, "the window's book's colour is the row's colour")
    }
}
