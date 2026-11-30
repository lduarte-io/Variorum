//
//  LaneMoveFacesTests.swift
//  VariorumTests
//
//  VX-1037 — the lane move's FACES (the VX-1085 run, batch 4, piece 6; L-6,
//  her R-1036-31/-32/-41): ONE act behind every renderer (`LaneMoveDoor` —
//  Move to Lane ▸, a drop under another lane's heading), the receipt naming
//  the tags, the ask before a move takes off a tag the destination leaves out
//  (her yes takes exactly it off, her no changes nothing), the planner's own
//  reason where the move cannot work, the one dispatcher routing a drop, the
//  drop lighting only where the move can work, and the note-title table
//  drawing Move to Lane ▸ on a laned gathering only.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withLaneWorld<T>(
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
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 37))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

@MainActor
@Suite("Lanes — the move's faces (VX-1037, L-6, R-1036-31/-32/-41)", .serialized)
struct LaneMoveFacesTests {
    struct World {
        let gathering: String
        let tags: [String: String]
        let structure: BookStructureModel
        let observe: Task<Void, Never>
    }

    private func settle(_ until: () -> Bool) async {
        for _ in 0..<300 where !until() { try? await Task.sleep(for: .milliseconds(10)) }
    }

    /// `#week`, lanes monday · tuesday · "thursday and not done" — the
    /// structure model observing it.
    private func world(_ session: AppSession) async throws -> World {
        let ops = session.operations
        var tags: [String: String] = [:]
        for path in ["week", "monday", "tuesday", "thursday", "done"] {
            tags[path] = try ops.createTag(name: path).id
        }
        // B4-S2's sweep: every lookup total (a missing key fails the test,
        // never the host).
        let week = try #require(tags["week"]), monday = try #require(tags["monday"])
        let tuesday = try #require(tags["tuesday"]), thursday = try #require(tags["thursday"])
        let done = try #require(tags["done"])
        let gathering = try ops.createReading(
            name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
        try ops.setGatheringLanes(gathering.id, lanes: [
            .init(rule: .tag(monday)),
            .init(rule: .tag(tuesday)),
            .init(name: "thursday", rule: .and([.tag(thursday), .not(.tag(done))])),
        ])
        let structure = BookStructureModel(session: session, readingID: gathering.id)
        let observe = Task { await structure.start() }
        await settle { structure.lanes.count == 3 }
        return World(gathering: gathering.id, tags: tags, structure: structure, observe: observe)
    }

    private func note(_ session: AppSession, _ w: World, _ paths: [String]) throws -> String {
        let post = try session.operations.createPost(title: "a note")
        for path in paths { try session.operations.applyTag(try #require(w.tags[path]), toPost: post.id) }
        return post.id
    }

    private func worn(_ db: AppDatabase, _ postID: String) async throws -> Set<String> {
        Set(try await db.read { db in
            try String.fetchAll(db, sql: """
                SELECT t.path FROM post_tag pt JOIN tag t ON t.id = pt.tag_id
                WHERE pt.post_id = ? AND pt.deleted_at IS NULL
                """, arguments: [postID])
        })
    }

    @Test func aMoveWritesTheFourStepsAndTheReceiptNamesTheTags() async throws {
        try await withLaneWorld { session, db in
            let w = try await world(session)
            defer { w.observe.cancel() }
            #expect(w.structure.lanesActive)
            let n = try note(session, w, ["week", "monday"])

            await w.structure.laneMoves.move(n, to: .lane(1), laneName: "tuesday")
            #expect(try await worn(db, n) == ["week", "tuesday"])
            #expect(session.status.spoken?.kind == .receipt)
            #expect(session.status.spoken?.text == "Moved to tuesday \u{2014} added #tuesday, removed #monday.")
            #expect(w.structure.laneMoves.ask == nil)
        }
    }

    /// R-1036-32 — "confirm and allow": the ask names the tag; her no changes
    /// nothing; her yes moves and takes exactly that tag off.
    @Test func aDestinationThatLeavesOutAWornTagAsksFirst() async throws {
        try await withLaneWorld { session, db in
            let w = try await world(session)
            defer { w.observe.cancel() }
            let n = try note(session, w, ["week", "monday", "done"])

            await w.structure.laneMoves.move(n, to: .lane(2), laneName: "thursday")
            let ask = try #require(w.structure.laneMoves.ask)
            #expect(ask.sentence == "Moving to thursday takes #done off.")
            #expect(try await worn(db, n) == ["week", "monday", "done"], "nothing written before her answer")

            // Her no.
            w.structure.laneMoves.ask = nil
            #expect(try await worn(db, n) == ["week", "monday", "done"], "no changes nothing")

            // Asked again, her yes.
            await w.structure.laneMoves.move(n, to: .lane(2), laneName: "thursday")
            let again = try #require(w.structure.laneMoves.ask)
            await w.structure.laneMoves.confirm(again, laneName: "thursday")
            #expect(try await worn(db, n) == ["week", "thursday"])
            #expect(w.structure.laneMoves.ask == nil)
            #expect(session.status.spoken?.text
                    == "Moved to thursday \u{2014} added #thursday, removed #monday, #done.")
        }
    }

    @Test func aMoveThatCannotWorkSpeaksThePlannersReason() async throws {
        try await withLaneWorld { session, db in
            let w = try await world(session)
            defer { w.observe.cancel() }
            let outside = try note(session, w, ["monday"])  // no #week — not in the gathering
            await w.structure.laneMoves.move(outside, to: .lane(1), laneName: "tuesday")
            #expect(session.status.spoken?.kind == .refusal)
            #expect(session.status.spoken?.text == GatheringLanes.MoveBlocker.notInGathering.reason)
            #expect(try await worn(db, outside) == ["monday"])
        }
    }

    /// The one dispatcher: a drop under another lane's heading moves; onto its
    /// own lane's heading a quiet nothing; onto a note in its own lane the
    /// teaching offer (L-3); onto a note in another lane, that lane.
    @Test func aDropRoutesThroughTheOneDispatcher() async throws {
        try await withLaneWorld { session, db in
            let w = try await world(session)
            defer { w.observe.cancel() }
            let a = try note(session, w, ["week", "monday"])
            let b = try note(session, w, ["week", "monday"])
            let c = try note(session, w, ["week", "tuesday"])
            let entries = try await db.read { try Queries.assembleReading($0, readingID: w.gathering) }
            let payload = BookStructureModel.BookDrag.post(a).payload

            // Onto its own lane's heading — nothing written, nothing said.
            _ = w.structure.acceptDrop(
                [payload], chapter: .end, post: .chapter(BookLanes.key(0)), entries: entries, viewOrder: nil)
            try? await Task.sleep(for: .milliseconds(200))
            #expect(try await worn(db, a) == ["week", "monday"])
            #expect(session.status.spoken == nil)

            // Onto a note in its own lane — the teaching offer.
            _ = w.structure.acceptDrop(
                [payload], chapter: .post(b), post: .post(b), entries: entries, viewOrder: nil)
            #expect(session.status.spoken?.text == BindCopy.teachingOffer)

            // Onto a note in ANOTHER lane — that lane.
            _ = w.structure.acceptDrop(
                [payload], chapter: .post(c), post: .post(c), entries: entries, viewOrder: nil)
            await settle { session.status.spoken?.kind == .receipt }
            #expect(try await worn(db, a) == ["week", "tuesday"])
            #expect(session.status.spoken?.text == "Moved to tuesday \u{2014} added #tuesday, removed #monday.")
        }
    }

    /// The false-offer rule: a target lights only where the move can work for
    /// the note in flight — never its own lane; the R-1036-32 ask's lane yes.
    @Test func aTargetLightsOnlyWhereTheMoveCanWork() async throws {
        try await withLaneWorld { session, db in
            let w = try await world(session)
            defer { w.observe.cancel() }
            let a = try note(session, w, ["week", "monday", "done"])
            let entries = try await db.read { try Queries.assembleReading($0, readingID: w.gathering) }

            let payload = w.structure.postDragPayload(a)
            #expect(payload == BookStructureModel.BookDrag.post(a).payload, "the shipped payload, byte for byte")
            await settle { !w.structure.laneMoves.lit.isEmpty }
            #expect(!w.structure.dropLights(.chapter(BookLanes.key(0)), entries: entries), "its own lane")
            #expect(w.structure.dropLights(.chapter(BookLanes.key(1)), entries: entries))
            #expect(w.structure.dropLights(.chapter(BookLanes.key(2)), entries: entries),
                    "the ask's lane lights — the move can work, after her yes")
            #expect(w.structure.dropLights(.unfiled, entries: entries))

            w.structure.laneMoves.endDrag()
            #expect(!w.structure.dropLights(.chapter(BookLanes.key(1)), entries: entries),
                    "no note in flight, nothing lights")
        }
    }

