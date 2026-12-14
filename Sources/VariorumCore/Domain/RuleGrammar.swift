import Foundation

/// The 13i rule grammar (sitting record §3 + §19, QUESTIONS #166(d)) — the
/// ONE predicate language stored in `reading.query_spec` since v1_18, read
/// by a GATHERING's assembly and (from 13i-b) by a living book's intake.
///
/// v2 is a boolean tree: AND / OR / NOT over TAG and STAR terms.
/// - A tag term holds the tag's ID, never its path (§19's ruling —
///   `renameTag` can never break a rule); matching is SUBTREE by the live
///   tag's path (`video/` matches `video/ideas`); a term whose tag is dead
///   or missing matches NOTHING and displays the name it had with
///   `deletedMark`, or `deadTermWords` where no row names it. A term naming
///   a tag a sync fold RETIRED is read as its survivor's
///   (`Queries.ruleReadThroughFolds` — notes/plans/vx-1186/design.md §7).
/// - LEGACY terms (profile, entry-date bounds) exist solely because v1
///   specs carried them: the v1_18 migration grandfathers them so no
///   existing gathering changes its assembly. No editing face ever offers
///   them (#166(d): time-shaped predicates stay views, not gatherings).
///
/// Encoding: one-key JSON objects, so the stored value reads itself —
/// `{"and":[…]}` · `{"or":[…]}` · `{"not":…}` · `{"tag":"<id>"}` ·
/// `{"star":true}` · `{"profile":"…"}` · `{"entryDateFrom":"…"}` ·
/// `{"entryDateTo":"…"}`. A NULL column is "no rule" (a gathering with no
/// rule assembles nothing — R-13ic-4); a MALFORMED value fails CLOSED per
/// consumer (`ReadResult` below carries the exact per-site letters).
public indirect enum RuleTerm: Equatable, Sendable {
    case and([RuleTerm])
    case or([RuleTerm])
    case not(RuleTerm)
    /// The tag's ID. `""` is the deliberate dead term (a v1 path that
    /// resolved to no tag row at migration) — matches nothing, forever.
    case tag(String)
    /// The note is starred.
    case star
    case legacyProfile(String)
    case legacyEntryDateFrom(String)
    case legacyEntryDateTo(String)
}

extension RuleTerm: Codable {
    private enum Key: String, CodingKey, CaseIterable {
        case and, or, not, tag, star, profile, entryDateFrom, entryDateTo
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Key.self)
        // Exactly one key names the term; several (or none) is malformed.
        let present = Key.allCases.filter { c.contains($0) }
        guard present.count == 1, let key = present.first else {
            throw DecodingError.dataCorrupted(.init(
                codingPath: decoder.codingPath,
                debugDescription: "a rule term is exactly one key; got \(present.map(\.rawValue))"))
        }
        switch key {
        case .and: self = .and(try c.decode([RuleTerm].self, forKey: .and))
        case .or: self = .or(try c.decode([RuleTerm].self, forKey: .or))
        case .not: self = .not(try c.decode(RuleTerm.self, forKey: .not))
        case .tag: self = .tag(try c.decode(String.self, forKey: .tag))
        case .star:
            guard try c.decode(Bool.self, forKey: .star) else {
                throw DecodingError.dataCorrupted(.init(
                    codingPath: decoder.codingPath,
                    debugDescription: "{\"star\":false} is not a term — use {\"not\":{\"star\":true}}"))
            }
            self = .star
        case .profile: self = .legacyProfile(try c.decode(String.self, forKey: .profile))
        case .entryDateFrom: self = .legacyEntryDateFrom(try c.decode(String.self, forKey: .entryDateFrom))
        case .entryDateTo: self = .legacyEntryDateTo(try c.decode(String.self, forKey: .entryDateTo))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Key.self)
        switch self {
        case .and(let ts): try c.encode(ts, forKey: .and)
        case .or(let ts): try c.encode(ts, forKey: .or)
        case .not(let t): try c.encode(t, forKey: .not)
        case .tag(let id): try c.encode(id, forKey: .tag)
        case .star: try c.encode(true, forKey: .star)
        case .legacyProfile(let p): try c.encode(p, forKey: .profile)
        case .legacyEntryDateFrom(let d): try c.encode(d, forKey: .entryDateFrom)
        case .legacyEntryDateTo(let d): try c.encode(d, forKey: .entryDateTo)
        }
    }
}

