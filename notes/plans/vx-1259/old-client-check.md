# VX-1259 — The old-client upgrade check (R-1259-7): the traces and the procedure of record

## FOR A LATER READER

PENDING — written when the traces are done. Until then, LIVE STATUS below is the truth.

## LIVE STATUS

| Piece | State |
|---|---|
| The branch brought level with main | DONE (`a47e6e212`) |
| The 1.6 checkout (`1e2e7a2c4`, detached, `~/dev/variorum-vx-1259-old16`) | DONE |
| The 1.6 Debug build | DONE — "** BUILD SUCCEEDED **"; 1.6 (14057), bundle `io.lduarte.Variorum.debug`, at `~/Library/Developer/Xcode/DerivedData/variorum-16-oldclient/Build/Products/Debug/Variorum.app`. The published 1.6 is build 14054 (`91812f834`); the three commits between it and `1e2e7a2c4` change files under `notes/` only |
| Trace 1, holding sync off | TRACED |
| Trace 2, reading "unsent" from outside | TRACED |
| Trace 3, the pause before the server moves | TRACED; its core pins run here, green |
| Trace 4, the migrations | TRACED; its tests run here, green |
| Trace 5, the first round after the server moves | TRACED; no single test covers it, said plainly and none written |
| Trace 6, the second device | TRACED |
| Trace 7, which account | TRACED from the records; the accounts' state today is not (production is not read in this batch) |
| Trace 8, the dev slot | TRACED |
| The procedure, Window A and Window B | PENDING |
| The procedure run | NOT THIS FILE'S BATCH — a later runner session, under a stage claim |

## THE TRACES

Line numbers are main's (`952e8b6a0`, whose code is `4906e40d7`'s). "Same at 1.6" means the file is byte-identical at `1e2e7a2c4`, or differs in comments only; where the code moved, both lines are given. Read, not run, unless a trace says it ran.

What makes most of these answers one answer for both builds: between the two commits, `AppServices.swift`, `AppBootstrap.swift`, `RestoreHoldModel.swift`, `RoadAccountModel.swift`, `RoadAccountFaces.swift`, `AuthViews.swift`, `ProtectionWalkSwitch.swift`, `ProjectConfig.swift`, `SyncSafetyFace.swift`, `SyncSafetyWords.swift`, `DataSafetyPane.swift`, `PlaintextExportModel.swift`, `StorePlaintextExport.swift` and `QuickEntryBar.swift` did not change at all, and `VariorumApp.swift`, `SyncSession.swift`, `AuthSession.swift`, `SyncStatusViews.swift`, `ProtectionWords.swift`, `ProtectionCopy.swift` and everything under `Sources/VariorumCore/Protection/` changed in comments only.

### 1. Holding sync off — TRACED: a launch without the switch is sound, and there is a better form

**What a launch without `VARIORUM_PROD_TEST_ROAD=1` does** (same at 1.6):

- It never syncs. With no switch the road is `.none` (`ProtectionWalkSwitch.swift:253`), so a dev store's `allowsSync` is false (`AppServices.swift:395`), `connectSyncIfAllowed` returns on its first line (`:519`), and `SyncSession.configure` refuses too (`SyncSession.swift:178`). No sync chain exists, so becoming active, the outbox and the network path trigger nothing. Pinned: `SyncWalkFenceTests.withNoWalkSwitchTheDevStoreNeverSyncs`.
- The stored session is kept and only read. `start()` reads the user id from the keychain (`AppServices.swift:320`, `AuthSession.swift:381`; 1.6 `:423`), shows the account as signed in, and stops at the fence. Nothing signs it out, and nothing refreshes its token, because a refresh happens only when a call asks for a session.
- Edits are captured. The outbox triggers sit in the database and fire on every insert and update unless a remote apply is running (`Triggers.swift:161`; 1.6 `:132`). New rows carry the account's owner id, because it is read from the same stored session (`AppBootstrap.swift:496`).
- Nothing marks the library. The restore hold's file is written only by the copy doors, never by an ordinary launch; the cursor and the pull stage are written only by a round. Two things do run because no chain is configured: the owner adoption is skipped (the next road launch runs it, and it touches only rows with no owner), and the local purge sweep runs (`AppSession.swift:152`; 1.6 `:158`). The sweep takes only tombstones over 30 days old, live purge intents, and quiet savepoints over 90 days old (`PurgeJanitor.swift:527`), and it never takes a row the server has accepted (`:664`). A library made minutes earlier holds none of these.
- The launch's seeds write nothing: a signed-in store with no clean round answers `.awaitingFirstSync` after 20 seconds and records nothing (`SampleLibrarySeeder.swift:1150`), and the dev scope's seed marks stand in any case.

