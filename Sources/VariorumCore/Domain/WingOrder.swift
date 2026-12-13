import Foundation

/// **Her order of the wings** — the switcher's list, ⌘L's sheet, ⌘1–⌘9, both
/// cycles, Settings ▸ Wings and the phone's wing list all read this one rule
/// (`notes/plans/vx-1086-execution-plan.md` §3, P-1086-A-2).
///
/// Home and the additional wings sort by `(position, id)` — the fractional-
/// index sort key every ordered row uses (AppSpec §6). An additional wing's
/// position is its `wing.position`; Home is virtual and has no row, so its
/// position is the synced `wing_home_position` key, and with none stored
/// (absent or malformed) Home is FIRST — so a store that never reordered
/// reads exactly as before: Home, then the wings in their row order.
public enum WingOrder {
    /// One wing in the order: Home (`""`, its position the stored key or nil)
    /// or an additional wing (its row's position).
    public struct Place: Equatable, Sendable {
        public let id: String
        public let position: String?

        public init(id: String, position: String?) {
            self.id = id
            self.position = position
        }
    }

    /// Where a wing is put: right before or right after another.
    public enum Placement: Equatable, Sendable {
        case before(String)
        case after(String)

        /// The wing the placement is relative to.
        public var target: String {
            switch self {
            case .before(let id), .after(let id): id
            }
        }
    }

    /// The order: Home and `wings` (the live additional wings) by
    /// `(position, id)`, Home's position `homePosition` — nil puts Home first.
    public static func ordered(wings: [Place], homePosition: String?) -> [Place] {
        let home = Place(id: "", position: homePosition)
        return ([home] + wings.filter { !$0.id.isEmpty }).sorted(by: precedes)
    }

    /// The order's ids (Home `""`).
    public static func orderedIDs(wings: [Place], homePosition: String?) -> [String] {
        ordered(wings: wings, homePosition: homePosition).map(\.id)
    }

    /// `(position, id)`, a missing position before every present one.
    static func precedes(_ a: Place, _ b: Place) -> Bool {
        switch (a.position, b.position) {
        case (nil, nil): return a.id < b.id
        case (nil, _): return true
        case (_, nil): return false
        case (let pa?, let pb?): return pa == pb ? a.id < b.id : pa < pb
        }
    }

    /// **A move, planned**: the moved wing's new position, and Home's key
    /// when the move needed Home's place and none was stored (written first,
    /// in the same transaction).
    public struct Plan: Equatable, Sendable {
        public let position: String
        public let homePosition: String?
    }

    /// **Plans moving `id` to `placement`.** nil when the move changes nothing
    /// (it is already there, or relative to itself) or names a wing not in the
    /// order. `mint(lower, upper)` returns a key strictly between its bounds
    /// (nil an open end) — the operation passes `FractionalIndex.between`.
    ///
    /// The neighbours bound the new key. Home with no stored place bounds
    /// nothing from below (it already sorts first); a move that puts a wing
    /// BEFORE it mints Home a key first, just under the wing after it. A
    /// neighbour key `between` would refuse (malformed in the store) bounds
    /// nothing; two neighbours tied on one key are bounded by the first key
    /// past the tie, so the new key is always strictly between its bounds.
    public static func plan(
        moving id: String, _ placement: Placement, wings: [Place], homePosition: String?,
        mint: (String?, String?) -> String
    ) -> Plan? {
        let order = ordered(wings: wings, homePosition: homePosition)
        guard id != placement.target, order.contains(where: { $0.id == id }) else { return nil }
        let rest = order.filter { $0.id != id }
        guard let target = rest.firstIndex(where: { $0.id == placement.target }) else { return nil }
        let gap: Int
        switch placement {
        case .before: gap = target
        case .after: gap = target + 1
        }
        var moved = rest.map(\.id)
        moved.insert(id, at: gap)
        guard moved != order.map(\.id) else { return nil }

        let lower = gap > 0 ? usable(rest[gap - 1].position) : nil
        var upper = gap < rest.count ? usable(rest[gap].position) : nil
        var homeKey: String?
        if gap < rest.count, rest[gap].id.isEmpty, upper == nil {
            // Before a Home that has no place yet: give Home one, just under
            // the wing after it, and go under that.
            let after = gap + 1 < rest.count ? usable(rest[gap + 1].position) : nil
            let key = mint(nil, after)
            homeKey = key
            upper = key
        }
        if let low = lower, let high = upper, !(low < high) {
            // A tie (or a bound out of order): the first key past `low`.
            upper = rest[gap...].compactMap { usable($0.position) }.first { $0 > low }
        }
        return Plan(position: mint(lower, upper), homePosition: homeKey)
    }

    /// A position `between` accepts as a bound, else none.
    private static func usable(_ key: String?) -> String? {
        guard let key, FractionalIndex.isValidKey(key) else { return nil }
        return key
    }
}