public enum RuleGrammar {
    /// **A dead term's words where no row here names it** — an id this store
    /// does not hold, the dead term `""`, a fold chain that does not end.
    /// The one spelling every face and the lane headings share
    /// (notes/plans/vx-1323/design.md §8).
    public static let deadTermWords = "(deleted tag)"

    /// **The mark after a deleted tag's name** ("walk (deleted)",
    /// "#walk (deleted)") — the name it had, said honestly.
    public static let deletedMark = "(deleted)"

    /// What a stored `query_spec` value says — THREE states, because the
    /// consumers treat them differently and each keeps its own letter: a
    /// NULL column is NO RULE (a gathering with no rule assembles nothing,
    /// R-13ic-4); a MALFORMED value fails CLOSED at the
    /// assembly (the gathering shows nothing; the Pool excludes nothing;
    /// the collect door refuses "unreadable") — never silently match-all.
    public enum ReadResult: Equatable, Sendable {
        case none
        case rule(RuleTerm)
        case malformed
    }

    public static func read(_ json: String?) -> ReadResult {
        guard let json, !json.isEmpty else { return .none }
        guard let term = try? JSONDecoder().decode(RuleTerm.self, from: Data(json.utf8)) else {
            return .malformed
        }
        return .rule(term)
    }

    /// The two-state convenience where malformed and none coincide (the
    /// write-path sniff; counts). Assembly-side consumers use `read`.
    public static func decode(_ json: String?) -> RuleTerm? {
        if case .rule(let term) = read(json) { return term }
        return nil
    }

    /// The canonical stored encoding (sorted keys, stable bytes).
    public static func encode(_ term: RuleTerm?) throws -> String? {
        guard let term else { return nil }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return String(decoding: try encoder.encode(term), as: UTF8.self)
    }

    /// The v1 → v2 conversion (the v1_18 migration's brain, also the
    /// bridge under the doors that still hand the write a v1 draft — the tag
    /// manager's Promote to Book and the phone's create-book; the rule
    /// EDITOR writes v2 itself since 13i-b U3). `resolvePath` answers a v1
    /// tag PATH with the tag ID to reference — the caller resolves against
    /// LIVE tags first, then tombstoned (a deleted tag still reads by the
    /// name it had), and answers nil for a path no row ever carried
    /// (which becomes the deliberate dead term `""`).
    ///
    /// Shape preserved exactly: `tags` was OR-of-subtrees, `tagsAll` was
    /// AND-of-subtrees, profile/date bounds were conjuncts. An empty draft
    /// converts to NO RULE (nil — a gathering's write refuses it, and a book
    /// with no rule collects nothing by itself; R-13ic-4).
    public static func fromLegacy(
        tags: [String]?, tagsAll: [String]?, profile: String?,
        entryDateFrom: String?, entryDateTo: String?,
        resolvePath: (String) -> String?
    ) -> RuleTerm? {
        var conjuncts: [RuleTerm] = []
        if let profile { conjuncts.append(.legacyProfile(profile)) }
        if let entryDateFrom { conjuncts.append(.legacyEntryDateFrom(entryDateFrom)) }
        if let entryDateTo { conjuncts.append(.legacyEntryDateTo(entryDateTo)) }
        if let tags, !tags.isEmpty {
            let terms = tags.map { RuleTerm.tag(resolvePath($0) ?? "") }
            conjuncts.append(terms.count == 1 ? terms[0] : .or(terms))
        }
        if let tagsAll {
            conjuncts.append(contentsOf: tagsAll.map { RuleTerm.tag(resolvePath($0) ?? "") })
        }
        guard !conjuncts.isEmpty else { return nil }
        return conjuncts.count == 1 ? conjuncts[0] : .and(conjuncts)
    }

