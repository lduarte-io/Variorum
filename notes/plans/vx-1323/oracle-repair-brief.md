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

## Piece 3 — the line limits, as decided on the real app (window 12 in `stage-windows.md`; read it first)

The walk pictured the longest sentence the app can say (147 characters) on all four faces, in both voices, on the batch's app and on the old-limit app. Both findings are real.

**3a. The Outline's limit of eight stays (round 4's R4-4): nothing to build, one pin to ground.** Measured: at an 800-point window in Study the sentence is laid out 205 points wide and needs five lines; in Terminal it is 234 points wide and needs five already at 880. The old limit of four cut it in both (pictured). So `theOutlineDrawsTheLongestSentenceWholeAtTheNarrowestPage` and its 240 points are an ordinary window, not a contrived one: say in its doc where the number comes from (the real app lays this sentence 205 to 281 points wide at an 800 to 880-point window with the sidebar and the book's panel showing), in the comment rule's shape (what is true, no window or walk id). Also say, where `inFlowLineLimit` is declared, where the bound itself ends: under about 150 points of column the sentence needs more than eight lines.

**3b. List, Read ▸ Pages and Book take the stated bound (round 5's R5-3) — pin first.** Measured at an 880-point window, both voices: each of the three ends the sentence "#vx1323-n…" after two lines (List 292 × 28; Pages and Book 324 × 32). At a 1270-point window all three are whole. The three sites pass `lines: 2` (`BookListView.swift`, `PagedReadView.swift`, `SpreadBookView.swift`); all three are in flow (a row of the list's stack; between two spacers), so more lines take room and cover nothing. Check that yourself before you change them, and stop and say so if one is not.
- **The pin first**, through the page's own layout, as the Outline's pins go: mount `BookView` in each of the three modes at a window where the sentence needs more than two lines (880 points serves), in both voices, and expect the line drawn whole. Each site needs its own face name for the oracle's key (today the three pass none and share one key). Reuse the helper; do not fork it.
- **Then the fix:** the three sites pass `BookEmptyStateCopy.inFlowLineLimit`. If its name no longer fits a bound that four faces share, rename it once, everywhere, and say so.
- Do NOT add a margin to Pages or Book (the sentence runs edge to edge there; that is ticketed for her eye, not this piece).

**3c. One correction in the new pure pin.** It replays the leaving line as drawn 26.5 × 512. Window 11 measured it drawn 26.5 × 16 with a whole height of 512 (704 for the longest sentence). Use the measured numbers, since the pin's doc says they are measured.

**3d. Build once, and the red-on-old products, announced by name BEFORE you build them (as you did after round 4).** The QUIET flag is OFF now; still check it before every build.
- `DerivedData/vx1323-b4-mac` at the tip: `xcodebuild build-for-testing`, the result line as printed.
- ONE combined revert product, `DerivedData/vx1323-b4-mac-fixrevert`, from a throwaway worktree at the tip with uncommitted reverts: the ones leg B used that still apply (R-FIX-1, -3, -4, -7), the oracle's (R-FIX-9, and whatever revert makes `aLineLeavingKeepsTheRecordAnotherLineWrote` red on the new oracle), and the three faces back at two lines. Say for each pin which revert makes it red and at which expectation. Under R-FIX-1 one line draws the Outline's sentence throughout, so the Outline's sentence pins should be red there at their real expectations (cut off), not at "held 0 line(s)": say if you expect otherwise.
- The limit product, `DerivedData/vx1323-b4-mac-limitrevert`, rebuilt at the tip with the Outline's limit four alone: expected red, the narrowest-page pin in both voices; everything else green.
- The old throwaway worktree `~/dev/variorum-vx1323-b4-fixrevert` still holds earlier reverts: reset it to the tip or make a fresh one; leave no stale revert in a product.
- No phone build: piece 2 changed comments only. Say so if anything of yours touches a phone source line that is not a comment.
- Disk: about 45 GiB free. Delete nothing that is not yours.

## Machine rules (unchanged, and binding)

- **Before ANY build or test, check for `App/Variorum/DerivedData/vx1323-QUIET`.** While it exists: no `swift build`, no `swift test`, no `xcodebuild` of any kind. Never create, edit or delete that file. If it is on when you need to build, commit what you have and hand back saying it is unbuilt. Do not wait for the flag in a loop.
- Builds are `xcodebuild build-for-testing` only, into the products piece 3d names. Never `xcodebuild test`, never launch the app, never boot a simulator: every hosted verdict is the orchestrator's, under a stage claim.
- Commit per piece by explicit path (never `git add -A`), no trailer of any kind, push after each. The repo is public: no identifier of a device, account or person in any file or message.
- Comments in code: what is true now and why; no dates, no round, batch, window or walk ids.
- Record: a section "AFTER ROUND 5 — the oracle's repair" at the end of BATCH 4 RECORD in `notes/plans/vx-1323-execution-plan.md` (the plan file is yours while you are live): each piece with its commit, what the pure pin replays, whether anything is built, and the hosted types owed. Every unverified claim marked PENDING.

## Your report

Each piece DONE or not with its commit; every build's result line as printed; the hosted types OWED on the batch's product (as a `typeset -a` line, every name a declared test type); each revert product's expected reds by test name and the expectation each fails at; anything you are unsure of.
