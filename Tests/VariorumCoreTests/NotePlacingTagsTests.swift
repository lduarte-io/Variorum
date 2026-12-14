//
//  NotePlacingTagsTests.swift
//  VariorumCoreTests
//
//  VX-1038 (the VX-1036 run, batch 2 — her R-1036-34/-39): the per-book tags
//  switch's three positions, and "other tags" leaving off the tags that PLACE a
//  note — the pure rule over `RuleGrammar`'s tree (`NotePlacingTags`), as a
//  table; and the three reads the book's pills and the "+" field stand on
//  (`wornTagRows`, `liveTags`, `tagUseCounts` — VX-576's order key), as exact
//  reads over a real store. A FEATURE, so its pins are a table and state reads.
//

import Foundation
import GRDB
import Testing
@testable import VariorumCore

private typealias Tag = VariorumCore.Tag

@Suite("VX-1038 — the tags switch's three positions and the tags that place a note")
struct NotePlacingTagsTests {
    private static let day = Date(timeIntervalSince1970: 0)

    private func tag(_ id: String, _ path: String, wing: String = "") -> Tag {
        Tag(id: id, name: String(path.split(separator: "/").last ?? ""), path: path, wingId: wing,
            createdAt: Self.day, updatedAt: Self.day)
    }

    // The vocabulary: a week, a project, a nested family, and a twin in
    // another wing.
    private var week: Tag { tag("week", "week") }
    private var monday: Tag { tag("mon", "week/monday") }
    private var tuesday: Tag { tag("tue", "week/tuesday") }
    private var todo: Tag { tag("todo", "todo") }
    private var done: Tag { tag("done", "done") }
    private var video: Tag { tag("video", "video") }
    private var ideas: Tag { tag("ideas", "video/ideas") }
    private var kitchenVideo: Tag { tag("kvideo", "video", wing: "kitchen") }
    private var ruleTags: [String: Tag] {
        Dictionary(uniqueKeysWithValues: [week, monday, tuesday, todo, done, video, ideas, kitchenVideo].map { ($0.id, $0) })
    }

    private func placing(_ rule: RuleTerm, _ worn: [Tag], starred: Bool? = nil) -> Set<String> {
        NotePlacingTags.placing(rules: [rule], worn: worn, ruleTags: ruleTags, starred: starred)
    }

    // MARK: - The rule (pure)

