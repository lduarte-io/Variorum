//
//  TagDeleteSoakTests.swift
//  VariorumCoreTests
//
//  VX-1326 (notes/plans/vx-1323/design.md D-3 · D-4 · D-5; P-7): a headless
//  soak of her delete and its undo. Each seed builds a random Home wing and a
//  second wing — tags with sub-tags, retired copies (the fold's pointer
//  written in the fixture; no `Sync/` code runs), tags deleted earlier, notes
//  and blocks wearing tags, books and gatherings with random rules over the
//  tags and the star, lanes, tagging lists, group-bys, a bound book's kept
//  lanes value, archived readings, readings in the Trash and readings whose
//  wing pointer dangles — then reads the plan for a random tag, deletes with
//  it, and checks:
//
//   (a) no stored rule changed and no kept lane changed;
//   (b) everything removed names a tag of the subtree and can never match by
//       an independent truth table; everything kept that names one can still
//       match; the stopping books named are exactly the books that cannot;
//   (c) nothing in another wing and nothing in the Trash changed;
//   (d) after the undo, every row of `tag`, `post_tag`, `block_tag` and
//       `reading` equals its pre-delete snapshot but for `updated_at`;
//   (e) after the redo, the rows equal the post-delete rows but for stamps,
//       and a second undo returns (d) again;
//   (f) with one lanes value edited between the delete and the undo, that
//       value stands and the rest returns.
//
//  A reading whose wing pointer dangles is compared by its EFFECTIVE wing:
//  Put back re-homes such a reading to Home (`restoreReadingRows`), and the
//  undo brings a gathering back through Put back's own body.
//
//  The seeds: 1–24 by default; `TAG_DELETE_SOAK_SEEDS=1-200` (or a list,
//  `3,17,40-60`) runs exactly those. Every failure names its seed.
//

import Foundation
import GRDB
import Testing

@testable import VariorumCore

// MARK: - The run

private enum TagDeleteSoakRun {
    static let defaultSeeds: [UInt64] = Array(1...24)

    static var seeds: [UInt64] {
        guard let spec = ProcessInfo.processInfo.environment["TAG_DELETE_SOAK_SEEDS"], !spec.isEmpty else {
            return defaultSeeds
        }
        var seeds: [UInt64] = []
        for part in spec.split(separator: ",") {
            let bounds = part.split(separator: "-").compactMap { UInt64($0.trimmingCharacters(in: .whitespaces)) }
            if bounds.count == 2, bounds[0] <= bounds[1] {
                seeds += Array(bounds[0]...bounds[1])
            } else if let one = bounds.first {
                seeds.append(one)
            }
        }
        return seeds
    }
}

/// How many times the dice reached each road, over the run.
private struct SoakCoverage {
    var deletes = 0
    var gatheringsTrashed = 0
    var archivedGatheringsTrashed = 0
    var lanesRemoved = 0
    var listEntriesRemoved = 0
    var groupBysCleared = 0
    var stoppingBooks = 0
    var keptNamingRules = 0
    var keptNamingLanes = 0
    var throughACopy = 0
    var danglingWingTrashed = 0
    var otherWingDeletes = 0
    var editedLanesStood = 0

    var summary: String {
        """
        tag-delete soak: \(deletes) deletes; gatherings to the Trash \(gatheringsTrashed) \
        (archived \(archivedGatheringsTrashed), dangling wing \(danglingWingTrashed)); lanes removed \(lanesRemoved); \
        list entries removed \(listEntriesRemoved); group-bys cleared \(groupBysCleared); stopping books \
        \(stoppingBooks); kept rules naming the subtree \(keptNamingRules); kept lanes naming it \
        \(keptNamingLanes); removals through a retired copy \(throughACopy); deletes in the second wing \
        \(otherWingDeletes); edited lanes that stood \(editedLanesStood)
        """
    }
}

// MARK: - The independent truth table

/// SQL's three-valued truth.
private enum SoakTruth { case yes, no, unknown }

private enum SoakAtom: Hashable {
    case tag(String), star, legacy(String)
}

