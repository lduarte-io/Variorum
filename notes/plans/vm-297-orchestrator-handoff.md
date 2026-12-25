# VM-297 — the orchestrator's handoff (written early, as a safety net)

Written 2026-12-24 15:49 by the first orchestrator, at tip `6973f222c`. The effort is OPEN. This file is for a successor orchestrator in the same seat; it changes nothing of the effort's scope, cast or limits.

## The role, as it stands

Build lead and architect for one measuring build of the phone's editor, under /architect-phase, with two departures that bind: **nothing merges** (no PR, no closeout into main, no canon change, no author handoff), and **the three conditions of the record's section 1.3**. The orchestrator never implements: one Opus builder at a time, then one fresh Opus cold reviewer per ladder round. The stage coordinator names every build place, every simulator turn and every device act. Nothing is installed on, launched on, read from or removed from her phone without her explicit go for that act, said to the orchestrator.

## Read, in this order

1. The mandatory preflight CLAUDE.md lists, whole, with `notes/CastleRules.md` and `notes/TEXTKIT2_NOTES.md` in full (the questions ledger by search).
2. The record `notes/plans/vm-297-phone-editor-measuring-build.md`, by these sections (line numbers as of this handoff's commit; the file is long, and the rest of it is the builders' working record):
   - FOR A LATER READER, 7–14 · section 1, the limits, 15–29 · section 3, the preflight record, 88–97
   - D-3 the identity and entitlements lines, 137–154 · D-4, 155–166 · D-5, 167–173 · D-6, 174–181
   - section 6, THE SPECIFICATION, 182–183 · section 7, the units, 254–274 · section 8, THE RULES every brief carries, 275–290
   - D-7 the sitting's shape, 425–439 · D-9, 446–457 · D-10 rulings on unit B's proposal, 720–733
   - "Unit B, the proposal", 458–719: the next builder's main text; the orchestrator reads its P1 table, P3, P4 and its closing decisions B-1 to B-8
   - D-11, 1717–1737 · "D-2, settled", 1738–1744 · D-12, 1745–1752 · D-13 to D-20, 1753–1850
   - the Ledger, 1851–1866 · LIVE STATUS, 1867–1883
   - NOT needed whole: section 2 (the principles, which bind as in the skill), D-1 (settled and shown), "Unit A, turn 1" (295–424), and "Unit A, turn 2" (734–1716), which holds the simulator scripts and their results. Of turn 2, open only what a step needs, by its sub-headings: T6 — what the fence rests on (for A8; read from the cod at 786; S0 — the built product, read (rule 13; from the product at 815; S0b — the stand-in's product, read (from the product it at 861; Turn (a), results (the first simulator turn; 2026-12-24 at 879; Turn (b), results (the stand-in turn, A5; 2026-12-24, 1 at 911; S1 — the script of the first simulator turn (A1 to A4, at 938; S2 — the script of the stand-in turn (A5; commands only at 1242; S3 — the script of the ten-minute turn on the two hits at 1407; What the two scripts are not certain of at 1706.
3. The diff `git diff 6408d89d6 HEAD -- App/` (eleven files).

## State at the cutover, to verify and not to trust

Rewritten 2026-12-24 19:18 (pushed; no builder, build, test or simulator of this effort running; no stage claim held).

- **Unit A is BUILT and SHOWN on a simulator** (D-14, D-16 to D-19). The start in a file of its own works with no protected file changed; the made-up library opens, survives a kill and writes two keychain items in the app's own group only; no request leaves the app; the stand-in for the released app is untouched, byte for byte, by the measuring build beside it. A halt at a word scan is closed as explained (D-19), and the scan's stopping number is now a run of twelve or more.
- **The simulator device `b-phone-measure`** is shut down and ERASED (2026-12-24 19:18:50, at the stage coordinator's line): it holds no app and no library, and stands ready for the next turn. Find the device by name; its id is not written in the repo. The measuring product: `App/Variorum/DerivedData/vm297-measure/Build/Products/Debug-iphonesimulator/VariorumMobile.app`. The stand-in's worktree and product: `~/dev/variorum-vm-297-standin` (its one Release build is made; no other is ever asked for). The turn scripts' helper files live in `App/Variorum/DerivedData/vm-297-evidence/` (gitignored; the record holds the scripts' text).
- **Unit B is PROPOSED, not built.** Everything it needs is decided except what a simulator must show first (below).
- **Nothing is unanswered by the coordinating session** (D-20).
- **Owed to the design work's owner of the sitting before her steps are written:** which footing the Debug-only stop ends on (after unit B's first check); the Measuring screen's exact labels; what the install needs of her bodily (a device listing is a device act: take a turn for it); what the app's name reads on the app switcher's card and in the Settings list (on the Home Screen it reads "Measuring").

## What is owed next, in order

1. (Done: the erase of `b-phone-measure`.) Announce the new seat to the stage coordinator with the claim name `b-phone`.
2. **Unit B, by a FRESH builder** (not a resumed one), briefed by the record's section 6, D-7, D-10 to D-12, D-20 and "Unit B, the proposal". Its FIRST session opens with two simulator checks, each reported before anything rests on it: (i) the road that binds the Debug-only stop's handler from the build's own entry, fired once from a UIKit callback and once from inside a task (D-11; if it fails, the changed default under D-20's four conditions, and the D-3 check then names that one file as its single exception); (ii) the three-way run for the listening storage, judged by D-11's test for an observer and D-12's two-history fixture. Then the record, the probes, the one-tap seed and the Measuring screen. Every simulator boot and every `xcodebuild test` is a turn asked of the stage coordinator; a first launch on any device keeps D-15 and D-19's scan rule.
3. Each row of 6.6 run once on a simulator with a driver, on a device whose library is already made, its record exported and read by the orchestrator against 6.2; the phone's hosted suites once, every red named.
4. One review ladder over the whole diff, `notes/REVIEW_PROMPT.md` verbatim, zero framing; the reviewer reads `notes/TEXTKIT2_NOTES.md` and `notes/CastleRules.md` in full first.
5. The signed device build (`-configuration Debug`, rule 13; never `-allowProvisioningUpdates`), installed nowhere: its identifier, name and entitlements read from the built product; the profile it picked named; the rehearsal file's symbols absent (the command is in turn 2's S0).
6. The one word "prepared", with the record's path, to the design work's owner of the sitting.

