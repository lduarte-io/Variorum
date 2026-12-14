//
//  LaneEditFacesTests.swift
//  VariorumTests
//
//  VX-1037 — making and changing lanes (the VX-1085 run, batch 4, piece 8;
//  L-8, her R-1036-41): the lane set's pure edits (rename, Move Up / Move
//  Down, the settings sheet's drag, remove, "+ add lane"'s quick path, "a lane
//  for each tag under ‹family›", New Gathering's quick path), the rule editor's
//  LANE mode (Edit Rule… on one lane, "a rule…" for a new one, the name ask),
//  removing a lane never untagging, and the seven doors declared once.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withEditWorld<T>(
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
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 41))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

@MainActor
@Suite("Lanes — making and changing them (VX-1037, L-8)", .serialized)
struct LaneEditFacesTests {
    private let mon = GatheringLanes.Lane(rule: .tag("mon"))
    private let tue = GatheringLanes.Lane(rule: .tag("tue"))
    private let wed = GatheringLanes.Lane(name: "midweek", rule: .and([.tag("wed"), .not(.tag("done"))]))

    @Test func theEditsAnswerTheWholeSetOrNothing() {
        let set = [mon, tue, wed]
        // Rename: her name, a blank name unsets it, a no-op is nil.
        #expect(GatheringLaneEdits.renamed(set, at: 0, to: " monday ")?.first?.name == "monday")
        let unset = GatheringLaneEdits.renamed(set, at: 2, to: "  ")
        #expect(unset != nil && unset?.last?.name == nil)
        #expect(GatheringLaneEdits.renamed(set, at: 2, to: "midweek") == nil)
        // Move Up / Move Down, nil at the edges (the door is not drawn).
        #expect(GatheringLaneEdits.moved(set, at: 1, up: true) == [tue, mon, wed])
        #expect(GatheringLaneEdits.moved(set, at: 0, up: true) == nil)
        #expect(GatheringLaneEdits.moved(set, at: 2, up: false) == nil)
        // The sheet's drag: before a later lane, before an earlier, and last.
        #expect(GatheringLaneEdits.moved(set, from: 0, before: 2) == [tue, mon, wed])
        #expect(GatheringLaneEdits.moved(set, from: 2, before: 0) == [wed, mon, tue])
        #expect(GatheringLaneEdits.moved(set, from: 0, before: nil) == [tue, wed, mon])
        #expect(GatheringLaneEdits.moved(set, from: 0, before: 1) == nil, "onto its own place")
        // Remove; add a one-tag lane (never twice); a family's children.
        #expect(GatheringLaneEdits.removed(set, at: 1) == [mon, wed])
        #expect(GatheringLaneEdits.appendingTagLane(set, tagID: "thu")?.last == .init(rule: .tag("thu")))
        #expect(GatheringLaneEdits.appendingTagLane(set, tagID: "mon") == nil)
        #expect(GatheringLaneEdits.appendingFamily(set, childTagIDs: ["mon", "thu", "fri"])?
                    .map(\.rule) == [.tag("mon"), .tag("tue"), wed.rule, .tag("thu"), .tag("fri")])
        #expect(GatheringLaneEdits.appendingFamily(set, childTagIDs: ["mon", "tue"]) == nil)
    }

    /// Ladder round 1, O-F4 (P-2 — a door that cannot act is not drawn): "+
    /// add lane" offers only the tags without their one-tag lane, and "a lane
    /// for each tag under…" only the families with a child still unlaned —
    /// before, every wing tag was offered and a laned one's press wrote
    /// nothing and said nothing. RED by behavioural revert (`addableTags`
    /// answering `tags`; `addableFamilies` every tag with children).
    @Test func theAddMenusOfferOnlyWhatTheyCanAdd() {
        func tag(_ id: String, parent: String? = nil) -> VariorumCore.Tag {
            VariorumCore.Tag(id: id, parentId: parent, name: id, path: parent.map { "\($0)/\(id)" } ?? id,
                             createdAt: .distantPast, updatedAt: .distantPast)
        }
        let week = tag("week"), monT = tag("mon", parent: "week"), tueT = tag("tue", parent: "week")
        let errand = tag("errand"), done = tag("done"), home = tag("home"), inbox = tag("inbox", parent: "home")
        let wing = [week, monT, tueT, errand, done, home, inbox]
        let lanes = [mon, tue, wed, GatheringLanes.Lane(rule: .tag("errand"))]
        #expect(GatheringLaneEdits.addableTags(wing, lanes: lanes).map(\.id) == ["week", "done", "home", "inbox"],
                "mon, tue and errand have their lanes; wed's lane is a longer rule, so no tag is taken by it")
        #expect(GatheringLaneEdits.addableTags(wing, lanes: []).map(\.id) == wing.map(\.id))
        let families = GatheringLaneEdits.addableFamilies(wing, lanes: lanes)
        #expect(families.map(\.family.id) == ["home"], "every child of #week is laned; #home's #inbox is not")
        #expect(families.first?.children == ["inbox"])
        #expect(GatheringLaneEdits.addableFamilies(wing, lanes: []).map(\.family.id) == ["week", "home"])
        for offered in GatheringLaneEdits.addableTags(wing, lanes: lanes) {
            #expect(GatheringLaneEdits.appendingTagLane(lanes, tagID: offered.id) != nil, "every offer acts")
        }
    }

    /// Ladder round 1, O-F5: Rename Lane… opens with HER name only — empty
    /// for an unnamed one-tag lane, its display name the placeholder — so an
    /// unedited Rename writes nothing and the lane keeps reading as its tag
    /// (L-1). Before, the field held the display name and the unedited
    /// confirm pinned it as a name. RED by behavioural revert (`renameField`'s
    /// text `lane.lane.name ?? lane.name`).
    @Test func renameLaneOpensWithHerNameAndAnUneditedRenameWritesNothing() {
        let set = [mon, tue, wed]
        let unnamed = Queries.LaneHeading(index: 0, name: "monday", lane: mon)
        let field = GatheringLaneEdits.renameField(unnamed)
        #expect(field.text == "" && field.placeholder == "monday")
        #expect(GatheringLaneEdits.renamed(set, at: 0, to: field.text) == nil, "an unedited Rename writes nothing")
        let named = Queries.LaneHeading(index: 2, name: "midweek", lane: wed)
        let namedField = GatheringLaneEdits.renameField(named)
        #expect(namedField.text == "midweek" && namedField.placeholder == "midweek")
        #expect(GatheringLaneEdits.renamed(set, at: 2, to: namedField.text) == nil)
        #expect(GatheringLaneEdits.renamed(set, at: 0, to: "start")?.first?.name == "start", "her typing still names it")
    }

    @Test func newGatheringsQuickPathOffersOneLanePerPickedTag() {
        #expect(GatheringLaneEdits.quickPathTagIDs(.or([.tag("mon"), .tag("tue"), .tag("wed")]))
                == ["mon", "tue", "wed"], "in the order picked")
        #expect(GatheringLaneEdits.quickPathTagIDs(.tag("mon")) == nil, "one tag gathers no lanes")
        #expect(GatheringLaneEdits.quickPathTagIDs(.or([.tag("mon"), .star])) == nil)
        #expect(GatheringLaneEdits.quickPathTagIDs(.and([.tag("mon"), .tag("tue")])) == ["mon", "tue"],
                "all of them offers it too — its on switches the rule to any of them (R-1151-14)")
        #expect(GatheringLaneEdits.quickPathTagIDs(nil) == nil)
        // The name ask (PROVISIONAL): any rule but a single tag. B4-S1: the
        // results are BOUND before the expectation — inside `#expect`, a
        // NEGATED call whose argument is an implicit member into an Optional
        // parameter (`!asksForName(.tag("mon"))`) records `()` and never
        // evaluates the call (reproduced headlessly; the function itself
        // answers false), so the hosted red was this line's shape, not the ask.
        let oneTag = GatheringLaneEdits.asksForName(RuleTerm.tag("mon"))
        let longer = GatheringLaneEdits.asksForName(wed.rule)
        let none = GatheringLaneEdits.asksForName(nil)
        #expect(oneTag == false, "a one-tag lane reads as its tag — no ask")
        #expect(longer == true, "a longer rule asks for a name")
        #expect(none == false)
    }

    /// The rule editor's lane mode: Edit Rule… drafts the LANE's rule and
    /// its Save writes the set (the name kept); "a rule…" appends a new lane
    /// named by her answer to the ask; the gathering's own rule is untouched.
    @Test func theRuleEditorEditsALanesRuleAndAddsANewLane() async throws {
        try await withEditWorld { session, db in
            let ops = session.operations
            let week = try ops.createTag(name: "week").id
            let monday = try ops.createTag(name: "monday").id
            let done = try ops.createTag(name: "done").id
            let g = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
            try ops.setGatheringLanes(g.id, lanes: [.init(name: "start", rule: .tag(monday))])
            let lanes = { () async throws -> [GatheringLanes.Lane] in
                try await db.read { GatheringLanes.decode(try Queries.reading($0, id: g.id)?.lanes) }
            }

            let edit = RuleEditorModel(session: session, readingID: g.id, lane: .edit(0))
            await edit.load()
            #expect(edit.draft == .tag(monday), "the lane's rule, never the gathering's")
            #expect(!edit.gatheringNeedsRule && !edit.canSave)
            edit.add(.not(.tag(done)), into: nil)
            #expect(edit.canSave)
            #expect(await edit.save())
            let edited = try await lanes()
            #expect(edited.count == 1 && edited.first?.name == "start")
            #expect(edited.first?.rule == edit.draft)
            #expect(try await db.read { try Queries.reading($0, id: g.id)?.querySpec }
                    == (try RuleGrammar.encode(.tag(week))), "the gathering's rule untouched")

            let add = RuleEditorModel(session: session, readingID: g.id, lane: .add)
            await add.load()
            #expect(add.draft == nil && !add.canSave, "a lane IS its rule")
            add.add(.and([.tag(monday), .tag(done)]), into: nil)
            #expect(GatheringLaneEdits.asksForName(add.draft))
            #expect(add.laneNamePrompt == "monday", "the field offers its first tag's name")
            add.laneName = "  wrap-up "
            #expect(await add.save())
            let added = try await lanes()
            #expect(added.count == 2 && added.last?.name == "wrap-up")
            #expect(session.status.spoken?.text == RuleEditorCopy.addedLane("wrap-up"))
        }
    }

    /// Ladder round 1, Fa-F7: a lane's Save writes only while the lane at its
    /// index is still the one the editor opened on. Tuesday's editor is open;
    /// the lanes are reordered meanwhile (a sync apply, another window): her
    /// Save refuses with the words and writes nothing — before, it wrote her
    /// draft onto monday, now at that index, under monday's name. RED on the
    /// pre-fix tree (the Save lands, monday's rule overwritten).
    @Test func aLanesSaveRefusesALaneThatChangedSinceItOpened() async throws {
        try await withEditWorld { session, db in
            let ops = session.operations
            let week = try ops.createTag(name: "week").id
            let monday = try ops.createTag(name: "monday").id
            let tuesday = try ops.createTag(name: "tuesday").id
            let done = try ops.createTag(name: "done").id
            let g = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
            try ops.setGatheringLanes(g.id, lanes: [.init(rule: .tag(monday)), .init(rule: .tag(tuesday))])
            let edit = RuleEditorModel(session: session, readingID: g.id, lane: .edit(1))
            await edit.load()
            #expect(edit.draft == .tag(tuesday))
            edit.add(.not(.tag(done)), into: nil)
            #expect(edit.canSave)

            let reordered: [GatheringLanes.Lane] = [.init(rule: .tag(tuesday)), .init(rule: .tag(monday))]
            try ops.setGatheringLanes(g.id, lanes: reordered)
            #expect(await edit.save() == false, "the lane at index 1 is monday now")
            #expect(try await db.read { GatheringLanes.decode(try Queries.reading($0, id: g.id)?.lanes) } == reordered,
                    "nothing written — monday keeps its rule")
            #expect(session.status.spoken?.text == RuleEditorCopy.laneChanged)
        }
    }

    /// Removing a lane NEVER untags (the standing law for rules).
    @Test func removingALaneNeverUntags() async throws {
        try await withEditWorld { session, db in
            let ops = session.operations
            let week = try ops.createTag(name: "week").id
            let monday = try ops.createTag(name: "monday").id
            let g = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
            try ops.setGatheringLanes(g.id, lanes: [.init(rule: .tag(monday))])
            let note = try ops.createPost(title: "a note")
            try ops.applyTag(week, toPost: note.id)
            try ops.applyTag(monday, toPost: note.id)
            let structure = BookStructureModel(session: session, readingID: g.id)
            let observe = Task { await structure.start() }
            defer { observe.cancel() }
            for _ in 0..<300 where structure.lanes.isEmpty { try? await Task.sleep(for: .milliseconds(10)) }

            await structure.removeLane(0)
            #expect(try await db.read { try Queries.reading($0, id: g.id)?.lanes } == nil, "no lanes is NULL")
            let worn = try await db.read { db in
                try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM post_tag WHERE post_id = ? AND deleted_at IS NULL",
                                 arguments: [note.id])
            }
            #expect(worn == 2, "the note keeps both tags")
            #expect(session.status.spoken?.text == BookLanesCopy.removedLane("monday"))
        }
    }

    /// P-1: the seven doors declared once each, with the doors their
    /// renderers draw, and each renderer's line names them.
    @Test func theLaneDoorsAreDeclaredOnce() {
        let menu: [CapabilityID] = [.renameLane, .editLaneRule, .moveLaneUp, .moveLaneDown, .removeLane]
        let sheet: [CapabilityID] = [.editLaneRule, .removeLane, .addLane, .addLanesForTagFamily]
        for act in Set(menu + sheet + [.newNoteInLane]) {
            #expect(CapabilityRegistry.all.filter { $0.id == act }.count == 1, "\(act) declared once")
        }
        for act in menu {
            #expect(CapabilityRegistry.capability(act).doors.contains(.contextMenu), "\(act)")
            #expect(BookView.contextMenuCapabilities.contains(act), "\(act) on the book view's menus")
        }
        for act in sheet {
            #expect(CapabilityRegistry.capability(act).doors.contains(.surface), "\(act)")
            #expect(BookSettingsSheet.surfaceCapabilities.contains(act), "\(act) in the Lanes section")
        }
        #expect(BookView.surfaceCapabilities.contains(.newNoteInLane))
    }

    /// Ladder round 2, R2-F3: the round-1 fixes' WIRING, read from the sources
    /// (`TutorialCurrencyTests`' `AppSource` idiom; code lines only). O-F2,
    /// O-F4 and O-F5 each pinned a NEW pure helper, but each defect lived at a
    /// view call site, and a call site put back to its old text leaves every
    /// helper pin green. RED if a general "+" door's face stops reading
    /// `generalMintFace` (the old `structure.gatheringMint`), if face and press
    /// stop sharing `generalMintLane(generalMintDoor)`, if a Lanes menu offers
    /// `model.wingTags` whole again, or if Rename Lane… pre-fills the display
    /// name — and red on the tree before round 1 by construction.
    @Test func theRoundOneLaneFixesAreWiredAtTheirDoors() throws {
        let book = try LaneFacesSource.code("Variorum/Features/BookView/BookView.swift")
        // O-F2 — the two general "+" doors (the navigator foot, the page foot).
        let doors = book.components(separatedBy: "GatheringNoteDoor(").dropFirst()
        #expect(doors.count == 2, "the two general doors")
        for door in doors {
            let arguments = door.prefix(while: { $0 != ")" })
            #expect(arguments.contains("face: generalMintFace"), "a general door's face: \(arguments)")
            #expect(door.contains("mint(.gathering, door: generalMintDoor)"), "a general door's press")
        }
        #expect(!book.contains("face: structure.gatheringMint"), "the lane-less face, retired from the doors")
        #expect(book.contains(
            "BookLanes.generalMintFace(\n            lane: generalMintLane(generalMintDoor), laneMints: structure.laneMints,"),
            "the face reads the lane the press mints into")
        #expect(book.contains("let gatheringLane = lane ?? generalMintLane(door)"),
                "…the press's own resolution")
        // O-F5 — Rename Lane… pre-fills her name only.
        #expect(book.contains("(renameLaneName, renameLanePlaceholder) = GatheringLaneEdits.renameField(lane)"))
        #expect(!book.contains("renameLaneName = lane.lane.name ?? lane.name"), "the display-name pre-fill, retired")
        // O-F4 — "+ add lane" and the family menu offer only what they can add,
        // a lane naming a copy a sync fold retired counting as its survivor's
        // (VX-1335 — the fold map `model.tagRoots`, offer and press alike).
        let sheet = try LaneFacesSource.code("Variorum/Features/BookView/BookSettingsSheet.swift")
        #expect(sheet.contains(
            "ForEach(GatheringLaneEdits.addableTags(model.wingTags, lanes: lanes, survivors: model.tagRoots),"))
        #expect(sheet.contains(
            "let families = GatheringLaneEdits.addableFamilies(model.wingTags, lanes: lanes, survivors: model.tagRoots)"))
        #expect(sheet.contains("lanes, tagID: tag.id, survivors: model.tagRoots)"), "the tag lane's press, through the map")
        #expect(sheet.contains("lanes, childTagIDs: children, survivors: model.tagRoots)"),
                "the family's press, through the map")
        #expect(!sheet.contains("GatheringLaneEdits.addableTags(model.wingTags, lanes: lanes)"), "the offer without the map")
        #expect(!sheet.contains("GatheringLaneEdits.addableFamilies(model.wingTags, lanes: lanes)"),
                "the family offer without the map")
        #expect(!sheet.contains("ForEach(model.wingTags"), "every wing tag offered whole, retired")
    }
}

