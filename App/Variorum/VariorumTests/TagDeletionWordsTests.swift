//
//  TagDeletionWordsTests.swift
//  VariorumTests (Mac — the shared words are compiled into both apps)
//
//  VX-1326 (notes/plans/vx-1323/design.md section 11): the tag-delete
//  confirm over the plan the door read — the Mac's full form and the phone's
//  shorter one (R-1186-7), two functions over one plan. Every arm pinned
//  byte for byte: nothing beside the tag (today's two-arm sentence, unchanged);
//  one lane, two in one gathering, three, lanes in several gatherings and in
//  many; one gathering to the Trash, several, an archived one; a tagging
//  list; a book that stops collecting (R-1186-4); several kinds at once, in
//  their order; and the sub-tag arm with each.
//
//  RED ON OLD by construction: the plan-aware forms are new (the old tree
//  had only `consequence(name:subtreeCount:)`, which these pins hold to its
//  own bytes in the nothing-beside arm).
//

import Foundation
import Testing
import VariorumCore

@testable import Variorum

@Suite("VX-1326 — the tag-delete confirm's words over the plan")
struct TagDeletionWordsTests {
    private typealias Plan = Queries.TagDeletionPlan
    private typealias Facts = Plan.ReadingFacts

    private static func gathering(_ name: String, archived: Bool = false) -> Facts {
        Facts(id: "g-" + name, name: name, kind: .gathering, isArchived: archived)
    }

    private static func book(_ name: String, archived: Bool = false) -> Facts {
        Facts(id: "b-" + name, name: name, kind: .book, isArchived: archived)
    }

    private static func lane(_ heading: String, in gathering: Facts, index: Int = 0) -> Plan.Lane {
        Plan.Lane(gathering: gathering, index: index, heading: heading,
                  lane: GatheringLanes.Lane(rule: RuleTerm.tag("t-" + heading)))
    }

    private static func entry(_ reading: Facts, tag: String = "walk") -> Plan.Entry {
        Plan.Entry(reading: reading, tagID: tag)
    }

    private static let leaf = "Deleting \u{201C}walk\u{201D} takes it off every note that wears it."
    private static let subtree = "Deleting \u{201C}walk\u{201D} also deletes its 2 sub-tags \u{2014} "
        + "every note wearing any of them loses those tags."
    private static let roadBack = "One Undo Delete Tag puts all of it back while the app stays open."

    private static func full(_ plan: Plan, subtreeCount: Int = 0) -> String {
        TagDeletion.consequence(name: "walk", subtreeCount: subtreeCount, plan: plan)
    }

    private static func short(_ plan: Plan, subtreeCount: Int = 0) -> String {
        TagDeletion.shortConsequence(name: "walk", subtreeCount: subtreeCount, plan: plan)
    }

    /// The Mac's shape: the tag's sentence, the lines, the road back.
    private static func fullShape(_ lines: [String], first: String = leaf) -> String {
        first + "\n\n" + lines.joined(separator: "\n") + "\n\n" + roadBack
    }

    /// The phone's shape: one paragraph.
    private static func shortShape(_ lines: [String], first: String = leaf) -> String {
        ([first] + lines + [roadBack]).joined(separator: " ")
    }

    // MARK: - Nothing beside the tag: today's words, byte for byte

