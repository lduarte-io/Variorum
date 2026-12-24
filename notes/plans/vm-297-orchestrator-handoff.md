# VM-297 — the orchestrator's handoff (written early, as a safety net)

Written 2026-12-24 15:49 by the first orchestrator, at tip `6973f222c`. The effort is OPEN. This file is for a successor orchestrator in the same seat; it changes nothing of the effort's scope, cast or limits.

## The role, as it stands

Build lead and architect for one measuring build of the phone's editor, under /architect-phase, with two departures that bind: **nothing merges** (no PR, no closeout into main, no canon change, no author handoff), and **the three conditions of the record's section 1.3**. The orchestrator never implements: one Opus builder at a time, then one fresh Opus cold reviewer per ladder round. The stage coordinator names every build place, every simulator turn and every device act. Nothing is installed on, launched on, read from or removed from her phone without her explicit go for that act, said to the orchestrator.

## Read, in this order

1. `notes/plans/vm-297-phone-editor-measuring-build.md`: FOR A LATER READER, then sections 1, 4 (D-1 to D-9), 6, 7, 8 and the latest part of 9. That file is the one running record.
2. `notes/CastleRules.md` and `notes/TEXTKIT2_NOTES.md` in full, and the rest of the mandatory preflight CLAUDE.md lists (section 3 of the record says what the first orchestrator read whole, by search, or not at all, and why).
3. The diff `git diff 6408d89d6 HEAD` outside `notes/`.

## State at the cutover, to verify and not to trust

- Tip `6973f222c`, pushed; the tree clean; no builder, build, test or simulator of this effort running; no stage claim held.
- Unit A is WRITTEN and UNCOMPILED: the identity and entitlements (D-3), the icon, the mark, the start (D-1, Road A), one changed line at the phone's app entry. Checked by the first orchestrator against git: no protected path touched; the project diff is exactly D-3's five settings.
- Unit B is not started. Its shape for her sitting is D-7.
- Granted by the stage coordinator, each still to be asked for by READY: a build place for the measuring build (Debug, simulator, the exact line in the record's LIVE STATUS neighbourhood: `nice -n 10 xcodebuild build -project Variorum.xcodeproj -scheme VariorumMobile -configuration Debug -destination 'generic/platform=iOS Simulator' -jobs 4 -derivedDataPath ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm297-measure`); after it, the ONE Release simulator build of the stand-in from `~/dev/variorum-vm-297-standin` (detached at `a5b970bd1`, never signed with an identity, never archived, never leaving the simulator); a simulator device `b-phone-measure` (iOS 27.0, created after the quiet stretch, its id sent with the first READY); two turns (30 and 20 minutes).

## What is owed next, in order

1. Unit A, turn 2, by a FRESH builder on a narrow brief (the record's sections 1, 4, 7, 8, 9 and the diff): build; the no-request fence (R-A2); evidence lines A1 to A8 on a simulator; the words card passed with no press (R-A5), never captured.
2. The stand-in beside it (A5).
3. Unit B (section 6 and D-7): the recording, the three probes, the one-tap seed, the Measuring screen; each row run once on a simulator and its record read against 6.2; the phone's hosted suites once, every red named.
4. One review ladder over the whole diff, `notes/REVIEW_PROMPT.md` verbatim, zero framing.
5. The profile check (D-2): is the wildcard profile's one device her phone. A device listing is a device act: take a turn for it.
6. Only if no profile fits: the question to her about her developer account, in plain chat. Never `-allowProvisioningUpdates` before her yes.
7. The signed device build (`-configuration Debug`, rule 13), installed nowhere; its identifier, name and entitlements read from the built product.
8. The one word "prepared", with the record's path, to the design work's owner of the sitting.

## Machinery lessons from the first seat

- A builder's writing turn on this ground read about 700k tokens. Give the next turn to a fresh builder on a narrow brief; do not resume the first.
- While a builder is live in the worktree the orchestrator writes nothing there; drafts wait in a scratch folder and land at the seam. Commits by pathspec.
- Every time written comes from `date` or a commit's own stamp, in the same call. The first seat wrote one from estimate and had to correct it.
- The scheme's Run action names Release: an unqualified build of this branch makes the RELEASED identity (rule 13).
- An expected red, Mac suite only: `OneSyncKeysLeafCompositionTests`.

## Paste-ready kickoff for a successor

> You take over as the orchestrator of VM-297, the measuring build of the phone's editor, in worktree `~/dev/variorum-vm-297` on branch `vm-297-phone-editor-measuring-build`. Nothing of it merges. Read `notes/plans/vm-297-orchestrator-handoff.md` first and follow its reading order; verify its state section against git before relying on it; then carry on from "What is owed next". Announce yourself to the stage coordinator with the claim name `b-phone` before any build.
