//
//  VX1134TagNameInkTests.swift
//  VariorumTests (Mac)
//
//  VX-1134 — where a surface names a tag in WORDS (a heading, a rule's term,
//  a picker's row, a sentence), the tag's NAME wears its chosen colour and the
//  words around it keep the surface's ink; a tag with no colour draws exactly
//  as before. One road: `Core/Views/TagNameInk.swift`.
//
//  What these pin:
//  · the road — which colour a named tag reads (by row: the window's book
//    first, the row second; by id or path: the book), the runs' colours, and
//    DRAWN off-screen: no colour draws byte for byte the plain words, a chosen
//    colour changes the name's pixels and leaves the words before it alone;
//  · each site's decision — which tag its rendering names (the book headings,
//    the Index's groups and its label, the rule read aloud, the Lanes rows,
//    the filter bar's target, the pickers' options, the Snippets filter's
//    words, the workbench's hashtags);
//  · the sweep — every host the record lists as FIXED draws its tag names
//    through the road (a source walk, the chrome lints' kind: a host that
//    drops the road turns it red).
//
//  An Improvement: the old tree had no road, so these are red on old by
//  construction (they do not compile against it).
//

import AppKit
import Dependencies
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1134 — a tag's name wears its chosen colour where it is named in words", .serialized, .leftWindowsLetGo)
struct VX1134TagNameInkTests {
    private static let dates = Date(timeIntervalSince1970: 1_782_864_000)

    private static func tag(_ id: String, _ path: String, color: String? = nil) -> VariorumCore.Tag {
        Tag(id: id, name: TagChipLabel.leaf(of: path), path: path, color: color,
            createdAt: dates, updatedAt: dates)
    }

    /// Monday wears rose; tuesday has no colour.
    private static let book = TagColorBook([
        tag("a", "week/monday", color: "rose"), tag("b", "week/tuesday"),
    ])

    // MARK: - The road