    /// Every tag ID the tree references (the rule editor's label read and
    /// 13i-b's intake listener both need the set).
    public static func tagIDs(of term: RuleTerm?) -> Set<String> {
        guard let term else { return [] }
        switch term {
        case .and(let ts), .or(let ts): return ts.reduce(into: []) { $0.formUnion(tagIDs(of: $1)) }
        case .not(let t): return tagIDs(of: t)
        case .tag(let id): return id.isEmpty ? [] : [id]
        case .star, .legacyProfile, .legacyEntryDateFrom, .legacyEntryDateTo: return []
        }
    }

    /// Whether the tree carries a STAR term anywhere (13i-b U1 — a starring
    /// act fires intake only on the books whose rule can hear it; the 13i-b
    /// plan §2.2's "or any star term").
    public static func referencesStar(_ term: RuleTerm?) -> Bool {
        guard let term else { return false }
        switch term {
        case .and(let ts), .or(let ts): return ts.contains { referencesStar($0) }
        case .not(let t): return referencesStar(t)
        case .star: return true
        case .tag, .legacyProfile, .legacyEntryDateFrom, .legacyEntryDateTo: return false
        }
    }

    /// **Whether the rule names a tag id or carries a star term** — the two
    /// things an applying act is heard by (intake is EVENT-DRIVEN, §4: a
    /// tagging act reaches a rule that names the tag's subtree, `tagIDs`; a
    /// starring act a rule with a star term, `referencesStar`). It reads ids,
    /// never liveness: a tag id counts whether or not its tag still stands,
    /// and only the deliberate dead term `""` and a rule of LEGACY terms only
    /// (profile / entry-date, grandfathered from v1) name nothing. Whether
    /// an applying act can still bring a note in is `collects`, which leaves
    /// dead tags out and reads `canNeverMatch` (notes/plans/vx-1323/design.md
    /// D-1).
    public static func hearsApplyingActs(_ term: RuleTerm?) -> Bool {
        !tagIDs(of: term).isEmpty || referencesStar(term)
    }

    /// **Can the rule never match again?** True exactly when the rule is false
    /// for every note once each DEAD tag term matches no note, every other
    /// term FREE: a live tag, the star and a legacy term may each be true or
    /// false, independently. The deliberate dead term `""` is always dead; a
    /// tag id is dead when `isDead` says so, and the caller resolves first
    /// (`Queries.resolveTag`), so a term naming a copy a sync fold retired is
    /// as live as its survivor.
    ///
    /// The constants fold first (a dead tag is false; an `and` holding a false
    /// is false and an empty one true; an `or` holding a true is true and an
    /// empty one false; `not` flips — `Queries.ruleSQL`'s own letter), and a
    /// constant answer is final. A residue is decided exactly by trying every
    /// assignment of its distinct free terms while there are at most
    /// `canNeverMatchFreeTermBound`; past that it answers false and the rule
    /// is kept.
    ///
    /// Sound in the one direction that matters: it never calls dead a rule
    /// some note could match. Treating free terms as independent offers every
    /// assignment a note could produce and more (a subtree, a date range and a
    /// note's three-valued legacy facts only ever remove assignments; a
    /// three-valued truth refines to a two-valued one with the same answer),
    /// so a residue false under every two-valued assignment is false for
    /// every note. A NULL or malformed rule never reaches here: it names no
    /// tag (notes/plans/vx-1323/design.md D-1).
    public static func canNeverMatch(_ term: RuleTerm, isDead: (String) -> Bool) -> Bool {
        MatchFold.fold(term, isDead: isDead).satisfiable() == false
    }

