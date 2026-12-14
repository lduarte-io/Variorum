import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// What a `tag.path` fold leaves behind in the places that name a tag BY ID
/// rather than by application — a gathering's rule, a lane's rule, a book's
/// collecting rule and tagging list, a stored group-by, an Arrivals row's
/// reason, what a shared gathering lets an AI client reach — and the wing
/// move that re-points them. The fold retires one copy into the other
/// (`tag.folded_into`) and moves every wearing; everything that remembers the
/// retired copy READS it as its survivor (R-1186-2; notes/plans/vx-1186/
/// design.md §7), so nothing she built changes what it shows or does. Every
/// outcome is asserted on BOTH devices after a real fold on the fake server.
@Suite("tag.path fold — terms naming the retired copy read as its survivor")
struct TagPathFoldTermsTests {
    // MARK: - The fold the suite reads through

    /// The world before the fold: B holds "walk" (the copy that will retire)
    /// and has built on it; A has not yet minted its own.
    struct Stage {
        let a: SyncClient, b: SyncClient, server: FakeSyncServer
        /// The wing everything lives in ("" = Home).
        let wing: String
        /// B's "walk" — retired into A's at the fold.
        let retired: String
    }

    /// B mints "walk" in the wing (an additional wing A made and both met
    /// on, when `inWing`) and builds on it; `build` answers its world.
    func stage<World>(
        inWing: Bool = false, _ build: (Operations, _ wing: String, _ walk: VariorumCore.Tag) throws -> World
    ) async throws -> (Stage, World) {
        let (a, b, server) = try furniturePair()
        var wing = ""
        if inWing {
            wing = try a.with { ops, _ in try ops.createWing(name: "the garden wing").id }
            try await productionQuiescence(a, b, server: server)
        }
        let (walk, world) = try b.with { ops, _ in
            let walk = try ops.createTag(name: "walk", wingID: wing.isEmpty ? nil : wing)
            return (walk.id, try build(ops, wing, walk))
        }
        return (Stage(a: a, b: b, server: server, wing: wing, retired: walk), world)
    }

