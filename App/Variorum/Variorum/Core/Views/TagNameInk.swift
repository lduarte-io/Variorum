//
//  TagNameInk.swift
//  Variorum (MAC ONLY) — Core/Views: a tag's NAME in a surface's words
//
//  A tag's chosen colour (Settings ▸ Tags) rides the one chip's pills; where
//  a surface names a tag in WORDS instead — a heading, a rule's term, a
//  picker's row, a sentence — the NAME wears that colour and the words around
//  it stay the surface's own ink (VX-1134). A tag with no chosen colour, or
//  one the window's book does not know, draws in the surface's ink exactly as
//  before. The ink is the token layer's (`TagChipTint` over `TagColorInk`),
//  measured on the voice's grounds.
//

import SwiftUI
import VariorumCore

/// **Which tag a rendering names.** By its ROW — the window's book first and
/// the row's own stored colour second (`TagColorBook.color(for:)`), for a
/// surface that holds the row — or by its id or path alone, read from the
/// window's book.
nonisolated enum TagRef: Equatable, Sendable {
    case row(Tag)
    case id(String)
    case path(String)
}

/// **One run of a surface's words**: a run that names a tag carries it; the
/// words around it carry none.
nonisolated struct TagWordsRun: Equatable, Sendable {
    var text: String
    var tag: TagRef?

    static func words(_ text: String) -> TagWordsRun { TagWordsRun(text: text, tag: nil) }
    static func tag(_ text: String, _ tag: TagRef) -> TagWordsRun { TagWordsRun(text: text, tag: tag) }
}

nonisolated enum TagNameInk {
    /// The chosen colour's ink for the named tag, or nil — the surface's own.
    @MainActor
    static func chosen(_ tag: TagRef?, book: TagColorBook, dark: Bool) -> Color? {
        switch tag {
        case .row(let row)?: TagChipTint.chosen(row, book: book, dark: dark)
        case .id(let id)?: TagChipTint.chosen(tagID: id, book: book, dark: dark)
        case .path(let path)?: TagChipTint.chosen(path: path, book: book, dark: dark)
        case nil: nil
        }
    }

    /// The runs' words, joined — what the line says.
    static func string(_ runs: [TagWordsRun]) -> String {
        runs.map(\.text).joined()
    }

    /// Paths written "#a #b", each named by its path.
    static func hashtagRuns(_ paths: [String]) -> [TagWordsRun] {
        var runs: [TagWordsRun] = []
        for (index, path) in paths.enumerated() {
            if index > 0 { runs.append(.words(" ")) }
            runs.append(.tag("#\(path)", .path(path)))
        }
        return runs
    }

    /// **The runs as one line**: a run naming a tag that has a chosen colour
    /// carries that ink; every other run carries none, so the `Text`'s own ink
    /// draws it (a run's colour outranks the view's).
    @MainActor
    static func attributed(_ runs: [TagWordsRun], book: TagColorBook, dark: Bool) -> AttributedString {
        var line = AttributedString()
        for run in runs {
            var piece = AttributedString(run.text)
            if let ink = chosen(run.tag, book: book, dark: dark) {
                piece.swiftUI.foregroundColor = ink
            }
            line += piece
        }
        return line
    }
}

/// **A tag's name, standing alone** (a heading, a term, a row): its chosen
/// ink, else `fallback` — the surface's own ink.
struct TagNameText: View {
    let text: String
    let tag: TagRef?
    let fallback: Color

    @Environment(\.tagColorBook) private var book
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Text(text)
            .foregroundStyle(TagNameInk.chosen(tag, book: book, dark: scheme == .dark) ?? fallback)
    }
}

/// **Words that name tags** (a sentence, a rule read aloud): each named tag
/// in its chosen ink, every other word in `fallback`.
struct TagWordsText: View {
    let runs: [TagWordsRun]
    let fallback: Color

    @Environment(\.tagColorBook) private var book
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Text(TagNameInk.attributed(runs, book: book, dark: scheme == .dark))
            .foregroundStyle(fallback)
    }
}
