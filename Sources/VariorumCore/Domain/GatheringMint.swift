import Foundation

/// **A NEW NOTE BORN INSIDE A GATHERING** (VX-217 — her ruling 2026-10-13:
/// "the bottom of a book and the bottom of a gathering should look the same";
/// the architect's option (A) + her two rulings R-VX214-3/4, the run record
/// `notes/plans/fixes/vx-214-settings-launch-polish.md`).
///
/// A gathering holds nothing (§1 of the 13i sitting record), so a note "in" a
/// gathering is a note its RULE matches. R98 already says what adding a note
/// to a gathering means — the add IS applying what the rule needs — and this
/// is R98 composed with the book door's refuse-before-mint doctrine: the
/// mint and the rule-satisfying walk happen in ONE transaction, and a rule a
/// fresh note can't be made to match unwinds whole (no stray note).
///
/// Her R-VX214-4 widens R98's walk for a MINT: a star term is satisfiable at
/// creation ("i don't see why you couldn't autostar a note at creation for a
/// gathering based on being starred"). VX-249 (her answer to the star
/// asymmetry, QUESTIONS #217) closes it: R98's collect-EXISTING door plans
/// through this same planner, starting from what the note already wears, so
/// it sets the star a rule needs too.
///
/// THE ONE AUTHORITY (the architect's rider 2): this pure planner decides
/// both what the op writes and whether the door can act — the book view's
/// render-time read and the op's in-transaction re-check both call
/// `Queries.gatheringMintOutcome`, which calls this; R98's collect calls
/// `Queries.gatheringCollectOutcome`, which calls this for the note as it
/// stands. Never a second derivation.
public enum GatheringMint {
    /// What a fresh note must wear for the rule to match it: the tags to
    /// apply (rule order, deduplicated) and whether to star it.
    public struct Plan: Equatable, Sendable {
        public let tagIDs: [String]
        public let star: Bool

        public init(tagIDs: [String], star: Bool) {
            self.tagIDs = tagIDs
            self.star = star
        }
    }

    /// Why a new note can't land here — her R-VX214-3: the door GREYS and
    /// says this on hover; the op refuses with the same words.
    public enum Blocker: Equatable, Sendable {
        /// An archived gathering assembles EMPTY everywhere (13i-e), so a
        /// note minted for it would show nowhere.
        case archived
        /// A legacy finished gathering (13i-d made `lockReading` refuse a
        /// gathering; rows finished before it may remain). R98 refuses here
        /// too.
        case finished
        /// No rule (a Trash restoree's state — R-13ic-4).
        case noRule
        case malformedRule
        /// A tag term whose tag is dead or of another wing; the path when
        /// any row (even a tombstone) still knows it.
        case deadTag(path: String?)
        /// A legacy entry-date term — a fresh note has no entry date.
        case datedRule
        /// A legacy profile term — a fresh note has no profile.
        case kindRule
        /// A NOT that contradicts what the note must wear (VX-250 (3): a NOT
        /// a fresh note meets is allowed), an empty any-of group or one with
        /// a nested group or legacy term, or another shape a fresh note
        /// can't be made to match by tagging and starring.
        case unreachableTerm
        /// **VX-549 — the rule needs a STAR, and this walk can't give one**
        /// (`outcome(…, starrable: false)` only). VX-549 built it as the MCP
        /// door's refusal (starring was not on the wire); since VX-596 put the
        /// star on the wire (her ruling 2026-10-27, "let's add the star over the
        /// wire"), no door speaks it — the wire's write new re-plans WITH the
        /// star where this is the block (`starringOnlyWhereNeeded`), and the
        /// faces read the fact through `needsStar(_:)`. Never met where the star
        /// is allowed (her own doors).
        case needsStar
        /// **VX-1037 — a lane's "+" (L-7)**: the gathering carries no lane at
        /// that index (or no lanes).
        case noSuchLane
        /// **VX-1037 — a lane's "+" (L-7)**: the note the plan makes would
        /// file under an EARLIER lane (first lane wins — R-1036-6), named.
        case filesUnderLane(name: String)

