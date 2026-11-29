import Foundation

/// **MOVING A NOTE BETWEEN LANES — the planner** (VX-1037; the design record
/// §4d's four steps, confirmed by her R-1036-31 — "I do like the proposition of
/// removing the tags from the lane it was in and adding the tags of the lane it
/// was dragged into, as long as that's not the rule it was in the gathering
/// by" — with R-1036-32's ask replacing §4d's refusal, and L-6's edges). Pure:
/// the store-fed facts are `Queries.laneMoveOutcome`'s, the writes
/// `Operations.moveNoteToLane`'s; the faces light a drop target by asking this
/// same planner (§4d: "the drop lights only where the move can work"), and the
/// op re-asks it inside its transaction — ONE authority.
///
/// The move, one act:
/// 1. **ON** go the tags the destination lane's rule asks for that the note
///    lacks — the mint's planner (`GatheringMint.outcome`, the one authority
///    the collect and mint doors read), over the gathering's rule AND the
///    lane's (`RuleGrammar.conjoin` — L-7's composition), started from what the
///    note wears, never starring (`starrable: false`).
/// 2. **OFF** come the tags the lane it leaves matched on (that lane's
///    witnesses — `NotePlacingTags.placing`, the "other tags" switch's own
///    walk) — unless the destination's rule asks for them on the note as it
///    will stand, or taking one off would take the note out of the GATHERING
///    (L-6(b), verbatim: "removing the source's tags would take the note out of
///    the GATHERING → those tags stay"). Necessity, not naming: a tag the
///    gathering's rule merely NAMES still comes off when another tag keeps the
///    note in — else every move in a quick-path gathering (L-8: the gathering
///    gathers any of its lanes' tags) would refuse. Tried in tag-path order, so
///    the keep is deterministic.
/// 3. Nothing else is touched.
/// 4. **The belt:** where the planned note files (`GatheringLanes.assignment`,
///    the pure evaluator) must be the destination, else nothing is written and
///    the refusal names the lane that holds it.
///
/// **R-1036-32 — the destination leaves out a tag the note wears** (`#tuesday
/// AND NOT #done`, the note wearing `#done`): when step 1 cannot be met with
/// those tags worn, the plan is re-made without them and they ride
/// `requiresRemoving` — the op takes them off only when its `allowRemoving`
/// covers them (her Mac confirm's yes; the wire's `allow_removing`, R-1085-6),
/// else refuses naming them. A NOT the rule's other branch already satisfies
/// asks nothing.
///
/// **Star lanes** (§4d PROPOSED — PROVISIONAL): a lane whose rule mentions the
/// star is neither a source nor a destination — "the star means more than a
/// lane"; the move never stars or un-stars.
extension GatheringLanes {
    /// Where the note is dropped: a lane (by index, lane order) or the trailing
    /// unfiled group (L-9).
    public enum Destination: Hashable, Sendable {
        case lane(Int)
        case unfiled

        var laneIndex: Int? {
            if case .lane(let index) = self { return index }
            return nil
        }
    }

    /// What the move writes — tag ids, in the order they are applied/removed.
    public struct MovePlan: Equatable, Sendable {
        /// The lane the note files under now (nil = unfiled).
        public let from: Int?
        public let to: Destination
        /// Step 1 — applied through the one application road.
        public let add: [String]
        /// Step 2 — the source lane's tags that come off.
        public let remove: [String]
        /// R-1036-32 — the destination's left-out tags the note wears; off
        /// only when `allowRemoving` covers them.
        public let requiresRemoving: [String]

        public init(from: Int?, to: Destination, add: [String], remove: [String], requiresRemoving: [String]) {
            self.from = from
            self.to = to
            self.add = add
            self.remove = remove
            self.requiresRemoving = requiresRemoving
        }
    }

