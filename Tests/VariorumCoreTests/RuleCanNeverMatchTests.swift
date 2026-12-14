//
//  RuleCanNeverMatchTests.swift
//  VariorumCoreTests
//
//  VX-1323 (notes/plans/vx-1323/design.md D-1): `RuleGrammar.canNeverMatch`
//  and its honest twin `RuleGrammar.collects`. A deleted tag's term matches
//  no note; every other term is free. The sitting's table, the dead term,
//  the free star and legacy terms, nested groups, the twelve-term bound on
//  both sides, and a RANDOMIZED ORACLE: random small rule trees, each answer
//  compared with a truth table written here independently, over SQL's
//  three-valued letter (a legacy term may be unknown on a note), so the
//  oracle states what a note can really do and the function's two-valued
//  search is checked against it.
//
//  VX-1295's confirm pin is `aRuleThatCannotCollectNeverPromisesTo`.
//

import Foundation
import Testing

@testable import VariorumCore

// MARK: - The oracle (independent of the code under test)

/// SQL's three-valued truth (`WHERE` keeps only `yes`).
private enum OracleTruth: CaseIterable {
    case yes, no, unknown

    static func and(_ values: [OracleTruth]) -> OracleTruth {
        if values.contains(.no) { return .no }
        return values.contains(.unknown) ? .unknown : .yes
    }

    static func or(_ values: [OracleTruth]) -> OracleTruth {
        if values.contains(.yes) { return .yes }
        return values.contains(.unknown) ? .unknown : .no
    }

    var negated: OracleTruth {
        switch self {
        case .yes: .no
        case .no: .yes
        case .unknown: .unknown
        }
    }
}

/// One leaf of a rule, as the oracle names it.
private enum OracleAtom: Hashable {
    case tag(String), star, profile(String), from(String), to(String)

    init?(_ term: RuleTerm) {
        switch term {
        case .tag(let id): self = .tag(id)
        case .star: self = .star
        case .legacyProfile(let value): self = .profile(value)
        case .legacyEntryDateFrom(let value): self = .from(value)
        case .legacyEntryDateTo(let value): self = .to(value)
        case .and, .or, .not: return nil
        }
    }
}

private func atoms(_ term: RuleTerm) -> [OracleAtom] {
    var found: [OracleAtom] = []
    func walk(_ term: RuleTerm) {
        switch term {
        case .and(let terms), .or(let terms): terms.forEach(walk)
        case .not(let inner): walk(inner)
        default: if let atom = OracleAtom(term), !found.contains(atom) { found.append(atom) }
        }
    }
    walk(term)
    return found
}

private func value(_ term: RuleTerm, _ assignment: [OracleAtom: OracleTruth]) -> OracleTruth {
    switch term {
    case .and(let terms): return OracleTruth.and(terms.map { value($0, assignment) })
    case .or(let terms): return OracleTruth.or(terms.map { value($0, assignment) })
    case .not(let inner): return value(inner, assignment).negated
    default: return assignment[OracleAtom(term)!]!
    }
}

/// Can SOME note match? A dead tag (`""` or one of `dead`) matches no note;
/// a live tag and the star are yes or no on a note; a legacy term is yes, no
/// or unknown (a note with no profile or no entry date). Every combination.
/// `forcing` pins one atom to yes on the note (the act just heard).
private func someNoteMatches(_ term: RuleTerm, dead: Set<String>, forcing: OracleAtom? = nil) -> Bool {
    let all = atoms(term)
    var choices: [(OracleAtom, [OracleTruth])] = []
    for atom in all {
        if atom == forcing {
            choices.append((atom, [.yes]))
            continue
        }
        switch atom {
        case .tag(let id): choices.append((atom, id.isEmpty || dead.contains(id) ? [.no] : [.yes, .no]))
        case .star: choices.append((atom, [.yes, .no]))
        case .profile, .from, .to: choices.append((atom, OracleTruth.allCases))
        }
    }
    func search(_ index: Int, _ assignment: [OracleAtom: OracleTruth]) -> Bool {
        guard index < choices.count else { return value(term, assignment) == .yes }
        let (atom, values) = choices[index]
        return values.contains { truth in
            var next = assignment
            next[atom] = truth
            return search(index + 1, next)
        }
    }
    return search(0, [:])
}