## Machinery lessons from the first seat

- A builder's turn on this ground reads 400k to 800k tokens. The three builder sessions of the first seat are spent (the last stood at about 660k); give unit B to a fresh builder on a narrow brief.
- The first orchestrator stood at about 700k tokens at this cutover, most of it the mandatory read-in.
- A count of runs of six recovery-list words stops nothing: a simulator's own system log makes hundreds (D-19). State a shown number only as what was counted; the first seat once passed on a scan's differential zero as a plain zero and had to correct it to three parties.
- A halt must leave things standing: a scan's number is tested before anything else runs, and a shutdown never shares a command block with a scan.
- While a builder is live in the worktree the orchestrator writes nothing there; drafts wait in a scratch folder and land at the seam. Commits by pathspec.
- Every time written comes from `date` or a commit's own stamp, in the same call. The first seat wrote one from estimate and had to correct it.
- The scheme's Run action names Release: an unqualified build of this branch makes the RELEASED identity (rule 13).
- An expected red, Mac suite only: `OneSyncKeysLeafCompositionTests`.

## The second seat (taken 2026-12-24 19:30; kept current by the second orchestrator)

**What changed in this file's own lists.** In "Read, in this order", four things are corrected for whoever reads next: section 6 of the record is lines 182 to 253, whole; "Unit B, the proposal" is lines 458 to 719, whole (its P6, P7 and P10 to P12, the compile stop at 716 to 717 and the ruling at 718 bind as much as the parts named above); four short ranges are added: line 86 (how the principles bind instrumentation), 440 to 444 (D-8, the base), 747 (the cleanup owed), 803 to 813 (unit B adds no `URLSessionConfiguration`, and no link is pressed in a run). The record has grown at its end: D-21 to D-23 are 1851 to 1876, the brief of session B1a 1877 to 1928, the Ledger from 1929, LIVE STATUS from 1945. Everything else of the mandatory preflight is read whole, not shortened.

**What the second orchestrator read, 2026-12-24 19:27 to 19:30, none of it delegated.**

- This file, whole; the record's FOR A LATER READER first, then the record by the ranges above.
- Whole: CLAUDE.md and its loaded canon; the master plan with its in-flight table; `notes/TICKETS.md` of the main checkout (the snapshot of 2026-12-24 19:28); `notes/SessionResiliencyProtocol.md`; `notes/plans/workflow-transition-2026-10-06.md`; `notes/OperationContracts.md` (the seed and Reset of unit B call operations); `notes/TEXTKIT2_NOTES.md`; `notes/CastleRules.md`; `notes/SyncSpec.md` (the branch holds a keychain group of its own and a start that opens custody, and the review ladder runs over that whole diff).
- `notes/SurfaceContracts.md`, three sections in full, and why those: **The app** (the Measuring screen is a row in the phone's Settings ▸ Diagnostics beside the edit trace and the timing readout; the mark and the cue stand over the phone's message line; the phone's sizes, inks and controls bind every label the build adds); **The note** (the phone's note top, the keystroke fence, the takes sheet and the editor language are what the recording hooks into and what the rows exercise); **Doors to the outside** (library protection: the build's start composes the protection system, and the words card and the first launch are that section's). Not read: The Library, The Bookcase and books (the seed makes one book through existing operations and adds no face there).
- `notes/QUESTIONS.md` by search, as a successor in a running effort may: no entry names this effort; read in full, #280 with its two addenda (the phone's keystroke fence, the timing readout's home in Diagnostics) and #282 with its addendum (the landing of typed text, the edit trace's lines); searched and found nothing that binds: the edit trace, a build identity or keychain group for the phone, VM-250, VM-252, VM-271.
- The diff `git diff 6408d89d6 74b40689c -- App/` (eleven files), whole.

**Token counts, each by the session's own estimate (no meter is available to it).**

- The second orchestrator after the read-in, 19:30: about 350,000.

**Machinery, added by this seat.**

- Builds no longer need a place from the stage coordinator, only its count rule (the record's D-23).
- A builder is continued by a message across a wait for a simulator turn; one that has given its closing report is not started again (D-21).

## Paste-ready kickoff for a successor

> You take over as the orchestrator of VM-297, the measuring build of the phone's editor, in worktree `~/dev/variorum-vm-297` on branch `vm-297-phone-editor-measuring-build`. Nothing of it merges. Read `notes/plans/vm-297-orchestrator-handoff.md` first and follow its reading order; verify its state section against git before relying on it; then carry on from "What is owed next". Announce yourself to the stage coordinator with the claim name `b-phone` before any build.
