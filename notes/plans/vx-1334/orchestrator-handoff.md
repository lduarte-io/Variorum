# VX-1334 — the handoff to a second lead

Written 2026-12-24 at 23:38 by the first lead, at the word of the coordinator of the window's efforts, because the first lead's context is long. The effort is OPEN. Its code is final and its review ladder is closed; what is left is evidence, the closeout and the merge request. This file is the seat's handoff; the record is `notes/plans/fixes/vx-1334-lost-reply-change.md`.


## The second seam — for a third lead (written 2026-12-25 00:43 by the second lead)

**This section governs where it and the sections below differ.** "The seam" and "What is left, in order" below are the first seam's and are history; everything else below stands (the stopping point, the fix in four lines, the reading list, her rulings, the Sync slot, the instruments).

**Where the effort stands.** The code is final and unchanged since the ladder closed. Since the first seam: main merged in (`178c0cd14`, a merge commit, no conflict); the merge gate corrected (the record's section 5 and "THE SECOND LEAD", with the phone leg's correction under "BATCH 9 — the orchestrator's verification"); the final comment pass built wide (BATCH 8), NARROWED by the architect's ruling to this effort's own lines and the sentences it made untrue, rebuilt narrow (BATCH 9) and read whole by the second lead: comments only by the tool ("17 changed Swift file(s), each identical with comments stripped"), 246 diff lines, every one true; the lost-reply suites from a fresh build: "Test run with 55 tests in 7 suites passed after 2.615 seconds with 116 known issues." Both app test bundles compiled on the wide pass's tip (comments apart, the same code): a compile check, and good for an early look.

**Verify, do not trust:** `git status` clean and level with origin at the commit that carries this section (or a later notes-only one the second lead names); `Tools/comment-only --base ec06570e2 Sources App Tests` says comments only; no revert in flight (the grep in "The seam" below); nothing of this effort building or running; no stage claim of `vx-1334` held.

**What is left, in order:**

1. **READY to the stage coordinator for an EARLY LOOK: the whole phone target** (35 minutes of claim; after it lifts the quiet part, from about 4:30; a look, not the gate). The instrument is `App/Variorum/DerivedData/vx-1334-evidence/instruments/phone-whole.zsh`, one step at a time inside the held claim: `make`, `boot` (settle five minutes), `enum` (hold its number against main's 1346), `run <N>`, `down`, then release the claim by hand; ask at the GO whether it wants the run to release the claim itself (`--claim`) instead. Baseline: "1346 tests in 243 suites … 6 known issues" on iOS 26.2; a seventh known issue, or a different one, is a finding with a name. Say the simulator's iOS version in the READY.
2. **Wait for the drags run's merge** (the stage coordinator says when; if that run is held up, this effort goes first). Then merge `origin/main` in once more (a merge commit), look at what main changed under `App/Variorum/Shared` and the core, rebuild BOTH bundles on that tip (the line in item 3 below), and run the lost-reply suites from a fresh build (55 tests, 116 known issues).
3. **THE GATE, once, on the commit the ready line will name,** in the stage coordinator's order: the whole phone target; the whole Mac target in front, in four parts (from `App/Variorum`: `../../Tools/hosted-run-parts run --claim vx-1334 --release --xctestrun DerivedData/vx-1334/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun --evidence <a fresh folder> --expect-at-least <E>`; read `Tools/hosted-run-parts --help` and `Tools/active-host --help` first; ask the stage coordinator where E comes from; nobody commits in the worktree while it runs; an undo failure in a host that was not in front is read against VX-1441 before it is called this effort's; `notes/KnownFlakes.md` is the written list); the whole core run at width 24 on its line, beside neither. The gate's line quotes each run's own result and names the known issues this effort added: in the core, 116 by ticket (VX-1440 80, VX-1436 14, VX-1437 8, VX-1407 14).
4. **The closeout,** as item 6 below has it, and besides: the ticket for the wider comment sweep minted (Debt, Evidence Confirmed, Area Castle & sync, Low; one line and the commits `5575e7b55`..`712e4a52b`; the record's "To the closeout's lists" names what it carries); **the narrowing said to her as a decision made for her,** in the author handoff's checklist (a notice is on her questions page); the found-outside items each ticketed or dismissed in writing (the `lens` case of BATCH 2: a comment on VX-1443 or a dismissal; the two stale expectation messages, the hand list in `MigrationTests` and the older compiler warning in a pin: the sweep ticket or a dismissal); VX-1436's state weighed ("Needs Lillian", since her call P-1334-2 rides on it).
5. **The ready line, the product read, the go, the merge:** item 7 below, unchanged.

**The record's reading list for a third lead adds,** after the list below: section 5's corrected evidence 4, "THE SECOND LEAD", "BATCH 8 — the orchestrator's verification, and THE ARCHITECT'S RULING", and "BATCH 9 — the orchestrator's verification". The BATCH 8 and BATCH 9 briefs and records are opened only if a comment is in question.

**The stage coordinator's terms, as confirmed on 2026-12-25:** the record's "THE SECOND LEAD", last paragraph. Every time written into a message or the record is read from `date` in the same step.

**For a third lead's own budget:** the second lead's read-in was 264,399 of 450,000. Load only the Linear tools the closeout needs (their schemas cost about 5,000 tokens each); read the newest author handoff for its shape only at the closeout; do not open the record's batches.

**The second lead's count** (read from the session's own usage line): 264,399 after the read-in (00:06); 383,820 when the wide comment pass came back (00:32); 435,755 at this seam.

