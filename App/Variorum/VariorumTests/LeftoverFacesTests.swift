//
//  LeftoverFacesTests.swift
//  VariorumTests
//
//  VX-1327, VX-1295, VX-1335 (notes/plans/vx-1323/design.md §8): what a
//  deleted tag's leftover reads as on the Mac's faces. The words' one home
//  (`TagNameWords`) arm by arm; the Collecting sentences naming a deleted tag
//  and colouring a retired copy as its survivor (VX-1335 c); the empty state
//  and the stopped book saying why; the bind and spawn doors promising only
//  what is true (VX-1295's confirm pin: a rule made only of deleted tags
//  promised "keeps collecting"); the Lanes section's add doors and the lane
//  editor reading a retired copy as its survivor (VX-1335 a, b). Exact words.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore

@testable import Variorum

@MainActor
private func withLeftoverWorld<T>(
    _ body: @MainActor (AppSession, AppDatabase) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 23))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

/// A copy a sync fold retired into `survivor`, raw, as a fold leaves it.
private func retire(_ db: AppDatabase, _ copy: String, into survivor: String) async throws {
    try await db.write { db in
        try db.execute(
            sql: "UPDATE tag SET deleted_at = ?, folded_into = ? WHERE id = ?",
            arguments: ["2026-12-02T00:00:00.000Z", survivor, copy])
    }
}

@Suite("VX-1327 — a deleted tag's leftover on the Mac's faces", .serialized)
@MainActor
struct LeftoverFacesTests {
    // MARK: - The words' one home

