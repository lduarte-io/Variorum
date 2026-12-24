# VX-1259 — 1.7 release readiness: the notes, the gate block, her look, the release

**STATUS: OPEN 2026-12-23.** `/run-phase vx-1259`. Branch `vx-1259-release-17-ready`, worktree `~/dev/variorum-vx-1259`, the Pro. The notes change merges first; her hands-on look (VX-1286) and the attended release each wait for her word. This session stays open as her release session after the notes merge.

## FOR A LATER READER

**What it is.** The last notes change before 1.7, and then 1.7 itself. Markdown only: the 1.7 release notes as reviewed, the phase skills' gate block brought level with the whole Mac run in four parts, the flake list, and her answers of 2026-12-23 written into QUESTIONS #298, #301 and #303. No Swift, no schema, no script.

**What was found.** The branch's first two commits were read by an independent reviewer before this run began: no blocker, six findings (THE SIX FINDINGS below). All six are fixed in one commit, each to the fix the review named.

**Her rulings, by id** (HER RULINGS below has her words):

- R-1259-1 — a whole Mac run always takes the screen, and waits while she is using the Pro; nothing runs in the background. It replaces that clause of R-1321-3.
- R-1259-2 — the `BookViewTests` timing line stays on the flake list until VX-1388 fixes the check.
- R-1259-3 — the phase skills say the whole Mac runs in parts.
- R-1259-4 — VX-1363 is parked and its measuring checkout removed.
- R-1259-5 — the find bar's cure (VX-1293) is kept.
- R-1259-6 — the server deploy runs as prepared, marker 16, with 1.7 on every device right after.

**The evidence lines that matter.** PENDING until the run's own lines exist: the hosted leg over `WhatsNewTests` and `VersionSchemeTests`, the cold review, the product read of the final wording. Headless, done: the release-notes guard reads clean, the version guard passes at 1.7, and the gate block is the same text in all three skills.

**Open.** Her look (VX-1286). The release, at her explicit go. LIVE STATUS below is the truth about both.

## LIVE STATUS

| Piece | State |
|---|---|
| main merged into the branch | DONE (`1fee1ded9`) |
| The six findings fixed, her answers in QUESTIONS, this record | DONE (this commit) |
| The cold review (Opus, `notes/REVIEW_PROMPT.md` verbatim) | NOT STARTED |
| The hosted leg: `WhatsNewTests`, `VersionSchemeTests` on the final tip | NOT STARTED — a stage GO from the window's holder |
| The product read of the final wording against the review | NOT STARTED — the wave coordinator's reader, asked for with the merge |
| The PR and the merge | NOT STARTED — after the three lines above, on the stage holder's GO |
| The look build, rebuilt from the final tip | NOT STARTED |
| Her look (VX-1286) | WAITS FOR HER |
| The release | WAITS FOR HER EXPLICIT GO |

## THE SIX FINDINGS

The review read `157caa289..2aeb76186` (five Markdown files) and ran no build or test. Its findings, in this record's words, each checked here against the code or the record it names before it was fixed.

