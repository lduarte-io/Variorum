# Coordinator handoff — 2026-11-28 (nov28)

The nov28 stage window ran from Nov 28 17:00 to Nov 29 about 05:15 on the Pro. It took over from nov24, which
closed with its own handoff (PR #33). Three efforts merged: VM-260, VX-1101 and VX-1110. **1.6 is built and
notarized, but not published**, and is waiting for you in the morning. A new coordinator runs the stage for
the publish.

## Your checklist

- [ ] **The 1.6 notes.** `App/Variorum/Variorum/Features/WhatsNew/ReleaseNotes-1.6.md` holds VX-1101's four lines
  and VX-1110's lines. They are drafted, not yet approved by you. You said tonight to build first and read them
  in the morning. **If you change a line, 1.6 has to be rebuilt**, because the notes are built into the app. The
  rebuild only runs once the unpublished `~/Library/Developer/Variorum/Releases/1.6/` is set aside, at your word.
- [ ] **Publish 1.6**, with VX-1110's session and the new coordinator. Its handoff is
  `notes/handoffs/vx-1110-handoff.md`, under "Running the release".
  - **Built:** 1.6 (14054) at main 91812f834. Apple notarized the app and the DMG (accepted, 0 issues), both
    are stapled, and Gatekeeper accepts them. I re-hashed the DMG and re-checked the signature myself.
  - **The DMG:** `~/dev/variorum/App/Variorum/DerivedData/release/release-1.6-20261129T120005Z.noindex/Variorum-1.6.dmg`,
    sha256 `b384b1e3ef1908a90bf66beb64b9b18cfa2ec4a15a4d6dcf51b67f811daa9e72`. **This is the only copy. Never
    sweep that folder before publishing.**
  - **Remaining:** the appcast step reads your Keychain, so it runs with you at the Mac:
    `Tools/Release/make-appcast.sh --release --dmg <the DMG> --version 1.6 --build 14054 --notes <ReleaseNotes-1.6.md>`.
    After it come the site, then this Mac's install, each at your word. The install needs a fresh A1 safety copy
    first.
- [ ] **VX-1115, before 2026-12-06.** This is the purge's lineage rule. The abandoned device rows on the server
  stay where they are until you decide it. Details are in VX-1110's handoff, along with QUESTIONS #287.
- [ ] **VX-1094: hover the shared mark by hand.** It's back in Todo and yours; an automated pointer raises no
  tooltip.
- [ ] **Lost captures.** VX-1036's screens (`notes/plans/vx-1036-screens/`, which its handoff pointed you at) were
  deleted along with its worktree in nov24's cleanup, and no copy survives. vm-260's screens were copied to the
  main checkout before its worktree went.
- [ ] **Older leftovers, yours to decide:**
  - Fifteen no-info.plist DerivedData folders from Nov 12–15 (877 MB), still there as nov24 left them.
  - `~/dev/variorum/App/Variorum/DerivedData/first-run-walk/run-20261125T004956Z-std`, an older step-0 run.

**Your real store:** `/Applications/Variorum.app` is 1.5 (13416) and was untouched tonight. It has exactly one A1
safety copy:
`~/Library/Containers/io.lduarte.Variorum/Data/Library/Application Support/Variorum/Backups/safety-copies/A1-20261124-pre-1.5-install`.

**`/Applications/Ambient.app`** is now **627** (it was 573). The stargazing.tech session reinstalled it at your
word, from Ambient's main at 272bd32, with the planets' secret clicks. It was off when I closed.

**The dev store:** VX-1101 put it back at your word. These went to the Trash, with nothing purged:
- Harbour notebook and its notes,
- the three #garden Pool notes,
- one empty garden-log note.

The tags "tides" and "weather" were deleted.

Kept because they read as yours: the Pool note "hi there what's up" (with its tag "quick test"), the tag "i like
this", a second empty Nov 25 garden-log note, "The long and winding chronicle of the garden…", and the restored
field guide.

**OWED: delete those test notes.** Her words, Nov 29: "the dev store doesn't need to keep notes that read as
mine. they were test notes and can be deleted." The next session to touch the dev store, under a stage claim,
deletes them: the Pool note "hi there what's up", the tags "quick test" and "i like this", the second empty
Nov 25 garden-log note, and "The long and winding chronicle of the garden…". It keeps the restored field guide,
which is seed content, not hers. The Debug app stays signed out.

Two differences left over from walks:
- harbour review's Arrivals read 2 where they read 3, because a walk seated a note there and removed it again,
  which leaves that pair decided;
- the step-0 walk set the slot aside and restored it byte for byte (243 files).

The Debug app is signed out, and Resume was never pressed.

## Merges

| PR | Effort | Merge commit | What |
|---|---|---|---|
| #33 | nov24 | e0277d4df | nov24's handoff (its own merge, at my start) |
| #34 | VM-260 | b6f3ec7ca | the phone's look |
| #35 | VM-282 | 080175732 | the Fable round's two doc fixes (notes) |
| #36 | VM-260 | 07cc70996 | QUESTIONS #286 addendum 1, your phone answers (notes) |
| #37 | VX-1101 | 2e5a575f1 | inside a book, second pass |
| #38 | VX-1101 | 77f26a0ca | the run-finals SHA line (notes) |
| #39 | VX-1101 | e02dda15c | your answers to its handoff (notes) |
| #40 | VX-1110 | 91812f834 | the Mac's near-constant Syncing; **the 1.6 build commit** |
| #41 | VX-1110 | 3b85dcf3a | the release leg's record and its handoff (notes) |

## Tickets born in this window

- **By me, at your word:**
  - VX-1101, the umbrella, with members VX-1102 to VX-1106 and VX-1108. All are built and Done.
  - VX-1107 (Low): title alignment per book. **Parked**, with "fine to go out as is" as the reason; it waits on which titles you mean.
  - VX-1109 (Medium): a colour per tag in Settings, synced. It sits under **VX-1085**.
- **By VX-1101's session:**
  - VX-1125 (Low): Read ▸ Pages' and the Book bar give a long message no room, and the picker is cut off.
  - VX-1126: the one-frame flash. It sits under VX-1085 at your word, and is not a 1.6 blocker.
  - VX-1111 (High): under VX-1085, and next at your word.
- **By VX-1110's session:**
  - VX-1110 itself.
  - VX-1115 (your decision before 12-06).
  - VX-1117 to VX-1124.
  - VX-1128: an existing core test that can deadlock instead of failing.

## The stage, numbers and timeline

Every window was granted by message and bridged with no gap (`~/.variorum/stage.log`).

| Window | Holder | What | Result |
|---|---|---|---|
| 17:05 | nov28 (your word) | opened the dressed dev store for your look | you looked; fence lifted 19:14 |
| 19:20–20:24 | vm-260 | whole Mac target, merge-gate leg | green 6,652 / 1,158 |
| 20:26–20:45 | vx-1101 | batch 1 acceptance + walk | green 310 / 310 |
| 21:27–21:55 | vx-1101 | batch 2 acceptance + walk | 2 red (wrong pins) |
| 22:19–22:43 | vx-1101 | batch 3 acceptance + walk | green (batch 2's pins aside) |
| 22:51–22:53 | vx-1101 | batch 2's pin fix | green |
| 00:01–00:23 | vx-1101 | round-1 fixes + bottom-bar check | green; VX-1125/1126 filed |
| 00:38–02:09 | vx-1101 | merge gate (Mac + phone) + put-back | green 6,697 / 1,171 · 1,335 / 239 |
| 03:10–04:12 | vx-1110 | merge gate leg 1, whole Mac | 1 stale pin, fixed, re-run alone 16 / 2 |
| 04:15–04:36 | vx-1110 | merge gate leg 2, phone | green 1,335 / 239 |
| 04:39–04:40 | vx-1110 | the notes' suites | 34 / 0 |
| 04:44–04:59 | vx-1110 | release step 0, the first-run walk (prod test road) | passed on the one rerun |
| 05:00–05:08 | vx-1110 | `release.sh --version 1.6 --stop-before-appcast` | built, notarized, stopped |

The Mac baseline is now **6,699 tests / 1,172 suites, 14 known** (VX-1110's +2). The phone baseline is
1,335 / 239, with 6 known.

## Calls I made

- **The fence.** I carried nov24's dev-store fence until you said "done looking", opened the dev store for your
  look at your word, then quit it and lifted the fence.
- **The run list.** I read your "1101" as 1102 in the run list and said so. I added VX-1106 to the run on my
  recommendation, with an opt-out offered, and parked VX-1107.
- **The put-back** rode VX-1101's close, because its walks needed the dress. Your yes came through VX-1101.
- **Merge order:** VM-260, then VX-1101, then VX-1110. Each later gate ran on a tree containing the earlier
  merge. VM-260 changed Shared/ code, and VX-1101 changed a core rule.
- **VX-1110 leg 1** counted as a pass: the whole target on f714009c3, plus a test-only fix to one stale
  source-walk pin, re-run alone. I didn't ask for a second hour-long run, and checked that the diff was exactly
  that one file.
- **The Sync/-custody slot** went to VX-1110 at its ask, after I checked that VM-260 and VX-1101 had no Sync/
  lines. It was returned at VX-1110's "nothing further owed".
- **Quiet machine.** I asked VX-1110 and the stargazing.tech session to keep the machine quiet during gates, and
  both ran their work niced.
- **Your 1.6 rulings** went to both sessions and both Linear tickets: the sync fix rides 1.6, the later merger
  releases, VX-1126 is not a blocker, and the build happens tonight with the notes in the handoff.
- **Main stayed frozen** from VX-1110's merge until the release build's end, with no board snapshot either,
  because the build number is the commit count.

## What went wrong, honestly

- **VX-1036's captures were already gone.** nov24's cleanup removed the worktree that held them, and I only
  caught it when vm-260's worktree was about to go the same way. vm-260's were saved.
- **Stale renew timers.** Every bridge released my hold, so the "40 minutes before" reminders kept firing for
  holds I no longer had. Once, at 04:40, I didn't re-take the hold after a window. The stage sat FREE for about
  four minutes and nobody claimed it.
- **VX-1101 batch 2 went red** on two of its own new pins. The pins were wrong, not the product, and it cost one
  extra short window.
- **VX-1110's first core-suite run hung** (VX-1128) and was re-run green.
- **Step 0 stopped once** on the walk's presence guard, after one keyboard event on the Pro at 04:49. The stop
  was handled by the rules (sign-out, slot md5-identical), and the rerun passed.
- **A scratch file under /tmp** of mine during the vm-260 checks. I removed it at once; the scratchpad is the rule.

## Process notes

- Another repo's session can start an un-niced build that pushes the Pro to load 13–22 just as a gate starts.
  Ask for quiet before the GO, and read `ps` for who it is rather than the load number. Niceness does not lower
  the load average.
- Re-arm the hold's renew timer at every re-take, and re-take the hold at every window's release.
- A source-walk pin that names a file goes stale when code moves between files. When the diff is exactly that
  test file, re-running the fixed pin alone is enough for the gate.
- Synthetic pointers raise no tooltips (VX-1094 again). Put tooltip checks on your checklist from the start.
- A worktree's gitignored `*-screens` folder dies with the worktree. Copy it into the main checkout before any
  worktree is removed.
- A release built short of the appcast leaves the only notarized DMG in the main checkout's DerivedData. Name
  that folder as never-sweep in every handoff until it's published.