/// The app's own sources, code lines only (`TutorialCurrencyTests`' `AppSource`
/// idiom, with `BookCollectingDoorsTests`' comment filter) — R2-F3's wiring scan.
private enum LaneFacesSource {
    static func code(_ relative: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumTests
            .deletingLastPathComponent()  // App/Variorum
        let source = try String(contentsOf: root.appending(path: relative), encoding: .utf8)
        return source.split(separator: "\n", omittingEmptySubsequences: false)
            .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
            .joined(separator: "\n")
    }
}

// MARK: - The three-position switch in a laned gathering (R-1036-39)

@MainActor
@Suite("Lanes — the tags switch leaves off the lane's placing tags (VX-1037, R-1036-39)")
struct LaneTagsSwitchTests {
    private func tag(_ id: String) -> VariorumCore.Tag {
        VariorumCore.Tag(id: id, name: id, path: id, createdAt: .distantPast, updatedAt: .distantPast)
    }

    /// "Other tags" leaves off the tags that place a note — the gathering's own
    /// AND its lane's; "all tags" shows them; an unfiled note has no lane's.
    @Test func otherTagsLeavesOffTheGatheringsAndTheLanesPlacingTags() throws {
        let suite = "lane-tags-switch-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = BookCardTagsModel(readingID: "g", defaults: defaults)
        model.setPosition(.otherTags)
        model.rule = .tag("week")
        model.laneRules = [.tag("monday"), .tag("tuesday")]
        model.noteLanes = ["filed": 0]
        let worn = [tag("week"), tag("monday"), tag("errand")]
        model.adopt(.init(
            worn: ["filed": worn, "unfiled": [tag("week"), tag("errand")]],
            vocabulary: [],
            ruleTags: ["week": tag("week"), "monday": tag("monday"), "tuesday": tag("tuesday")]))

        #expect(model.pills(for: "filed")?.map(\.id) == ["errand"], "the gathering's #week and the lane's #monday off")
        #expect(model.pills(for: "unfiled")?.map(\.id) == ["errand"], "no lane — the gathering's rule alone")
        model.setPosition(.allTags)
        #expect(model.pills(for: "filed")?.map(\.id) == ["week", "monday", "errand"])
        // Without lanes, the shipped rule-only walk, byte for byte.
        model.setPosition(.otherTags)
        model.laneRules = []
        #expect(model.pills(for: "filed")?.map(\.id) == ["monday", "errand"])
    }
}
