import Foundation

/// **What Starred in the sidebar lists** — this wing's stars, or every wing's.
/// Stored in `starred_scope` by its raw value; anything else reads `.wing`.
public enum StarredScope: String, CaseIterable, Equatable, Sendable {
    case wing
    case all
}

/// **The wing choices** — five synced `setting` keys holding ids, enums, hex
/// and position keys only, so `setting.value`'s PLAIN promise ("enum
/// semantics, no prose") holds: no key carries a wing's name
/// (`notes/plans/vx-1086-execution-plan.md` §3, P-1086-A-1).
///
/// Reading is TOLERANT and never rewrites: an absent key, a malformed value or
/// an unknown word reads as the default, and an id naming no live wing is
/// simply never asked about (every lookup is by a live wing's id). Writing is
/// CANONICAL — the id arrays sorted and deduped, the colour object's keys
/// sorted, a colour exactly as `TagColorChoice.stored` writes it — so two
/// devices that chose the same thing store the same bytes. Under sync each key
/// is one whole value, compare-and-set like any metadata row: of two devices
/// changing the same key offline, the change the server takes first wins whole
/// and the other device's is dropped (`notes/SyncSpec.md` §6) — so two devices
/// each flipping a different wing's switch offline keep only one of the flips.
public struct WingChoices: Equatable, Sendable {
    /// The five keys.
    public enum Key {
        /// `wing` · `all` — what Starred in the sidebar lists.
        public static let starredScope = "starred_scope"
        /// A JSON array of wing ids (`""` is Home): the wings switched OUT of
        /// all-wings search and the All Wings Library.
        public static let outOfAll = "wings_out_of_all"
        /// A JSON array of wing ids: the wings switched out of all-wings Starred.
        public static let outOfStarred = "wings_out_of_starred"
        /// A JSON object, wing id → a stored colour (`TagColorChoice.stored`).
        public static let colors = "wing_colors"
        /// Home's place in the order: a fractional-index key in
        /// `wing.position`'s own key space.
        public static let homePosition = "wing_home_position"

        /// All five, in one list — the read asks for exactly these.
        public static let all = [starredScope, outOfAll, outOfStarred, colors, homePosition]
    }

    /// What Starred lists. Absent or unknown: this wing's.
    public var starredScope: StarredScope = .wing
    /// The wings switched out of all-wings search and the All Wings Library,
    /// as stored (an id naming no live wing may stand here; it is never asked
    /// about, and it leaves at the next write of the key).
    public var outOfAll: Set<String> = []
    /// The wings switched out of all-wings Starred, as stored.
    public var outOfStarred: Set<String> = []
    /// The colours she chose, by wing id — every stored value, the readable
    /// and the unreadable alike (an unreadable one reads as no colour and is
    /// kept as it stands when another wing's colour is written).
    public var storedColors: [String: String] = [:]
    /// Home's place: a valid key, or nil (absent or malformed ⇒ Home first).
    public var homePosition: String?

    /// The defaults: Starred lists this wing, every wing takes part, no
    /// colour is chosen, Home is first.
    public init() {}

    /// The five keys as the `setting` table holds them (a key not in the
    /// dictionary is absent).
    public init(stored: [String: String]) {
        starredScope = Self.scope(stored[Key.starredScope])
        outOfAll = Self.ids(stored[Key.outOfAll])
        outOfStarred = Self.ids(stored[Key.outOfStarred])
        storedColors = Self.colorObject(stored[Key.colors])
        homePosition = Self.homePosition(stored[Key.homePosition])
    }

    // MARK: - What the faces ask

    /// Whether a wing takes part in all-wings search and the All Wings Library.
    public func takesPartInAll(_ wingID: String) -> Bool { !outOfAll.contains(wingID) }

    /// Whether a wing's stars show in all-wings Starred.
    public func showsInAllStarred(_ wingID: String) -> Bool { !outOfStarred.contains(wingID) }

    /// **Whether Starred in the sidebar shows a star** whose thing lives in
    /// `wing` (its effective wing) while she stands in `standing`
    /// (P-1086-A-9): the standing wing's always — a wing switched out of
    /// all-wings Starred still shows its own stars while she stands in it —
    /// and another wing's only while Starred shows all wings and that wing is
    /// not switched out.
    public func showsStar(inWing wing: String, standing: String) -> Bool {
        wing == standing || (starredScope == .all && showsInAllStarred(wing))
    }

    /// The colour she chose for a wing, read through the one rule
    /// (`TagColorChoice`); nil for none, or for a value this build cannot read.
    public func chosenColor(of wingID: String) -> TagColorChoice? {
        TagColorChoice(stored: storedColors[wingID])
    }

    // MARK: - Reading one key (tolerant; never rewrites)

    public static func scope(_ raw: String?) -> StarredScope {
        raw.flatMap(StarredScope.init(rawValue:)) ?? .wing
    }

    /// A JSON array of strings, as a set; anything else reads as empty.
    public static func ids(_ raw: String?) -> Set<String> {
        guard let data = raw?.data(using: .utf8),
              let array = try? JSONDecoder().decode([String].self, from: data)
        else { return [] }
        return Set(array)
    }

    /// A JSON object of strings; anything else reads as empty.
    public static func colorObject(_ raw: String?) -> [String: String] {
        guard let data = raw?.data(using: .utf8),
              let object = try? JSONDecoder().decode([String: String].self, from: data)
        else { return [:] }
        return object
    }

    /// A key `FractionalIndex` accepts, or nil.
    public static func homePosition(_ raw: String?) -> String? {
        guard let raw, FractionalIndex.isValidKey(raw) else { return nil }
        return raw
    }

    // MARK: - Writing one key (canonical)

    /// The id array: sorted, deduped.
    public static func serialize(ids: Set<String>) -> String {
        "[" + ids.sorted().map(quoted).joined(separator: ",") + "]"
    }

    /// The colour object: keys sorted; a readable colour in its canonical
    /// stored form, an unreadable value as it stands.
    public static func serialize(colors: [String: String]) -> String {
        let members = colors.keys.sorted().map { key in
            let value = colors[key] ?? ""
            return quoted(key) + ":" + quoted(TagColorChoice(stored: value)?.stored ?? value)
        }
        return "{" + members.joined(separator: ",") + "}"
    }

    /// What an absent key reads as, in its canonical written form — the
    /// no-op guard compares against it, so writing the default over an absent
    /// key writes nothing. Home's place has none (it is only ever written as
    /// a fresh key).
    public static func canonicalDefault(for key: String) -> String? {
        switch key {
        case Key.starredScope: StarredScope.wing.rawValue
        case Key.outOfAll, Key.outOfStarred: serialize(ids: [])
        case Key.colors: serialize(colors: [:])
        default: nil
        }
    }

    /// One JSON string literal. The order of members is this type's own
    /// (Swift's `<` on the keys), never the encoder's, so the bytes are the
    /// same on every build.
    private static func quoted(_ text: String) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.withoutEscapingSlashes]
        // Encoding one string cannot fail.
        let data = (try? encoder.encode(text)) ?? Data("\"\"".utf8)
        return String(decoding: data, as: UTF8.self)
    }
}
