//
//  SearchAnswerFaces.swift
//  Variorum (Mac)
//
//  **13o — THE ANSWER SHEET'S SHARED PIECES** (moved here at 13o U3 from
//  `Features/Library/`, CLAUDE.md's shared-home rule: the book's in-place
//  answer sheet — the architect's ruling F1, "the answer sheet's small
//  sibling" — is their second consumer). Names preserved (the 3C parity
//  pattern: every pre-move pin compiles unchanged): the quiet CHIP, the
//  passage LINE, the sheet's pure rules (`LibrarySearchFace`), and the words
//  both sheets say (`SearchAnswerCopy`; `LibrarySearchCopy` forwards its
//  pre-move names).
//

import SwiftUI
import VariorumCore

/// **What every answer sheet says** — the passage line's kind words and
/// badges, the group's road, the archived facet's words. One home, so the
/// Library's sheet and the book's never speak a passage two ways.
nonisolated enum SearchAnswerCopy {
    /// **Why the answer is empty, when the field says why** (her R-980-5 —
    /// the VX-980 run, ruling P-980-1, her pick "Say why"): a field holding
    /// ONLY punctuation or symbols and no tag asks the index nothing it keeps
    /// a token of, so its empty answer says so in place of the sheet's own
    /// silence. PROVISIONAL wording — hers to pass ("provisional wording is
    /// fine for now", R-980-4).
    static let nothingSearchable = "Search looks for words and numbers, so punctuation on its own can't be found."

    /// **The empty answer's sentence** — the ONE decision every answer sheet
    /// reads (the Library's, the book's): the field's reason when it holds
    /// nothing searchable (`SearchComposer.holdsNothingSearchable`, core's one
    /// reading of the text half), else the sheet's own `silence` ("Nothing
    /// matches." · "Nothing in this book matches."), exactly as before.
    static func emptyAnswer(for question: SearchQuery?, otherwise silence: String) -> String {
        guard let question, SearchComposer.holdsNothingSearchable(question) else { return silence }
        return nothingSearchable
    }

    /// The query's echo — the words, as typed, in quotes (the mockup's
    /// `“dream”`).
    static func echo(_ words: String) -> String {
        "\u{201C}\(words)\u{201D}"
    }

    /// **A chapter row's book** (VX-1074 — PROVISIONAL A-1082-2's words):
    /// "in Video ideas", on a Library chapter row beside the chapter's name
    /// and its kind word ("chapter" — `kindWord(.chapter)`). A book's own
    /// answer names no book (it is this one).
    static func chapterBook(_ book: String) -> String { "in \(book)" }

    /// "all N ›" — the group's whole road (R-13o-9).
    static func allLines(_ n: Int) -> String { "all \(n) \u{203A}" }
    /// The open group's road closed again.
    static let fewerLines = "fewer \u{2039}"
    /// The next page of an open group's passages.
    static let moreLines = "more \u{203A}"
    static let loadingMore = "loading more\u{2026}"

    /// The badge a hit in an UNRENDERED take wears (the mockup's own).
    static let inAnotherTake = "in another take"

    /// **The quiet mark of the block a passage lives in** (VX-90 — her 13o
    /// idea, *"maybe it should say what block they're in?"*): its block's
    /// name, after the passage's words. PROVISIONAL wording (VX-819 batch 1).
    static func blockMark(_ name: String) -> String { "\u{00B7} \(name)" }

    /// What a non-prose passage IS — said before its words, so a block's
    /// name never reads as its prose (PROVISIONAL P-13o-U2-8). Takes and
    /// titles say nothing (the line is prose; the head is the title).
    static func kindWord(_ kind: SearchPassage.Kind) -> String? {
        switch kind {
        case .take, .title, .wornDay: nil
        case .takeLabel: "take label"
        case .blockName: "block name"
        case .comment: "comment"
        case .noteMeta: "floating notes"
        case .book: "book"
        case .chapter: "chapter"
        // VX-72: a saved state of a take (only under the commits facet) —
        // its line also says its day (`savepoint(day:)`, P-VX83-C6; the
        // WORD is hers — R-VX83-10: "fix it to being commits").
        case .savepoint: "commit"
        }
    }

    /// **A savepoint line's word** (VX-72, P-VX83-C6; R-VX83-10 — her "fix it
    /// to being commits": within search the rows wear the chip's word): the
    /// kind and the day it was saved — "commit · Oct 6".
    static func savepoint(day: String) -> String { "commit \u{00B7} \(day)" }
    /// VX-351 (the VX-348 run, U4): a commit line's hover leads with this
    /// verb — *Committed Oct 6, 2026 at 4:02 PM* (the commit vocabulary,
    /// R-13s-31/32).
    static let savepointHoverVerb = "Committed"

    /// An archived group's mark (only ever drawn under the facet) — and,
    /// since 13o U3, the badge an archived passage wears.
    static let archivedMark = "archived"

    /// **An archived NOTE's line under its head** (13o U3 — under the facet
    /// the rows say which they are; PROVISIONAL P-13o-U3-5's words).
    static let archivedNote = "archived note \u{2014} kept out of the Library"

    /// The archived facet's chip (D4): an invitation at rest, the armed word
    /// with its ✕ when on.
    static let archivedOff = "+ archived"
    static let archivedOn = "archived"
    static let archivedOffHelp = "Include archived notes, books and takes"
    static let archivedOnHelp = "Back to the living library \u{2014} leave the archive out"

    /// **The archived foot** (D4 — PROVISIONAL P-13o-U2-3's wording): with
    /// the facet off and archived matches present, the sheet's last line
    /// says how many places they would add, with the door.
    static func archivedFoot(_ places: Int) -> String {
        "\(places) more in the archive \u{2014}"
    }

    static let showArchived = "show archived"
}

