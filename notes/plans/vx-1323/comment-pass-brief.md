# VX-1323 — the final comment pass (a fresh `opus-implementer`)

**What this is.** The run's code is built and reviewed (three ladder rounds; a fourth reads round 3's fixes and your pass). Before the PR, CLAUDE.md asks for one sweep of the comments of every file the effort touched. That is your whole job: comments, and nothing else. No behaviour changes, no renames, no test changes beyond a comment. A fresh session does it because it is a wide, mechanical read that needs CLAUDE.md's comment rule and the diff, not the run's history.

**Read first:** CLAUDE.md's section "Comments in code (VX-1141)", every word (it is the rule you apply) · `notes/plans/vx-1323-execution-plan.md`: its FOR A LATER READER, section 5 (ENVIRONMENT TRAPS, binding), and in "THE LADDER" the rows about comments (R1-6, R2-2, R2-4, R3-4, R3-6), which say what the reviewers already caught · `notes/plans/vx-1323/design.md` sections 1 to 9, so you can tell a comment that is true from one the run falsified.

## The files

Everything this run changed under `Sources`, `Tests` and `App`: `git diff --name-only 54de0d659..HEAD -- Sources Tests App` (the base is another effort's tip that this branch merged in; that effort's own commits are not yours). For each file, read the run's own hunks (`git diff 54de0d659..HEAD -- <file>`) and the comments around them.

## The rule, applied

- **A comment says what is true NOW and why it must stay so, plus at most one pointer** (a ruling id, a QUESTIONS number or a `notes/` path). Correct in place; never append an amendment under a superseded sentence.
- **Never in code:** dates, her verbatim words, ladder, round, batch or walk ids (R1-3, R2-1, W-1, "batch 4", "piece 0"), tombstones for deleted code, status words ("PENDING", "WIP", "written under QUIET", "compile pending"), counts or caller inventories that no pin derives, line-number pointers, future tense about plans, claims about the other platform without a named pin.
- **A PROVISIONAL id (P-1323-…) is a legal pointer** where it is the one pointer; a ticket id (VX-…) is too.
- **Always necessary, never stripped:** a test's oracle explanation (why this expectation proves the thing), and measured AppKit or SwiftUI mechanism notes (why a layout sits where it does).
- **A comment the run falsified is corrected even outside the run's own hunk**, in a file the run touched: for example a doc that still says a deleted tag reads "(deleted tag)" where it now reads by the name it had, or that `deleteTag` deletes the tag alone, or that Delete Unused Tags lists what nothing wears (it is now what nothing wears and nothing names).
- **In a file the other effort (VX-1232) also changed, touch only this run's own comments and comments this run falsified.** Leave that effort's comments as they are.
- **The retired mechanism's vocabulary:** batch 1 retired the unused-tags sheet's lane lines (`laneTagUses`, `laneLines`, "Also named by the lane"). Grep the repo's code for that vocabulary; any comment still speaking of it is corrected or removed.
- **Do NOT open** any file under `Sources/VariorumCore/Sync/`, any custody or keychain file, `Sources/VariorumCore/Persistence/Migrations.swift` (a stale comment there is ticketed, VX-1374), or any editor-seam file. If the sweep reaches one, skip it and say so.

## How to work

Commit in coherent groups by explicit path (core; the AI door; the Mac's faces; the phone; tests), pushed, no trailer, messages saying `Part of VX-1323`. After the last group: `swift build` and the touched core suites, then the whole core package (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test`), its result line quoted with the known issues named against the standing fifteen; then `xcodebuild build-for-testing` for the Mac scheme into `DerivedData/vx1323-cp-mac` and the phone scheme into `DerivedData/vx1323-cp-phone` (your OWN folders: the orchestrator is using `vx1323-b4-mac` and `vx1323-b4-phone` for stage runs; do not build into them or delete them). Before EVERY build check for `App/Variorum/DerivedData/vx1323-QUIET`: if it exists, do not start one (the orchestrator raises it during its hosted runs; wait as section 5 says). A source-text pin can read a comment: if a build or a core suite goes red on a comment you changed, put that comment back and say so. You run no hosted suite, take no stage act, and never call an `mcp__variorum__*` tool.

## Your record and report

A section "THE FINAL COMMENT PASS" in the plan file, placed just before "## 9": LIVE STATUS from your first commit; per group, the files swept and what kind of thing was corrected (no need to list every line); anything you left on purpose and why; the result lines. Your final report says the same in short, and confirms with `git diff --stat` that no line of code changed (a diff of comments and blank lines only: show how you checked).
