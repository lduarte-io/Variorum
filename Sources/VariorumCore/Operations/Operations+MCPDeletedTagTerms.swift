import Foundation
import GRDB

// A DELETED TAG'S TERM, SENT BACK OVER THE MCP DOOR (notes/plans/vx-1323/
// design.md D-8; PROVISIONAL P-1323-D6). The wire reads a rule term whose tag
// is deleted as `{"deleted_tag": {"id", "name"}}`; a client that changes a rule
// or a gathering's lanes around such a term sends it back exactly as read. The
// door decodes it to the grammar's dead term `""` at its place and lists the
// id; the act keeps it, as that same stored id, only where the reading's
// STORED rule (or stored lanes) holds the id as a term that does not resolve
// live. Nothing dead comes back to life and no dead term is ever introduced:
// any other id refuses the whole act (R-1186-6, design §1: a rule's inside is
// never edited by the door).
extension Operations {
    /// One deleted tag's term a client sent back: the stored id it names, and
    /// where the client's argument names it (the refusal's words name only
    /// this place).
    public struct MCPDeletedTagTerm: Equatable, Sendable {
        public let id: String
        public let place: String

        public init(id: String, place: String) {
            self.id = id
            self.place = place
        }
    }

    /// The act's refusal: the sent-back term at `place` names no id the stored
    /// value holds as a dead term — whatever the id is (live, unknown, another
    /// reading's), the same refusal, so it tells nothing about the id. The
    /// wire words it; nothing was written.
    public struct MCPDeletedTagNotHeld: Error, Equatable, Sendable {
        public let place: String
    }

    /// **The sent-back deleted terms of one act, taken back one by one** in
    /// the order the asked rule names its tags (`RuleTerm.mappingTags`'
    /// order — the door's parse lists them in that order). Each `""` payload
    /// the mapping meets takes the next term: its id when the stored value
    /// holds it as a term whose fold class does not resolve live
    /// (`Queries.resolveTag`; the dead term `""` itself included), else the
    /// act refuses. With no term left a `""` payload stays a path (and
    /// refuses as a blank one). ∝ the stored value's tag terms, read once
    /// and only when a term was sent back.
    final class DeletedTagTakeBack {
        private var pending: ArraySlice<MCPDeletedTagTerm>
        private let held: Set<String>

        init(_ db: Database, _ terms: [MCPDeletedTagTerm], stored: [RuleTerm]) throws {
            pending = terms[...]
            guard !terms.isEmpty else {
                held = []
                return
            }
            var payloads: Set<String> = []
            for term in stored {
                _ = term.mappingTags { payload in
                    payloads.insert(payload)
                    return payload
                }
            }
            var dead: Set<String> = []
            for payload in payloads {
                if payload.isEmpty {
                    dead.insert(payload)
                } else if try Queries.resolveTag(db, id: payload).liveRootID == nil {
                    dead.insert(payload)
                }
            }
            held = dead
        }

        /// The next sent-back term's stored id, or nil when none is left.
        func next() throws -> String? {
            guard let term = pending.popFirst() else { return nil }
            guard held.contains(term.id) else { throw MCPDeletedTagNotHeld(place: term.place) }
            return term.id
        }
    }

    /// A wire rule's tag payloads resolved for a write: the dead term `""`
    /// takes the next sent-back term (`takeBack`), every other payload is a
    /// PATH adopted or minted in the adoption's wing (`resolveTagPath`).
    func resolveWireRule(
        _ db: Database, _ term: RuleTerm, takeBack: DeletedTagTakeBack?, _ adoption: inout TagAdoption
    ) throws -> RuleTerm {
        try term.mappingTags { payload in
            if payload.isEmpty, let id = try takeBack?.next() { return id }
            return try resolveTagPath(db, payload, &adoption)
        }
    }
}
