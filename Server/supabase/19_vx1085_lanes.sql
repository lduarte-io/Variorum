-- Variorum sync mirror — the VX-1085 LANES & TAG COLOUR lockstep event, with
-- the VX-1186 TAG FOLD POINTER riding it
-- (SyncSpec §12; the run plan `notes/plans/vx-1085-execution-plan.md` batch 2
-- — the design record `notes/plans/vx-1036-organizing-inside-a-book.md` §4b
-- L-2 under her R-1036-5, "a chosen, ordered set of tags stored on the
-- gathering. a schema change seems right to me here", and her R-1085-4, a
-- synced nullable tag colour riding "the SAME migration and §12 event as the
-- lanes column"; the fold pointer's design is `notes/plans/vx-1186/design.md`
-- §3, riding this undeployed event by her VX-1186 kickoff). Run AFTER 01–18 (and the maintenance artifacts that ride
-- after 17 — the pg_temp belt and the VX-495 keyset pull; this file creates
-- and alters NO function, so it never resets a SET clause they assert). ONE
-- transaction; the marker update is the last statement inside it (12's
-- discipline, kept).
--
-- THE DEPLOY RUNS ONLY AT THE AUTHOR'S WINDOW (CLAUDE.md's lockstep rule; her
-- R-1085-2, verbatim: "I want you to wait for me to deploy / change what sync
-- is like on the server"). No session executes this file. Her checklist is
-- `notes/plans/vx-1085-deploy-checklist.md`: mirror first, then the marker-16
-- release on both Macs in the SAME window — the moment the marker bumps to
-- 16, every installed marker-15 build VISIBLY refuses to sync (outbox intact,
-- cursor unmoved — the §12 refusal grammar); the phone follows at her
-- convenience. Always behind the A1 rail. HELD until then: from the run's
-- merge every main build speaks marker 16 and refuses production sync until
-- this lands.
--
-- WHAT THIS EVENT SHIPS:
--   * `reading.lanes text` — a GATHERING's lanes: the client's canonical JSON,
--     an array in lane order of `{"name"?, "rule": <one-key rule term>}`.
--     ENCRYPTED under E2EE (a lane's name is her words; the rules ride inside
--     the one sealed value), so the mirror stores only `e1:` AEAD ciphertext
--     there — the column needs no server type change (the existing TEXT
--     convention). No server-side ciphertext registry exists to join: its one
--     home was `key_vault_update`'s rotation completion guard, which 17
--     retired with rotation itself.
--   * `tag.color text` — the tag's colour: one of the client's twelve
--     defaults by NAME, or a custom colour written `#RRGGBB` (VX-1150 widened
--     it before this file ever ran; the client reads an unknown name or a
--     malformed hex as no colour). PLAIN — disclosed structure only (that a
--     tag carries a colour and which default or hex, never its words).
--   * `tag.folded_into text` — the FOLD POINTER: the id of the tag a sync
--     fold retired this row into; NULL on a live tag and on a deleted one.
--     PLAIN — an id. It discloses that two of an account's tags once stood
--     at the same wing and path, never their names (which stay sealed).
--   * All three are ADDITIVE, NULLABLE, CONSTRAINT-FREE mirror columns
--     (SyncSpec §2's dumb mirror — no uniqueness, no FK: the client's
--     `folded_into` foreign key stays client-side). NOTHING ELSE server-side:
--     no new table, no RPC change, so the allowlists, the owner-table arrays
--     and the truncate/purge registries are all UNCHANGED (table-level), and
--     the post-deploy grant sweep reads exactly as before the window.
--   * No new §7 repair class client-side (no new live-unique index; the
--     lanes and the colour are CAS metadata, server-wins — the lanes on the
--     WHOLE value). The `tag.path` repair's rule changes with the pointer: the
--     earlier-created copy keeps, and a retired copy carries its pointer and
--     takes nothing with it (`notes/plans/vx-1186/design.md`).
--   * the client side rides the CLIENT migrations (v1_39, v1_40). No data
--     migration anywhere — nothing has lanes, a colour or a pointer at birth.
--   * the marker: 15 → 16. It moves because a marker-15 client's CAS
--     whole-row push would silently null any of the three columns out from
--     under a marker-16 writer (13i-e's reasoning, verbatim). It also fences
--     the fold's meaning: a marker-15 build keeps the smaller id, cascades a
--     retirement and reads no pointer.
--   * A main build cut after the lanes event and before the fold pointer also
--     speaks marker 16 but has no home for `folded_into`: against this mirror
--     it fails its first pulled tag row instead of refusing cleanly. Her
--     checklist therefore requires every device that will sync to carry a
--     build at or after the fold's merge before this runs.

-- ---------------------------------------------------------------------------
-- 0. The re-run guard (18's shape): refuses when the mirror already speaks
--    marker 16 or carries any of the three columns, and when 18 has not run.
-- ---------------------------------------------------------------------------

do $rerun_guard$
declare
  override         text    := nullif(current_setting('variorum.allow_19_rerun', true), '');
  deployed_marker  int     := 1;
  lanes_here       boolean := exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'reading'
      and column_name = 'lanes');
  color_here       boolean := exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'tag'
      and column_name = 'color');
  folded_here      boolean := exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'tag'
      and column_name = 'folded_into');
