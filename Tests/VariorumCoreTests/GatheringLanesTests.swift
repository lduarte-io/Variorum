import Foundation
import Testing
@testable import VariorumCore

// VX-1037 — the pure lanes layer (`Domain/GatheringLanes`): the canonical
// value, a lane's name on screen, first-lane-wins with its "also", and the
// pure evaluator on the grammar's edges (it must say what the assembly's SQL
// says, so the planner can ask where a planned note would file).
@Suite("Lanes — the pure layer (VX-1037)")
struct GatheringLanesTests {
    private let stamp = Date(timeIntervalSince1970: 1_782_864_000)

    private func tag(_ id: String, _ path: String, wing: String = "", dead: Bool = false) -> VariorumCore.Tag {
        VariorumCore.Tag(id: id, name: String(path.split(separator: "/").last ?? ""), path: path, wingId: wing,
            createdAt: stamp, updatedAt: stamp, deletedAt: dead ? stamp : nil)
    }

    // MARK: - The canonical value

    @Test func theValueRoundTripsCanonicallyAndNoLanesIsTheColumnsAbsence() throws {
        let lanes = [
            GatheringLanes.Lane(name: "first thing", rule: .tag("a")),
            GatheringLanes.Lane(rule: .and([.tag("b"), .not(.tag("c"))])),
        ]
        let json = try #require(try GatheringLanes.encode(lanes))
        #expect(json == #"[{"name":"first thing","rule":{"tag":"a"}},{"rule":{"and":[{"tag":"b"},{"not":{"tag":"c"}}]}}]"#,
                "sorted keys, a nil name absent — stable bytes")
        #expect(GatheringLanes.read(json) == .lanes(lanes))
        #expect(try GatheringLanes.encode([]) == nil, "no lanes is NULL, never \"[]\"")
        #expect(GatheringLanes.read(nil) == .none)
        #expect(GatheringLanes.read("") == .none)
        #expect(GatheringLanes.read("[]") == .none, "an empty list stored by another writer reads as none")
    }

    @Test func aMalformedValueFailsClosedAsNoLanes() {
        for bad in [
            "not json", #"{"rule":{"tag":"a"}}"#, #"[{"name":"x"}]"#,
            #"[{"rule":{"tag":"a","star":true}}]"#, #"[{"rule":{"star":false}}]"#,
            #"[{"name":3,"rule":{"tag":"a"}}]"#,
        ] {
            #expect(GatheringLanes.read(bad) == .malformed, "\(bad)")
            #expect(GatheringLanes.decode(bad).isEmpty, "\(bad)")
        }
    }

    // MARK: - A lane's name

    @Test func aLaneIsCalledItsNameElseItsTagElseItsFirstAskedTagElseItsNumber() {
        let names = ["a": "monday", "b": "work"]
        func name(_ lane: GatheringLanes.Lane, _ index: Int = 0) -> String {
            GatheringLanes.displayName(lane, at: index) { names[$0] }
        }
        #expect(name(.init(name: "  Weekend  ", rule: .tag("a"))) == "Weekend")
        #expect(name(.init(name: "   ", rule: .tag("a"))) == "monday", "a blank name is none")
        #expect(name(.init(rule: .tag("a"))) == "monday", "a one-tag lane reads as its tag (L-1)")
        #expect(name(.init(rule: .tag("gone"))) == "(deleted tag)", "no row names it")
        let had = { (id: String) in id == "gone" ? "walk" : nil }
        #expect(GatheringLanes.displayName(.init(rule: .tag("gone")), at: 0, tagName: { names[$0] },
                                           deletedTagName: had) == "walk (deleted)",
                "a deleted tag: the name it had, marked (VX-1327)")
        #expect(GatheringLanes.displayName(.init(rule: .tag("gone")), at: 0, tagName: { names[$0] },
                                           deletedTagName: had, marksDeleted: false) == "walk",
                "the bind's chapter: plain (P-1323-D4)")
        #expect(GatheringLanes.displayName(.init(name: "walks", rule: .tag("gone")), at: 0, tagName: { names[$0] },
                                           deletedTagName: had) == "walks", "her name stands")
        #expect(name(.init(rule: .and([.not(.tag("a")), .tag("b")]))) == "work",
                "the first tag the rule ASKS for — a NOT's tag is never the name")
        #expect(name(.init(rule: .star), 2) == "Lane 3")
    }

    // MARK: - First lane wins

    @Test func aNoteFilesUnderTheFirstLaneItMatchesAndWearsTheLaterOnesAsAlso() {
        #expect(GatheringLanes.assignment(matches: [false, true, false, true, true])
                == .init(lane: 1, also: [3, 4]))
        #expect(GatheringLanes.assignment(matches: [true]) == .init(lane: 0, also: []))
        #expect(GatheringLanes.assignment(matches: [false, false]) == .unfiled)
        #expect(GatheringLanes.assignment(matches: []) == .unfiled)
    }

    // MARK: - The evaluator, on the grammar's edges (ruleSQL's semantics)

    @Test func theEvaluatorMatchesBySubtreeWithinTheTermTagsWing() {
        let video = tag("v", "video"), ideas = tag("vi", "video/ideas")
        let twin = tag("tw", "video/ideas", wing: "kitchen")
        let rules = ["v": video, "vi": ideas]
        let note = GatheringLanes.NoteFacts(worn: [ideas], ruleTags: rules)
        #expect(GatheringLanes.matches(.tag("v"), note: note), "a rule naming video is met by video/ideas")
        #expect(!GatheringLanes.matches(.tag("vi"), note: .init(worn: [video], ruleTags: rules)),
                "an ancestor never meets a child's term")
        #expect(!GatheringLanes.matches(.tag("v"), note: .init(worn: [twin], ruleTags: rules)),
                "another wing's same-path twin is another tag (R-13ia-1)")
    }

    @Test func aDeadOrMissingTermMatchesNothingAndItsNotHolds() {
        let a = tag("a", "a", dead: true)
        let note = GatheringLanes.NoteFacts(worn: [tag("a2", "a")], ruleTags: ["a": a])
        #expect(!GatheringLanes.matches(.tag("a"), note: note))
        #expect(!GatheringLanes.matches(.tag("missing"), note: note))
        #expect(!GatheringLanes.matches(.tag(""), note: note), "the deliberate dead term")
        #expect(GatheringLanes.matches(.not(.tag("a")), note: note))
    }

    @Test func theStarAndTheBooleansAndTheLegacyTermsReadAsSQLReadsThem() {
        let a = tag("a", "a"), b = tag("b", "b")
        let rules = ["a": a, "b": b]
        let plain = GatheringLanes.NoteFacts(worn: [a], ruleTags: rules)
        let starred = GatheringLanes.NoteFacts(worn: [a], ruleTags: rules, starred: true)
        #expect(!GatheringLanes.matches(.star, note: plain))
        #expect(GatheringLanes.matches(.star, note: starred))
        #expect(GatheringLanes.matches(.and([.tag("a"), .not(.tag("b"))]), note: plain))
        #expect(GatheringLanes.matches(.and([]), note: plain), "an empty all-of holds (ruleSQL's \"1\")")
        #expect(!GatheringLanes.matches(.or([]), note: plain), "an empty any-of fails (ruleSQL's \"0\")")
        // Legacy: a NULL column is UNKNOWN — neither the term nor its NOT matches.
        #expect(!GatheringLanes.matches(.legacyEntryDateFrom("2026-01-01"), note: plain))
        #expect(!GatheringLanes.matches(.not(.legacyEntryDateFrom("2026-01-01")), note: plain))
        let dated = GatheringLanes.NoteFacts(worn: [], ruleTags: [:], entryDate: "2026-03-01")
        #expect(GatheringLanes.matches(.legacyEntryDateFrom("2026-01-01"), note: dated))
        #expect(!GatheringLanes.matches(.legacyEntryDateTo("2026-01-01"), note: dated))
        let journal = GatheringLanes.NoteFacts(worn: [], ruleTags: [:], profile: "journal")
        #expect(GatheringLanes.matches(.legacyProfile("journal"), note: journal))
    }

    @Test func theAssignmentReadsThePureEvaluator() {
        let mon = tag("m", "monday"), thu = tag("t", "thursday")
        let lanes = [GatheringLanes.Lane(rule: .tag("m")), .init(rule: .tag("x")), .init(rule: .tag("t"))]
        let note = GatheringLanes.NoteFacts(worn: [mon, thu], ruleTags: ["m": mon, "t": thu])
        #expect(GatheringLanes.assignment(lanes, note: note) == .init(lane: 0, also: [2]))
        #expect(GatheringLanes.assignment(lanes, note: note.wearing([])) == .unfiled)
    }

    // MARK: - The colour family

    /// The twelve defaults, around the wheel: the six first shipped keep their
    /// names (their stored values must keep reading), six fill the gaps.
    @Test func theColourFamilyIsTwelveDefaultsAroundTheWheel() {
        #expect(TagColor.allCases.map(\.rawValue) == [
            "brick", "clay", "sand", "ochre", "moss", "sea",
            "lagoon", "slate", "cobalt", "iris", "plum", "rose",
        ])
        for shipped in ["sea", "clay", "ochre", "plum", "slate", "rose"] {
            #expect(TagColor(rawValue: shipped) != nil, "\(shipped) is a stored value in the wild")
        }
    }
}

