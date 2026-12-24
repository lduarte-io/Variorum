# VX-1085 — THE DEPLOY CHECKLIST (marker 15 → 16; HER window — mirror → release → both Macs → the phone at her convenience)

**Status: RUN 2026-12-24, at your word, by the session's hand (R-1259-16). THE WINDOW'S NUMBERS:** the probe at
05:02:55 `[{"marker":15}]`; the deploy at 05:04:01 `[]`, on its first run; the verify line at 05:04:10
`[{"marker":16,"column_rows":3,"laned_readings":0,"coloured_tags":0,"folded_tags":0}]`; the grant sweep 70 rows,
byte-identical to the baseline. 1.7 (17175) published at 05:19:09; installed on the Pro at 05:22 behind the safety copy
`A1-20261224T122124Z-pre-1.7-install`, and not opened by the session. Still yours: opening it on the Pro, the Air, an edit
each way and the phone. The record is `notes/plans/fixes/vx-1259-release-17-ready.md`. Everything below stands as it was
written before the window.

Written for you to run alone (your R-1085-2, verbatim: "I want you to wait for me to
deploy / change what sync is like on the server. things should be left ready and in a place where I can take over
from a handoff if you get to that point and I haven't come back."). No session has executed anything on the
production mirror; the artifact is `Server/supabase/19_vx1085_lanes.sql`, written in VX-1085's batch 2 and held
there by its shape pins (`LanesTagColorArtifactTests`) and the drift pin (`AuthRLSDDLTests`, which binds its marker
to the client's `SyncSchema.lockstepVersion` = 16).

**What the event is, in one breath.** Three additive, nullable columns on the mirror, nothing else: `reading.lanes`
(a gathering's lanes — ENCRYPTED, so the mirror only ever sees ciphertext there), `tag.color` (a tag's colour —
one of the twelve defaults by name, or a custom `#RRGGBB` (VX-1150, before this window ever ran) — PLAIN: that a tag
has a colour and which default or hex, never words) and `tag.folded_into` (the tag fold's pointer, VX-1186 — PLAIN:
an id naming the tag a sync fold retired this one into; it tells the server that two of your tags once stood at the
same wing and name, never what the name is). No new table, no RPC change, no grant change. The lockstep marker moves
15 → 16; it also fences the fold's new meaning (a marker-15 build keeps the smaller id, takes a retired copy's
wearings with it and reads no pointer).

**Until your window runs, nothing breaks — on purpose.** Production stays at marker 15, your installed 1.6 on both
Macs (marker 15) keeps syncing, and your phone too. Every build from `main` after VX-1085 merges speaks marker 16 and
VISIBLY refuses production sync — "Sync paused: the app and the server are on different schema versions (app 16,
server 15)…", outbox intact, nothing lost (the SyncSpec §12 refusal grammar; pinned by `LanesTagColorMarkerTests`).
The dev store syncs with nothing, so building and testing at marker 16 is safe throughout; on the prod test road
(`Tools/WalkKit/first-run-walk.sh`) only the sync round refuses until the window: the road itself arms, and a first-run
walk with a 1.7 build would write the test account's vault before it stopped, so start that walk only after step 2 of the
window (Verify) has read marker 16.

