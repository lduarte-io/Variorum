import Dependencies
import Foundation
import Testing
@testable import VariorumCore

// VX-1088 — the wing choices' pure rules (`Domain/WingChoices`,
// `Domain/WingOrder`, `Domain/WingColor`; `notes/plans/vx-1086-execution-plan.md`
// §3, P-1086-A-1…A-3). Reading is tolerant and never rewrites; writing is
// canonical; her order sorts Home and the additional wings by (position, id)
// with Home first while it has no place; a wing with no chosen colour wears
// its default.

@Suite("VX-1088 — the wing choices' rules")
struct WingChoicesRulesTests {
    // MARK: - The five keys, read

    @Test func aStoreWithNoChoicesReadsAsTheDefaults() {
        let choices = WingChoices(stored: [:])
        #expect(choices == WingChoices())
        #expect(choices.starredScope == .wing, "Starred lists this wing's stars")
        #expect(choices.takesPartInAll("") && choices.takesPartInAll("w-any"), "every wing takes part")
        #expect(choices.showsInAllStarred("") && choices.showsInAllStarred("w-any"))
        #expect(choices.chosenColor(of: "") == nil && choices.chosenColor(of: "w-any") == nil)
        #expect(choices.homePosition == nil, "Home is first")
    }

    @Test func aMalformedOrUnknownValueReadsAsTheDefault() {
        let choices = WingChoices(stored: [
            WingChoices.Key.starredScope: "everything",
            WingChoices.Key.outOfAll: "not json",
            WingChoices.Key.outOfStarred: "{\"a\":\"b\"}",
            WingChoices.Key.colors: "[\"sea\"]",
            WingChoices.Key.homePosition: "U0",
        ])
        #expect(choices == WingChoices(), "each key falls back to its own default")
        #expect(WingChoices.homePosition("") == nil)
        #expect(WingChoices.homePosition("a b") == nil, "a key holds base-62 digits only")
        #expect(WingChoices.homePosition("U7") == "U7")
        #expect(WingChoices.ids("[1, 2]").isEmpty, "an array of non-strings reads as none")
    }

    @Test func theStoredValuesRead() {
        let choices = WingChoices(stored: [
            WingChoices.Key.starredScope: "all",
            WingChoices.Key.outOfAll: "[\"\",\"w-b\"]",
            WingChoices.Key.outOfStarred: "[\"w-b\",\"w-b\"]",
            WingChoices.Key.colors: "{\"\":\"plum\",\"w-b\":\"#3E8C77\",\"w-c\":\"teal\"}",
            WingChoices.Key.homePosition: "V",
        ])
        #expect(choices.starredScope == .all)
        #expect(!choices.takesPartInAll("") && !choices.takesPartInAll("w-b") && choices.takesPartInAll("w-c"))
        #expect(!choices.showsInAllStarred("w-b") && choices.showsInAllStarred(""))
        #expect(choices.chosenColor(of: "") == .token(.plum))
        #expect(choices.chosenColor(of: "w-b") == .custom(0x3E8C77))
        #expect(choices.chosenColor(of: "w-c") == nil, "an unreadable colour reads as none")
        #expect(choices.storedColors["w-c"] == "teal", "…and is kept as it stands")
        #expect(choices.homePosition == "V")
    }

    // MARK: - The five keys, written

    @Test func theIdArraysAreWrittenSortedAndDeduped() {
        #expect(WingChoices.serialize(ids: ["w-b", "", "w-a"]) == "[\"\",\"w-a\",\"w-b\"]")
        #expect(WingChoices.serialize(ids: []) == "[]")
        #expect(WingChoices.ids(WingChoices.serialize(ids: ["", "w-a"])) == ["", "w-a"], "round-trips")
    }