/// VX-1150 — what `tag.color` holds, read once: a default's name or `#RRGGBB`.
@Suite("Tag colour — the stored value (VX-1150)")
struct TagColorChoiceTests {
    @Test func aDefaultsNameAndACustomHexBothRead() {
        #expect(TagColorChoice(stored: "ochre") == .token(.ochre))
        #expect(TagColorChoice(stored: "#3E8C77") == .custom(0x3E8C77))
        #expect(TagColorChoice(stored: "#3e8c77") == .custom(0x3E8C77), "the one hex rule's case-folding")
    }

    /// NULL, an unknown name and a malformed hex are NO colour, and the
    /// forms stay disjoint: a bare six digits is not a hex here (the `#` is
    /// the custom form's mark), and a name is never read as a colour value.
    @Test func everythingElseReadsAsNoColour() {
        for stored: String? in [nil, "", "teal", "Sea", "3E8C77", "#3E8C7", "#3E8C777", "##3E8C77",
                                "#GGGGGG", "rgb(1,2,3)", " sea"] {
            #expect(TagColorChoice(stored: stored) == nil, "\(String(describing: stored)) is no colour")
        }
    }

    /// The canonical stored form: a name as itself, a custom colour as `#`
    /// and six UPPERCASE digits — two devices that typed one colour two ways
    /// converge on one string. It reads back to itself.
    @Test func theStoredFormIsCanonicalAndRoundTrips() {
        #expect(TagColorChoice.token(.sea).stored == "sea")
        #expect(TagColorChoice.custom(0x3E8C77).stored == "#3E8C77")
        #expect(TagColorChoice.custom(0x00000A).stored == "#00000A")
        #expect(TagColorChoice.custom(0x3E8C77).hex == "3E8C77")
        #expect(TagColorChoice.token(.sea).hex == nil)
        for choice in TagColor.allCases.map(TagColorChoice.token) + [.custom(0), .custom(0xFFFFFF), .custom(0x12AB9F)] {
            #expect(TagColorChoice(stored: choice.stored) == choice)
        }
    }

    /// What she types: the one hex rule (`ThemeTint`) — a leading `#`,
    /// surrounding spaces and either case accepted; anything else nil.
    @Test func aTypedHexReadsByTheOneRule() {
        #expect(TagColorChoice(hex: "3e8c77") == .custom(0x3E8C77))
        #expect(TagColorChoice(hex: " #3E8C77 ") == .custom(0x3E8C77))
        for typed in ["", "sea", "#12345", "1234567", "zzzzzz", "#"] {
            #expect(TagColorChoice(hex: typed) == nil, "\(typed) is not a colour")
        }
    }

    @Test func onlyA24BitValueIsAColour() {
        #expect(TagColorChoice.custom(0xFFFFFF).isColour)
        #expect(!TagColorChoice.custom(0x1000000).isColour)
        #expect(TagColorChoice.token(.rose).isColour)
    }
}