        /// The whole sentence the greyed door's hover says — and the op's
        /// refusal, word for word. ONE home for the words.
        ///
        /// VX-250 (2) — her SHORTER register (QUESTIONS #217, verbatim for
        /// three of them): "Archived — unarchive it to add notes." · "Its rule
        /// needs #essays, which no longer exists." · "Its rule can't match a
        /// new note." — and, when no row knows the dead tag's path (purged, or
        /// a sync gap), "Its rule needs a tag that no longer exists." The
        /// rest are drafted into the same register (PROVISIONAL, the run
        /// record): finished, no rule, an unreadable rule, the legacy
        /// date/kind terms. The old "This gathering can't take a new note: …"
        /// frame is retired with the long fragments it carried.
        public var reason: String {
            switch self {
            case .archived:
                "Archived \u{2014} unarchive it to add notes."
            case .finished:
                "Finished \u{2014} reopen it to add notes."
            case .noRule:
                "No rule yet \u{2014} give it one to add notes."
            case .malformedRule:
                "Its rule can't be read \u{2014} edit it to add notes."
            case .deadTag(let path?):
                "Its rule needs #\(path), which no longer exists."
            case .deadTag(nil):
                "Its rule needs a tag that no longer exists."
            case .datedRule:
                "Its rule needs an entry date, which a new note doesn't have."
            case .kindRule:
                "Its rule needs a kind of note, which a new note doesn't have."
            case .unreachableTerm:
                "Its rule can't match a new note."
            // VX-596 (the ticket's wording point 3 — RETIRED from every road: the
            // wire's write new now stars where the rule needs it). VX-549 said
            // "…, and only the author can star one." — a premise `set_starred`
            // made false, so the case keeps only the fact (her register: "Its
            // rule needs #essays, which no longer exists."), never a claim
            // about who may star. PROVISIONAL words, her copy pass.
            case .needsStar:
                "Its rule needs a starred note."
            // VX-1037 (PROVISIONAL words, her copy pass).
            case .noSuchLane:
                "That lane isn\u{2019}t there any more."
            case .filesUnderLane(let name):
                "A new note here would file under \(name), which comes first."
            }
        }
    }

    public enum Outcome: Equatable, Sendable {
        case plan(Plan)
        case blocked(Blocker)
    }

    /// The reason the op's belt speaks if a plan ever fails the assembly's
    /// own probe (the probe is the authority on matching; the planner only
    /// proposes). Unreachable for every shape the planner admits — and it
    /// says what the greyed door would have: her "Its rule can't match a new
    /// note." (VX-250 (2)).
    public static let unmatchedReason = Blocker.unreachableTerm.reason