    @Test func theRefusalTableWordsBothLaneRefusals() {
        let blocked = OperationError.laneMoveRefused(
            postID: "p", readingID: "g", blocker: .filesElsewhere(lane: "monday"))
        #expect(OpsRefusalCopy.words(for: blocked, roads: .mac) == "Not moved \u{2014} it would still file under monday.")
        let asks = OperationError.laneMoveRemovesTags(postID: "p", readingID: "g", tagIDs: ["t"])
        #expect(OpsRefusalCopy.words(for: asks, roads: .mac) == LaneMoveCopy.removesTagsUnasked)
        #expect(!OpsRefusalCopy.message(for: blocked).hasPrefix("Refused:"))
        #expect(!OpsRefusalCopy.message(for: asks).hasPrefix("Refused:"))
    }

    @Test func theWordsNameTheTags() {
        #expect(LaneMoveCopy.moved(lane: "monday", added: ["monday"], removed: ["tuesday"])
                == "Moved to monday \u{2014} added #monday, removed #tuesday.")
        #expect(LaneMoveCopy.moved(lane: nil, added: [], removed: ["monday"])
                == "Moved to unfiled \u{2014} removed #monday.")
        #expect(LaneMoveCopy.moved(lane: "friday", added: ["friday"], removed: [])
                == "Moved to friday \u{2014} added #friday.")
        #expect(LaneMoveCopy.asksFirst(lane: "tuesday", removing: ["done"]) == "Moving to tuesday takes #done off.")
        #expect(LaneMoveCopy.asksFirst(lane: "tuesday", removing: ["done", "later"])
                == "Moving to tuesday takes #done and #later off.")
        #expect(LaneMoveCopy.asksFirst(lane: "tuesday", removing: ["a", "b", "c"])
                == "Moving to tuesday takes #a, #b and #c off.")
    }

    /// P-1: Move to Lane ▸ is drawn on a laned GATHERING's notes only, in Move
    /// to Chapter's seat (before Archive · Delete), declared once and doored
    /// for both its renderers.
    @Test func moveToLaneDrawsOnALanedGatheringOnly() {
        let laned = BookNoteTitleFacts(bookKind: .gathering, hasLanes: true)
        #expect(BookNoteTitleMenuTable.groups(laned) == [[.rename, .wingDoors, .export], [.moveToLane], [.archive, .delete]])
        #expect(!BookNoteTitleMenuTable.doors(BookNoteTitleFacts(bookKind: .gathering)).contains(.moveToLane))
        #expect(!BookNoteTitleMenuTable.doors(BookNoteTitleFacts(bookKind: .book, hasLanes: true)).contains(.moveToLane),
                "a book never — its kept lanes value is never read")
        #expect(BookNoteTitleMenuTable.capabilities.contains(.moveNoteToLane))
        #expect(BookView.contextMenuCapabilities.contains(.moveNoteToLane))
        let cap = CapabilityRegistry.capability(.moveNoteToLane)
        #expect(cap.doors.contains(.contextMenu) && cap.doors.contains(.surface))
        #expect(CapabilityRegistry.all.filter { $0.id == .moveNoteToLane }.count == 1)
    }
}

