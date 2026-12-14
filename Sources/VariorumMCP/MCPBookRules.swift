import Foundation
import GRDB
import MCP
import VariorumCore

/// **A BOOK's Collecting facts and state, on the wire** (R-13nb-26 f). Read for
/// READABLE books only (the caller's decision — AF-10 (f)'s letter). The rule
/// speaks the STORED grammar's own keys (`and` · `or` · `not` · `tag` ·
/// `star`, and the grandfathered `profile` / `entryDateFrom` / `entryDateTo`
/// read-only) with each live tag named by its PATH, and a term whose tag is
/// deleted as `deleted_tag` (`encode`).
enum MCPBookFacts {
    static func facts(_ db: Database, readingID: String) throws -> [String: Any] {
        guard let reading = try Reading.fetchOne(db, key: readingID), reading.deletedAt == nil else { return [:] }
        let stored = RuleGrammar.read(reading.querySpec)
        var tagIDs = reading.autoTagIDs
        if case .rule(let term) = stored { tagIDs += RuleGrammar.tagIDs(of: term) }
        let names = try Queries.storedTagNames(db, ids: tagIDs)
        var facts: [String: Any] = [
            "outflow": reading.autoTagIDs.compactMap { names[$0]?.livePath },
            "new_matches": newMatchesWord(reading.intakeSeating ?? .auto),
            "finished": reading.locked,
            "sealed": reading.sealedAt != nil,
            "owned": reading.owned,
            // VX-813: the order it shows its notes
            // in — what `set_book_order` sets, readable so its `changed` is
            // checkable (a book configuration fact, like the rule).
            "order": MCPWriteTools.orderAnswer(.init(field: reading.sortField, direction: reading.sortDir)),
        ]
        switch stored {
        case .none: facts["rule"] = NSNull()
        case .malformed: facts["rule_unreadable"] = true
        case .rule(let term): facts["rule"] = encode(term, names: names)
        }
        if let target = reading.wordTarget { facts["word_target"] = target }
        if let cap = reading.maxPosts { facts["max_notes"] = cap }
        // A book's date-stamped entries, present only while on (absent: off).
        // THE daily Journal is never read here — the fence keeps it unlisted.
        if reading.kind == .book, reading.profile == Queries.journalTraitProfile { facts["journal"] = true }
        // A gathering's hide-owned setting, present only while set (absent:
        // it follows the author's default).
        if reading.kind == .gathering, let hide = reading.hideOwned { facts["hide_owned"] = hide }
        // The shelf it sits on, present only while it sits on one (absent:
        // unshelved — a pointer to a shelf deleted since reads unshelved).
        if let shelf = try Queries.resolvedShelf(db, of: reading) {
            facts["shelf_id"] = shelf.id
            facts["shelf"] = shelf.name
        }
        facts["collecting"] = try collecting(db, stored, reading)
        return facts
    }

    /// **Whether new matches arrive now** (VX-1295): a readable rule on a
    /// live book that is neither finished nor archived
    /// (`IntakeDecision.intakeRuns`' own facts, read the way the ops read
    /// them) AND that an applying act can still bring a note in by
    /// (`RuleGrammar.collects` — the rule read through its fold classes, a
    /// term dead where `Queries.resolveTag` finds no live root). ∝ the rule's
    /// tag ids and their chains.
    static func collecting(_ db: Database, _ stored: RuleGrammar.ReadResult, _ reading: Reading) throws -> Bool {
        guard case .rule(let term) = stored, !reading.locked, reading.archivedAt == nil else { return false }
        let roots = try Queries.liveRootIDs(db, ids: RuleGrammar.tagIDs(of: term))
        let live = Set(roots.values)
        return RuleGrammar.collects(RuleGrammar.mapTagIDs(term) { roots[$0] ?? $0 }, isDead: { !live.contains($0) })
    }

    /// **A gathering's LANES as the wire reads them** (VX-1079): every lane in lane order (empty ones too — a lane is
    /// configuration, its heading kept, R-1036-41), each its `lane_index` (0
    /// first — the address `move_note_to_lane` takes), its `heading` (what the
    /// lane is called on screen — `Queries.gatheringLanes`' one naming read:
    /// her name, else a one-tag lane's tag, …), its `rule` in the stored
    /// grammar (`encode` — `set_gathering_lanes` takes it back as is), and
    /// `name` only when one is SET (so a lane read and written back keeps
    /// exactly its naming). `[]` for a book, a laneless or malformed value, a
    /// dead reading. ∝ the lanes.
    static func lanes(_ db: Database, readingID: String) throws -> [[String: Any]] {
        let headings = try Queries.gatheringLanes(db, readingID: readingID)
        guard !headings.isEmpty else { return [] }
        let names = try Queries.storedTagNames(
            db, ids: headings.flatMap { RuleGrammar.tagIDs(of: $0.lane.rule) })
        return lanes(headings.map(\.lane), headings: headings.map(\.name), names: names)
    }

