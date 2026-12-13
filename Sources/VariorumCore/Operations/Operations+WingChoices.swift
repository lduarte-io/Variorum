import Foundation
import GRDB

// THE WING CHOICES — Settings ▸ Wings' writes (`notes/plans/vx-1086-execution-plan.md`
// §3, P-1086-A-1 and A-2; the values and their reading are `Domain/WingChoices`,
// the order `Domain/WingOrder`).
//
// Every choice is one synced `setting` row written through `upsertSetting`,
// one transaction per act, no-op guarded on the canonical string (an absent
// key compares as its default's canonical form), so an unchanged value writes
// nothing and queues nothing. A reorder of an additional wing writes its
// `wing.position` instead (the existing synced column); Home's place is the
// `wing_home_position` key. Identity-level metadata (the wing ops'
// convention): no touch, no churn, no undo entry. A wing id that names no
// live wing refuses `wingNotFound` (`""` is Home and always live); a stored id
// that names no live wing is dropped whenever its key is written.
extension Operations {
    /// What Starred in the sidebar lists: this wing's stars, or every wing's.
    public func setStarredScope(_ scope: StarredScope) throws {
        try database.write { db in
            _ = try writeWingChoice(db, key: WingChoices.Key.starredScope, value: scope.rawValue)
        }
    }

    /// Whether a wing takes part in all-wings search and the All Wings
    /// Library (one switch decides both — R-1036-36).
    public func setWingTakesPartInAll(_ wingID: String, _ takesPart: Bool) throws {
        try database.write { db in
            try writeWingSwitch(db, key: WingChoices.Key.outOfAll, wingID: wingID, out: !takesPart)
        }
    }

    /// Whether a wing's stars show in all-wings Starred (R-1036-11).
    public func setWingShownInAllStarred(_ wingID: String, _ shown: Bool) throws {
        try database.write { db in
            try writeWingSwitch(db, key: WingChoices.Key.outOfStarred, wingID: wingID, out: !shown)
        }
    }

    /// A wing's colour — one of the twelve defaults or her own hex; nil
    /// returns the wing to its default. A custom value past 24 bits refuses
    /// `invalidTint` before the transaction (`setTagColor`'s rule: her door
    /// validates first and speaks).
    public func setWingColor(_ wingID: String, _ color: TagColorChoice?) throws {
        if let color, !color.isColour {
            throw OperationError.invalidTint(value: color.stored)
        }
        try database.write { db in
            try requireLiveWing(db, wingID)
            let live = try liveWingIDs(db)
            var colors = WingChoices.colorObject(try storedSetting(db, WingChoices.Key.colors))
                .filter { live.contains($0.key) }
            colors[wingID] = color?.stored
            _ = try writeWingChoice(
                db, key: WingChoices.Key.colors, value: WingChoices.serialize(colors: colors))
        }
    }

    /// **Puts a wing right before or right after another** in her order —
    /// the switcher's, ⌘L's, ⌘1–⌘9's and the cycles'. An additional wing's
    /// `wing.position` is written (`updated_at` stamped); Home's place is the
    /// `wing_home_position` key, and when the move puts a wing before a Home
    /// with no stored place, Home's key is written first in the same
    /// transaction. A move that changes nothing writes nothing.
    public func placeWing(_ wingID: String, _ placement: WingOrder.Placement) throws {
        try database.write { db in
            try requireLiveWing(db, wingID)
            try requireLiveWing(db, placement.target)
            let wings = try Queries.wings(db)
            let home = WingChoices.homePosition(try storedSetting(db, WingChoices.Key.homePosition))
            guard let plan = WingOrder.plan(
                moving: wingID, placement,
                wings: wings.map { WingOrder.Place(id: $0.id, position: $0.position) },
                homePosition: home,
                mint: { FractionalIndex.between($0, $1) })
            else { return }
            if let homeKey = plan.homePosition {
                try upsertSetting(db, key: WingChoices.Key.homePosition, value: homeKey)
            }
            if wingID.isEmpty {
                try upsertSetting(db, key: WingChoices.Key.homePosition, value: plan.position)
            } else {
                var wing = try liveWingRow(db, wingID)
                wing.position = plan.position
                wing.updatedAt = date.now
                try wing.update(db)
            }
        }
    }

    // MARK: - Inside a transaction

    /// **A wing that died leaves the choices** (`deleteWing`'s own
    /// transaction, after its tombstone): each id-holding key that holds an
    /// id naming no live wing is rewritten without it; a key that holds none
    /// is left as it is.
    func pruneWingChoices(_ db: Database) throws {
        let live = try liveWingIDs(db)
        for key in [WingChoices.Key.outOfAll, WingChoices.Key.outOfStarred] {
            guard let stored = try storedSetting(db, key) else { continue }
            let ids = WingChoices.ids(stored)
            guard !ids.isSubset(of: live) else { continue }
            _ = try writeWingChoice(db, key: key, value: WingChoices.serialize(ids: ids.intersection(live)))
        }
        if let stored = try storedSetting(db, WingChoices.Key.colors) {
            let colors = WingChoices.colorObject(stored)
            let kept = colors.filter { live.contains($0.key) }
            if kept.count != colors.count {
                _ = try writeWingChoice(
                    db, key: WingChoices.Key.colors, value: WingChoices.serialize(colors: kept))
            }
        }
    }

    /// One wing's switch in an id-holding key: the stored set, less every id
    /// naming no live wing, with this wing in (`out`) or not.
    private func writeWingSwitch(_ db: Database, key: String, wingID: String, out: Bool) throws {
        try requireLiveWing(db, wingID)
        let live = try liveWingIDs(db)
        var ids = WingChoices.ids(try storedSetting(db, key)).intersection(live)
        if out { ids.insert(wingID) } else { ids.remove(wingID) }
        _ = try writeWingChoice(db, key: key, value: WingChoices.serialize(ids: ids))
    }

    /// The one write: nothing when the canonical value is already what the
    /// key holds (an absent key holding its default). Returns whether it wrote.
    @discardableResult
    private func writeWingChoice(_ db: Database, key: String, value: String) throws -> Bool {
        let stored = try storedSetting(db, key) ?? WingChoices.canonicalDefault(for: key)
        guard stored != value else { return false }
        try upsertSetting(db, key: key, value: value)
        return true
    }

    private func storedSetting(_ db: Database, _ key: String) throws -> String? {
        try String.fetchOne(db, sql: "SELECT value FROM setting WHERE key = ?", arguments: [key])
    }

    /// Home and every live additional wing.
    private func liveWingIDs(_ db: Database) throws -> Set<String> {
        Set(try Queries.wings(db).map(\.id)).union([""])
    }

    /// Home, or a live additional wing; anything else refuses `wingNotFound`.
    private func requireLiveWing(_ db: Database, _ wingID: String) throws {
        guard !wingID.isEmpty else { return }
        _ = try liveWingRow(db, wingID)
    }
}
