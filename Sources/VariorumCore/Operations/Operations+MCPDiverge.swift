import Foundation
import GRDB

// HER DIVERGE FOR THIS BOOK on the wire (`notes/plans/vx-1168-execution-plan.md`,
// A-1168-9): her door's body (`writeDiverge`) behind the caller's guard, and her
// door's own undo halves (`revertDiverge`, `reapplyDiverge`) under the client's
// label. Who may act is the server's per-call rule (`MCPWriteTools+Diverge`).
extension Operations {
    /// What `divergePostForReadingForClient` landed: her diverge's result, and
    /// the chapter the copy now sits in — read inside the act's transaction,
    /// and only while it names a live chapter of the book (a dangling pointer
    /// reads as unsectioned, AppSpec §7).
    public struct MCPDivergence: Equatable, Sendable {
        public let diverge: DivergeResult
        public let sectionID: String?
    }

    /// **`diverge_note_for_book`'s act — her Diverge for This Book**: the
    /// caller's guard FIRST inside the act's own transaction, then her body
    /// whole (the copy in the original's exact slot, chapter and pin; the
    /// original out of this book alone; a gathering, a finished or sealed book
    /// and a non-member refusing in her op's own errors), then ONE entry under
    /// `undoLabel` whose inverse and redo are her door's.
    @discardableResult
    public func divergePostForReadingForClient(
        _ postID: String, in readingID: String, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPDivergence {
        let landed: MCPDivergence = try database.write { db in
            try guardian?(db)
            let result = try writeDiverge(db, postID, in: readingID)
            let section = try String.fetchOne(
                db,
                sql: """
                    SELECT rs.id FROM reading_post rp
                    JOIN reading_section rs ON rs.id = rp.section_id AND rs.reading_id = rp.reading_id
                      AND rs.deleted_at IS NULL
                    WHERE rp.id = ?
                    """,
                arguments: [result.copyMembershipID])
            return MCPDivergence(diverge: result, sectionID: section)
        }
        registerDivergeEntry(landed.diverge, label: undoLabel)
        return landed
    }
}
