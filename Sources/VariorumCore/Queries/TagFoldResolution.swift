import Foundation
import GRDB

/// What a stored tag id names once sync folds are followed
/// (notes/plans/vx-1186/design.md §7). A fold retires one copy of a
/// `(wing_id, path)` into another and records the survivor in the retired
/// row's `folded_into`; rows linked that way form a class whose ROOT is the
/// row the chain ends at. One rule everywhere: a retired tag is read as its
/// root.
public enum TagResolution: Equatable, Hashable, Sendable {
    /// The chain ends at a live row: the tag this id is read as. A live id
    /// resolves to itself.
    case live(rootID: String)
    /// The chain ends at a dead row with no pointer — a delete (hers, a
    /// parent's, a wing move's retirement of a vocabulary) or a fold made
    /// before the pointer existed. A class whose root is deleted is deleted.
    case deleted(rootID: String)
    /// The id is unknown here, the chain loops, or it runs past
    /// `Queries.tagFoldHopBound`. A reader treats this exactly as `deleted`
    /// (a dead term); a writer acting on folds moves and stamps nothing.
    case unresolved

    /// The live root, or nil when the class is deleted or unresolved — the
    /// one question most readers ask.
    public var liveRootID: String? {
        if case .live(let rootID) = self { return rootID }
        return nil
    }
}

extension Queries {
    /// The most `folded_into` pointers one resolution follows. A chain only
    /// grows when a survivor is itself later folded, so a real chain is at
    /// most a few copies of one path long; anything longer reads as
    /// `.unresolved`, never as a delete.
    public static let tagFoldHopBound = 32

    /// Resolves one stored tag id through its fold class. Each step is one
    /// primary-key read; the walk stops at the first LIVE row whatever that
    /// row's own pointer says (a pointer is meaningful only on a dead row),
    /// at the first dead row with no pointer, at an id this store does not
    /// hold, at a row it has already visited (a loop), or past the hop bound.
    /// Cost ∝ the chain, never the vocabulary.
    public static func resolveTag(_ db: Database, id: String) throws -> TagResolution {
        var current = id
        var visited: Set<String> = []
        var hops = 0
        while true {
            guard let row = try Row.fetchOne(
                db,
                sql: "SELECT deleted_at, folded_into FROM tag WHERE id = ?",
                arguments: [current])
            else { return .unresolved }
            let deletedAt: String? = row["deleted_at"]
            guard deletedAt != nil else { return .live(rootID: current) }
            guard let next: String = row["folded_into"] else { return .deleted(rootID: current) }
            visited.insert(current)
            guard !visited.contains(next), hops < tagFoldHopBound else { return .unresolved }
            hops += 1
            current = next
        }
    }

    /// Resolves several stored tag ids at once — each distinct id once, the
    /// same rule as `resolveTag`. Cost ∝ the ids asked times their chains.
    public static func resolveTags(
        _ db: Database, ids: some Sequence<String>
    ) throws -> [String: TagResolution] {
        var answers: [String: TagResolution] = [:]
        for id in ids where answers[id] == nil {
            answers[id] = try resolveTag(db, id: id)
        }
        return answers
    }

    // MARK: - Reading a stored id through its fold class

    /// **The live root of each stored id whose class resolves LIVE**, keyed by
    /// the stored id (a live id maps to itself). An id whose class is deleted
    /// or unresolved is ABSENT: the caller keeps the stored id, which reads as
    /// a dead term exactly as before (design §7). The deliberate dead term
    /// `""` is never asked. Cost ∝ the ids and their chains — primary-key
    /// reads, never a scan of `tag`.
    public static func liveRootIDs(
        _ db: Database, ids: some Sequence<String>
    ) throws -> [String: String] {
        var roots: [String: String] = [:]
        for (id, resolution) in try resolveTags(db, ids: ids.lazy.filter { !$0.isEmpty }) {
            if let root = resolution.liveRootID { roots[id] = root }
        }
        return roots
    }

