# VX-1259 — 1.7 release readiness: the notes, the gate block, her look, the release

**STATUS: THE NOTES CHANGE CLOSED 2026-12-24 (PR #88, merge `c16adaaa2`). HER LOOK AND THE RELEASE ARE OPEN**, in the same session, each at her word. `/run-phase vx-1259`, the Pro. What her look finds and what the release ran are added to this file's last two sections when they happen.

## FOR A LATER READER

**What it is.** The last notes change before 1.7, and then 1.7 itself. Markdown only: the 1.7 release notes as reviewed, the phase skills' gate block brought level with the whole Mac run in four parts, the flake list, and her answers of 2026-12-23 written into QUESTIONS #298, #301 and #303. No Swift, no schema, no script.

**What was found.** The branch's first two commits were read by an independent reviewer before this run began: no blocker, six findings (THE SIX FINDINGS below), all six fixed in one commit, each to the fix the review named. The run's own cold review then found ten more in round 1, six in round 2 and six in round 3, where it closed with no blocker or major (THE LADDER below): release-note lines that said something other than what the app does, a rule of hers rewritten where one clause was offered, and this record saying more than her ruling did.

**Her rulings, by id** (HER RULINGS below has her words):

- R-1259-1 — a whole Mac run always takes the screen, and waits while she is using the Pro; no whole Mac run goes in the background. It replaces that clause of R-1321-3. The small normal-host pass beside a gate is untouched.
- R-1259-2 — the `BookViewTests` timing line stays on the flake list until VX-1388 fixes the check.
- R-1259-3 — the phase skills say the whole Mac runs in parts: two offered additions, her approved sentences beside them unchanged.
- R-1259-4 — VX-1363 is parked and its measuring checkout removed.
- R-1259-5 — the find bar's cure (VX-1293) is kept.
- R-1259-6 — the server deploy runs as prepared, marker 16, with 1.7 on every device right after.
- R-1259-7 — before the public release, an upgrade from 1.6 with unsent changes is tried on a disposable old client.
- R-1259-8 — her yes to the 1.7 release notes, whole.
- R-1259-9 — the old-client check runs on test builds only; the real installer path is not done separately.
- R-1259-10 — the old-client check may reset its test account.
- R-1259-11 — the old-client check goes as designed; if its second half fails, the publish waits until the cause is understood.
- R-1259-12 — ⌘K under All wings stays as it is for 1.7.
- R-1259-13 — the line for people with more than one device is not added to the notes.
- R-1259-14 — the Delete Wing confirm's sentence is kept as built.
- R-1259-15 — her go for the release.
- R-1259-16 — her yes to the four steps that cannot be undone; the session runs the server commands.

**The evidence lines that matter.** The ladder closed at round 3 with no blocker or major. The wave's product read of the final wording found no false statement about a fix and cleared the merge; its six points are in THE PRODUCT READ. The hosted leg over `WhatsNewTests` and `VersionSchemeTests` on the final tip is quoted under EVIDENCE. Headless: the release-notes guard reads clean, the version guard passes at 1.7, and the gate block is the same text in all three skills.

**Tickets.** VX-1259 closes at the merge. Born: VX-1398 (the find bar's dead-key accent, left without a ticket when VX-1293 closed on R-1259-5), VX-1399 (AppSpec's line about where All wings sits in the wing menu; round 3, finding 4) and VX-1400 (the upgrade-and-send test, to land after the release).

**Open.** The release itself, which she cleared on 2026-12-24 (R-1259-15, R-1259-16) and which then stopped at its first build: main did not compile in the Release configuration (VX-1405, its own record `notes/plans/fixes/vx-1405-release-build-compiles.md`). The old-client upgrade check she added (R-1259-7), not yet run. The server's access token was dead and she replaced it (THE RELEASE). Done and no longer open: her read of the release notes (R-1259-8), her look (HER LOOK below), her wording review of the Delete Wing sentence (R-1259-14). LIVE STATUS below is the truth about each.

## LIVE STATUS

| Piece | State |
|---|---|
| main merged into the branch | DONE (`1fee1ded9`) |
| The six findings fixed, her answers in QUESTIONS, this record | DONE (`a6d561fde`) |
| The ladder, round 1 (Opus, `notes/REVIEW_PROMPT.md` verbatim) | DONE — 0 blocker, 1 major, 6 minor, 3 nit; every one agreed and fixed (THE LADDER) |
| The ladder, round 2 (a fresh reviewer; round 1's major earned it) | DONE — 0 blocker, 1 major, 1 minor, 4 nit; five agreed and fixed, one put to her (THE LADDER) |
| The ladder, round 3 (a fresh reviewer; round 2's major earned it) | DONE — 0 blocker, 0 major, 2 minor, 4 nit; all six agreed and fixed. THE LADDER IS CLOSED AT ROUND 3 |
| The hosted leg: `WhatsNewTests`, `VersionSchemeTests` on the final tip | DONE on `bd31ced4b` — "✔ Test run with 15 tests in 2 suites passed after 0.051 seconds." (executed 15, skipped 0). Run again on the final code `4906e40d7`, after the product read's points 1 and 2 changed two lines of the bundled notes — "✔ Test run with 15 tests in 2 suites passed after 0.048 seconds." (executed 15, skipped 0) |
| The product read of the final wording against the review | DONE — clear to merge, six points, all agreed and fixed (THE PRODUCT READ) |
| The PR and the merge | PR #88, merged `c16adaaa2` on the stage holder's GO |
| The look build, rebuilt from the final tip | DONE — `~/Library/Developer/Xcode/DerivedData/variorum-17-look-vx1259/Build/Products/Debug/Variorum.app`, Debug, 1.7 (17125), tree `4906e40d7`; its bundled notes compared byte for byte with the branch's file |
| Her read of the release notes, whole (FOR HER) | DONE — "yes on release notes" (R-1259-8, 2026-12-24) |
| Her answer on the offered line for people with more than one device (round 2, finding 6) | DONE — not added (R-1259-13) |
| Her wording review of the Delete Wing confirm's sentence (VX-1331, R-1321-8) | DONE — kept as built (R-1259-14) |
| Her look (VX-1286) | DONE — 2026-12-24, 00:45 to 01:08, all twelve items answered (HER LOOK) |
| The old-client upgrade check (R-1259-7) | THE PROCEDURE IS WRITTEN AND THE 1.6 BUILD MADE (`notes/plans/vx-1259/old-client-check.md`); its ladder's round 1 found 5 majors, round 2 found 2 and round 3 found 1, every finding fixed and pinned offline; round 4 is next; NOTHING RUN. Hers, all answered: test builds only (R-1259-9), the reset (R-1259-10), go as designed (R-1259-11) |
| The release | CLEARED BY HER 2026-12-24 (R-1259-15, R-1259-16). THE FIRST BUILD STOPPED: main does not compile in the Release configuration (VX-1405). Nothing was notarized, published or installed. It resumes when VX-1405 has merged. The server's access token, found dead at 01:15, was replaced by her at 01:33; the marker reads 15 and the grant sweep's baseline is taken |

## THE SIX FINDINGS

The review read `157caa289..2aeb76186` (five Markdown files) and ran no build or test. Its findings, in this record's words, each checked here against the code or the record it names before it was fixed.

| # | Severity | What was wrong | Checked against | The fix as built |
|---|---|---|---|---|
| 1 | MAJOR | The three skills' "The gate's shape" rule had lost "and in the background while she is at it" and gained "while the Pro is available for an uninterrupted foreground run", yet still cited R-1321-3 alone, which says the old clause. No ruling stood behind the new words, and the approved block was to go back to her if its text changed. | `notes/plans/vx-1321-dec-11-sitting.md` (R-1321-3); `notes/plans/vx-1324-test-harness-part-three.md`, HER BUNDLE; QUESTIONS #303 (b) | Her word came on 2026-12-23 (R-1259-1). The sentence stays as she chose it, with ", and waits while she is using the Pro" after it (the rest of her option; THE PRODUCT READ, point 5); the rule's citation now reads "(R-1321-3; R-1259-1 replaces its clause for when she is at the Pro, QUESTIONS #303 (b))" in all three skills; QUESTIONS #303 carries the answer. |
| 2 | MINOR | The release notes said an AI client can put "a note, a book or a chapter back from the Trash". A chapter is never in the Trash. | `Sources/VariorumMCP/MCPToolCatalog+Restore.swift` (`restore_chapter`: "chapters are not Trash items") | "put a note or a book back from the Trash, and restore a deleted chapter". |
| 3 | MINOR | The flake list's `BookViewTests` line had lost its PROVISIONAL mark while QUESTIONS #303 (a) still listed the choice as open. | `notes/KnownFlakes.md`; QUESTIONS #303 (a) | Her answer is recorded in #303 (R-1259-2); the line stands unmarked. |
| 4 | MINOR | The flake list still called the Takes margin-grid landing test (VX-953) a test that fails every time alone. It was fixed in PR #85 and passes alone. | `notes/plans/vx-1170-takes-compare-follow-ups.md`, FOR A LATER READER | Past tense: "was one until its fix landed". |
| 5 | NIT | "the driver that releases the claim on exit" said too much: both drivers keep the claim when they refuse before the run starts. | `Tools/hosted-run-parts --help` and `Tools/hosted-run --help`, THE CLAIM | First "releases the claim when the run ends; a refusal before it starts releases nothing"; then, at the ladder's finding 6, her approved sentence restored whole with one sentence after it: "A refusal before the run starts releases nothing." |
| 6 | NIT | The release notes said what a deleted tag leaves behind says so "with its own Remove". A lane and a tagging-list entry have a remove; a gathering that can never match offers Delete Gathering…, and a book that stopped collecting has Edit…. | `notes/plans/vx-1323/design.md` §8 | First "says so, and says what you can do about it"; then, at the ladder's round 3, finding 5: "says so, with a button beside it to remove or edit it." |

Beside the six, in the same commit: one curly apostrophe in `notes/KnownFlakes.md` made straight, as the rest of the file is.

The review's clean bill, kept short: the gate block was byte-identical across the three skills; both run commands exist and do what the skills say, finding 5 aside; the List-scroll line this ticket was opened for is gone from the notes; the notes' claims it traced were accurate; the process-text guard and the version guard passed.

## THE LADDER

### Round 1 — Opus, cold, `notes/REVIEW_PROMPT.md` verbatim, on tip `1dffc9048`

0 blocker · 1 major · 6 minor · 3 nit. No finding has a red-on-old pin: each is about whether a sentence is true, and its evidence is the code or record named. Each was traced here before it was fixed. Arbitrated against the code and her recorded words; every one AGREED.

| # | Severity | Finding | Traced against | Disposition |
|---|---|---|---|---|
| 1 | MAJOR | The notes said "Coming back to Takes could flash an empty page for a moment. Fixed." The page is still bare until the board has read the note. What was removed is the empty-note sentence shown in that moment on a note full of text. | `TakesBoardView` (the bare page before the first projection, P-1170-1); QUESTIONS #301 (a); `notes/plans/vx-1170/acceptance-walk.md` (the bare phase measured after the fix) | AGREED, fixed: "Coming back to Takes could show "Nothing here yet" for a moment on a note full of text. Fixed." |
| 2 | MINOR | The notes put "duplicate a book" under Edit. The tool is decided at read on the book and write new on its wing. | `Sources/VariorumMCP/MCPToolCatalog+DuplicateBook.swift` (`rung: .writeNew`); the rung's shown name, `MCPPaneCopy` ("Write new") | AGREED, fixed: taken out of the Edit list; "With Write new on a wing, it can duplicate a book it can read." |
| 3 | MINOR | "The list of matching tags … could be hidden behind the page" names a fault only Debug builds had. A released build cut the list off on a book's card. The dark-mode half was true. | `notes/plans/vx-1233/inv-vx-1225.md`; QUESTIONS #294 addendum 3; commit `3a8fb87dd`; the 1.6 release commit's `TagInlineField` (`dark: false`) | AGREED, fixed: "The list of matching tags under a tag field showed light-mode colours in dark mode, and on a book's card it could be cut off at the card's edge. Fixed." |
| 4 | MINOR | The merged-tag line named two faults no released build could have had (a lost colour, a lane) and promised that everything that named either copy keeps working. That holds for merges from 1.7 on: 1.6 kept one copy and left no pointer, and the heal of past merges was built and removed (VX-1325). | The 1.6 release commit's `Repairs.swift` (`repairTagPathCollision`: applications re-pointed, the duplicate tombstoned, no pointer; no colour or lanes in that schema); `notes/plans/vx-1186-execution-plan.md` | AGREED, fixed: "If two devices each made a tag with the same name before syncing, a gathering or book that used the other copy could stop matching. Fixed: from now on, everything that named either copy keeps working." |
| 5 | MINOR | This record and the QUESTIONS #303 addendum said "nothing runs in the background". Her ruling is about the whole Mac run; the normal-host pass beside a gate stays. | The skills' own gate block; QUESTIONS #295 (b) | AGREED, fixed in both: "no whole Mac run goes in the background", the normal-host pass named as untouched. |
| 6 | MINOR | "A long run releases its own claim" was rewritten where one clause had been offered to her, and lost "however it ends". | `notes/plans/vx-1324-test-harness-part-three.md`, HER BUNDLE (the five rules approved as worded); QUESTIONS #303 (b) | AGREED, fixed: her sentence restored whole, the offered clause appended, one sentence added and shown to her (R-1259-3 says which). |
| 7 | MINOR | Her wording review of the Delete Wing confirm's sentence belongs to the session that releases 1.7 (R-1321-8), and this record did not name it. | `notes/plans/vx-1321-dec-11-sitting.md` (R-1321-8); the sentence as built, `WingsModel+Mac.swift` (`deleteMessage`) | AGREED: a LIVE STATUS row that waits for her, and the sentence put to her in chat before the release. |
| 8 | NIT | The flake list said the timing check's margin "is a few milliseconds in every whole-Mac run". Measured: about 20 ms at the median, 2.4 ms at its thinnest, over sixteen kept runs. | `notes/plans/vx-1387/shared-run.md` | AGREED, fixed with the measured numbers. |
| 9 | NIT | QUESTIONS #295 (c) and the Dec 11 sitting's R-1321-3 line did not point at the ruling that replaces their clause. | Both files | AGREED: one pointer on each. |
| 10 | NIT | `notes/QUESTIONS.md` was edited on the branch before the merge moment. | CLAUDE.md, parallel sessions | AGREED as a check, not a move: main is merged in last, and the three addenda are re-read against it before the PR merges. No other effort merges until 1.7 is released, so no other session writes that file meanwhile. |

Its clean bill, kept short: the gate block the same in all three skills; both guards clean; the notes' format as `WhatsNewTests` pins it; the six earlier fixes in the text; every AI-tool act but finding 2 matched to the tool catalog with the permission stated; the Timeline, All wings and new-gathering lanes lines read in code; the other lines read against their runs' records only.

### Round 2 — Opus, cold, a fresh reviewer, on tip `2dcc4e7c6`

0 blocker · 1 major · 1 minor · 4 nit. Round 1's ten fixes were re-read and stand; finding 3 below sharpens one of them. Again no finding has a red-on-old pin, and each was traced here before it was fixed.

| # | Severity | Finding | Traced against | Disposition |
|---|---|---|---|---|
| 1 | MAJOR | The notes said of All wings "Search and ⌘K follow it." The Library's search does. ⌘K opens in the standing wing every time, and its last row widens it. | `CommandPalette.prepare()` (`widened = false` on every open) and its search's span; `PaletteAllWingsTests` ("a new open starts in her wing") | AGREED, fixed: "Search there covers every wing, and ⌘K's last row, "Search all wings for…", widens ⌘K the same way." |
| 2 | MINOR | The Settings ▸ Tags line was backwards: it said a new tag "could land in the wing you had just left". The old fault put it in the wing just switched to, while the list still showed the one before; the fix puts it where the list is. | `VX960CreateTagWingTests.aRootTagIsBornInTheWingThePaneLists` | AGREED, fixed: "…could land in a different wing from the one the list showed. Fixed." |
| 3 | NIT | "With Write new on a wing, it can duplicate a book it can read" allowed any wing. The grant must be on the book's own wing. | `MCPWriteTools+DuplicateBook.swift` (decided on the book's `wingID`) | AGREED, fixed: "With Write new on a book's wing, …". |
| 4 | NIT | The Wings pane line said "rename, move or delete one". Beside the reorder it already names, nothing moves a wing; the door is Move Everything…. | `WingsPaneCopy` | AGREED, fixed: "Rename a wing, move everything in it to another wing, or delete it." The bullet is now three short sentences. |
| 5 | NIT | "One Undo Delete Tag puts all of it back." The app's own confirm adds "while the app stays open", since that undo lasts one session. | `TagDeletionCopy.undoAllLine` | AGREED, fixed: the same four words added. |
| 6 | NIT | An omission, and her call: nothing in the notes says that a device still on 1.6 pauses syncing once the server moves, until it updates. The app says so itself when it happens; no earlier notes file has carried such a line. | `notes/plans/vx-1085-deploy-checklist.md`; `SyncSchema`'s pause sentence | PUT TO HER, not added: a new line in public copy is hers. The option offered: "If you use Variorum on more than one device, update each one: a device on an older version pauses syncing until it is updated." |

Its clean bill, kept short: round 1's ten fixes each match their evidence; exactly the listed sentences differ from the draft she approved; the gate block the same in all three skills, her claim sentence whole again; no live rule still carries the replaced background clause; the rulings agree with the four QUESTIONS addenda; both guards clean. Read against their runs' records only, not code: Codex, the find bar, typing saved first, the take panel, the margin-grid glide, the callout emoji, blank takes, the "block" Trash row, the drag lines, the new-note jump, the wing-name cost, the gathering count, the renamed wing in the Open list, the deleted book's page.

### Round 3 — Opus, cold, a fresh reviewer, on tip `cfcbe9b28`

0 blocker · 0 major · 2 minor · 4 nit. Round 2's fixes were re-read against code and stand. With no new blocker or major, **the ladder closes at round 3.** No later round reads these six fixes, so the wave's product read of the final wording is asked to read them by name.

| # | Severity | Finding | Traced against | Disposition |
|---|---|---|---|---|
| 1 | MINOR | The lane-move line for AI clients read as a stop: "it is refused, with the reason, before it would remove a tag beyond the lane's own". The client lifts the refusal itself by asking again with the tag named. | `MCPWriteTools+Lanes.swift` (`removesTagsWords`: "To move it and take it off, call again with allow_removing…") | AGREED, fixed: "a move that would take off a tag beyond the lane's own is refused the first time, naming the tag, and goes ahead only when the client asks again and says so". |
| 2 | MINOR | This record said "the draft she approved on 2026-12-23" and quoted no word of hers for it. | Her words of that day, below | AGREED. What she said, 2026-12-23, after her five decisions: "I read the prepared list of changes and I'm fine". The sentence does not name the notes file. The record now says "the draft she read", and the whole notes file waits for her read before the release, as her standing rule for release notes has it. |
| 3 | NIT | "Selection rings in Settings" was one ring, around the chosen palette. | Commit `53a5d71db` ("the sweep of every Settings face found that one site") | AGREED, fixed: "The ring around the chosen palette in Settings showed in system blue instead of the app's accent. Fixed." |
| 4 | NIT | "The wing menu's last entry, All wings" — it is the last of the list of wings, with the Snippets line and the wing's own acts under it, and it is drawn only while a second wing exists. | `WingSwitcherMenu` | AGREED, fixed: "With more than one wing, All wings, at the end of the wing menu's list of wings, shows every wing's notes in the Library, …". |
| 5 | NIT | A deleted tag's leftover "says what you can do about it": the sentences say why; the way out is a button beside each. | `TagNameWords` (the three sentences); `notes/plans/vx-1323/design.md` §8 | AGREED, fixed: "says so, with a button beside it to remove or edit it." This replaces the fix to the first review's finding 6. |
| 6 | NIT | THE RELEASE named two of the things the release waits for and left out her read of the changed sentences, her wording review of the Delete Wing sentence and the offered line. | This record | AGREED, fixed: THE RELEASE lists every wait, and LIVE STATUS says her read gates the release and not the merge. |

Its clean bill, kept short: round 2's five fixes each re-read in code; the FOR HER table matched the lines that differed from the draft; eight lines the earlier rounds had read only in records now read in code (Codex's handshake, the callout's one emoji, blank takes, the "block" Trash row, the drop lines, the margin-grid glide, typing saved first, the take panel); six more confirmed from run records and commits only (the gathering count, the scrolling wing name's cost, the renamed wing in the Open list, the new-note jump, the deleted book's page, the find bar); the gate block the same in all three skills; the flake list's numbers; the QUESTIONS addenda against the rulings. It ran no test: the machine was under another session's load.

## THE PRODUCT READ

The wave's own read of the final wording, by a fresh Opus reader outside this session, on tip `bd31ced4b`: it compared the independent review's six findings with THE SIX FINDINGS and the final text, and was the second reader of round 3's six fixes. Its verdict: clear to merge; no false statement about a fix; none of the six findings lost or softened. It ran nothing, and did not trace about seventeen of the Fixed lines beyond this record and the earlier rounds. Its six points, each AGREED:

| # | Point | Disposition |
|---|---|---|
| 1 | The Wings pane line said "or delete it"; a wing deletes only once it is empty. | Fixed: "…or delete it once it's empty." |
| 2 | Round 3's lane-move line was right for the usual path only: a client that names the tag at the start is not refused, and "the lane's own" did not say which lane. | Fixed, in the tool's own terms (`move_note_to_lane`'s description): "if the new lane's rule leaves out a tag the note wears, the move is refused, naming the tag, unless the client says to take it off". |
| 3 | THE RELEASE still listed the old-client check as hers to decide after R-1259-7 recorded her decision. | Fixed: the bullet is gone and the list's lead-in reworded. |
| 4 | THE SIX FINDINGS row 6 gave the fix round 3 replaced; FOR A LATER READER still said pending. | Fixed, both. |
| 5 | The skills' gate sentence never said what happens while she is using the Pro. The option she chose said it: whole runs always take the screen and wait while she uses the Pro. | Fixed under R-1259-1: ", and waits while she is using the Pro" after the sentence she chose, in all three skills; shown to her. |
| 6 | The offered line for people with more than one device belongs in FOR HER as its sentence, beside the Delete Wing sentence, so her yes covers both. | Done: both sentences are in FOR HER. |

## FOR HER — the release notes, and the sentences changed since the draft she read

The whole file is shown to her in chat for her yes; her answer is written here. Her words of 2026-12-23 on the draft as it then stood: "I read the prepared list of changes and I'm fine". Each "was" below is that draft (`2aeb76186`).

| Where | Was | Now | Why |
|---|---|---|---|
| Fixed, Takes | "Coming back to Takes could flash an empty page for a moment. Fixed." | "Coming back to Takes could show "Nothing here yet" for a moment on a note full of text. Fixed." | The page is still bare for a moment; the false sentence is what went. |
| Fixed, tags in sync | "…the merged tag could lose its colour, and a gathering, lane or book that used the other copy could stop matching. Fixed: everything that named either copy keeps working, and a chosen colour is kept." | "…a gathering or book that used the other copy could stop matching. Fixed: from now on, everything that named either copy keeps working." | Colours and lanes are new in 1.7, so no one lost one. A merge that already happened under 1.6 is not mended. |
| Fixed, the tag field | "The list of matching tags under a tag field could be hidden behind the page, and in dark mode its tags showed light-mode colours. Fixed." | "The list of matching tags under a tag field showed light-mode colours in dark mode, and on a book's card it could be cut off at the card's edge. Fixed." | Hidden behind the page happened only in test builds. |
| Fixed, Settings ▸ Tags | "…right after switching wings could land in the wing you had just left. Fixed." | "…right after switching wings could land in a different wing from the one the list showed. Fixed." | The old line had it backwards. |
| Fixed, Settings | "Selection rings in Settings showed in system blue instead of the app's accent. Fixed." | "The ring around the chosen palette in Settings showed in system blue instead of the app's accent. Fixed." | It was one ring. |
| New, All wings | "The wing menu's last entry, All wings, lists every wing's notes in the Library, each row marked with its wing's colour. Search and ⌘K follow it." | "With more than one wing, All wings, at the end of the wing menu's list of wings, shows every wing's notes in the Library, each row marked with its wing's colour. Search there covers every wing, and ⌘K's last row, "Search all wings for…", widens ⌘K the same way." | It is the last of the wings, not of the menu, and only with a second wing. ⌘K opens in the wing she stands in; its last row is what widens it. |
| New, the Wings pane | "Put your wings in order (the order ⌘1–⌘9 follow), give each a colour, rename, move or delete one, and choose which wings take part in All wings and in Starred." | "Put your wings in order (the order ⌘1–⌘9 follow) and give each a colour. Rename a wing, move everything in it to another wing, or delete it once it's empty. Choose which wings take part in All wings and in Starred." | Nothing moves a wing; the door moves everything in it. A wing deletes only when empty. |
| New, deleting a tag | "One Undo Delete Tag puts all of it back. What a deleted tag leaves behind says so, with its own Remove." | "One Undo Delete Tag puts all of it back while the app stays open. What a deleted tag leaves behind says so, with a button beside it to remove or edit it." | The undo lasts one session, as the app's own confirm says. Not every leftover has a Remove. |
| AI tools, lanes | "…move notes between lanes (it is refused, with the reason, before it would remove a tag beyond the lane's own)…" | "…move notes between lanes (if the new lane's rule leaves out a tag the note wears, the move is refused, naming the tag, unless the client says to take it off)…" | The refusal is not a stop: the client can say to take the tag off, at the start or after the refusal. |
| AI tools, books | "…give one book its own copy of a note, duplicate a book, and put a note, a book or a chapter back from the Trash." | "…give one book its own copy of a note, put a note or a book back from the Trash, and restore a deleted chapter. With Write new on a book's wing, it can duplicate a book it can read." | A chapter is never in the Trash. Duplicating a book needs Write new on the book's wing, not Edit. |

Two sentences wait for her beside the notes, both before the release:

- **Offered and not added** (round 2, finding 6; the product read would include it): "If you use Variorum on more than one device, update each one: a device on an older version pauses syncing until it is updated."
- **The Delete Wing confirm, as built, for her wording review** (R-1321-8): "It's empty. Its shelves go with it. Anything deleted from it that is still in the Trash stays there, and comes back to Home if you put it back."

In the three skills: the citation "(R-1321-3; R-1259-1 replaces its clause for when she is at the Pro, QUESTIONS #303 (b))"; after the sentence she chose, ", and waits while she is using the Pro", the rest of the option she picked; and one new sentence under "A long run releases its own claim": "A refusal before the run starts releases nothing."

## HER RULINGS

Her words, each with its date. Where a ruling answers a question put to her outside this repo, the question is restated here in this record's words.

- **R-1259-1 — whole Mac runs always take the screen (2026-12-23).** Asked: the gate block's sentence for when a whole Mac run goes in front. Her Dec 11 ruling had it in front while she is away and in the background while she is at the Pro; the run in four parts has no background mode; the branch's sentence read "while the Pro is available for an uninterrupted foreground run". The two options: keep that sentence, so that whole runs always take the screen and wait while she is using the Pro; or restore her Dec 11 clause and add only the two offered sentences. Her answer: "let's go with a for both." The first option. (The second question in that answer was another effort's.) It replaces the clause of R-1321-3, and of QUESTIONS #295 (c), for when she is at the Pro. What it reaches is the whole Mac run: the tests the in-front road skips still run in a normal-host pass beside it, as the same rule says, and the one test that runs in the background only (QUESTIONS #295 (b)) is untouched. The sentence in the skills is the one she chose, with its citation and, after it, ", and waits while she is using the Pro": the rest of the option as she picked it, added at the product read's point 5 because the rule did not otherwise say what a run does while she is at the Pro.
- **R-1259-2 — the flake line stays (2026-12-23).** On the gate's one failing test, read as a flake on a line the closing session added itself (QUESTIONS #303 (a)): "that's fine to have on the list."
- **R-1259-3 — the skills say the run goes in parts (2026-12-23).** On the two sentences offered for the phase skills (QUESTIONS #303 (b)): "agreed that the instructions should be updated to match the new rule." As landed: under "The gate's shape", the offered sentences word for word. Under "A long run releases its own claim", her approved sentence whole, the offered clause after it ("for the whole Mac, `Tools/hosted-run-parts run --claim <name> --release`"), and one sentence that was not offered to her and is shown to her before the merge: "A refusal before the run starts releases nothing."
- **R-1259-4 — VX-1363 parked, the checkout removed (2026-12-23).** On closing or keeping VX-1363 and its measuring checkout (QUESTIONS #303 (c)): "park the ticket & delete the folder is fine I think - the tools are probably re-creatable, correct?" Both were done that day, before this run: the ticket is Parked, and the checkout `~/dev/variorum-vx-1324-pin4` is gone. The tools can be made again: the checkout's commit `1f212f43e` is in main's history, and its four probe files are kept under `notes/plans/vx-1324/probes/`.
- **R-1259-5 — the find bar's cure is kept (2026-12-23).** On VX-1293, keep or reverse (QUESTIONS #301 (c) and (f)): "keep the fix."
- **R-1259-6 — the deploy as prepared (2026-12-23).** On the deploy that goes with 1.7, marker 16 as built or 17 (QUESTIONS #298): "I'm good with running as prepared and installing 1.7 on every device of mine right after." Marker 16; the checklist is `notes/plans/vx-1085-deploy-checklist.md`. This is her answer to which deploy; the deploy, the release and every install still wait for her explicit go.
- **R-1259-7 — the old-client upgrade is tried first (2026-12-23).** Asked whether this release should also try what had never been tried, an existing 1.6 install that holds unsent changes being upgraded by the public path: "yes, R-17 should add it on a disposable old client before the public release." What counts as a disposable old client, and what counts as the unsent changes surviving, is this run's to design and hers to accept: the design as put to her is under THE RELEASE.
- **R-1259-8 — her yes to the 1.7 release notes, whole (2026-12-24).** Shown the file as it stood after the ladder, with the lines that differed from the draft she had read marked, and then the two lines the product read changed: "yes on release notes".
- **R-1259-9 — the old-client check runs on test builds only (2026-12-24).** Told that test builds on the test library leave out the real apps and the installer step, and that the real path would need a second macOS user and her hands: "i know that the real update mechanism works because i've been using it on my air this whoel time - I don't see why the real installer path needs to be done separately."
- **R-1259-10 — the check may reset its test account (2026-12-24).** Asked because her standing ruling names the first-run walk: "the check can rest its test account, test accounts are always session domains and i don't care what's done in the test accounts." It covers every reset the procedure makes of `del`: before Window A, after the verdict, and once more each time Window A is started again.
- **R-1259-11 — the old-client check goes as designed (2026-12-24).** Told that the app's send against the real server can be seen only after the server update, which cannot be undone; that the engine's send had been shown headless; and that a rehearsal on a throwaway server would cost far more than making a project: "I agree that we can go ahead with it as planned, knowing that if the second half fails, the publish will wait until we understand."
- **R-1259-12 — ⌘K under All wings stays as it is for 1.7 (2026-12-24).** Told that ⌘K opens in the wing she stands in and its last row widens it, and what the alternatives would be: "we'll leave the wing thing for 1.7 - if I find it's a problem, I'll ticket it and fix it later".
- **R-1259-13 — the multi-device line is not added (2026-12-24).** On the one line offered for the notes, "If you use Variorum on more than one device, update each one: a device on an older version pauses syncing until it is updated.": "I don't think this is necessary, each device shows the note. maybe it can be added as a note in the future if we see one account has an updated and a non updated device".
- **R-1259-14 — the Delete Wing confirm's sentence is kept (2026-12-24).** Her wording review, placed in this session by R-1321-8, done with the confirm on screen in her look (item 9 of the list she worked from: make a wing in Settings ▸ Wings, delete it, read the sentence): "9. good".
- **R-1259-15 — her go for the release (2026-12-24, in this session's tab).** After her look: "ok 1.7 is cleared for release, my phone is available".
- **R-1259-16 — the four steps that cannot be undone (2026-12-24).** Put to her as one list: the server update, from which every 1.6 pauses syncing until it updates; publishing the DMG and the update feed; installing 1.7 into /Applications on the Pro, with a safety copy first that is the only way back to 1.6; installing 1.7 on her phone. And whether she types the server commands or the session runs them. Her answer: "ok i'll tell you when my phone has that copied and sent. yes to all four, and you should run the commands". (What is "copied and sent" is her phone's timing table, which another effort needs from before the new build goes on.) The yes was given to a build thought ready; the build then failed to compile (VX-1405), and she was told so at once.

## EVIDENCE

- **The release-notes guard** (`Tools/Release/notes-guard.sh`, `notes_carry_process_text` on `ReleaseNotes-1.7.md`): clean.
- **The version guard** (`Tools/Release/version-guard.sh`, `mac_marketing_version_mismatch` at 1.7): passes.
- **The notes file's shape:** headings, one-line bullets and one paragraph; no line continues a bullet.
- **The gate block:** from "Five more gate rules" to the end of "Crash reports are counted by time", the same text in `run-phase`, `architect-phase` and `stage-coordinator`.
- **The hosted leg** (`Tools/hosted-run --targeted`, tree `bd31ced4b`, the product above, 2026-12-23 23:44): "✔ Test run with 15 tests in 2 suites passed after 0.051 seconds." Executed 15 (passed 15, failed 0), skipped 0, from the result bundle; the two suites named, both started; "VERDICT: GREEN (0) - 15 test(s) executed over 1 run(s)"; the driver released the claim. **Again on the final code** (tree `4906e40d7`, the product rebuilt in place, 2026-12-23 23:54), after the product read changed two lines of the notes: "✔ Test run with 15 tests in 2 suites passed after 0.048 seconds." Executed 15, skipped 0; "VERDICT: GREEN (0) - 15 test(s) executed over 1 run(s)"; the claim released. No whole Mac run is owed: nothing outside `notes/`, the three skills and this one bundled Markdown file differs from the tree the wave's gate ran on (`13220346c`).
- **The ladder:** closed at round 3, 0 blocker and 0 major in its last round (THE LADDER).
- **The product read:** clear to merge (THE PRODUCT READ).

## HER LOOK (VX-1286)

DONE: 2026-12-24, 00:45 to 01:08, on the Pro, the Debug build 1.7 (17125) of tree `4906e40d7` on the dev store, launched plain (no test road, no sign-in) under the stage claim `vx-1259`; the session posted no event. She worked down a list of twelve items given to her in this session's tab. Her words, item by item:

1. Help ▸ What's New: "fine."
2. ⌘F in Takes, typing at once: "fine".
3. The margin grid's glide, 0.2 s: "it's good". VX-1219 closed.
4. A take panel open in Write, ⌘K: the palette opened over the panel. "I can't click history while command k is open but that's fine." Whether the panel's own history button opens History & Lineage once the palette is closed she did not say; VX-687 stays open for that one press.
5. "make outline note prsesed twice making two notes is fine." VX-789 closed with no change.
6. Lanes: "there's a slight lag when dragging things between lanes - ticket it but make it low priority. it takes like half a second or maybe less to settle, but I feel like it could be a bit faster, but it's really a minor optimization issue in the course of things. pressing the new note is working fine, also a touch slow, but again, that's not really a serious issue." VX-1270 is Low with her words. The Pro had been under a load of about 200 from other sessions' builds until minutes before, so the feel wants one more look on a quiet machine.
7. A book's Outline: "looks liek dragging a note under another note isn't working, even though dragging an ote on top of another note is working. ticket it but it should not hold 1.7". Filed VX-1404.
8. Settings ▸ Wings, All wings, ⌘K: "good". (R-1259-12.)
9. The Delete Wing confirm: "good". (R-1259-14.)
10. The Delete Tag confirm: "it was readable, but i have a "make menus easier to read" ticket - add this to that, because I feel like it could be a bit clearer and is a lot of paragraphs to look through. so I think it could be clearer but it is all readable at the very least. I think that it could use better priortization like a bulleted list of what will be impacted though that's easier to skim." Added to VX-216.
11. The gathering that can never show a note, and the book that stopped collecting: "works fine."
12. The palette ring in Settings: "that's fine."

"I didn't delete any notes." Her four screenshots were in a temporary folder that was gone before they could be saved; the tickets describe what they showed. Not looked at, and still on VX-1286: the phone's tag-delete confirm, the gathering page after a tag delete on the phone (VM-295), and Codex with her own setup once 1.7 is installed.

## THE RELEASE

CLEARED BY HER on 2026-12-24 (R-1259-15, R-1259-16), and stopped at its first build.

**The first build, 2026-12-24 01:12 to 01:16.** `Tools/Release/release.sh --version 1.7` from a clean checkout of main's tip `952e8b6a0` (`~/dev/variorum-release-17`, used so that no other session's commit could move the tree under the script), under the stage claim `vx-1259`. Its preflight passed whole ("zero Variorum instances", "notary credential 'VariorumNotary' answers", "this host may script Finder", "Variorum-1.7.dmg is unpublished (the DMG host answers 404) and unbuilt here", build number 17133). Its archive failed: "** ARCHIVE FAILED **", "BookPanelView.swift:618:45: error: cannot find 'BookPanelDropProbe' in scope" (and at 624), "release.sh exit 5". Two lines of the Book Panel name a Debug-only type, so main had not compiled in the Release configuration since 2026-12-14, and no gate builds that configuration. Nothing was notarized, published or installed, and no `Releases/1.7` folder was made. The fix is VX-1405; the build number 17133 is dead, since the fix's merge moves the count. The console log is kept at `~/dev/variorum-builds/1.7-release-console.log` on the Pro.

**The server's access token was dead, and she replaced it.** The read-only marker probe through `Tools/prod-read.sh` answered `{"message":"Invalid access token"}` at 01:15. Every server tool reads that token: the probes, the test account's reset, the deploy. She replaced it in the credentials file at 01:33 (its value never passed through this session or a chat). Read right after, both read-only: the marker, `[{"marker":15}]`; and the grant sweep's BASELINE, 70 rows, 65 OK · 5 INFO, none mismatched, unexpected or missing, kept at `~/dev/variorum-builds/1.7-window/grant-sweep-before.json` on the Pro. The sweep after the deploy must read the same.

**The phone's builds carry code-coverage instrumentation** (found by the capture-lag effort, confirmed here on the staged build's binary: its `__llvm_prf_*` and `__llvm_cov*` sections). It is in the November build on her phone too, so it is not new. A settings read resolves it for the build action of both schemes and not for the Mac's archive action, which is the release's road; the exported Mac app's binary is read before anything is notarized. Whether 1.7's phone build goes on as built or rebuilt without it is put to her.

The waits as they stood before her go, each now settled or named above:

- the notes merged: done (PR #88, `c16adaaa2`);
- her read of the release notes, whole (FOR HER): done, "yes on release notes" (R-1259-8); the offered line for people with more than one device is not added (R-1259-13);
- her wording review of the Delete Wing confirm's sentence (R-1321-8): done, kept as built (R-1259-14);
- her look (VX-1286): done (HER LOOK);
- the old-client upgrade check (R-1259-7), the half of it that can run before the server moves.

The order from here: VX-1405 merged; the release build and its notarization from main's new tip; the first-run drill's hosted tests; the old-client check's Window A with a Debug build of that same tip (A-1259-3); then, each told to the stage holder and the wave coordinator before it starts, the server deploy as prepared (`notes/plans/vx-1085-deploy-checklist.md`, run by this session at her word, R-1259-16), the first-run walk, the old-client check's Window B, the publish by the site's runbook, the Pro's install behind a safety copy, her Air, an edit each way, and the phone once she has copied its timing table. What ran, with each run's own line, is written here.

**The old-client check as put to her.** Her answers: on test builds only (R-1259-9), its test account may be reset (R-1259-10), and it goes as designed, with the publish waiting if the second half fails (R-1259-11). The disposable client is the test library on the Pro with one of the first-run walk's own test accounts, never her library or account. A Debug build of the 1.6 release commit (`1e2e7a2c4`) signs in on the production test road and syncs a few notes; with its sync held off it gets three edits that stay unsent (a new note, a change to a synced note, a new tag on a note); a Debug build of the release commit opens that library; once the server is at marker 16 its first round must send the three; a second, fresh library joins the same account and must show all three, word for word, with no conflict take, no error and nothing in the Trash that was not put there. The first three steps run before the server moves, so a failure is found first; the last two can only run inside the window, between the server update and the publish. What it leaves out, said to her as a narrowing: the real apps and the installer step (Sparkle's update, or the DMG), because on her user account on the Pro any real-id build opens her real library; that path would need a second macOS user on the Pro and her hands. Not yet confirmed: that a launch without the road's switch holds sync off while the edits are made.

**The procedure of record is `notes/plans/vx-1259/old-client-check.md`** (an Opus implementer's batch, headless: eight traces, the 1.6 Debug build, the steps in two windows with their pass lines and stop rules, and a driver tried over temporary folders). Nothing in it has run. What the traces changed in the design above: the launch without the switch does hold sync off, and the procedure uses a closer form of the same hold; the first-run walk script cannot drive either leg, because it ends by resetting the account; the account is `del`, never `std`, which is the release's own; what waits unsent is read from Settings ▸ Data Safety and from the unencrypted copy the app exports.

**The orchestrator's rulings on it** (the numbers are its FOR THE ORCHESTRATOR list):

- **A-1259-1 (its 3) — how sync is held off:** the road's switch with a list that names nobody. It can only ever admit nobody, it is the app's own pinned refusal ("this account isn't a listed test account"), and it shows the count of what waits.
- **A-1259-2 (its 4) — the account:** `del`.
- **A-1259-3 (its 5) — which 1.7:** the Debug product on disk, while main's code is identical to its tree. Any app code that lands before the release means a Debug build of the release commit and Window A again.
- **A-1259-4 (its 6) — giving the dev store back:** every file's md5 compared, no proving launch. The one notice the next launch will show ("This is a different library than the one this Mac last had open") is told to the stage holder at each window's release.
- **A-1259-5 (its 7) — the two held launches:** both stay, so the count before and after the upgrade is the same number.
- **A-1259-6 (its 2) — resetting the test account:** asked of her first. Her standing ruling names the first-run walk; this is another walk on the same accounts. **Answered: yes, for every reset the check makes (R-1259-10).**
- **Its 1 was hers, and is answered: as designed (R-1259-11).** Whether the unsent edits are SENT by the app against the real server can be seen only after the server moves, which cannot be undone. Two things the procedure's cold review changed in how this was first put to her. **The send has been shown headless**, for the engine: the reviewer wrote a test in a scratch clone in which a store at the 1.6 schema with synced rows and the three held edits migrates, is refused at marker 15 with its outbox unchanged, sends at marker 16, and a fresh second client ends equal row for row with no conflict take; it passed there, and failed with one waiting row deliberately lost in a migration. Its limits: the edits are raw SQL through the store's triggers, not 1.6's own operations; it needed two test seams outside the test file, so it is kept as text under `notes/plans/vx-1259/probes/` and lands after the release (VX-1400); it proves the engine, not the app or the real server. **And the rehearsal on a throwaway server costs far more than making a project:** with such a project the launch that holds sync off cannot exist, the tools that read and reset the server are pinned to production, the typing helper refuses the launch, and the project has to be built up to marker 15 first. The choices put to her were these: go as designed, with what a failure in the second window means for the publish settled beforehand; or the rehearsal at that cost. She chose the first, and if the second half fails the publish waits until the cause is understood.
- **Its 8 (i):** the deploy checklist says the test road "refuses too until the window". The road arms and the round refuses, and a first-run walk started with a 1.7 build before the deploy would write the account's vault before it stopped. So the release's first-run walk runs only after the deploy's verify. The checklist's sentence is corrected on this branch (the procedure's ladder, round 2, finding 8).
- **A-1259-7 — a Window B that ends on an instrument stop with the send not shown** is R-1259-11's case too: the runner reads where it stands, reports and waits; the orchestrator may order one re-entry at the step's documented point; if the send is still not shown, the publish waits and she decides with what was and was not shown put to her.
- **A-1259-8 (its 9) — a stop after the send is shown** (the three edits accepted by the real server at B4, but no second library has read them back): the publish waits for her word, with exactly that put to her. It does not hold Window A.

Three more things the release keeps to:

- **The phone's Debug and Release builds share one bundle identifier.** Another effort's measuring build must not displace the 1.7 installed on her phone; the order is agreed with that effort's lead before any install. The staged phone build is matched to the release by its build inputs, not by its folder's name: its own version line reads 1.0 (1).
- **The release, the wiki and the reader share one public site.** The release's site work runs in a checkout of its own, and each deploy's diff is read before it goes.
- **Before the phone install, she copies the phone's timing table** (Settings ▸ Diagnostics ▸ Timing…, Copy) for the capture-lag effort. An install in place keeps the present build's table as "the previous build's" (`MobileTiming`), one generation only.
