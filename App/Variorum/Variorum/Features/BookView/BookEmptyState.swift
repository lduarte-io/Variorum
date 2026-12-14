//
//  BookEmptyState.swift
//  Variorum (Mac)
//
//  VX-45 (the VX-914 run, batch 3 — KnownIssues row 102's 13i-e member,
//  F-U2-3): THE book views' empty state, ONE home for its three faces —
//  Outline, Read ▸ Pages and Book (Index and Read ▸ Scroll draw none). An
//  ARCHIVED gathering assembles empty everywhere (R-13ie-3), and the generic
//  "This book has no notes yet." said nothing true of it; the Archived row
//  already says "gathering · shows nothing while archived". Folded in at the
//  orchestrator's ruling (a batch expansion of VX-611's kind-word class,
//  FLAGGED for her bundle): a LIVE gathering that matches nothing is not a
//  book with no notes either — it speaks its own kind. A book's line is
//  byte-for-byte the shipped one. PROVISIONAL wording, her bundle.
//
//  The VX-914 ladder's N2: the fold-in first said "No note matches this
//  gathering yet." — false when notes DO match the rule but the assembly
//  hides them (a gathering showing no owned notes, by its own toggle or the
//  global default, whose matches are all owned; or matches that are all
//  archived — the assembly reads only un-archived notes). The line says what
//  is true whenever the face draws it — the gathering shows nothing — and
//  claims nothing about why.
//

import SwiftUI
import VariorumCore

nonisolated enum BookEmptyStateCopy {
    /// A book with no member notes (the shipped line, unchanged).
    static let book = "This book has no notes yet."
    /// An archived gathering — it shows nothing while archived.
    static let archivedGathering =
        "This gathering is archived, so it shows nothing until you unarchive it."
    /// A live gathering that shows nothing (the fold-in) — its rule matching
    /// nothing, or every match hidden (owned notes it hides, archived notes);
    /// the line is true of all of them (the ladder's N2).
    static let gathering = "This gathering shows no notes yet."

    /// The line for the book on screen (nil — not read yet — is a book's).
    static func line(for reading: Reading?) -> String {
        guard let reading, reading.kind == .gathering else { return book }
        return reading.archivedAt != nil ? archivedGathering : gathering
    }

    /// The line with the gathering's rule standing: a live gathering a deleted
    /// tag has left unable to match says so (VX-1327), else `line(for:)`.
    static func line(for reading: Reading?, standing: Queries.RuleStanding) -> String {
        guard isDeadGathering(reading, standing) else { return line(for: reading) }
        return TagNameWords.gatheringNeverMatches(standing.deadTags)
    }

    /// A live, unarchived gathering a deleted tag has left unable to match
    /// (`RuleStanding.isLeftover`; a rule that could never match anyway is
    /// not one) — the empty state that draws Delete Gathering… beside its
    /// words.
    static func isDeadGathering(_ reading: Reading?, _ standing: Queries.RuleStanding) -> Bool {
        guard let reading, reading.kind == .gathering, reading.archivedAt == nil else { return false }
        return standing.isLeftover
    }

    /// **The gathering's lines that take room on the Outline** (drawn in the
    /// title block at the page's width, never the out-of-flow line under the
    /// controls row): a deleted tag's leftover gathering, and an archived one
    /// (P-1232-B5-3's line). No note can arrive under either while its line
    /// stands: a note comes only once the gathering is unarchived (by her, an
    /// AI client or sync) or its deleted tags return (an undo), and either
    /// redraws the page without the line — so the room moves nothing she reads.
    static func takesRoom(_ reading: Reading?, _ standing: Queries.RuleStanding) -> Bool {
        guard let reading, reading.kind == .gathering else { return false }
        return reading.archivedAt != nil || isDeadGathering(reading, standing)
    }

    /// **The empty line's stated limit on every face that draws it in flow**
    /// — the Outline's title block, List's row, Read ▸ Pages and Book (P-8: a
    /// line in chrome always carries one; in flow, more lines take room and
    /// cover nothing). The sentence names up to two whole tag paths and counts
    /// the rest, so its length is bounded only by her paths: in an 880-point
    /// window the real app lays the longest one out 234 to 324 points wide
    /// across the four faces and both voices, five lines on the Outline in
    /// Terminal, and seven at 155 points (`DeadGatheringFacesTests`'
    /// longest-sentence pins). Eight holds it down to about 150 points of
    /// column; under that, the bound itself cuts it.
    static let inFlowLineLimit = 8

    /// The door drawn there: the existing act, by its kind's verb, asking.
    static let deleteDoor = BookStateCopy.deleteDoorLabel(.gathering)
}

