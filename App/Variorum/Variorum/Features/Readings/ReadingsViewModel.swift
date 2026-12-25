//
//  ReadingsViewModel.swift
//  Variorum
//
//  The readings list's actions: create and rename books and gatherings,
//  sort field and direction, and curated membership add/remove/reorder —
//  every action exactly one operation; assembly is the core's. Deleting a
//  book is `BookStateDoors`' (the one confirm door).
//

import Foundation
import GRDB // AsyncValueObservation iteration
import Observation
import VariorumCore

@MainActor
@Observable
final class ReadingsViewModel {
    @ObservationIgnored private let session: AppSession

    private(set) var readings: [Reading] = []
    private(set) var lastError: String?
    /// Manage Notes…'s add door's ownership CHOICE —
    /// the one shared road; the sheet presents it.
    @ObservationIgnored let membershipDoors: MembershipDoors

    init(session: AppSession) {
        self.session = session
        self.membershipDoors = MembershipDoors(session: session)
    }

    func start() async {
        // The CURRENT WING's books (a book never spans wings).
        do {
            for try await value in session.database.observeReadings(
                wingID: session.wing.currentID) {
                readings = value
            }
        } catch is CancellationError {
        } catch {
            lastError = String(describing: error)
        }
    }

    /// Internal so tests drive the listing deterministically.
    func adopt(_ new: [Reading]) {
        readings = new
    }

    @discardableResult
    func create(
        name: String, kind: ReadingKind, profile: String? = nil,
        sortField: SortField = .manual, sortDir: SortDirection = .asc,
        // nil = the CURRENT wing (every door mints where she is).
        querySpec: String? = nil, wingId: String? = nil,
        // The Bookcase's CONTEXT MINT: the solo'd shelf the new book lands
        // on; nil = unshelved (every other door).
        shelfId: String? = nil,
        // VX-1037: a gathering born with its lanes — in the mint's own
        // transaction. `[]` everywhere else.
        lanes: [GatheringLanes.Lane] = []
    ) async -> String? {
        let wingId = wingId ?? session.wing.currentID
        do {
            let reading = try await session.runner.run { ops in
                // The duplicate-name guard (of the wing it mints in —
                // VX-816), INSIDE the runner closure with the mint. Runner
                // bodies are synchronous, so no other door's write can land
                // between the read and the insert; the only surviving race is
                // the cross-device one, deliberately tolerated.
                try ops.assertBookNameIsFree(name, inWing: wingId)
                // A gathering is minted WITH its rule (R-13ic-4) — the op
                // refuses a rule-less one; the shelf's mint sheet
                // (`MintGatheringSheet`) drafts the rule inline and keeps
                // Create disabled until it has a term.
                return try ops.createReading(
                    name: name, kind: kind, profile: profile,
                    sortField: sortField, sortDir: sortDir, querySpec: querySpec,
                    wingId: wingId, shelfId: shelfId, lanes: lanes)
            }
            lastError = nil
            return reading.id
        } catch {
            lastError = Self.message(error)
            return nil
        }
    }

    func rename(_ id: String, to name: String) async {
        // `excluding` is this book's own row — renaming a book to the
        // name it already has, or only changing its casing, is not a
        // collision with itself.
        await run { ops in
            try ops.assertBookNameIsFree(name, excluding: id)
            try ops.renameReading(id, name: name)
        }
    }

    // No delete here: Delete Book's one road is
    // `BookStateDoors.open(.deleteBook)` (the three-arm confirm: gathering ·
    // plain · owned two-choice); a second road beside the one confirm door
    // would fork the brains.

    func setSort(_ id: String, field: SortField, direction: SortDirection) async {
        await run { ops in try ops.setReadingSort(id, field: field, direction: direction) }
    }

    // No rule write here: the rule's one face is `RuleEditorModel`, writing
    // the v2 grammar through `setReadingQuerySpec`.

    // MARK: - Curated membership