So "launch without the switch" is a sound way to make edits that stay unsent. Its weakness is what a runner can see: the row says "Sync off (dev store)", Data Safety says "Sync is off in this build (development store).", neither shows a count, and the typing helper refuses such a launch, so the library's passphrase cannot be typed and no unencrypted copy can be taken.

**The form the procedure uses:** the switch on, with a handed list that names nobody (`nobody-vxtest@example.invalid`). The road arms, the signed-in account is not on the list, and `connectSyncIfAllowed` returns before the owner adoption and before any chain is made (`AppServices.swift:523-528`). It is the same hold, one guard later, by the app's own refusal. Pinned: `ProdTestRoadTests.armedAndUnlistedComposesNothingAndTheRowSaysWhy`. What it adds: the app's log says so in a line a script can wait for, the row says so, Data Safety shows the count of waiting changes, and the typing helper works. No code changes and no secret is involved.

### 2. Reading "unsent" from outside — TRACED

**The sync row** (`SyncStatusViews.swift`, same at 1.6), in the main window's sidebar. The row's own line is reachable only through System Events, not through `vis-ax` (VX-621; `first-run-walk.sh`, `rowreads`).

| State | The row's words | Doors |
|---|---|---|
| No switch | "Sync off (dev store)" | none |
| The road armed, the account not on the list | "Sync off (dev store) — this account isn't a listed test account" | "Account…" |
| Signed out, on the road | "Signed out" | "Sign in…" |
| Signed in, the library not joined | "Sync isn't on for this library yet" | "Protection…" |
| A round running | "Syncing…" | "Sync now" (greyed), "Account…" |
| Clean | "Synced ‹time›", then "· ‹n› pending" while rows wait | "Sync now", "Account…" |
| Offline | "Waiting to sync (offline)", then "· ‹n› pending" while rows wait | "Sync now" |
| The app ahead of the server (1.7 today) | "Sync error", then the engine's sentence under it | "Retry", "Account…" |
| The server ahead of the app (1.6 after the deploy) | "Sync paused — Variorum needs an update", then "Your account syncs in a newer format than this version reads. Nothing is lost while sync is paused." | none in a Debug build |
| The keys missing | "Sync locked — this Mac hasn't unlocked your account's sync keys" | "Protection…" |

The engine's sentence, the same at both commits (`SyncSchema.swift:644`; 1.6 `:762`), with 1.7's numbers: "Sync paused: the app and the server are on different schema versions (app 16, server 15). Finish the schema update on the lagging side; nothing is lost while paused (SyncSpec §12)."

The "Sync error" face shows no count, so the row alone cannot prove the outbox is intact.

**Settings ▸ Data Safety ▸ "Your account"** reads the outbox's size and the pull cursor straight from the store (`SyncSafetyFace.swift:67`) and words them (`SyncSafetyWords.swift`), the same at both commits. It is read when the pane opens, so close and reopen Settings for a fresh number.

- On the road, signed in, rows waiting, a refused round included: "‹n› changes are still waiting to go up." (or "1 change is still waiting to go up."), "Nothing is lost while they wait — they are held on this Mac and sent when it can.", "No sync round has finished since Variorum opened.", "Received everything your account had through change #‹cursor›."
- On the road, nothing waiting: "Everything written on this Mac has reached your account."
- The held launch above: "Signed in, but this Mac isn't syncing right now." and, while rows wait, "‹n› changes would go up when it does."
- On the road, signed out: "Not syncing — this Mac keeps your library to itself." with the same second line.

**The unencrypted copy** (Settings ▸ Data Safety ▸ "Export an unencrypted copy of your library.") is the strongest reader. It is an ordinary SQLite file holding every synced row with its words, its `deleted_at` and its `sync_version` (`StorePlaintextExport.swift`, same at 1.6). It leaves out the outbox and the cursor (`:75`), but `sync_version` is 0 on a row the server has never accepted, so the copy says which new rows are unsent. This is how the procedure reads "word for word", "no conflict take" and "nothing in the Trash".