### The third lead holds the seat (2026-12-25 01:02)

Taken over at this seam, with the checks of "Verify, do not trust" run and passed at `dd3342380` (the record's "THE THIRD LEAD"). The list "What is left, in order" above stands and item 1 is next. What changed with the stage coordinator's word of 01:04, binding and written whole in the record's "THE THIRD LEAD": **the quiet part comes at about 2:50** (its message about 20 minutes ahead counts; nothing of this effort starts or runs from then until it is lifted in writing); the early look is not before about 4:00, at the lead's READY, on the bundles compiled on `f6e3b6491` with no rebuild (for suites that read source text it speaks for `f6e3b6491`, not for the tip: say so with its result); the simulator is made and never booted (`vx1334-phone`, its id in the gitignored `App/Variorum/DerivedData/vx-1334-evidence/phone-udid`), so the instrument's `make` step is done and the look starts at `boot`; the claim is released by hand after `down`. Between the gate and the merge the stage coordinator sets up the studies' own test library and says when; its merge GO comes only after that.

**A later lead's reading list of the record adds** "THE THIRD LEAD". The record's first section, section 5's evidence 4 and section 8 are level with this handoff since the commit that added this block.

**How the count is read:** the last usage line of the session's own transcript under `~/.claude/projects/` (its four token fields summed).

**The third lead's count:** 276,908 after the read-in, at the takeover (01:02); 375,351 at 01:11, after the takeover's writing and the closeout's drafts. The takeover's own writing cost about 100,000: a later lead keeps its reasoning short and its tool output trimmed from the first step.

### The third seam — what a later lead finds done, and where it starts (written 2026-12-25 01:13)

**Done by the third lead, all notes, the code untouched (`git diff dd3342380 HEAD -- Sources App Tests Tools` is empty):**

- The record's first section, section 5's evidence 4 and section 8 brought level; "THE THIRD LEAD" (the stage coordinator's terms); "CLOSEOUT, piece 2": every found-outside item ticketed or dismissed in writing, her three rulings read against what shipped, the mobile parity line, VX-1436's state weighed.
- The author handoff DRAFTED: `notes/handoffs/vx-1334-handoff.md`, with PENDING slots for the gate's lines, the ticket list, the sweep ticket's number and the canon-size line.
- **Not in the repo, in the worktree's gitignored `App/Variorum/DerivedData/vx-1334-evidence/closeout-drafts.md`:** the text for `notes/AppSpecRecord.md`, `notes/QUESTIONS.md` (the next free number on latest main), the master plan's closeout paragraph (the outgoing one appended to `notes/PhaseCloseoutArchive.md` first, the effort's row retired) and `notes/plans/run-finals-ledger.md`, each with slots for the gate's lines. Applied in ONE notes-only commit after the gate. If that file is gone, the record's "CLOSEOUT, piece 2" and FOR A LATER READER hold every fact it used.
- Her questions page is true as of 01:05; the memory note names this seat's state.

**Three acts on the board are owed at the closeout and not done** (load only the Linear tools they need): mint the wider comment sweep's ticket (Debt · Confirmed · Castle & sync · Low; one line and the commits `5575e7b55`..`712e4a52b`; "CLOSEOUT, piece 2" lists what it carries); a comment on VX-1443 carrying the `lens` case; a comment on VX-1436 with the unasked half (its row in "CLOSEOUT, piece 2") and its move to "Needs Lillian". Then check each filed ticket's priority and labels on the board before the handoff's list is written (as recorded here: VX-1407 High, VX-1436 High, VX-1440 High, VX-1437 Medium).

**The ready line, as agreed with the coordinator of the window's efforts (01:07):** it names the notes tip as the one whole commit, says which commit the gate ran on, and quotes `git diff --stat <the gate's commit>..<the ready commit>` showing only files under `notes/`. Before it, grep the tests for any that read the ledger files the last commit changes, and run those from a fresh build if one does.

**Where a later lead starts:** "What is left, in order" in the second seam above, at the first item this block does not mark done. Still to read before their step: `Tools/hosted-run-parts --help` and `Tools/active-host --help` (before the gate; `Tools/hosted-run --help` is what the phone look uses); the stopping-point rules as this file has them under "This effort's stopping point".

## The seam

**TURN 3, THE REAL ROUND ON THE REAL SERVER: DONE AND PASSED (2026-12-24 23:56 to 2026-12-25 0:02).** The first-run walk passed both arms on this branch's app ("first-run-walk PASSED for 'std' (arm 'both' …)"), and the Debug app's comparison lines total 33 of this device's own rows read back from the real server and equal to the rows held: `setting` 3, `block` 7, `container_block` 7, `variant` 7, `container` 3, `commit_point` 6; 0 differed on each of the 13 lines. The shared dev library was set aside by one rename and returned by one: "dev slot returned, 263 files equal, inode 198725396 as before"; the Debug preferences restored to 0 lines' difference; the stage released at 0:02:07; the test account at rest. The record's "TURN 3 — the result" has it whole. **The seat is the second lead's from the moment it says it has taken over; until then it is the first lead's.**

Everything below the seam is the second lead's. Verify, do not trust: `git -C ~/dev/variorum-vx-1334 status` (clean), `git log --oneline -8`, the branch pushed, no revert in flight (`grep -rlE 'VX1334_REVERT|THROWAWAY REVERT' Sources Tests App` finds nothing), nothing of this effort building or running.

## This effort's stopping point in this wave

Set by the coordinator of the window's efforts at her word of 2026-12-24 (about 23:39), with a stopping point for every effort of the wave: **merged as built** — the real sync round, the Mac and phone suites, the closeout, the ready line, the coordinator's product read, the stage coordinator's go. **The merge waits, as accepted, until the Compare study is finished or has a library of its own** (the merge upgrades the shared test library through `v1_41`, and older builds then refuse it; the stage coordinator also settles the other studies that walk the 1.7 build there). **If that is not so when everything else is done, the effort stops at the ready line, unmerged, and says so.** What waits on her at that point: the two provisional answers on her questions page that she may overrule (a note she put back; a paragraph she put back).

What a stopping point means, binding on the seat:

- It is where this effort's work in this wave ends. It changes nothing she accepted and adds nothing; where it says "merged", every rule for a merge stands (the review rounds, the gate, the ready line, the product read, the stage coordinator's go). It is never a reason to hurry a review, skip a walk or call something done that is only built.
- Reaching it, the lead does four things and tells the coordinator in one line: (1) the record's FOR A LATER READER brought level in under a page (what is done by its own evidence, what is left in order, what waits on her); (2) a short handoff FOR HER, plain words, at most a page: what she can now see or try and where, what she is asked, and nothing she must read first; (3) her questions page true; (4) the memory note and its index line saying where to resume. Then nothing more is started, and the line says that no claim, builder, build or app of this effort is alive.
- If the effort cannot reach its point (a gate stays red, a finding reopens the design, a lead's context ends with no clean seam), it stops at the nearest clean seam BEFORE it and says so in the same four things.
- Nothing new is opened from the effort: a fault outside its own work becomes a ticket; a fault in its own work, or a review finding, is handled under the usual rules before the point counts as reached; a wish becomes a line in the handoff.

## What the fix is, in four lines

A device's upload reaches the server and the reply is lost; she changes the row again; at the next sync her own earlier upload came back looking like newer truth and replaced the later change. Her ruling R-1334-1: before each upload the device notes a check value per row sent (a local-only table, `sync_sent`, migration `v1_41`); a returning row that is this device's own earlier sending never replaces a later change; anything else is handled as today. One exception is built in and PROVISIONAL: her own delete of a note, a book or a tag meeting her later put-back still wins, as today. No server change; nothing is deployed.

## What is left, in order

1. **DONE 2026-12-25 (`178c0cd14`):** merge `origin/main` into the branch (a merge commit, never a rebase). Main has moved with code (`6ad788f43`, VX-1169, six files under `Queries`; the stage coordinator's trial merge was clean). Not before turn 3.
2. **The final comment pass, by ONE fresh `opus-implementer`** (never the orchestrator's hands in `Sync/`): the comment at B1 in `Sync/Repairs.swift`, which this effort falsified (a provisional retirement is not always overwritten: the record's ladder round 5, m1); `Persistence/StorePlaintextExport.swift`'s stale sentence (batch 4's "found outside"); the scheduler's `pushDeferredCount` doc if it still describes the old count (D-7); then every file the effort touched, per CLAUDE.md's comment rule. Comments only: `Tools/comment-only` must say so.
3. **Rebuild both app test bundles on that tip,** from `App/Variorum/`, `nice -n 10`, `-jobs 4`, the count of builds under 3: `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx-1334`, and the same for `VariorumMobile` with `-destination 'generic/platform=iOS Simulator'` and `DerivedData/vx-1334-ios`. Then the lost-reply suites from a fresh build (`swift test --filter "LostReply|SentRowsTests|EchoCheckTests"`, no `--skip-build`): expect 55 tests, 116 known issues, each naming its ticket.
4. **READY to the stage coordinator for the merge gate, as corrected on 2026-12-25** (the record's "THE SECOND LEAD"): the whole Mac target in front, in four parts (`Tools/hosted-run-parts run --claim vx-1334 --release`), in place of turn 1; the phone suites, ten types (the eight of `turn2-phone.zsh` and `MobileProtectionDoorsTests`, `MobileProtectionScreenTests`), on a simulator of this effort's own. Once, on the commit the ready line names; if another effort merges first, main comes in once more and both bundles are rebuilt before it. The shared dev library is NOT moved for either.
5. **The gate's whole core run** at width 24, placed by the stage coordinator, beside no hosted turn. The last whole run (width 8, before main was merged in): "Test run with 4880 tests in 683 suites passed after 147.782 seconds with 123 known issues."
6. **The closeout,** per CLAUDE.md's ritual and the `/architect-phase` skill: the record's first section made final (its first lines must say that another device's change in the gap still wins the row whole: VX-1279) and its STATUS banner; section 5's evidence lines; the filed tickets triaged (VX-1407, VX-1436, VX-1437, VX-1440); the mobile parity line; `Tools/canon-size`; the author handoff `notes/handoffs/vx-1334-handoff.md`, her checklist at its top; the shared ledgers (the master plan's row, `notes/AppSpecRecord.md`, `notes/QUESTIONS.md` for P-1334-1 to P-1334-3 and R-1334-3, the board) ONLY at the merge moment, on latest main. The contract lines are already in `notes/SyncSpec.md` and `notes/AppSpec.md` on the branch (the record's "CLOSEOUT, piece 1").
7. **ONE ready-to-merge line** to the stage coordinator AND the coordinator of the window's efforts: the branch, one whole commit, the handoff's path, and the sentence "v1_41 is local-only; no server deploy rides on this merge". Then the coordinator's product read, the stage coordinator's GO (it waits until the Compare study no longer opens the shared library with older builds, because `v1_41` upgrades it), the one Release compile it places, the PR `VX-1334: …` as a merge commit, the worktree, branch and evidence removed, "nothing further owed" to the stage coordinator (which releases the Sync slot), and the filed tickets listed once more as the last chat message.

## What to read, and what to leave

The code is not under revision, so the record is read by section:

- **Read, in this order:** FOR A LATER READER (the record's first section) · section 4 (her rulings) · section 5 and 5a (acceptance; the objections) · section 6 and 6a (the environment traps and the hosted turns: BINDING) · section 8 (LIVE STATUS) · section 3.6 (the build design, D-1 to D-10) · and from "LADDER ROUND 5, THE LAST" to the end of the file (the last round, batches 6 and 7, turn 3's procedure and result, the closeout's first piece, the coordinator's relays).
- **May be left unread:** section 2's probe lines and sections 3.1 to 3.5 (the memo her ruling settled); section 7 (the constitution, which the skill carries); BATCH 0 to BATCH 5 with their records and verifications, and LADDER ROUNDS 1 to 4 with their dispositions. Open one of those only when a pin or a comment it names is in question. The five `ladder-r*-opus.md` files and `design-read-opus.md` are the reviewers' own and are not re-read.
- **Still owed in full, by the rules:** `CLAUDE.md` and its loaded canon; `notes/SyncSpec.md` whole and `notes/sync-postmortem-fragments.md` (this effort touches `Sync/`); `notes/SessionResiliencyProtocol.md`. The master plan and the board in part, by her ruling of 2026-12-24 for a successor in a running effort.

## Her rulings, and what is provisional

- **R-1334-1** (2026-12-24): the rule, "Remember what was sent". **R-1334-2:** no riders. **R-1334-3** (2026-12-24, about 23:31): a tag's delete undone after a lost reply is NOT made to stand in this fix; it merges as built; no sixth review round. Her words are in the record's section 4.
- **Provisional as built, each on her questions page, none holding the merge:** P-1334-1 (a note or a book she deleted and put back: the delete wins, as today), P-1334-2 (one paragraph she deleted and put back: the put-back stands), P-1334-3 (a note put back and deleted again: her second delete stands). They wait for a sync session of her own; the sync design review's outcome is on VX-1443, and nothing is built from it until she says.
- **Also hers, 2026-12-24:** no new work starts in this wave. Nothing is built on this branch after the fix.
- **Objections (section 5a):** O-1 closed by the fifth reviewer. O-2 open: how the real server writes back a number with a fraction is shown by no test; only Canvas positions carry one, and Canvas is a Debug-only mode.

## The stage coordinator's terms, and the Sync slot

This effort holds the window's ONE slot for `Sync/` and custody work; it passes with the seat and is released only by "nothing further owed" after the merge. The terms are the record's section 6, binding, with these from the last day: every build and test starts with `nice -n 10`, one at a time for this effort (builder and lead together), only when `pgrep -f 'usr/bin/(xcodebuild build|swift-build|swift-test)' | wc -l` reads under 3; a builder's own whole core run goes at width 8, and only the gate's run keeps 24; quiet stretches are announced and lifted in writing; after every restore of a throwaway change the next run goes WITHOUT `--skip-build`; every `xcodebuild test`, simulator boot or app launch needs the stage coordinator's GO and a held claim; the Mac app is never built in Release by this effort; nothing that raises a system prompt, and no debugger. The stage coordinator has been told the seat changes after turn 3.

**The stage coordinator's word for the second lead, 2026-12-25 at 0:05, binding:** builds are Debug, `nice -n 10`, `-jobs 4`, one of this effort's at a time, started only when two or fewer are running on the Pro, and NONE from 2:55 until it ends the quiet part in writing; turn 1 (50 minutes) comes in the morning hours, behind the study walks, at the second lead's READY, and turn 2 (30 minutes) after it; the whole core run at width 24 runs only on its line. The Sync slot passes with the seat. The second lead's first line to it names the tip, the claim (`vx-1334`) and what it asks for. It confirmed turn 3 from its own side: the same inode, its own list of all 263 files identical before and after, the preferences equal, nothing running.

## Instruments (throwaway, never committed)

Copies are in the worktree's gitignored `App/Variorum/DerivedData/vx-1334-evidence/instruments/`:

- `turn1-mac.zsh`: step `run` is turn 1 (it names the 35 types and asserts at least 214 tests through `Tools/hosted-run --targeted`); steps `before`, `aside`, `after` are turn 3's handling of the shared dev library.
- `turn2-phone.zsh`: steps `make`, `boot`, `run`, `down` (8 types, at least 27 tests).
- `first-run-walk-vx1334.zsh` and `vis-foreign`: turn 3's copy of the first-run walk. Not needed after turn 3.

Both test-run instruments carry the xctestrun paths of the bundles built on this branch; after the rebuild on the merged tip the paths are the same.

## The first lead's own count

It cannot be read from inside. The context was summarized once at about 17:45 on 2026-12-24 and has grown through a long evening since; the first lead treats it as well past half and hands over at this seam for that reason.

## The second lead's own count

Read from the session's own usage line. After the read-in, at the takeover (2026-12-25 00:06): 264,399 tokens. At 450,000 the piece in hand is finished to a clean seam and a successor is asked for.