    /// Through the one membership road: an ownership refusal OPENS the
    /// choice sheet (P-2); any other speaks here.
    func addPost(_ postID: String, to readingID: String) async {
        do {
            try await membershipDoors.addOrOffer(postID, to: readingID)
            lastError = nil
        } catch {
            lastError = Self.message(error)
        }
    }

    func removePost(_ postID: String, from readingID: String) async {
        await run { ops in try ops.removePostFromReading(postID, from: readingID) }
    }

    /// Reorder by one step in MANUAL order: the neighbor comes from the
    /// current assembly (position order), the move is the existing op.
    /// Inside the note's own PIN RUN (VX-803) — the boundary between the
    /// pinned notes and the rest is an edge (`runMove`, the one rule the Book
    /// Panel's moves read).
    func movePost(_ postID: String, in readingID: String, up: Bool) async {
        do {
            let entries = try await session.database.read { [readingID] db in
                try Queries.assembleReading(db, readingID: readingID)
            }
            guard let target = BookStructureModel.runMove(postID, up: up, in: entries)
            else { return }
            try await session.runner.run { ops in
                try ops.reorderReadingPost(postID, in: readingID, to: target)
            }
            lastError = nil
        } catch {
            lastError = Self.message(error)
        }
    }

    private func run(_ body: @escaping @Sendable (Operations) throws -> Void) async {
        do {
            try await session.runner.run(body)
            lastError = nil
        } catch {
            lastError = Self.message(error)
        }
    }

    /// The books' words for a refusal, then the Mac's, then the shared table's
    /// on the Mac's roads. A case none of them words ends in the table's pinned
    /// last resort, "Refused: ‹case›" (`VM62MacRefusalWordsPinTests`); a door
    /// that must never show a case's name asks `plainWords`.
    static func message(_ error: Error) -> String {
        // A failure that is no operations refusal speaks the Mac's words for
        // it, else the Mac's plain sentence, its detail to the log — never the
        // error's text on a face (VX-1196).
        guard let op = error as? OperationError else {
            return OpsRefusalCopy.macPlainWords(for: error)
        }
        return bookWords(op)
            ?? OpsRefusalCopy.macWords(for: op) ?? OpsRefusalCopy.message(for: op, roads: .mac)
    }

    /// **The same words, never a case's name**: the Bookcase's and the book
    /// page's own acts. The books' words first, then `macPlainWords`, which
    /// ends in the Mac's plain sentence.
    static func plainWords(_ error: Error) -> String {
        if let op = error as? OperationError, let words = bookWords(op) { return words }
        return OpsRefusalCopy.macPlainWords(for: error)
    }

    /// What the books' own faces say, nil where they have no sentence.
    private static func bookWords(_ op: OperationError) -> String? {
        switch op {
        case .lockedReading:
            // This generic arm knows no book,
            // so it names BOTH true roads — a finished book reopens, a SEALED
            // one unseals (Reopen refuses there, R-13ic-3). Sites that hold
            // the book speak one road through `BookStateCopy.refusal`.
            return "This book is finished \u{2014} reopen it first; if it\u{2019}s sealed, unseal it."
        case .alreadyInReading:
            return "That note is already in this book."
        case .readingAtCapacity:
            return "This book is at its note limit."
        case .wrongReadingKind(_, let expected):
            // Two directions, two sentences: `expected: .gathering` is the
            // BIND door's refusal (a book asked to bind), the other the
            // hand-shaped list's.
            return expected == .gathering
                ? "That's already a book — only a gathering binds into one."
                : "Only hand-shaped (curated) books hold a note list you pick by hand."
        case .postNotInReading:
            return "That note isn't in this book."
        // From the ONE copy home (this function is what the shelf's
        // create/rename AND the navigator's rename both speak;
        // `OpsRefusalCopy` reads the same sentence).
        case .duplicateBookName(let existing):
            return BookNameCopy.refusal(existing: existing)
        case .gatheringRequiresRule:
            return OpsRefusalCopy.message(for: op)
        default:
            return nil
        }
    }
}
