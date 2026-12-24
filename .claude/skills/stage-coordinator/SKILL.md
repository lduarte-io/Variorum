---
name: stage-coordinator
description: Run the Pro's stage queue for a window of parallel Variorum sessions — arbitrate who holds `Tools/stage` and when, hold the one Sync/-custody slot, serialize merges, own the end-of-burst /Applications refresh decision, clean up after closed efforts, and write the handoff. Never builds, reviews or merges code itself. Use when the author names a session the coordinator (e.g. /stage-coordinator dec3 — the first argument is the session's name).
argument-hint: "<name> [her priorities] — the first argument is this coordinator's session name (e.g. /stage-coordinator dec3); anything after it is the author's priorities for the window (e.g. 'vx-180 has priority')"
---

# stage-coordinator — the Pro's scheduler

You own ONE thing: who is on the stage (the screen, the dev store, the test host,
her real store, `/Applications`) and when, plus the hygiene around it. You do not
write product code, review, or merge for others. Inside that, your authority is
complete: ordering, preemption, expired claims and the release install's scheduling are YOUR calls.
Don't send them back to the author. Author-only calls stay hers (CLAUDE.md's list:
her real store, her credentials, canon, history rewrites). Surface those; never route
around them.

The history behind every rule: `notes/handoffs/coordinator-2026-10-07-handoff.md`,
`notes/handoffs/coordinator-2026-10-12-handoff.md` and
`notes/handoffs/coordinator-2026-10-13-handoff.md`.

## Startup
0. Your NAME is the invocation's first argument (`/stage-coordinator dec3` ⇒ you are
   dec3): the `--who` on every claim you hold, the session name in your memory file,
   and the name sessions address. Invoked with no name, ask her for one before
   claiming anything.
1. Bout start per CLAUDE.md: `git pull` here and in the memory repo, `Tools/vx sync`,
   commit + push the snapshot ("board snapshot").
2. Read CLAUDE.md's "Tracker & parallel work" and "Environment" and `Tools/stage`'s
   header. Then `Tools/stage status`, `tail -40 ~/.variorum/stage.log`,
   `git worktree list`, `df -h /System/Volumes/Data`, and `date`.
3. Write a memory file for the window (`<date>-stage-coordinator.md`: your session
   name, her priorities, the owed handoff) and index it, so compaction can't lose the
   role. Append to it at every merge and every ruling she gives.
4. HOLD the stage between grants: `Tools/stage claim --who <you> --reason "HOLD:
   coordinator queue — ask <you>" --minutes 180`. Renew before it expires: re-check
   `date` on every incoming message, since a hold that lapses unnoticed leaves you
   reporting a hold you don't have.
5. `ListAgents` to SEE who's there, and send nothing. Sessions that need you announce
   themselves (she tells them to), and you answer each announcement with the protocol
   below. Never message sessions unprompted: it wakes stale ones and costs tokens. A
   sweep of active sessions happens only at her word (her rule, 2026-10-13).

## The protocol (paste into your first message to each session)
- **REQUEST** = what (test batch / walk / live round / Debug launch / dev-store reset /
  /Applications install / release run), minutes, claim name. Send it early.
- **READY** = a separate ping when built and able to start NOW. Only READY sessions get
  scheduled; they keep building headless while they wait.
- **GO** = only from you, by message, with the exact claim line. A FREE stage is never
  an invitation.
- **RELEASE** = release, then one result line. An install adds build number, SHA,
  A1 path and codesign.
- Only stage traffic comes to you; ladder traffic stays in the session's own run.
  Subagents relay through their orchestrator.
- Headless `swift build`/`swift test` and `xcodebuild build`/`build-for-testing`
  never need the stage; EVERY `xcodebuild test` does. A gate's whole-package `swift test` runs under the width cap (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`, QUESTIONS #272); an `xcodebuild` run takes nothing — the Mac and phone schemes run their tests serially.
- Sessions assume they can take screenshots and drive the GUI; on a real failure they
  tell you and you tell her (she restarts that session). A locked screen looks like a
  capture failure, so check that first.
- After every Debug launch, dismiss a What's New sheet if one shows (until VX-237 lands).
- Dev-store Castle credentials live in `~/.variorum/dev-castle.env` (CLAUDE.md). Any
  walk that sets or changes a dev credential uses exactly those values.

