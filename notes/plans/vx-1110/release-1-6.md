# VX-1110 — the 1.6 release leg (R-1110-5)

**Her words.** "let's include the syncing fix in 1.6. if 1101 is done first, 1110 can do the
release." (2026-11-28) and "I want the 1.6 release notes to be made and everything about the
release ready to be launched through sparkle & a handoff ready for what's in the release notes &
to run the release itself. I'm going to sleep overnight but you can close out when that's all
ready / done, and I'll handle your handoff in the morning with the same release session."
(2026-11-29). Of VX-1126's one displaced frame, relayed by the coordinator: "yeah 1.6 can be
released". Of VX-1101's four notes lines: "I think your four lines in the 1.6 notes are fine for
now - I'll review the full 1.6 note with the other session."

So tonight: everything up to, and not including, anything public. Publishing and the install
are hers in the morning.

## LIVE STATUS

| Piece | State |
|---|---|
| main at the release commit | DONE — `91812f834` (PR #40's merge commit), 14,054 commits; the project's Mac target reads 1.6; the notes pass the public-copy guard; 1.6 is unpublished (the download host answers 404; no local release folder) |
| Step 0, headless half (`FirstRunDrillTests`) | DONE — green inside the merge gate's whole-Mac run on this code tree ("VX-509 — THE STANDING FIRST-RUN DRILL … passed after 40.745 seconds") |
| Step 0, the scripted first-run walk on the prod test road | **DONE — PASSED, both arms, on the rerun** (04:55:10 → 04:57:49): `done: PASSED — 'std', arm 'both'; signed out, quit, and the account at rest (exists, confirmed, vaultless, rowless)`. The first run's set-up arm passed and its join arm stopped at J6 on the walk's own presence guard (a keypress on the Pro at about 04:49, the author at the machine), not on the product. The log: `notes/plans/vx-1110/step0-walk.md`. Set-up: the confirm pressed 04:56:34, the sheet's "Synced." by 04:56:38. Join: pressed 04:57:16, "Synced." by 04:57:22. Dev slot restored by the reverse rename, 243 files md5-identical; the walk app signed out; zero instances; no crash report |
| `Tools/Release/release.sh --version 1.6 --stop-before-appcast` | **DONE** — 05:00:02 → 05:08:13, exit 0, on `91812f834`: 1.6 (14054); the app and the DMG notarized (Accepted, 0 issues each) and stapled; the app inside the final DMG 58 of 58 PASS; `Variorum-1.6.dmg` 34,547,308 bytes, sha256 `b384b1e3ef1908a90bf66beb64b9b18cfa2ec4a15a4d6dcf51b67f811daa9e72`; `codesign --verify --deep --strict` OK on the export; STOPPED before the appcast. The DMG is in the main checkout's `App/Variorum/DerivedData/release/release-1.6-20261129T120005Z.noindex/` (not to be swept before publishing); records and dSYMs in `~/Library/Developer/Variorum/Releases/1.6/` |
| The handoff's "Running the release" section filled in | **DONE** — `notes/handoffs/vx-1110-handoff.md`: where it stands, the three steps that wait for her, and what a changed notes line costs |
| Her approval of the notes, and the word to publish | **GIVEN 2026-11-29, in chat, the whole notes shown to her first:** "ok looks great, go ahead and publish 1.6. i'm ready for it to be out." |
| The appcast | **DONE 05:15** — `make-appcast.sh --release … --version 1.6 --build 14054`: the item verified (the signature over the DMG's bytes under the baked key; 14054 the highest build in the feed; the description the notes verbatim, 4,285 bytes) — `VERDICT: PASS` |
| The site | **DONE — 1.6 IS PUBLISHED.** The DMG uploaded to the download bucket and verified (`HTTP 200`, the published bytes identical, sha256 `b384b1e3…a9e72`) BEFORE the appcast moved; then the site's `public/variorum/appcast.xml` and `src/data/variorum.json`, built and deployed; the live appcast byte-identical to the feed's (`VERDICT: PASS`), its newest item 1.6 (14054); the page links `Variorum-1.6.dmg`. The site repo's commit: `dba6a73` on its master |
| This Mac's install | HERS, at her separate word: through Sparkle from the running 1.5, or the published DMG's app placed in `/Applications` behind a safety copy at a zero-instance window |

## The brief — STEP 0's WALK (one Opus walker; the orchestrator holds the stage claim)

**What this is.** `Tools/Release/release.sh`'s own first gate before anything is published: the
scripted first-run walk, both arms, on the production test road, with a Debug build of the
release commit, for the allowlisted Standard test account. It is also the first live round of
VX-1110's new sync round against the real server.

**Read first, in full:** `Tools/WalkKit/README.md` (the first-run walk's section and "Step-0
environment traps"); the header of `Tools/WalkKit/first-run-walk.sh` (its guards G1–G9, its
exits); CLAUDE.md's Environment section (the DEV store, the PROD TEST ROAD, the stage); this
file. You do not need the fix's record.

**The fences, none negotiable.**

- The stage claim is HELD for you by the orchestrator (claim name `vx-1110`). You never claim,
  renew or release it; if `Tools/stage status` stops showing it held, stop and report.
- The Debug app only, `io.lduarte.Variorum.debug`, at the path the orchestrator gives you. Never
  launch, quit, kill or type into anything under `/Applications`. If any Variorum instance is
  running before you start (`pgrep -fl 'Variorum.app/Contents/MacOS'`), stop and report.
- Test accounts only: the walk reads the allowlist itself and types secrets only through the
  `~/.variorum/bin` helpers. You never read, print, copy or type a credential yourself, never
  open the allowlist or `.env.supabase.local`, and never sign the app into any other account.
- Production is read-only except through the walk's own guarded acts (its pre-step and its
  cleanup leg, which reset ITS OWN allowlisted test account). You run no other production
  command. A STOPPED walk is never followed by a reset of your own: the stopped state is the
  diagnosis.
- Never touch the real container (`io.lduarte.Variorum`). Two folders are named `Variorum-dev`;
  yours is the DEBUG container's
  (`~/Library/Containers/io.lduarte.Variorum.debug/Data/Library/Application Support/Variorum-dev/`
  — confirm the exact path from the README before any rename).
- No commits, no pushes, no edits to tracked files. Your one write in the repo is your log,
  `notes/plans/vx-1110/step0-walk.md` (create it at the start, add to it as you go;
  repo-relative paths only inside it; no account address, no device id, no credential, no
  screenshot committed — captures stay in the walk's own gitignored folders).

**The steps.**

1. Record the time, `pgrep` (zero instances), `Tools/stage status` (held by `vx-1110`).
2. The dev slot aside WHOLE: log the md5 of every file in the Debug container's `Variorum-dev/`
   (names and sums into your log), then ONE rename of the folder to a sibling
   (`Variorum-dev.aside-vx1110-step0`). Never move files one by one. If the slot folder is
   absent already, say so and go on.
3. `Tools/WalkKit/first-run-walk.sh std --dry-run --app <the Debug app>` — the guards must hold.
   A refusal (exit 5) is reported with its sentence; fix only what the README says is the
   walker's to fix (never a grant dialog: a consent prompt is the author's).
4. `Tools/WalkKit/first-run-walk.sh std --app <the Debug app>` — both arms. Wait in the
   foreground for its exit. Keep the whole output in a log file outside the repo's tracked
   files (the walk names its own evidence folder).
5. **On PASSED (exit 0):** confirm zero instances; restore the dev slot by the REVERSE rename
   (remove the walk's own slot leftovers only as the README directs — the walk sets its own
   library aside beside the slot); verify every md5 against step 2's list; record the walk's
   PASSED line and its server checks' lines verbatim.
6. **On STOPPED (exit 4):** do not rerun at once. Record the stop's step and reason verbatim and
   where its captures are. Quit nothing by force: quit the walk's app by identity as the README
   says, after signing it OUT through its Account sheet if it is signed in (trap 2). Decide from
   the README's traps whether the stop is one of the three environment traps; if it is, cure
   exactly that and rerun ONCE. If it is not, or the rerun stops, restore the dev slot (reverse
   rename, md5s verified), leave production as it stands, and report: a product stop in a first
   sync round is a finding the release waits on.
7. One extra reading for the orchestrator, only after a PASS and only from the walk's own log
   (no new production command): the times of the set-up arm's "Turn on sync…" press and of the
   row's first "Synced", and of the join arm's the same.

**Your final message:** PASSED or STOPPED with the line verbatim; start and end times; the
dev slot restored and md5-verified (yes or what differs); zero instances at the end; the two
timings of step 7; anything the README did not cover.