/// **The pure rule every sheet's groups share**: a group's LINES are its
/// passages that are not its name (the head already says the name).
nonisolated enum SearchAnswerFace {
    static func lines(of passages: [SearchPassage]) -> [SearchPassage] {
        passages.filter { $0.kind != .title && $0.kind != .wornDay }
    }
}

/// **The field's tokens, read ONE way for every band's echo** (ladder round
/// 1, NIT-1 — the Library's and the book's bands each carried their own
/// words rule; one home now, beside the sheets' other shared pieces).
/// Whitespace-separated with quoted phrases kept whole (the v1 grammar's
/// own token shape), each token classified EXACTLY as `SearchQueryParser`
/// reads it — the adopted caveat: the PARSER's letter, neither old copy —
/// a `#path` is a TAG (trailing slashes trimmed), a lone `#` is a WORD,
/// and `#/` (an empty path) is NEITHER (the parser's tag branch drops it).
nonisolated enum SearchFieldWords {
    /// The band's echo: the words as typed, tags (and the dropped `#/`)
    /// aside.
    ///
    /// **VX-1069 — her ruling of P-980-B1-1, option (b) (QUESTIONS #276
    /// addendum 2): beside a tag, the words that FOLD TO NOTHING drop out of
    /// the quote** (`SearchComposer.foldsToNothing` — the index's own table).
    /// The answer was already the tag's (VX-954's `asksWords`), so `— #tag`
    /// now reads on the band exactly as `#tag` does, and `red — #tag` quotes
    /// "red". With NO tag the quote is what she typed — R-980-5's field of
    /// only punctuation keeps its “—” byte for byte.
    static func words(of text: String) -> String {
        let all = tokens(of: text)
        let words = all.filter { !isTagShaped($0) }
        guard all.contains(where: isTag) else { return words.joined(separator: " ") }
        return words.filter { !SearchComposer.foldsToNothing($0) }.joined(separator: " ")
    }

    /// The typed `#tag` paths, in the order typed.
    static func tagPaths(of text: String) -> [String] {
        tokens(of: text).filter(isTag).map(tagPath)
    }

    /// The v1 grammar's own token shape: whitespace-separated, a quoted
    /// phrase kept whole (`SearchQueryParser`'s reading).
    static func tokens(of text: String) -> [String] {
        var tokens: [String] = []
        var current = ""
        var quoted = false
        for ch in text {
            if isQuote(ch) { quoted.toggle(); current.append(ch); continue }
            if ch.isWhitespace, !quoted {
                if !current.isEmpty { tokens.append(current); current = "" }
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty { tokens.append(current) }
        return tokens
    }

    /// The parser's tag: `#` + a non-empty path once trailing slashes trim.
    static func isTag(_ token: String) -> Bool {
        isTagShaped(token) && !tagPath(token).isEmpty
    }

    /// What the parser's TAG BRANCH takes (`#/` included — it then drops
    /// it, so the token is no word either).
    static func isTagShaped(_ token: String) -> Bool {
        token.hasPrefix("#") && token.count > 1
    }

    static func tagPath(_ token: String) -> String {
        var path = String(token.dropFirst())
        while path.hasSuffix("/") { path.removeLast() }
        return path
    }

    private static func isQuote(_ ch: Character) -> Bool {
        ch == "\"" || ch == "\u{201C}" || ch == "\u{201D}"
    }
}

/// **One quiet chip** — the mockup's: a hairline-bordered label on the
/// paper, its ✕ when it can be taken off; an INVITATION (a filter not yet
/// applied) wears a dashed border and the muted ink.
struct LibrarySearchChip: View {
    let tokens: VoiceTokens
    let label: String
    var help: String? = nil
    var invitation = false
    var onTap: (() -> Void)? = nil
    var onClear: (() -> Void)? = nil
    /// VX-1109 (her R-1085-4 — a tag's colour shows wherever its name
    /// renders): a TAG chip's label in the tag's chosen ink (`TagChipTint`),
    /// on the chip's own paper; nil — every other chip, and a tag with no
    /// colour — keeps the shipped ink.
    var ink: Color? = nil

    var body: some View {
        let face = HStack(spacing: 4) {
            Text(label)
                .font(tokens.small)
                .foregroundStyle(ink ?? (invitation ? tokens.muted : tokens.ink))
                .lineLimit(1)
            if let onClear {
                Button(action: onClear) {
                    Text("\u{2715}")
                        .font(tokens.small)
                        .foregroundStyle(tokens.muted)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(help ?? "Clear")
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 1.5)
        .background(RoundedRectangle(cornerRadius: 6).fill(tokens.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(
                    tokens.line,
                    style: StrokeStyle(lineWidth: 1, dash: invitation ? [3, 2] : [])))
        .lineLimit(1)  // P-8 (R-13u4-5): a chip is one line — the label's own limit sits outside the scan's window
        .fixedSize()
        .help(help ?? "")
        Group {
            if let onTap {
                Button(action: onTap) { face }
                    .buttonStyle(.plain)
            } else {
                face
            }
        }
    }
}

/// **VX-1074 — a CHAPTER row's line**: the chapter's name · its kind word ·
/// "in ‹book›", on ONE text baseline (the book line's own grammar). In the
/// Library's Books section (`book` given) the name sits on the book titles'
/// column — the book line's glyph slot kept, empty, so a chapter row never
/// reads as a book row and the names still align. In a book's OWN answer
/// (`book` nil — D-1082-S1) there is no book to name and no book row to align
/// with: the name stands where the note groups' heads stand. Moved here from
/// `LibraryCatalogView.swift` (the book's sheet is its second consumer).
struct CatalogChapterLine: View {
    let tokens: VoiceTokens
    let name: String
    /// The kind word ("chapter", or "chapter · archived" under the facet).
    let detail: String
    /// The book it is in — nil inside that book's own answer.
    var book: String? = nil

    /// The line's words as it reads them (the DEBUG oracle's record and the
    /// pins' oracle) — her name as stored, the chrome in the voice's case.
    static func words(tokens: VoiceTokens, name: String, detail: String, book: String?) -> String {
        let head = "\(name) \u{00B7} \(tokens.chromeLabel(detail))"
        guard let book else { return head }
        return head + " \u{00B7} \(tokens.chromeLabel(SearchAnswerCopy.chapterBook(book)))"
    }

    /// **The book line's leading glyph, in its font — ONE spelling** (ladder
    /// round 1 NIT 2): the book line (`CatalogBookLine`) draws it in its muted
    /// ink, and this line's empty slot draws it hidden, so the chapter name
    /// sits on the titles' column for as long as both read this — a change to
    /// the glyph or its font moves both together. A symbol in a `Text` carries
    /// the title's own baseline (a bare `Image` would hand the stack its
    /// bottom edge). Lives here, in the shared home, beside the line it
    /// aligns: the feature reads the shared helper, never the reverse.
    static func bookGlyph(_ tokens: VoiceTokens) -> Text {
        Text(Image(systemName: "book")).font(tokens.body)
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if book != nil {
                // The book line's glyph slot, empty: the name on the titles' column.
                Self.bookGlyph(tokens)
                    .hidden()
            }
            Text(name)
                .font(tokens.body)
                .foregroundStyle(tokens.ink)
                .lineLimit(1)
            Text(tokens.chromeLabel(detail))
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
                .fixedSize()
            if let book {
                Text(tokens.chromeLabel(SearchAnswerCopy.chapterBook(book)))
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
    }
}

/// **One passage line** — its kind word where it is not prose, its snippet
/// with the matched words marked in the index's own folding (what matched
/// IS what is marked — F1), and the "in another take" badge where the hit's
/// take is not the one the note shows. A click lands it (D6).
struct LibrarySearchLine: View {
    let tokens: VoiceTokens
    let passage: SearchPassage
    /// 13o U3: the passage is archived on its own (its take or its block) —
    /// only ever under the archived facet.
    var archivedBadge = false
    let onOpen: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            if let word = LibrarySearchFace.kindLabel(kind: passage.kind, savedAt: passage.savedAt, now: Date()) {
                Text(tokens.chromeLabel(word))
                    .font(tokens.small)
                    .foregroundStyle(tokens.faint)
                    .lineLimit(1)  // P-8 (R-13u4-5): a kind word is one line
                    .fixedSize()
                    // VX-351 (her R-VX348-3): a commit's line hovers its whole
                    // fact; every other kind word hovers nothing.
                    .stampHelp(LibrarySearchFace.kindHelp(kind: passage.kind, savedAt: passage.savedAt))
            }
            // VX-90: the block's name rides INSIDE the snippet's one Text,
            // after its words — the snippet's measure (its frame, its left
            // edge, its two lines) never moves for it.
            Text(LibrarySearchFace.snippet(
                passage.snippet,
                blockMark: LibrarySearchFace.blockMark(kind: passage.kind, blockName: passage.blockName),
                tokens: tokens))
                .font(tokens.small)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            if LibrarySearchFace.isInAnotherTake(kind: passage.kind, rendered: passage.isRenderedTake) {
                badge(SearchAnswerCopy.inAnotherTake)
            }
            if archivedBadge {
                badge(SearchAnswerCopy.archivedMark)
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onOpen)
    }

    /// The mockup's quiet badge (hairline-bordered, muted).
    private func badge(_ word: String) -> some View {
        Text(tokens.chromeLabel(word))
            .font(tokens.small)
            .foregroundStyle(tokens.muted)
            .padding(.horizontal, 5)
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(tokens.line))
            .lineLimit(1)
            .fixedSize()
    }
}

/// The sheet's pure rules (pinned).
enum LibrarySearchFace {
    /// The snippet's runs as one attributed line — the matched runs on the
    /// wash in the ink, the rest muted (the mockup's `<mark>`).
    ///
    /// **VX-88 (the 13o follow-up run — D-5): newline runs fold to one space
    /// HERE, at the face.** A snippet whose window crosses a newline inside
    /// its block (I4 — newlines are content; FTS5's snippet copies the raw
    /// text) drew two tight lines, or a line and a blank one, inside one
    /// passage row while its neighbours drew one — her *"the spacing between
    /// the results is weird"* (§M5, confirmed by `SearchPassageLineRhythmTests`).
    /// The index and the composer stay byte-untouched; only what the row
    /// draws folds.
    static func snippet(_ segments: [SearchSnippetSegment], tokens: VoiceTokens) -> AttributedString {
        var line = AttributedString()
        for segment in segments {
            var run = AttributedString(foldingNewlines(segment.text))
            if segment.isMatch {
                run.foregroundColor = tokens.ink
                run.backgroundColor = tokens.wash
            } else {
                run.foregroundColor = tokens.muted
            }
            line += run
        }
        return line
    }

    /// **The snippet with its block's quiet mark** (VX-90): the snippet's
    /// own runs exactly as `snippet(_:tokens:)` draws them, then — only when
    /// a mark is given — one faint run, the mark after a gap. With no mark
    /// the line is byte-identical to the unmarked one.
    static func snippet(
        _ segments: [SearchSnippetSegment], blockMark: String?, tokens: VoiceTokens
    ) -> AttributedString {
        var line = snippet(segments, tokens: tokens)
        guard let blockMark else { return line }
        var mark = AttributedString("  " + blockMark)
        mark.foregroundColor = tokens.faint
        line += mark
        return line
    }

    /// **The block mark a passage line wears** (VX-90 — her *"maybe it
    /// should say what block they're in?"*): its block's NAME where one
    /// exists (PROVISIONAL, VX-819 batch 1). Never on a block-name hit — its
    /// words already ARE the name — and never blank; a name's own newlines
    /// fold to one space (the snippet's rule, VX-88). nil draws the line as
    /// it always was.
    static func blockMark(kind: SearchPassage.Kind, blockName: String?) -> String? {
        guard kind != .blockName, let blockName else { return nil }
        let name = foldingNewlines(blockName).trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : SearchAnswerCopy.blockMark(name)
    }

    /// **One visible separator for every newline run** (VX-88, D-5): a run of
    /// whitespace holding at least one line break — "\n", "\r\n", a blank
    /// line, U+2028/2029, with any spaces around them — becomes ONE space;
    /// whitespace without a line break is the text's own and is kept.
    static func foldingNewlines(_ text: String) -> String {
        guard text.contains(where: \.isNewline) else { return text }
        var folded = ""
        var pending = ""          // a whitespace run not yet written
        var pendingBreaks = false
        func flush() {
            folded += pendingBreaks ? " " : pending
            pending = ""
            pendingBreaks = false
        }
        for ch in text {
            if ch.isWhitespace {
                pending.append(ch)
                if ch.isNewline { pendingBreaks = true }
            } else {
                flush()
                folded.append(ch)
            }
        }
        flush()
        return folded
    }

    /// **What a passage line says before its words** (VX-72 adds the
    /// savepoint's day): the kind word, and for a savepoint its day in the
    /// one stamp-wording brain's own words (`TimeStampFace.day` — "Oct 6",
    /// the year when it is not this one). nil for prose and names.
    nonisolated static func kindLabel(
        kind: SearchPassage.Kind, savedAt: String?, now: Date,
        calendar: Calendar = JournalDay.storeCalendar, locale: Locale = .current
    ) -> String? {
        guard let word = SearchAnswerCopy.kindWord(kind) else { return nil }
        guard kind == .savepoint,
              let saved = savedAt.flatMap({ DateFormatter.variorumISO8601.date(from: $0) })
        else { return word }
        return SearchAnswerCopy.savepoint(day: TimeStampFace.day(saved, now: now, calendar: calendar, locale: locale))
    }

    /// **What a passage line's kind word HOVERS** (VX-351 — the VX-348 run,
    /// U4; her R-VX348-1/3): a savepoint's whole fact, *Committed Oct 6, 2026
    /// at 4:02 PM* — the glance says only the day. nil for every other kind
    /// (they say no stamp) and for a stamp that is not one.
    nonisolated static func kindHelp(
        kind: SearchPassage.Kind, savedAt: String?,
        calendar: Calendar = JournalDay.storeCalendar, locale: Locale = .current
    ) -> String? {
        guard kind == .savepoint else { return nil }
        return TimeStampFace.tooltip(
            labelled: SearchAnswerCopy.savepointHoverVerb, iso: savedAt,
            calendar: calendar, locale: locale)
    }

    /// **The band's counts lead** (F-W-3, the VX-83 walk's W4 oddity): the
    /// em-dash SEPARATES the counts from the query's echo — with no echo (a
    /// tag alone) the counts lead bare, never a dash with nothing before it.
    static func countsLead(_ words: String, afterEcho: Bool) -> String {
        afterEcho ? "\u{2014} " + words : words
    }

    /// A take hit the note does not render (the mockup's badge).
    static func isInAnotherTake(kind: SearchPassage.Kind, rendered: Bool) -> Bool {
        kind == .take && !rendered
    }

    /// **A passage wears the archived badge** (13o U3 — the archived facet's
    /// face, R-13o-6: *"rows say which they are"*) when something archived
    /// touches it and its GROUP is not already marked archived (an archived
    /// note says so once, under its head).
    static func wearsArchivedBadge(archived: Bool, inArchivedGroup: Bool) -> Bool {
        archived && !inArchivedGroup
    }

}
