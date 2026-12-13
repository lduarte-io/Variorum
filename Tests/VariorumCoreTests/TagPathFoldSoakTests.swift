import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// THE TAG.PATH FOLD SOAK — the run record's design memo specifies it, and
/// the record traces every red it holds (`notes/plans/vx-1151-execution-plan.md`).
///
/// Two or three devices on the fake server play a seeded random script of the
/// acts that move the `tag.path` fold (SyncSpec §7). Each script is a few
/// episodes: every device acts offline for a moment — mints a flat tag at a
/// path from a two-path pool, deletes one, deletes it and makes the path again
/// before any sync, wears a tag on a note or takes it off, sets or clears the
/// colour — then a random weave of sync steps runs: a whole round (pull →
/// push), a round whose push dies at the `post_tag` boundary after the tags
/// landed (`pushSplitAtBoundary`'s split — a half-landed drain), a lone pull,
/// a lone push (the halves of two devices' concurrent rounds interleave). Each
/// device runs its own clock offset, so the copies of one path carry
/// `created_at` stamps in either order against their ids. Then every device
/// rounds until all are quiet, and the invariants are judged.
///
/// THE ORACLE. A ledger records every act that LANDED (a refused or
/// inapplicable act records nothing) and, per device, which of her deletes it
/// has seen: a device learns the deletes in the server's state at a pull that
/// reached the head, and the server learns a device's deletes at a push that
/// left that device's outbox empty — an under-approximation, so the oracle can
/// only ask for less than the truth, never more.
///
/// - **I1** every device byte-identical (`syncedDump`), and quiet within the
///   round budget. Red is divergence: two devices showing her different
///   libraries forever.
/// - **I2** at most one live tag per `(wing_id, path)` on every device.
/// - **I3, no lost tag.** For each path: when some tag her acts minted there
///   was minted on a device that had already seen EVERY delete her acts made
///   at that path, a live tag of the path exists. A mint that raced a delete
///   of the path (neither device had seen the other) is the delete-wins race
///   of one identity and asks nothing. Red is a tag she made after her last
///   delete of the path vanishing — the delete-then-recreate loss.
/// - **I4, no lost wearing.** For each path her acts never deleted a tag of:
///   every note her acts tagged with the path and never untagged wears the
///   live tag of the path. Judged per (note, path): an untag racing a
///   re-application is a removal race and asks nothing. Red is an application
///   nobody removed dying in a fold — the stranded-application loss.
/// - **I5, the colour.** For each path with no delete and no clear, where her
///   acts coloured exactly one copy (each path has one fixed token, so every
///   colour act at it sets the same value): the live tag wears that token.
///   Red is her colour lost with the copy the fold retired. A colour act
///   counts only when the colouring device had its tag's row acknowledged: a
///   colour laid on a row whose upload landed but whose reply was lost (a
///   half-landed push landed it, and the device has not since pulled to the
///   head) is a change the standing metadata rule drops at that device's
///   next sync with no fold in it (VX-1334), so I5 does not ask for it — a
///   path whose only colour acts are of that kind is a path with no colour
///   act. The coverage line counts the acts set aside.
/// - **I6, a retired copy reads as its survivor.** For each path her acts
///   never deleted a tag of: every tag id her acts minted there resolves
///   (`Queries.resolveTag`), on every device, to the one live tag of the
///   path. Red is a copy the fold retired reading as a delete — every rule,
///   lane or list naming it gone dead.
/// - **I7, nothing filed under a dead tag.** No live application on any
///   device is filed under a dead tag. Red is a wearing that reads as worn
///   nowhere though no one removed it.
///
/// THE FOLD ON THIS TREE IS GREEN on every invariant and every seed asked —
/// the default run and seeds 1–1000 (notes/plans/vx-1186-execution-plan.md,
/// batch 1b). `TagFoldSoakRun.knownRed` is empty, so a red on any seed fails;
/// should a future change need one held, the map takes it by invariant and
/// seed, and a held red that goes green fails until the map is re-baselined.
/// ONE SEED ALONE: every failure names its seed; `TAG_FOLD_SOAK_SEEDS=17`
/// (or `1-400`, or `3,9,27`) runs exactly those, `TAG_FOLD_SOAK_TRACE=1`
/// prints each run seed's script (`=2` adds every device's live tags and
/// wearings after each step). Ids and clocks are the harness's own, so a
/// seed replays the same script; `SWIFT_DETERMINISTIC_HASHING=1` pins the
/// process's hash seed too.
@Suite("tag.path — the fold soak (random weaves, the invariants at quiescence)")
struct TagPathFoldSoakTests {
    @Test func randomWeavesLoseNoTagNoWearingAndNoColour() async throws {
        let run = TagFoldSoakRun.fromEnvironment()
        let outcomes = await TagFoldSoak.play(run.seeds)
        var reds = TagFoldSoakReds()
        var coverage = TagFoldSoakCoverage()
        for (seed, outcome) in outcomes {
            reds.add(outcome.red, seed: seed, script: outcome.script)
            coverage.add(outcome.coverage)
            if run.trace { print("seed \(seed):\n" + outcome.script.joined(separator: "\n")) }
        }
        print(reds.summary(seeds: outcomes.count) + "\n" + coverage.summary)

        for invariant in [TagFoldInvariant.thrown, .i1, .i2] {
            #expect(reds.isGreen(invariant), "\(reds.report(invariant))")
        }
        // I3, I4, I6 and I7: a red on any seed but the known reds fails; a
        // known red that goes green fails too (the road closed — re-baseline
        // the map). The map is empty on this tree.
        for (invariant, road) in [
            (TagFoldInvariant.i3, "a tag her acts made after her last delete of its path is gone"),
            (.i4, "the duplicate's retirement reaches a device wearing it before the keeper does"),
            (.i6, "nothing writes a fold pointer yet: a copy the fold retired reads as a delete"),
            (.i7, "an application stays live under a dead tag"),
        ] {
            let known = TagFoldSoakRun.knownRed[invariant, default: []].intersection(run.seeds)
            let red = reds.seeds(invariant)
            #expect(red.subtracting(known).isEmpty, "\(reds.report(invariant, excluding: known))")
            guard !known.isEmpty else { continue }
            withKnownIssue("\(road)", isIntermittent: run.overridden) {
                #expect(red.isDisjoint(with: known), "\(invariant.rawValue) red on \(red.intersection(known).sorted())")
            }
        }
        #expect(reds.isGreen(.i5), "\(reds.report(.i5))")
        // The script's reach: the default run must arrive at the shapes the
        // known loss roads need, or a green verdict says nothing.
        if !run.overridden {
            #expect(coverage.folds > 0, "no fold ran")
            #expect(coverage.strandingSplits > 0, "no half-landed push stranded an application")
            #expect(coverage.remints > 0, "no delete-then-remint ran")
            #expect(coverage.rejects > 0, "no push met a reject")
            #expect(coverage.assertedI3 > 0 && coverage.assertedI4 > 0 && coverage.assertedI5 > 0
                        && coverage.assertedI6 > 0 && coverage.assertedI7 > 0,
                    "an invariant was never asked: \(coverage.summary)")
        }
    }
}