    /// The same shape over lanes an act already holds
    /// (`set_gathering_lanes` answers from what it wrote): `headings[i]` is lane
    /// i's heading, `names` what the rule tags name (`Queries.storedTagNames`).
    /// Pure; ONE formatting home.
    static func lanes(
        _ lanes: [GatheringLanes.Lane], headings: [String], names: [String: StoredTagName]
    ) -> [[String: Any]] {
        lanes.enumerated().map { index, stored in
            var lane: [String: Any] = [
                "lane_index": index, "heading": headings.indices.contains(index) ? headings[index] : "",
                "rule": encode(stored.rule, names: names),
            ]
            if let name = stored.name { lane["name"] = name }
            return lane
        }
    }

    static func newMatchesWord(_ seating: IntakeSeating) -> String {
        switch seating {
        case .auto: "join"
        case .arrivals: "wait"
        }
    }

    /// **The stored rule as the wire reads it** — a live tag's id → `{"tag":
    /// path}` (a copy a sync fold retired by its survivor's path); a term
    /// whose tag is deleted, unknown or the dead term `""` → `{"deleted_tag":
    /// {"id": the stored id, "name": the path it had, or null when unknown}}`
    /// (PROVISIONAL P-1323-D5), which `set_book_rule` and
    /// `set_gathering_lanes` take back only as read. The name is a fact of the
    /// rule the client can read: the stored id's own row (R-825).
    static func encode(_ term: RuleTerm, names: [String: StoredTagName]) -> Any {
        switch term {
        case .and(let terms): return ["and": terms.map { encode($0, names: names) }]
        case .or(let terms): return ["or": terms.map { encode($0, names: names) }]
        case .not(let inner): return ["not": encode(inner, names: names)]
        case .tag(let id):
            switch names[id] {
            case .live(let path)?: return ["tag": path]
            case .deleted(let path)?: return [deletedTagKey: ["id": id, "name": path] as [String: Any]]
            case .unknown?, nil: return [deletedTagKey: ["id": id, "name": NSNull()] as [String: Any]]
            }
        case .star: return ["star": true]
        case .legacyProfile(let profile): return ["profile": profile]
        case .legacyEntryDateFrom(let day): return ["entryDateFrom": day]
        case .legacyEntryDateTo(let day): return ["entryDateTo": day]
        }
    }

    /// The words for a rule the wire refuses to take: her editor never offers
    /// a legacy term (QUESTIONS #166 (d)) and writes only tags and the star.
    static let legacyTermWords =
        "A rule is made of tags and starred — the old profile and date terms can be read here but never written."

    /// The key of a deleted tag's term (P-1323-D5).
    static let deletedTagKey = "deleted_tag"

    /// **The wire's rule → a `RuleTerm` whose TAG payloads are PATHS** (the
    /// op resolves them in the book's wing). One key per term, exactly the
    /// stored grammar's; legacy keys refuse; anything else is malformed.
    static func decodeRule(_ value: Value, at path: String = "rule") throws -> RuleTerm {
        guard let object = value.objectValue, object.count == 1, let (key, inner) = object.first else {
            throw MCPReadTools.ArgumentFailure(message:
                "\(path) must be one term: {\"tag\": \"path\"}, {\"star\": true}, {\"and\": […]}, {\"or\": […]} or {\"not\": …}.")
        }
        switch key {
        case "and", "or":
            guard let items = inner.arrayValue, !items.isEmpty else {
                throw MCPReadTools.ArgumentFailure(message: "\(path).\(key) must list at least one term.")
            }
            let terms = try items.enumerated().map { try decodeRule($1, at: "\(path).\(key)[\($0)]") }
            return key == "and" ? .and(terms) : .or(terms)
        case "not":
            return .not(try decodeRule(inner, at: "\(path).not"))
        case "tag":
            guard let tagPath = inner.stringValue,
                  !tagPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            else { throw MCPReadTools.ArgumentFailure(message: "\(path).tag must be a tag's path, e.g. \"percy/pt-en\".") }
            return .tag(tagPath.hasPrefix("#") ? String(tagPath.dropFirst()) : tagPath)
        case "star":
            guard inner.boolValue == true else {
                throw MCPReadTools.ArgumentFailure(message:
                    "\(path).star must be true — for not-starred write {\"not\": {\"star\": true}}.")
            }
            return .star
        case "profile", "entryDateFrom", "entryDateTo":
            throw MCPReadTools.ArgumentFailure(message: legacyTermWords)
        default:
            throw MCPReadTools.ArgumentFailure(message: "\(path) names an unknown term \"\(key)\".")
        }
    }
}