    /// The most distinct free terms `canNeverMatch` decides exactly (2¹²
    /// assignments at most); a residue with more is kept.
    public static let canNeverMatchFreeTermBound = 12

    /// **Are the dead tags the cause?** The rule can never match with its dead
    /// tags dead, and could with them free — a deleted tag's leftover, never a
    /// rule that could not match anyway (a contradiction). The dead term `""`
    /// is a cause like any dead tag (freed through a stand-in, since the fold
    /// reads `""` as dead whatever `isDead` says).
    public static func deadTagsAreTheCause(_ term: RuleTerm, isDead: (String) -> Bool) -> Bool {
        guard canNeverMatch(term, isDead: isDead) else { return false }
        let freed = mapTagIDs(term) { $0.isEmpty ? deadTermStandIn : $0 }
        return !canNeverMatch(freed, isDead: { _ in false })
    }

    /// **The dead tags that can be the cause**, rule order, each once: a dead
    /// tag at POSITIVE polarity (under an even number of `not`s). A dead tag
    /// under an odd number of `not`s reads true, so its deadness can never
    /// make a rule unable to match. The dead term `""` is listed like a tag.
    public static func causeTagIDs(of term: RuleTerm, isDead: (String) -> Bool) -> [String] {
        var seen: Set<String> = []
        var causes: [String] = []
        func walk(_ term: RuleTerm, positive: Bool) {
            switch term {
            case .and(let terms), .or(let terms): terms.forEach { walk($0, positive: positive) }
            case .not(let inner): walk(inner, positive: !positive)
            case .tag(let id):
                guard positive, id.isEmpty || isDead(id), seen.insert(id).inserted else { return }
                causes.append(id)
            case .star, .legacyProfile, .legacyEntryDateFrom, .legacyEntryDateTo: break
            }
        }
        walk(term, positive: true)
        return causes
    }

    /// What `deadTagsAreTheCause` frees `""` as: no stored id can be it.
    private static let deadTermStandIn = "\u{0}"

    /// **Can an applying act still bring a note in?** A book hears a tagging
    /// only for a LIVE tag its rule names and a starring only where its rule
    /// has a star term, and then seats the note only if the rule matches. So
    /// the rule collects exactly when, for at least one such HEARD term read
    /// as TRUE (every other term free, dead tags false), the rule can still
    /// match — `canNeverMatch`'s own fold and exact search per heard term,
    /// under the same bound; a residue past the bound answers true. `not
    /// walk` hears only a tagging of walk, which makes it false, so it does
    /// not collect; `garden and not walk` does. The one predicate behind a
    /// promise that new matches keep joining (VX-1295; notes/plans/vx-1323/
    /// design.md D-1). `isDead` as for `canNeverMatch`; no rule collects
    /// nothing.
    public static func collects(_ term: RuleTerm?, isDead: (String) -> Bool) -> Bool {
        guard let term else { return false }
        var heard = tagIDs(of: term).filter { !isDead($0) }.sorted().map(MatchFold.Free.tag)
        if referencesStar(term) { heard.append(.star) }
        return heard.contains { MatchFold.fold(term, isDead: isDead, holding: $0).satisfiable() != false }
    }