**Once the mirror runs, the other direction holds:** every marker-15 build ANYWHERE (your two Macs and phone on 1.6,
and anyone else's 1.6 install on any account) refuses production sync until it updates to the marker-16 release —
same grammar, outbox intact, nothing lost. So run the mirror and the publish in ONE sitting, back to back.

---

## Before the window

- [ ] VX-1085 merged to `main`, its ladder closed and the gate green (the run's handoff says so).
- [ ] VX-1151 (the lanes and colour polish) and VX-1186 (the tag fold) merged to `main` too — the window and 1.7 wait
      for both (R-1151-10, `notes/plans/vx-1151-execution-plan.md` §2). VX-1186 added `tag.folded_into` to this event
      (its plan `notes/plans/vx-1186-execution-plan.md`); this checklist carries it.
- [ ] **Every device that will sync carries a build from VX-1186's merge or later.** A `main` build cut after VX-1085
      and before VX-1186 also speaks marker 16 but has no home for `tag.folded_into`: against the deployed mirror it
      stops at the first tag row it pulls with an unknown-column error instead of the calm "different schema versions"
      pause. Your installed 1.6 builds are marker 15 and refuse cleanly; what to check is any Debug or phone build
      installed from `main` between those two merges (About Variorum, or rebuild it from `main`).
- [ ] The release is ready to cut from `main`:
      `App/Variorum/Variorum/Features/WhatsNew/ReleaseNotes-1.7.md` exists and `MARKETING_VERSION = 1.7` is committed
      (the run drafts both on its branch; the label 1.7 is yours to keep or change).
- [ ] Zero instances: you quit the real-store Variorum on the Pro (and the Air, if it is open);
      `pgrep -fl 'Variorum.app/Contents/MacOS'` shows no `/Applications` path.
- [ ] The A1 rail: a WAL-safe safety copy of the real store into the container's `Backups/safety-copies/` with a UTC
      name. **This copy is the only road back to 1.6:** once 1.7 opens your store it runs migrations `v1_39` and `v1_40`,
      and a 1.6 build then refuses that store as newer-schema (the VX-502 classifier) — by design.
- [ ] **The read-only marker probe** (expect `[{"marker":15}]` — anything else, stop and read):
      ```
      ! cd ~/dev/variorum && set -a && source .env.supabase.local && set +a && REF=$(echo "$VARIORUM_SUPABASE_URL" | sed -E 's|https://([a-z0-9]+)\.supabase\.co.*|\1|') && curl -s -X POST "https://api.supabase.com/v1/projects/$REF/database/query" -H "Authorization: Bearer $SUPABASE_ACCESS_TOKEN" -H "Content-Type: application/json" -d '{"query":"select sync_schema_version() as marker;"}'
      ```
- [ ] **The grant sweep, BEFORE (the baseline):** run step 3 of the `!` road below once now and keep its output —
      the after-run must read IDENTICALLY (19 adds no table, function or grant). The last recorded count is VX-329's
      **62 OK · 4 INFO · 0 fail** at marker 14; the sweep has gained rows since (VX-721's two definer schema rows,
      VX-919's cap row only while that cap exists), so today's baseline is whatever this run prints — what matters is
      that it has no MISMATCH, UNEXPECTED or MISSING row and that the after-run is the same.

## The window

1. **The mirror.** Run `Server/supabase/19_vx1085_lanes.sql` WHOLE, in one execution — step 1 of the `!` road
   below (the stored PAT), or paste the file whole into the Supabase dashboard's SQL editor and run it once.
   **Expected: `[]`** (the 13i-c / 13i-e / 13n-b precedent — the first run of a column-only event returns nothing).
   - A re-run refuses by itself: `VARIORUM_19_ALREADY_DEPLOYED` (the mirror already speaks 16 or has any of the three
     columns).
   - A mirror below 15 refuses: `VARIORUM_19_PREREQUISITE_MISSING`.
   - On any other error: the transaction rolls back whole and the marker stays 15. Read the refusal, fix THE FILE in
     the repo (never a live-only fix), commit, re-run — the 13j read-fix-re-run road.
2. **Verify** — step 2 of the `!` road (read-only). Expect:
   - `marker` = **16**
   - `column_rows` = **3** (`reading.lanes`, `tag.color` and `tag.folded_into`, all `text`)
   - `laned_readings` = **0**, `coloured_tags` = **0** and `folded_tags` = **0** at the window — yours arrive by round,
     once 1.7 writes them (a pointer only when sync folds two same-named tags).
3. **The grant sweep, AFTER** — step 3 of the `!` road. Expect: **byte-identical to the baseline** you took before
   the window; every row OK or INFO; zero MISMATCH / UNEXPECTED / MISSING.
4. **The release.** From `~/dev/variorum` on `main`, attended (it reads your Keychain for the appcast):
   `Tools/Release/release.sh --version 1.7` (add `--stop-before-appcast` to stop short of the one step that reads
   your Keychain).
   **Before the publish** come the first-run walk (`Tools/WalkKit/first-run-walk.sh std`) and the old-client check's Window B (`notes/plans/vx-1259/old-client-check.md`); the publish waits as R-1259-11, A-1259-7 and A-1259-8 say (`notes/plans/fixes/vx-1259-release-17-ready.md`).
   Then publish by the site's runbook, as at 1.6. `release.sh`'s preflight refuses while any Variorum instance
   runs, on a dirty tree, or without the release notes.
5. **Both Macs.** The Pro: install the published 1.7 into `/Applications` behind the A1 rail at zero instances (as
   you did for 1.6); relaunch — the first open runs `v1_39` and `v1_40` (three additive
   columns and the tag cascade's added condition; nothing to carry, nothing rewritten). The Air: the same 1.7 (Sparkle offers it, or the DMG). On each: one clean round — the sync row reads
   "Synced", no refusal, no repair storm. (If a 1.6 Mac had a large catch-up interrupted mid-download, 1.7 restarts
   that download from its cursor — the staged windows are keyed to the marker; slower once, never wrong.)
6. **Both directions, proven live:** one note edited on each Mac lands on the other.
7. **The phone, at your convenience.** It runs 1.6's marker 15 until you put a marker-16 build on it (your Xcode run
   to device, or `xcrun devicectl device install app`, from `main`'s `VariorumMobile` scheme — the VM-8 road). Until
   then it shows the same calm "different schema versions" pause and loses nothing; its first round after the update
   converges. The phone CARRIES both columns from that build; drawing lanes and tag colours on the phone is a later
   catch-up face.
8. **The record.** Append the §12 running-record entry below to `notes/SyncSpec.md` (the event is recorded when it
   happened), flip this file's status line to RUN with the window's numbers, and push.

## The §12 running-record entry (to append at the window's close — fill the bracketed facts)

> **VX-1085 (marker 15→16, deployed [date] at her window — [her hand via the `!` road / the stored PAT at her
> word]; the window record is `notes/plans/vx-1085-deploy-checklist.md`):** ONE event via
> `Server/supabase/19_vx1085_lanes.sql` — THE LANES & TAG COLOUR columns (the design record
> `notes/plans/vx-1036-organizing-inside-a-book.md` §4b L-2 under her R-1036-5; her R-1085-4 for the colour): two
> additive nullable columns, `reading.lanes` (ENCRYPTED — a gathering's lanes as canonical JSON, a lane's name being
> her words), `tag.color` (PLAIN — a default's name or a custom `#RRGGBB`, VX-1150) and `tag.folded_into` (PLAIN — the
> tag fold's pointer, VX-1186: the id of the tag a sync fold retired this one into), no table, no RPC change. The marker
> fences the client semantics riding `v1_39` and `v1_40` (a marker-15 client's whole-row CAS push would silently null any
> of the three columns out from under a marker-16 writer — the 13i-e class) and the fold's new meaning (a marker-15
> build keeps the smaller id, cascades a retirement and reads no pointer). NO new §7 repair (CAS metadata, server-wins — the lanes on the whole value;
> the seeded-furniture fold reads a gathering's lanes as her engagement). The deploy landed [`[]` on the first run];
> verify read marker 16 · the three columns present · zero laned readings, coloured tags and folded tags; the grant sweep [identical to
> the pre-window run — N OK · N INFO · 0 fail]. Installs: [the Pro's 1.7 (build N) · the Air's 1.7 · the phone's
> marker-16 build on (date)]. Her first rounds: [result]. The E2EE disclosure delta: that a gathering carries lanes
> (a non-NULL ciphertext, whose length — like every encrypted column's — tracks the size of what it seals: roughly
> how many lanes and how long their names; never a lane's words or rule), that a tag carries a colour and which
> default or custom hex, and that two of an account's tags once stood at the same wing and name (the fold pointer —
> the names stay sealed).

## THE `!` ROAD (the 13i-e checklist's commands with the file and the checks swapped; these run by YOUR hand, output read in-conversation; each sources the stored token; run from the repo root)

**0 — the read-only marker probe (expect `[{"marker":15}]`):**
```
! cd ~/dev/variorum && set -a && source .env.supabase.local && set +a && REF=$(echo "$VARIORUM_SUPABASE_URL" | sed -E 's|https://([a-z0-9]+)\.supabase\.co.*|\1|') && curl -s -X POST "https://api.supabase.com/v1/projects/$REF/database/query" -H "Authorization: Bearer $SUPABASE_ACCESS_TOKEN" -H "Content-Type: application/json" -d '{"query":"select sync_schema_version() as marker;"}'
```

**1 — THE DEPLOY (the file WHOLE, one session; expect `[]`; an error rolls back whole and the marker stays 15 —
read, fix, re-run):**
```
! cd ~/dev/variorum && set -a && source .env.supabase.local && set +a && REF=$(echo "$VARIORUM_SUPABASE_URL" | sed -E 's|https://([a-z0-9]+)\.supabase\.co.*|\1|') && jq -Rs '{query: .}' < Server/supabase/19_vx1085_lanes.sql | curl -s -X POST "https://api.supabase.com/v1/projects/$REF/database/query" -H "Authorization: Bearer $SUPABASE_ACCESS_TOKEN" -H "Content-Type: application/json" -d @-
```

**2 — VERIFY (expect marker 16, column_rows 3, laned_readings 0, coloured_tags 0, folded_tags 0). The query's single
quotes ride inside a double-quoted `jq --arg`, because a shell single-quoted string cannot carry them — a doubled `''`
inside one silently becomes nothing:**
```
! cd ~/dev/variorum && set -a && source .env.supabase.local && set +a && REF=$(echo "$VARIORUM_SUPABASE_URL" | sed -E 's|https://([a-z0-9]+)\.supabase\.co.*|\1|') && jq -n --arg q "select sync_schema_version() as marker, (select count(*) from information_schema.columns where table_schema = 'public' and data_type = 'text' and ((table_name = 'reading' and column_name = 'lanes') or (table_name = 'tag' and column_name in ('color', 'folded_into')))) as column_rows, (select count(*) from reading where lanes is not null) as laned_readings, (select count(*) from tag where color is not null) as coloured_tags, (select count(*) from tag where folded_into is not null) as folded_tags;" '{query: $q}' | curl -s -X POST "https://api.supabase.com/v1/projects/$REF/database/query" -H "Authorization: Bearer $SUPABASE_ACCESS_TOKEN" -H "Content-Type: application/json" -d @-
```

**3 — THE GRANT SWEEP (run before AND after; the two outputs identical, every row OK/INFO — the 13i-a checklist's
command, unchanged):**
```
! cd ~/dev/variorum && set -a && source .env.supabase.local && set +a && REF=$(echo "$VARIORUM_SUPABASE_URL" | sed -E 's|https://([a-z0-9]+)\.supabase\.co.*|\1|') && jq -Rs '{query: .}' < Server/supabase/maintenance/14c-post-deploy-grant-sweep.sql | curl -s -X POST "https://api.supabase.com/v1/projects/$REF/database/query" -H "Authorization: Bearer $SUPABASE_ACCESS_TOKEN" -H "Content-Type: application/json" -d @-
```

## If something is off

- **The deploy refused with a 42501 or another grant error:** read it; the 13i-a precedent is a one-line grant fix
  amended into the artifact. Not expected here — 19 adds columns to two tables that already carry every grant.
- **A Mac or the phone stops at its first round with an unknown-column error naming `folded_into`:** it is a `main`
  build from between VX-1085's and VX-1186's merges (the second "Before the window" box). Rebuild or reinstall it from
  `main`; nothing is lost — the round stopped before applying anything.
- **A Mac shows the "different schema versions" pause after installing 1.7:** the mirror did not land (re-run the
  probe) or the installed app is still 1.6 (About Variorum). Nothing is lost while paused.
- **You want to roll a Mac back:** quit it, put the A1 copy back, install 1.6 — and the mirror at 16 will then make
  that 1.6 refuse sync until 1.7 returns. The mirror itself has no rollback file: the columns are additive and
  harmless to leave (a marker change back to 15 would be a deliberate, separate act).
