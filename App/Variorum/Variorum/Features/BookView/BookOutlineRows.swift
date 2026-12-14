//
//  BookOutlineRows.swift
//  Variorum
//
//  Outline's rows: one row per chapter heading, unfiled heading, tag-path
//  heading, lane heading and note, in the page's order, each carrying the
//  anchor id the page lands on — and each ONE direct child of the column
//  (`BookView`'s one `ForEach` over these rows, keyed by the row's id), so a
//  landing reaches any row by its identity and a row keeps that identity,
//  and its state, whatever is inserted, removed, expanded or collapsed
//  around it. Pure, so the rows are pinned rather than observed; the
//  grouping itself is still `BookStructureModel.grouped` (chapters),
//  `BookLanes.grouped` (lanes) and `sectionHeader(at:)`'s rule (tag paths) —
//  nothing here re-decides an order.
//
//  Why no lazy container (measured on the dev store): a `LazyVStack`
//  estimates every row it has not realized at the AVERAGE of the rows it has
//  measured. Cards are ~100 pt and an expanded story ~20,000 pt; once a few
//  stories were measured its content estimate inflated toward rows × average
//  (26 rows → ~126,000 pt against ~50,000 real), every far target's position
//  was off by tens of thousands of points, and no scroll request could
//  realize it. So every row virtualizes ITSELF at a height the manifest
//  knows: a small row through `OutlineRunRow`, an expanded note through its
//  own row (`OutlinePostRow`: a placeholder of its remembered height when far
//  from the viewport, the real surface when near — P3 for the heavy unit,
//  exact geometry for the column).
//

import Foundation
import VariorumCore

