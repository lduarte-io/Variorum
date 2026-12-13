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
}
