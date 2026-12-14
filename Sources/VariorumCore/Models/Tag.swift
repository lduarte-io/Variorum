import Foundation
import GRDB

/// Hierarchical, path-style tag. `path` (e.g. 'life/goals/2024') is the ONE
/// deliberate denormalization in the model — parent names copied downward;
/// `renameTag` (Phase 2) rewrites the subtree's paths in one transaction.
public struct Tag: VariorumRecord {
    public static let databaseTableName = "tag"

    public var id: String
    public var ownerId: String?
    public var parentId: String?
    public var name: String
    public var path: String
    public var createdAt: Date
    public var updatedAt: Date
    public var deletedAt: Date?
    public var syncVersion: Int
    /// The wing this tag belongs to (13i-a, v1_18 — R-13ia-1: the tag
    /// vocabulary is PER-WING; uniqueness is (wing_id, path) over live
    /// rows). '' = the virtual Home wing.
    public var wingId: String
    /// The tag's COLOUR (v1_39): a default's name or a custom `#RRGGBB`, read
    /// only through `Domain/TagColorChoice` (VX-1150). NULL = no colour; an
    /// unknown name or a malformed hex reads as NO colour.
    public var color: String?
    /// The tag a sync fold retired this row into (v1_40). NULL on a live tag
    /// and on a deleted one. Meaningful only on a dead row: a live row's
    /// pointer is never followed (notes/plans/vx-1186/design.md §2, F1).
    public var foldedInto: String?

    public init(
        id: String,
        ownerId: String? = nil,
        parentId: String? = nil,
        name: String,
        path: String,
        wingId: String = "",
        color: String? = nil,
        foldedInto: String? = nil,
        createdAt: Date,
        updatedAt: Date,
        deletedAt: Date? = nil,
        syncVersion: Int = 0
    ) {
        self.id = id
        self.ownerId = ownerId
        self.parentId = parentId
        self.name = name
        self.path = path
        self.wingId = wingId
        self.color = color
        self.foldedInto = foldedInto
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
        self.syncVersion = syncVersion
    }

    public static let children = hasMany(Tag.self, using: ForeignKey(["parent_id"]))
}