    /// A, earlier by its clock, mints its own "walk"; at quiescence B's copy
    /// is retired into A's on both devices. Answers the survivor.
    @discardableResult
    func fold(_ s: Stage) async throws -> String {
        let survivor = try s.a.with { ops, _ in
            try ops.createTag(name: "walk", wingID: s.wing.isEmpty ? nil : s.wing).id
        }
        try await productionQuiescence(s.a, s.b, server: s.server)
        #expect(try s.a.syncedDump() == s.b.syncedDump(), "the fold converged")
        for client in [s.a, s.b] {
            #expect(try client.db.fetchString("SELECT folded_into FROM tag WHERE id = ?", [s.retired]) == survivor,
                    "\(client.name): the premise — B's copy is RETIRED into A's")
            #expect(try client.db.deletedAt("tag", survivor) == nil)
        }
        return survivor
    }

    func members(_ client: SyncClient, _ readingID: String) async throws -> [String] {
        try await client.db.read { try Queries.assembleReading($0, readingID: readingID).map(\.postID) }
    }

    func wears(_ client: SyncClient, _ postID: String, _ tagID: String) throws -> Int? {
        try client.db.fetchInt(
            "SELECT COUNT(*) FROM post_tag WHERE post_id = ? AND tag_id = ? AND deleted_at IS NULL", [postID, tagID])
    }

    // MARK: - A rule, a lane, a tagging list (the shipped dead-term pin, un-armed)

    /// B mints "monday" offline, wears it on a shared note, and names it in a
    /// gathering's rule, in a lane's rule and in a book's tagging list; A mints
    /// the same path offline, earlier by its clock, and keeps. After the fold
    /// the note wears A's tag on both devices — and every term still naming
    /// B's retired copy reads as A's: the gathering assembles the note, the
    /// lane files it, a note written in the book wears A's tag, and every
    /// label and rule reader names it.
    @Test func termsNamingTheRetiredDuplicateReadAsTheSurvivorAfterTheFold() async throws {
        let (a, b, server) = try furniturePair()
        let noteID = try a.with { ops, _ in
            let post = try ops.createPost(title: "monday's note", profile: .generic)
            _ = try ops.newBlock(in: post.id, text: "a walk on monday", registeringUndo: false)
            return post.id
        }
        try await productionQuiescence(a, b, server: server)

        let world = try b.with { ops, _ in
            let monday = try ops.createTag(name: "monday")
            let week = try ops.createTag(name: "week")
            _ = try ops.applyTag(monday.id, toPost: noteID)
            _ = try ops.applyTag(week.id, toPost: noteID)
            let byRule = try ops.createReading(
                name: "mondays", kind: .gathering,
                querySpec: try RuleGrammar.encode(.tag(monday.id)))
            let byLane = try ops.createReading(
                name: "the week", kind: .gathering,
                querySpec: try RuleGrammar.encode(.tag(week.id)),
                lanes: [GatheringLanes.Lane(rule: .tag(monday.id))])
            let byOutflow = try ops.createReading(
                name: "monday book", kind: .book, autoTagIDs: [monday.id])
            return (monday: monday.id, byRule: byRule.id, byLane: byLane.id, byOutflow: byOutflow.id)
        }
        /// A note written in the outflow book — one road for the note before
        /// the fold and the notes after it.
        func writtenInTheBook(_ client: SyncClient) throws -> String {
            try client.with { ops, _ in try ops.newPostInReading(world.byOutflow).id }
        }
        // Before the fold each of the three terms reaches its note on B.
        let reachedBefore = try await b.db.read { db in
            (rule: try Queries.assembleReading(db, readingID: world.byRule).map(\.postID),
             lane: try Queries.assembleReading(db, readingID: world.byLane).first { $0.postID == noteID }?.laneIndex)
        }
        #expect(reachedBefore.rule.contains(noteID), "B, before the fold: the gathering's rule reaches the note")
        #expect(reachedBefore.lane == 0, "B, before the fold: the lane's rule files the note")
        #expect(try wears(b, try writtenInTheBook(b), world.monday) == 1,
                "B, before the fold: a note written in the book wears the outflow's tag")
        let keeper = try a.with { ops, _ in try ops.createTag(name: "monday").id }

        try await productionQuiescence(a, b, server: server)
        #expect(try a.syncedDump() == b.syncedDump())

        for client in [a, b] {
            // The fold itself: B's copy retired into A's, the note's wearing on A's.
            #expect(try client.db.fetchString("SELECT folded_into FROM tag WHERE id = ?", [world.monday]) == keeper)
            #expect(try client.db.deletedAt("tag", keeper) == nil)
            #expect(try wears(client, noteID, keeper) == 1,
                    "\(client.name): the note's application was re-pointed to the keeper")
            // Each term still names the retired copy: nothing stored was rewritten.
            let terms = try await client.db.read { db in
                try [("query_spec", world.byRule), ("lanes", world.byLane), ("auto_tag_ids", world.byOutflow)]
                    .map { column, readingID in
                        (column, try String.fetchOne(
                            db, sql: "SELECT \(column) FROM reading WHERE id = ?", arguments: [readingID]) ?? "")
                    }
            }
            for (column, spec) in terms {
                #expect(spec.contains(world.monday), "\(client.name): reading.\(column) still names the retired copy")
            }
            // …and each reads it as the survivor (S1, S2, S46).
            #expect(try await members(client, world.byRule).contains(noteID),
                    "\(client.name): the gathering's rule reaches the note wearing the path")
            let laneEntry = try await client.db.read { db in
                try Queries.assembleReading(db, readingID: world.byLane).first { $0.postID == noteID }
            }
            #expect(laneEntry?.laneIndex == 0, "\(client.name): the lane's rule files the note wearing the path")
            #expect(try wears(client, try writtenInTheBook(client), keeper) == 1,
                    "\(client.name): a note written in the book wears the survivor")
            // Every label names the survivor (S6, S7, S54) and every rule
            // reader finds the note (S8, S10, S11, S57), the search's
            // association included (S26).
            let read = try await client.db.read { db in
                (paths: try Queries.tagPaths(db, ids: [world.monday]),
                 lane: try Queries.gatheringLanes(db, readingID: world.byLane).map(\.name),
                 chips: try Queries.ruleTagPaths(db)[world.byRule],
                 chip: try Queries.readingsContaining(db, postID: noteID).map(\.id),
                 card: try Queries.smartBookMembership(db, postIDs: [noteID])[noteID] ?? [],
                 words: try Queries.bookWordCounts(db)[world.byRule] ?? 0,
                 folder: try Queries.taggedPostItems(db, tagID: world.monday).map(\.postID),
                 everything: try Queries.everythingTagged(db, tagID: world.monday).postIDs)
            }
            #expect(read.paths == [world.monday: "monday"], "\(client.name): the retired copy's label is the survivor's path")
            #expect(read.lane == ["monday"], "\(client.name): the lane reads as its survivor")
            #expect(read.chips == ["monday"], "\(client.name): the shelf chip names the survivor")
            #expect(read.chip.contains(world.byRule), "\(client.name): the membership chip lists the gathering")
            #expect(read.card.contains("mondays"), "\(client.name): the Library card names the gathering")
            #expect(read.words > 0, "\(client.name): the gathering's word count counts the note")
            #expect(read.folder.contains(noteID), "\(client.name): a folder opened on the retired copy lists the note")
            #expect(read.everything.contains(noteID), "\(client.name): everything tagged the retired copy finds the note")
            let associated = try await client.db.read { db in
                try Queries.searchTagAssociations(
                    db, query: SearchQueryParser.parse("#monday", typeAhead: true, visibility: .living,
                                                       locale: Locale(identifier: "en_US")),
                    scope: SearchScope(wingID: "")).map(\.readingID)
            }
            #expect(associated.contains(world.byRule) && associated.contains(world.byOutflow),
                    "\(client.name): #monday surfaces the gathering it flows into and the book whose writing carries it")
        }
    }

    // MARK: - "not" never widens

    /// "garden and not walk" naming B's retired walk: before the fold it held
    /// back the note wearing walk; after it, it still does — on both devices.
    /// A rule that is only walk shows exactly the notes it showed.
    @Test func aRuleWithNotNamingTheRetiredCopyNeverWidens() async throws {
        let (s, w) = try await stage { ops, _, walk in
            let garden = try ops.createTag(name: "garden")
            let plain = try ops.createPost(title: "plain garden")
            let walked = try ops.createPost(title: "a garden walk")
            _ = try ops.applyTag(garden.id, toPost: plain.id)
            _ = try ops.applyTag(garden.id, toPost: walked.id)
            _ = try ops.applyTag(walk.id, toPost: walked.id)
            let not = try ops.createReading(
                name: "garden, no walks", kind: .gathering,
                querySpec: try RuleGrammar.encode(.and([.tag(garden.id), .not(.tag(walk.id))])))
            let only = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(walk.id)))
            return (plain: plain.id, walked: walked.id, not: not.id, only: only.id)
        }
        let before = (not: try await members(s.b, w.not), only: try await members(s.b, w.only))
        #expect(before.not == [w.plain] && before.only == [w.walked], "B, before the fold")
        try await fold(s)
        for client in [s.a, s.b] {
            #expect(try await members(client, w.not) == before.not, "\(client.name): \"not walk\" holds back what it held")
            #expect(try await members(client, w.only) == before.only, "\(client.name): \"walk\" shows what it showed")
        }
    }

    // MARK: - A lane: it keeps its notes, and a move into it applies the survivor

    @Test func aLaneNamingTheRetiredCopyKeepsItsNotesAndAMoveIntoItAppliesTheSurvivor() async throws {
        let (s, w) = try await stage { ops, _, walk in
            let garden = try ops.createTag(name: "garden")
            let walked = try ops.createPost(title: "walked")
            let planted = try ops.createPost(title: "planted")
            _ = try ops.applyTag(walk.id, toPost: walked.id)
            _ = try ops.applyTag(garden.id, toPost: planted.id)
            let board = try ops.createReading(
                name: "the board", kind: .gathering,
                querySpec: try RuleGrammar.encode(.or([.tag(walk.id), .tag(garden.id)])),
                lanes: [GatheringLanes.Lane(rule: .tag(walk.id)), GatheringLanes.Lane(rule: .tag(garden.id))])
            return (garden: garden.id, walked: walked.id, planted: planted.id, board: board.id)
        }
        let survivor = try await fold(s)
        func lanes(_ client: SyncClient) async throws -> [String: Int] {
            try await client.db.read { db in
                var map: [String: Int] = [:]
                for entry in try Queries.assembleReading(db, readingID: w.board) { map[entry.postID] = entry.laneIndex ?? -1 }
                return map
            }
        }
        for client in [s.a, s.b] {
            #expect(try await lanes(client)[w.walked] == 0, "\(client.name): the lane naming the retired copy keeps its note")
        }
        let move = try s.a.with { ops, _ in
            try ops.moveNoteToLane(w.planted, in: w.board, to: .lane(0), allowRemoving: [w.garden])
        }
        #expect(move.addedPaths == ["walk"], "the move puts on the survivor")
        try await productionQuiescence(s.a, s.b, server: s.server)
        for client in [s.a, s.b] {
            #expect(try wears(client, w.planted, survivor) == 1, "\(client.name): the moved note wears the survivor")
            #expect(try wears(client, w.planted, s.retired) == 0, "\(client.name): never the retired copy")
            #expect(try await lanes(client)[w.planted] == 0, "\(client.name): it files in the lane")
        }
    }

    // MARK: - A book's collecting rule hears a tagging made with the survivor

    @Test(arguments: [IntakeSeating.auto, .arrivals])
    func aBookWhoseRuleNamesTheRetiredCopyHearsATaggingWithTheSurvivor(_ seating: IntakeSeating) async throws {
        let (s, book) = try await stage { ops, _, walk in
            try ops.createReading(
                name: "walks", kind: .book, querySpec: try RuleGrammar.encode(.tag(walk.id)),
                intakeSeating: seating).id
        }
        let survivor = try await fold(s)
        let note = try s.a.with { ops, _ in
            let note = try ops.createPost(title: "a walk after the fold")
            _ = try ops.applyTag(survivor, toPost: note.id)
            return note.id
        }
        try await productionQuiescence(s.a, s.b, server: s.server)
        for client in [s.a, s.b] {
            let status = try client.db.fetchString(
                "SELECT status FROM reading_post WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL",
                [book, note])
            #expect(status == (seating == .auto ? "member" : "arrival"),
                    "\(client.name): the book heard the survivor's tagging and \(seating == .auto ? "seated" : "belled") it")
        }
    }

    // MARK: - A stored group-by keeps its headings; an Arrivals row keeps its name

    @Test func aStoredGroupByNamingTheRetiredCopyKeepsItsHeadings() async throws {
        let (s, w) = try await stage { ops, _, walk in
            let fast = try ops.createTag(parent: walk.id, name: "fast")
            let slow = try ops.createTag(parent: walk.id, name: "slow")
            let sprint = try ops.createPost(title: "sprint")
            let amble = try ops.createPost(title: "amble")
            _ = try ops.applyTag(fast.id, toPost: sprint.id)
            _ = try ops.applyTag(slow.id, toPost: amble.id)
            let book = try ops.createReading(name: "walks by pace", kind: .book, groupingTagId: walk.id)
            _ = try ops.addPostToReading(sprint.id, to: book.id)
            _ = try ops.addPostToReading(amble.id, to: book.id)
            return (sprint: sprint.id, amble: amble.id, book: book.id)
        }
        func headings(_ client: SyncClient) async throws -> [String: String] {
            try await client.db.read { db in
                var map: [String: String] = [:]
                for entry in try Queries.assembleReading(db, readingID: w.book) { map[entry.postID] = entry.sectionPath }
                return map
            }
        }
        let retired = s.retired
        func family(_ client: SyncClient) async throws -> [String: String] {
            try await client.db.read { try Queries.tagFamilySections($0, rootID: retired, postIDs: [w.sprint, w.amble]) }
        }
        let expected = [w.sprint: "walk/fast", w.amble: "walk/slow"]
        #expect(try await headings(s.b) == expected, "B, before the fold")
        try await fold(s)
        for client in [s.a, s.b] {
            #expect(try await headings(client) == expected, "\(client.name): the stored group-by keeps its headings")
            #expect(try await family(client) == expected,
                    "\(client.name): the Index's family read files the notes under the survivor's children")
        }
    }

    @Test func anArrivalRungByTheRetiredCopyReadsTaggedWithItsSurvivorsName() async throws {
        let (s, book) = try await stage { ops, _, walk in
            let book = try ops.createReading(
                name: "walks", kind: .book, querySpec: try RuleGrammar.encode(.tag(walk.id)), intakeSeating: .arrivals)
            let note = try ops.createPost(title: "a walk")
            _ = try ops.applyTag(walk.id, toPost: note.id)
            return book.id
        }
        func label(_ client: SyncClient) async throws -> [String?] {
            try await client.db.read { try Queries.bookArrivals($0, readingID: book, limit: 10).rows.map(\.tagPath) }
        }
        #expect(try await label(s.b) == ["walk"], "B, before the fold: the row reads \"Tagged #walk\"")
        try await fold(s)
        for client in [s.a, s.b] {
            #expect(try await label(client) == ["walk"], "\(client.name): the row still reads \"Tagged #walk\"")
        }
    }

    // MARK: - What an AI client reaches through a shared gathering

    /// A client granted read on two gatherings — "garden and not walk" and
    /// "walk" — reaches exactly the notes each showed before the fold, on
    /// each device (grants are local: each device grants its own client).
    @Test func aSharedGatheringNamingTheRetiredCopyReachesTheSameNotes() async throws {
        let (s, w) = try await stage { ops, _, walk in
            let garden = try ops.createTag(name: "garden")
            var notes: [String] = []
            for (title, tags) in [("plain", [garden.id]), ("both", [garden.id, walk.id]), ("walked", [walk.id])] {
                let note = try ops.createPost(title: title)
                for tag in tags { _ = try ops.applyTag(tag, toPost: note.id) }
                notes.append(note.id)
            }
            let not = try ops.createReading(
                name: "garden, no walks", kind: .gathering,
                querySpec: try RuleGrammar.encode(.and([.tag(garden.id), .not(.tag(walk.id))])))
            let only = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(walk.id)))
            return (notes: notes, not: not.id, only: only.id)
        }
        func grant(_ client: SyncClient) throws {
            try client.with { ops, _ in
                let mcp = try ops.recordMCPContact(name: "claude-code", version: "2.1")
                _ = try ops.approveMCPClient(mcp.id, granting: nil)
                for gathering in [w.not, w.only] {
                    _ = try ops.grantMCPAccess(
                        mcp.id, .init(rung: .read, scopeKind: .gathering, scopeID: gathering, duration: .always))
                }
            }
        }
        func reach(_ client: SyncClient) async throws -> [String: Set<String>] {
            let facts = try await client.db.read { try Queries.mcpNoteFacts($0, noteIDs: w.notes) }
            var reached: [String: Set<String>] = [:]
            for (note, fact) in facts { for gathering in fact.gatheringIDs { reached[gathering, default: []].insert(note) } }
            return reached
        }
        try grant(s.b)
        let before = try await reach(s.b)
        #expect(before == [w.not: [w.notes[0]], w.only: [w.notes[1], w.notes[2]]], "B, before the fold")
        try await fold(s)
        try grant(s.a)
        for client in [s.a, s.b] {
            #expect(try await reach(client) == before,
                    "\(client.name): the shared gatherings reach the same notes — \"not\" included, nothing widened")
        }
    }

    // MARK: - A write that passes a retired id back

    /// A write that hands a retired copy's id back is accepted and stored AS
    /// GIVEN (nothing is normalized at write), and the act then works with the
    /// survivor; a deleted tag refuses exactly as before.
    @Test func aWriteThatPassesARetiredIdBackIsStoredAsGivenAndADeletedOneRefuses() async throws {
        let (s, w) = try await stage { ops, _, _ in
            let gone = try ops.createTag(name: "gone")
            try ops.deleteTag(gone.id, removing: .empty)
            let book = try ops.createReading(name: "a book", kind: .book)
            let garden = try ops.createTag(name: "garden")
            let gathering = try ops.createReading(
                name: "a gathering", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(garden.id)))
            return (gone: gone.id, book: book.id, gathering: gathering.id)
        }
        let survivor = try await fold(s)
        let (spawned, member) = try s.b.with { ops, db in
            try ops.setReadingOutflow(w.book, tagIDs: [s.retired])
            try ops.setReadingQuerySpec(w.gathering, querySpec: try RuleGrammar.encode(.tag(s.retired)))
            let spawned = try ops.createReading(name: "spawned", kind: .book, autoTagIDs: [s.retired])
            #expect(try db.read { try Queries.tagIsLive($0, id: s.retired, wingID: "") },
                    "a retired copy is live for the spawn's prefill while its survivor is")
            // A member that wears the survivor is untagged by hand: the offer
            // counts it, and the act tags it with the survivor.
            let member = try ops.createPost(title: "member")
            _ = try ops.addPostToReading(member.id, to: w.book)
            #expect(try db.fetchInt("SELECT COUNT(*) FROM post_tag WHERE post_id = ? AND tag_id = ? AND deleted_at IS NULL",
                                    [member.id, survivor]) == 1, "a hand-add wears the survivor")
            try ops.removeTag(survivor, fromPost: member.id)
            #expect(try db.read { try Queries.membersMissingTag($0, readingID: w.book, tagID: s.retired) } == 1)
            #expect(try db.read { try Queries.membersMissingAnyOutflowTag($0, readingID: w.book) } == 1)
            #expect(try ops.tagAllMembers(w.book) == 1)
            // A deleted tag refuses as it always did.
            #expect(throws: OperationError.tagNotFound(id: w.gone)) { try ops.setReadingOutflow(w.book, tagIDs: [w.gone]) }
            #expect(throws: OperationError.tagNotFound(id: w.gone)) {
                try ops.createReading(name: "refused", kind: .book, autoTagIDs: [w.gone])
            }
            #expect(try !db.read { try Queries.tagIsLive($0, id: w.gone, wingID: "") })
            return (spawned.id, member.id)
        }
        try await productionQuiescence(s.a, s.b, server: s.server)
        for client in [s.a, s.b] {
            for readingID in [w.book, spawned] {
                #expect(try client.db.fetchString("SELECT auto_tag_ids FROM reading WHERE id = ?", [readingID])
                        == Reading.encodeOutflow([s.retired]), "\(client.name): the tagging list stored as given")
            }
            #expect(try client.db.fetchString("SELECT query_spec FROM reading WHERE id = ?", [w.gathering])
                    == (try RuleGrammar.encode(.tag(s.retired))), "\(client.name): the rule stored as given")
            #expect(try wears(client, member, survivor) == 1, "\(client.name): tagging every member applied the survivor")
        }
    }

    // MARK: - E30: the wing move adopts a retired copy by its survivor's path

    enum MoveRoad: CaseIterable, Sendable { case herBookMove, moveEverything, wireBookMove }

    /// A book (collecting rule, tagging list and group-by) and a gathering
    /// (rule and lane), each naming B's retired "walk", moved out of their
    /// wing to Home by each road that reaches `adoptReadingTags`: every id is
    /// adopted by the SURVIVOR's path, so the book keeps its headings, and a
    /// gathering whose notes move with it shows the same notes in the same
    /// lanes (notes/plans/vx-1186/design.md §7, edge E30). The wire moves books only.
    @Test(arguments: MoveRoad.allCases)
    func aBookAndAGatheringNamingTheRetiredCopyMoveToAnotherWingByTheSurvivorsPath(_ road: MoveRoad) async throws {
        let (s, w) = try await stage(inWing: true) { ops, wing, walk in
            let fast = try ops.createTag(parent: walk.id, name: "fast", wingID: wing)
            let garden = try ops.createTag(name: "garden", wingID: wing)
            let sprint = try ops.createPost(title: "sprint", wingId: wing)
            let bed = try ops.createPost(title: "the bed", wingId: wing)
            _ = try ops.applyTag(fast.id, toPost: sprint.id)
            _ = try ops.applyTag(garden.id, toPost: bed.id)
            let book = try ops.createReading(
                name: "walks", kind: .book, groupingTagId: walk.id,
                querySpec: try RuleGrammar.encode(.tag(walk.id)), wingId: wing, autoTagIDs: [walk.id])
            _ = try ops.addPostToReading(bed.id, to: book.id)
            let gathering = try ops.createReading(
                name: "the board", kind: .gathering,
                querySpec: try RuleGrammar.encode(.or([.tag(walk.id), .tag(garden.id)])), wingId: wing,
                lanes: [GatheringLanes.Lane(rule: .tag(walk.id))])
            return (sprint: sprint.id, bed: bed.id, book: book.id, gathering: gathering.id)
        }
        let survivor = try await fold(s)
        func assembly(_ client: SyncClient, _ readingID: String) async throws -> [String: String] {
            try await client.db.read { db in
                var map: [String: String] = [:]
                for entry in try Queries.assembleReading(db, readingID: readingID) {
                    map[entry.postID] = "\(entry.sectionPath ?? "-") · \(entry.laneIndex.map(String.init) ?? "-")"
                }
                return map
            }
        }
        let book = try await assembly(s.b, w.book)
        let gathering = try await assembly(s.b, w.gathering)
        #expect(book[w.sprint] == "walk/fast · -" && book[w.bed] != nil,
                "after the fold, before the move: the book's members under the survivor's headings")
        #expect(gathering[w.sprint] == "walk · 0", "the lane naming the retired copy files the walker")
        try s.b.with { ops, _ in
            switch road {
            case .herBookMove:
                _ = try ops.moveReadingToWing(w.book, to: "")
                _ = try ops.moveReadingToWing(w.gathering, to: "")
            case .moveEverything:
                _ = try ops.moveWingContents(from: s.wing, to: "")
            case .wireBookMove:
                _ = try ops.mcpMoveBookToWing(w.book, to: "", undoLabel: "a client's book wing move")
            }
        }
        try await productionQuiescence(s.a, s.b, server: s.server)
        #expect(try s.a.syncedDump() == s.b.syncedDump())
        for client in [s.a, s.b] {
            let homeWalk = try client.db.fetchString(
                "SELECT id FROM tag WHERE wing_id = '' AND path = 'walk' AND deleted_at IS NULL", []) ?? "?"
            #expect(homeWalk != survivor, "\(client.name): Home holds its own walk")
            let moved = try await client.db.read { try Reading.fetchOne($0, key: w.book) }
            #expect(RuleGrammar.decode(moved?.querySpec) == .tag(homeWalk),
                    "\(client.name): the book's rule adopted by the survivor's path")
            #expect(moved?.autoTagIDs == [homeWalk], "\(client.name): its tagging list too")
            #expect(moved?.groupingTagId == homeWalk, "\(client.name): and its group-by")
            #expect(try await assembly(client, w.book) == book,
                    "\(client.name): the book shows the same notes under the same headings")
            if road != .wireBookMove {
                let movedGathering = try await client.db.read { try Reading.fetchOne($0, key: w.gathering) }
                #expect(GatheringLanes.decode(movedGathering?.lanes) == [GatheringLanes.Lane(rule: .tag(homeWalk))],
                        "\(client.name): the lane adopted by the survivor's path")
                let ruleIDs = RuleGrammar.tagIDs(of: RuleGrammar.decode(movedGathering?.querySpec))
                #expect(ruleIDs.contains(homeWalk), "\(client.name): the gathering's rule too")
            }
            if road == .moveEverything {
                #expect(try await assembly(client, w.gathering) == gathering,
                        "\(client.name): the gathering, its notes moved with it, shows the same notes in the same lanes")
            }
        }
    }

    // MARK: - A deleted class and an unresolved id read as a deleted tag reads

    /// The dead term the tag-delete build inherits is unchanged: her deleted
    /// tag, a copy retired into a deleted root, a fold loop and an id this
    /// store never held each match nothing, never hold anything back, carry
    /// no label and are refused by a tagging list as a deleted tag is.
    @Test func aDeletedClassAndAnUnresolvedIdReadAsADeletedTagReads() throws {
        try withOperations { ops, db in
            let garden = try ops.createTag(name: "garden")
            let gone = try ops.createTag(name: "gone")
            let retiredIntoGone = try ops.createTag(name: "gone-copy")
            let loopA = try ops.createTag(name: "loop-a")
            let loopB = try ops.createTag(name: "loop-b")
            let note = try ops.createPost(title: "garden note")
            _ = try ops.applyTag(garden.id, toPost: note.id)
            try ops.deleteTag(gone.id, removing: .empty)
            try db.write { db in
                let dead = "2026-12-02T00:00:00.000Z"
                for (id, into) in [(retiredIntoGone.id, gone.id), (loopA.id, loopB.id), (loopB.id, loopA.id)] {
                    try db.execute(
                        sql: "UPDATE tag SET deleted_at = ?, folded_into = ? WHERE id = ?", arguments: [dead, into, id])
                }
            }
            for dead in [gone.id, retiredIntoGone.id, loopA.id, "no-such-tag"] {
                let positive = try ops.createReading(
                    name: "only \(dead)", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(dead)))
                let negative = try ops.createReading(
                    name: "garden, not \(dead)", kind: .gathering,
                    querySpec: try RuleGrammar.encode(.and([.tag(garden.id), .not(.tag(dead))])))
                #expect(try db.read { try Queries.assembleReading($0, readingID: positive.id) }.isEmpty,
                        "\(dead): a dead term matches nothing")
                #expect(try db.read { try Queries.assembleReading($0, readingID: negative.id).map(\.postID) } == [note.id],
                        "\(dead): \"not\" a dead term holds nothing back — as a deleted tag's does")
                #expect(try db.read { try Queries.tagPaths($0, ids: [dead]) }.isEmpty, "\(dead): no label")
                #expect(try db.read { try Queries.arrivalTagPaths($0, tagIDs: [dead]) }.isEmpty, "\(dead): no Arrivals name")
                #expect(try !db.read { try Queries.tagIsLive($0, id: dead, wingID: "") }, "\(dead): not live")
                #expect(throws: OperationError.tagNotFound(id: dead)) {
                    try ops.createReading(name: "tags with \(dead)", kind: .book, autoTagIDs: [dead])
                }
            }
        }
    }
}