private func soakAtoms(_ term: RuleTerm) -> [SoakAtom] {
    var found: [SoakAtom] = []
    func walk(_ term: RuleTerm) {
        switch term {
        case .and(let terms), .or(let terms): terms.forEach(walk)
        case .not(let inner): walk(inner)
        case .tag(let id): if !found.contains(.tag(id)) { found.append(.tag(id)) }
        case .star: if !found.contains(.star) { found.append(.star) }
        case .legacyProfile(let value), .legacyEntryDateFrom(let value), .legacyEntryDateTo(let value):
            if !found.contains(.legacy(value)) { found.append(.legacy(value)) }
        }
    }
    walk(term)
    return found
}

private func soakValue(_ term: RuleTerm, _ assignment: [SoakAtom: SoakTruth]) -> SoakTruth {
    switch term {
    case .and(let terms):
        let values = terms.map { soakValue($0, assignment) }
        if values.contains(.no) { return .no }
        return values.contains(.unknown) ? .unknown : .yes
    case .or(let terms):
        let values = terms.map { soakValue($0, assignment) }
        if values.contains(.yes) { return .yes }
        return values.contains(.unknown) ? .unknown : .no
    case .not(let inner):
        switch soakValue(inner, assignment) {
        case .yes: return .no
        case .no: return .yes
        case .unknown: return .unknown
        }
    case .tag(let id): return assignment[.tag(id)]!
    case .star: return assignment[.star]!
    case .legacyProfile(let value), .legacyEntryDateFrom(let value), .legacyEntryDateTo(let value):
        return assignment[.legacy(value)]!
    }
}

/// Can some note match? A dead tag matches no note; a live tag and the star
/// are yes or no; a legacy term yes, no or unknown. Every combination.
private func soakSomeNoteMatches(_ term: RuleTerm, isDead: (String) -> Bool) -> Bool {
    let atoms = soakAtoms(term)
    func search(_ index: Int, _ assignment: [SoakAtom: SoakTruth]) -> Bool {
        guard index < atoms.count else { return soakValue(term, assignment) == .yes }
        let atom = atoms[index]
        let choices: [SoakTruth]
        switch atom {
        case .tag(let id): choices = isDead(id) ? [.no] : [.yes, .no]
        case .star: choices = [.yes, .no]
        case .legacy: choices = [.yes, .no, .unknown]
        }
        return choices.contains { truth in
            var next = assignment
            next[atom] = truth
            return search(index + 1, next)
        }
    }
    return search(0, [:])
}

// MARK: - The rows

private typealias SoakRows = [String: [String: [String: DatabaseValue]]]

private let soakGoneWing = "a-gone-wing"

/// Every row of the four tables, every column but those named; a reading's
/// `wing_id` read as its effective wing (a dangling pointer is Home's).
private func soakRows(_ db: AppDatabase, excluding: Set<String>) throws -> SoakRows {
    try db.read { db in
        let liveWings = Set(try String.fetchAll(db, sql: "SELECT id FROM wing WHERE deleted_at IS NULL"))
        var out: SoakRows = [:]
        for table in ["tag", "post_tag", "block_tag", "reading"] {
            var byID: [String: [String: DatabaseValue]] = [:]
            for row in try Row.fetchAll(db, sql: "SELECT * FROM \(table)") {
                var columns: [String: DatabaseValue] = [:]
                for (column, value) in row where !excluding.contains(column) {
                    if table == "reading", column == "wing_id", let wing = String.fromDatabaseValue(value) {
                        columns[column] = Queries.effectiveWingID(wing, liveWingIDs: liveWings).databaseValue
                    } else {
                        columns[column] = value
                    }
                }
                byID[row["id"]] = columns
            }
            out[table] = byID
        }
        return out
    }
}

/// Which rows are dead, by table and id.
private func soakDeadness(_ rows: SoakRows) -> [String: [String: Bool]] {
    rows.mapValues { $0.mapValues { ($0["deleted_at"] ?? .null) != .null } }
}