    /// **THE PLANNER** — pure over the gathering's state, its rule and the
    /// liveness of the tags the rule names.
    ///
    /// The walk is R98's (the TOP-LEVEL conjuncts of the rule; an any-of
    /// group contributes ONE option) with two mint-shaped changes, both
    /// recorded in the batch record:
    /// - a STAR term is satisfiable — the note is starred (R-VX214-4);
    /// - an any-of group takes its first SATISFIABLE option (a star, or a
    ///   live tag), where R98 takes its first and refuses when that one is
    ///   dead — a determinism device either way, and a dead first option
    ///   need not grey a door another option can open.
    /// Nested AND groups flatten (a conjunction of conjunctions is one
    /// conjunction).
    ///
    /// **The walk's order is never the note's (ladder round 2, R2-F1).** An
    /// any-of group needs no option when the note the plan makes already
    /// meets it with every MUST taken — a top-level tag, or the star where
    /// this walk may star — wherever that must stands in the rule, and
    /// through the subtree (a child of an option meets it); a group's pick
    /// reads its NOTs against that same note. So `(#a OR #b) AND #b` plans
    /// `[b]`, as `#b AND (#a OR #b)` always did. And a group's pick, among the
    /// options that keep the NOTs, takes the one that meets the most LATER
    /// groups not yet met — its own (`(#a OR #b) AND (#b OR #c)` plans `[b]`)
    /// or a later group's that meets it through the subtree (ladder round 3,
    /// R3-F1: `(#a OR #b) AND (#b/x OR #c)` plans `[b/x]`). The tags are still
    /// taken in rule order (`(#a OR #b) AND #c` plans `[a, c]`); a later
    /// group's option taken for an earlier group is taken at the earlier
    /// group's place.
    ///
    /// **NOT TERMS (VX-250 (3) — her answer to P-VX217-d, QUESTIONS #217:
    /// "ALLOW NOT terms").** A fresh note wears only what the plan gives it,
    /// so it meets `NOT #x` by not wearing #x. A NOT conjunct, and an any-of
    /// group with a NOT option, are therefore DEFERRED: once the positive
    /// walk has made the plan, a deferred group not already met takes its
    /// first satisfiable positive option, and then EVERY conjunct is checked
    /// against the note the plan makes (`freshNoteMatches` — the assembly's
    /// own predicate, `ruleSQL`, evaluated for that note). A NOT that
    /// contradicts something the plan must apply — `#a AND NOT #a`, or a
    /// planned tag inside the NOT's subtree (`tagCovers`) — still greys. The
    /// in-transaction `matchesRule` belt is untouched.
    ///
    /// What still blocks: legacy date/profile terms, an empty any-of group,
    /// an any-of group with a nested group or a legacy term among its
    /// options — the remainder of her ruling's unsatisfiable class — each
    /// unless the note ALREADY meets it by what it wears (an existing note
    /// only; VX-249 below).
    ///
    /// `tagCovers(ruleTag, wornTag)` answers whether a note wearing `wornTag`
    /// matches the rule's `ruleTag` term — the same tag or one inside its
    /// subtree (§19's subtree matching; both live in the gathering's wing).
    /// The default knows identity only.
    ///
    /// **THE NOTE THE PLAN STARTS FROM (VX-249 — R98's collect-EXISTING door
    /// plans through here too, so ONE authority decides what a note must
    /// wear).** A fresh note wears nothing, so the three defaults describe it
    /// and the mint's plans are exactly what they were. For an existing note:
    /// - `noteWears(ruleTag)` — it already wears a live tag that the rule's
    ///   tag term covers (`ruleSQL`'s tag test, read for that note);
    /// - `noteStarred` — it is already starred;
    /// - `noteMeetsLegacy(term)` — its profile/entry date against a legacy
    ///   term, three-valued as SQL is (nil when the column is NULL).
    /// What it already wears is never planned again: a conjunct it meets
    /// adds nothing, and an any-of group it already meets BY WHAT IT WEARS
    /// (`alreadyMet` — positive evidence only, so adding to the plan can
    /// never undo it) needs no option. Every other rule — the NOT deferral,
    /// the any-of pick, the final check — reads the note the plan makes:
    /// what it wore, plus what the plan gives it.
    ///
    /// **`starrable` (VX-549):** whether this walk may STAR the note. Her doors
    /// do (the default — R-VX214-4, VX-249). With `false` a star is no
    /// satisfiable option — an any-of group takes a tag option where it has
    /// one. A rule this walk then blocks but the SAME walk with the star
    /// allowed would plan answers `.blocked(.needsStar)` — the one honest why
    /// (never `.unreachableTerm`, which would hide that a star is the gap):
    /// "blocked without the star, planned with it" is the whole definition.
    /// The MCP door's write new composes the two walks
    /// (`starringOnlyWhereNeeded` — VX-596).
    ///
    /// **THE BELT (ladder round 3, R3-F2).** The walk's reading-ahead
    /// decisions (ladder round 2's musts and the pick that meets later
    /// groups, round 3's both-directions count) are greedy: a smaller earlier
    /// pick can leave a later group, coupled to it by a NOT, with no keeper —
    /// so the walk can grey a door, or take the star, where the walk WITHOUT
    /// them (`readsAhead: false` — the walk exactly as it stood before them:
    /// a group met by exact id against what is planned so far, its first
    /// keeper) gets the note in. Where the walk with them greys or stars, the
    /// walk without them is asked too. Where the first greyed, it answers
    /// wherever it plans. Where the first starred and it plans UNSTARRED
    /// (ladder round 4, R4-F1), the answer is the walk WITH the decisions and
    /// the star refused — unstarred by construction, and the wire's own
    /// tags-first plan, so her door refusing the star births what the wire
    /// births — and the walk without them only where that one greys (its
    /// any-of group takes its first keeper, blind to what a later group
    /// needs: `(#a OR ★ OR #d) AND (#d OR ★)` births `[d]`, never `[a, d]`);
    /// else the walk with them stands. So against the walk without them the
    /// decisions never grey an `outcome` it plans and never spend a star it
    /// does not. On the wire it is the GREY arm that holds VX-596 ("a client
    /// spends one only where nothing else gets the note in"): the wire's
    /// first ask refuses the star (`starringOnlyWhereNeeded`) and re-asks
    /// with it only where both star-refused walks grey. The STAR arm never
    /// reaches the wire — a walk that may star and plans unstarred takes
    /// exactly the star-refused walk's steps — so it is her door's alone
    /// (R-VX214-4 lets her door star; P-1085-R3-1, ladder round 4, R4-F3).
    /// They do not promise a smaller plan: in a
    /// rule of three or more groups coupled by NOTs the greedy pick can still
    /// carry more (P-1085-R2-2). The second walk runs only on a grey or a
    /// star, the third only in the star arm; cost stays ∝ the rule.
    ///
    /// **`accepts`** — a caller's own check over a plan (every plan, by
    /// default, so the belt above is exactly what every other caller gets).
    /// The belt reads a plan the caller rejects as a grey: the walk without
    /// the decisions answers wherever it plans one the caller accepts, and
    /// the star arm's answers are taken only where accepted; else the
    /// rejected answer stands, for the caller's own refusal. So against the
    /// walk without the decisions a caller's check never greys a door that
    /// walk opens. A lane "+" passes "files in this lane" at its last resort,
    /// where a plan filing under an earlier lane is one it cannot use
    /// (`Queries.gatheringMintOutcome(lane:)`, VX-1138).
    public static func outcome(
        archived: Bool, finished: Bool, rule: RuleGrammar.ReadResult,
        tagIsLive: (String) -> Bool, deadTagPath: (String) -> String? = { _ in nil },
        tagCovers: (_ ruleTag: String, _ wornTag: String) -> Bool = { $0 == $1 },
        noteWears: (_ ruleTag: String) -> Bool = { _ in false },
        noteStarred: Bool = false,
        noteMeetsLegacy: (RuleTerm) -> Bool? = { _ in nil },
        starrable: Bool = true,
        accepts: (Plan) -> Bool = { _ in true }
    ) -> Outcome {
        func walked(_ starrable: Bool, readsAhead: Bool) -> Outcome {
            walk(
                archived: archived, finished: finished, rule: rule, tagIsLive: tagIsLive, deadTagPath: deadTagPath,
                tagCovers: tagCovers, noteWears: noteWears, noteStarred: noteStarred,
                noteMeetsLegacy: noteMeetsLegacy, starrable: starrable, readsAhead: readsAhead)
        }
        /// The plan an outcome makes, where the caller can use it.
        func usable(_ outcome: Outcome) -> Plan? {
            guard case .plan(let plan) = outcome, accepts(plan) else { return nil }
            return plan
        }
        func belted(_ starrable: Bool) -> Outcome {
            let ahead = walked(starrable, readsAhead: true)
            let aheadPlan = usable(ahead)
            if let plan = aheadPlan, !plan.star { return ahead }
            guard let without = usable(walked(starrable, readsAhead: false)) else { return ahead }
            if aheadPlan != nil, without.star { return ahead }
            // The star arm (R4-F1): `ahead` starred, `without` unstarred — the
            // walk with the decisions and the star refused first.
            if aheadPlan != nil, let tagsOnly = usable(walked(false, readsAhead: true)) {
                return .plan(tagsOnly)
            }
            return .plan(without)
        }
        let result = belted(starrable)
        guard !starrable, case .blocked(let blocker) = result, blocker != .needsStar else { return result }
        if usable(belted(true)) != nil {
            return .blocked(.needsStar)
        }
        return result
    }

