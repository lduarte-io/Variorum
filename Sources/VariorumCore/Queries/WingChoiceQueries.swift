import Foundation
import GRDB

extension Queries {
    /// **The wing choices, whole** — the five synced keys in one statement
    /// (`WingChoices`; the `themeSettings` shape). Read tolerantly: an absent
    /// or malformed value reads as its default and nothing is rewritten.
    /// Deliberately its own read and not part of `ThemeSettings` — that is the
    /// look, which the phone keeps on the device.
    public static func wingChoices(_ db: Database) throws -> WingChoices {
        let keys = WingChoices.Key.all
        let marks = keys.map { _ in "?" }.joined(separator: ", ")
        let rows = try Row.fetchAll(
            db, sql: "SELECT key, value FROM setting WHERE key IN (\(marks))",
            arguments: StatementArguments(keys))
        var stored: [String: String] = [:]
        for row in rows {
            stored[row["key"] as String] = row["value"] as String
        }
        return WingChoices(stored: stored)
    }

    /// **The All Wings Library's span, as the store says it now** — Home and
    /// every live additional wing, less the wings switched out of all wings
    /// (`WingSpan.takingPart`; R-1036-36). Read inside the listing's own
    /// transaction, so a switch flipped on another device is the next read's
    /// answer. ∝ the wings.
    public static func allWingsSpan(_ db: Database) throws -> WingSpan {
        let ids = [""] + (try wings(db)).map(\.id)
        return .allWings(WingSpan.takingPart(orderedWingIDs: ids, choices: try wingChoices(db)))
    }
}
