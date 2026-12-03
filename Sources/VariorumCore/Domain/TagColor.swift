import Foundation

/// **A TAG'S COLOUR — the twelve defaults** (VX-1150). Data, never a literal:
/// `tag.color` stores a default's NAME, and the faces map each name to an ink
/// per appearance in the token layer (`TagColorInk` — the callout frame's
/// precedent: no literal colour exists outside it). The twelve sit around the
/// hue wheel in this order — the selector's two rows of six read it — and the
/// names and hues are PROVISIONAL (P-1151-B3-2,
/// `notes/plans/vx-1151-execution-plan.md`).
public enum TagColor: String, CaseIterable, Equatable, Sendable {
    case brick, clay, sand, ochre, moss, sea
    case lagoon, slate, cobalt, iris, plum, rose
}

/// **What `tag.color` holds, read once** (VX-1150): a default's name, or a
/// CUSTOM colour written `#RRGGBB` — the `#` followed by `ThemeTint`'s
/// canonical six uppercase digits. The `#` keeps the two forms disjoint
/// whatever a default is named. NULL, an unknown name and a malformed hex all
/// read as NO colour, and reading never rewrites the row (P-1151-B3-1) — an
/// older build's unknown value, or a newer one's, stays exactly as stored.
/// Every reader of the column goes through this type; sync, the cross-wing
/// adopt and the furniture fold copy the raw string and never interpret it.
public enum TagColorChoice: Hashable, Sendable {
    /// One of the twelve defaults.
    case token(TagColor)
    /// Her own colour, as 24-bit sRGB (`0xRRGGBB`).
    case custom(UInt32)

    /// The stored column, read: nil for NULL, an unknown name, or a hex that
    /// `ThemeTint` does not call a colour.
    public init?(stored: String?) {
        guard let stored else { return nil }
        if stored.hasPrefix("#") {
            guard let value = ThemeTint.value(stored) else { return nil }
            self = .custom(value)
        } else if let token = TagColor(rawValue: stored) {
            self = .token(token)
        } else {
            return nil
        }
    }

    /// What she typed into a hex field, read by the one hex rule
    /// (`ThemeTint` — a leading `#` and either case accepted): nil when it is
    /// not a colour.
    public init?(hex typed: String) {
        guard let value = ThemeTint.value(typed) else { return nil }
        self = .custom(value)
    }

    /// The canonical column value — the bytes the no-op guard compares and
    /// two devices converge on.
    public var stored: String {
        switch self {
        case .token(let token): token.rawValue
        case .custom(let value): "#" + Self.digits(value)
        }
    }

    /// A custom colour's six uppercase digits (no `#`); nil for a default.
    public var hex: String? {
        guard case .custom(let value) = self else { return nil }
        return Self.digits(value)
    }

    /// A custom value names a colour only within 24 bits; a default always
    /// does. The operation refuses anything else (`invalidTint`).
    public var isColour: Bool {
        guard case .custom(let value) = self else { return true }
        return value <= 0xFFFFFF
    }

    private static func digits(_ value: UInt32) -> String {
        String(format: "%06X", value)
    }
}