    /// The walk itself (`outcome`'s — see there for the rules). `readsAhead`
    /// false is the walk without ladder rounds 2–3's decisions — the belt's
    /// second ask (`outcome`), never a road of its own.
    private static func walk(
        archived: Bool, finished: Bool, rule: RuleGrammar.ReadResult,
        tagIsLive: (String) -> Bool, deadTagPath: (String) -> String?,
        tagCovers: (_ ruleTag: String, _ wornTag: String) -> Bool,
        noteWears: (_ ruleTag: String) -> Bool,
        noteStarred: Bool,
        noteMeetsLegacy: (RuleTerm) -> Bool?,
        starrable: Bool,
        readsAhead: Bool
    ) -> Outcome {
        if archived { return .blocked(.archived) }
        if finished { return .blocked(.finished) }
        let term: RuleTerm
        switch rule {
        case .none: return .blocked(.noRule)
        case .malformed: return .blocked(.malformedRule)
        case .rule(let t): term = t
        }

        var tagIDs: [String] = []
        var star = false
        func take(_ atom: RuleTerm) {
            switch atom {
            case .star: star = true
            case .tag(let id): if !tagIDs.contains(id) { tagIDs.append(id) }
            default: break
            }
        }

        var conjuncts: [RuleTerm] = []
        func flatten(_ t: RuleTerm) {
            if case .and(let inner) = t {
                inner.forEach(flatten)
            } else {
                conjuncts.append(t)
            }
        }
        flatten(term)

        /// A positive option a mint can take: the star (where this door can
        /// star — VX-549), or a live tag.
        func satisfiable(_ atom: RuleTerm) -> Bool {
            switch atom {
            case .star: starrable
            case .tag(let id): tagIsLive(id)
            default: false
            }
        }


        /// **The fresh note against a term — `ruleSQL`'s semantics exactly**,
        /// for the note the plan makes: it wears the planned tags and the
        /// planned star, and nothing else — no entry date, no profile (SQL
        /// NULL, so a legacy comparison is UNKNOWN: nil, three-valued as SQL
        /// is). A tag term holds when its tag is live in the wing and covers
        /// a planned tag (a dead or foreign tag matches nothing, so its NOT
        /// holds); an empty all-of holds and an empty any-of does not
        /// (`ruleSQL`'s "1"/"0").
        func freshNoteMatches(_ t: RuleTerm) -> Bool? {
            switch t {
            case .star:
                return star || noteStarred
            case .tag(let id):
                return tagIsLive(id) && (noteWears(id) || tagIDs.contains { tagCovers(id, $0) })
            case .not(let inner):
                return freshNoteMatches(inner).map { !$0 }
            case .and(let terms):
                var result: Bool? = true
                for term in terms {
                    switch freshNoteMatches(term) {
                    case false?: return false
                    case nil: result = nil
                    case true?: break
                    }
                }
                return result
            case .or(let terms):
                var result: Bool? = false
                for term in terms {
                    switch freshNoteMatches(term) {
                    case true?: return true
                    case nil: result = nil
                    case false?: break
                    }
                }
                return result
            case .legacyProfile, .legacyEntryDateFrom, .legacyEntryDateTo:
                return noteMeetsLegacy(t)
            }
        }

        /// VX-249: does the note ALREADY meet this term by what it wears —
        /// positive evidence only (a NOT is never evidence: the plan could
        /// still break it), so nothing the plan adds can undo it. Always
        /// false for a fresh note, which wears nothing.
        func alreadyMet(_ t: RuleTerm) -> Bool {
            switch t {
            case .star: noteStarred
            case .tag(let id): tagIsLive(id) && noteWears(id)
            case .legacyProfile, .legacyEntryDateFrom, .legacyEntryDateTo: noteMeetsLegacy(t) == true
            case .and(let terms): !terms.isEmpty && terms.allSatisfy(alreadyMet)
            case .or(let terms): terms.contains(where: alreadyMet)
            case .not: false
            }
        }

        // THE MUSTS (ladder round 2, R2-F1): the top-level conjuncts the walk
        // takes whatever any group picks — a live tag, and the star where
        // this walk may give one (never one the note already meets). An
        // any-of group's "already met" and its pick's NOT check read the note
        // the plan makes WITH EVERY MUST TAKEN, wherever the must stands in
        // the rule: the walk's order is never the note's. A lane's mint is
        // `conjoin(gathering, lane)`, so a lane's own tag stands AFTER the
        // gathering's any-of group; read only up to the group, the group took
        // its first option and the note wore both (the quick path with its
        // lanes reordered — "also: monday" on every new note). The tags are
        // still TAKEN in rule order, so a plan's order is the rule's.
        // (The walk without the decisions — `readsAhead` false, the belt's
        // second ask — reads no must ahead.)
        let musts: [RuleTerm] = !readsAhead ? [] : conjuncts.filter { conjunct in
            if alreadyMet(conjunct) { return false }
            switch conjunct {
            case .star: return starrable
            case .tag(let id): return tagIsLive(id)
            default: return false
            }
        }
        /// `body`, read against the plan with every must taken (then put back).
        func withMusts<T>(_ body: () -> T) -> T {
            let saved = (tagIDs, star)
            defer { (tagIDs, star) = saved }
            musts.forEach(take)
            return body()
        }

        // An any-of group's pick is a CHOICE, not a must: prefer the first
        // satisfiable option that keeps every top-level NOT holding, so
        // `(#a OR #c) AND NOT #a` takes #c rather than greying a door a new
        // note could open; with none, the first satisfiable (the final check
        // then greys it honestly). The NOTs are read with the musts taken
        // (R2-F1), so `(#a OR #b) AND #c AND NOT (#a AND #c)` takes #b.
        let negations = conjuncts.filter { if case .not = $0 { true } else { false } }
        func keepsNegations(_ option: RuleTerm) -> Bool {
            withMusts {
                take(option)
                return negations.allSatisfy { freshNoteMatches($0) != false }
            }
        }
        /// An atoms-only any-of group (tags and the star) is met by the note
        /// the plan makes with every must taken — through the subtree
        /// (`freshNoteMatches`, `ruleSQL`'s own test), never by exact id alone.
        /// The walk without the decisions reads it as it stood before them: an
        /// option planned so far, by exact id.
        func groupMet(_ options: [RuleTerm]) -> Bool {
            guard readsAhead else {
                return options.contains {
                    switch $0 {
                    case .star: star
                    case .tag(let id): tagIDs.contains(id)
                    default: false
                    }
                }
            }
            return withMusts { freshNoteMatches(.or(options)) == true }
        }
        /// The atoms-only any-of groups among `terms` (the ones the positive
        /// walk picks for; a group with a NOT option waits for the plan).
        func atomGroups(_ terms: ArraySlice<RuleTerm>) -> [[RuleTerm]] {
            terms.compactMap {
                guard case .or(let options) = $0, !options.isEmpty,
                      options.allSatisfy({ if case .tag = $0 { true } else if case .star = $0 { true } else { false } })
                else { return nil }
                return options
            }
        }
        /// `option`, taken, meets the any-of `group` (with every must taken,
        /// through the subtree).
        func meets(_ option: RuleTerm, _ group: [RuleTerm]) -> Bool {
            withMusts {
                take(option)
                return freshNoteMatches(.or(group)) == true
            }
        }
        // THE PICK (ladder round 2, R2-F1 piece 2b; round 3, R3-F1): the
        // option that meets the most LATER groups not yet met, so they then
        // add nothing. The candidates are this group's options that keep the
        // NOTs AND every pending later group's options that keep the NOTs and,
        // taken, meet THIS group — both directions of the subtree: a child
        // meets its parent's term but a parent never meets its child's, so
        // where a later group holds a child of this group's option
        // (`(#a OR #b) AND (#b/x OR #c)` — an any-of lane over child tags of
        // the gathering's options) no option of this group meets it, and the
        // later group's child, taken here, meets both: `[b/x]`, never
        // `[a, b/x]`. Counting what each candidate meets (not taking the first
        // that meets one) is what carries a chain: parent · child · grandchild
        // plans the grandchild alone, which meets all three. Ties go to this
        // group's own options in their order, then the later groups' in rule
        // order; with nothing shared, this group's first keeper, as before;
        // with no keeper of its own and none borrowed, its first satisfiable.
        // Greedy, not a minimum (P-1085-R2-2) — `outcome`'s belt holds what
        // greed can cost. The walk
        // without the decisions takes the first keeper.
        func choose(_ options: [RuleTerm], before later: [[RuleTerm]] = []) -> RuleTerm? {
            let keeping = options.filter { satisfiable($0) && keepsNegations($0) }
            guard readsAhead else { return keeping.first ?? options.first(where: satisfiable) }
            let pending = later.filter { !groupMet($0) }
            let borrowed = pending.joined().filter { satisfiable($0) && keepsNegations($0) && meets($0, options) }
            var best: (option: RuleTerm, met: Int)?
            for option in keeping + borrowed {
                let met = pending.filter { meets(option, $0) }.count
                if met > (best?.met ?? 0) { best = (option, met) }
            }
            return best?.option ?? keeping.first ?? options.first(where: satisfiable)
        }

        // The positive walk: what the note must wear. NOT conjuncts, and
        // any-of groups with a NOT option, wait for the plan (VX-250 (3)).
        var deferredGroups: [[RuleTerm]] = []
        for (position, conjunct) in conjuncts.enumerated() {
            // VX-249: a conjunct the note already meets by what it wears adds
            // nothing (never true for a fresh note).
            if alreadyMet(conjunct) { continue }
            switch conjunct {
            case .star:
                // VX-549: a door that can't star leaves it unmet — the final
                // check blocks, and `outcome` says whether the star was the gap.
                guard starrable else { continue }
                take(.star)
            case .tag(let id):
                guard tagIsLive(id) else { return .blocked(.deadTag(path: deadTagPath(id))) }
                take(.tag(id))
            case .or(let options):
                // An any-of group of ATOMS (tags and the star) and NOT
                // options only; an empty group, or one with a nested group
                // or a legacy term, is not something a mint can aim at.
                let aimable = options.allSatisfy {
                    switch $0 {
                    case .star, .tag, .not: true
                    default: false
                    }
                }
                guard aimable, !options.isEmpty else { return .blocked(.unreachableTerm) }
                if options.contains(where: { if case .not = $0 { true } else { false } }) {
                    deferredGroups.append(options)
                    continue
                }
                // Already met — by the plan or a must still to come, through
                // the SUBTREE (a child of an option meets the group), never by
                // exact id alone (R2-F1).
                if groupMet(options) { continue }
                guard let choice = choose(options, before: atomGroups(conjuncts[(position + 1)...])) else {
                    // Every option a dead tag: name the first, as R98 does.
                    if case .tag(let id) = options[0] {
                        return .blocked(.deadTag(path: deadTagPath(id)))
                    }
                    return .blocked(.unreachableTerm)
                }
                take(choice)
            case .legacyEntryDateFrom, .legacyEntryDateTo:
                return .blocked(.datedRule)
            case .legacyProfile:
                return .blocked(.kindRule)
            case .not:
                continue  // checked against the finished plan below
            case .and:
                return .blocked(.unreachableTerm)  // unreachable: flattened above
            }
        }
        // A deferred group the note already meets as planned (a NOT option
        // it vacuously satisfies) needs nothing; otherwise it takes its
        // first satisfiable positive option, as an atoms-only group does.
        for options in deferredGroups where freshNoteMatches(.or(options)) != true {
            guard let choice = choose(options) else {
                return .blocked(.unreachableTerm)
            }
            take(choice)
        }
        // The check: the note the plan makes matches EVERY conjunct — so a
        // NOT contradicting what the plan applies greys the door here, and a
        // door never shows enabled for a press the belt would refuse.
        for conjunct in conjuncts where freshNoteMatches(conjunct) != true {
            return .blocked(.unreachableTerm)
        }
        return .plan(Plan(tagIDs: tagIDs, star: star))
    }

