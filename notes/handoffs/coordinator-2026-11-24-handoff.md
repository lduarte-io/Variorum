# Coordinator handoff — 2026-11-24 (session `nov24`, the Pro)

The window opened at 17:28 on 2026-11-24. The last session left the stage at 17:58 on 2026-11-25. After that I
held the stage with the dev store fenced for your look, then paused at your word, and closed on 2026-11-28 when
`nov28` took over. Five efforts used the stage:
- VX-1045 (the Nov 24 sitting, and the 1.5 release);
- VX-1013 (the open waiting on the far backup folder);
- VX-1082 (the fixes from your Nov 24 use);
- VX-1036 (organizing inside a book);
- VM-260 (the phone's look).

Ten PRs merged and 1.5 was released and installed. Only VM-260 is still open.

Your words at kickoff: "you will be nov24"

## Your checklist

1. **Your real store and `/Applications`.**
   - **What's installed.** `/Applications/Variorum.app` is the published 1.5 (13416). VX-1045 installed it at
     18:46 on Nov 24 from the published DMG, at your word. It passes `codesign --verify --deep --strict` and
     Gatekeeper, and its build number matches the live appcast's newest entry.
   - **The one A1 safety copy kept** is `Backups/safety-copies/A1-20261124-pre-1.5-install/` in the app's
     container. Its six files were cmp-identical to your live store at zero instances, so I deleted the older
     `A1-20261110-pre-1.4-refresh`.
   - Nothing else touched your store.
2. **Your look at the dev store, now underway.**
   - **The app:** the Debug build at
     `~/Library/Developer/Xcode/DerivedData/Variorum-dnpxwqhpxdqrdjbunktnzoahckpd/Build/Products/Debug/Variorum.app`.
     It was built from main `73d2d9738`, which is VX-1036's merge; this is your Xcode Run's own DerivedData.
   - **Where to look:** what was dressed, and where tags show, is in `notes/handoffs/vx-1036-handoff.md` ("Your
     look"). It starts at Bookcase ▸ Harbour notebook.
   - **The fence:** no Debug launch, no walk and no Mac app-suite run until you say "done looking". nov28 holds
     the stage with the fence in its reason.
   - **The put-back:** once you're done, the session you tell "done looking" returns the dev store to its resting
     posture, using that same list.
3. **Waiting on your hands, in order:**
   - **"Done looking".** It unblocks VM-260's last gate leg: one window of the WHOLE Mac target, about an hour,
     already built. Its phone side is green on `a8c0a49ad`. Then its merge. It resolves its own `.gitignore`
     conflict with main.
   - **The 1.6 release notes.** `ReleaseNotes-1.6.md` is on main, and VX-1036's handoff carries the draft. Your
     rule is that the notes go to you in chat for approval before any release run. Then `release.sh --version 1.6
     --stop-before-appcast`, with main frozen from its GO to its RELEASE. Then the publish and the install, each
     at your word. The version label is still provisional and yours to name. The release was not made overnight.
     I held it for the notes approval, and because you said "there might be some changes needed once I see it
     live".
   - **VX-1092 (Needs Lillian):** protecting main on GitHub. It recommends a ruleset that blocks force-pushes and
     deletion with no bypass, and turning off squash and rebase merges. It recommends against "require a PR",
     because sessions push as you, and that would block the board snapshots, your doc commits and the kickoff
     rows. Today main has no protection and no rulesets, and squash and rebase merges are allowed.
   - **The overnight provisional rulings** in `notes/QUESTIONS.md`: #283 (VX-1013's bundle, which your sitting
     accepted; VX-1090 ruled option (b)), #284 (A-1082-1, your "provisionally seems fine" on the bookcase symbol)
     and #285 (VX-1036's).
   - **VX-1075's tooltip, by hand.** VX-1082's gate walk could not raise a tooltip with a synthetic pointer. The
     control was silent too, so that one row waits for your own hover.
   - **Linear's close automation set you as assignee** on VX-1013 and VX-524 when they moved to Done. Both still
     show you. The sessions set none, and the MCP could not clear it. Clear them by hand if you want.
4. **Tickets born.** I filed one, VX-1092. Each effort's own handoff lists its tickets by priority:
   - VX-1045's sitting: VX-1045–VX-1073;
   - VX-1013: VX-1089, and VX-1090 (ruled);
   - VX-1082: VX-1091 (closed by VX-1036's measurement) and VX-1094 (your Task, the hover);
   - VX-1036: VX-1093 (a latent same-class flake on main) and VX-1095 (a pre-existing capture-pill lag);
   - VM-260: VM-281 (now In Progress inside VM-260, whose G-3 fix proved the walk road on its tip) and VM-284.
5. **Leftovers I did not clean, and why:**
   - **VM-260's things (still open):** the worktrees `~/dev/variorum-vm-260` and `~/dev/variorum-vm260-walk`
     (detached, five uncommitted files), the simulator `vm260-walk`, and 47 global DerivedData folders from Nov
     25 with no `info.plist` (1.31 GB). Those 47 are its `test-without-building` runs; 46 of them name its
     worktree or devices. All of these go at its close.
   - **Dormant, never announced to me:** the worktrees `~/dev/variorum-vm-44` and `~/dev/variorum-vx-1033`.
     vx-1033 will conflict with main in `notes/SurfaceContracts.md` (docs only); its later merger resolves it. It
     never asked for the stage, so the main-moved broadcasts didn't go to it.
   - **From before this window, so yours:** 15 global DerivedData folders with no `info.plist`, dated Nov 12 (14
     folders) and Nov 15 (one, 756 MB, with `SourcePackages`). That's 0.86 GB in all. They look safe to delete,
     but I didn't, because they predate my window.
   - **Free space:**
     - 155 GiB at the start.
     - A low of 69 GiB at 13:46 on Nov 25.
     - 103 GiB after VM-260 pruned its superseded builds.
     - 98 GiB now.

## Merges

All merge commits, each at my GO except #28.

| PR | Merge | Effort | What | Gate |
|---|---|---|---|---|
| #22 | `83a15ac0e` | VX-1045 | the sitting: five skill lines, `.gitignore`, the 1.5 notes | WhatsNewTests 11/11 on the build with the rewritten notes |
| #23 | `e8c956b5e` | VX-1045 | the sitting's close | notes only |
| #24 | `f797edef6` | VX-1045 | your confirmations after the close | notes only |
| #26 | `ba42ddc53` | VX-1036 | the design: plan, handoff, mockups, in-flight row | notes only |
| #27 | `5ca093319` | VX-1013 | the open no longer waits on the far backup folder (custody class) | whole Mac 6450 tests / 1116 suites (14 known; one VX-953 flake, green alone) + whole phone 1226/215, 0 failed |
| #28 | `1a7b0d444` | VX-1013 | QUESTIONS #283 addendum | notes only — merged WITHOUT a GO (below) |
| #29 | `9a6868836` | VX-1082 | eleven fixes from your Nov 24 use | whole Mac 6532/1132 (14 known; three flakes, each green alone) + whole phone 1226/215, 0 failed + the gate walk |
| #30 | `09d11c127` | VX-1082 | QUESTIONS #284 addendum | notes only |
| #31 | `73d2d9738` | VX-1036 | inside a book: four batches, VX-1091 closed | whole Mac 6652/1158, 0 failed (14 known) + whole phone 1226/215, 0 failed |
| #32 | `5c0d2f930` | VX-1036 | its handoff with your look filled in | notes only |

- **The 1.5 release.** VX-1045 ran `release.sh --version 1.5` on `83a15ac0e` from 18:26 to 18:35 on Nov 24, with
  main frozen. That made build 13416, notarized and stapled, with the shipped bytes verified 58/58. It published
  at 18:44 at your word ("ok go ahead and publish this and push it over sparkle and all that.") and installed at
  18:46.
- **Commits outside the queue.** Main also took in-flight-row and board-snapshot commits, all inside `notes/`.
  I checked each merge's tested tree against main's delta outside `notes/`, and every one was empty.

## Stage numbers and timeline

These come from `~/.variorum/stage.log`.

- **Grants:** 29 session windows, each handed over through a bridge claim (31 bridges, 14 minutes in all).
- **Stage time:** sessions held the stage for 787 minutes (13 h 7 min).
- **Gaps between holders:** between a release and the next claim, the stage read free for 631 seconds in all,
  115 seconds at most.
- **Unattended gaps:** my own fenced hold lapsed unnoticed twice, and nobody claimed in either gap:
  - at 22:06:52 on Nov 25, for 5 seconds;
  - at 02:30:39 on Nov 26, for 61 minutes. The log has my re-claim at 03:31:40. My working note said 02:30, but
    the log is right.
- **The last hold:** it ran out at about 07:31 on Nov 26. The log stamps that expiry at 23:21:45 on Nov 27, the
  next time anyone read the lock.
- **The 2.5 days that followed:** nothing ran and the fence stood as a rule. nov28 re-took the fenced hold at
  17:00:30 on Nov 28.

| Session | Windows | Minutes held |
|---|---|---|
| vm-260 | 9 | 266 |
| vx-1082 | 7 | 246 |
| vx-1036 | 7 | 179 |
| vx1013-gate | 2 | 80 |
| vx-1045 | 4 | 16 |

| From | To | Min | Who | What |
|---|---|---|---|---|
| 24 17:47 | 17:54 | 6.7 | vx-1045 | release step 0: FirstRunDrillTests 11/11, the first-run walk (both arms) |
| 24 18:24 | 18:25 | 0.3 | vx-1045 | WhatsNewTests on the rewritten 1.5 notes |
| 24 18:26 | 18:35 | 8.7 | vx-1045 | `release.sh` 1.5 (13416) + the appcast — main frozen |
| 24 18:45 | 18:46 | 0.7 | vx-1045 | `/Applications` install of the published 1.5 behind an A1 |
| 24 23:17 | 23:27 | 10.2 | vx-1082 | batch E: editor suites, then a revert cycle |
| 25 00:32 | 01:10 | 37.5 | vx-1082 | batch S: 102 suite types, four revert cycles |
| 25 01:10 | 01:44 | 34.2 | vm-260 | batch 1a: red-on-old ×3, the phone target, Mac suites |
| 25 01:45 | 01:53 | 8.1 | vx1013-gate | 154 Mac suite types, then a dev-store launch walk |
| 25 01:54 | 02:04 | 9.9 | vm-260 | batch 1a: the keyboard-reveal UI test re-run on a fresh device |
| 25 02:06 | 03:17 | 71.4 | vx1013-gate | merge gate: the whole Mac target, then the whole phone target |
| 25 03:18 | 03:22 | 4.0 | vx-1082 | batch D green pass (released at its seam) |
| 25 03:22 | 03:32 | 9.2 | vm-260 | batch 1a walk (slotted at VX-1082's seam, with its agreement) |
| 25 03:32 | 03:55 | 23.0 | vx-1082 | batch D revert cycles |
| 25 03:57 | 04:37 | 39.3 | vx-1036 | batches 1–2 acceptance: pins, suites, walk |
| 25 04:37 | 04:51 | 13.9 | vx-1082 | batch B: 42 types, three revert cycles |
| 25 04:52 | 04:55 | 2.6 | vx-1036 | acceptance-fix re-run, five suites |
| 25 04:56 | 06:01 | 65.0 | vm-260 | consolidated legs (renewed once; its unrequested batch-3 legs cut) |
| 25 06:01 | 06:07 | 5.7 | vx-1036 | one-suite re-run, BookOutlineTravelTests 4/4 |
| 25 06:08 | 08:08 | 120.1 | vx-1082 | merge gate — EXPIRED silent (the usage limit, below) |
| 25 09:53 | 10:13 | 20.0 | vm-260 | final legs of the night's batches |
| 25 10:13 | 10:50 | 36.9 | vx-1082 | merge gate re-run: whole phone, the solo re-runs, the gate walk |
| 25 11:00 | 11:40 | 40.0 | vx-1036 | batches 3–4 acceptance on a snapshot: 309 suite types + walk |
| 25 11:43 | 11:44 | 0.7 | vx-1036 | a ladder finding confirmed red on its pins-only tree |
| 25 12:04 | 13:19 | 74.2 | vx-1036 | merge gate: the whole Mac target, then the whole phone target |
| 25 13:26 | 13:42 | 16.6 | vx-1036 | dressing the dev store for your look — the fence after |
| 25 14:11 | 14:21 | 10.2 | vm-260 | simulator-only red-on-old legs (the fence: no Mac legs) |
| 25 14:57 | 15:56 | 59.5 | vm-260 | merge gate, simulator legs — not green (a host crash, a source-scan red) |
| 25 16:35 | 17:15 | 40.0 | vm-260 | merge-gate re-run, simulator legs |
| 25 17:41 | 17:58 | 17.7 | vm-260 | the last phone window — the phone side GREEN on `a8c0a49ad` |

## Calls I made

- **Merge-gating work went before batch work.**
  - VX-1045's chain ran in its order: merge, then `release.sh`, then the install. Main was frozen from the
    release's GO to its RELEASE, and my own snapshot commits stopped too.
  - VX-1082's merge gate went ahead of VM-260's queued legs at 06:00. VM-260 had renewed itself and added batch-3
    legs to its window that weren't in its REQUEST, so I had it finish the leg it was on and release. It
    re-asked for those legs later.
- **I held #27's merge GO** until VX-1013 had run the whole Mac target and the phone suites. Its gate had been 154
  selected suites, and its diff touched `Shared/AppBootstrap.swift` and eight `Shared/Protection` files. By the
  skill's rule, that owes both whole targets. For the same reason I told VM-260 that its Mac leg must be the
  whole target, not nine suites: its branch changes Shared/ code the Mac runs, including the status seam
  (`StatusCenter.swift`), `OpsRefusalTable`, `RefusalWords`, `AuthViews`, `SyncStatusViews` and
  `SharedPageStyle`.
- **I treated the 1.5 install as the release run's own install** of the published build, not an interim build.
  VX-1045 told you how it read your sentence.
- **GOs waited for heavy headless builds** to finish: a load of 17.8 at 23:10 from VX-1013's `swift test`, and 163
  at 02:04 from VX-1036's build. From 03:54 my standing rule was that heavy headless jobs run under `nice -n 15`,
  one per effort, while the stage holder's own runs stay un-niced.
- **I asked before I bumped anyone.**
  - VX-1082 accepted VX-1013's merge gate going first.
  - It agreed to VM-260's 25-minute walk at its batch D seam, and asked for a settle minute before its revert
    cycles.
  - I kept a promised slot for VX-1036's ten-minute re-run.
- **Fresh simulators instead of a locked device.** The phone-suite device's library sits at a Castle passphrase
  lobby. Unit suites don't care, but UI tests that need the shell can't run there. I created a fresh iOS 26.2
  iPhone 17 Pro for those windows rather than unlock it with unknown values; the Mac dev store's credentials are
  not the phone library's. I made six of them (`vm260-suites`, `-suites2`, `-rol`, `-gate`, `-gate2`, `-gate3`),
  and all six are deleted. `vm260-walk` stays until VM-260 closes.
- **At VX-1082's silent expiry at 08:08,** I didn't steal its claim; the queue moved on. When I read the session
  panes read-only, they showed the usage-limit banner. So I voided VM-260's untaken GO, re-held the stage, and
  told you.
- **At 10:58 I held VX-1036's GO.** HID idle read 10–12 seconds twice, so someone was at the Pro. It went at your
  "ok go ahead i'm off the pro".
- **The Sync/-custody slot.** I granted it to VX-1013 explicitly at 22:24 on Nov 24, and it was released at 03:20
  on Nov 25 at its "nothing further owed". You chose to run the mobile sync run in a later wave ("i'll just wait
  to run the mobile sync run later"). The slot is FREE. Its next claimants are that run and VX-1085 (lanes), both
  in a later wave.
- **No broadcasts to efforts that never announced.** vm-44 and vx-1033 were dormant all window and never spoke to
  me, so they got no main-moved broadcasts (no proactive sweeps).

## What went wrong

- **The usage limit stalled every orchestrator, from about 07:30 to 09:53 on Nov 25.**
  - VX-1082, VM-260 and VX-1036 all hit the Fable limit. VX-1082's merge-gate claim ran its full 120 minutes and
    expired with no RELEASE.
  - Its whole-Mac run had finished cleanly, but the session couldn't read or report it, and the gate walk never
    started.
  - I first asked for its status at 07:41, 93 minutes in. Asking about 60 minutes past a stated seam would have
    found the cause sooner.
  - You restarted all three on Opus at 09:52.
- **#28 merged without a merge GO.** VX-1013 also created that branch briefly in `~/dev/variorum`'s checkout. It
  was notes only, and I verified the checkout was back on main and clean, with the branch deleted on both sides.
  The session recorded both points in its lessons.
- **My fenced hold lapsed twice** (gaps above). The renew timer was an until-loop, and it fired late, likely
  because the Mac slept: once 17 minutes late, once 34. Nobody claimed in either gap. I moved the timer to T−40.
- **The `-only-testing` trap hit twice and was caught both times** by checking executed counts.
  - VX-1036's suite lists named FILES in 31 places, so its first pass ran short. The second pass ran the real
    types.
  - VX-1082's first solo re-run used a file's word and ran nothing. It was re-asked by type name.
- **Sessions reported release times wrong:** VM-260 said about 06:20 when the log says 06:01:14, and about 14:24
  when it says 14:21:59. I corrected the record from `stage.log` each time.
- **VX-1036 first tried to commit its handoff straight to main.** The harness refused, rightly, and it went
  through PR #32.

## Process notes

- **The Debug defaults domain stayed small:** 1,356 to 1,364 keys all window, against VX-695's trap at about
  2,700.
- **Swift Testing reports suites by display name** (`@Suite("…")`), so a grep for type names can't count them in
  a log. VX-1013's gate showed 154 names against 148 suites; the difference is support and nested types.
- **Global DerivedData folders with no `info.plist`** are what `xcodebuild test-without-building -xctestrun`
  leaves behind, one folder per run. VM-260 made 47 in a day. A coordinator's close sweep should expect them and
  attribute them before deleting.
- **Proposed skill lines, not landed.** These change how the next coordinator works, so they wait for your word:
  - **Silent holders:** "If a holder is silent 60 minutes past a stated seam, ask. If it is still silent, read
    its pane read-only for a usage-limit banner before the claim expires."
  - **Renew timers:** "Set the renew timer at T−40, and re-read `Tools/stage status` on every wake. A sleeping
    Mac fires timers late."