| # | Severity | What was wrong | Checked against | The fix as built |
|---|---|---|---|---|
| 1 | MAJOR | The three skills' "The gate's shape" rule had lost "and in the background while she is at it" and gained "while the Pro is available for an uninterrupted foreground run", yet still cited R-1321-3 alone, which says the old clause. No ruling stood behind the new words, and the approved block was to go back to her if its text changed. | `notes/plans/vx-1321-dec-11-sitting.md` (R-1321-3); `notes/plans/vx-1324-test-harness-part-three.md`, HER BUNDLE; QUESTIONS #303 (b) | Her word came on 2026-12-23 (R-1259-1). The sentence stays as she chose it; the rule's citation now reads "(R-1321-3; R-1259-1 replaces its clause for when she is at the Pro, QUESTIONS #303 (b))" in all three skills; QUESTIONS #303 carries the answer. |
| 2 | MINOR | The release notes said an AI client can put "a note, a book or a chapter back from the Trash". A chapter is never in the Trash. | `Sources/VariorumMCP/MCPToolCatalog+Restore.swift` (`restore_chapter`: "chapters are not Trash items") | "put a note or a book back from the Trash, and restore a deleted chapter". |
| 3 | MINOR | The flake list's `BookViewTests` line had lost its PROVISIONAL mark while QUESTIONS #303 (a) still listed the choice as open. | `notes/KnownFlakes.md`; QUESTIONS #303 (a) | Her answer is recorded in #303 (R-1259-2); the line stands unmarked. |
| 4 | MINOR | The flake list still called the Takes margin-grid landing test (VX-953) a test that fails every time alone. It was fixed in PR #85 and passes alone. | `notes/plans/vx-1170-takes-compare-follow-ups.md`, FOR A LATER READER | Past tense: "was one until its fix landed". |
| 5 | NIT | "the driver that releases the claim on exit" said too much: both drivers keep the claim when they refuse before the run starts. | `Tools/hosted-run-parts --help` and `Tools/hosted-run --help`, THE CLAIM | "releases the claim when the run ends; a refusal before it starts releases nothing", in all three skills. |
| 6 | NIT | The release notes said what a deleted tag leaves behind says so "with its own Remove". A lane and a tagging-list entry have a remove; a gathering that can never match offers Delete Gathering…, and a book that stopped collecting has Edit…. | `notes/plans/vx-1323/design.md` §8 | "says so, and says what you can do about it". |

Beside the six, in the same commit: one curly apostrophe in `notes/KnownFlakes.md` made straight, as the rest of the file is.

The review's clean bill, kept short: the gate block was byte-identical across the three skills; both run commands exist and do what the skills say, finding 5 aside; the List-scroll line this ticket was opened for is gone from the notes; the notes' claims it traced were accurate; the process-text guard and the version guard passed.

## HER RULINGS

Her words, each with its date. Where a ruling answers a question put to her outside this repo, the question is restated here in this record's words.

- **R-1259-1 — whole Mac runs always take the screen (2026-12-23).** Asked: the gate block's sentence for when a whole Mac run goes in front. Her Dec 11 ruling had it in front while she is away and in the background while she is at the Pro; the run in four parts has no background mode; the branch's sentence read "while the Pro is available for an uninterrupted foreground run". The two options: keep that sentence, so that whole runs always take the screen and wait while she is using the Pro; or restore her Dec 11 clause and add only the two offered sentences. Her answer: "let's go with a for both." The first option. (The second question in that answer was another effort's.) It replaces the clause of R-1321-3, and of QUESTIONS #295 (c), for when she is at the Pro. The sentence in the skills is unchanged from the one she chose; only its citation was added.
- **R-1259-2 — the flake line stays (2026-12-23).** On the gate's one failing test, read as a flake on a line the closing session added itself (QUESTIONS #303 (a)): "that's fine to have on the list."
- **R-1259-3 — the skills say the run goes in parts (2026-12-23).** On the two sentences offered for the phase skills (QUESTIONS #303 (b)): "agreed that the instructions should be updated to match the new rule."
- **R-1259-4 — VX-1363 parked, the checkout removed (2026-12-23).** On closing or keeping VX-1363 and its measuring checkout (QUESTIONS #303 (c)): "park the ticket & delete the folder is fine I think - the tools are probably re-creatable, correct?" Both were done that day, before this run: the ticket is Parked, and the checkout `~/dev/variorum-vx-1324-pin4` is gone. The tools can be made again: the checkout's commit `1f212f43e` is in main's history, and its four probe files are kept under `notes/plans/vx-1324/probes/`.
- **R-1259-5 — the find bar's cure is kept (2026-12-23).** On VX-1293, keep or reverse (QUESTIONS #301 (c) and (f)): "keep the fix."
- **R-1259-6 — the deploy as prepared (2026-12-23).** On the deploy that goes with 1.7, marker 16 as built or 17 (QUESTIONS #298): "I'm good with running as prepared and installing 1.7 on every device of mine right after." Marker 16; the checklist is `notes/plans/vx-1085-deploy-checklist.md`. This is her answer to which deploy; the deploy, the release and every install still wait for her explicit go.

## EVIDENCE

- **The release-notes guard** (`Tools/Release/notes-guard.sh`, `notes_carry_process_text` on `ReleaseNotes-1.7.md`): clean.
- **The version guard** (`Tools/Release/version-guard.sh`, `mac_marketing_version_mismatch` at 1.7): passes.
- **The notes file's shape:** headings, one-line bullets and one paragraph; no line continues a bullet.
- **The gate block:** from "Five more gate rules" to the end of "Crash reports are counted by time", the same text in `run-phase`, `architect-phase` and `stage-coordinator`.
- **The hosted leg:** PENDING.
- **The cold review:** PENDING.
- **The product read:** PENDING.

## HER LOOK (VX-1286)

NOT STARTED. The list is on the ticket. The build she looks at is a Debug build of this branch's final tip on the dev store, under a stage claim. What she finds is written here.

## THE RELEASE

NOT STARTED. It waits for her explicit go, after the notes merge and her look. In order: the server deploy as prepared (`notes/plans/vx-1085-deploy-checklist.md`), the signed and notarized Mac release, the site, both Macs, the phone. What ran, with each run's own line, is written here.