/// **The empty state, drawn** — the one line every book face shows when it
/// has no notes, and on a gathering a deleted tag has left unable to show
/// one, Delete Gathering… beside it: the existing act and its confirm
/// (VX-1327).
struct BookEmptyStateLine: View {
    let tokens: VoiceTokens
    let structure: BookStructureModel
    var font: Font? = nil
    var lines: Int = 1
    /// Which face draws it, for the DEBUG oracle's key.
    var face: String = ""
    #if DEBUG
    /// This line's own mark in the oracle: a record belongs to the line that
    /// wrote it, so a line never writes over or clears another line's.
    @State private var probeOwner = UUID()
    #endif

    var body: some View {
        let dead = BookEmptyStateCopy.isDeadGathering(structure.reading, structure.standing)
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            words
                .foregroundStyle(tokens.muted)
                .lineLimit(lines)
                .fixedSize(horizontal: false, vertical: true)
                #if DEBUG
                .onGeometryChange(for: CGSize.self) { $0.size } action: { shown in
                    BookEmptyStateProbe.record(key, owner: probeOwner, words: line, shown: shown)
                }
                // The same words with no line limit at the same width: a taller
                // twin means the drawn line is cut off.
                .background {
                    words.lineLimit(nil).fixedSize(horizontal: false, vertical: true).hidden()
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { whole in
                            BookEmptyStateProbe.record(key, owner: probeOwner, whole: whole)
                        }
                }
                #endif
            if dead, let readingID = structure.reading?.id {
                Button(tokens.chromeLabel(BookEmptyStateCopy.deleteDoor)) {
                    Task { await structure.stateDoors.open(.deleteBook, readingID: readingID) }
                }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                .lineLimit(1)
                .fixedSize()
                .help(BookStateCopy.deleteVerb(.gathering))
            }
        }
        .allowsHitTesting(dead)
        .bookStateConfirms(structure.stateDoors)
        #if DEBUG
        // The oracle holds a line only while it is on screen, and a line
        // leaving clears only its own record: when one draw site's line
        // replaces another's under the same key (the Outline's two sites as
        // the page's reading lands), the new line records before the old
        // line's last layout and its onDisappear.
        .onDisappear { BookEmptyStateProbe.release(key, owner: probeOwner) }
        #endif
    }

    private var line: String { BookEmptyStateCopy.line(for: structure.reading, standing: structure.standing) }

    /// The words, in the host's font unless one is given (each face kept its
    /// own).
    private var words: Text {
        let text = Text(BookEmptyStateCopy.line(for: structure.reading, standing: structure.standing))
        return font.map { text.font($0) } ?? text
    }

    #if DEBUG
    private var key: String { BookEmptyStateProbe.key(structure.readingID, face: face) }
    #endif
}

#if DEBUG
/// **What the empty state drew, as a test oracle**: its words, the size the
/// words were drawn at, and the height the same words need with no line limit
/// at that width — a cut-off line draws shorter than its whole. Keyed by book
/// and face, ONE RECORD PER LINE drawn there (`owner`, the line's own mark): a
/// line writes and clears only its own, because when one draw site's line
/// replaces another's under a key, the leaving line is laid out once more
/// with the new words (squeezed, measured) after the new line has recorded,
/// and leaves only then. DEBUG only.
enum BookEmptyStateProbe {
    struct Drawn: Equatable {
        var words = ""
        var shown = CGSize.zero
        var whole: CGFloat = 0
    }

    /// Each key's records, one per line, in the order the lines first wrote.
    private static var records: [String: [(owner: UUID, drawn: Drawn)]] = [:]

    static func key(_ readingID: String, face: String) -> String { readingID + "|" + face }

    /// **The lines standing under `key`**: the record of every line that has
    /// written there and not left, in the order they first wrote. One line is
    /// the line on screen; two is a hand-over caught midway (the new line has
    /// written, the old one has not left yet) or a page drawing two lines
    /// under one key, which a reader refuses rather than picks from.
    static func lines(_ key: String) -> [Drawn] {
        records[key]?.map { $0.drawn } ?? []
    }

    static func record(_ key: String, owner: UUID, words: String, shown: CGSize) {
        write(key, owner) {
            $0.words = words
            $0.shown = shown
        }
    }

    static func record(_ key: String, owner: UUID, whole: CGFloat) {
        write(key, owner) { $0.whole = whole }
    }

    /// Removes `owner`'s record only; every other line's stays.
    static func release(_ key: String, owner: UUID) {
        records[key]?.removeAll { $0.owner == owner }
        if records[key]?.isEmpty == true { records[key] = nil }
    }

    /// Forgets every record under `key`: a test's clean start before it mounts
    /// a page, since a line of an earlier mount that never reported leaving
    /// would otherwise still stand.
    static func forget(_ key: String) {
        records[key] = nil
    }

    /// `owner`'s own record, created on its first write.
    private static func write(_ key: String, _ owner: UUID, _ change: (inout Drawn) -> Void) {
        var list = records[key] ?? []
        if let index = list.firstIndex(where: { $0.owner == owner }) {
            change(&list[index].drawn)
        } else {
            var drawn = Drawn()
            change(&drawn)
            list.append((owner: owner, drawn: drawn))
        }
        records[key] = list
    }
}
#endif
