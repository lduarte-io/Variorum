import Foundation
import GRDB

extension Queries {
    /// **The shelf a book or gathering SITS ON, as the Bookcase reads it**:
    /// its pointer's shelf while that shelf is live and in the reading's own
    /// wing as surfaces read wings (a dangling wing pointer is Home's), else
    /// nil — unshelved, the dangling rule (`BookcaseOrdering.resolvedShelf`,
    /// the one home). ∝ one row.
    public static func resolvedShelf(_ db: Database, of reading: Reading) throws -> Shelf? {
        guard let shelfID = reading.shelfId,
              let shelf = try Shelf.fetchOne(db, key: shelfID),
              shelf.deletedAt == nil, try sameEffectiveWing(db, shelf.wingId, reading.wingId),
              BookcaseOrdering.resolvedShelf(of: reading, liveShelfIDs: [shelf.id]) != nil
        else { return nil }
        return shelf
    }

    /// **A shelf by its id while it is live** (nil: deleted, or naming
    /// nothing). ∝ one row.
    public static func liveShelf(_ db: Database, id: String) throws -> Shelf? {
        try Shelf.fetchOne(db, sql: "SELECT * FROM shelf WHERE id = ? AND deleted_at IS NULL", arguments: [id])
    }
}
