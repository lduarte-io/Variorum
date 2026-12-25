# VM-297 — the orchestrator's handoff (written early, as a safety net)

Written 2026-12-24 15:49 by the first orchestrator, at tip `6973f222c`. The effort is OPEN. This file is for a successor orchestrator in the same seat; it changes nothing of the effort's scope, cast or limits.

## The role, as it stands

Build lead and architect for one measuring build of the phone's editor, under /architect-phase, with two departures that bind: **nothing merges** (no PR, no closeout into main, no canon change, no author handoff), and **the three conditions of the record's section 1.3**. The orchestrator never implements: one Opus builder at a time, then one fresh Opus cold reviewer per ladder round. The stage coordinator names every build place, every simulator turn and every device act. Nothing is installed on, launched on, read from or removed from her phone without her explicit go for that act, said to the orchestrator.

## Read, in this order

1. `notes/plans/vm-297-phone-editor-measuring-build.md`: FOR A LATER READER, then sections 1, 4 (D-1 to D-9), 6, 7, 8 and the latest part of 9. That file is the one running record.
2. `notes/CastleRules.md` and `notes/TEXTKIT2_NOTES.md` in full, and the rest of the mandatory preflight CLAUDE.md lists (section 3 of the record says what the first orchestrator read whole, by search, or not at all, and why).
3. The diff `git diff 6408d89d6 HEAD` outside `notes/`.

## State at the cutover, to verify and not to trust

Rewritten 2026-12-24 17:02 at tip `8394a4c63` (pushed, the tree clean, no builder, build, test or simulator of this effort running, no stage claim held).

- **Unit A is BUILT and NOT RUN.** The measuring build: `App/Variorum/DerivedData/vm297-measure/Build/Products/Debug-iphonesimulator/VariorumMobile.app` (identifier `io.lduarte.VariorumMeasuring`, name "Measuring"). The stand-in for the released app: `~/dev/variorum-vm-297-standin/App/Variorum/DerivedData/vm297-standin/Build/Products/Release-iphonesimulator/VariorumMobile.app` (identifier `io.lduarte.VariorumMobile`). Both products are named `VariorumMobile`: by identifier and process id only.
- **The simulator device** `b-phone-measure` exists (iOS 27.0, iPhone 17 Pro), created by the first orchestrator, never booted. Find it by name with `xcrun simctl list devices`; its id is not written in the repo.
- **The first simulator turn** is placed by the stage coordinator for about 18:50 on 2026-12-24 (30 minutes, claim `b-phone`), READY owed by about 18:35 with: the device's id, how the twelve words stay out of every log, and how a stop is seen without a capture (the record's D-16 has both answers; the script is section 9, S1; the conditions are D-15). It uses no test framework. The stand-in turn (20 minutes; S2) is asked for after it.
- **Unit B is proposed, not built** (the record's section 9, "Unit B, the proposal"; rulings D-10; the sitting's shape and its owner's answers D-7, D-11, D-12).
- **The profile check is done** (the record's "D-2, settled"): nothing is registered with Apple; no question is owed to her about her developer account.
- **Unanswered at this cutover** by the session that coordinates the parallel efforts: whether a probe armed by the note AND its own switch meets "behind its own switch"; the scope of one flagged line in `App/Variorum/Shared/EditorBrain/EditorEditRouting.swift` if the road that changes no shared file fails (the stage coordinator has said yes on three conditions; the design work needs record-and-go-on); and a successor for this seat.
- **Owed to the design work's owner of the sitting before her steps are written:** which footing the Debug stop is on; the Measuring screen's exact names; what the install needs of her bodily; what the app's name reads on the Home Screen, the app switcher and the Settings list.

## What is owed next, in order

1. READY to the stage coordinator by its time; on its GO, the first simulator turn by the SAME builder that wrote S1 (resume it; it holds the scripts): evidence lines A1 to A4, A6 and A8, under D-15's four conditions. Read its evidence against section 7 before accepting it.
2. The stand-in turn (A5; S2), which may erase `b-phone-measure` at its start (R-A10).
3. Unit B by a FRESH builder: first the three-way run for the listening storage and the simulator check of the road that binds the stop's handler from the build's own entry; then the record, the probes, the one-tap seed and the Measuring screen (section 6 with D-7, D-10 to D-12); each row run once on a simulator with a driver, on a device whose library is already made.
4. One review ladder over the whole diff, `notes/REVIEW_PROMPT.md` verbatim, zero framing; the reviewer reads `notes/TEXTKIT2_NOTES.md` and `notes/CastleRules.md` in full first.
5. The signed device build (`-configuration Debug`, rule 13), installed nowhere: its identifier, name and entitlements read from the built product, the rehearsal file's symbols absent, the profile it picked named. A device listing is a device act: take a turn for it.
6. The one word "prepared", with the record's path.

## Machinery lessons from the first seat

- A builder's writing turn on this ground read about 700k tokens. Give the next turn to a fresh builder on a narrow brief; do not resume the first.
- While a builder is live in the worktree the orchestrator writes nothing there; drafts wait in a scratch folder and land at the seam. Commits by pathspec.
- Every time written comes from `date` or a commit's own stamp, in the same call. The first seat wrote one from estimate and had to correct it.
- The scheme's Run action names Release: an unqualified build of this branch makes the RELEASED identity (rule 13).
- An expected red, Mac suite only: `OneSyncKeysLeafCompositionTests`.

## Paste-ready kickoff for a successor

> You take over as the orchestrator of VM-297, the measuring build of the phone's editor, in worktree `~/dev/variorum-vm-297` on branch `vm-297-phone-editor-measuring-build`. Nothing of it merges. Read `notes/plans/vm-297-orchestrator-handoff.md` first and follow its reading order; verify its state section against git before relying on it; then carry on from "What is owed next". Announce yourself to the stage coordinator with the claim name `b-phone` before any build.