    @Test func aOneTagRuleIsPlacedByThatTagAndNothingElse() {
        #expect(placing(.tag("todo"), [todo, monday]) == ["todo"],
                "the gathering's own tag places the note; monday is another tag")
    }

    @Test func aRuleNamingAFamilyIsPlacedByTheWornTagInsideIt() {
        #expect(placing(.tag("video"), [ideas, todo]) == ["ideas"], "subtree matching: video/ideas places a #video rule")
        #expect(placing(.tag("week"), [monday, tuesday]) == ["mon", "tue"], "every worn tag in the subtree places it")
    }

    @Test func anotherWingsSamePathTwinNeverPlacesANote() {
        #expect(placing(.tag("kvideo"), [video, ideas]).isEmpty,
                "the assembly matches within the term tag's wing (R-13ia-1)")
    }

    @Test func anAnyOfRuleIsPlacedByEveryTagThatSatisfiesIt() {
        let rule = RuleTerm.or([.tag("mon"), .tag("tue")])
        #expect(placing(rule, [monday, tuesday, todo]) == ["mon", "tue"])
        #expect(placing(rule, [tuesday, todo]) == ["tue"])
    }

    @Test func anAllOfRuleIsPlacedByAllItsTags() {
        #expect(placing(.and([.tag("todo"), .tag("week")]), [todo, monday, video]) == ["todo", "mon"])
    }

    @Test func aNotPlacesNothingAndADoubleNotIsItsTag() {
        let rule = RuleTerm.and([.tag("todo"), .not(.tag("done"))])
        #expect(placing(rule, [todo, monday]) == ["todo"], "the not's tag is absent; nothing of the not places")
        #expect(placing(.not(.not(.tag("todo"))), [todo]) == ["todo"], "NOT NOT #todo is #todo")
    }

    @Test func aBranchThatDoesNotHoldPlacesNothing() {
        let rule = RuleTerm.or([.and([.tag("todo"), .tag("done")]), .tag("video")])
        #expect(placing(rule, [todo, video]) == ["video"],
                "(#todo AND #done) fails for a note without #done — its #todo places nothing")
    }

    @Test func theStarAndTheLegacyTermsPlaceNoTag() {
        #expect(placing(.star, [todo], starred: true).isEmpty)
        #expect(placing(.or([.star, .tag("todo")]), [todo], starred: true) == ["todo"])
        #expect(placing(.and([.star, .tag("todo")]), [todo], starred: false).isEmpty,
                "a known un-starred note fails the star's AND: its tag places nothing")
        #expect(placing(.and([.star, .tag("todo")]), [todo]) == ["todo"],
                "the star unknown (a book's entries do not carry it): never blocks")
        #expect(placing(.and([.legacyProfile("journal"), .tag("todo")]), [todo]) == ["todo"],
                "an unknown legacy term neither holds nor fails — it never blocks the tag the rest supports")
        let known = NotePlacingTags.placing(
            rules: [.and([.legacyProfile("journal"), .tag("todo")])], worn: [todo], ruleTags: ruleTags,
            legacy: { _ in false })
        #expect(known.isEmpty, "a legacy term the caller knows fails: the branch places nothing")
    }

    @Test func aDeadTermMatchesNothing() {
        #expect(placing(.tag(""), [todo]).isEmpty)
        #expect(placing(.tag("gone"), [todo]).isEmpty, "a term tag absent from the live rule tags")
    }

    @Test func severalRulesPlaceByTheirUnion() {
        // A lane (VX-1085) beside the gathering's own rule.
        let both = NotePlacingTags.placing(
            rules: [.tag("todo"), .tag("mon")], worn: [todo, monday, video], ruleTags: ruleTags)
        #expect(both == ["todo", "mon"])
    }

    // MARK: - The switch (pure)

    @Test func theSwitchHasThreePositionsHiddenFirst() {
        #expect(BookTagsShown.allCases == [.hidden, .otherTags, .allTags])
        #expect(BookTagsShown.initial == .hidden, "T-5: hidden by default")
        #expect(BookTagsShown(stored: nil) == .hidden)
        #expect(BookTagsShown(stored: "nonsense") == .hidden, "a way of looking never refuses")
        for position in BookTagsShown.allCases {
            #expect(BookTagsShown(stored: position.rawValue) == position, "\(position) round-trips")
        }
    }

    /// **VX-1103, re-ruled (her words: "books that colect by a rule should
    /// not show tags that are a rule tag") — the one fact, the same for a
    /// gathering and a book (the VX-1101 ladder's R1-8, PROVISIONAL
    /// P-1101-L1-1):** a rule places notes where the reading's row carries a
    /// READABLE rule that NAMES AT LEAST ONE TAG — never by a NULL, an empty or
    /// a malformed one, and never by a rule of star or legacy terms alone (it
    /// places by no tag, so its middle position would show every tag under
    /// another name). The row's state does not enter it: a finished, sealed or
    /// archived book's rule still names its rule tags (PROVISIONAL
    /// P-1101-B3-1). The reading's KIND does not enter it either — the
    /// function no longer takes one (batch 3's "a gathering always" read a
    /// gathering with no readable rule, or a star-only one, as placing).
    @Test func aRulePlacesNotesWhereItIsReadableAndNamesATag() throws {
        let spec = try #require(try RuleGrammar.encode(.tag("week")))
        let tree = try #require(try RuleGrammar.encode(.and([.tag("week"), .not(.tag("done"))])))
        let starAndTag = try #require(try RuleGrammar.encode(.and([.star, .tag("week")])))
        let notOnly = try #require(try RuleGrammar.encode(.not(.tag("done"))))
        let starOnly = try #require(try RuleGrammar.encode(.star))
        let legacyOnly = try #require(try RuleGrammar.encode(.and([
            .legacyProfile("journal"), .legacyEntryDateFrom("2026-01-01")])))
        let starOrLegacy = try #require(try RuleGrammar.encode(.or([.star, .not(.legacyProfile("blog"))])))
        let deadTermOnly = try #require(try RuleGrammar.encode(.tag("")))
        // (the stored spec, whether a rule places notes by it, why)
        let table: [(String?, Bool, String)] = [
            (spec, true, "a rule that collects by #week"),
            (tree, true, "a boolean rule naming #week and #done"),
            (starAndTag, true, "a star AND a tag: it names a tag"),
            // R1-8 as ruled to build — the rule NAMES a tag. (Its witnesses are
            // none — a NOT is witnessed by falsity — so the middle position
            // leaves nothing off here: the recorded edge of P-1101-L1-1.)
            (notOnly, true, "NOT #done names a tag"),
            (starOnly, false, "R1-8: a star-only rule places by no tag"),
            (legacyOnly, false, "R1-8: a legacy-only rule places by no tag"),
            (starOrLegacy, false, "R1-8: star and legacy terms, no tag"),
            (deadTermOnly, false, "the deliberate dead term (an empty id) names no tag (`RuleGrammar.tagIDs`)"),
            (nil, false, "no rule"),
            ("", false, "an empty column is no rule"),
            ("{not json", false, "a malformed rule reads as none here"),
            (#"{"tag":"a","star":true}"#, false, "two keys in one term is malformed"),
        ]
        for (querySpec, places, why) in table {
            #expect(BookTagsShown.rulePlacesNotes(querySpec: querySpec) == places,
                    "\(why) (\(String(describing: querySpec)))")
        }
    }

    /// **R1-8's consistency, pinned (P-1101-L1-1):** wherever the fact says no
    /// rule places notes, the walk agrees — a rule naming no tag has no
    /// witnesses for any note, so the middle position's pills (were one
    /// remembered there) are every worn tag, the very page `shown` draws
    /// instead (`.allTags`). The face's offer and the pills cannot disagree.
    @Test func aRuleThatNamesNoTagLeavesNothingOffAnyNote() {
        let worn = [todo, monday, video]
        for rule in [RuleTerm.star, .not(.star), .legacyProfile("journal"),
                     .and([.star, .legacyEntryDateFrom("2026-01-01")]), .or([.star, .legacyProfile("blog")])] {
            for starred in [nil, true, false] as [Bool?] {
                let left = placing(rule, worn, starred: starred)
                #expect(left.isEmpty, "\(rule) (starred \(String(describing: starred))) places by no tag")
                #expect(BookTagsShown.otherTags.pills(worn: worn, placing: left, id: \.id)?.map(\.id)
                            == BookTagsShown.allTags.pills(worn: worn, placing: left, id: \.id)?.map(\.id),
                        "\(rule): the middle position would show every tag — all tags under another name")
            }
        }
    }

    /// **VX-1103, re-ruled.** Where a rule places notes the switch offers
    /// three positions; a book with no rule two. Hidden leads either way.
    @Test func whereARulePlacesNotesThreePositionsAreOfferedElseTwo() {
        #expect(BookTagsShown.offered(rulePlacesNotes: true) == [.hidden, .otherTags, .allTags])
        #expect(BookTagsShown.offered(rulePlacesNotes: false) == [.hidden, .allTags])
        for ruled in [true, false] {
            #expect(BookTagsShown.offered(rulePlacesNotes: ruled).first == BookTagsShown.initial,
                    "hidden leads (\(ruled)) — the default")
        }
    }

    /// **VX-1103 (PROVISIONAL P-1101-B1-2, narrowed by the re-ruling).** A
    /// stored position shows itself where it is offered; the middle position
    /// remembered on a book with NO rule shows all tags (the page it always
    /// drew there), and on a book WITH a rule it is the middle position again.
    /// The stored spelling is untouched — "other" written before the ruling
    /// reads back as the same position.
    @Test func aStoredPositionShowsWhatItsReadingOffers() {
        for position in BookTagsShown.allCases {
            #expect(position.shown(rulePlacesNotes: true) == position, "\(position) where a rule places notes")
        }
        #expect(BookTagsShown.hidden.shown(rulePlacesNotes: false) == .hidden)
        #expect(BookTagsShown.allTags.shown(rulePlacesNotes: false) == .allTags)
        #expect(BookTagsShown.otherTags.shown(rulePlacesNotes: false) == .allTags,
                "the middle position on a book with no rule draws everything — its old page")
        let stored = BookTagsShown(stored: "other")
        #expect(stored == .otherTags, "the pre-ruling spelling reads back as the same position")
        #expect(stored.rawValue == "other", "and the store keeps its spelling")
        #expect(stored.shown(rulePlacesNotes: true) == .otherTags, "a book with a rule: the middle position")
        for ruled in [true, false] {
            for position in BookTagsShown.allCases {
                #expect(BookTagsShown.offered(rulePlacesNotes: ruled).contains(position.shown(rulePlacesNotes: ruled)),
                        "\(position) (\(ruled)): a reading always shows a position it offers")
            }
        }
    }

    /// **VX-1103, re-ruled — one walk for both kinds (PROVISIONAL
    /// P-1101-B3-2).** On a book that collects by `#week AND NOT #done`, the
    /// middle position leaves off the tags that PLACE a note by that rule —
    /// the witnesses of the rule's truth, the gathering's own walk. A note the
    /// book holds BY HAND that the rule does not hold has no placing tags, so
    /// all its tags show (the alternative — leave off every worn tag the rule
    /// names, whether or not it holds — is recorded, not built).
    @Test func onABookWithARuleTheMiddlePositionLeavesOffTheTagsTheRulePlacesBy() {
        let rule = RuleTerm.and([.tag("week"), .not(.tag("done"))])
        let pills = { (worn: [Tag]) in
            BookTagsShown.otherTags.pills(worn: worn, placing: placing(rule, worn), id: \.id)?.map(\.id)
        }
        #expect(pills([todo, monday]) == ["todo"], "the rule holds: the #week tag that placed it is left off")
        #expect(pills([todo, video]) == ["todo", "video"],
                "held by hand, no #week — the rule does not hold: every tag shows")
        #expect(pills([monday, done]) == ["mon", "done"],
                "it wears #week but also #done — the rule does not hold, so its #week places nothing")
    }

    @Test func eachPositionDrawsItsPills() {
        let worn = [todo, monday, video]
        #expect(BookTagsShown.hidden.pills(worn: worn, placing: ["todo"], id: \.id) == nil,
                "hidden: no pills and no +")
        #expect(BookTagsShown.allTags.pills(worn: worn, placing: ["todo"], id: \.id)?.map(\.id) == ["todo", "mon", "video"])
        #expect(BookTagsShown.otherTags.pills(worn: worn, placing: ["todo"], id: \.id)?.map(\.id) == ["mon", "video"],
                "other tags leaves off the tags that place the note, in their order")
        #expect(BookTagsShown.otherTags.pills(worn: worn, placing: [], id: \.id)?.map(\.id) == ["todo", "mon", "video"],
                "in a plain book (nothing places) the middle position shows everything")
        #expect(BookTagsShown.allTags.pills(worn: [Tag](), placing: [], id: \.id) == [], "a tagless note: the + alone")
    }

    // MARK: - The reads (exact, over a real store)

    @Test func theCardsReadEachNotesOwnLiveTagsAsRows() throws {
        try withOperations { ops, db in
            let a = try ops.createPost(title: "A")
            let b = try ops.createPost(title: "B")
            let c = try ops.createPost(title: "C")
            let zed = try ops.createTag(name: "zed")
            let alpha = try ops.createTag(name: "alpha")
            let gone = try ops.createTag(name: "gone")
            try ops.applyTag(zed.id, toPost: a.id)
            try ops.applyTag(alpha.id, toPost: a.id)
            try ops.applyTag(gone.id, toPost: b.id)
            try ops.applyTag(alpha.id, toPost: b.id)
            try ops.removeTag(alpha.id, fromPost: b.id)          // a taken-off application
            try ops.deleteTag(gone.id, removing: .empty)                            // a dead tag
            let rows = try db.read { try Queries.wornTagRows($0, noteIDs: [a.id, b.id, c.id]) }
            #expect(rows[a.id]?.map(\.path) == ["alpha", "zed"], "by path, as rows")
            #expect(rows[b.id] == nil, "a removed application and a dead tag are not worn")
            #expect(rows[c.id] == nil, "a note wearing none is absent")
            #expect(try db.read { try Queries.wornTagRows($0, noteIDs: []) }.isEmpty)
        }
    }

    @Test func theRulesTagsAreReadLiveByID() throws {
        try withOperations { ops, db in
            let week = try ops.createTag(name: "week")
            let gone = try ops.createTag(name: "gone")
            try ops.deleteTag(gone.id, removing: .empty)
            let live = try db.read { try Queries.liveTags($0, ids: [week.id, gone.id, "missing"]) }
            #expect(live.map(\.id) == [week.id], "missing and tombstoned ids are absent")
        }
    }

    @Test func theUseCountsAreLiveNotesWearingEachTagInTheWing() throws {
        try withOperations { ops, db in
            let notes = try (0..<4).map { try ops.createPost(title: "note \($0)") }
            let often = try ops.createTag(name: "often")
            let once = try ops.createTag(name: "once")
            let never = try ops.createTag(name: "never")
            for note in notes.prefix(3) { try ops.applyTag(often.id, toPost: note.id) }
            try ops.applyTag(once.id, toPost: notes[3].id)
            try ops.applyTag(once.id, toPost: notes[0].id)
            try ops.removeTag(once.id, fromPost: notes[0].id)    // taken off: not a use
            try ops.deleteContainer(notes[2].id)                 // a dead note's application: not a use
            let counts = try db.read { try Queries.tagUseCounts($0, wingID: "") }
            #expect(counts[often.id] == 2)
            #expect(counts[once.id] == 1)
            #expect(counts[never.id] == nil, "no live note wears it")
            let elsewhere = try ops.createWing(name: "Kitchen")
            #expect(try db.read { try Queries.tagUseCounts($0, wingID: elsewhere.id) }.isEmpty,
                    "another wing's vocabulary counts nothing of Home's")
        }
    }
}