    /// **The SPAWN door's outflow PREFILL** (13i-c — her 13i-b closing-sitting
    /// ruling: the outflow is a chosen set the spawn OFFERS, prefilled with
    /// the rule's POSITIVE tags — her item (i): `#a AND NOT #b` → `#a`; and
    /// several tags are legal, so an OR fan prefills all of them). A tag
    /// counts when SOME reference to it sits under an EVEN number of `not`s
    /// (`NOT NOT #a` is positive — parity, not presence; the 13i-b ladder's
    /// F-R1-2 letter kept: `NOT #a` can never flow out the tag the rule
    /// excludes). Order = first positive appearance in the tree, de-duplicated
    /// — deterministic, so the chooser opens the same way every time. Pure;
    /// liveness is the caller's (`Queries.tagIsLive`); the deliberate dead
    /// term `""` never nominates. This REPLACES 13i-b's `soleOutflowTagID`
    /// (its single-tag letter was superseded by her multi-tag ruling).
    public static func positiveTagIDs(of term: RuleTerm?) -> [String] {
        var ordered: [String] = []
        var seen: Set<String> = []
        func walk(_ term: RuleTerm, negated: Bool) {
            switch term {
            case .and(let ts), .or(let ts):
                for t in ts { walk(t, negated: negated) }
            case .not(let t):
                walk(t, negated: !negated)
            case .tag(let id):
                if !negated, !id.isEmpty, seen.insert(id).inserted { ordered.append(id) }
            case .star, .legacyProfile, .legacyEntryDateFrom, .legacyEntryDateTo:
                break
            }
        }
        if let term { walk(term, negated: false) }
        return ordered
    }

    /// **The tags the rule asks a note NOT to wear** (VX-1037 — R-1036-32's
    /// set: "a move into a lane that leaves out a tag the note wears asks
    /// first"): `positiveTagIDs`' mirror — a tag counts when SOME reference to
    /// it sits under an ODD number of `not`s (`NOT #done`; `NOT NOT #a` is
    /// positive). First-appearance order, de-duplicated; the dead term `""`
    /// never nominates. Pure; liveness is the caller's.
    public static func negativeTagIDs(of term: RuleTerm?) -> [String] {
        var ordered: [String] = []
        var seen: Set<String> = []
        func walk(_ term: RuleTerm, negated: Bool) {
            switch term {
            case .and(let ts), .or(let ts):
                for t in ts { walk(t, negated: negated) }
            case .not(let t):
                walk(t, negated: !negated)
            case .tag(let id):
                if negated, !id.isEmpty, seen.insert(id).inserted { ordered.append(id) }
            case .star, .legacyProfile, .legacyEntryDateFrom, .legacyEntryDateTo:
                break
            }
        }
        if let term { walk(term, negated: false) }
        return ordered
    }

    /// **The tree with every TAG term's id rewritten by `transform`** (13i-d
    /// U5b — a book or gathering moving to another wing re-points its rule's
    /// tags BY PATH, R-13id-6 item 2(a)). The shape is untouched: the same
    /// boolean structure, the same star and legacy terms, the same order —
    /// only the ids `transform` answers change. Pure; which ids to rewrite
    /// (live, of the source wing) is the caller's. The dead term `""` is
    /// handed to `transform` like any id (the move's resolver keeps it).
    public static func mapTagIDs(
        _ term: RuleTerm, _ transform: (String) throws -> String
    ) rethrows -> RuleTerm {
        switch term {
        case .and(let ts): return .and(try ts.map { try mapTagIDs($0, transform) })
        case .or(let ts): return .or(try ts.map { try mapTagIDs($0, transform) })
        case .not(let t): return .not(try mapTagIDs(t, transform))
        case .tag(let id): return .tag(try transform(id))
        case .star, .legacyProfile, .legacyEntryDateFrom, .legacyEntryDateTo: return term
        }
    }

    /// `a ∧ b` as ONE flat conjunction (13i-b U4 — "Save this filter as a
    /// gathering": the rule = the reading's tag association ∧ the filter, the
    /// sitting record §18.1). A nil `a` (no association) is the filter alone;
    /// a top-level AND on either side spreads into the one list, so the
    /// stored rule reads as the rule editor would draw it (no needless nested
    /// group). Pure; semantics are exactly `and([a, b])`.
    public static func conjoin(_ a: RuleTerm?, _ b: RuleTerm) -> RuleTerm {
        guard let a else { return b }
        func spread(_ term: RuleTerm) -> [RuleTerm] {
            if case .and(let terms) = term, !terms.isEmpty { return terms }
            return [term]
        }
        return .and(spread(a) + spread(b))
    }
}