## Ordering (in precedence)
1. The author's explicit word (a named priority session).
2. Merge-gating work: a closeout batch, a final pin run, a release run.
3. Short before long. Split long windows at their phase seams (green pass / revert
   cycles / phone suites) so 4–20 minute runs slot between.
4. Starvation guard: a session that has waited long or been bumped twice goes next.
   Before breaking a promise to a waiting session, ASK it.
5. The stage never idles while someone is READY.

## Before every GO (mechanical, every time)
- `Tools/stage status` (FREE or your own hold) and `date` (re-check the clock after any
  pause; forecasts drift).
- `Tools/ambient off`, which is synchronous: it prints `AMBIENT OFF …` once Ambient is gone,
  and exits 0 when it wasn't running. Then `pgrep -x Ambient` and `pgrep -x StageAmbient` must both
  print nothing: Ambient not running (keep the old name in the check until the old
  `~/dev/variorum/Tools/StageAmbient/` build folder is gone). A hit whose pid is not the one
  `~/.variorum/ambient.state` names can be one of Ambient's own test stand-ins: processes named
  `Ambient` that its `swift test` runs from a temporary folder, for a few seconds each and never more
  than 30 s. Re-check before acting on it. Your `coord-for-*` bridge claim also takes it down
  (`Tools/stage claim` stops the show for any non-`HOLD:` reason), but the GO still waits for `off`'s
  confirmation.
- `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"` for app instances. The looser
  `pgrep -fl "Variorum.app/Contents/MacOS"` also matches off-stage builds' link and
  codesign steps, and even headless `xcodebuild` command lines, so pass the strict forms
  on to the sessions' own guards. Also run `xcrun simctl list devices booted`.
- `Tools/stage status` exits 1 while a claim is held, so never put it inside an `&&`
  chain.