    @Test func theColourObjectIsWrittenWithSortedKeysAndCanonicalColours() {
        let written = WingChoices.serialize(colors: ["w-b": "#3e8c77", "": "sea", "w-a": "teal"])
        #expect(written == "{\"\":\"sea\",\"w-a\":\"teal\",\"w-b\":\"#3E8C77\"}",
                "keys sorted, a hex in TagColorChoice.stored's form, an unreadable value as it stands")
        #expect(WingChoices.serialize(colors: [:]) == "{}")
        #expect(WingChoices.serialize(colors: ["w-a": TagColorChoice.custom(0x00AA11).stored])
                    == "{\"w-a\":\"#00AA11\"}")
    }

    @Test func eachKeysDefaultHasACanonicalForm() {
        #expect(WingChoices.canonicalDefault(for: WingChoices.Key.starredScope) == "wing")
        #expect(WingChoices.canonicalDefault(for: WingChoices.Key.outOfAll) == "[]")
        #expect(WingChoices.canonicalDefault(for: WingChoices.Key.outOfStarred) == "[]")
        #expect(WingChoices.canonicalDefault(for: WingChoices.Key.colors) == "{}")
        #expect(WingChoices.canonicalDefault(for: WingChoices.Key.homePosition) == nil)
        #expect(WingChoices.Key.all.count == 5)
    }

    // MARK: - The order

    private static func places(_ pairs: [(String, String)]) -> [WingOrder.Place] {
        pairs.map { WingOrder.Place(id: $0.0, position: $0.1) }
    }

    @Test func withNoPlaceStoredHomeIsFirstThenTheWingsByPositionAndID() {
        let wings = Self.places([("w-b", "V"), ("w-a", "U"), ("w-c", "W")])
        #expect(WingOrder.orderedIDs(wings: wings, homePosition: nil) == ["", "w-a", "w-b", "w-c"])
    }

    @Test func equalPositionsFallBackToTheID() {
        let wings = Self.places([("w-z", "U"), ("w-a", "U"), ("w-m", "T")])
        #expect(WingOrder.orderedIDs(wings: wings, homePosition: nil) == ["", "w-m", "w-a", "w-z"])
        #expect(WingOrder.orderedIDs(wings: wings, homePosition: "U") == ["w-m", "", "w-a", "w-z"],
                "Home's id is the empty string, so it leads a tie it is part of")
    }

    @Test func homesStoredPlaceSortsItAmongTheWings() {
        let wings = Self.places([("w-a", "U"), ("w-b", "W")])
        #expect(WingOrder.orderedIDs(wings: wings, homePosition: "V") == ["w-a", "", "w-b"])
        #expect(WingOrder.orderedIDs(wings: wings, homePosition: "X") == ["w-a", "w-b", ""])
    }

    /// A deterministic minter for the plans: `FractionalIndex.between` under
    /// a seeded generator.
    private static func mint(_ lower: String?, _ upper: String?) -> String {
        var rng: any RandomNumberGenerator & Sendable = SeededGenerator(seed: 7)
        return FractionalIndex.between(lower, upper, using: &rng)
    }

    /// Applies a plan to the places, as the operation writes it.
    private static func applied(
        _ plan: WingOrder.Plan, moving id: String, wings: [WingOrder.Place], home: String?
    ) -> (wings: [WingOrder.Place], home: String?) {
        var home = plan.homePosition ?? home
        var wings = wings
        if id.isEmpty {
            home = plan.position
        } else if let index = wings.firstIndex(where: { $0.id == id }) {
            wings[index] = WingOrder.Place(id: id, position: plan.position)
        }
        return (wings, home)
    }

    private static func move(
        _ id: String, _ placement: WingOrder.Placement, wings: [WingOrder.Place], home: String?
    ) -> [String]? {
        guard let plan = WingOrder.plan(moving: id, placement, wings: wings, homePosition: home, mint: mint)
        else { return nil }
        let after = applied(plan, moving: id, wings: wings, home: home)
        return WingOrder.orderedIDs(wings: after.wings, homePosition: after.home)
    }

    @Test func aMovePlacesTheWingWhereItWasPut() {
        let wings = Self.places([("w-a", "U"), ("w-b", "V"), ("w-c", "W")])
        #expect(Self.move("w-c", .before("w-a"), wings: wings, home: nil) == ["", "w-c", "w-a", "w-b"])
        #expect(Self.move("w-a", .after("w-c"), wings: wings, home: nil) == ["", "w-b", "w-c", "w-a"])
        #expect(Self.move("w-b", .after("w-a"), wings: wings, home: nil) == nil, "already there")
        #expect(Self.move("w-b", .before("w-c"), wings: wings, home: nil) == nil, "already there")
        #expect(Self.move("w-b", .before("w-b"), wings: wings, home: nil) == nil, "relative to itself")
        #expect(Self.move("w-x", .before("w-a"), wings: wings, home: nil) == nil, "not in the order")
        #expect(Self.move("w-a", .before("w-x"), wings: wings, home: nil) == nil, "no such target")
    }

    @Test func homeMovesToTheMiddleAndToTheEnd() {
        let wings = Self.places([("w-a", "U"), ("w-b", "V")])
        #expect(Self.move("", .after("w-a"), wings: wings, home: nil) == ["w-a", "", "w-b"])
        #expect(Self.move("", .after("w-b"), wings: wings, home: nil) == ["w-a", "w-b", ""])
        let plan = WingOrder.plan(moving: "", .after("w-b"), wings: wings, homePosition: nil, mint: Self.mint)
        #expect(plan?.homePosition == nil, "Home's own move is its key; nothing else is minted")
    }

    @Test func aWingPutBeforeAHomeWithNoPlaceGivesHomeAPlaceFirst() throws {
        let wings = Self.places([("w-a", "U"), ("w-b", "V")])
        let plan = try #require(WingOrder.plan(
            moving: "w-b", .before(""), wings: wings, homePosition: nil, mint: Self.mint))
        let home = try #require(plan.homePosition, "Home's place is minted in the same plan")
        #expect(home < "U" && plan.position < home)
        #expect(Self.move("w-b", .before(""), wings: wings, home: nil) == ["w-b", "", "w-a"])
        // A wing put right AFTER a Home with no place needs none: Home still
        // sorts first.
        let after = try #require(WingOrder.plan(
            moving: "w-b", .after(""), wings: wings, homePosition: nil, mint: Self.mint))
        #expect(after.homePosition == nil)
        #expect(Self.move("w-b", .after(""), wings: wings, home: nil) == ["", "w-b", "w-a"])
    }

    @Test func twoWingsSwappedRoundTrip() {
        var wings = Self.places([("w-a", "U"), ("w-b", "V")])
        var home: String? = nil
        let steps: [(String, WingOrder.Placement, [String])] = [
            ("w-b", .before("w-a"), ["", "w-b", "w-a"]),
            ("w-a", .before("w-b"), ["", "w-a", "w-b"]),
        ]
        for (id, placement, expected) in steps {
            let plan = WingOrder.plan(moving: id, placement, wings: wings, homePosition: home, mint: Self.mint)
            let after = Self.applied(plan!, moving: id, wings: wings, home: home)
            wings = after.wings
            home = after.home
            #expect(WingOrder.orderedIDs(wings: wings, homePosition: home) == expected)
        }
    }

    /// `FractionalIndex.between` traps on a neighbour pair out of order or a
    /// malformed key, so the plan never hands it one: two wings tied on one
    /// key bound the new key from below only (it lands past the tie), and a
    /// malformed neighbour bounds nothing.
    @Test func aTiedOrMalformedNeighbourNeverReachesTheMintAsABound() throws {
        let tied = Self.places([("w-a", "U"), ("w-b", "U"), ("w-c", "W")])
        let plan = try #require(WingOrder.plan(
            moving: "w-c", .after("w-a"), wings: tied, homePosition: nil, mint: Self.mint))
        #expect(plan.position > "U", "past the tie")
        let bad = Self.places([("w-a", "U0"), ("w-b", "V")])
        #expect(WingOrder.plan(moving: "w-b", .before("w-a"), wings: bad, homePosition: nil, mint: Self.mint) != nil)
    }

    // MARK: - The colours

    @Test func homesDefaultIsSeaAndTheWingsFollowTheSequenceByCreation() {
        let stamp = Date(timeIntervalSince1970: 1_782_864_000)
        let wings = (0..<13).map { i in
            Wing(id: "w-\(String(format: "%02d", 12 - i))", name: "w\(i)", position: "U",
                 createdAt: stamp.addingTimeInterval(Double(i)), updatedAt: stamp)
        }
        let defaults = WingColor.defaults(of: wings)
        #expect(defaults[""] == .sea)
        #expect(defaults["w-12"] == .clay, "the earliest made is first, whatever its id")
        let firstEleven = wings.prefix(11).map { defaults[$0.id] }
        #expect(Set(firstEleven).count == 11, "the first eleven additional wings never share a colour")
        #expect(!firstEleven.contains(.sea), "…nor Home's")
        #expect(defaults[wings[11].id] == .sea, "the twelfth wraps onto sea")
        #expect(defaults[wings[12].id] == .clay, "and the thirteenth starts the sequence again")
        #expect(WingColor.sequence.count == 12 && Set(WingColor.sequence).count == 12)
    }

    @Test func aWingsColourIsItsChoiceElseItsDefaultAndAGoneWingIsHomes() {
        let stamp = Date(timeIntervalSince1970: 1_782_864_000)
        let wings = [
            Wing(id: "w-a", name: "a", position: "U", createdAt: stamp, updatedAt: stamp),
            Wing(id: "w-b", name: "b", position: "V", createdAt: stamp.addingTimeInterval(1), updatedAt: stamp),
        ]
        var choices = WingChoices()
        #expect(WingColor.color(of: "w-b", wings: wings, choices: choices) == .token(.ochre))
        choices.storedColors = ["w-b": "#3E8C77", "": "plum", "w-gone": "rose"]
        #expect(WingColor.color(of: "w-b", wings: wings, choices: choices) == .custom(0x3E8C77))
        #expect(WingColor.color(of: "", wings: wings, choices: choices) == .token(.plum))
        #expect(WingColor.color(of: "w-gone", wings: wings, choices: choices) == .token(.plum),
                "a wing that is gone reads as Home's")
        #expect(WingColor.colors(of: wings, choices: choices)
                    == ["": .token(.plum), "w-a": .token(.clay), "w-b": .custom(0x3E8C77)])
    }

    @Test func aValidKeyIsWhatBetweenAccepts() {
        #expect(FractionalIndex.isValidKey("U"))
        #expect(FractionalIndex.isValidKey("0z"))
        #expect(!FractionalIndex.isValidKey(""))
        #expect(!FractionalIndex.isValidKey("U0"), "a trailing zero")
        #expect(!FractionalIndex.isValidKey("U-"), "not base 62")
        #expect(!FractionalIndex.isValidKey("é"))
    }
}