    @Test func nothingBesideTheTagReadsExactlyAsToday() {
        #expect(TagDeletion.consequence(name: "walk", subtreeCount: 0)
                == Self.leaf + " You can undo this with Undo Delete Tag.")
        #expect(TagDeletion.consequence(name: "life", subtreeCount: 1)
                == "Deleting \u{201C}life\u{201D} also deletes its 1 sub-tag \u{2014} every note wearing any "
                + "of them loses those tags. You can undo this with Undo Delete Tag.")
        let groupByOnly = Plan(groupBys: [Self.entry(Self.book("notebook"))])
        for count in [0, 1, 2] {
            let today = TagDeletion.consequence(name: "walk", subtreeCount: count)
            for plan in [Plan.empty, groupByOnly] {
                #expect(Self.full(plan, subtreeCount: count) == today, "the Mac, \(count) sub-tags")
                #expect(Self.short(plan, subtreeCount: count) == today, "the phone, \(count) sub-tags")
            }
        }
        #expect(!TagDeletion.namesMore(groupByOnly), "a stored group-by has no face, so no word")
        #expect(TagDeletion.namesMore(Plan(stoppingBooks: [Self.book("b")])), "a stopping book is named")
    }

    // MARK: - Lanes, by gathering

    @Test func oneLane() {
        let plan = Plan(lanes: [Self.lane("walk", in: Self.gathering("week"))])
        #expect(Self.full(plan) == Self.fullShape([
            "It also removes the lane \u{201C}walk\u{201D} from \u{201C}week\u{201D}."]))
        #expect(Self.short(plan) == Self.shortShape(["Also removes a lane."]))
    }

    @Test func twoLanesInOneGathering() {
        let outdoors = Self.gathering("outdoors")
        let plan = Plan(lanes: [Self.lane("walk", in: outdoors, index: 1), Self.lane("fast walks", in: outdoors, index: 2)])
        #expect(TagDeletion.lanesLine(plan.lanes)
                == "It also removes the lanes \u{201C}walk\u{201D} and \u{201C}fast walks\u{201D} from \u{201C}outdoors\u{201D}.")
        #expect(Self.short(plan) == Self.shortShape(["Also removes 2 lanes."]))
    }

    @Test func threeLanesInOneGatheringAreCounted() {
        let outdoors = Self.gathering("outdoors")
        let plan = Plan(lanes: ["a", "b", "c"].enumerated().map { Self.lane($0.element, in: outdoors, index: $0.offset) })
        #expect(TagDeletion.lanesLine(plan.lanes) == "It also removes 3 lanes from \u{201C}outdoors\u{201D}.")
        #expect(Self.short(plan) == Self.shortShape(["Also removes 3 lanes."]))
    }

    @Test func lanesInSeveralGatherings() {
        let week = Self.gathering("week"), month = Self.gathering("month")
        let plan = Plan(lanes: [
            Self.lane("walk", in: week), Self.lane("a", in: month), Self.lane("b", in: month, index: 1),
        ])
        #expect(TagDeletion.lanesLine(plan.lanes)
                == "It also removes the lane \u{201C}walk\u{201D} from \u{201C}week\u{201D} and the lanes "
                + "\u{201C}a\u{201D} and \u{201C}b\u{201D} from \u{201C}month\u{201D}.")
        #expect(Self.short(plan) == Self.shortShape(["Also removes 3 lanes."]))
    }

    /// Two gatherings by name, the rest by count.
    @Test func lanesInManyGatherings() {
        let four = ["g1", "g2", "g3", "g4"].map { Self.lane("walk", in: Self.gathering($0)) }
        #expect(TagDeletion.lanesLine(four)
                == "It also removes the lane \u{201C}walk\u{201D} from \u{201C}g1\u{201D}, the lane "
                + "\u{201C}walk\u{201D} from \u{201C}g2\u{201D} and lanes from 2 more gatherings.")
        #expect(TagDeletion.lanesLine(Array(four.prefix(3)))?.hasSuffix("and lanes from 1 more gathering.") == true)
        #expect(Self.short(Plan(lanes: four)) == Self.shortShape(["Also removes 4 lanes."]))
    }

    // MARK: - Gatherings to the Trash

    @Test func oneGatheringGoesToTheTrash() {
        let plan = Plan(gatheringsToTrash: [Self.gathering("walks")])
        #expect(Self.full(plan) == Self.fullShape([
            "The gathering \u{201C}walks\u{201D} goes to the Trash for 30 days."]))
        #expect(Self.short(plan) == Self.shortShape([
            "The gathering \u{201C}walks\u{201D} goes to the Trash for 30 days."]))
    }

    @Test func severalGatheringsGoToTheTrash() {
        let two = [Self.gathering("walks"), Self.gathering("hikes")]
        #expect(TagDeletion.trashLine(two)
                == "The gatherings \u{201C}walks\u{201D} and \u{201C}hikes\u{201D} go to the Trash for 30 days.")
        #expect(TagDeletion.shortTrashLine(two)
                == "The gatherings \u{201C}walks\u{201D} and \u{201C}hikes\u{201D} go to the Trash for 30 days.")
        let three = two + [Self.gathering("runs")]
        #expect(TagDeletion.trashLine(three)
                == "The gatherings \u{201C}walks\u{201D}, \u{201C}hikes\u{201D} and 1 more go to the Trash for 30 days.")
        #expect(TagDeletion.shortTrashLine(three) == "3 gatherings go to the Trash for 30 days.")
        #expect(TagDeletion.trashLine(two + two) == TagDeletion.trashLine(two), "each gathering once")
    }

    /// P-1323-D1: an archived gathering goes like a live one, marked; so is
    /// an archived reading wherever the confirm names one.
    @Test func anArchivedReadingIsMarked() {
        let plan = Plan(
            gatheringsToTrash: [Self.gathering("walks", archived: true)],
            lanes: [Self.lane("walk", in: Self.gathering("week", archived: true))])
        #expect(Self.full(plan) == Self.fullShape([
            "It also removes the lane \u{201C}walk\u{201D} from \u{201C}week\u{201D} (archived).",
            "The gathering \u{201C}walks\u{201D} (archived) goes to the Trash for 30 days.",
        ]))
        #expect(Self.short(plan) == Self.shortShape([
            "Also removes a lane.", "The gathering \u{201C}walks\u{201D} (archived) goes to the Trash for 30 days.",
        ]))
    }

    // MARK: - Tagging lists

    @Test func aTaggingList() {
        let notebook = Self.book("notebook")
        let plan = Plan(taggingListEntries: [Self.entry(notebook)])
        #expect(Self.full(plan) == Self.fullShape([
            "Notes written in \u{201C}notebook\u{201D} will no longer be tagged with it."]))
        #expect(Self.short(plan) == Self.shortShape([
            "\u{201C}notebook\u{201D} stops tagging new notes with it."]))

        let journal = Self.book("journal")
        let two = [Self.entry(notebook), Self.entry(journal)]
        #expect(TagDeletion.taggingLine(two, pronoun: "it")
                == "Notes written in \u{201C}notebook\u{201D} or \u{201C}journal\u{201D} will no longer be tagged with it.")
        #expect(TagDeletion.shortTaggingLine(two, pronoun: "it")
                == "\u{201C}notebook\u{201D} and \u{201C}journal\u{201D} stop tagging new notes with it.")
        let three = two + [Self.entry(Self.book("trips"))]
        #expect(TagDeletion.taggingLine(three, pronoun: "it")
                == "Notes written in \u{201C}notebook\u{201D}, \u{201C}journal\u{201D} or 1 more book "
                + "will no longer be tagged with it.")
        #expect(TagDeletion.taggingLine(three + [Self.entry(Self.book("days"))], pronoun: "it")?
                    .contains("or 2 more books") == true)
        #expect(TagDeletion.shortTaggingLine(three, pronoun: "it") == "3 books stop tagging new notes with it.")
    }

    /// A list naming the tag and a sub-tag is two entries on one book: the
    /// book is named once, and "them" is the tag with its sub-tags.
    @Test func aTaggingListNamingTheTagAndASubTagIsOneBook() {
        let notebook = Self.book("notebook")
        let plan = Plan(taggingListEntries: [Self.entry(notebook, tag: "walk"), Self.entry(notebook, tag: "fast")])
        #expect(Self.full(plan, subtreeCount: 2) == Self.fullShape(
            ["Notes written in \u{201C}notebook\u{201D} will no longer be tagged with them."], first: Self.subtree))
        #expect(Self.short(plan, subtreeCount: 2) == Self.shortShape(
            ["\u{201C}notebook\u{201D} stops tagging new notes with them."], first: Self.subtree))
    }

    // MARK: - Books that stop collecting (R-1186-4: the confirm names the book)

    @Test func aBookThatStopsCollectingIsNamed() {
        let plan = Plan(stoppingBooks: [Self.book("walk book")])
        #expect(Self.full(plan) == Self.fullShape([
            "The book \u{201C}walk book\u{201D} keeps its notes and stops collecting new ones."]))
        #expect(Self.short(plan) == Self.shortShape(["The book \u{201C}walk book\u{201D} stops collecting."]))

        let two = [Self.book("a"), Self.book("b")]
        #expect(TagDeletion.stoppingLine(two)
                == "The books \u{201C}a\u{201D} and \u{201C}b\u{201D} keep their notes and stop collecting new ones.")
        #expect(TagDeletion.shortStoppingLine(two) == "The books \u{201C}a\u{201D} and \u{201C}b\u{201D} stop collecting.")
        let three = two + [Self.book("c")]
        #expect(TagDeletion.stoppingLine(three)
                == "The books \u{201C}a\u{201D}, \u{201C}b\u{201D} and 1 more keep their notes and stop collecting new ones.")
        #expect(TagDeletion.shortStoppingLine(three) == "3 books stop collecting.")
    }

    // MARK: - Several kinds at once, in their order

    /// The order: the tag; lanes; gatherings to the Trash; tagging lists;
    /// stopping books; the road back. A book that stops collecting and also
    /// tags its new notes with the tag is in both of its lines (P-1323-B2-3:
    /// the act removes its list entry and never touches its rule).
    @Test func severalKindsAtOnceInTheirOrder() {
        let walkBook = Self.book("walk book")
        let plan = Plan(
            gatheringsToTrash: [Self.gathering("walks")],
            lanes: [Self.lane("walk", in: Self.gathering("outdoors"), index: 1)],
            taggingListEntries: [Self.entry(Self.book("notebook")), Self.entry(walkBook)],
            groupBys: [Self.entry(Self.book("notebook"))],
            stoppingBooks: [walkBook])
        #expect(Self.full(plan) == Self.fullShape([
            "It also removes the lane \u{201C}walk\u{201D} from \u{201C}outdoors\u{201D}.",
            "The gathering \u{201C}walks\u{201D} goes to the Trash for 30 days.",
            "Notes written in \u{201C}notebook\u{201D} or \u{201C}walk book\u{201D} will no longer be tagged with it.",
            "The book \u{201C}walk book\u{201D} keeps its notes and stops collecting new ones.",
        ]))
        #expect(Self.short(plan) == Self.shortShape([
            "Also removes a lane.",
            "The gathering \u{201C}walks\u{201D} goes to the Trash for 30 days.",
            "\u{201C}notebook\u{201D} and \u{201C}walk book\u{201D} stop tagging new notes with it.",
            "The book \u{201C}walk book\u{201D} stops collecting.",
        ]))
    }

    // MARK: - The sub-tag arm with each

    @Test func theSubTagArmLeadsEveryKind() {
        let plans: [Plan] = [
            Plan(lanes: [Self.lane("walk", in: Self.gathering("week"))]),
            Plan(gatheringsToTrash: [Self.gathering("walks")]),
            Plan(taggingListEntries: [Self.entry(Self.book("notebook"))]),
            Plan(stoppingBooks: [Self.book("walk book")]),
        ]
        for plan in plans {
            for text in [Self.full(plan, subtreeCount: 2), Self.short(plan, subtreeCount: 2)] {
                #expect(text.hasPrefix(Self.subtree), "\(text)")
                #expect(text.hasSuffix(Self.roadBack), "\(text)")
                #expect(!text.contains(Self.leaf), "\(text)")
            }
        }
        #expect(Self.full(plans[2], subtreeCount: 2).contains("will no longer be tagged with them."))
        #expect(Self.short(plans[2], subtreeCount: 2).contains("stops tagging new notes with them."))
    }

    // MARK: - The Mac pane's receipt: what the act did (TagManagerCopy.deleteReceipt)

    private static func receipt(_ removed: Plan, subtreeCount: Int = 0) -> String? {
        TagManagerCopy.deleteReceipt(name: "walk", subtreeCount: subtreeCount, removed: removed)
    }

    private static let undoHint = " \u{2325}\u{2318}Z puts it all back."

    /// Nothing a face shows went beside the tags: no line (the pane says
    /// nothing, as for any delete of a tag alone). A cleared group-by and a
    /// book that stops collecting are not things the act removed.
    @Test func theReceiptSaysNothingWhenOnlyTheTagWent() {
        #expect(Self.receipt(.empty) == nil)
        #expect(Self.receipt(Plan(groupBys: [Self.entry(Self.book("notebook"))])) == nil)
        #expect(Self.receipt(Plan(stoppingBooks: [Self.book("walk book")])) == nil)
    }

    @Test func theReceiptCountsTheLanes() {
        let week = Self.gathering("week")
        #expect(Self.receipt(Plan(lanes: [Self.lane("walk", in: week)]))
                == "Deleted \u{201C}walk\u{201D} and a lane." + Self.undoHint)
        #expect(Self.receipt(Plan(lanes: [Self.lane("a", in: week), Self.lane("b", in: week, index: 1)]))
                == "Deleted \u{201C}walk\u{201D} and 2 lanes." + Self.undoHint)
        #expect(Self.receipt(Plan(lanes: [Self.lane("walk", in: week)]), subtreeCount: 2)
                == "Deleted \u{201C}walk\u{201D}, its 2 sub-tags and a lane." + Self.undoHint)
    }

    @Test func theReceiptSaysWhereTheGatheringsAre() {
        let walks = Self.gathering("walks"), hikes = Self.gathering("hikes")
        #expect(Self.receipt(Plan(gatheringsToTrash: [walks]))
                == "Deleted \u{201C}walk\u{201D}. The gathering \u{201C}walks\u{201D} is in the Trash." + Self.undoHint)
        #expect(Self.receipt(Plan(gatheringsToTrash: [walks, hikes]))
                == "Deleted \u{201C}walk\u{201D}. The gatherings \u{201C}walks\u{201D} and \u{201C}hikes\u{201D} are in "
                + "the Trash." + Self.undoHint)
        #expect(Self.receipt(Plan(gatheringsToTrash: [walks, hikes, Self.gathering("runs")]))
                == "Deleted \u{201C}walk\u{201D}. 3 gatherings are in the Trash." + Self.undoHint)
        #expect(Self.receipt(Plan(gatheringsToTrash: [Self.gathering("walks", archived: true)]))
                == "Deleted \u{201C}walk\u{201D}. The gathering \u{201C}walks\u{201D} (archived) is in the Trash."
                + Self.undoHint)
    }

    @Test func theReceiptSaysWhichBooksStopTaggingNewNotes() {
        let notebook = Self.book("notebook"), journal = Self.book("journal")
        #expect(Self.receipt(Plan(taggingListEntries: [Self.entry(notebook)]))
                == "Deleted \u{201C}walk\u{201D}. New notes in \u{201C}notebook\u{201D} are no longer tagged with it."
                + Self.undoHint)
        #expect(Self.receipt(Plan(taggingListEntries: [Self.entry(notebook), Self.entry(journal)]))
                == "Deleted \u{201C}walk\u{201D}. New notes in \u{201C}notebook\u{201D} or \u{201C}journal\u{201D} are "
                + "no longer tagged with it." + Self.undoHint)
        #expect(Self.receipt(Plan(taggingListEntries: [Self.entry(notebook), Self.entry(journal),
                                                       Self.entry(Self.book("trips"))]))
                == "Deleted \u{201C}walk\u{201D}. New notes in 3 books are no longer tagged with it." + Self.undoHint)
        #expect(Self.receipt(Plan(taggingListEntries: [Self.entry(notebook), Self.entry(notebook, tag: "fast")]),
                             subtreeCount: 1)
                == "Deleted \u{201C}walk\u{201D} and its 1 sub-tag. New notes in \u{201C}notebook\u{201D} are no "
                + "longer tagged with them." + Self.undoHint)
    }

    @Test func theReceiptSaysEveryKindItDidInOrder() {
        let walkBook = Self.book("walk book")
        let removed = Plan(
            gatheringsToTrash: [Self.gathering("walks")],
            lanes: [Self.lane("walk", in: Self.gathering("outdoors"), index: 1)],
            taggingListEntries: [Self.entry(Self.book("notebook"))],
            groupBys: [Self.entry(Self.book("notebook"))],
            stoppingBooks: [walkBook])
        #expect(Self.receipt(removed, subtreeCount: 1)
                == "Deleted \u{201C}walk\u{201D}, its 1 sub-tag and a lane. The gathering \u{201C}walks\u{201D} is in "
                + "the Trash. New notes in \u{201C}notebook\u{201D} are no longer tagged with them." + Self.undoHint)
    }

    // MARK: - The road back, and no platform

    /// The road back is built from the delete's own undo entry, so the door
    /// and the words can never drift; neither form names a platform or a
    /// keyboard road (the phone has none).
    @Test func theRoadBackIsTheUndoEntrysOwnTitle() {
        #expect(TagDeletion.undoAllLine == Self.roadBack)
        #expect(TagDeletion.undoAllLine.contains(StructuralUndoCopy.undoDoorTitle(Operations.deleteTagUndoLabel)))
        let everything = Plan(
            gatheringsToTrash: [Self.gathering("walks")], lanes: [Self.lane("walk", in: Self.gathering("week"))],
            taggingListEntries: [Self.entry(Self.book("notebook"))], stoppingBooks: [Self.book("walk book")])
        for text in [Self.full(everything), Self.short(everything)] {
            for word in ["Mac", "iPhone", "phone", "\u{2325}\u{2318}Z", "Settings"] {
                #expect(!text.contains(word), "\(word) in: \(text)")
            }
        }
    }
}