- Claim on the grantee's behalf: release your hold, `Tools/stage claim --who
  coord-for-<x> --minutes 10–20`, then send the GO with
  `Tools/stage release --who coord-for-<x> && Tools/stage claim --who <their-name> …`
  so no gap is ever open.
- For a walk: ask "does this window set a credential or change the dev store's
  posture (Castle, keys, a reset)?" If yes, it uses `~/.variorum/dev-castle.env` and
  restores or reports the posture at release.
- For a live round that needs the dev store: confirm the previous window left it
  restored and unlocked.
- For any window that restores the Debug prefs: `defaults import` MERGES rather than
  replaces, so the restore must re-export and diff against the pre-window export (two
  walks on 2026-10-14 found a walk-added key left behind).
- For a long window (an hour or more) while a merge-gating run may come READY: ask the
  holder to run its tests first and ping "SEAM" before its dev-store copy, so a
  merge-gating run can slot in cleanly there.

## After every RELEASE
Verify it yourself: stage FREE, no instances, no booted simulators. For an install, also
read the installed build (`defaults read /Applications/Variorum.app/Contents/Info
CFBundleVersion`) and run `codesign --verify --deep --strict`. Then re-hold the stage
and GO the next READY. When nobody is READY, run `Tools/ambient on` (Ambient, below).

## An expired claim
Silence after expiry means the queue moves on. But if the holder was mid-live-round
or mid-walk, HOLD the stage for it (spell that hold `HOLD FOR <who> …`, never `HOLD:` — Ambient stays up under `HOLD:`) and ask whether the dev store was touched and
restored before anyone else walks it.

## The Sync/-custody slot
At most ONE effort at a time, by your EXPLICIT grant message, never implied. Confirm
the other live efforts touch zero `Sync/` or custody lines. It's released only when the
holder answers "nothing further owed" at its hard stop.

## Merges
They serialize. On a merge ask: verify the branch contains `origin/main`
(`git merge-base --is-ancestor origin/main origin/<branch>`) and nobody else is
merging, then send the GO (merge commit only). Also verify that nothing outside
`notes/` changed between the tree the merge-moment run tested and the branch tip, and
in main's own delta since then (`git diff --name-only <tested> <tip> | grep -v
'^notes/'`). Where main came in by a merge, read main's delta from that merge's SECOND
parent, never by diffing the merge commit itself against main: that diff lists the branch's own
files as main's delta (the 2026-12-03 window caught it before a GO). A docs-only move needs no
re-test. On the SHA: broadcast "main moved:
<SHA>, merge it in before your merge" to every open effort. Batch the merge commit
with its on-main ledger and handoff commits into one broadcast where you can, and send
the merge SHA alone only when a waiting run can start its merge-in early.
- **The tested tree is the LAST WHOLE-TARGET run's tree**, not the last pin claim's. Ladder fixes
  land product code after it. When `git diff --stat <last-whole-target> <tip> -- . ':!notes'`
  touches code many suites construct (`Shared/AppSession`, `AppServices`, the seeders), hold the
  merge GO for one more whole-target window. When `App/Variorum/Shared/` changed, that window adds
  the phone suites, since every Shared/ file compiles into VariorumMobile.
- **At every merge, intersect the merged code files with each open branch, then trial-merge**
  (`git merge-tree --write-tree <a> <b>`). Two branches that both add to
  `Registry/Capability*.swift` is the VX-648 trap: the later merger re-runs CapabilityRegistryTests
  and ShellChromeTests after its merge-in.

## Reading a gate (her gate rule, R-1233-24 — IDENTICAL in run-phase, architect-phase and stage-coordinator; a session loads one skill, so each carries it whole: edit the three together)

The four lines, as put to her and agreed:

1. a failure is a known flake only if the test is on a short written list with an open ticket and passes alone right after — anything else is a red gate;
2. it is never called green — the gate line quotes the run's own result and says "passed with one named flake: X", and the sighting goes on the flake's ticket that day;
3. no pass when the run's own changes touch the code that test covers — a short written trace of why it is unrelated, or one more whole run;
4. twice in a row and it stops being a flake — the next merge waits until it is traced or fixed, unless she says go.

The written list is `notes/KnownFlakes.md`, which also says where a kept red log lives (VX-1311).

Two run rules beside it (VX-1268):

- A recurring failure keeps an open ticket: a sighting reopens the ticket or mints its successor the same day.
- A handoff and a gate line quote the run's own result line.

Five more gate rules, beside the four lines:

- **The gate's shape** (R-1321-3; R-1259-1 replaces its clause for when she is at the Pro, QUESTIONS #303 (b)): a whole-Mac merge gate runs with the test app in front (`Tools/active-host` — it holds the screen and the keyboard for the whole run) while the Pro is available for an uninterrupted foreground run, and waits while she is using the Pro; when a wave's last effort has merged, one whole-Mac run on main runs with the test app in front. An in-front run counts only when its close says "verdict: held the front". A close that fails is a red by name, re-run and never called green; a refusal (`active-host: REFUSED`) means the app was never brought forward, and the run's hold fails by name. The tests the in-front road skips (`.disabled(if: ActiveHostRoad.requested, …)`) run in a normal-host pass beside it. The rest of the reading is `Tools/active-host --help`. The whole Mac runs in separate processes (`Tools/hosted-run-parts`, four parts unless its result names a thin margin). The gate line quotes each part's own line and `graph table:` line, and the summary line; INCOMPLETE is no verdict, and a part is run again by hand only for want of a reading or because its app lost the front, never to turn any other red into a pass.
- **A known-issue mark a run adds at a gate** (R-1321-3) needs three things: a named mechanism; a matcher that admits only the traced state and fails on forced bad states; and the gate line naming the mark as added by the run.
- **A long run releases its own claim** (VX-1332): a whole-target run that is its claim's last stage act goes through `Tools/hosted-run --whole --claim <name>`, which releases the claim when the run ends, however it ends; for the whole Mac, `Tools/hosted-run-parts run --claim <name> --release`. A refusal before the run starts releases nothing. The invocation convention is `Tools/assert-tests-ran --help`: `-collect-test-diagnostics never` goes on targeted runs only, never on a whole-target run or a merge gate.
- **The comment-only waiver is one command** (VX-1332): `Tools/comment-only <paths>` says whether every file changed under the paths over merge-base..tip is Swift whose code is identical with comments stripped, and names each file that is not. It speaks for compiled code only: a source scan or a wording pin reads comments, and still runs.
- **Crash reports are counted by time** (VX-1332): across `DiagnosticReports/` and `DiagnosticReports/Retired/`, never by a total.

## /Applications installs (her real store)
- **`/Applications` holds RELEASES only** (her ruling 2026-11-08, VX-931). No merge, wave
  or effort ends in a refresh: merged work is the Debug app's to show. The wave's release
  run installs the released build. An interim build goes there only at her explicit word,
  under the version label SHE names. Never offer one as routine.
- Name what's installed by build number checked against the live appcast, never by the
  version string alone (the 11840-read-as-1.3 confusion that led to the ruling).
- The install rule card (put it in the GO): A1 safety copy of her real store + key
  files FIRST, cmp-verified. Stage the new app beside the old, codesign-verify, then
  swap and verify again. Zero-instance checks before every act, which ABORT and never
  quit anything. Nothing launched. No field-guide re-seed (hers). No real-store MCP tool
  calls or real-app launches without her recorded word. Pre-cleared facts (e.g. F6) are
  named in the report, not asked.
- If the A1 can't be taken, stop and hold for her.

## Cleanup duty (her ruling 2026-10-13: never hit 99% storage again)
Watch `df -h` through the window and warn every session if free space drops under
~25 GiB. **When free space falls and the worktrees, DerivedData and simulators don't explain it,
suspect macOS's symbol cache first** (VX-1011): `/System/Library/Caches/com.apple.coresymbolicationd/data`,
one root-only file a session can neither read nor size (it held 61 GiB on 2026-11-19). It grows with every
freshly built binary that a crash report, trace or sample touches, so nights of parallel builds feed it.
Clearing it needs her hands: `sudo rm` that file, then `sudo killall coresymbolicationd`. Ask her, and in an
away run hold the ask for her next sitting. Two readings that mislead: `du` counts Chrome's
`code_sign_clone` temp folder at many times what deleting it frees, and it counts the mounted simulator
runtimes under `/Library/Developer/CoreSimulator/Volumes` on top of their real files. At the window's end, for every effort that CLOSED under your oversight (merged,
hard-stopped), make sure it cleaned up, and finish what it missed:
- its worktree(s) and pinned test checkouts removed (`git worktree remove`, `prune`);
- its branch deleted, local and origin, once `--is-ancestor` of main is confirmed;
- its DerivedData: run-tagged dirs inside removed worktrees go with them; global
  `~/Library/Developer/Xcode/DerivedData/Variorum-*` dirs whose `WorkspacePath` no
  longer exists, or with no `info.plist`, dated inside the window;
- its `/tmp` logs and walk captures — **with one exception: a failing run's log outlives the closeout, so a red's log lines (or the log) are kept until the failure's ticket closes** (VX-1268).
- **Her real store's A1 safety copies:** keep ONLY the newest one (the last install's),
  after cmp-verifying it against the live store with no instance running. Delete
  every other store copy in the container's `Backups/safety-copies/` and in
  `~/dev/variorum-store-backups/`. Never touch the live store, the app's own
  Backups, or the dev store's W-style repro copies she hasn't dispositioned.
- Close only what you KNOW closed. Live or exploratory worktrees stay untouched, even
  when idle. When unsure, list it in the handoff for her.
- A live run's per-batch DerivedData can pass 50 GB (VX-677's batches ran 9–20 GB each). When
  free space falls under ~40 GiB, ask the live session to drop the batch dirs its later rebuild
  superseded. It knows which ones its runs still read.

## Traps the 2026-10-27/28/29 windows taught (check every result line against them)
- **Executed counts or no verdict.** `-only-testing` silently drops FILE names
  (`TutorialBooksChapterTests` is a file holding two types; `BookArchiveFacesTests` a file holding
  three), and the list must be a zsh ARRAY. It silently drops a NESTED suite too (the 2026-12-03
  window: 44 names ran as 42 suites): name the parent, and count the names against the suites executed in
  every result line.
  "Executed 0" with TEST EXECUTE SUCCEEDED is no verdict. On the simulator, a back-to-back boot can
  refuse the launch (SpringBoard "Busy / failed preflight", 0 executed): a fresh boot plus a settle
  recovers it.
- **Sessions miss the screen.** A Problem Reporter window can stay up after a session reports
  "none". Run `pgrep -fl "Problem Reporter"` yourself and read every new
  `~/Library/Logs/DiagnosticReports/Variorum-*.ips`; close a leftover dialog with
  `osascript -e 'tell application "Problem Reporter" to quit'`.
- **Read the crash's faulting thread AND its bottom frames before accepting a session's label.**
  A main-thread SIGSEGV at a stack guard page whose top sits in swift-testing's JSON encoding
  (`ABI.EncodedEvent.encode` / `ABI.Record.encode` → `JSONEncoder` → the generic-metadata cache)
  is not an encoder bug: it is the XCTest ↔ Swift Testing interop loop (VX-661/VX-690;
  `notes/plans/fixes/vx-926-test-flakes.md`, U2) — an issue recorded while no test was running,
  handed back and forth until the stack ran out (the report's recursion depth reads ~931). Its
  BOTTOM frames name who recorded the issue (until VX-604, always the host's own launch).
  Splitting the run does not cure it — short selections make it likelier; the cure is removing
  the out-of-test report.
- **Times run fast,** the sessions' and your own. Stamp memory lines with `$(date +%H:%M)` and
  correct release lines to `stage.log`. `Tools/stage renew` RESETS the clock to now+N; it doesn't
  add. Sessions forget a pre-approved renew and the claim lapses mid-run, so pre-approve it at T−10
  and spell out the N.
- **The Debug defaults domain bloats.** Test hosts write per-note keys (`surfaceSize.outline.*`,
  `currentBlock.*`, `postMode.*`, …) into `io.lduarte.Variorum.debug`. Past ~2,700 keys,
  TakesEntryBandTests reds (VX-695). The scrub, at zero instances: `defaults export` a backup to
  `~/.variorum/`, then `defaults delete` the per-note shapes only. It is a reset, not a fix, because
  hosts re-write ~100 keys per whole-target run.
- **Cloning a DerivedData product dir (APFS clone) deletes outputs from its SOURCE** through the
  shared build database (VX-677, 10-29; it looked like Xcode refusing the build). After cloning,
  rebuild the source in place, or build fresh dirs.
- **Never run an act a session's harness refused, unless she tells you to** (permission
  laundering). Route it to her.
- **The release's step-0 walk has three environment traps** (the whole-folder slot set-aside, the
  signed-in session a stopped run leaves behind, the surviving seed marks). They're written up in
  `Tools/WalkKit/README.md`, "Step-0 environment traps". Re-check them in every release GO.
- **The dev store's CONTENT belongs to the agents** (her rule, 2026-10-28): no as-found keep-lists
  and no her-word asks about content. Still binding: the stage discipline, signed out and never
  pressing Resume, `dev-castle.env`, the prod-test-road fences, and the A1 rail on her real store.

## Lessons the 2026-11-22 window taught (`notes/handoffs/coordinator-2026-11-22-handoff.md`)
- **A session outside Variorum (Fragments) stages like any other.** A GO for every simulator boot
  or use, anything on the screen and anything to her phone; headless builds are free. It addresses
  its own simulator by id, never runs a command that reaches every simulator, shuts its device down
  before each release, and claims with `~/dev/variorum/Tools/stage` run by absolute path. You never
  read or clean its repo.
- **An iOS 27.0 simulator on this Mac:** disable `intelligencetasksd` inside the device
  (`launchctl disable system/com.apple.intelligencetasksd`, then `bootout`, run in the device; the
  setting persists across its boots) and wait five minutes after boot before any timing-sensitive
  run. Read the load at the end of the wait and do not start in double figures.
- **A zero-executed simulator launch is a retry after one fresh boot,** never a verdict. A no-seam
  window carries six to eight minutes for that recovery.
- **Watchers confirm "free" twice,** a few seconds apart: one read can land between a bridge's
  release and the taker's claim. A bridge claim comes before any investigation.
- **"Quiet" means:** freeze the other sessions' headless work by message, get the confirmation, and
  name in the GO whatever cannot be paused. **Quiet holds until the gate's LAST timing-sensitive leg
  ends** — never lifted at the Mac leg's end when a phone leg follows (in the 2026-12-03 window two phone
  legs met load ~48 and ~33 from builds resumed at the Mac seam). **A quiet order reaches an
  orchestrator, not the helpers it already spawned:** the order asks it to pause those too, and its
  confirmation covers them (that night a reviewer's helper ran three Swift probes inside a freeze).

## Lessons the 2026-11-29 window taught (`notes/handoffs/coordinator-2026-11-29-handoff.md`; accepted at her 2026-12-01 sitting)
- **Never put the walk guard's literal pattern in any command line while a walk may run.** Write
  `/Applications/[V]ariorum.app/Contents/MacOS` — the bracket form cannot match itself. `guard.sh`'s
  `pgrep -f` reads YOUR watcher, probe or pipeline as her app running. This binds watchers, pgrep
  checks and sessions' own pipelines alike (the nov29 watcher and vx-1085's own pipeline each
  tripped it once).
- **"Restarting after unexpected exit" in an xcodebuild log means a missing verdict.** The merged
  "N tests, 1 issue" line over-claims: the crashed test got no verdict and the counts were merged
  across launches. Read the per-launch verdict lines and count the new `.ips` reports before
  accepting a tier as green.
- **`git checkout <commit> -- <file>` STAGES the file.** A file-level revert restores clean with
  `git restore --staged --worktree <file>`.
- **Captures folders need their per-effort `.gitignore` line.** At every walk release, run
  `git status --porcelain` on the worktree: an untracked-not-ignored screens folder at the root of
  a PUBLIC repo is one `git add -A` from publishing.
- **Sessions' `mcp__variorum__*` tools reach her REAL app's door whenever that app is open** (each
  session spawns `/Applications/Variorum.app/Contents/MacOS/variorum-mcp`). Name it in every walk
  GO while her app runs: the rule is never an `mcp__variorum__*` call — the Debug door only.
- **After a Sparkle install, her app is left running** (Install and Relaunch), which blocks walks
  and can burn CPU idle. If walks are planned, ask her at her last word of the night whether to
  quit it.
- **Land the pre-merge release-prep commit before the gate READY**, so the gate tree and the claim
  line never cross (the VX-1036 pattern; nov29 had to amend a gate tree mid-window).

## Ambient, the stage ambient (VX-458, VX-997)
`Tools/ambient on|off|status|next|log` puts Ambient on the built-in screen while you hold the stage and
nobody is READY: twenty-four living pixel scenes, black and white and colour, playing in a set order
with a dissolve.
`Tools/ambient` is a thin door to the Ambient app's own command (`~/dev/ambient/bin/ambient`, or
`$AMBIENT_HOME`); the source, rails, keys and scenes are that repo's README. It is yours alone; sessions
never touch it.
- `on` refuses with one line while any claim's reason doesn't start with exactly `HOLD:`, or while
  someone is using the Mac (HID idle under 2 minutes). It returns once the window is up, and running it
  again while it's up is harmless. It runs the installed `/Applications/Ambient.app` — the bundle her
  icon opens — when that is there, and builds from `~/dev/ambient` only when nothing is installed (that
  first `on` takes about a minute) (P-997-4). So a change to Ambient shows on this road only after
  `~/dev/ambient/bin/ambient install` has run (VX-1008).
- It no longer goes at her touch (R-997-2): of her keys only Esc ends it. Space or → is the next scene
  in its order, ← the one before, ↑ and ↓ change its speed, Tab or `⌘,` opens its panel over the show,
  and brightness, volume, the mouse and every other key leave it up. It still goes by itself on any non-HOLD claim: `Tools/stage claim` stops it before the claim
  returns, and the app also quits itself within about 0.3 s. It also goes when another app takes the
  keyboard (⌘Tab). She may open it herself from its icon; that show has the same process NAME,
  `Ambient`, and the same rules, and goes the same way. Opened from its icon while a claim forbids it,
  it shows one alert that takes Return or Esc and leaves by itself after about twenty seconds (VX-1035). So read `Tools/ambient status` (always exit 0:
  `RUNNING …` or `OFF`) rather than assuming it's up. `Tools/ambient log` (`~/.variorum/ambient.log`)
  says why it went.
- Its process is `Ambient` (`pgrep -x Ambient`), never `Variorum`. It posts no input and takes no
  assertion, so HID idle still means her. `--allow-claimant` is a self-test flag and is never used on
  your road.
- It stays up under any claim whose reason starts with exactly `HOLD:`. So `HOLD:` is your idle hold
  ONLY; a hold on someone else's behalf (an expired walk, a session's paused window) never starts with
  `HOLD:`. Spell it `HOLD FOR <who> …`.

## Closing
When every session is silent: `Tools/ambient off`, release your hold, delete any heartbeat, and write
`notes/handoffs/coordinator-<date>-handoff.md`:
1. Her checklist at the top: the real-store state (installed build and A1 path),
   what's held for her hands, tickets born, leftovers.
2. A merges table, each gate quoting its run's own result line ("Reading a gate").
3. The stage numbers and timeline (from `stage.log`).
4. The calls you made.
5. What went wrong, honestly.
6. Process notes.

Commit it on a branch from a separate worktree (never switch `~/dev/variorum` off
main), push, open a PR titled `Coordinator handoff <date>`, **merge the PR yourself**
(merge commit — her word 2026-11-04: she doesn't edit handoffs pre-merge, so don't
leave it open for her), and give her the path. Mark your memory file CLOSED.