/// `RuleGrammar.canNeverMatch`'s working form: a rule with its dead tags
/// folded to constants. A free term is a live tag by id, the star, or one
/// legacy term by its value; two equal terms are one free term.
private indirect enum MatchFold {
    enum Free: Hashable {
        case tag(String)
        case star
        case profile(String)
        case entryDateFrom(String)
        case entryDateTo(String)
    }

    case constant(Bool)
    case free(Free)
    case and([MatchFold])
    case or([MatchFold])
    case not(MatchFold)

    /// The rule with every dead tag folded to false and, when `held` is
    /// given, that one free term folded to TRUE (`collects`' heard term).
    static func fold(_ term: RuleTerm, isDead: (String) -> Bool, holding held: Free? = nil) -> MatchFold {
        func leaf(_ free: Free) -> MatchFold { free == held ? .constant(true) : .free(free) }
        switch term {
        case .tag(let id):
            return id.isEmpty || isDead(id) ? .constant(false) : leaf(.tag(id))
        case .star: return leaf(.star)
        case .legacyProfile(let value): return leaf(.profile(value))
        case .legacyEntryDateFrom(let value): return leaf(.entryDateFrom(value))
        case .legacyEntryDateTo(let value): return leaf(.entryDateTo(value))
        case .not(let inner):
            let folded = fold(inner, isDead: isDead, holding: held)
            if case .constant(let value) = folded { return .constant(!value) }
            return .not(folded)
        case .and(let terms):
            var kept: [MatchFold] = []
            for term in terms {
                let folded = fold(term, isDead: isDead, holding: held)
                switch folded {
                case .constant(false): return .constant(false)
                case .constant(true): continue
                default: kept.append(folded)
                }
            }
            return kept.isEmpty ? .constant(true) : kept.count == 1 ? kept[0] : .and(kept)
        case .or(let terms):
            var kept: [MatchFold] = []
            for term in terms {
                let folded = fold(term, isDead: isDead, holding: held)
                switch folded {
                case .constant(true): return .constant(true)
                case .constant(false): continue
                default: kept.append(folded)
                }
            }
            return kept.isEmpty ? .constant(false) : kept.count == 1 ? kept[0] : .or(kept)
        }
    }

    /// The distinct free terms, first appearance first.
    func freeTerms() -> [Free] {
        var ordered: [Free] = []
        var seen: Set<Free> = []
        func walk(_ node: MatchFold) {
            switch node {
            case .constant: break
            case .free(let free): if seen.insert(free).inserted { ordered.append(free) }
            case .and(let nodes), .or(let nodes): nodes.forEach(walk)
            case .not(let inner): walk(inner)
            }
        }
        walk(self)
        return ordered
    }

    /// Can some assignment of the free terms make it true? A constant answers
    /// itself; a residue is searched exactly while it has at most
    /// `RuleGrammar.canNeverMatchFreeTermBound` distinct free terms; past
    /// that the answer is nil (undecided).
    func satisfiable() -> Bool? {
        if case .constant(let value) = self { return value }
        let free = freeTerms()
        guard free.count <= RuleGrammar.canNeverMatchFreeTermBound else { return nil }
        let index = Dictionary(uniqueKeysWithValues: free.enumerated().map { ($1, $0) })
        for mask in 0..<(1 << free.count) {
            if evaluate({ (mask >> index[$0]!) & 1 == 1 }) { return true }
        }
        return false
    }

    func evaluate(_ value: (Free) -> Bool) -> Bool {
        switch self {
        case .constant(let constant): return constant
        case .free(let free): return value(free)
        case .and(let nodes): return nodes.allSatisfy { $0.evaluate(value) }
        case .or(let nodes): return nodes.contains { $0.evaluate(value) }
        case .not(let inner): return !inner.evaluate(value)
        }
    }
}
