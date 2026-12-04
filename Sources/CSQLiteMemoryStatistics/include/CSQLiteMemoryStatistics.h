#ifndef C_SQLITE_MEMORY_STATISTICS_H
#define C_SQLITE_MEMORY_STATISTICS_H

/// What `variorum_sqlite_memstatus_config_rc()` reads when the load-time
/// constructor never asked SQLite anything. No SQLite result code is negative,
/// so this cannot be mistaken for an answer.
#define VARIORUM_SQLITE_MEMSTATUS_NOT_ASKED (-1)

/// The result code `sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0)` returned when
/// this image loaded. SQLITE_OK (0): SQLite's memory statistics are off for
/// the whole process. SQLITE_MISUSE (21): the library had already initialized,
/// so the call changed nothing and the statistics stay on (the library's
/// default). VARIORUM_SQLITE_MEMSTATUS_NOT_ASKED: the constructor never ran
/// the call. Written once, as the image loads; never written again.
int variorum_sqlite_memstatus_config_rc(void);

#endif
