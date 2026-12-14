import Foundation

/// **A wing's colour** — the one resolution every face calls (the pane's
/// swatch, the switcher's dots, a star from another wing). Chosen the way a
/// tag's colour is: one of the twelve defaults or her own hex
/// (`TagColorChoice`), kept in the synced `wing_colors` setting. A wing with
/// no chosen colour wears a DEFAULT from the twelve (P-1086-A-3,
/// `notes/plans/vx-1086-execution-plan.md` §3): Home sea; an additional wing
/// by its rank among the live additional wings in creation order, through
/// `sequence`, wrapping — so the first eleven additional wings never share a
/// colour with each other or with Home.
public enum WingColor {
    /// Home's default.
    public static let home: TagColor = .sea

    /// The additional wings' defaults, by creation rank.
    public static let sequence: [TagColor] = [
        .clay, .ochre, .plum, .slate, .rose, .brick, .sand, .moss, .iris, .lagoon, .cobalt, .sea,
    ]

    /// The default for the additional wing at `rank` (0 = the earliest made).
    public static func defaultColor(rank: Int) -> TagColor {
        sequence[((rank % sequence.count) + sequence.count) % sequence.count]
    }

    /// Every live wing's default, by id — Home `""` included. `wings` are the
    /// live additional wings in any order; rank is by `(created_at, id)`.
    public static func defaults(of wings: [Wing]) -> [String: TagColor] {
        let byCreation = wings.filter { !$0.id.isEmpty }.sorted {
            $0.createdAt == $1.createdAt ? $0.id < $1.id : $0.createdAt < $1.createdAt
        }
        var out: [String: TagColor] = ["": home]
        for (rank, wing) in byCreation.enumerated() {
            out[wing.id] = defaultColor(rank: rank)
        }
        return out
    }

    /// **The colour a wing wears**: her chosen colour, else its default. An id
    /// naming no live wing reads as Home's (the dangling-wing rule — a wing
    /// pointer that names no live wing is Home's everywhere).
    public static func color(
        of wingID: String, wings: [Wing], choices: WingChoices
    ) -> TagColorChoice {
        let live = wings.contains { $0.id == wingID } ? wingID : ""
        if let chosen = choices.chosenColor(of: live) { return chosen }
        return .token(defaults(of: wings)[live] ?? home)
    }

    /// Every live wing's colour at once, by id (Home `""` included) — for a
    /// face that draws a row per wing.
    public static func colors(of wings: [Wing], choices: WingChoices) -> [String: TagColorChoice] {
        defaults(of: wings).reduce(into: [:]) { out, entry in
            out[entry.key] = choices.chosenColor(of: entry.key) ?? .token(entry.value)
        }
    }
}