begin
  if override = 'yes-rerun-the-lanes-event' then
    raise notice 'VARIORUM 19 RE-RUN OVERRIDE ACCEPTED — re-applying the lanes & tag colour event.';
    return;
  end if;

  if to_regclass('public.sync_meta') is not null then
    select coalesce((select value::int from sync_meta where key = 'lockstep_version'), 1)
      into deployed_marker;
  end if;

  if deployed_marker >= 16 or lanes_here or color_here or folded_here then
    raise exception using
      message = 'VARIORUM_19_ALREADY_DEPLOYED: this mirror has already run 19 (lockstep marker '
                || deployed_marker || '; reading.lanes '
                || case when lanes_here then 'present' else 'absent' end
                || '; tag.color '
                || case when color_here then 'present' else 'absent' end
                || '; tag.folded_into '
                || case when folded_here then 'present' else 'absent' end || ').',
      hint    = 'If this re-run is genuinely intended, prepend `set variorum.allow_19_rerun = ''yes-rerun-the-lanes-event'';` in the same execution. Otherwise: nothing to do — the mirror already speaks this schema.';
  end if;

  if deployed_marker < 15 then
    raise exception using
      message = 'VARIORUM_19_PREREQUISITE_MISSING: this mirror is at lockstep marker '
                || deployed_marker || ' — run 18 (the arrivals & pins event) first.';
  end if;
end
$rerun_guard$;

begin;

-- ---------------------------------------------------------------------------
-- 1. The three additive columns — nullable, no default, no constraint
--    (SyncSpec §2: the client reads an absent/NULL lanes value as NO LANES,
--    an absent/NULL colour as NO COLOUR and an absent/NULL pointer as NOT
--    RETIRED; pinned by the client suites). The stamp trigger re-seqs nothing
--    here: a bare `add column` writes no row.
-- ---------------------------------------------------------------------------

alter table reading add column lanes text;
alter table tag add column color text;
alter table tag add column folded_into text;

-- ---------------------------------------------------------------------------
-- 2. The lockstep marker (SyncSpec §12): THE LAST STATEMENT INSIDE THE
--    TRANSACTION, immediately before commit — a partial deploy can never
--    advertise the new version. The mirror now speaks lockstep version 16.
--    Must equal SyncSchema.lockstepVersion in the client — the in-repo
--    DDL pin fails the build if they drift.
-- ---------------------------------------------------------------------------

insert into sync_meta (key, value) values ('lockstep_version', '16')
  on conflict (key) do update set value = excluded.value;

commit;

-- Verification (read-only; the window runs these — her checklist,
-- `notes/plans/vx-1085-deploy-checklist.md`):
--   select sync_schema_version();                                          -- 16
--   select table_name, column_name, data_type from information_schema.columns
--     where table_schema = 'public'
--       and ((table_name = 'reading' and column_name = 'lanes')
--         or (table_name = 'tag' and column_name in ('color', 'folded_into')));
--                                                                          -- three rows, text
--   select count(*) from reading where lanes is not null;                 -- 0 at the window
--   select count(*) from tag where color is not null;                     -- 0 at the window;
--                                                                          -- hers arrive by round
--   select count(*) from tag where folded_into is not null;               -- 0 at the window;
--                                                                          -- a fold writes them