/// The oracle's `collects` (A-1323-2): the act a book hears is a tagging of
/// a live tag its rule names, or a starring where it has a star term; the
/// note then wears that tag (or the star), and the book seats it only if the
/// rule matches. So: some heard atom, pinned to yes on the note, leaves a
/// note that matches.
private func oracleCollects(_ term: RuleTerm, dead: Set<String>) -> Bool {
    let heard = atoms(term).filter { atom in
        switch atom {
        case .tag(let id): !id.isEmpty && !dead.contains(id)
        case .star: true
        default: false
        }
    }
    return heard.contains { someNoteMatches(term, dead: dead, forcing: $0) }
}

// MARK: - Random rules

private struct RuleDice {
    var generator: SeededGenerator
    static let leaves: [RuleTerm] = [
        .tag("walk"), .tag("garden"), .tag("hike"), .tag("rain"), .tag(""),
        .star, .legacyProfile("journal"), .legacyEntryDateFrom("2026-01-01"),
        .legacyEntryDateTo("2025-06-01"),
    ]

    mutating func roll(_ upper: Int) -> Int { Int.random(in: 0..<upper, using: &generator) }

    mutating func rule(depth: Int) -> RuleTerm {
        let pick = depth == 0 ? 0 : roll(5)
        switch pick {
        case 1: return .not(rule(depth: depth - 1))
        case 2, 3:
            let count = roll(4)  // empty groups too
            var terms: [RuleTerm] = []
            for _ in 0..<count { terms.append(rule(depth: depth - 1)) }
            return pick == 2 ? .and(terms) : .or(terms)
        default: return Self.leaves[roll(Self.leaves.count)]
        }
    }

    mutating func deadSet() -> Set<String> {
        Set(["walk", "garden", "hike", "rain"].filter { _ in roll(2) == 0 })
    }
}

// MARK: - The suite

@Suite("VX-1323 D-1 — a rule that can never match again, and one that still collects")
struct RuleCanNeverMatchTests {
    private static func dead(_ ids: String...) -> (String) -> Bool { { ids.contains($0) } }

    /// The sitting's table, with walk deleted: `walk` and `garden and walk`
    /// can never match; `garden or walk`, `garden and not walk` and `not
    /// walk` (every note) still can.
    @Test func theSittingsTable() {
        let walkDead = Self.dead("walk")
        #expect(RuleGrammar.canNeverMatch(.tag("walk"), isDead: walkDead))
        #expect(RuleGrammar.canNeverMatch(.and([.tag("garden"), .tag("walk")]), isDead: walkDead))
        #expect(!RuleGrammar.canNeverMatch(.or([.tag("garden"), .tag("walk")]), isDead: walkDead))
        #expect(!RuleGrammar.canNeverMatch(.and([.tag("garden"), .not(.tag("walk"))]), isDead: walkDead))
        #expect(!RuleGrammar.canNeverMatch(.not(.tag("walk")), isDead: walkDead), "it matches every note")
        // With nothing dead, every one of them can match.
        let none = Self.dead()
        for rule: RuleTerm in [.tag("walk"), .and([.tag("garden"), .tag("walk")]), .not(.tag("walk"))] {
            #expect(!RuleGrammar.canNeverMatch(rule, isDead: none), "\(rule)")
        }
    }