// MARK: - A new note in a lane (L-7, N-1)

@MainActor
@Suite("Lanes — a new note in a lane (VX-1037, L-7)", .serialized)
struct LaneMintFacesTests {
    private func settle(_ until: () -> Bool) async {
        for _ in 0..<300 where !until() { try? await Task.sleep(for: .milliseconds(10)) }
    }

    /// A lane's "+" mints wearing the gathering's tag AND the lane's, and the
    /// note files in that lane; a lane an EARLIER lane would catch greys with
    /// the planner's words, and its door refuses before minting.
    @Test func aLanesPlusMintsIntoItsLaneAndAnUnreachableLaneGreys() async throws {
        try await withLaneWorld { session, db in
            let ops = session.operations
            let week = try ops.createTag(name: "week").id
            let monday = try ops.createTag(name: "monday").id
            let errand = try ops.createTag(name: "errand").id
            let g = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
            // lane 0 #week (catches every note), lane 1 #monday, lane 2 #errand
            try ops.setGatheringLanes(g.id, lanes: [
                .init(name: "monday", rule: .tag(monday)),
                .init(name: "everything", rule: .tag(week)),
                .init(name: "errands", rule: .tag(errand)),
            ])
            let structure = BookStructureModel(session: session, readingID: g.id)
            let observe = Task { await structure.start() }
            defer { observe.cancel() }
            await settle { structure.laneMints.count == 3 }

            #expect(structure.laneMints[0]?.blocker == nil, "monday's + can land")
            let caught = try #require(structure.laneMints[2]?.blocker)
            #expect(caught.reason.contains("everything"), "errands' + greys: an earlier lane would catch the note")
            #expect(BookLanesCopy.mintHelp(structure.laneMints[2], lane: "errands") == caught.reason)

            let id = try #require(await structure.newPostInGathering(inLane: 0))
            let entries = try await db.read { try Queries.assembleReading($0, readingID: g.id) }
            #expect(entries.first { $0.postID == id }?.laneIndex == 0, "the note files in monday")
            let worn = Set(try await db.read { db in
                try String.fetchAll(db, sql: """
                    SELECT t.path FROM post_tag pt JOIN tag t ON t.id = pt.tag_id
                    WHERE pt.post_id = ? AND pt.deleted_at IS NULL
                    """, arguments: [id])
            })
            #expect(worn == ["week", "monday"])

            let count = entries.count
            #expect(await structure.newPostInGathering(inLane: 2) == nil, "refused before the mint")
            #expect(structure.lastError == caught.reason)
            #expect(try await db.read { try Queries.assembleReading($0, readingID: g.id) }.count == count,
                    "no stray note")
        }
    }

    /// Ladder round 1, O-F2 (P-2's false offer): the general doors mint into
    /// the lane of the note she is on, so they wear THAT lane's face. "mixed"
    /// files a note wearing #c (its rule `(#a AND #b) OR #c`) while its "+"
    /// greys (a nested group is beyond the planner), and the gathering's own
    /// face plans: on that note the general door greys with mixed's words, and
    /// its press refuses with them; on an unfiled note it wears the
    /// gathering's face. RED by behavioural revert (`generalMintFace` answering
    /// `gathering` alone — the face the doors wore before).
    @Test func theGeneralDoorsWearTheFaceOfTheLaneTheyMintInto() async throws {
        try await withLaneWorld { session, db in
            let ops = session.operations
            let week = try ops.createTag(name: "week").id
            let a = try ops.createTag(name: "a").id, b = try ops.createTag(name: "b").id
            let c = try ops.createTag(name: "c").id, d = try ops.createTag(name: "d").id
            let g = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
            try ops.setGatheringLanes(g.id, lanes: [
                .init(name: "mixed", rule: .or([.and([.tag(a), .tag(b)]), .tag(c)])),
                .init(rule: .tag(d)),
            ])
            let inMixed = try ops.createPost(title: "in mixed")
            try ops.applyTag(week, toPost: inMixed.id)
            try ops.applyTag(c, toPost: inMixed.id)
            let loose = try ops.createPost(title: "loose")
            try ops.applyTag(week, toPost: loose.id)
            let structure = BookStructureModel(session: session, readingID: g.id)
            let observe = Task { await structure.start() }
            defer { observe.cancel() }
            await settle { structure.laneMints.count == 2 && structure.gatheringMint != nil }

            let entries = try await db.read { try Queries.assembleReading($0, readingID: g.id) }
            let lane = BookLanes.mintLane(onNote: inMixed.id, entries: entries)
            #expect(lane == 0, "the note files under mixed")
            let mixed = try #require(structure.laneMints[0]?.blocker, "mixed's + greys")
            #expect(structure.gatheringMint?.blocker == nil, "the gathering's own + can land")
            let face = BookLanes.generalMintFace(
                lane: lane, laneMints: structure.laneMints, gathering: structure.gatheringMint)
            #expect(face?.blocker == mixed, "on a note in mixed the general door wears mixed's face")
            #expect(await structure.newPostInGathering(inLane: lane) == nil, "its press refuses")
            #expect(structure.lastError == mixed.reason, "with the words the face wore")

            let unfiled = BookLanes.generalMintFace(
                lane: BookLanes.mintLane(onNote: loose.id, entries: entries),
                laneMints: structure.laneMints, gathering: structure.gatheringMint)
            #expect(unfiled == structure.gatheringMint, "an unfiled note: the gathering's face, as today")
            #expect(BookLanes.generalMintFace(lane: 7, laneMints: structure.laneMints,
                                              gathering: structure.gatheringMint) == structure.gatheringMint,
                    "a lane the faces do not carry: the gathering's face")
        }
    }

    @Test func theGeneralDoorsMintIntoTheLaneOfTheNoteSheIsOn() {
        let entries = [
            Queries.ReadingEntry(postID: "a", title: "a", entryDate: nil, sectionPath: "monday", laneIndex: 0),
            Queries.ReadingEntry(postID: "b", title: "b", entryDate: nil, sectionPath: nil, laneIndex: nil),
        ]
        #expect(BookLanes.mintLane(onNote: "a", entries: entries) == 0)
        #expect(BookLanes.mintLane(onNote: "b", entries: entries) == nil, "an unfiled note — as today")
        #expect(BookLanes.mintLane(onNote: nil, entries: entries) == nil, "no note — as today")
        #expect(BookLanes.mintLane(onNote: "gone", entries: entries) == nil)
    }
}