/// The resolver, written again here: follow `folded_into` from a dead row
/// to the first live row (its root) or a dead row without a pointer.
private func soakResolve(_ id: String, tags: [String: [String: DatabaseValue]]) -> (root: String, live: Bool)? {
    var current = id
    var seen: Set<String> = []
    while let row = tags[current], seen.insert(current).inserted {
        if (row["deleted_at"] ?? .null) == .null { return (current, true) }
        guard let next = String.fromDatabaseValue(row["folded_into"] ?? .null) else { return (current, false) }
        current = next
    }
    return nil
}

// MARK: - One seed

private struct TagDeleteSoak {
    let seed: UInt64
    let db: AppDatabase
    var dice: SeededGenerator

    init(seed: UInt64, db: AppDatabase) {
        self.seed = seed
        self.db = db
        dice = SeededGenerator(seed: seed &* 7919 &+ 1323)
    }

    mutating func roll(_ upper: Int) -> Int { Int.random(in: 0..<upper, using: &dice) }
    mutating func chance(_ percent: Int) -> Bool { roll(100) < percent }
    mutating func pick<T>(_ items: [T]) -> T { items[roll(items.count)] }

    mutating func rule(_ pool: [String], depth: Int, legacy: Bool) -> RuleTerm {
        let choice = depth == 0 ? 0 : roll(6)
        switch choice {
        case 1: return .not(rule(pool, depth: depth - 1, legacy: legacy))
        case 2, 3:
            let count = 1 + roll(3)
            var terms: [RuleTerm] = []
            for _ in 0..<count { terms.append(rule(pool, depth: depth - 1, legacy: legacy)) }
            return choice == 2 ? .and(terms) : .or(terms)
        default:
            let leaf = roll(20)
            if leaf == 0 { return .star }
            if leaf == 1, legacy { return .legacyProfile("journal") }
            if leaf == 2 { return .tag("") }
            return .tag(pick(pool))
        }
    }