    /// The dead term `""` is dead whatever `isDead` says; the star and the
    /// legacy terms are free.
    @Test func theDeadTermIsDeadAndTheStarAndLegacyTermsAreFree() {
        let none = Self.dead()
        #expect(RuleGrammar.canNeverMatch(.tag(""), isDead: none))
        #expect(RuleGrammar.canNeverMatch(.and([.star, .tag("")]), isDead: none))
        #expect(!RuleGrammar.canNeverMatch(.or([.star, .tag("")]), isDead: none))
        #expect(!RuleGrammar.canNeverMatch(.star, isDead: none))
        #expect(!RuleGrammar.canNeverMatch(.not(.star), isDead: none))
        #expect(!RuleGrammar.canNeverMatch(.legacyProfile("journal"), isDead: none))
        #expect(!RuleGrammar.canNeverMatch(
            .and([.legacyEntryDateFrom("2026-01-01"), .legacyEntryDateTo("2025-01-01")]), isDead: none),
                "two legacy terms are independent: an empty date range is kept (the sound direction)")
        #expect(RuleGrammar.canNeverMatch(.and([.star, .not(.star)]), isDead: none), "one free term, both ways")
        #expect(RuleGrammar.canNeverMatch(.and([.legacyProfile("j"), .not(.legacyProfile("j"))]), isDead: none))
        #expect(!RuleGrammar.canNeverMatch(.and([.legacyProfile("j"), .not(.legacyProfile("k"))]), isDead: none))
    }

    /// Nested groups, and the evaluator's letter for empty ones (an empty
    /// `and` is every note, an empty `or` none).
    @Test func nestedGroupsAndEmptyOnes() {
        let gardenDead = Self.dead("garden")
        let walkDead = Self.dead("walk")
        let rule: RuleTerm = .and([.or([.tag("walk"), .tag("garden")]), .not(.tag("garden"))])
        #expect(!RuleGrammar.canNeverMatch(rule, isDead: Self.dead()), "walk without garden matches")
        #expect(!RuleGrammar.canNeverMatch(rule, isDead: gardenDead), "walk alone matches")
        #expect(RuleGrammar.canNeverMatch(rule, isDead: walkDead), "garden and not garden")
        #expect(RuleGrammar.canNeverMatch(.or([]), isDead: Self.dead()))
        #expect(!RuleGrammar.canNeverMatch(.and([]), isDead: Self.dead()))
        #expect(RuleGrammar.canNeverMatch(.not(.and([])), isDead: Self.dead()))
        #expect(RuleGrammar.canNeverMatch(.and([.or([]), .star]), isDead: Self.dead()))
        #expect(!RuleGrammar.canNeverMatch(.or([.and([]), .tag("walk")]), isDead: walkDead))
        #expect(RuleGrammar.canNeverMatch(
            .or([.and([.tag("walk"), .star]), .and([.tag("garden"), .not(.tag("garden"))])]), isDead: walkDead))
    }

    /// The bound on both sides: twelve distinct free terms are decided
    /// exactly; thirteen are kept unless the constants already decided.
    @Test func theTwelveTermBoundOnBothSides() {
        let none = Self.dead()
        func contradiction(_ count: Int) -> RuleTerm {
            .and((1...count).map { RuleTerm.tag("t\($0)") } + [.not(.tag("t1"))])
        }
        #expect(RuleGrammar.canNeverMatchFreeTermBound == 12)
        #expect(RuleGrammar.canNeverMatch(contradiction(12), isDead: none), "twelve: decided exactly")
        #expect(!RuleGrammar.canNeverMatch(contradiction(13), isDead: none), "thirteen: kept")
        // A constant answer is final past the bound.
        let thirteenAndADeadTag: RuleTerm = .and((1...13).map { RuleTerm.tag("t\($0)") } + [.tag("gone")])
        #expect(RuleGrammar.canNeverMatch(thirteenAndADeadTag, isDead: Self.dead("gone")))
        // The bound counts the RESIDUE's free terms: the folded-away arm's
        // thirteen do not count.
        let residue: RuleTerm = .or([thirteenAndADeadTag, .and([.tag("a"), .not(.tag("a"))])])
        #expect(RuleGrammar.canNeverMatch(residue, isDead: Self.dead("gone")))
        // A repeated term is one free term.
        let repeated: RuleTerm = .and((1...30).map { _ in RuleTerm.tag("t1") } + [.not(.tag("t1"))])
        #expect(RuleGrammar.canNeverMatch(repeated, isDead: none))
    }

    /// Random rules over four tags (each dead or live at random), the dead
    /// term, the star and three legacy terms, nested up to four deep with
    /// empty groups: every answer equals the independent truth table.
    @Test(arguments: [1, 2, 3, 1323] as [UInt64])
    func theRandomizedOracleAgrees(seed: UInt64) {
        var dice = RuleDice(generator: SeededGenerator(seed: seed))
        var neverMatching = 0
        for _ in 0..<1500 {
            let rule = dice.rule(depth: 4)
            let dead = dice.deadSet()
            let isDead: (String) -> Bool = { dead.contains($0) }
            let expected = !someNoteMatches(rule, dead: dead)
            #expect(RuleGrammar.canNeverMatch(rule, isDead: isDead) == expected, "\(rule) dead: \(dead.sorted())")
            #expect(RuleGrammar.collects(rule, isDead: isDead) == oracleCollects(rule, dead: dead),
                    "\(rule) dead: \(dead.sorted())")
            if expected { neverMatching += 1 }
        }
        #expect(neverMatching > 100 && neverMatching < 1400, "the dice reach both answers: \(neverMatching)")
    }

    /// **VX-1295's confirm pin.** A rule made only of deleted tags, or one
    /// that needs a deleted tag together with another, cannot collect, so
    /// nothing may promise that new matches keep joining; one that can still
    /// match through a live term does collect.
    ///
    /// RED ON OLD by behavioural revert: `collects` answering the predicate
    /// the doors read before it, `hearsApplyingActs(term)` — the first two
    /// expectations fail (a dead id still counts as heard).
    @Test func aRuleThatCannotCollectNeverPromisesTo() {
        let walkDead = Self.dead("walk")
        #expect(!RuleGrammar.collects(RuleTerm.tag("walk"), isDead: walkDead), "a rule whose only tag is dead")
        #expect(!RuleGrammar.collects(.and([.tag("garden"), .tag("walk")]), isDead: walkDead),
                "garden and walk, walk dead")
        #expect(RuleGrammar.collects(.or([.tag("walk"), .star]), isDead: walkDead), "walk or star, walk dead")
        #expect(RuleGrammar.collects(RuleTerm.tag("garden"), isDead: walkDead))
        #expect(!RuleGrammar.collects(nil, isDead: walkDead), "no rule collects nothing")
        #expect(!RuleGrammar.collects(.legacyProfile("journal"), isDead: walkDead), "a legacy rule hears no act")
        #expect(!RuleGrammar.collects(RuleTerm.tag(""), isDead: walkDead))
        #expect(!RuleGrammar.collects(.and([.star, .not(.star)]), isDead: walkDead), "heard, but never matches")
    }

    /// **A-1323-2 — `collects` meets its own name.** A rule collects only
    /// when an act it HEARS (a tagging of a live tag it names, a starring
    /// where it has a star term), read as true, leaves it able to match. A
    /// rule made only of exclusions hears only the act that makes it false.
    ///
    /// RED ON OLD by behavioural revert: `collects` answering "names a live
    /// tag or the star, and is not `canNeverMatch`" — `not walk` and `not
    /// star` collect.
    @Test func aRuleMadeOnlyOfExclusionsDoesNotCollect() {
        let none = Self.dead()
        let walkDead = Self.dead("walk")
        #expect(!RuleGrammar.collects(.not(.tag("walk")), isDead: none), "not walk: its one act makes it false")
        #expect(!RuleGrammar.collects(.not(.star), isDead: none), "not star: likewise")
        #expect(RuleGrammar.collects(.and([.tag("garden"), .not(.tag("walk"))]), isDead: none),
                "garden and not walk: a tagging of garden can seat")
        #expect(RuleGrammar.collects(.or([.tag("walk"), .star]), isDead: walkDead), "walk or star, walk dead")
        #expect(RuleGrammar.collects(.or([.not(.tag("walk")), .tag("garden")]), isDead: none), "not walk or garden")
        #expect(!RuleGrammar.collects(.and([.not(.tag("walk")), .not(.tag("garden"))]), isDead: none))
        #expect(!RuleGrammar.collects(.and([.tag("garden"), .not(.tag("garden"))]), isDead: none))
        #expect(RuleGrammar.collects(.or([.not(.tag("walk")), .star]), isDead: none), "the starring is heard")
    }

    /// The bound: each heard term's residue is searched exactly up to twelve
    /// distinct free terms; past that `collects` answers true.
    @Test func collectsPastTheBoundAnswersTrue() {
        let none = Self.dead()
        func contradiction(_ count: Int) -> RuleTerm {
            .and((1...count).map { RuleTerm.tag("t\($0)") } + [.not(.tag("t1"))])
        }
        // Holding any t_k true leaves `count - 1` free terms.
        #expect(!RuleGrammar.collects(contradiction(13), isDead: none), "twelve left: decided exactly, never true")
        #expect(RuleGrammar.collects(contradiction(14), isDead: none), "thirteen left: past the bound, kept")
    }

    /// `hearsApplyingActs` keeps its meaning: it reads ids, never liveness.
    @Test func hearsApplyingActsStillReadsIdsNotLiveness() {
        #expect(RuleGrammar.hearsApplyingActs(RuleTerm.tag("walk")), "a dead tag's id is still an id")
        #expect(RuleGrammar.hearsApplyingActs(.and([.tag("garden"), .tag("walk")])))
        #expect(!RuleGrammar.hearsApplyingActs(RuleTerm.tag("")))
    }
}
