import Foundation

/// **A GATHERING'S LANES** (VX-1037 — the design record
/// `notes/plans/vx-1036-organizing-inside-a-book.md` §4b L-1…L-10 under her
/// rulings R-1036-3…6 and R-1036-41, as closed in §4f). A gathering may carry
/// LANES: an ordered list, each lane a rule in the gathering's own grammar
/// (`RuleTerm` — and · or · not over tags and the star) with an optional name.
/// Lanes PARTITION what the gathering shows: a note files under the FIRST lane,
/// in lane order, whose rule it matches (R-1036-6 — "filed under the first lane
/// in order and have it pointed out that it could match others. showing it
/// twice is not the solution"); the later lanes it also matches are its "also"
/// (L-5); a note matching none trails, unfiled (L-9). Nothing is stored per
/// note; a lane is never a chapter and holds nothing.
///
/// Stored in `reading.lanes` (v1_39 — L-2: one nullable column, the canonical
/// JSON this type reads and writes; ENCRYPTED under E2EE, server-wins whole).
/// Pure: the store-fed reads are `Queries`', the writes `Operations`'.
public enum GatheringLanes {
    /// One lane: its rule and, optionally, her name for it.
    public struct Lane: Equatable, Sendable {
        /// Her words for the lane (nil = none: a one-tag lane reads as its tag
        /// — `displayName`).
        public var name: String?
        public var rule: RuleTerm

        public init(name: String? = nil, rule: RuleTerm) {
            self.name = name
            self.rule = rule
        }
    }

    /// What a stored `reading.lanes` value says — the rule grammar's own three
    /// states: NULL (or empty) is NO lanes; an array of lanes; anything else
    /// MALFORMED, which every consumer reads as no lanes (fails closed — a
    /// reader never throws on it, the `query_spec` / `presentation` precedent).
    public enum ReadResult: Equatable, Sendable {
        case none
        case lanes([Lane])
        case malformed
    }

    public static func read(_ json: String?) -> ReadResult {
        guard let json, !json.isEmpty else { return .none }
        guard let lanes = try? JSONDecoder().decode([Lane].self, from: Data(json.utf8)) else {
            return .malformed
        }
        return lanes.isEmpty ? .none : .lanes(lanes)
    }

    /// The lanes a stored value carries — `[]` for none AND for malformed (the
    /// fail-closed reading every consumer takes).
    public static func decode(_ json: String?) -> [Lane] {
        if case .lanes(let lanes) = read(json) { return lanes }
        return []
    }

    /// **The ONE encoder every writer uses** — canonical (sorted keys, stable
    /// bytes, so a no-op guard compares honestly), names absent when nil, and
    /// NO lanes is the column's absence: `[]` encodes to nil, never `"[]"` (one
    /// spelling — the outflow's own rule, `Reading.encodeOutflow`; it also
    /// settles batch 2's P-1085-B2-2 for every door: they never write `[]`).
    public static func encode(_ lanes: [Lane]) throws -> String? {
        guard !lanes.isEmpty else { return nil }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return String(decoding: try encoder.encode(lanes), as: UTF8.self)
    }

    // MARK: - The lane's name on screen

