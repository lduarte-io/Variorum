# VX-1323 — the sentence oracle's repair (after the ladder's last round)

**For the implementer.** Worktree `~/dev/variorum-vx-1323`, branch `vx-1323-tag-delete`. Read first: window 10 and window 11 in `notes/plans/vx-1323/stage-windows.md` (what ran and what the diagnostic printed), then round 5's dispositions in the plan's "THE LADDER". The ladder is closed at its cap. What you build here is read by one read-only sanity pass of a different agent, and by the orchestrator line by line. So keep it small, and say plainly anything you are unsure of.

## The fault, as measured (window 11)

`BookEmptyStateProbe` holds one record per key, and the Outline has two draw sites under the one key `…|outline`: the out-of-flow line (the ordinary empty line) and the in-flow line (`takesRoom`). In every hosted mount the printed order was:

1. The out-of-flow line records "This book has no notes yet." (the book has not loaded).
2. The in-flow line mounts and records the sentence, correctly, with its whole height.
3. The out-of-flow line, on its way out, is laid out once more with the new sentence, squeezed to 26.5 points wide, and records that. It is a different owner, so `claim` starts the record afresh.
4. The out-of-flow line's `onDisappear` releases the record, which is now its own: the record is cleared.
5. The in-flow line's geometry does not change again, so nothing records again.

The earlier mend closed "a leaving line clears another line's record". This is "a leaving line writes over another line's record first". The page itself is right (the bitmap shows the sentence whole), and so are the three pins' expectations.

## Piece 1 — the oracle keeps a line's record while that line is on screen (pin first)

The rule to build: **a line that is leaving can neither overwrite nor clear the record of a line that stays.** The shape is yours; the simplest the orchestrator can see is one record per line (per owner) under a key, a release that removes only its owner's, and a read that returns the records of the lines still on screen. Whatever you choose:

- **Pin first, pure, red on today's oracle:** replay the measured order exactly (line A records; line B records its words, size and whole height; A records again with other words and no room; A releases) and expect B's record, whole height included, to be what a reader gets. Keep `aLineLeavingKeepsTheRecordAnotherLineWrote`; this is its sibling.
- **The three hosted sentence pins keep every expectation they have.** They go through the page's own layout, which is the point: do not replace them with a pin that hosts the line alone. If the helper must change how it reads (for instance, taking the one record whose words are the expected sentence), it must still fail when the line on screen is cut off, and it should refuse, by name, a steady state in which two lines stand under the key.
- The helper's `BookEmptyStateProbe.drawn[key] = nil` after the mount: window 11 shows it plays no part. Keep or drop it on what your design needs, and say which.
- Other readers of the oracle (`EmptyBookFirstMintTests` and any other suite reading `BookEmptyStateProbe`): find every one (`grep -rn BookEmptyStateProbe App/Variorum`) and keep each green without loosening it.
- A failing `#require` on the record should say what the oracle held (how many lines stood under the key, and each one's words' length, size and whole height), so that a later red reads without a diagnostic build.

## Piece 2 — round 5's R5-4 (two comments)

`MobileShellView.swift` (near the book route's `leave`) and `MobileBookView.swift` (the `onDeleted` note) count the callers of the page's leaving and miss one (Book Details' Archive on the daily Journal). State the rule, not the count (CLAUDE.md's comment rule).

## Piece 3 — WAIT for the orchestrator's word (do not start it)

A walk on the real app, taken while you do pieces 1 and 2, decides two things: whether the Outline's in-flow limit of eight stays (round 4's R4-4) and whether List, Read ▸ Pages and Book, which cap the sentence at two lines, cut the longest sentence (round 5's R5-3). The orchestrator will resume you with the measured widths and the verdicts. Until then touch no line limit, and leave `theOutlineDrawsTheLongestSentenceWholeAtTheNarrowestPage` as it is.

## Machine rules (unchanged, and binding)

- **Before ANY build or test, check for `App/Variorum/DerivedData/vx1323-QUIET`.** It is ON now (a coordinator quiet for another effort). While it exists: no `swift build`, no `swift test`, no `xcodebuild` of any kind. Never create, edit or delete that file. Write the code, commit it, and hand back saying it is unbuilt. Do not wait for the flag in a loop.
- If the flag is gone when you are ready: `xcodebuild build-for-testing` into `DerivedData/vx1323-b4-mac` only (no phone build is needed for these pieces; the phone change is comments). Never `xcodebuild test`, never launch the app, never boot a simulator: every hosted verdict is the orchestrator's, under a stage claim.
- Commit per piece by explicit path (never `git add -A`), no trailer of any kind, push after each. The repo is public: no identifier of a device, account or person in any file or message.
- Comments in code: what is true now and why; no dates, no round, batch, window or walk ids.
- Record: a section "AFTER ROUND 5 — the oracle's repair" at the end of BATCH 4 RECORD in `notes/plans/vx-1323-execution-plan.md` (the plan file is yours while you are live): each piece with its commit, what the pure pin replays, whether anything is built, and the hosted types owed. Every unverified claim marked PENDING.

## Your report

Each piece DONE or not with its commit; whether you built, with the result line as printed; the red-on-old the orchestrator should run for the new pure pin (a mutation or revert you name exactly, uncommitted, with where its product would be built); anything you are unsure of.