// MARK: - The run

/// Which seeds run: by default a short exploring range plus the seeds that
/// reached a loss road (each found by a thousand-seed run of this soak — on
/// the shipped fold, or with a keeper or drain change that reopens or exposes
/// a road), so the default run keeps its teeth in a few seconds; or exactly
/// the environment's list.
struct TagFoldSoakRun {
    static let exploring: ClosedRange<UInt64> = 1...20
    static let reachedARoad: [UInt64] = [438, 482, 570, 581, 829, 862, 921]
    static var defaultSeeds: [UInt64] { Array(exploring) + reachedARoad }
    /// The seeds the fold on this tree leaves red, by invariant — none.
    static let knownRed: [TagFoldInvariant: Set<UInt64>] = [:]

    var seeds: [UInt64]
    var overridden: Bool
    var trace: Bool

    static func fromEnvironment() -> TagFoldSoakRun {
        let environment = ProcessInfo.processInfo.environment
        let trace = ["1", "2"].contains(environment["TAG_FOLD_SOAK_TRACE"] ?? "")
        guard let spec = environment["TAG_FOLD_SOAK_SEEDS"], !spec.isEmpty else {
            return .init(seeds: defaultSeeds, overridden: false, trace: trace)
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
        return .init(seeds: seeds, overridden: true, trace: trace)
    }
}

enum TagFoldInvariant: String, CaseIterable, Hashable, Sendable {
    case thrown = "a step threw"
    case i1 = "I1 byte-identical and quiet"
    case i2 = "I2 one live tag per path"
    case i3 = "I3 no lost tag"
    case i4 = "I4 no lost wearing"
    case i5 = "I5 the colour"
    case i6 = "I6 a retired copy reads as its survivor"
    case i7 = "I7 nothing filed under a dead tag"
}

/// One seed's verdict, its script and what it reached.
struct TagFoldSoakOutcome: Sendable {
    var red: [TagFoldInvariant: String]
    var script: [String]
    var coverage: TagFoldSoakCoverage
}

/// Every red, by invariant, in seed order; the first red seed's script rides
/// its report so the weave can be read without a re-run.
struct TagFoldSoakReds {
    private var reds: [TagFoldInvariant: [(seed: UInt64, detail: String, script: [String])]] = [:]