    /// Why a move cannot land — the door's greyed hover and the op's refusal,
    /// one home for the words (`GatheringMint.Blocker`'s precedent; the
    /// sentences PROVISIONAL, her copy pass). Lane names ride as drawn.
    public enum MoveBlocker: Equatable, Sendable {
        /// An archived gathering assembles empty everywhere (13i-e) — there is
        /// no lane to move within (PROVISIONAL, the brief's).
        case archived
        /// A legacy finished gathering.
        case finished
        /// The gathering carries no lane at that index (or none at all).
        case noSuchLane
        /// The note is not in the gathering's assembly.
        case notInGathering
        /// A lane that collects by the star (PROVISIONAL).
        case starLane(name: String)
        /// Step 1 — the destination's rule cannot be met by tagging; the
        /// mint planner's own blocker says why.
        case unmeetable(lane: String, GatheringMint.Blocker)
        /// Step 4 — the note would file under another lane (nil: unfiled).
        case filesElsewhere(lane: String?)
        /// Step 4's other half — the planned note would leave the gathering
        /// (a belt: step 2 keeps every tag the gathering needs).
        case leavesGathering

        public var reason: String {
            switch self {
            case .archived:
                "Archived \u{2014} unarchive it to move notes between lanes."
            case .finished:
                "Finished \u{2014} reopen it to move notes between lanes."
            case .noSuchLane:
                "That lane isn\u{2019}t there any more."
            case .notInGathering:
                "This note isn\u{2019}t in this gathering."
            case .starLane(let name):
                "\(name) collects by the star \u{2014} star or unstar the note instead."
            case .unmeetable(let lane, .deadTag(let path?)):
                "\(lane) needs #\(path), which no longer exists."
            case .unmeetable(let lane, .deadTag(nil)):
                "\(lane) needs a tag that no longer exists."
            case .unmeetable(let lane, .datedRule):
                "\(lane) collects by entry date \u{2014} a tag can\u{2019}t move a note there."
            case .unmeetable(let lane, .kindRule):
                "\(lane) collects a kind of note \u{2014} a tag can\u{2019}t move a note there."
            case .unmeetable(let lane, _):
                "\(lane)\u{2019}s rule can\u{2019}t be met by tagging."
            case .filesElsewhere(let lane?):
                "Not moved \u{2014} it would still file under \(lane)."
            case .filesElsewhere(nil):
                "Not moved \u{2014} it would be unfiled."
            case .leavesGathering:
                "Not moved \u{2014} it would leave this gathering."
            }
        }
    }

    public enum MoveOutcome: Equatable, Sendable {
        case plan(MovePlan)
        /// The note already files there — nothing to do.
        case alreadyThere
        case blocked(MoveBlocker)
    }