**The app's log** (stderr of a launch with `OS_ACTIVITY_DT_MODE=YES`): "PROD TEST ROAD (VX-510): ARMED for this launch …", "PROD TEST ROAD (VX-510): REFUSED — …", "PROD TEST ROAD (VX-510): the signed-in account is not a listed test account — no sync chain composed", "road: created — library ‹id› …", "road: opened — library ‹id› …", "road: turnOnSync — library ‹id› now names account …". No log line, DEBUG probe or tool prints the outbox count; the two readers above are the only ones.

### 3. The pause before the server moves — TRACED, and its core half ran green here

A round asks the server for its marker before anything else that touches rows: `makeRoundContext` checks the account, the keys and the device, then `verifySchemaLockstep` (`SyncEngine.swift:647`, `:1074`; 1.6 `:578`, `:1001`). A 16 against a 15 throws there. The scheduler records the sentence and re-reads the outbox's size (`SyncScheduler.swift:286`, `:392`); nothing is pulled, applied or pushed, and the cursor does not move. What shows is the "Sync error" row, not the calm "needs an update" one: that face is kept for the other direction (`SyncStatusViews.swift:254`), as designed.

- Core pins, run here on main's code: `LanesTagColorMarkerTests` — `bothHalvesRefuseTodaysMirrorWithTheOutboxAndCursorIntactThenHealAtTheWindow` and `theScheduledRoundRefusesAtItsOneSchemaCheck`.
- The face's pin, hosted, read and not run: `SyncOutOfDateFaceTests.theAppAheadKeepsTheGenericFace`.

**The road itself does not refuse earlier.** Arming reads only the launch's environment, so the log still says ARMED, and sign-in still works. The deploy checklist's "the prod test road refuses too" is true of the round, not of the road. The walk script run with 1.7 today would go further than a refusal: no account act checks the marker, so its set-up arm would write the account's vault and only then stop, at the sheet's "Sync hasn't run yet: Sync error." For this check that means 1.7 does no account act before the deploy.

### 4. The migrations — TRACED, and the tests ran green here

`v1_39` is two `ALTER TABLE … ADD COLUMN` (`reading.lanes`, `tag.color`); `v1_40` is one more (`tag.folded_into`), an index, and the tag cascade trigger dropped and made again (`Migrations.swift:1326`, `:1349`). They are the only two migrations between the builds. Adding a column writes no row, so no outbox trigger fires. The outbox triggers are not touched, and neither is `sync_state`.

