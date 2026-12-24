import Foundation

/// What this device sent and has not heard back about: one digest per
/// sending of a row (`SyncRow.contentDigest`), written before the upload call
/// and deleted when the row's version is learned (`SentRows`). A row coming
/// back from the server that matches one is this device's own upload, not
/// news (`notes/plans/fixes/vx-1334-lost-reply-change.md` §3.6).
///
/// A SET per row, never one value: after a lost reply the row's base is
/// stale, so the server can be holding an earlier sending than the last one,
/// and an upload it refuses has written down its own sending before the
/// refusal answers with the earlier one.
/// Every entry names a row in `sync_outbox`, so the table is empty at rest;
/// while uploads keep failing it grows by one entry per changed row per
/// upload, and a row's entries leave together.
///
/// LOCAL-ONLY, by registration (`SyncSchema.localOnlyTables`): no
/// `sync_version`, no outbox trigger, never a payload or a mirror; the
/// plaintext export drops it; `LocalMachineryRecreation` re-creates it empty.
/// Not a SyncSpec §12 lockstep event: nothing on the wire changes.
///
/// One value, two users: the migration `v1_41_sync_sent` and
/// `LocalMachineryRecreation`.
public enum SyncSentSchema {
    public static let table = "sync_sent"

    public static let ddl = """
        CREATE TABLE sync_sent (
          table_name TEXT NOT NULL,
          row_id     TEXT NOT NULL,
          digest     TEXT NOT NULL,
          PRIMARY KEY (table_name, row_id, digest)
        ) WITHOUT ROWID;
        """
}
