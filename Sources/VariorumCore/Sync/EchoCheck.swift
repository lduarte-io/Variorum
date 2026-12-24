import Foundation
import GRDB

/// THE ECHO CHECK SEAM — evidence that a row digests the same as this device
/// holds it and as the server answers it (`SyncRow.contentDigest`). The
/// `applyProfile` pattern: injected, nil by default, and then INERT — no row
/// is read and no digest is taken. The engine reports through it and decides
/// nothing from it.
///
/// Why it exists: `meetServerRow` compares digests only after a lost reply,
/// and a digest that failed to match there would look exactly like the
/// ordinary merge. Every accepted upload comes back in this device's next
/// download, though: a CLEAN row at the version the device already holds. The
/// two copies are one row, so any difference is a hole in the canonical form
/// or two stores differing at one version.
public struct EchoCheckHook: Sendable {
    /// One echo met: its table, and the names of the columns the two copies
    /// differ in — empty when they are the same row. Never a value.
    public struct Echo: Equatable, Sendable {
        public let table: String
        public let differingColumns: [String]

        public init(table: String, differingColumns: [String]) {
            self.table = table
            self.differingColumns = differingColumns
        }
    }

    /// Every echo of one download, once per save, in `server_seq` order.
    /// Called on GRDB's writer queue, inside the save's transaction: a
    /// recorder must be thread-safe and quick.
    public var checked: @Sendable ([Echo]) -> Void

    public init(checked: @escaping @Sendable ([Echo]) -> Void) {
        self.checked = checked
    }
}

extension SyncEngine {
    /// Compares every echo in the rows about to be applied, BEFORE any of
    /// them lands: an arriving parent's tombstone takes its local children
    /// with the triggers muted, so once the row loop runs, a clean child may
    /// already differ from its own echo later in the same batch for a reason
    /// that says nothing about the digest. A row that cannot be read is not
    /// compared; nothing here can fail a save.
    func checkEchoes(_ db: Database, in rows: ArraySlice<SyncPulledRow>) {
        guard let echoCheck else { return }
        var echoes: [EchoCheckHook.Echo] = []
        for item in rows {
            guard let table = SyncSchema.table(named: item.row.table),
                  let queued = try? isEnqueued(db, table: item.row.table, rowID: item.row.rowID), !queued,
                  let held = try? SyncRow.fetch(db, table: table, rowID: item.row.rowID),
                  held.syncVersion == item.row.syncVersion
            else { continue }
            let differing = held.contentDigest == item.row.contentDigest
                ? [] : SyncRow.differingColumns(held, item.row)
            echoes.append(.init(table: item.row.table, differingColumns: differing))
        }
        echoCheck.checked(echoes)
    }
}