**After the upgrade the outbox holds exactly the rows it held before.** Both halves are asserted over a store at `v1_38` (1.6's last migration) whose outbox is not empty: `LanesTagColorMigrationTests.aMigratedStoreGainsBothColumnsNullAndNothingElseMoves` and `TagFoldPointerSchemaTests.aMigratedStoreGainsThePointerNullAndTheGuardedCascadeAndNothingElseMoves`.

One thing may add rows on a later day. The quiet savepoint of a note left with uncommitted words is an ordinary write that queues one `commit_point` row, so the count can rise by the number of such notes. It changes no word, and the comparison tool allows it by name.

### 5. The first round after the server moves — TRACED; no single test covers it

- The queue holds table names and row ids, never contents (SyncSpec §3), so nothing in it is "in 1.6's format". Each row is read as it stands when it is sent (`SyncEngine.swift:248`; 1.6 `:249`), with every column the 1.7 schema has. The three new ones go up empty, and an empty value is sent as empty, not sealed.
- The pull comes first. It brings back rows this library itself sent before. For a row that also waits in the outbox, a server version no newer than the local one is not merged (`:946`; 1.6 `:874`), so the held change is kept and then accepted on top of the version it was made from. No conflict take can come of it unless another device changed the same take, and none exists.
- A half-finished download left by 1.6 is thrown away and fetched again, because the stage is keyed to the marker (`PullStage.swift:79`). Nothing queued is lost by that.
- 1.7 adds one step before a push, which re-files rows filed under a tag that sync retired (`TagFold.swift:316`). A store from 1.6 has no such tag, so it does nothing here.
- Nothing drops a queued row except the server's "purged" answer, which needs a permanent delete.

**Tests.** There is NO headless test in which a store at the 1.6 schema with pending outbox rows migrates and then pushes at marker 16. None was written. What exists is the two halves: the migration tests of trace 4, and the marker tests of trace 3, whose client is born at the 1.7 schema, holds pending rows, is refused at 15, and then sends them at 16. Run here on main's code, `swift test --filter "LanesTagColorMigrationTests|TagFoldPointerSchema|LanesTagColorMarkerTests"`, its own line: "✔ Test run with 16 tests in 3 suites passed after 0.127 seconds."

### 6. The second device — TRACED: the script cannot be used for either leg, its steps by hand can

**The join arm** (`first-run-walk.sh`, J4 to J8): a fresh library in an empty slot, signed in; Settings ▸ Protection ▸ "Sync this library…"; the account's passphrase; "Sync this library"; the twelve-words notice's "OK" when it shows; "Synced. Your account's writing is in this library now."; "Done"; the row "Synced ‹time›". From the account it needs a Standard vault, which the 1.6 leg makes.

**Why `--arm join` cannot serve.** After J8 the same process signs out, quits and resets the account (E1 to E3). There is no pause and no option to leave the end out, and its PASS never looks at our edits. The reset would erase the server's rows before the second library had been read. A STOP does keep the account, but a check cannot be built on causing one.

**Why the set-up arm cannot serve as step one.** The labels are not the problem: every face the script presses is the same at both commits. Its end is. After P8 it resets the account, so the 1.6 library would name an account with no vault and no rows.

**The script as it stood at `1e2e7a2c4` is not the better driver.** It differs from main's in one function: `press` stops when `vis-ax` answers 2, an answer that a press that landed gives too (fixed by `eddc0fe09`). It ends in the same reset.

So both legs are done by hand with the walk kit's own functions. The driver below stands on `Tools/WalkKit/castle-walk-lib.zsh`, which has the same launches, presses and captures and no end leg.

### 7. Which account — TRACED from the records; the accounts' state today is NOT TRACED (production is not read in this batch)

- `std` is the release's own: `Tools/Release/release.sh`'s step 0 runs `first-run-walk.sh std`, which resets it before and after. This check must never use it.
- `castle` is the other standing lifecycle account (R-510-23). It was last recorded holding a Castle vault and notes from earlier walks, which a reset would erase.
- `del` is "the fresh-account / deletion vehicle, re-minted per drill" (R-510-23). Nothing standing is lost by resetting it.

**The check uses `del`.** `castle` is the stand-in if `del` turns out not to exist; the driver takes it as `OC_ACCOUNT=castle`. The allowlist file exists, mode 600; its values were not read.

**No collision with step 0.** The walk's session is one keychain item, so the two may not run at once, but one after the other is safe: its set-up and join acts file the keys of the account they name and forget no other account's (`AccountActs.swift`; the steps that forget run only when a library leaves or moves account, or when a crashed act is finished). What WOULD take the check's sync keys away between the windows is a dev library entering Castle (`CommonSteps.swift:232`), or any act that leaves, moves or deletes the check's account.

### 8. The dev slot — TRACED; the rename and the comparison were tried over temporary folders

The slot is one folder, `~/Library/Containers/io.lduarte.Variorum.debug/Data/Library/Application Support/Variorum-dev/`. Today it holds 259 files: the store and its two sidecars, the key file, the "lived here" marker, the restore hold, two old key files, `Backups/` and `Previous Libraries/`. All of it moves in one `mv -n` to a sibling name on the same volume, which keeps the folder's inode. An empty slot opens a fresh library, because the marker that would say "a library lived here" went with the folder (`Assess.swift:87`).

**The proof that the other effort's notes came back** is the folder's own: an md5 of every file taken at zero instances before the rename, the same list taken after the rename back, byte for byte the same, and the folder's inode the same. The store is encrypted, so no title is read. The comparison is made BEFORE any launch, because any open and quit changes the store's sidecars.

**What the files do not hold.** This Mac remembers one library at a time (`ExecutorRepairs.swift:175`), so whichever library is opened after a swap greets its first launch once with "This is a different library than the one this Mac last had open" and an "OK". The next session to open the dev store meets it. The app's preferences are shared by every library and are not in the folder; the procedure exports them before and after and reads the difference.