    /// **One stored id as every site reads it**: its live root where its class
    /// resolves live, else the id as stored (a dead id stays dead). One
    /// resolution — ∝ the chain.
    public static func tagIDReadThroughFolds(_ db: Database, _ id: String) throws -> String {
        guard !id.isEmpty else { return id }
        return try resolveTag(db, id: id).liveRootID ?? id
    }

    /// **A rule with every tag term read through its fold class** — the one
    /// call every site that evaluates a stored rule makes before it compiles
    /// or walks it. Each term whose id resolves LIVE names the root; every
    /// other term keeps its stored id (a dead term, exactly as before). The
    /// shape is untouched (`RuleGrammar.mapTagIDs`). The rule's ids are
    /// resolved as one batch: ∝ the ids in the rule, never the vocabulary.
    public static func ruleReadThroughFolds(_ db: Database, _ term: RuleTerm) throws -> RuleTerm {
        let ids = RuleGrammar.tagIDs(of: term)
        guard !ids.isEmpty else { return term }
        let roots = try liveRootIDs(db, ids: ids)
        guard roots.contains(where: { $0.key != $0.value }) else { return term }
        return RuleGrammar.mapTagIDs(term) { roots[$0] ?? $0 }
    }

    /// `ruleReadThroughFolds` over an optional rule (nil stays nil).
    public static func ruleReadThroughFolds(_ db: Database, _ term: RuleTerm?) throws -> RuleTerm? {
        try term.map { try ruleReadThroughFolds(db, $0) }
    }

    /// **A stored `query_spec`, read and read through its fold class** —
    /// `RuleGrammar.read`'s three states, a readable rule's terms resolved by
    /// `ruleReadThroughFolds`. Every site that evaluates a stored rule reads
    /// it here; a site that only asks the rule's shape (none, malformed,
    /// readable, a star) keeps `RuleGrammar.read`.
    public static func storedRule(_ db: Database, _ querySpec: String?) throws -> RuleGrammar.ReadResult {
        guard case .rule(let term) = RuleGrammar.read(querySpec) else { return RuleGrammar.read(querySpec) }
        return .rule(try ruleReadThroughFolds(db, term))
    }

    /// **A stored lanes value, decoded and read through its fold class**:
    /// `GatheringLanes.decode`, each lane's rule resolved (names kept). One
    /// batch over every lane's ids.
    public static func storedLanes(_ db: Database, _ json: String?) throws -> [GatheringLanes.Lane] {
        let lanes = GatheringLanes.decode(json)
        let ids = lanes.reduce(into: Set<String>()) { $0.formUnion(RuleGrammar.tagIDs(of: $1.rule)) }
        guard !ids.isEmpty else { return lanes }
        let roots = try liveRootIDs(db, ids: ids)
        guard roots.contains(where: { $0.key != $0.value }) else { return lanes }
        return lanes.map { GatheringLanes.Lane(name: $0.name, rule: RuleGrammar.mapTagIDs($0.rule) { roots[$0] ?? $0 }) }
    }

    /// **Stored ids as acting sites act with them** — each id's live root
    /// where its class resolves live, else the id as stored; order kept,
    /// duplicates the roots create removed (a tagging list naming a retired
    /// copy and its survivor applies the survivor once).
    public static func tagIDsReadThroughFolds(_ db: Database, _ ids: [String]) throws -> [String] {
        guard !ids.isEmpty else { return ids }
        let roots = try liveRootIDs(db, ids: ids)
        var seen: Set<String> = []
        return ids.map { roots[$0] ?? $0 }.filter { seen.insert($0).inserted }
    }

    /// **Every retired tag whose class root is live → that root** — the map a
    /// face holds when it must match ids it remembers without naming them
    /// first (the Index's group choice). Read from the retired rows alone
    /// (`idx_tag_folded_into`, the pointer's partial index): ∝ the tags a fold
    /// ever retired — author-scale, like the vocabulary — never the corpus.
    public static func foldedTagSurvivors(_ db: Database) throws -> [String: String] {
        let retired = try String.fetchAll(
            db, sql: "SELECT id FROM tag WHERE folded_into IS NOT NULL AND deleted_at IS NOT NULL")
        return try liveRootIDs(db, ids: retired)
    }
}