    mutating func play(_ coverage: inout SoakCoverage) throws {
        let s = seed
        let ops = Operations()
        let far = try ops.createWing(name: "Far")
        let wings = ["", far.id]
        var live: [String: [VariorumCore.Tag]] = ["": [], far.id: []]
        var pool: [String: [String]] = ["": [], far.id: []]
        let names = ["walk", "garden", "hike", "rain", "tea", "moss", "fern", "kiln"].shuffled(using: &dice)

        // Tags: roots, children, grandchildren.
        var nameIndex = 0
        for wing in wings {
            for _ in 0..<(wing.isEmpty ? 2 + roll(3) : 1 + roll(2)) {
                let root = try ops.createTag(name: names[nameIndex % names.count], wingID: wing)
                nameIndex += 1
                live[wing]!.append(root)
                for child in ["fast", "slow"].prefix(roll(3)) {
                    let made = try ops.createTag(parent: root.id, name: child)
                    live[wing]!.append(made)
                    if chance(30) { live[wing]!.append(try ops.createTag(parent: made.id, name: "deep")) }
                }
            }
            pool[wing] = live[wing]!.map(\.id)
            // A tag deleted before this delete, still named by what holds it.
            if chance(60) {
                let gone = try ops.createTag(name: "gone", wingID: wing)
                try ops.deleteTag(gone.id, removing: .empty)
                pool[wing]!.append(gone.id)
            }
            // Retired copies a sync fold left, the pointer written here.
            for k in 0..<roll(3) {
                let survivor = pick(live[wing]!)
                let copy = "copy-\(s)-\(wing.isEmpty ? "home" : "far")-\(k)"
                try db.write {
                    try $0.execute(sql: """
                        INSERT INTO tag (id, name, path, wing_id, parent_id, created_at, updated_at, deleted_at, folded_into)
                        VALUES (?, ?, ?, ?, ?, '2026-06-01T00:00:00.000Z', '2026-06-01T00:00:00.000Z',
                                '2026-06-02T00:00:00.000Z', ?)
                        """, arguments: [copy, survivor.name, survivor.path, wing, survivor.parentId, survivor.id])
                }
                pool[wing]!.append(copy)
            }
        }

        // Notes and blocks wearing Home's and the second wing's tags.
        for wing in wings {
            for n in 0..<(wing.isEmpty ? 3 : 1) {
                let note = try ops.createPost(title: "n\(n)", wingId: wing)
                for tag in live[wing]!.shuffled(using: &dice).prefix(roll(3)) {
                    _ = try ops.applyTag(tag.id, toPost: note.id)
                }
                let block = try ops.seedBlock(in: note.id, text: "b\(n)").block.id
                if chance(60) { _ = try ops.applyTag(pick(live[wing]!).id, toBlock: block) }
            }
        }

        // Readings.
        for wing in wings {
            for r in 0..<(wing.isEmpty ? 5 + roll(5) : 2 + roll(2)) {
                let gathering = chance(60)
                let reading = try ops.createReading(
                    name: "r\(r)", kind: gathering ? .gathering : .book, querySpec: RuleGrammar.encode(.star),
                    wingId: wing)
                // Mostly the wing's own ids; now and then the other wing's.
                let ids = chance(10) ? pool[wings.first { $0 != wing }!]! : pool[wing]!
                let spec: String? = gathering || chance(70)
                    ? try RuleGrammar.encode(rule(ids, depth: 2 + roll(2), legacy: chance(15))) : nil
                var lanes: String?
                if gathering || chance(15) {
                    var made: [GatheringLanes.Lane] = []
                    for j in 0..<roll(4) {
                        made.append(.init(name: chance(50) ? "lane\(j)" : nil, rule: rule(ids, depth: roll(3), legacy: false)))
                    }
                    lanes = try GatheringLanes.encode(made)
                }
                let list: String? = chance(50)
                    ? Reading.encodeOutflow((0..<(1 + roll(3))).map { _ in pick(ids) }) : nil
                let groupBy: String? = chance(25) ? pick(ids) : nil
                try db.write {
                    try $0.execute(
                        sql: """
                            UPDATE reading SET query_spec = ?, lanes = ?, auto_tag_ids = ?, grouping_tag_id = ?
                             WHERE id = ?
                            """,
                        arguments: [spec, lanes, list, groupBy, reading.id])
                }
                if wing.isEmpty, chance(10) {
                    try db.write {
                        try $0.execute(sql: "UPDATE reading SET wing_id = ? WHERE id = ?",
                                       arguments: [soakGoneWing, reading.id])
                    }
                }
                if chance(15) { try ops.archiveReading(reading.id) }
                if chance(15) { _ = try ops.deleteReading(reading.id) }
            }
        }

        // The delete.
        let wing = chance(80) ? "" : far.id
        if !wing.isEmpty { coverage.otherWingDeletes += 1 }
        let target = pick(live[wing]!)
        let stack = UndoStack()
        let undoable = Operations(undoStack: stack)
        let now = Date(timeIntervalSince1970: 1_782_864_000 + 86_400)
        let pre = try soakRows(db, excluding: [])
        let dangling = Set(try db.read {
            try String.fetchAll($0, sql: "SELECT id FROM reading WHERE wing_id = ?", arguments: [soakGoneWing])
        })
        let plan = try db.read { try Queries.tagDeletionPlan($0, tagID: target.id, now: now) }
        let done = try undoable.deleteTag(target.id, removing: plan)
        let post = try soakRows(db, excluding: [])
        coverage.deletes += 1

        let subtree = Set(pre["tag"]!.keys.filter {
            (pre["tag"]![$0]!["deleted_at"] ?? .null) == .null && (post["tag"]![$0]!["deleted_at"] ?? .null) != .null
        })
        #expect(subtree == Set(done.tagIDs), "seed \(s): the act answers the subtree it tombstoned")
        #expect(done.removed == plan, "seed \(s): every planned entry still held inside the act")
        let stamp = String.fromDatabaseValue(post["tag"]![target.id]!["deleted_at"]!)!

        func namesSubtree(_ id: String) -> Bool {
            guard !id.isEmpty, let resolved = soakResolve(id, tags: pre["tag"]!) else { return false }
            return resolved.live && subtree.contains(resolved.root)
        }
        func deadAfter(_ id: String) -> Bool {
            guard !id.isEmpty, let resolved = soakResolve(id, tags: post["tag"]!) else { return true }
            return !resolved.live
        }
        func viaCopy(_ ids: Set<String>) -> Bool {
            ids.contains { namesSubtree($0) && (pre["tag"]![$0]!["folded_into"] ?? .null) != .null }
        }
        let liveWings = Set(try db.read { try String.fetchAll($0, sql: "SELECT id FROM wing WHERE deleted_at IS NULL") })
        let gone = Set(done.removed.gatheringsToTrash.map(\.id))
        let removedLanes = Dictionary(grouping: done.removed.lanes, by: \.gathering.id)

        for (id, before) in pre["reading"]! {
            let after = post["reading"]![id]!
            let wingOf = Queries.effectiveWingID(String.fromDatabaseValue(before["wing_id"]!)!, liveWingIDs: liveWings)
            let wasDead = (before["deleted_at"] ?? .null) != .null
            let kind = String.fromDatabaseValue(before["kind"]!)!
            let spec = String.fromDatabaseValue(before["query_spec"] ?? .null)
            let rule = RuleGrammar.decode(spec)

            // (a) No stored rule changed.
            #expect(after["query_spec"] == before["query_spec"], "seed \(s): \(id)'s rule was written")

            // (c) Another wing, and the Trash: not a byte.
            if wingOf != Queries.effectiveWingID(wing, liveWingIDs: liveWings) || wasDead {
                #expect(after == before, "seed \(s): \(id) is another wing's or in the Trash, and changed")
                continue
            }

            // A gathering that went: only its tombstone, on the delete's stamp.
            if gone.contains(id) {
                #expect(kind == "gathering", "seed \(s): \(id) went but is a \(kind)")
                #expect(String.fromDatabaseValue(after["deleted_at"] ?? .null) == stamp, "seed \(s): \(id)'s stamp")
                var trimmedBefore = before, trimmedAfter = after
                for column in ["deleted_at", "updated_at"] { trimmedBefore[column] = nil; trimmedAfter[column] = nil }
                #expect(trimmedAfter == trimmedBefore, "seed \(s): \(id) went, and more than its tombstone moved")
                if let rule {
                    let named = RuleGrammar.tagIDs(of: rule)
                    #expect(named.contains(where: namesSubtree), "seed \(s): \(id) went though its rule names no tag of the subtree")
                    #expect(!soakSomeNoteMatches(rule, isDead: deadAfter), "seed \(s): \(id) went though a note could match")
                    if viaCopy(named) { coverage.throughACopy += 1 }
                } else {
                    Issue.record("seed \(s): \(id) went with no readable rule")
                }
                coverage.gatheringsTrashed += 1
                if (before["archived_at"] ?? .null) != .null { coverage.archivedGatheringsTrashed += 1 }
                if dangling.contains(id) { coverage.danglingWingTrashed += 1 }
                continue
            }
            #expect((after["deleted_at"] ?? .null) == .null, "seed \(s): \(id) died though not planned to")

            // A kept gathering's rule that names the subtree can still match.
            if kind == "gathering", let rule, RuleGrammar.tagIDs(of: rule).contains(where: namesSubtree) {
                #expect(soakSomeNoteMatches(rule, isDead: deadAfter), "seed \(s): \(id) kept a rule that cannot match")
                coverage.keptNamingRules += 1
            }

            // Lanes: a gathering's lose exactly the planned lanes, each dead
            // by the truth table; every kept lane naming the subtree can
            // still match; a book's kept value is never touched.
            let lanesBefore = GatheringLanes.decode(String.fromDatabaseValue(before["lanes"] ?? .null))
            let lanesAfter = GatheringLanes.decode(String.fromDatabaseValue(after["lanes"] ?? .null))
            let removedHere = Set((removedLanes[id] ?? []).map(\.index))
            if kind == "book" {
                #expect(after["lanes"] == before["lanes"], "seed \(s): \(id)'s kept lanes value was written")
            } else {
                let expected = lanesBefore.enumerated().filter { !removedHere.contains($0.offset) }.map(\.element)
                #expect(lanesAfter == expected, "seed \(s): \(id)'s kept lanes changed")
                if removedHere.isEmpty {
                    #expect(after["lanes"] == before["lanes"], "seed \(s): \(id)'s lanes value moved by a byte")
                }
                for (index, lane) in lanesBefore.enumerated() {
                    let named = RuleGrammar.tagIDs(of: lane.rule)
                    guard named.contains(where: namesSubtree) else {
                        #expect(!removedHere.contains(index), "seed \(s): \(id) lost lane \(index), which names no tag of the subtree")
                        continue
                    }
                    let canMatch = soakSomeNoteMatches(lane.rule, isDead: deadAfter)
                    #expect(removedHere.contains(index) == !canMatch,
                            "seed \(s): \(id) lane \(index) removed \(removedHere.contains(index)), can match \(canMatch)")
                    if removedHere.contains(index) {
                        coverage.lanesRemoved += 1
                        if viaCopy(named) { coverage.throughACopy += 1 }
                    } else {
                        coverage.keptNamingLanes += 1
                    }
                }
            }

            // The tagging list: every entry naming the subtree left, every
            // other id kept exactly, in order.
            let listBefore = Reading.decodeOutflow(String.fromDatabaseValue(before["auto_tag_ids"] ?? .null))
            let listAfter = Reading.decodeOutflow(String.fromDatabaseValue(after["auto_tag_ids"] ?? .null))
            #expect(listAfter == listBefore.filter { !namesSubtree($0) }, "seed \(s): \(id)'s tagging list")
            coverage.listEntriesRemoved += listBefore.count - listAfter.count

            // The group-by: cleared exactly when it names the subtree.
            let groupBy = String.fromDatabaseValue(before["grouping_tag_id"] ?? .null)
            if let groupBy, namesSubtree(groupBy) {
                #expect((after["grouping_tag_id"] ?? .null) == .null, "seed \(s): \(id)'s group-by stands")
                coverage.groupBysCleared += 1
            } else {
                #expect(after["grouping_tag_id"] == before["grouping_tag_id"], "seed \(s): \(id)'s group-by moved")
            }
        }