    @Test(arguments: [false, true])
    func theRoadReadsTheBookByRowIdAndPath(dark: Bool) {
        let rose = TagColorInk.color(.rose, dark: dark)
        #expect(TagNameInk.chosen(.id("a"), book: Self.book, dark: dark) == rose)
        #expect(TagNameInk.chosen(.path("week/monday"), book: Self.book, dark: dark) == rose)
        #expect(TagNameInk.chosen(.row(Self.tag("a", "week/monday")), book: Self.book, dark: dark) == rose,
                "the book's live choice beats a one-shot row")
        #expect(TagNameInk.chosen(.row(Self.tag("z", "elsewhere", color: "sea")), book: Self.book, dark: dark)
                == TagColorInk.color(.sea, dark: dark), "a tag the book does not know wears its row's own")
        #expect(TagNameInk.chosen(.row(Self.tag("b", "week/tuesday", color: "plum")), book: Self.book, dark: dark)
                == nil, "a colour taken off since the row was read")
        #expect(TagNameInk.chosen(.id("b"), book: Self.book, dark: dark) == nil)
        #expect(TagNameInk.chosen(.path("nowhere"), book: Self.book, dark: dark) == nil)
        #expect(TagNameInk.chosen(nil, book: Self.book, dark: dark) == nil)
    }

    private typealias SwiftUIColor = AttributeScopes.SwiftUIAttributes.ForegroundColorAttribute

    /// The coloured pieces of a line, in order, with their colour.
    private static func coloured(_ line: AttributedString) -> [(text: String, ink: Color)] {
        line.runs.compactMap { run -> (text: String, ink: Color)? in
            guard let ink = run[SwiftUIColor.self] else { return nil }
            return (text: String(line[run.range].characters), ink: ink)
        }
    }

    @Test(arguments: [false, true])
    func onlyANamedTagWithAColourCarriesOne(dark: Bool) {
        let runs: [TagWordsRun] = [
            .words("Gathers from: "), .tag("#week/monday", .id("a")),
            .words(" and "), .tag("#week/tuesday", .id("b")),
        ]
        let line = TagNameInk.attributed(runs, book: Self.book, dark: dark)
        #expect(String(line.characters) == "Gathers from: #week/monday and #week/tuesday")
        #expect(String(line.characters) == TagNameInk.string(runs))
        let inked = Self.coloured(line)
        #expect(inked.map(\.text) == ["#week/monday"], "the words around a name, and an uncoloured name, carry none")
        #expect(inked.first?.ink == TagColorInk.color(.rose, dark: dark))
        #expect(Self.coloured(TagNameInk.attributed(runs, book: .empty, dark: dark)).isEmpty)
    }

    @Test func hashtagsAreNamedByTheirPaths() {
        let runs = TagNameInk.hashtagRuns(["week/monday", "garden"])
        #expect(runs == [.tag("#week/monday", .path("week/monday")), .words(" "), .tag("#garden", .path("garden"))])
        #expect(TagNameInk.string(runs) == "#week/monday #garden")
        #expect(TagNameInk.hashtagRuns([]).isEmpty)
    }

    // MARK: - The road, drawn

    private static func draw(_ view: some View, tokens: VoiceTokens, dark: Bool, book: TagColorBook) throws -> CGImage {
        let framed = view
            .padding(6)
            .background(tokens.surface)
            .environment(\.tagColorBook, book)
        return try #require(ChipInk.render(framed, dark: dark))
    }

    private static func bytes(_ image: CGImage) throws -> Data {
        try #require(image.dataProvider?.data as Data?)
    }

    /// The image's pixels in columns `0..<columns`, row by row.
    private static func leftColumns(_ image: CGImage, _ columns: Int) throws -> [UInt8] {
        let data = try bytes(image)
        let perPixel = image.bitsPerPixel / 8
        var out: [UInt8] = []
        for y in 0..<image.height {
            let start = y * image.bytesPerRow
            out.append(contentsOf: data[start..<(start + min(columns, image.width) * perPixel)])
        }
        return out
    }

    /// **No colour = today's look**: a sentence naming an uncoloured tag, and a
    /// lone uncoloured name, draw byte for byte what the plain words drew in
    /// the surface's ink.
    @Test(arguments: [ThemeVoice.terminal, .study], [false, true])
    func noColourDrawsExactlyAsBefore(voice: ThemeVoice, dark: Bool) throws {
        let tokens = VoiceTokens.resolve(voice: voice, dark: dark)
        let runs: [TagWordsRun] = [.words("Gathers from: "), .tag("#week/tuesday", .id("b"))]
        let words = try Self.bytes(Self.draw(
            TagWordsText(runs: runs, fallback: tokens.ink).font(tokens.small),
            tokens: tokens, dark: dark, book: Self.book))
        let plain = try Self.bytes(Self.draw(
            Text(TagNameInk.string(runs)).font(tokens.small).foregroundStyle(tokens.ink),
            tokens: tokens, dark: dark, book: Self.book))
        #expect(words == plain)
        let name = try Self.bytes(Self.draw(
            TagNameText(text: "#week/tuesday", tag: .id("b"), fallback: tokens.accent).font(tokens.small),
            tokens: tokens, dark: dark, book: Self.book))
        let namePlain = try Self.bytes(Self.draw(
            Text("#week/tuesday").font(tokens.small).foregroundStyle(tokens.accent),
            tokens: tokens, dark: dark, book: Self.book))
        #expect(name == namePlain)
    }

    /// **A chosen colour inks the name and only the name**: the sentence
    /// changes, the words before the name draw the same pixels, and a lone
    /// name draws as the plain words in the tag's ink.
    @Test(arguments: [ThemeVoice.terminal, .study], [false, true])
    func aChosenColourInksTheNameAndOnlyTheName(voice: ThemeVoice, dark: Bool) throws {
        let tokens = VoiceTokens.resolve(voice: voice, dark: dark)
        let lead = "Gathers from:"
        let runs: [TagWordsRun] = [.words(lead + " "), .tag("#week/monday", .id("a"))]
        let sentence = TagWordsText(runs: runs, fallback: tokens.ink).font(tokens.small)
        let inked = try Self.draw(sentence, tokens: tokens, dark: dark, book: Self.book)
        let uninked = try Self.draw(sentence, tokens: tokens, dark: dark, book: .empty)
        #expect(try Self.bytes(inked) != Self.bytes(uninked), "the name's colour shows")
        let leadImage = try Self.draw(
            Text(lead).font(tokens.small).foregroundStyle(tokens.ink), tokens: tokens, dark: dark, book: .empty)
        // The lead's own drawing (its padding included) less its trailing
        // padding: the columns that hold only the words before the name.
        let columns = leadImage.width - Int(6 * ChipInk.scale)
        #expect(try Self.leftColumns(inked, columns) == Self.leftColumns(uninked, columns),
                "the words before the name keep their pixels")

        let name = try Self.bytes(Self.draw(
            TagNameText(text: "#week/monday", tag: .id("a"), fallback: tokens.accent).font(tokens.small),
            tokens: tokens, dark: dark, book: Self.book))
        let nameInRose = try Self.bytes(Self.draw(
            Text("#week/monday").font(tokens.small).foregroundStyle(TagColorInk.color(.rose, dark: dark)),
            tokens: tokens, dark: dark, book: Self.book))
        #expect(name == nameInRose)
    }

    // MARK: - Each site's decision

    private static func entry(
        _ id: String, path: String? = nil, sectionID: String? = nil, laneIndex: Int? = nil
    ) -> Queries.ReadingEntry {
        Queries.ReadingEntry(
            postID: id, title: id, entryDate: nil, sectionPath: path, sectionID: sectionID,
            laneIndex: laneIndex)
    }

    /// The book's headings: a tag-path section names its tag by path, a
    /// one-tag lane by id (as before); a longer lane, "unfiled" and a note none.
    @Test func theBookHeadingsNameTheirTags() {
        typealias Kind = BookListRows.Heading.Kind
        #expect(Kind.tagPath("week/monday").namedTag == .path("week/monday"))
        #expect(Kind.lane(.init(index: 0, name: "m", lane: .init(rule: .tag("a")))).namedTag == .id("a"))
        #expect(Kind.lane(.init(index: 0, name: "m", lane: .init(rule: .or([.tag("a"), .tag("b")])))).namedTag
                == nil)
        #expect(Kind.unfiled.namedTag == nil)
        #expect(BookOutlineRows.rows(flat: [Self.entry("n", path: "week")]).first?.namedTag == .path("week"))
        #expect(BookOutlineRows.Row.unfiledHeading.namedTag == nil)
        #expect(BookOutlineRows.Row.note(Self.entry("n")).namedTag == nil)
    }

    /// **The Index's lane headings name their tag as the page's and List's
    /// do** (`BookLanes.oneTagID`): a one-tag lane's heading carries its tag
    /// by id — so it wears the tag's chosen colour — and so does its column
    /// row; a longer rule and "unfiled" name none. RED ON OLD: the Index built
    /// a laned gathering's groups as chapters, naming no tag.
    @Test func theIndexsOneTagLaneHeadingsNameTheirTag() {
        let headings = [
            Queries.LaneHeading(index: 0, name: "monday", lane: .init(rule: .tag("a"))),
            Queries.LaneHeading(index: 1, name: "midweek", lane: .init(rule: .or([.tag("b"), .tag("c")]))),
        ]
        let lanes: [(section: ReadingSection?, entries: [Queries.ReadingEntry])] = [
            (BookLanes.displaySection(headings[0], readingID: "g"), [Self.entry("n1", laneIndex: 0)]),
            (BookLanes.displaySection(headings[1], readingID: "g"), [Self.entry("n2", laneIndex: 1)]),
            (nil, [Self.entry("n3")]),
        ]
        let groups = BookIndexColumn.groups(lanes: lanes, headings: headings)
        #expect(groups.map(\.title) == ["monday", "midweek", "unfiled"], "the lanes' order and names, unchanged")
        #expect(groups.map(\.tag) == [.id("a"), nil, nil],
                "a one-tag lane names its tag; a longer rule and unfiled none")
        let rows = BookIndexColumn.rows(groups: groups, collapsed: [], filter: "")
        #expect(rows.first?.tag == .id("a"), "the column's lane row carries its tag")
    }

    /// The Index: a tag-path run's heading names its path — never a chapter's
    /// or a lane's name riding `sectionPath` — and its column row carries it; a
    /// family child names its path, "other" none; the label names the family.
    @Test func theIndexHeadingsAndLabelNameTheirTags() {
        let runs = BookIndexColumn.groups(flat: [
            Self.entry("a", path: "week"), Self.entry("b"),
            Self.entry("c", path: "One", sectionID: "s1"), Self.entry("d", path: "monday", laneIndex: 0),
        ])
        #expect(runs.map(\.title) == ["week", nil, "One", "monday"])
        #expect(runs.map(\.tag) == [.path("week"), nil, nil, nil])
        let rows = BookIndexColumn.rows(groups: runs, collapsed: [], filter: "")
        #expect(rows.first?.tag == .path("week"), "the column's heading row carries its group's tag")
        #expect(BookIndexColumn.groups(chapters: [(nil, [Self.entry("a")])]).map(\.tag) == [nil])

        let status = Self.tag("s", "status")
        let family = BookIndexGroupingBrain.groups(
            entries: [Self.entry("n1"), Self.entry("n2"), Self.entry("n3")],
            sections: ["n1": "status/draft", "n2": "status/done"], family: status)
        #expect(family.map(\.title) == ["#status/done", "#status/draft", "other"])
        #expect(family.map(\.tag) == [.path("status/done"), .path("status/draft"), nil])

        #expect(BookIndexGroupingBrain.labelTag(.tagFamily(status), chaptersActive: false, stored: nil) == status)
        #expect(BookIndexGroupingBrain.labelTag(.shipped, chaptersActive: false, stored: status) == status)
        #expect(BookIndexGroupingBrain.labelTag(.shipped, chaptersActive: true, stored: status) == nil)
        #expect(BookIndexGroupingBrain.labelTag(.chapters, chaptersActive: true, stored: status) == nil)
        #expect(BookIndexGroupingBrain.labelTag(.none, chaptersActive: false, stored: status) == nil)
    }

    /// The rule read aloud (the Collecting sentences, the Lanes rows): each
    /// LIVE tag term carries its tag by id, a dead one none; the words are
    /// byte for byte what they were.
    @Test func theRuleReadAloudMarksItsLiveTerms() {
        let paths = ["a": "work", "b": "essay"]
        let term = RuleTerm.and([.tag("a"), .not(.tag("b")), .tag("gone")])
        let runs = CollectingCopy.ruleRuns(term, paths: paths)
        #expect(runs == [
            .tag("#work", .id("a")), .words(" and "), .words("not "), .tag("#essay", .id("b")),
            .words(" and "), .words(RuleEditorCopy.deadTag),
        ])
        #expect(CollectingCopy.ruleWords(term, paths: paths) == "#work and not #essay and \(RuleEditorCopy.deadTag)")
        let nested = CollectingCopy.ruleRuns(.or([.tag("a"), .and([.tag("b"), .star])]), paths: paths)
        #expect(TagNameInk.string(nested) == "#work or (#essay and \(RuleEditorCopy.starred))")
        #expect(nested.compactMap(\.tag) == [.id("a"), .id("b")])

        let tagged = CollectingCopy.taggedHereSentence(["a", "gone"], paths: paths)
        #expect(tagged.runs == [.tag("#work", .id("a")), .words(" "), .words(RuleEditorCopy.deadTag)])
        #expect(tagged.line == CollectingCopy.taggedHere(["a", "gone"], paths: paths))
        #expect(CollectingCopy.taggedHereSentence([], paths: paths).runs == [.words(CollectingCopy.taggedNothing)])

        let gathers = CollectingCopy.gathersFromSentence(.rule(.tag("a")), isBook: true, paths: paths)
        #expect(gathers.runs == [.tag("#work", .id("a"))])
        #expect(gathers.line == CollectingCopy.gathersFrom(.rule(.tag("a")), isBook: true, paths: paths))

        let row = BookLanesCopy.rowRuns(
            name: "monday", nameTag: BookLanes.oneTagID(.init(rule: .tag("a"))).map(TagRef.id),
            rule: CollectingCopy.ruleRuns(.tag("a"), paths: paths))
        #expect(row == [.tag("monday", .id("a")), .words(" \u{2014} "), .tag("#work", .id("a"))])
        #expect(TagNameInk.string(row) == BookLanesCopy.row(name: "monday", rule: "#work"))
    }

    /// The filter bar's target, the pickers' rows, the Snippets filter's words.
    @Test func theTargetsAndRowsNameTheirTags() async throws {
        let paths = ["a": "work"]
        #expect(BookFilterCopy.targetTag(.tag("a"), paths: paths) == .id("a"))
        #expect(BookFilterCopy.targetTag(.tag("gone"), paths: paths) == nil, "a deleted tag names none")
        #expect(BookFilterCopy.targetTag(.star, paths: paths) == nil)

        let work = Self.tag("a", "work"), home = Self.tag("h", "home")
        let offered = OutflowChooser.offered([work, home], draft: OutflowDraft(["h"]))
        #expect(offered.map(\.id) == ["a"])
        #expect(offered.map(\.tag) == [.row(work)])
        #expect(OutflowChooser.namedTag("a", in: [work]) == .row(work))
        #expect(OutflowChooser.namedTag("gone", in: [work]) == nil)

        let db = try AppDatabase.inMemory()
        let editor: RuleEditorModel = await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = .constant(Self.dates)
        } operation: { @MainActor in
            await Task.yield()
            return RuleEditorModel(session: AppSession(database: db), mintingIn: "")
        }
        editor.adoptMint(tags: [work, home])
        #expect(editor.tagOptions.map(\.tag) == [.row(work), .row(home)])
        #expect(editor.namedTag("a") == .row(work))
        #expect(editor.namedTag("gone") == nil)
        #expect(editor.namedTag("") == nil)

        let tokens = VoiceTokens.resolve(voice: .terminal, dark: false)
        let rose = TagColorInk.color(.rose, dark: false)
        let label = VoicedMenuLabel.words(
            tokens: tokens, label: SnippetsCopy.tagFilterLead, term: "Week/Monday", termInk: rose)
        #expect(String(label.characters) == tokens.chromeLabel(SnippetsCopy.tagFilter("Week/Monday")) + " \u{25BE}",
                "the words are the filter's one voiced label")
        #expect(Self.coloured(label).map(\.text) == [tokens.chromeLabel("Week/Monday")])
        #expect(Self.coloured(VoicedMenuLabel.words(
            tokens: tokens, label: SnippetsCopy.tagFilterLead, term: "garden", termInk: nil)).isEmpty)
    }

    // MARK: - The sweep

    private static var appRoot: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    /// **Every FIXED host draws its tag names through the one road** — the
    /// record's sweep table, host by host: each named file holds the road at
    /// its site. A source walk (the chrome lints' kind); a host that drops the
    /// road, or a revert of one, turns this red.
    @Test func everyFixedHostDrawsTagNamesThroughTheRoad() throws {
        let sites: [(file: String, needles: [String])] = [
            ("Variorum/Features/BookView/BookListView.swift", ["TagNameInk.chosen(heading.kind.namedTag"]),
            ("Variorum/Features/BookView/BookView.swift", ["TagNameText(text: path, tag: row.namedTag"]),
            ("Variorum/Features/BookView/BookIndexView.swift",
             ["tag: group.tag, fallback: tokens.accent", "tag: row.tag,", "headings: structure.lanes)"]),
            ("Variorum/Features/BookView/BookIndexGrouping.swift", ["labelTag.map { .tag(label, .row($0)) }"]),
            ("Variorum/Features/Readings/RuleEditor.swift", ["tag: model.namedTag(id)", "tag: .row($0)"]),
            ("Variorum/Features/Readings/OutflowChooser.swift",
             ["Self.namedTag(id, in: tags)", "options: Self.offered(tags, draft: draft)"]),
            ("Variorum/Core/Views/SearchPicker.swift",
             ["help: option.help, tag: option.tag", "TagNameInk.chosen(tag, book: colorBook"]),
            ("Variorum/Features/BookView/BookSettingsSheet.swift",
             ["TagWordsText(runs: sentence.runs", "BookLanesCopy.rowRuns("]),
            ("Variorum/Features/BookView/BookFilterBar.swift", ["BookFilterCopy.targetTag(term.target"]),
            ("Variorum/Features/Tags/TagViews.swift", ["TagNameText(text: tag.path, tag: .row(tag)"]),
            ("Variorum/Features/Pool/BlockTagViews.swift", ["text: tag.path, tag: .row(tag)"]),
            ("Variorum/Features/Pool/BlocksAreaView.swift", ["termInk: TagNameInk.chosen(tagFilter.map(TagRef.path)"]),
            ("Variorum/Features/TOC/BlocksWorkbenchView.swift",
             ["TagNameInk.chosen(.path(path)", "TagNameInk.hashtagRuns(paths)"]),
        ]
        for site in sites {
            let source = try String(
                contentsOf: Self.appRoot.appendingPathComponent(site.file), encoding: .utf8)
            for needle in site.needles {
                #expect(source.contains(needle), "\(site.file) draws its tag names through the road: \(needle)")
            }
        }
    }
}