    mutating func add(_ verdict: [TagFoldInvariant: String], seed: UInt64, script: [String]) {
        for (invariant, detail) in verdict {
            reds[invariant, default: []].append((seed, detail, script))
        }
    }

    func isGreen(_ invariant: TagFoldInvariant) -> Bool { reds[invariant]?.isEmpty ?? true }

    func seeds(_ invariant: TagFoldInvariant) -> Set<UInt64> { Set((reds[invariant] ?? []).map(\.seed)) }

    func report(_ invariant: TagFoldInvariant, excluding known: Set<UInt64> = []) -> String {
        guard let all = reds[invariant]?.filter({ !known.contains($0.seed) }), let first = all.first
        else { return "\(invariant.rawValue): green beyond the known seeds" }
        return """
            \(invariant.rawValue): RED on \(all.count) seed(s) — \(all.prefix(40).map { String($0.seed) }.joined(separator: ", "))\
            \(all.count > 40 ? ", …" : "")
            first red seed \(first.seed): \(first.detail)
            its script:
            \(first.script.joined(separator: "\n"))
            """
    }

    func summary(seeds: Int) -> String {
        "tag.path fold soak over \(seeds) seed(s): " + TagFoldInvariant.allCases.map { invariant in
            let all = reds[invariant] ?? []
            return all.isEmpty ? "\(invariant.rawValue) green"
                : "\(invariant.rawValue) RED ×\(all.count) (seeds \(all.map { String($0.seed) }.joined(separator: ",")))"
        }.joined(separator: " · ")
    }
}

/// What the scripts reached, summed over the run.
struct TagFoldSoakCoverage: Sendable {
    var folds = 0
    var strandingSplits = 0
    var remints = 0
    var rejects = 0
    var assertedI3 = 0
    var assertedI4 = 0
    var assertedI5 = 0
    var assertedI6 = 0
    var assertedI7 = 0
    var colourActsSetAside = 0

    mutating func add(_ other: TagFoldSoakCoverage) {
        folds += other.folds
        strandingSplits += other.strandingSplits
        remints += other.remints
        rejects += other.rejects
        assertedI3 += other.assertedI3
        assertedI4 += other.assertedI4
        assertedI5 += other.assertedI5
        assertedI6 += other.assertedI6
        assertedI7 += other.assertedI7
        colourActsSetAside += other.colourActsSetAside
    }

    var summary: String {
        "coverage: folds \(folds) · stranding splits \(strandingSplits) · delete-then-remints \(remints)"
            + " · rejects \(rejects) · asked I3 \(assertedI3) · I4 \(assertedI4) · I5 \(assertedI5)"
            + " · I6 \(assertedI6) · I7 \(assertedI7) · colour acts set aside \(colourActsSetAside)"
    }
}

// MARK: - One seed

/// One seed's world, script and ledger.
final class TagFoldSoak {
    static let paths = ["ideas", "monday"]
    static let token: [String: TagColor] = ["ideas": .sea, "monday": .clay]
    static let names = ["A", "B", "C"]
    static let prefixes = ["AA", "BB", "CC"]

    /// Plays every seed, each in its own world, one after another (the stores
    /// share a process-wide lock, so seeds in parallel only run slower).
    static func play(_ seeds: [UInt64]) async -> [(UInt64, TagFoldSoakOutcome)] {
        var outcomes: [(UInt64, TagFoldSoakOutcome)] = []
        for seed in seeds { outcomes.append((seed, await TagFoldSoak(seed: seed).outcome())) }
        return outcomes
    }