        // (b) The stopping books named are exactly the live books whose rule
        // names the subtree and can never match.
        let stopping = Set(pre["reading"]!.compactMap { id, row -> String? in
            guard String.fromDatabaseValue(row["kind"]!) == "book", (row["deleted_at"] ?? .null) == .null,
                  Queries.effectiveWingID(String.fromDatabaseValue(row["wing_id"]!)!, liveWingIDs: liveWings)
                    == Queries.effectiveWingID(wing, liveWingIDs: liveWings),
                  let rule = RuleGrammar.decode(String.fromDatabaseValue(row["query_spec"] ?? .null)),
                  RuleGrammar.tagIDs(of: rule).contains(where: namesSubtree),
                  !soakSomeNoteMatches(rule, isDead: deadAfter)
            else { return nil }
            return id
        })
        #expect(Set(done.removed.stoppingBooks.map(\.id)) == stopping, "seed \(s): the stopping books")
        coverage.stoppingBooks += stopping.count

        // (c) Another wing's tags: not a byte.
        for (id, before) in pre["tag"]! where !subtree.contains(id) {
            #expect(post["tag"]![id]! == before, "seed \(s): tag \(id) changed though outside the subtree")
        }

        // (d) One undo: every row as it was but for `updated_at`.
        let preRows = pre.mapValues { $0.mapValues { row in row.filter { $0.key != "updated_at" } } }
        let undone = try stack.undoReporting(with: undoable)
        #expect(undone?.changed == true, "seed \(s): the undo changed nothing")
        let afterUndo = try soakRows(db, excluding: ["updated_at"])
        #expect(afterUndo == preRows, "seed \(s): (d) the undo left a row as it was not")
        if afterUndo != preRows { Self.printDifference(preRows, afterUndo, seed: s, label: "(d)") }