    /// **What a lane is CALLED** — its heading, its navigator row, the chapter a
    /// bind turns it into (L-10), the refusals that name it. Her name when it
    /// has one (trimmed; an all-blank name is none); else a ONE-TAG lane reads
    /// as its tag (L-1 — the tag's LEAF, `tagName`; a dead tag reads
    /// "(deleted tag)", the rule display's own word); else the first tag the
    /// rule asks for (`RuleGrammar.positiveTagIDs` — the spawn prefill's walk);
    /// else "Lane N" (1-based). The last two arms are PROVISIONAL (a lane with
    /// a longer rule asks for a name when made — L-8 item 4 — so they serve a
    /// lane written without one, e.g. on the wire).
    public static func displayName(
        _ lane: Lane, at index: Int, tagName: (String) -> String?
    ) -> String {
        if let name = lane.name?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
            return name
        }
        if case .tag(let id) = lane.rule { return tagName(id) ?? "(deleted tag)" }
        for id in RuleGrammar.positiveTagIDs(of: lane.rule) {
            if let name = tagName(id) { return name }
        }
        return "Lane \(index + 1)"
    }

    // MARK: - Where a note files (L-1, L-5, L-9)

    /// Where one note files: its lane (nil = unfiled — L-9) and the LATER lanes
    /// it also matches, in lane order (L-5 — "also: thursday"; never drawn twice).
    public struct Assignment: Equatable, Sendable {
        public let lane: Int?
        public let also: [Int]

        public init(lane: Int?, also: [Int]) {
            self.lane = lane
            self.also = also
        }

        public static let unfiled = Assignment(lane: nil, also: [])
    }

    /// **FIRST LANE WINS** over which lanes' rules the note matches, in lane
    /// order — the one policy, whatever evaluated the rules (the assembly's SQL
    /// for the page; `matches` below for a planned note).
    public static func assignment(matches: [Bool]) -> Assignment {
        guard let first = matches.firstIndex(of: true) else { return .unfiled }
        return Assignment(lane: first, also: matches.indices.filter { $0 > first && matches[$0] })
    }

    /// `assignment(matches:)` over a note the pure evaluator reads.
    public static func assignment(_ lanes: [Lane], note: NoteFacts) -> Assignment {
        assignment(matches: lanes.map { matches($0.rule, note: note) })
    }

    // MARK: - The pure evaluator

    /// **A note as the pure layer sees it** — what the assembly's predicate
    /// (`ReadingAssembly.ruleSQL`) reads for it, so the planner can ask "where
    /// would it file" of a note that does not exist yet (the move's step 4, the
    /// mint-in-lane check) without a second rule of matching.
    public struct NoteFacts: Equatable, Sendable {
        /// The live tags it wears.
        public var worn: [Tag]
        /// Every tag the rules name, by id — LIVE OR DEAD rows as stored (a
        /// dead or missing term matches nothing).
        public var ruleTags: [String: Tag]
        public var starred: Bool
        /// The note's stored profile and entry date, for the grammar's
        /// grandfathered legacy terms.
        public var profile: String?
        public var entryDate: String?

        public init(
            worn: [Tag], ruleTags: [String: Tag], starred: Bool = false,
            profile: String? = nil, entryDate: String? = nil
        ) {
            self.worn = worn
            self.ruleTags = ruleTags
            self.starred = starred
            self.profile = profile
            self.entryDate = entryDate
        }

        /// The same note wearing `worn` instead.
        public func wearing(_ worn: [Tag]) -> NoteFacts {
            var copy = self
            copy.worn = worn
            return copy
        }

        /// A legacy term's value for this note — three-valued, as SQL compares
        /// a NULL column (nil = unknown, which never matches).
        func legacy(_ term: RuleTerm) -> Bool? {
            switch term {
            case .legacyProfile(let profile): self.profile.map { $0 == profile }
            case .legacyEntryDateFrom(let day): entryDate.map { $0 >= day }
            case .legacyEntryDateTo(let day): entryDate.map { $0 <= day }
            default: nil
            }
        }
    }

    /// **Does the note match the rule** — `ruleSQL`'s semantics exactly, in
    /// pure form (`NotePlacingTags.value`'s three-valued walk, which mirrors it:
    /// a tag term by SUBTREE through the term tag's live path, within the term
    /// tag's own wing; a dead or missing term matches nothing; the star; the
    /// legacy terms; and/or/not), matching only when the value is TRUE (SQL's
    /// WHERE drops an unknown).
    public static func matches(_ term: RuleTerm, note: NoteFacts) -> Bool {
        NotePlacingTags.value(
            term, worn: note.worn, ruleTags: note.ruleTags, starred: note.starred,
            legacy: note.legacy) == true
    }
}

extension GatheringLanes.Lane: Codable {
    private enum Key: String, CodingKey { case name, rule }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Key.self)
        name = try c.decodeIfPresent(String.self, forKey: .name)
        rule = try c.decode(RuleTerm.self, forKey: .rule)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Key.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encode(rule, forKey: .rule)
    }
}

/// **A TAG'S COLOUR — the one fixed token family** (VX-1109 — her R-1085-4:
/// "a synced nullable `tag.color` column holding a THEME-TOKEN name … chosen in
/// Settings"). Data, never a literal: `tag.color` stores the raw value, and the
/// faces map each token to a colour per voice and appearance in the token
/// layer (the callout frame's precedent — no literal colour exists outside it).
/// The six are the wing-colour tokens the round-2 mockup drew
/// (`notes/plans/vx-1036/mockup-3-round-2.html` — sea, clay, ochre, plum, slate,
/// rose; the star's own blue left out), the family plan §3 names for tag
/// colours, so a wing's colour (VX-1088) can share it (PROVISIONAL — the
/// family's names are the mockup builder's, drawn and not ruled).
public enum TagColor: String, CaseIterable, Equatable, Sendable {
    case sea, clay, ochre, plum, slate, rose

    /// A stored value, read: nil for NULL and for a token this build does not
    /// know (it reads as no colour — the theme-token precedent; the stored
    /// value is never rewritten by reading it).
    public init?(stored: String?) {
        guard let stored, let token = TagColor(rawValue: stored) else { return nil }
        self = token
    }
}