    private struct Pair: Hashable { let note: String; let path: String }

    let seed: UInt64
    private var rng: SeededGenerator
    private let server = FakeSyncServer()
    private var clients: [SyncClient] = []
    private var transports: [FaultInjectingTransport] = []
    private var notes: [String] = []
    private var script: [String] = []
    private var coverage = TagFoldSoakCoverage()

    // The ledger.
    private var nextDelete = 0
    private var deletes: [String: Set<Int>] = [:]
    private var deletedTags: Set<String> = []
    private var mints: [(path: String, id: String, knew: Set<Int>)] = []
    private var applied: Set<Pair> = []
    private var removed: Set<Pair> = []
    private var coloured: [String: Set<String>] = [:]
    private var cleared: Set<String> = []
    private var knows: [Set<Int>] = []
    private var serverKnows: Set<Int> = []
    /// Per device, the tags whose row a half-landed push landed without its
    /// reply — until that device's next pull that reaches the head (I5's
    /// exclusion).
    private var unacknowledged: [Set<String>] = []

    /// `TAG_FOLD_SOAK_TRACE=2`: every device's live tags and wearings after
    /// each step, for reading one seed's weave.
    private let verbose = ProcessInfo.processInfo.environment["TAG_FOLD_SOAK_TRACE"] == "2"

    init(seed: UInt64) {
        self.seed = seed
        self.rng = SeededGenerator(seed: seed &* 0x2545_F491_4F6C_DD1D &+ 0x1151)
    }

    func outcome() async -> TagFoldSoakOutcome {
        var red: [TagFoldInvariant: String]
        do {
            try await setUp()
            try await playScript()
            red = try await judge()
        } catch {
            red = [.thrown: "threw \(error)"]
        }
        return TagFoldSoakOutcome(red: red, script: script, coverage: coverage)
    }

    private func setUp() async throws {
        let count = Int.random(in: 0..<3, using: &rng) == 0 ? 3 : 2
        for index in 0..<count {
            let transport = FaultInjectingTransport(server: server)
            let offset = TimeInterval(Int.random(in: 0...600, using: &rng))
            let client = try SyncClient(
                name: Self.names[index], prefix: Self.prefixes[index], transport: transport,
                clockOffset: offset, seed: seed &* 31 &+ UInt64(index) &+ 1)
            client.deviceID = "fold-soak-device-\(index)"
            clients.append(client)
            transports.append(transport)
            knows.append([])
            unacknowledged.append([])
            script.append("\(client.name): clock +\(Int(offset))s")
        }
        notes = try clients[0].with { ops, _ in
            try (0..<3).map { try ops.createPost(title: "n\($0)", profile: .generic).id }
        }
        guard try await quiesce() else { throw TagFoldSoakError.setUpNeverQuiesced }
    }

    /// Episodes: every device acts offline for a moment, then a random weave
    /// of sync steps.
    private func playScript() async throws {
        for _ in 0..<Int.random(in: 3...5, using: &rng) {
            for device in clients.indices.shuffled(using: &rng) {
                for _ in 0..<Int.random(in: 0...2, using: &rng) { try localAct(device) }
            }
            for _ in 0..<Int.random(in: 2...6, using: &rng) {
                try await syncStep(Int.random(in: 0..<clients.count, using: &rng))
            }
        }
    }

    // MARK: Local acts

    private func pick<T>(_ xs: [T]) -> T { xs[Int.random(in: 0..<xs.count, using: &rng)] }

    private func liveTag(_ device: Int, _ path: String) throws -> String? {
        try clients[device].db.fetchString(
            "SELECT id FROM tag WHERE path = ? AND wing_id = '' AND deleted_at IS NULL", [path])
    }

    private func wears(_ device: Int, note: String, tag: String) throws -> Bool {
        try clients[device].db.fetchInt(
            "SELECT COUNT(*) FROM post_tag WHERE post_id = ? AND tag_id = ? AND deleted_at IS NULL",
            [note, tag]) ?? 0 > 0
    }

