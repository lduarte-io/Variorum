#include "CSQLiteMemoryStatistics.h"

// SQLite's memory statistics run every allocation and free in the process,
// from every connection, inside one global mutex. Nothing in the app, GRDB or
// SQLCipher reads them, so they are turned off for the whole process
// (VX-941; the measurement is notes/plans/fixes/vx-984-test-hygiene-flakes.md).
//
// SQLCipher's umbrella header imports Foundation, which a C file cannot build,
// so the one function and the one constant used here are declared exactly as
// SQLCipher's sqlite3.h declares them. The symbol binds to SQLCipher's copy of
// SQLite through this target's product dependency. The statistics pin
// (`SQLiteMemoryStatisticsTests`) reads the counters at zero after real opens,
// which is what proves the constant.
extern int sqlite3_config(int, ...);
#define SQLITE_CONFIG_MEMSTATUS 9

static int memstatus_config_rc = VARIORUM_SQLITE_MEMSTATUS_NOT_ASKED;

// A load-time constructor because `sqlite3_config` takes effect only before
// `sqlite3_initialize`, which the process's first open runs; after it the
// call returns SQLITE_MISUSE and changes nothing. Every open is Swift code that
// runs after this image has loaded: before `main` in the apps, before any test
// in a test bundle.
__attribute__((constructor))
static void variorum_sqlite_memstatus_off(void) {
    memstatus_config_rc = sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0);
}

int variorum_sqlite_memstatus_config_rc(void) {
    return memstatus_config_rc;
}