    // MARK: - VX-596: the star only where it is the only way in

    /// **The MCP door's write new into a gathering** (VX-596 — her ruling
    /// 2026-10-27, "let's add the star over the wire, it might as well be
    /// included"; RB-1, PROVISIONAL — the VX-620 run record's BATCH 1 RECORD).
    /// The walk with the star FORBIDDEN first — VX-549's plan exactly: tags
    /// wherever tags can satisfy, an any-of group's TAG option taken where it has
    /// one — and ONLY where that walk blocks for want of a star
    /// (`.blocked(.needsStar)`: exactly the rules VX-549 refused) her door's own
    /// walk with the star allowed, so the note is born starred. `★ OR #a` takes
    /// #a (her door would star — the first satisfiable option); `#a AND ★` and
    /// `★` star; every other outcome is the star-forbidden walk's, unchanged.
    /// Stars are her visible list (the Starred section), so a
    /// client spends one only where nothing else gets the note in.
    ///
    /// `walk(starrable)` is the ONE planner over the same facts (a store-fed
    /// `Queries.gatheringMintOutcome`, or `outcome`) — never a second derivation.
    public static func starringOnlyWhereNeeded(
        _ walk: (_ starrable: Bool) throws -> Outcome
    ) rethrows -> Outcome {
        let tagsFirst = try walk(false)
        guard tagsFirst == .blocked(.needsStar) else { return tagsFirst }
        return try walk(true)
    }