nonisolated enum BookOutlineRows {
    enum Row: Identifiable, Equatable {
        /// A real chapter heading (curated books with live sections).
        case chapter(ReadingSection)
        /// The trailing "unfiled" heading (ratified: strays trail).
        case unfiledHeading
        /// A smart book's tag-path heading (`grouping_tag_id` sectioning).
        /// `ordinal` is the index of its first note (the Library's info panel
        /// spells its own ids from it); `occurrence` is how many headings of
        /// the same path stand above it in the page's order — a path recurs
        /// only when the order is not by path.
        case tagHeading(path: String, ordinal: Int, occurrence: Int)
        /// **VX-1037 — a laned gathering's LANE heading** (L-4: "a lane heading
        /// where a chapter heading stands"), the empty ones too (R-1036-41).
        /// Its anchor lives in the chapter namespace (`BookLanes.key`).
        case lane(Queries.LaneHeading)
        /// One note's row — a card, or the expanded note.
        case note(Queries.ReadingEntry)

        /// The landing anchor — what `scrollTo` targets and what the
        /// geometry oracle reports under — and the row's identity in the
        /// column, so it must not move when a row is inserted, removed or
        /// moved above it: a tag-path heading is the n-th heading of its path
        /// (A-1232-10), never its first note's index, which every insert above
        /// it shifts. Its occurrence's digits end at the first `-`, so no two
        /// headings share an id, and no other anchor starts `path-`.
        var id: String {
            switch self {
            case .chapter(let section): Self.chapterAnchor(section.id)
            case .unfiledHeading: "unfiled"
            case .tagHeading(let path, _, let occurrence): "path-\(occurrence)-\(path)"
            case .lane(let lane): Self.chapterAnchor(BookLanes.key(lane.index))
            case .note(let entry): Self.noteAnchor(entry.postID)
            }
        }

        static func chapterAnchor(_ sectionID: String) -> String { "chapter-\(sectionID)" }
        static func noteAnchor(_ postID: String) -> String { "page-\(postID)" }

        /// The tag a tag-path heading names (VX-1134 — its title wears the
        /// tag's chosen colour); every other row names none here (a lane's
        /// heading reads its one tag through `BookLanes.oneTagID`).
        var namedTag: TagRef? {
            if case .tagHeading(let path, _, _) = self { return .path(path) }
            return nil
        }
    }

    /// Chaptered books: each group's heading (or the unfiled heading), then
    /// its notes — `grouped`'s order, rendered.
    static func rows(
        grouped: [(section: ReadingSection?, entries: [Queries.ReadingEntry])]
    ) -> [Row] {
        var result: [Row] = []
        for group in grouped {
            if let section = group.section {
                result.append(.chapter(section))
            } else {
                result.append(.unfiledHeading)
            }
            result.append(contentsOf: group.entries.map { .note($0) })
        }
        return result
    }

    /// Flat books (smart, or curated without chapters): a tag-path heading
    /// where the section differs from the previous entry's (the
    /// `sectionHeader(at:)` rule, restated over the whole list so the row
    /// list is one pure value).
    static func rows(flat entries: [Queries.ReadingEntry]) -> [Row] {
        var result: [Row] = []
        var headings: [String: Int] = [:]
        for (i, entry) in entries.enumerated() {
            if let path = entry.sectionPath,
               i == 0 || entries[i - 1].sectionPath != path {
                let occurrence = headings[path, default: 0]
                headings[path] = occurrence + 1
                result.append(.tagHeading(path: path, ordinal: i, occurrence: occurrence))
            }
            result.append(.note(entry))
        }
        return result
    }

    /// **VX-1037 — a laned gathering**: each lane's heading (every lane, the
    /// empty ones too), then the notes the assembly filed under it; the
    /// trailing "unfiled" heading only while it holds a note (L-9) —
    /// `BookLanes.grouped`'s order, rendered.
    static func rows(
        lanes: [Queries.LaneHeading], entries: [Queries.ReadingEntry]
    ) -> [Row] {
        var result: [Row] = []
        for group in BookLanes.grouped(entries: entries, lanes: lanes) {
            if let lane = group.lane {
                result.append(.lane(lane))
            } else {
                result.append(.unfiledHeading)
            }
            result.append(contentsOf: group.entries.map { .note($0) })
        }
        return result
    }

    // MARK: - The card's preview (row 45) and the gutter's line (row 13)

    /// The words a collapsed card previews (the correction round, row 45 —
    /// "A Scandal in Bohemia" previewed as "I."): the first ~`words` words
    /// ACROSS the note's leading blocks, skipping a LONE heading or numeral
    /// block at the front (a markdown heading; or a one-/two-word stub such
    /// as `I.`, `II`, `1.`), joined across block breaks by a space, with an
    /// ellipsis where the note goes on. Derived at read time from the
    /// rendered texts, never stored. A note that is ONLY a stub previews the
    /// stub (never an empty card).
    static func cardPreview(blocks: [String], words limit: Int = 40) -> String {
        let texts = blocks
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard !texts.isEmpty else { return "" }
        var leading = texts[...]
        // Skip stubs at the front — but never the whole note.
        while leading.count > 1, let first = leading.first, isLoneHeadingOrNumeral(first) {
            leading = leading.dropFirst()
        }
        var pieces: [String] = []
        var budget = limit
        var truncated = false
        for text in leading {
            // The block's words, as ranges, so the slice keeps its own
            // punctuation and spacing.
            var ranges: [Range<String.Index>] = []
            text.enumerateSubstrings(in: text.startIndex..., options: .byWords) { _, range, _, stop in
                ranges.append(range)
                if ranges.count > budget { stop = true }
            }
            if ranges.count > budget {
                let cut = ranges[budget - 1].upperBound
                pieces.append(String(text[..<cut]))
                truncated = true
                budget = 0
                break
            }
            pieces.append(text)
            budget -= ranges.count
            if budget <= 0 {
                // Exactly at the cap — anything after this block is elided.
                truncated = leading.last != text
                break
            }
        }
        let joined = pieces
            .map { $0.replacingOccurrences(of: "\n", with: " ") }
            .joined(separator: " ")
        return truncated ? joined + "…" : joined
    }

    /// A block that is a heading or a numeral by itself: a markdown heading
    /// line (`NoteIndexOutline`'s rule), or at most two "words" in at most
    /// twelve characters — `I.`, `II`, `1.`, `Part 2`, `Chapter 3`. Ladder
    /// R1-13: a short SENTENCE — one that ends in a full stop, a question
    /// or an exclamation mark and is not a lone numeral-like token — is a
    /// preview, never a stub (`Dear reader.` and `Chapter one.` open the
    /// card; `I.` and `IV.` still do not).
    static func isLoneHeadingOrNumeral(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.contains("\n") else { return false }
        if NoteIndexOutline.headingLevel(of: trimmed) != nil { return true }
        guard trimmed.count <= 12 else { return false }
        var words = 0
        trimmed.enumerateSubstrings(
            in: trimmed.startIndex..., options: [.byWords, .substringNotRequired]
        ) { _, _, _, _ in words += 1 }
        guard words <= 2 else { return false }
        if let last = trimmed.last, ".!?".contains(last) {
            // A terminated text is a sentence unless what precedes the mark
            // is one numeral-like token: digits, or a Roman numeral.
            let body = trimmed.dropLast().trimmingCharacters(in: .whitespaces)
            return isNumeralToken(body)
        }
        return true
    }

    /// `1`, `12`, `I`, `IV`, `XLII` — never `one`, never two words. Ladder
    /// R2-11: a Roman numeral is UPPERCASE and at most five letters — a
    /// word that happens to spell in I·V·X·L·C·D·M (`Mild.`, `Dim.`,
    /// `Civic.`, `Mimic.`) is a sentence and previews like one; `iv.` is
    /// prose too (a numeral heading is set in capitals).
    private static func isNumeralToken(_ token: String) -> Bool {
        guard !token.isEmpty, !token.contains(" ") else { return false }
        if token.allSatisfy(\.isNumber) { return true }
        let roman = Set("IVXLCDM")
        return token.count <= 5 && token.allSatisfy { roman.contains($0) }
    }

    // (The details gutter's line LEFT this file at 18d batch 1: U-17 retires
    // the gutter entirely and state 2 of the sidebar's note box carries the
    // note's facts now, so the function moved to its only remaining consumer
    // — `NoteBoxCopy.takesLine` — rather than being called across a feature
    // boundary. Its claim and its pin are unchanged; the pin moved with it.)

    // MARK: - The navigator's duplicate line (row 8)

    /// Does this chapter's ONE note say the chapter's name? Then the
    /// navigator collapses the note line INTO the chapter row (the Sherlock
    /// book: chapter "A Scandal in Bohemia" over note "A Scandal in
    /// Bohemia"); the chapter row opens the note. `BookNaming.key` is the
    /// comparison — ends-trimmed, case-folded — so the field guide's
    /// differently-named chapters and notes are untouched.
    static func noteLineCollapsesIntoChapter(
        section: ReadingSection, entries: [Queries.ReadingEntry]
    ) -> Bool {
        guard entries.count == 1, let only = entries.first else { return false }
        return BookNaming.sameName(only.displayTitle, section.name)
    }

    /// What a navigator NOTE row does — and a one-note chapter's COLLAPSED
    /// row, which IS that note's row (row 8) — decided by the TAB.
    enum NavigatorRowAct: Equatable {
        /// Outline (and Index, where the navigator is hidden): open the
        /// note for editing — focus + reveal, as row 8 built it.
        case openTheNote
        /// The spread ("Book"): page-jump to the note (13b 4F).
        case showOnSpread
        /// Read ▸ Scroll: the flow lands on the story — its chapter's
        /// heading when it opens the chapter, the same landing road the
        /// chapter rows use (`FlowRows.landingAnchor`).
        case landTheFlow
        /// Read ▸ Pages: the reader turns to the story's first page.
        case turnThePages
        /// **VX-1084 — List**: the row is selected and brought into view (the
        /// List takes the reveal — its selection, as a row click makes it);
        /// the navigator never leaves List (PROVISIONAL P-1036-B3-4).
        case showInList
    }

    /// **R-cor-17 (2026-09-02, her ruling on round 2's R2-10):** in the
    /// book's READ tab — Scroll AND Pages — a navigator note row LANDS THE
    /// READ PAGE at that story; chapter rows and note rows alike land it,
    /// and the navigator NEVER leaves Read (a note row used to take the
    /// note-open road into Outline — batch H's door piece had made only
    /// the collapsed one-note chapter row the chapter's act in Read, and
    /// round 2 recorded the three-way seam). Outline keeps opening the
    /// note for editing; the spread keeps its page-jump — and the collapsed
    /// one-note chapter row takes the NOTE row's act in every tab (it IS
    /// the note's row), which also closes the reviewer's spread half of the
    /// seam (it left the Book tab for Outline while a plain note row there
    /// page-jumped). Pure; pinned.
    static func navigatorNoteRowAct(
        mode: BookStructureModel.ViewMode, readForm: BookStructureModel.ReadForm
    ) -> NavigatorRowAct {
        // Pattern matches, not `==`: the models' Equatable conformances are
        // main-actor isolated and this brain is nonisolated.
        switch mode {
        case .read:
            if case .pages = readForm { return .turnThePages }
            return .landTheFlow
        case .spread:
            return .showOnSpread
        case .outline, .index:
            return .openTheNote
        case .list:
            return .showInList
        }
    }
}
