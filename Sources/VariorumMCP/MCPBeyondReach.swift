import Foundation

/// **THE FIXED SCOPE WORDS** (R-825): every MCP answer is a pure function of
/// the client's reachable state — nothing on the wire varies with what the
/// client cannot reach.
///
/// An answer that lists the books an act touched names only the books this
/// client can READ, and says — in ONE fixed sentence, byte-identical whether
/// any book beyond its reach exists or not — that the list is scoped. Nothing
/// hidden is counted rather than named either: a count rides a subject the
/// client knows, so it would leak what the hidden books are about. Honesty by
/// humility: the client never claims totality, so it never
/// reports an act's consequences falsely, and nothing hidden crosses.
///
/// The key is ALWAYS present on the tools that carry it (never conditional —
/// a key that appears only when something is hidden is itself the oracle).
extension MCPWriteTools {
    /// The one key every book-listing answer carries.
    static let beyondReachKey = "beyond_reach"

    /// The one sentence (P-809-1).
    static let beyondReachWords = "Books beyond your reach, if any, are not listed."

    /// The same humility for an answer that COUNTS NOTES (`replace_tag` —
    /// R-812: hidden wearers untouched, unmentioned and uncounted), under the
    /// same always-present key; the sentence is P-809-1's family.
    static let beyondReachNotesWords = "Notes beyond your reach, if any, are not counted."

    /// `read_note`'s `with_lineage` answer (F-U1-1: a lineage far side beyond
    /// reach is absent, never a per-edge stub); the wording QUESTIONS #266.
    static let beyondReachLineageWords = "Lineage beyond your reach, if any, is not listed."

    /// `list_note_lineage`'s and `list_arrivals`' answers: a peer note, or a
    /// waiting one, beyond reach is simply absent; the sentence is P-809-1's
    /// family (QUESTIONS #266).
    static let beyondReachNotesListedWords = "Notes beyond your reach, if any, are not listed."

    /// `list_tags`' answer: a tag only a hidden note wears is absent, exactly as one
    /// nothing wears; the sentence is P-809-1's family.
    static let beyondReachTagsWords = "Tags worn only by notes beyond your reach, if any, are not listed."
}