    private func say(_ device: Int, _ line: String) {
        script.append("\(clients[device].name): \(line)")
        guard verbose else { return }
        for client in clients {
            let state = (try? client.db.read { db -> String in
                let tags = try Row.fetchAll(
                    db, sql: "SELECT id, path FROM tag WHERE deleted_at IS NULL ORDER BY path")
                    .map { "\($0["path"] as String)=\(short($0["id"]))" }
                let worn = try Row.fetchAll(
                    db, sql: """
                        SELECT post_id, tag_id, id FROM post_tag WHERE deleted_at IS NULL ORDER BY post_id, tag_id
                        """)
                    .map { "\(noteName($0["post_id"]))→\(short($0["tag_id"]))[\(short($0["id"]))]" }
                let outbox = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM sync_outbox") ?? 0
                return tags.joined(separator: " ") + " | " + worn.joined(separator: " ") + " | outbox \(outbox)"
            }) ?? "?"
            script.append("      \(client.name) ⟶ \(state)")
        }
    }

    private func short(_ id: String) -> String {
        "\(id.prefix(2))\(Int(id.suffix(12)) ?? -1)"
    }

    private func noteName(_ id: String) -> String {
        notes.firstIndex(of: id).map { "n\($0)" } ?? id
    }

    /// A path with no live tag here is minted (and usually worn at once); a
    /// live one is worn, coloured, deleted, deleted and made again, untagged
    /// or cleared.
    private func localAct(_ device: Int) throws {
        let path = pick(Self.paths)
        let note = pick(notes)
        let client = clients[device]
        do {
            guard let live = try liveTag(device, path) else {
                try mint(device, path, thenWear: Int.random(in: 0..<4, using: &rng) == 0 ? nil : note)
                return
            }
            switch Int.random(in: 0..<100, using: &rng) {
            case 0..<36:
                guard try !wears(device, note: note, tag: live) else { return }
                try wear(device, path, live, note)
            case 36..<56:
                guard let token = Self.token[path] else { return }
                try client.with { ops, _ in try ops.setTagColor(live, .token(token)) }
                if unacknowledged[device].contains(live) {
                    coverage.colourActsSetAside += 1
                    say(device, "colour \(path) (\(short(live))) \(token.rawValue) — set aside: its upload's reply was lost")
                } else {
                    coloured[path, default: []].insert(live)
                    say(device, "colour \(path) (\(short(live))) \(token.rawValue)")
                }
            case 56..<62:
                try delete(device, path, live)
            case 62..<74:
                try delete(device, path, live)
                coverage.remints += 1
                try mint(device, path, thenWear: Int.random(in: 0..<5, using: &rng) == 0 ? nil : note)
            case 74..<82:
                guard try wears(device, note: note, tag: live) else { return }
                try client.with { ops, _ in try ops.removeTag(live, fromPost: note) }
                removed.insert(Pair(note: note, path: path))
                say(device, "untag \(noteName(note)) from \(path) (\(short(live)))")
            case 82..<86:
                guard try client.db.fetchString("SELECT color FROM tag WHERE id = ?", [live]) != nil
                else { return }
                try client.with { ops, _ in try ops.setTagColor(live, nil) }
                cleared.insert(path)
                say(device, "clear \(path)'s colour (\(short(live)))")
            default:
                return
            }
        } catch is OperationError {
            // A typed refusal is a guard working; the ledger recorded nothing.
        }
    }

    private func mint(_ device: Int, _ path: String, thenWear note: String?) throws {
        let id = try clients[device].with { ops, _ in try ops.createTag(name: path).id }
        mints.append((path: path, id: id, knew: knows[device]))
        say(device, "mint \(path) → \(short(id))")
        if let note { try wear(device, path, id, note) }
    }

    private func wear(_ device: Int, _ path: String, _ tag: String, _ note: String) throws {
        _ = try clients[device].with { ops, _ in try ops.applyTag(tag, toPost: note) }
        applied.insert(Pair(note: note, path: path))
        say(device, "tag \(noteName(note)) with \(path) (\(short(tag)))")
    }

    private func delete(_ device: Int, _ path: String, _ tag: String) throws {
        try clients[device].with { ops, _ in try ops.deleteTag(tag) }
        let act = nextDelete
        nextDelete += 1
        deletes[path, default: []].insert(act)
        deletedTags.insert(tag)
        knows[device].insert(act)
        say(device, "delete \(path) (\(short(tag)))")
    }

    // MARK: Sync steps

    private func syncStep(_ device: Int) async throws {
        switch Int.random(in: 0..<100, using: &rng) {
        case 0..<35:
            try await pull(device)
            try await push(device)
        case 35..<65:
            try await pull(device)
            try await halfPush(device)
        case 65..<85:
            try await pull(device)
        default:
            try await push(device)
        }
    }

