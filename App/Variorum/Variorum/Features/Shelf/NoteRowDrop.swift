//
//  NoteRowDrop.swift
//  Variorum (Mac)
//
//  **Whether a note's row held over a book's row would act there** — the light
//  a Bookcase row draws under a note in flight. It lights where the drop puts
//  the note into the book, tags it for a gathering, or opens the choice an
//  owned book asks for, and stays dark where the hold can tell that the drop
//  would only refuse or change nothing (AppSpec §12's false-offer rule). A dark
//  row still takes the drop, so that the refusal is said.
//
//  The drop itself is `ShelfViewModel.addPost`, and this decides nothing it
//  does: it reads the same facts the operation refuses on (`addPostToReading`,
//  `collectPostIntoSmartReading`).
//

import Foundation
import GRDB
import VariorumCore

/// What a note in flight already is, read as the hold reaches a book's row.
nonisolated struct NoteStanding: Equatable, Sendable {
    let noteID: String
    /// The wing the note reads as (`Queries.effectiveWing`).
    let wingID: String
    let archived: Bool
    /// The books that hold it and the gatherings whose rule it already meets,
    /// shown there or not: a gathering may hide a note that an owned book holds.
    let alreadyIn: Set<String>
    /// The board's gatherings no note can be collected into: no rule, an
    /// unreadable one, or one that needs a deleted tag.
    let closedGatherings: Set<String>

    /// nil where the id names no live note. ∝ the note's own books and the
    /// gatherings' rules, each asked of this one note (and her stars, where a
    /// gathering hides).
    static func read(_ db: Database, noteID: String, boardWing: String) throws -> NoteStanding? {
        guard let header = try Queries.containerHeader(db, containerID: noteID), header.kind == .post,
              let wing = try Queries.effectiveWing(db, ofPost: noteID)
        else { return nil }
        let gatherings = try Queries.readings(db, wingID: boardWing).filter { $0.kind == .gathering }
        let closed = try gatherings.filter { gathering in
            switch try Queries.gatheringMintOutcome(db, reading: gathering) {
            case .blocked(.noRule), .blocked(.malformedRule), .blocked(.deadTag): true
            default: false
            }
        }
        // `readingsContaining` leaves out a gathering that hides the note.
        let hiding = try gatherings.filter { try Queries.hidesOwned(db, $0) }
        return NoteStanding(
            noteID: noteID, wingID: wing, archived: header.archived,
            alreadyIn: Set(try Queries.readingsContaining(db, postID: noteID).map(\.id))
                .union(try met(db, by: noteID, among: hiding)),
            closedGatherings: Set(closed.map(\.id)))
    }

    /// Those of `gatherings` whose rule the note meets, by the assembly's own
    /// predicate in its pure form (`GatheringLanes.matches`).
    private static func met(
        _ db: Database, by noteID: String, among gatherings: [Reading]
    ) throws -> [String] {
        guard !gatherings.isEmpty, let note = try Container.fetchOne(db, key: noteID) else { return [] }
        let worn = try Queries.postTags(db, postID: noteID)
        let starred = try Queries.starredNoteIDs(db).contains(noteID)
        return try gatherings.filter { gathering in
            guard case .rule(let rule) = try Queries.storedRule(db, gathering.querySpec) else { return false }
            let named = try Tag.fetchAll(db, keys: Array(RuleGrammar.tagIDs(of: rule)))
            return GatheringLanes.matches(rule, note: GatheringLanes.NoteFacts(
                worn: worn, ruleTags: Dictionary(named.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first }),
                starred: starred, profile: note.profile?.rawValue, entryDate: note.entryDate))
        }.map(\.id)
    }
}

nonisolated enum NoteRowDropRule {
    /// Lit where the drop acts or opens the choice sheet. Dark: a book of
    /// another wing, one that already holds or shows the note, a finished or
    /// sealed one, a book at its note cap, and a gathering that takes no
    /// archived note or whose rule can take no note at all. A gathering whose
    /// rule this one note cannot meet (a date, a kind, a "not" it wears) is not
    /// known during the hold: it lights, and the drop says why it refuses.
    static func lights(_ book: Queries.ShelfBook, boardWing: String, note: NoteStanding?) -> Bool {
        let reading = book.reading
        guard let note, note.wingID == boardWing, !note.alreadyIn.contains(reading.id), !reading.locked
        else { return false }
        if reading.kind == .gathering {
            return !note.archived && !note.closedGatherings.contains(reading.id)
        }
        return reading.maxPosts.map { book.postCount < $0 } ?? true
    }
}
