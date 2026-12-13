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
}
