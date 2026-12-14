import Foundation
import GRDB

extension Queries {
    /// **What a stored rule can still do** — read through its fold classes, a
    /// term dead where its class does not resolve live (the delete plan's own
    /// reading; notes/plans/vx-1323/design.md D-1, §8).
    public struct RuleStanding: Equatable, Sendable {
        /// No note can ever match it again (`RuleGrammar.canNeverMatch`).
        public let canNeverMatch: Bool
        /// An applying act can still bring a note in by it
        /// (`RuleGrammar.collects`).
        public let collects: Bool
        /// The dead tags that can be its cause, rule order, each once
        /// (`deadTags(in:names:)`).
        public let deadTags: [StoredTagName]

        /// **A leftover of a deleted tag**: it can never match with its dead
        /// tags dead, and could with them free (`RuleGrammar.deadTagsAreTheCause`)
        /// — the faces say why only then; a contradiction is not one.
        public let isLeftover: Bool

        /// `isLeftover` nil reads as "can never match and names a cause" (a
        /// standing built by hand); `ruleStanding` always decides it.
        public init(canNeverMatch: Bool, collects: Bool, deadTags: [StoredTagName], isLeftover: Bool? = nil) {
            self.canNeverMatch = canNeverMatch
            self.collects = collects
            self.deadTags = deadTags
            self.isLeftover = isLeftover ?? (canNeverMatch && !deadTags.isEmpty)
        }

        /// No rule, or one this version cannot read: nothing to say of it.
        public static let none = RuleStanding(canNeverMatch: false, collects: false, deadTags: [])
    }

    /// **One rule's standing**: each id read through its fold class (a copy a
    /// sync fold retired is its survivor, so two copies of one tag are one
    /// term), then the two pure questions. ∝ the rule's tag ids and their
    /// chains, never the vocabulary.
    public static func ruleStanding(_ db: Database, _ term: RuleTerm) throws -> RuleStanding {
        let ids = RuleGrammar.tagIDs(of: term)
        let roots = try liveRootIDs(db, ids: ids)
        let live = Set(roots.values)
        let read = RuleGrammar.mapTagIDs(term) { roots[$0] ?? $0 }
        let isDead: (String) -> Bool = { !live.contains($0) }
        return RuleStanding(
            canNeverMatch: RuleGrammar.canNeverMatch(read, isDead: isDead),
            collects: RuleGrammar.collects(read, isDead: isDead),
            deadTags: deadTags(in: term, names: try storedTagNames(db, ids: ids)),
            isLeftover: RuleGrammar.deadTagsAreTheCause(read, isDead: isDead))
    }

    /// A stored `query_spec`'s standing: a readable rule's, else `.none`.
    public static func ruleStanding(_ db: Database, querySpec: String?) throws -> RuleStanding {
        guard case .rule(let term) = RuleGrammar.read(querySpec) else { return .none }
        return try ruleStanding(db, term)
    }
}