    private func pull(_ device: Int) async throws {
        let report = try await clients[device].pull()
        if !report.stalled {
            knows[device].formUnion(serverKnows)
            unacknowledged[device] = []
        }
        say(device, "pull (\(report.applied) applied · \(report.merged) merged · \(report.repairs) repairs"
            + (report.stalled ? " · STALLED" : "") + ")")
    }

    private func push(_ device: Int) async throws {
        let report = try await clients[device].push()
        coverage.rejects += report.rejected
        if try clients[device].outboxCount() == 0 { serverKnows.formUnion(knows[device]) }
        say(device, "push (\(report.accepted) accepted · \(report.rejected) rejected · \(report.deferred) deferred)")
    }

    /// The push dies after the rows ahead of `post_tag` reached the server:
    /// the tags land, the applications stay in the outbox.
    private func halfPush(_ device: Int) async throws {
        let client = clients[device]
        guard try client.outboxCount() > 0 else { return }
        let ahead = try outboxRowsAhead(of: "post_tag", in: client)
        let stranding = try client.db.fetchInt(
            "SELECT COUNT(*) FROM sync_outbox WHERE table_name = 'post_tag'") ?? 0
        if ahead > 0, stranding > 0 { coverage.strandingSplits += 1 }
        let queuedTags = try await client.db.read { db in
            try String.fetchAll(db, sql: "SELECT row_id FROM sync_outbox WHERE table_name = 'tag'")
        }
        var seqBefore: [String: Int64] = [:]
        for tag in queuedTags { seqBefore[tag] = await server.currentSeq(table: "tag", rowID: tag) }
        await transports[device].armFailNextPush(afterRows: ahead)
        do {
            _ = try await client.push()
            throw TagFoldSoakError.splitDidNotFire
        } catch is InjectedNetworkFault {
            say(device, "push dies at post_tag (\(ahead) rows landed, \(stranding) applications stranded)")
        }
        // A tag row this push landed is one whose server seq moved: its reply
        // never came.
        for tag in queuedTags {
            let seqAfter = await server.currentSeq(table: "tag", rowID: tag)
            if seqAfter != seqBefore[tag] { unacknowledged[device].insert(tag) }
        }
    }

    /// Rounds every device until all outboxes are empty and every cursor is
    /// at the head.
    private func quiesce(maxRounds: Int = 20) async throws -> Bool {
        for _ in 1...maxRounds {
            for client in clients { _ = try await productionRound(client) }
            let head = await server.headSeq(for: FakeSyncServer.defaultUserID)
            if try clients.allSatisfy({ try $0.outboxCount() == 0 && $0.cursor() == head }) { return true }
        }
        return false
    }

    // MARK: The judgement

