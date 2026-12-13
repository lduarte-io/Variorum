import Foundation

/// **How many wings a Library read looks in** — one wing (every shipped
/// scope: "nothing should cross wings") or the ALL WINGS LIBRARY's span, the
/// wings taking part (R-1036-22, R-1036-36; `notes/plans/vx-1086-execution-plan.md`
/// §3, P-1086-A-6). `''` is the virtual Home wing.
///
/// The span is a SCOPE, never a wing she stands in: it is not stored and the
/// app's standing wing does not move. A read handed `.allWings` also says,
/// on each row, the wing the row lives in as surfaces read it (a dangling
/// pointer is Home's — `Queries.effectiveWingID`), because every row of the
/// All Wings Library wears its wing's colour; a one-wing read's rows are all
/// that wing's and carry nothing new.
public struct WingSpan: Equatable, Hashable, Sendable {
    /// The wings, sorted and deduped (`''` is Home).
    public let wingIDs: [String]
    /// The All Wings Library's span — even when one wing takes part, or
    /// none: its rows still say their wing.
    public let isAllWings: Bool

    private init(wingIDs: [String], isAllWings: Bool) {
        self.wingIDs = wingIDs
        self.isAllWings = isAllWings
    }

    /// One wing — the shipped scope.
    public static func one(_ wingID: String) -> WingSpan {
        WingSpan(wingIDs: [wingID], isAllWings: false)
    }

    /// The All Wings Library over the wings taking part.
    public static func allWings(_ wingIDs: some Sequence<String>) -> WingSpan {
        WingSpan(wingIDs: Array(Set(wingIDs)).sorted(), isAllWings: true)
    }

    /// Home is in the span — and with it every row whose wing pointer
    /// dangles (the rule `Queries.wingScope` states).
    public var includesHome: Bool { wingIDs.contains("") }

    /// The one wing of a one-wing span; nil for the All Wings Library.
    public var singleWing: String? { isAllWings ? nil : wingIDs.first }

    /// **The wings taking part in the All Wings Library**, in her order
    /// (`orderedWingIDs` — `WingOrder`'s, Home placed): every wing not
    /// switched out of all wings (R-1036-36 — one switch decides both the
    /// all-wings search and the All Wings Library).
    public static func takingPart(orderedWingIDs: [String], choices: WingChoices) -> [String] {
        orderedWingIDs.filter(choices.takesPartInAll)
    }
}