    @Test func theWordsHomeNamesEveryArm() {
        #expect(TagNameWords.term(.live(path: "outdoors/walk")) == "#outdoors/walk")
        #expect(TagNameWords.term(.deleted(path: "outdoors/walk")) == "#outdoors/walk (deleted)")
        #expect(TagNameWords.term(.unknown) == "(deleted tag)")
        #expect(TagNameWords.term(nil) == "(deleted tag)")
        #expect(TagNameWords.leafTerm(.deleted(path: "outdoors/walk")) == "#walk (deleted)")
        #expect(TagNameWords.leafTerm(.live(path: "outdoors/walk")) == "#walk")
        #expect(RuleEditorCopy.deadTag == TagNameWords.unknown, "one spelling")

        let walk = StoredTagName.deleted(path: "walk")
        let hike = StoredTagName.deleted(path: "hike")
        #expect(TagNameWords.why([walk]) == "a tag its rule needs, #walk, was deleted")
        #expect(TagNameWords.why([walk, hike]) == "tags its rule needs, #walk and #hike, were deleted")
        #expect(TagNameWords.why([walk, hike, .deleted(path: "run")])
                == "tags its rule needs, #walk, #hike and 1 more, were deleted")
        #expect(TagNameWords.why([walk, .unknown]) == "tags its rule needs, #walk and 1 more, were deleted")
        #expect(TagNameWords.why([.unknown]) == "a tag its rule needs was deleted")
        #expect(TagNameWords.why([.unknown, .unknown]) == "tags its rule needs were deleted")
        #expect(TagNameWords.gatheringNeverMatches([walk])
                == "This gathering can never show a note: a tag its rule needs, #walk, was deleted.")
        #expect(TagNameWords.laneNeverMatches([walk])
                == "This lane can never hold a note: a tag its rule needs, #walk, was deleted.")
        #expect(TagNameWords.bookStopped([walk])
                == "This book has stopped collecting: a tag its rule needs, #walk, was deleted. "
                + "It keeps every note it has.")
    }

    // MARK: - The Collecting sentences (and VX-1335 c)

    @Test func theCollectingSentencesNameADeletedTagAndColourARetiredOneAsItsSurvivor() {
        let names: [String: StoredTagName] = ["w": .deleted(path: "walk"), "g": .live(path: "garden")]
        #expect(CollectingCopy.ruleWords(.or([.tag("g"), .tag("w")]), paths: ["g": "garden"], names: names)
                == "#garden or #walk (deleted)")
        #expect(CollectingCopy.ruleWords(.tag(""), paths: [:], names: names) == "(deleted tag)")
        #expect(CollectingCopy.taggedHere(["g", "w"], paths: ["g": "garden"], names: names).value
                == "#garden #walk (deleted)")
        // VX-1335 (c): a retired copy's term wears its SURVIVOR's colour.
        #expect(CollectingCopy.ruleRuns(.tag("copy"), paths: ["copy": "walk"], roots: ["copy": "walk-id"])
                == [.tag("#walk", .id("walk-id"))])
        #expect(CollectingCopy.taggedHereSentence(["copy"], paths: ["copy": "walk"], roots: ["copy": "walk-id"]).runs
                == [.tag("#walk", .id("walk-id"))])
    }

    // MARK: - An Arrivals row's why-it-waits

    @Test func aRowTaggedByADeletedTagNamesIt() {
        func row(tagPath: String?, deletedTagPath: String?) -> Queries.BookArrival {
            Queries.BookArrival(
                id: "a", postID: "p", title: "t", arrivedAt: "2026-12-01T00:00:00.000Z",
                provenance: ArrivalProvenance(kind: .tagged, client: nil, reason: nil, tag: "w", after: nil),
                tagPath: tagPath, deletedTagPath: deletedTagPath)
        }
        #expect(ArrivalsReviewCopy.why(row(tagPath: "walk", deletedTagPath: nil)) == "Tagged #walk")
        #expect(ArrivalsReviewCopy.why(row(tagPath: nil, deletedTagPath: "walk")) == "Tagged #walk (deleted)")
        #expect(ArrivalsReviewCopy.why(row(tagPath: nil, deletedTagPath: nil)) == "Tagged")
    }

    // MARK: - The empty state

    @Test func theEmptyStateSaysWhyAGatheringCanNeverShowANote() {
        let dead = Queries.RuleStanding(canNeverMatch: true, collects: false, deadTags: [.deleted(path: "walk")], isLeftover: true)
        let epoch = Date(timeIntervalSince1970: 1_782_864_000)
        let gathering = Reading(id: "g", name: "walks", kind: .gathering, createdAt: epoch, updatedAt: epoch)
        #expect(BookEmptyStateCopy.line(for: gathering, standing: dead)
                == "This gathering can never show a note: a tag its rule needs, #walk, was deleted.")
        #expect(BookEmptyStateCopy.isDeadGathering(gathering, dead))
        #expect(BookEmptyStateCopy.deleteDoor == "Delete Gathering\u{2026}")
        var archived = gathering
        archived.archivedAt = epoch
        #expect(BookEmptyStateCopy.line(for: archived, standing: dead) == BookEmptyStateCopy.archivedGathering)
        let contradiction = Queries.RuleStanding(canNeverMatch: true, collects: false, deadTags: [], isLeftover: false)
        #expect(BookEmptyStateCopy.line(for: gathering, standing: contradiction) == BookEmptyStateCopy.gathering,
                "no deleted tag, no leftover sentence")
        var book = gathering
        book.kind = .book
        #expect(BookEmptyStateCopy.line(for: book, standing: dead) == BookEmptyStateCopy.book)
    }

    // MARK: - The bind and spawn doors (VX-1295's confirm pin)

    /// A rule made only of deleted tags no longer promises that new matches
    /// keep joining — on the bind sheet, the bind's receipt, the spawn sheet
    /// and the spawn's receipt; a rule that can still collect keeps its
    /// promise; a rule of exclusions only collects at catch-ups (P-1323-D7).
    @Test func theBindAndSpawnDoorsPromiseOnlyWhatIsTrue() async throws {
        try await withLeftoverWorld { session, db in
            let ops = session.operations
            let walk = try ops.createTag(name: "walk")
            let garden = try ops.createTag(name: "garden")
            let onlyWalk = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(walk.id)))
            let either = try ops.createReading(
                name: "outdoors", kind: .gathering,
                querySpec: try RuleGrammar.encode(.or([.tag(garden.id), .tag(walk.id)])))
            let notGarden = try ops.createReading(
                name: "elsewhere", kind: .gathering, querySpec: try RuleGrammar.encode(.not(.tag(garden.id))))
            try ops.deleteTag(walk.id, removing: .empty)
            func read(_ id: String) async throws -> Reading {
                try #require(try await db.read { try Queries.reading($0, id: id) })
            }

            let dead = await BindOffer.load(session, reading: try await read(onlyWalk.id))
            #expect(dead.promise == .neverMatches([.deleted(path: "walk")]))
            let sheet = BindCopy.explanation(count: dead.count, promise: dead.promise)
            #expect(!sheet.contains("keeps collecting"), "the false promise is gone: \(sheet)")
            #expect(sheet.hasSuffix("It stays the same book on your Bookcase \u{2014} same name, same star "
                + "\u{2014} but it won\u{2019}t collect: a tag its rule needs, #walk, was deleted, so its rule "
                + "can never match again."))
            let spawnOffer = await SpawnOffer.load(session, gathering: try await read(onlyWalk.id))
            #expect(!BindCopy.spawnMessage(for: RuleGrammar.read(onlyWalk.querySpec), promise: spawnOffer.promise)
                .contains("keep joining"))
            let spawned = try await BookRowActs.spawnBook(session: session, from: onlyWalk.id, named: "walks (book)")
            #expect(spawned.receipt
                    == "Made \u{201C}walks (book)\u{201D} \u{2014} it won\u{2019}t collect: its rule can never match again.")
            let bound = try await BookRowActs.bind(session: session, readingID: onlyWalk.id)
            #expect(bound.hasSuffix("It won\u{2019}t collect: its rule can never match again."), "\(bound)")

            let live = await BindOffer.load(session, reading: try await read(either.id))
            #expect(live.promise == .collects, "garden still brings notes in")
            #expect(BindCopy.explanation(count: live.count, promise: live.promise).contains("keeps collecting"))

            let exclusions = await BindOffer.load(session, reading: try await read(notGarden.id))
            #expect(exclusions.promise == .onlyAtCatchUp)
            #expect(BindCopy.explanation(count: 0, promise: exclusions.promise)
                .hasSuffix(BindCopy.collectsOnlyAtCatchUp))
        }
    }

    /// **A rule that can never match with no deleted tag as the cause**
    /// (`Queries.RuleStanding.isLeftover` false): the bind and spawn doors say it will
    /// not collect because its rule can never match, and name no tag — on the
    /// sheets and in both receipts. A contradiction ("starred and not
    /// starred") names no tag at all; one beside an excluded deleted tag names
    /// none either. Red on old: the doors said it collects at catch-ups.
    @Test func aRuleThatCanNeverMatchWithNoDeletedCauseNamesNoTag() async throws {
        try await withLeftoverWorld { session, db in
            let ops = session.operations
            let walk = try ops.createTag(name: "walk")
            let never = try ops.createReading(
                name: "never", kind: .gathering, querySpec: try RuleGrammar.encode(.and([.star, .not(.star)])))
            let excluding = try ops.createReading(
                name: "never either", kind: .gathering,
                querySpec: try RuleGrammar.encode(.and([.not(.tag(walk.id)), .star, .not(.star)])))
            try ops.deleteTag(walk.id, removing: .empty)
            func read(_ id: String) async throws -> Reading {
                try #require(try await db.read { try Queries.reading($0, id: id) })
            }
            for reading in [never, excluding] {
                let offer = await BindOffer.load(session, reading: try await read(reading.id))
                #expect(offer.promise == .neverMatches([]), "\(reading.name)")
                #expect(BindCopy.explanation(count: offer.count, promise: offer.promise).hasSuffix(
                    "It stays the same book on your Bookcase \u{2014} same name, same star \u{2014} but it "
                    + "won\u{2019}t collect: its rule can never match."), "\(reading.name)")
                let spawn = await SpawnOffer.load(session, gathering: try await read(reading.id))
                #expect(BindCopy.spawnMessage(for: RuleGrammar.read(reading.querySpec), promise: spawn.promise)
                        == "A new book with the same rule. It starts empty and won\u{2019}t collect: its rule "
                        + "can never match. The gathering stays as it is.", "\(reading.name)")
            }
            let spawned = try await BookRowActs.spawnBook(session: session, from: never.id, named: "never (book)")
            #expect(spawned.receipt
                    == "Made \u{201C}never (book)\u{201D} \u{2014} it won\u{2019}t collect: its rule can never match.")
            let bound = try await BookRowActs.bind(session: session, readingID: never.id)
            #expect(bound.hasSuffix("It won\u{2019}t collect: its rule can never match."), "\(bound)")
        }
    }

    // MARK: - VX-1335 (a): the Lanes section's add doors

    @Test func theLanesAddDoorsMatchARetiredCopyAsItsSurvivor() {
        let epoch = Date(timeIntervalSince1970: 1_782_864_000)
        let tags = [
            VariorumCore.Tag(id: "week", name: "week", path: "week", createdAt: epoch, updatedAt: epoch),
            VariorumCore.Tag(id: "mon", parentId: "week", name: "monday", path: "week/monday",
                             createdAt: epoch, updatedAt: epoch),
            VariorumCore.Tag(id: "tue", parentId: "week", name: "tuesday", path: "week/tuesday",
                             createdAt: epoch, updatedAt: epoch),
        ]
        // The stored lane names a copy of monday a fold retired.
        let lanes = [GatheringLanes.Lane(rule: .tag("mon-copy"))]
        let survivors = ["mon-copy": "mon"]
        #expect(GatheringLaneEdits.addableTags(tags, lanes: lanes, survivors: survivors).map(\.id) == ["week", "tue"],
                "monday has its lane already, through the copy")
        #expect(GatheringLaneEdits.appendingTagLane(lanes, tagID: "mon", survivors: survivors) == nil)
        #expect(GatheringLaneEdits.appendingFamily(lanes, childTagIDs: ["mon", "tue"], survivors: survivors)
                == [GatheringLanes.Lane(rule: .tag("mon-copy")), GatheringLanes.Lane(rule: .tag("tue"))],
                "one lane for tuesday, appended to the set as stored")
    }

    // MARK: - VX-1335 (b): the lane editor's names

    @Test func theLaneEditorNamesALaneThroughFolds() async throws {
        try await withLeftoverWorld { session, db in
            let ops = session.operations
            let monday = try ops.createTag(name: "monday")
            let copy = try ops.createTag(name: "monday-copy")
            let walk = try ops.createTag(name: "walk")
            let gathering = try ops.createReading(
                name: "week", kind: .gathering, querySpec: try RuleGrammar.encode(.star),
                lanes: [.init(rule: .tag(copy.id)), .init(rule: .tag(walk.id))])
            try await retire(db, copy.id, into: monday.id)
            try ops.deleteTag(walk.id, removing: .empty)
            let model = RuleEditorModel(session: session, readingID: gathering.id, lane: .edit(0))
            await model.load()
            let lanes = GatheringLanes.decode(try await db.read { try Queries.reading($0, id: gathering.id) }?.lanes)
            #expect(model.laneName(lanes[0], at: 0) == "monday", "a retired copy by its survivor's name")
            #expect(model.laneName(lanes[1], at: 1) == "walk (deleted)")
            #expect(model.laneNamePrompt == "monday", "the add mode's prompt reads the survivor too")
        }
    }

    // MARK: - The stopped book and a dead lane's row

    @Test func theStoppedBookAndTheDeadLaneRowSayWhy() async throws {
        try await withLeftoverWorld { session, db in
            let ops = session.operations
            let walk = try ops.createTag(name: "walk")
            let garden = try ops.createTag(name: "garden")
            let book = try ops.createReading(name: "walk book", kind: .book, querySpec: try RuleGrammar.encode(.tag(walk.id)))
            let gathering = try ops.createReading(
                name: "outdoors", kind: .gathering, querySpec: try RuleGrammar.encode(.star),
                lanes: [.init(rule: .tag(walk.id)), .init(name: "either", rule: .or([.tag(walk.id), .tag(garden.id)]))])
            try ops.deleteTag(walk.id, removing: .empty)
            func read(_ id: String) async throws -> Reading {
                try #require(try await db.read { try Queries.reading($0, id: id) })
            }

            let bookModel = BookSettingsModel(session: session, readingID: book.id)
            let bookRow = try await read(book.id)
            await bookModel.load(for: bookRow)
            #expect(bookModel.stoppedSentence(bookRow)
                    == "This book has stopped collecting: a tag its rule needs, #walk, was deleted. "
                    + "It keeps every note it has.")
            #expect(CollectingCopy.collecting(for: bookRow, paths: bookModel.paths, names: bookModel.names)
                .first?.line.value == "#walk (deleted)")

            let gatheringModel = BookSettingsModel(session: session, readingID: gathering.id)
            await gatheringModel.load(for: try await read(gathering.id))
            #expect(gatheringModel.laneHeadings.map(\.name) == ["walk (deleted)", "either"])
            #expect(gatheringModel.laneHeadings.map(\.isLeftover) == [true, false],
                    "the lane on walk OR garden still works")
        }
    }
}
