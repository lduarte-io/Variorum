# VX-1407 — a paragraph typed on one device into a note the other device deletes and then puts back is not lost

**STATUS: OPEN (2026-12-24) — A DESIGN READ ONLY.** `/architect-phase`, one ticket. Branch `vx-1407-put-back-keeps-words`, worktree `~/dev/variorum-vx-1407` (the Pro), made from `vx-1334-lost-reply-change` and not from `main` (section 1 says why). Cast: Fable orchestrates and designs; an `opus-reviewer` reads the design cold. No builder, no change under `Sources/`, no `Sync/` slot and no stage claim until the three conditions of section 5 are met.

## FOR A LATER READER

*Written at the closeout. Until then: section 8 (LIVE STATUS) is the state; sections 2 to 4 are the mechanism, the design and her rulings as they stand.*

## 1. Kickoff, for a fresh session

Read, in this order: `CLAUDE.md` and its loaded canon; `notes/SyncSpec.md` whole; `notes/sync-postmortem-fragments.md`; `notes/SessionResiliencyProtocol.md`; `notes/OperationContracts.md` whole; this file whole (the effort is open). Then, on this branch, VX-1334's record `notes/plans/fixes/vx-1334-lost-reply-change.md` (section 3.6; "THE ARCHITECT'S RULING ON P-1334-B1-1"; the paragraph "A put-back family's children go by case 1, the note itself by case 2"; section 4) and its cold design read `notes/plans/vx-1334/design-read-opus.md`, finding M1. Then `git -C ~/dev/variorum-vx-1407 status` and `git log --oneline -8`, and section 8 here.

**The base is VX-1334's branch.** That fix changes the code this design reads (`SyncEngine.meetServerRow` in `Sync/Merge.swift`, the download's row loop and the refused upload in `Sync/SyncEngine.swift`), and the test that shows this bug lives on it. Its later commits come in by `git merge origin/vx-1334-lost-reply-change`, never by a rebase. Once that branch has merged into `main` and is gone, `origin/main` comes in by merge. If a merge changes `meetServerRow` or `isOwnDeleteMeetingAPutBack`, section 3 is checked against it again and section 8 says so.

**The test that shows the bug:** `Tests/VariorumCoreTests/LostReplyEdgeTests.swift`, suite `LostReplyStandingRuleTests`, `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack(replyHeard:)` with the argument `true`. Its red expectations are held as a known issue naming this ticket. The helper `canBeReached` above it says what "can be reached" means and is not rewritten without saying so.

**A neighbour that is not in scope:** VX-1414 (restoring a version of a note on one device removes words typed on another that had not synced yet). Section 3 says what each option here would do to its case. This effort designs no fix for it.

## 2. The mechanism

*Being written. See section 8.*

## 3. The design memo

*Being written. See section 8.*

## 4. Her rulings

**VX-1407 is the next sync effort (2026-12-24, 02:36).** Her words: "I agree with this being made high priority and being the next sync slot".

**The design read may start (2026-12-24, 06:09).** Her words: "and yes to the design read for 1407".

Nothing else is ruled. The repair itself is hers to rule: the ticket calls it "a new apply-time repair, so hers to rule".

## 5. What starts the build

All three, and none is met:

1. she has said yes to the repair itself and answered the design's other questions (section 3);
2. VX-1334's lead has said nothing further is owed in the `Sync/` slot;
3. the stage coordinator has handed the slot to this effort.

## 8. LIVE STATUS and ledger

| # | Piece | Status |
|---|---|---|
| 0a | Workspace: the worktree, the branch pushed, the in-flight row on `main`, the ticket In Progress, announced to the stage coordinator as a design read holding no slot | DONE (2026-12-24) |
| 0b | Preflight reading | IN PROGRESS — read: the loaded canon, SyncSpec whole, the sync post-mortem, the resiliency protocol, VX-1334's record (the sections named above) and its cold read's M1, `Sync/Merge.swift` whole, the test, `Queries/Trash.swift`'s listing, the tray's listing, the purge sweep's collection, `deleteContainer` and `restoreContainer`, `deleteBlock` and `restoreBlock`, the cascade triggers, the orphan repair's two directions, `restoreNoteVersion` and the phone plan's sync review section 2.2 cell 7. Still to read: `notes/OperationContracts.md` whole, the Trash's and the tray's sections of `notes/SurfaceContracts.md`, `notes/QUESTIONS.md`'s entries on these rules |
| 0c | The mechanism written (section 2) | NOT STARTED — traced on paper, matches the ticket |
| 0d | The design memo (section 3): the options, the edges, what each does to VX-1414's case, what it does under either answer to P-1334-1 and whether condition 4 can be lifted, the review foci | NOT STARTED |
| 0e | Her questions written out, in this record's own words, and put to her | NOT STARTED |
| 0f | The cold read of the design by a fresh `opus-reviewer` that has read SyncSpec whole; every finding answered in writing | NOT STARTED |
| 0g | The stop: two lines to the wave's coordinator with this file's path | NOT STARTED |

**Merges taken from `vx-1334-lost-reply-change`:** the branch was made at `bd05f815d`; `e5be4c3e8` taken in on 2026-12-24 (the record only; no source file changed).