    /// `starringOnlyWhereNeeded` over the rule ALONE (`grammarOutcome`'s
    /// facts) — the unit table's seam.
    static func wireGrammarOutcome(_ term: RuleTerm) -> Outcome {
        starringOnlyWhereNeeded { grammarOutcome(term, starrable: $0) }
    }

    // MARK: - VX-549: what TAGS alone can do (pure, on the rule grammar)

    /// The planner over the rule ALONE — every tag it names taken as live (the
    /// deliberate dead term `""` excepted: it matches nothing, forever), the
    /// gathering open — so the answer is a property of the GRAMMAR, stable
    /// while her tags come and go. The store-fed outcome (`Queries
    /// .gatheringMintOutcome`) is the act's authority; this is the faces'.
    static func grammarOutcome(_ term: RuleTerm, starrable: Bool) -> Outcome {
        outcome(archived: false, finished: false, rule: .rule(term), tagIsLive: { !$0.isEmpty },
                starrable: starrable)
    }

    /// **Can a new note be made to match this rule by TAGS alone?** (VX-549 —
    /// built for the MCP door's `write new` into a gathering while starring was
    /// not on the wire; since VX-596 the wire's first walk is this one, and the
    /// star rides only where it is false.) True when the ONE planner, forbidden
    /// the star, still makes a plan: tag terms are taken, an any-of group takes
    /// a tag option, and NOT
    /// terms count as tag-satisfiable — a fresh note meets `NOT #x` (and
    /// `NOT ★`) by not wearing it. False for a rule a star alone could satisfy
    /// AND for one nothing could (`#a AND NOT #a`, legacy terms) — see
    /// `needsStar` for the first.
    public static func tagsCanSatisfy(_ term: RuleTerm) -> Bool {
        if case .plan = grammarOutcome(term, starrable: false) { return true }
        return false
    }

    /// **Does this rule need a STAR to take a new note?** (VX-549 — built when
    /// only the author could star: her sitting's "refuses honestly … presents
    /// such a grant as read/suggest-shaped". VX-596 retired both — the wire's
    /// write new stars such a note now — and the grant sheet reads this fact for
    /// its one heads-up line, `MCPGrantPicker.starHeadsUp`.) True exactly when
    /// the planner, forbidden the star, blocks where the same planner with the
    /// star would plan
    /// (`.needsStar`): a star conjunct, an any-of group whose only satisfiable
    /// option is the star, a star the rule's NOTs leave as the only way in. nil
    /// (no rule) is false — a rule-less gathering assembles empty for every
    /// door alike.
    public static func needsStar(_ term: RuleTerm?) -> Bool {
        guard let term else { return false }
        return grammarOutcome(term, starrable: false) == .blocked(.needsStar)
    }
}