    private func judge() async throws -> [TagFoldInvariant: String] {
        var red: [TagFoldInvariant: String] = [:]
        guard try await quiesce() else {
            red[.i1] = "the devices never went quiet"
            return red
        }
        script.append("— quiet —")
        let first = try clients[0].syncedDump()
        for client in clients.dropFirst() {
            if try client.syncedDump() != first { red[.i1] = "\(client.name) differs from \(clients[0].name)" }
        }
        coverage.folds += try retiredByAFold()

        var i2: [String] = []
        var i3: [String] = []
        var i4: [String] = []
        var i5: [String] = []
        var i6: [String] = []
        var i7: [String] = []
        for (index, client) in clients.enumerated() {
            let twins = try client.db.fetchInt(
                """
                SELECT COUNT(*) FROM (SELECT 1 FROM tag WHERE deleted_at IS NULL
                GROUP BY wing_id, path HAVING COUNT(*) > 1)
                """) ?? 0
            if twins > 0 { i2.append("\(client.name): \(twins) path(s) with two live tags") }

            if index == 0 { coverage.assertedI7 += 1 }
            let underDead = try client.db.fetchInt(
                """
                SELECT (SELECT COUNT(*) FROM post_tag a JOIN tag t ON t.id = a.tag_id
                        WHERE a.deleted_at IS NULL AND t.deleted_at IS NOT NULL)
                     + (SELECT COUNT(*) FROM block_tag a JOIN tag t ON t.id = a.tag_id
                        WHERE a.deleted_at IS NULL AND t.deleted_at IS NOT NULL)
                """) ?? 0
            if underDead > 0 { i7.append("\(client.name): \(underDead) live application(s) under a dead tag") }

            for path in Self.paths {
                let live = try liveTag(index, path)
                let deletesHere = deletes[path] ?? []
                if mints.contains(where: { $0.path == path && $0.knew.isSuperset(of: deletesHere) }) {
                    if index == 0 { coverage.assertedI3 += 1 }
                    if live == nil { i3.append("\(client.name): no live \(path)") }
                }
                guard deletesHere.isEmpty else { continue }
                let mintedHere = mints.filter { $0.path == path }.map(\.id)
                if !mintedHere.isEmpty {
                    if index == 0 { coverage.assertedI6 += 1 }
                    let resolved = try resolutions(index, mintedHere)
                    for id in mintedHere where resolved[id].flatMap(\.liveRootID) != live || live == nil {
                        i6.append("\(client.name): \(path) \(short(id)) reads as \(resolved[id].map { "\($0)" } ?? "?")")
                    }
                }
                for note in notes {
                    let pair = Pair(note: note, path: path)
                    guard applied.contains(pair), !removed.contains(pair) else { continue }
                    if index == 0 { coverage.assertedI4 += 1 }
                    if try live.map({ try wears(index, note: note, tag: $0) }) != true {
                        i4.append("\(client.name): \(noteName(note)) does not wear \(path)")
                    }
                }
                if !cleared.contains(path), coloured[path]?.count == 1, let token = Self.token[path] {
                    if index == 0 { coverage.assertedI5 += 1 }
                    let worn = try live.flatMap {
                        try client.db.fetchString("SELECT color FROM tag WHERE id = ?", [$0])
                    }
                    if worn != token.rawValue {
                        i5.append("\(client.name): \(path) wears \(worn ?? "no colour"), not \(token.rawValue)")
                    }
                }
            }
        }
        if !i2.isEmpty { red[.i2] = i2.joined(separator: "; ") }
        if !i3.isEmpty { red[.i3] = i3.joined(separator: "; ") }
        if !i4.isEmpty { red[.i4] = i4.joined(separator: "; ") }
        if !i5.isEmpty { red[.i5] = i5.joined(separator: "; ") }
        if !i6.isEmpty { red[.i6] = i6.joined(separator: "; ") }
        if !i7.isEmpty { red[.i7] = i7.joined(separator: "; ") }
        if !red.isEmpty { script.append(try finalState()) }
        return red
    }

    /// What each id reads as on one device, through the fold resolver.
    private func resolutions(_ device: Int, _ ids: [String]) throws -> [String: TagResolution] {
        try clients[device].db.read { db in try Queries.resolveTags(db, ids: ids) }
    }

    /// Tag rows dead at quiescence that no delete of hers took: the fold's
    /// retirements.
    private func retiredByAFold() throws -> Int {
        try clients[0].db.read { db in
            try String.fetchAll(db, sql: "SELECT id FROM tag WHERE deleted_at IS NOT NULL")
        }.filter { !deletedTags.contains($0) }.count
    }

    /// The converged tags and wearings, for a red seed's report.
    private func finalState() throws -> String {
        try clients[0].db.read { db in
            let tags = try Row.fetchAll(
                db, sql: "SELECT id, path, created_at, color, deleted_at FROM tag ORDER BY path, created_at, id")
                .map { row -> String in
                    let state = (row["deleted_at"] as String?) == nil ? "live" : "dead"
                    return "\(short(row["id"])) \(row["path"] as String) \(row["created_at"] as String)"
                        + " \(row["color"] as String? ?? "-") \(state)"
                }
            let wearings = try Row.fetchAll(
                db, sql: "SELECT post_id, tag_id, deleted_at FROM post_tag ORDER BY post_id, id")
                .map { row -> String in
                    let state = (row["deleted_at"] as String?) == nil ? "live" : "dead"
                    return "\(noteName(row["post_id"]))→\(short(row["tag_id"])) \(state)"
                }
            return "converged: tags [" + tags.joined(separator: "; ") + "] wearings ["
                + wearings.joined(separator: "; ") + "]"
        }
    }
}

enum TagFoldSoakError: Error {
    case setUpNeverQuiesced
    case splitDidNotFire
}