        // (e) The redo: the post-delete rows but for stamps; the same rows
        // dead; then the next undo returns (d) again.
        let postStampless = try Self.stampless(post)
        _ = try stack.redoReporting(with: undoable)
        let afterRedo = try soakRows(db, excluding: [])
        #expect(try Self.stampless(afterRedo) == postStampless, "seed \(s): (e) the redo left a row as the delete did not")
        #expect(soakDeadness(afterRedo) == soakDeadness(post), "seed \(s): (e) the redo killed other rows")
        _ = try stack.undoReporting(with: undoable)
        #expect(try soakRows(db, excluding: ["updated_at"]) == preRows, "seed \(s): (e) undo · redo · undo")

        // (f) Redo again, edit one lanes value, undo: her edit stands and
        // everything else returns.
        _ = try stack.redoReporting(with: undoable)
        let edited: String? = done.removed.lanes.first?.gathering.id
            ?? pre["reading"]!.keys.sorted().first { id in
                let row = post["reading"]![id]!
                return String.fromDatabaseValue(row["kind"]!) == "gathering" && (row["deleted_at"] ?? .null) == .null
            }
        var hers: String?
        if let edited {
            let current = try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [edited])
            try undoable.setGatheringLanes(
                edited, lanes: GatheringLanes.decode(current) + [.init(name: "hers", rule: .star)])
            hers = try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [edited])
        }
        _ = try stack.undoReporting(with: undoable)
        let afterEdit = try soakRows(db, excluding: ["updated_at"])
        if let edited {
            #expect(afterEdit["reading"]![edited]!["lanes"] == hers?.databaseValue ?? .null,
                    "seed \(s): (f) her edited lanes did not stand")
            var expected = preRows
            expected["reading"]![edited]!["lanes"] = hers?.databaseValue ?? .null
            #expect(afterEdit == expected, "seed \(s): (f) the rest did not return")
            coverage.editedLanesStood += 1
        } else {
            #expect(afterEdit == preRows, "seed \(s): (f) with no gathering to edit, the undo returns all")
        }
    }

    /// The rows without their stamps (`deleted_at`, `updated_at`).
    static func stampless(_ rows: SoakRows) throws -> SoakRows {
        rows.mapValues { $0.mapValues { row in row.filter { $0.key != "deleted_at" && $0.key != "updated_at" } } }
    }

    /// A failing (d)'s first differing rows, for the seed's reader.
    static func printDifference(_ expected: SoakRows, _ actual: SoakRows, seed: UInt64, label: String) {
        for (table, rows) in expected {
            for (id, row) in rows where actual[table]?[id] != row {
                print("seed \(seed) \(label) \(table) \(id):\n  expected \(row)\n  actual   \(actual[table]?[id] ?? [:])")
            }
        }
    }
}

// MARK: - The suite

@Suite("VX-1326 P-7 — the tag delete's soak")
struct TagDeleteSoakTests {
    @Test func randomWingsDeleteUndoAndRedoKeepEveryInvariant() throws {
        var coverage = SoakCoverage()
        let seeds = TagDeleteSoakRun.seeds
        for seed in seeds {
            try withOperations(seed: seed) { _, db in
                var soak = TagDeleteSoak(seed: seed, db: db)
                try soak.play(&coverage)
            }
        }
        print("seeds \(seeds.first ?? 0)…\(seeds.last ?? 0) (\(seeds.count)) — " + coverage.summary)
        // The dice reach every road over the default seeds.
        #expect(coverage.deletes == seeds.count)
        #expect(coverage.gatheringsTrashed > 0 && coverage.lanesRemoved > 0 && coverage.listEntriesRemoved > 0
                && coverage.groupBysCleared > 0 && coverage.stoppingBooks > 0 && coverage.keptNamingRules > 0
                && coverage.keptNamingLanes > 0 && coverage.throughACopy > 0 && coverage.otherWingDeletes > 0
                && coverage.editedLanesStood > 0,
                "a road the dice never reached: \(coverage.summary)")
    }
}