    /// **THE PLANNER.** `laneNames[i]` is lane i's `displayName`;
    /// `gatheringWing` is the wing the gathering is READ in and `tagWing` the
    /// wing a tag is read in — a rule's tag is satisfiable only when the two
    /// agree (the mint's road). The store-fed caller passes both through the
    /// dangling-wing rule (`Queries.effectiveWingID` — ladder round 1, Fa-F1:
    /// a gathering whose wing row is gone reads as Home's on every surface, so
    /// its Home tags are its own); the default reads a tag's stored wing.
    public static func planMove(
        archived: Bool, finished: Bool,
        gatheringRule: RuleTerm, lanes: [Lane], laneNames: [String],
        gatheringWing: String, tagWing: (Tag) -> String = { $0.wingId },
        note: NoteFacts, to destination: Destination
    ) -> MoveOutcome {
        if archived { return .blocked(.archived) }
        if finished { return .blocked(.finished) }
        if let index = destination.laneIndex, !lanes.indices.contains(index) {
            return .blocked(.noSuchLane)
        }
        func name(_ index: Int) -> String {
            laneNames.indices.contains(index) ? laneNames[index] : "Lane \(index + 1)"
        }
        guard matches(gatheringRule, note: note) else { return .blocked(.notInGathering) }
        let source = assignment(lanes, note: note).lane
        if source == destination.laneIndex { return .alreadyThere }
        if let source, RuleGrammar.referencesStar(lanes[source].rule) {
            return .blocked(.starLane(name: name(source)))
        }
        if let index = destination.laneIndex, RuleGrammar.referencesStar(lanes[index].rule) {
            return .blocked(.starLane(name: name(index)))
        }

        let ruleTags = note.ruleTags
        func byPath(_ a: Tag, _ b: Tag) -> Bool { (a.path, a.id) < (b.path, b.id) }

        // Step 1 (+ R-1036-32): what the destination needs, with the gathering's own rule.
        var add: [String] = []
        var requiresRemoving: [Tag] = []
        if let index = destination.laneIndex {
            let composed = RuleGrammar.conjoin(gatheringRule, lanes[index].rule)
            func plan(wearing worn: [Tag]) -> GatheringMint.Outcome {
                GatheringMint.outcome(
                    archived: false, finished: false, rule: .rule(composed),
                    tagIsLive: { id in
                        ruleTags[id].map { $0.deletedAt == nil && tagWing($0) == gatheringWing } ?? false
                    },
                    deadTagPath: { ruleTags[$0]?.path },
                    tagCovers: { ruleTag, planned in
                        guard let root = ruleTags[ruleTag], let tag = ruleTags[planned] else { return false }
                        return tag.path == root.path || tag.path.hasPrefix(root.path + "/")
                    },
                    noteWears: { !NotePlacingTags.matching($0, worn: worn, ruleTags: ruleTags).isEmpty },
                    noteStarred: note.starred,
                    noteMeetsLegacy: note.legacy,
                    starrable: false)
            }
            switch plan(wearing: note.worn) {
            case .plan(let p):
                add = p.tagIDs
            case .blocked(let blocker):
                let excluded = RuleGrammar.negativeTagIDs(of: lanes[index].rule)
                    .flatMap { NotePlacingTags.matching($0, worn: note.worn, ruleTags: ruleTags) }
                var seen: Set<String> = []
                let leftOut = excluded.filter { seen.insert($0.id).inserted }.sorted(by: byPath)
                guard !leftOut.isEmpty,
                      case .plan(let p) = plan(wearing: note.worn.filter { !seen.contains($0.id) })
                else { return .blocked(.unmeetable(lane: name(index), blocker)) }
                add = p.tagIDs
                requiresRemoving = leftOut
            }
        }
        let leftOutIDs = Set(requiresRemoving.map(\.id))
        var standing = note.worn.filter { !leftOutIDs.contains($0.id) }
        for id in add where !standing.contains(where: { $0.id == id }) {
            if let tag = ruleTags[id] { standing.append(tag) }
        }

        // Step 2: off come the source lane's tags the destination and the gathering do not need.
        var remove: [String] = []
        if let source {
            let witnesses = NotePlacingTags.placing(
                rules: [lanes[source].rule], worn: note.worn, ruleTags: ruleTags)
            let kept: Set<String> = destination.laneIndex.map {
                NotePlacingTags.placing(rules: [lanes[$0].rule], worn: standing, ruleTags: ruleTags)
            } ?? []
            let candidates = note.worn
                .filter { witnesses.contains($0.id) && !kept.contains($0.id) && !leftOutIDs.contains($0.id) }
                .sorted(by: byPath)
            for tag in candidates {
                let without = standing.filter { $0.id != tag.id }
                guard matches(gatheringRule, note: note.wearing(without)) else { continue }
                standing = without
                remove.append(tag.id)
            }
        }

        // Step 4: where the planned note files.
        let planned = note.wearing(standing)
        guard matches(gatheringRule, note: planned) else { return .blocked(.leavesGathering) }
        let after = assignment(lanes, note: planned).lane
        guard after == destination.laneIndex else {
            return .blocked(.filesElsewhere(lane: after.map(name)))
        }
        return .plan(MovePlan(
            from: source, to: destination, add: add, remove: remove,
            requiresRemoving: requiresRemoving.map(\.id)))
    }
}
