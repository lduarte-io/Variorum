# VX-1233 — the Dec 5 sitting: her handoffs, the Takes test-flake investigation, the docs pass plan

**STATUS: OPEN (2026-12-05, the Pro, /architect-phase).** A sitting, not a build: tickets and run organization only. No product change lands from this branch. Worktree `~/dev/variorum-vx-1233`, branch `vx-1233-dec-5-sitting`.

## FOR A LATER READER

*(Written at the closeout from the settled facts.)*

## KICKOFF — her words (2026-12-05, verbatim)

> "I'd like for us to work on getting through all of the handoffs that I had from a previous session. I'm not sure if handoff handling is a skill yet, but if not it should be, because we have to go through all of the open items. Right now my plan is for us to handle these handoffs (including getting the debug app dressed for me to look through included). we'll only file tickets / organize runs based on what's found, we're not going to change anything directly right now. once the handoffs are handled, my plan is to do a round of docs reconcillation because there are a lot of docs out of date, the MCP area never got its comments removed, etc. I will start that in a fresh session but plan the work for it with you. I will say that this is an /architect-phase effort and as one element of handling the handoffs, I do want you to use opus subagents to investigate the failing test right now. there's no stage-coordinator right now so you can claim it. i'm worried that 982 merged when it shouldn't have, from the description of tests failing and the coordinator handoff. so you can start investigating that even while we handle the rest of the handoff. I also don't know why the test app can't be brought to the front - maybe we should fix that. I will probably just do the rest of the ambient work on a different day honestly, but we'll still handle the handoff now."

The handoffs she pasted: VX-1151's (PR #60 held), the dec3 coordinator's, VX-1152's (Ambient), the docs-pass note from VX-1166's session (VX-1202), VX-984's.

**What this sitting is, read from her words:**
- Handle every open item in those handoffs with her; the outcome of each is a ruling recorded, a ticket filed or moved, or a run organized. "we're not going to change anything directly right now."
- Dress the dev-store Debug app for her look.
- Investigate the failing tests with Opus subagents, starting now; the question behind it is hers: "i'm worried that 982 merged when it shouldn't have".
- Find out why the test app can't be brought to the front ("maybe we should fix that") — an investigation here, a ticket for any fix.
- Handoff handling becomes a skill ("if not it should be") — a ticket, and the procedure this sitting follows written down for it.
- Plan the docs reconciliation round she starts in a fresh session.
- The Ambient work itself (VX-1213) is another day's; its handoff's items are still handled here.

## THE CAST

The orchestrator is Fable (this session). Investigators are Opus (`opus-implementer`, xhigh), **two at once at her word** ("use opus subagents"), one per flaky test, in separate build trees. They investigate and write findings; nothing they build enters the PR. No stage coordinator runs this bout: the orchestrator holds the stage claims itself (claim name `vx-1233`), at her word ("there's no stage-coordinator right now so you can claim it").

## THE LEDGER — every open item in the handoffs, each owned

States: **HERS** (a ruling or a look only she gives) · **TICKET** (already carried by the named ticket; nothing more owed here) · **MINE** (this sitting does it) · **RULED** / **DONE** with the pointer. A row closes only with her words or a ticket id beside it.

### A — VX-1151, lanes & colour polish (PR #60, HELD; `notes/handoffs/vx-1151-handoff.md` on its branch; the bundle drafted in `notes/plans/vx-1151/merge-ledgers.md` (b))

| # | Item | State |
|---|---|---|
| A1 | Her look on the dev store, the Debug app built from the PR's branch | MINE to dress (row 7 of LIVE STATUS), then HERS |
| A2 | The twelve colours' names and hues (P-1151-B3-2, the bundle's lead) | RULED (R-1233-14) — "the tag colors and names are fine" |
| A3 | The refreshed 1.7 release notes draft; the one line to weigh (the dark-mode tag-suggestion fix, hard to see until VX-1225); the List-scroll line that claims a fix never made | HERS — TICKET VX-1259 carries the draft and the correction; 1.7 is held (R-1233-6) |
| A4 | A custom colour's ink (P-1151-B3-3) | RULED as built (R-1233-16) |
| A5 | The colour popover's ways out (P-1151-R1-2, -R1-3, -R2-1, -R4-1) | RULED as built (R-1233-15) |
| A6 | `tag.color`'s privacy class — plain, or encrypted before the marker-16 deploy (would ride VX-1186's `Sync/` diff) | RULED (R-1233-22) — "Keep it readable" |
| A7 | The air under a new note (P-1151-R2-2) | RULED — "the air under the new note was fine." (as built; THE LOOK step 2) |
| A8 | The smaller calls (P-1151-B3-1, -4, -5, -7, -8, -9, -10 · B4-1, -3, -4 · B5-1, -3 · B5b-1, -2 · R1-1 · R1-4 · B6-1 · W-1) | HERS — accept as built, or name any |
| A9 | The wording family (the popover's words, the Delete Unused Tags lines, the confirm's undo sentence) | HERS |
| A10 | VX-1221 — the seven places a tag's name still shows uncoloured | RULED (R-1233-19) — left as they are for now; VX-1221 closed at her word |
| A11 | VX-1230 — a laned gathering's List takes no drop on a filled lane's rows | RULED (R-1233-8) — List takes it; TICKET VX-1230, Todo |
| A12 | The dangling-wing family VX-1021 · VX-1133: should deleting a wing delete its books? | RULED (R-1233-23) — "It reads as Home's, everywhere"; both to Todo |
| A13 | The merge, at her word; then `merge-ledgers.md` pasted on latest main with its FILLs (the QUESTIONS number, the PR and merge SHA, canon-size re-read) and the handoff's three FILL marks | DONE (R-1233-21) — merged `5570e4c0e`, ledgers `6d5389a18`, QUESTIONS #294 |
| A14 | After the merge: the tag fold VX-1186 (designed with her first); the marker-16 deploy and 1.7 wait for it | TICKET VX-1186 (High, Todo) |
| A15 | VX-1225 (Medium), VX-1232's residuals, VX-1229's measurement | TICKET |

Checked for A13 (2026-12-05): main has gained only `notes/` since the branch's tip (`git diff --stat origin/vx-1151-lanes-colour-polish...origin/main -- ':!notes'` empty), so the tested tree still stands. The tip `01b8be0fd` differs from the whole-Mac-tested tree `a97393a49` outside `notes/` by `TagsViewModel.swift` (5 lines), `TagsRefusalWordsTests.swift` (7) and comment lines in `Server/supabase/19_vx1085_lanes.sql` — the gate's one fix, re-run targeted (row B2).

### B — the dec3 coordinator's handoff (`notes/handoffs/coordinator-2026-12-03-handoff.md`)

| # | Item | State |
|---|---|---|
| B1 | **VX-982's gate read GREEN with one red** (the soak's seed 21, VX-746's signature), though VX-982's diff touches the soak's subject | RULED (R-1233-24) — the call stands as an outcome, "but not as precedent" |
| B2 | Targeted re-runs in place of a second whole-Mac run: VX-1168's (text only, `1f19c0ebe` — three files, string literals and a test's expectations) and VX-1151's (row A13's three files) | RULED — confirmed (R-1233-2) |
| B3 | The `Sync/`-custody slot's order: VX-1186 first, VX-1158 after | RULED — confirmed (R-1233-2) |
| B4 | VX-1151's batch window went before VX-1168's merge gate | Past; nothing to rule unless she wants a rule from it |
| B5 | VX-701 fired at two gates after VX-982 merged; "a long quiet stage window is owed" | MINE — THE INVESTIGATION (INV-701) |
| B6 | The gate-reading rule itself: what a gate does with a known flake's red when the run's diff touches the flake's subject | RULED (R-1233-24) — four lines; VX-1235 lands them in the three skills |
| B7 | The handoff's process lessons are not in the coordinator skill (checked: no line for "QUIET holds until a gate's last timing-sensitive leg", the nested-suite drop, or the second-parent merge check) | TICKET VX-1235 (Medium, Todo, Docs, under VX-1202) |
| B8 | "A hosted pin can pass while the live app is far off" — the test host cannot be activated | MINE — INV-FRONT (her ask) |
| B9 | The cleanup, her store, `/Applications` | DONE by dec3 (nothing owed) |

### C — VX-1152, Ambient, and the site's VX-1154 (both PRs drafts, merges held; the handoffs in `~/dev/ambient-wt/vx-1152/notes/` and `~/dev/stargazing.tech/wt-vx-1154/notes/handoffs/`)

Her word at this kickoff: "I will probably just do the rest of the ambient work on a different day honestly, but we'll still handle the handoff now."

| # | Item | State |
|---|---|---|
| C1 | Ambient's words still provisional: the chip line "To change the order, go back to All."; the panel footer "Double-click a picture to play its scene and close this panel."; the row caption cut at two lines with a click to unfold (built, seen) | HERS — now, or with VX-1213 |
| C2 | The site's words: her description for `/ambient`; the door "ambient — these scenes as a Mac app →"; the phone line "Ambient is a Mac app — open this page on your Mac"; the structural words | HERS — with VX-1213 |
| C3 | The publish in one sitting — the Ambient merge, the notarized release, the Cloudflare rule (hers alone), the upload, the site merge, the deploy, the installs | TICKET VX-1213 (High, Task, Todo); its kickoff is in the Ambient handoff |
| C4 | Not done: nothing sent to Apple; a Mac with no `~/.variorum` never seen live (optional) | TICKET VX-1213 carries the first; the second is hers to want or not |
| C5 | VX-1224, the valley's rebuild cost | TICKET (Low, Backlog, under VX-1143) |

### D — the docs pass (VX-1202) and her docs reconciliation round

Her words: "a lot of docs out of date, the MCP area never got its comments removed, etc. I will start that in a fresh session but plan the work for it with you."

| # | Item | State |
|---|---|---|
| D1 | VX-1202's nine members by the sub-issue listing (2026-12-05): VX-1192 · VX-1200 · VX-1191 · VX-1195 · VX-1201 · VX-1193 · VX-1030 · VX-485 · VX-949 — all Todo, Low, Docs | TICKET |
| D2 | The MCP code's comment pass (VX-1184, Backlog, under VX-1046) — "the MCP area never got its comments removed" | The plan decides whether it joins the round |
| D3 | Other doc and comment debt the round could take: VX-1215 and VX-1231 (comments); QUESTIONS #289 and #290; and the canon-vs-code findings of the Making of Variorum course's accuracy read (about forty, sorted in that private repo's `STATUS.md`: a doc run · her call · Castle wording · public copy · history — the umbrella for the first two waits on her yes; the course repo is on the Air, not this Mac) | MINE to gather for the plan |
| D4 | What this sitting finds stale (row B7; anything the investigation shows a record says wrongly) | MINE to ticket, Docs, under VX-1202 |
| D5 | The round's plan and its kickoff message for her fresh session | MINE, with her |

### E — VX-984, test hygiene & flakes (`notes/handoffs/vx-984-handoff.md`)

| # | Item | State |
|---|---|---|
| E1 | A glance at the two canon lines her rulings placed (CLAUDE.md's Commands line; AppSpec §4's memory-statistics sentence) | HERS (a glance) |
| E2 | A-984-24 — VX-701 stays open | Overtaken: it is under investigation here (row B5) |
| E3 | A-984-21 — VX-1210 not taken into the run; it sits in VX-1216 | RULED — confirmed (R-1233-3) |
| E4 | A-984-14 — four extra DEBUG-oracle fixes kept, each pinned red on old | RULED — confirmed (R-1233-3) |
| E5 | A-984-22 — two no-op calls removed from the rule editor's test probe | RULED — confirmed (R-1233-3) |
| E6 | The source-walk pin also refuses the two heap-limit pragmas | RULED — confirmed (R-1233-3) |
| E7 | The memory-statistics change ships in the next release | Known; nothing owed |
| E8 | VX-1216 and its members | TICKET |

### F — VX-1168, MCP books, shelves and wings (`notes/handoffs/vx-1168-handoff.md`; QUESTIONS #293) — open, not among the handoffs she pasted; taken into this sitting at her word (R-1233-4)

| # | Item | State |
|---|---|---|
| F1 | The bundle's lead calls: P-1168-8 (the daily Journal never put back on the wire), P-1168-1 (a hide-owned flip moves another client's reach), P-1168-7 (the second Activity row and the reading of "make sure it's clear what's happening to the user"), P-1168-4, -6, -2, -3, -5 | HERS — if this sitting takes the handoff |
| F2 | The put back's undo on day 29 | HERS |
| F3 | The implementers' calls by batch; the wording family | HERS |
| F4 | VX-1206 (Put back revives what she sent with Delete Now) and VX-1207 (two undo postures over a book made the daily Journal since) | HERS (both Needs Lillian) |
| F5 | A seat for VX-1211 and VX-1223 (a books-residuals umbrella is offered) | HERS |
| F6 | The field guide's re-seed on her real store | TICKET VX-1073 (hers, after the next release) |
| F7 | Whether the site's MCP page ticket VX-1201 covers these seventeen tools too | HERS (one word) |

### G — her new asks at this kickoff

| # | Item | State |
|---|---|---|
| G1 | Handoff handling as a skill | TICKET VX-1234 (Medium, Todo); this sitting's procedure is written for it at the close |
| G2 | Why the test app can't be brought to the front | MINE — INV-FRONT, then a ticket for any fix |
| G3 | The docs reconciliation plan | MINE, with her (section D) |

### Found by this sitting (each to be ticketed or ruled before the close)

- **VX-746 sits in Linear state Duplicate** (since 2026-11-09) **of VX-337, which is Done** (closed under VX-601), and is still the ticket a recurrence was written on at VX-982's gate. The soak's failure has recurred three times since VX-337 closed (2026-11-02, 11-28, 12-03) and has no open ticket.
- **The Debug app's dressing is intact on PR #60's build** (seen 2026-12-05 20:15, the Bookcase and "this week": five lanes, `monday` in its custom colour, "friday retro" in monday). The Bookcase rows' rule words (`#garden #walk`, `#week`) show uncoloured there — one of VX-1221's seven places, as its ticket says.

## SITTING RECORD

### Batch 1 (2026-12-05, by the question tool; her picks as given)

- **R-1233-1 — the stage's order: "My look first".** The Debug app stays up for her look; the investigation's hosted legs start when she says she is done looking, and may run on into the night.
- **R-1233-2 — dec3's overnight calls: all three ticked** — "VX-1168's targeted re-run", "VX-1151's targeted re-run", "Sync slot: VX-1186, then VX-1158". Rows B2 and B3 are RULED. (B1, the read of VX-982's gate, waits for the investigation.)
- **R-1233-3 — VX-984's provisional calls: "Confirm all four".** A-984-21, A-984-14, A-984-22 and the heap-limit pragmas in the source-walk pin stand as built. Rows E3–E6 are RULED; E2 (A-984-24) is overtaken by the investigation.
- **R-1233-4 — VX-1168's handoff: "Yes, after the five".** Section F joins this sitting as its last group.

### Batch 2 (2026-12-05, in chat, during her look; her words verbatim)

- **R-1233-5 — bring the test app forward from outside: yes.** "we should definitely try bringing it forward from outside." INV-FRONT's outside legs run in tonight's window. Read by me as covering its second outside road (`open` on the host's bundle, if System Events fails) and its cost slice (leg F) if either works — she is away from the Pro's keyboard while the window runs. Said to her as my reading.
- **R-1233-6 — 1.7 is held until it is solid.** "we will be holding 1.7 until everything is great and smooth with it, polished, ready, it'll probably be released after the comment / doc pass, after these tests are fixed, I'm not worried about releasing it quickly i'm more concerned with it being solid."
- **R-1233-7 — the test app must show what the real app shows.** "we should address the test app not bringing up issues that the real app is showing." And her stock-taking ask: "are there other testing harness issues that we should fix? part of how we're doing the foc fix / sweep next is that I'm about to re-enter more active development on Variorum (getting more changes out, polishing more, etc.) and I'm taking this as a bit of a midway point where we can take stock of the major issues, etc. that's why I'm going to have a different session that I will be doing some roadmap planning in, after the handoffs are handled and we've prepared for the doc pass and that's underway." → THE TEST HARNESS section below.
- **R-1233-8 — VX-1230: List takes the drop among a lane's notes.** "i'd say that the list should accept the drop among a lane's notes, but it's fine for it to be sorted in whatever way that the gathering says." VX-1230 moved to Todo with her words.
- **Her question, answered in chat:** "not sure what 'as collected' means though - like based on how recently it was added to that group?" It is the order the notes were written, oldest first (TRACED: a gathering has no hand order, and its stored `manual` falls back to `created_at` ascending in `Queries/ReadingAssembly.swift`; the label's home is `BookOrderAndConversion.asCollectedName`). The name reads to her as the order notes joined the group — a wording finding, offered to her as a ticket, not filed.
- **Flagged to her by another session, checked here:** "1.7 draft notes: one of those nine says the List-view scroll line reads "Fixed" where the course read the run record as "needed no fix". I did not re-check it; worth a look before PR #60 merges." Checked: true. VX-1085's record closed VX-1111 (the List) record-only — no door reaches the case, nothing was changed — and fixed only the outline's flash (VX-1126). The line is already on main (VX-1085's merge); PR #60 does not touch the notes file. → VX-1259 (Medium, Todo), which also carries the refreshed draft.
- **Her order of work:** "I'll wait for this message and all the threads in it to be resolved before handling #4 outdoors, so we don't have too many threads active at once."

### Batch 3 (2026-12-05, in chat; her words verbatim)

- **R-1233-9 — the harness effort is made now.** "yeah ok we should definitely improve the testing process. it would be great if we could also speed up the tests - I know there was an attempt to make them more parallel or something ? and then it didn't work for some reason? what's the deal with that? I did one umbrella at one point trying to fix the worst of the flaky tests, and we did some test improvements last waves, but let's get all of this ticketed and set up to fix / run, because it's a big part of why making any change at all has become so slow and if I want to speed up the number of features I'm adding, the polish, etc. fixing these test runs is very important. I'm happy to make this harness effort now. can it run alongside the docs fixes? or no?"
  - **Minted at that word.** VX-1216 (VX-984's residual umbrella) is promoted to the harness effort (High, retitled), holding two runnable umbrellas: **VX-1260 "what the gate sees"** (VX-701 raised to High, VX-1262 the soak's open ticket, VX-1263 the active test app, VX-1264 the waits sweep, VX-1265 the known-issue sweep, VX-1227) and **VX-1261 "faster test runs"** (VX-1266 the slow tenth, VX-1267 more than one process). The older residuals stay directly under VX-1216. The process rules are doc tickets under VX-1202: VX-1235 and VX-1268. Promoting VX-1216 rather than minting a third umbrella is my call (her rule: look for an existing residual umbrella first); said to her.
  - **Her question on parallel runs, answered from the records:** the Mac app's hosted tests have run one at a time since the app target was made on 2026-07-06 (the scheme's testable is not parallelizable — a default, never a recorded decision). The "attempt" was VX-984's width cap: a limit on how many tests run at once, which matters for the headless core package (it does run in parallel, and uncapped it queued itself into three-minute stalls). The cap was also added to the Mac scheme and then backed out at her R-984-6 when round 1 showed the Mac's hosted run was already one at a time. Nobody has tried running the Mac app's tests in more than one process.
  - **Where the hosted hour goes (MEASURED, one run: VX-1151's whole-Mac gate log):** 6,905 tests, 3,281 s, serial. 143 tests of 5 s or more take 1,415 s (43%); 581 tests of 1–5 s take 1,270 s (39%); 1,848 tests of 0.05–1 s take 540 s; 4,333 tests under 0.05 s take 56 s. The two slowest (the Library controls row's line counts across widths) take 224 s. So the hour lives in about seven hundred mounted tests and how they wait; moving the fast tests elsewhere would save under a minute.
  - **Alongside the docs round: yes, with a fence** (said to her): the docs round owns canon, specs, runbooks, skills and CLAUDE.md text, and comments in non-test code; the harness effort owns the test targets (their comments too — VX-1215), `Tools/` and the schemes. Both would otherwise edit the phase skills (VX-1235, VX-1268) and test-file comments. The docs round needs no stage; a comment pass over source files owes a build and its suites at its close, which queues behind the harness runs on the one stage; closeouts serialize as always.
- **R-1233-10 — "as collected" is renamed.** "I also think that "as collected" is confusing - let's ticket changing that to "created date" or whatever it actually is, because as collected doesn't mean anything." → VX-1269 (Low, Wording, Todo, under VX-1232).

- **R-1233-11 — another polish round on lanes and tags, after the harness work.** "you can make another round of polish on this feature umbrella too (which we'll run after the tests harness changes and all that, later)." VX-1232 is retitled "lanes & tags polish, round 2", raised to Medium, marked blocked by VX-1260, and takes what her look finds: VX-1258, VX-1270, VX-1230, VX-1269 so far.

- **R-1233-12 — an empty lane's room carries no menu (P-1151-R1-1's alternative).** "it's fine to only change the settings by clicking on the title of the lane I suppose." → VX-1271 (Low, Todo, under VX-1232). The room keeps its drop.

- **R-1233-13 — a chapter heading's drop line shows where the note inserts.** "bit weird, it shoudl show the line where it inserts" → VX-1228 (Todo, Medium), the lanes' rule (R-1151-12) carried to chapters.

- **R-1233-14 — the twelve tag colours, names and hues, stand as built (P-1151-B3-2).** "the tag colors and names are fine"

- **R-1233-15 — the colour popover's ways out stand as built** (P-1151-R1-2, -R1-3, -R2-1, -R4-1; and the Colors panel staying open after ⎋, P-1151-B3-5). "I think 7 is fine - if i press escape, the color is thrown away but the colors panel stays open. i don't think that's necessarily bad because the color i had been hovering on when i hit esc is still there so it might be useful. that seems fine."
- **R-1233-16 — a custom colour's ink and the no-colour dashed ring stand as built (P-1151-B3-3, -B3-4).** "the tag colors all seem fine." and, clarifying: "oh I said things in 7 seem mostly fine but I mean, 7, 8, 9, 10 are all fine aside from the issue i brought up of where the line about the walk lane is."

- **Her question on the lane a deleted tag leaves behind (step 10; open — a product call, hers).** "ok i think that wording is probably fine, but why is the lane kept if the tag is gone ? how does that even work? can you still drag things in there? what happens if you do? seems questionable."
  - The wording: "probably fine" (the lane line's words, P-1151-B4-2).
  - The mechanics, TRACED on the PR's branch: a lane is a rule stored on the gathering, and deleting a tag never rewrites a rule (the dead-terms law her 2026-12-01 ruling kept, adding the confirm's sentence — "i agree we can add a wording improvement to this so it isn't a surprise."). The lane stays with a rule that matches nothing. Unnamed, a one-tag lane's heading reads "(deleted tag)" (`GatheringLanes.displayName`); a lane she named keeps her name. No note can file there again, and a move into it is refused: "‹lane› needs #walk, which no longer exists." (`GatheringLaneMove.MoveBlocker.unmeetable … deadTag`). The ways back: Undo Delete Tag (the tag returns with its id and the lane works again), Edit Rule… on the lane, or Remove Lane. The gathering's own rule keeps a dead term the same way.
  - Offered to her: (a) as built; (b) deleting a tag also removes the lanes that are only that tag, the confirm saying so and one undo bringing both back; (c) a tag a lane or a rule still names does not count as unused, so Delete Unused Tags never offers it, and a deliberate single delete keeps today's warning. My recommendation (c).
  - **RULED (R-1233-17): (c).** "let's do this: - (c) A tag that a lane or a rule still names doesn't count as "unused". Delete Unused Tags never offers it. Deleting that one tag on purpose still works, with today's warning." → VX-1277 (Medium, Todo, under VX-1232). It supersedes her 2026-12-01 ruling on flag O-F9 (the law stands, the confirm grows a sentence). **My option's last clause was wrong as written:** the one-tag delete's confirm carries no lane or rule warning today (`Shared/TagDeletionCopy.swift` — only "takes it off every note … You can undo this with Undo Delete Tag."); the lane sentence exists only on the Delete Unused Tags sheet. The ticket therefore moves that sentence to the one-tag confirm; said to her, hers to overrule.

- **R-1233-18 — never a bad drag in the app.** "we should never have a bad drag mechanic in this app!! we have a good drag mechanic in so many places, and then randomly somewhere like here the drag mechanic will just be bad. it's not good. needs to be fixed" → VX-1274, VX-1276; VX-1228 and VX-1230 are the same class. Saved to memory as her standing rule.

- **Her concern on tag delete as a whole (step 10, after R-1233-17) — a design memo is owed (VX-1278).** "if a tag that a lane depends on is deliberately deleted i feel like that lane should probably be deleted or have the tag rule that was a part of it deleted. and if there was a gathering based on that tag - is that deleted too? i'm having concerns that tag delete hasn't been thought through well enough. are there other things we need to consider with it"
  - Her leaning, as she said it ("i feel like … probably"), is recorded and NOT built to: a deliberate delete removes the lane, or removes that tag's term from the lane's rule.
  - Answered from the code (TRACED on the PR's branch): `deleteTag` tombstones the tag, its sub-tags and their applications to notes and blocks, and touches no rule, lane, gathering or book. A gathering based only on that tag is not deleted; it stays, empty for good, its rule reading "(deleted tag)". The delete is one undo entry on the session's in-memory stack, with no restore road after the session. Read but not yet confirmed: a tag re-made under the deleted tag's name is a new tag that old rules do not see. Not traced: NOT over a dead tag, a living book's rule, outflow tags, the group-by tag, the sync cases, the phone, an AI client's reach.
  - This is the third time the dead-reference behaviour has been pushed on (flag O-F9 on 2026-12-01, the fold's VX-1172, now): by the friction doctrine the feature gets a design memo before more is built. **VX-1278** (High, Exploration, Todo), written for her understanding first and ruled at a sitting, best the same one as the tag fold's design (VX-1186) — the fold is the same question arriving by sync. **VX-1277 is narrowed** to what she ruled (the unused sweep never offers a depended-on tag); the deliberate delete's behaviour, and where the lane sentence goes, wait for the memo.

- **R-1233-19 — VX-1221's seven places stay uncoloured for now.** "let's just move forward and im fine with all of these locations for now. i'll ask for it to be changed later if i realize i want it changed somewhere later I'll change it then." On VX-1278: "ok. I'm glad you made a ticket for dealing with this properly."

### Batch 4 (2026-12-05 22:32, by the question tool, the look complete; her picks as given)

- **R-1233-20 — the hosted runs start: "Yes, close it and start".** The Debug app quit at 22:33 (zero instances by path); the window began with INV-701's leg A at 22:34.
- **R-1233-21 — PR #60: "Merge now".** Merged 22:36 as `5570e4c0e` (a merge commit; a trial merge against main showed no file touched by both sides). Its drafted ledgers pasted on main the same hour (`6d5389a18`): the AppSpecRecord entry, QUESTIONS #294 with her rulings from the look as its addendum, the run-finals line, the master plan (the in-flight row retired, VX-984's closeout rolled to the archive), the handoff's "Handled with you" section with the gate's correction, the record's banner CLOSED. `Tools/canon-size` on the merged tree: 126,266 / 150,000, no crossing. VX-1151 and its thirteen members Done on the board. Its worktree, branch and build folders are removed after the tag-field check below has used its Debug build.
- **R-1233-22 — a tag's colour on the server: "Keep it readable".** `tag.color` stays PLAIN (P-1085-B2-1 re-posed); no sync change.
- **R-1233-23 — a book whose wing was deleted: "It reads as Home's, everywhere".** VX-1021 and VX-1133 leave Needs Lillian for Todo with her pick.
- **Her words on VX-1225 after the look:** "ok when i said it doesnt look right i mean that looks like a bug - ican't see the tag fill in options." and, with a screenshot from her Air's released 1.6 showing the list drawn over the page: "this is what it looks like right now, where it looks good (screenshot taken from my air)". **A regression since 1.6**; VX-1225 raised to High. The four Debug builds made for the test runs (before VX-982, with it, with VX-1168, main) and PR #60's are opened on the tag field live, between legs, to name the merge.
- **Kept, against the closeout's delete-everything rule, until VX-701 closes:** VX-1151's whole-Mac gate log (the one red-and-green pair of this failure still on the Pro), copied into this worktree's ignored build folder. VX-1268 carries the rule's change for her wording.

### Batch 5 (2026-12-05, in chat; her words verbatim)

- **R-1233-24 — the gate rule, and dec3's call on VX-982's gate.** "ok yeah I agree with these rules. agree with the corodinator's call but not as precedent. you might want to add it to architect-phase and run-phase too." The four lines as put to her: (1) a failure is a known flake only if the test is on a short written list with an open ticket and passes alone right after — anything else is a red gate; (2) it is never called green — the gate line quotes the run's own result and says "passed with one named flake: X", and the sighting goes on the flake's ticket that day; (3) no pass when the run's own changes touch the code that test covers — a short written trace of why it is unrelated, or one more whole run; (4) twice in a row and it stops being a flake — the next merge waits until it is traced or fixed, unless she says go. Lands in the stage-coordinator skill and in architect-phase and run-phase (VX-1235). Row B1 is RULED (the call stands as an outcome, not as precedent); B6 is RULED.
- **R-1233-25 — VX-1206: Delete Now means gone.** "I do think that if you deleted something gone for good it should go away." (Her question — "is this a race to do it? … is that a brief flash ?" — answered: not a flash; Delete Now hides the thing at once and the erase waits until every device has seen the deletion, so a Put back of its parent inside that wait revives it.) VX-1206 to Todo.
- **R-1233-26 — the undo of a put back starts a fresh 30 days.** "I do think that an undo of a putback should start a fresh 30 days, but i thought you said this isn't possible ?" (It is possible; the run built the other option. Ticketed.)
- **Open with her:** VX-1207 — her question "why is undoing an AI put back refused ?" answered (only when the book has since become her daily Journal); her pick between "refuse on every road" and "delete on every road" is owed.

- **R-1233-27 — a "1.7" label for everything that must be done before 1.7 goes out.** "also are we handling all of these tickets in the pre 1.7 ? i would make a 1.7 tag on linear for everything that has to be done before 1.7 goes out because it's getting unmanagable to know everything that's going to be included." The label `1.7` was created and put on thirty tickets, my reading of her rulings today, put to her to add to or cut: the tag fold VX-1186 and its five members (VX-1156, VX-1171, VX-1172, VX-1178, VX-1187); the polish round VX-1232 and the fixes her look ruled or found (VX-1225, VX-1258, VX-1270, VX-1274, VX-1275, VX-1228, VX-1230, VX-1271, VX-1269, VX-1273, VX-1272, VX-1276, VX-1277); the tag memo VX-1278; "what the gate sees" VX-1260 and its members (VX-701, VX-1262, VX-1263, VX-1264, VX-1265, VX-1227); the docs pass umbrella VX-1202; the notes VX-1259. Left off, said to her: VX-1232's five older leftovers (VX-1183, VX-1185, VX-1196, VX-1229, VX-1231), the faster-runs umbrella VX-1261, Ambient, the handoff skill, the two AI-parity umbrellas still to run. R-1233-26's ticket is VX-1282 (under VX-1046).

### Batch 6 (2026-12-05, in chat; her words verbatim)

- **R-1233-28 — VX-1207: refuse on every road.** "ok we can refuse on every road, that's fine." VX-1207 to Todo. On R-1233-26: "i meant I thought you said this isn't possible on undoing the put back. the ticket is the right call." (VX-1282 stands.)
- **R-1233-29 — both harness umbrellas run now, ahead of 1.7.** "also - we are doing the faster-test-runs-umbrella now, right? i want the test harness improvements to happen now. i suppose they don't have to be done for 1.7, but since they're being done before we finish getting 1.7 out, they'll be included." VX-1260 first, then VX-1261; VX-1261 keeps no `1.7` label (it is not a must for the release), said to her.
- **Asked by her, answered with a recommendation, her yes owed:** "should we include The Takes & Compare umbrella (VX-1170) before 1.7 ? I also wanted to get vx-1086 done and maybe included in that, it doesn't seem like it'll be as major of work." Read from the board: VX-1170 holds twelve fixes (two Medium), several on the Takes article's landing, first paint and re-aim — the machinery the Esc race lives in — and VX-788 sits on `PaneSurface` (the editor seam; Fable reviews). VX-1086 holds three designed, ruled features (the All Wings Library VX-1041, Starred by wing colour VX-1087, the Settings ▸ Wings pane VX-1088 — "The choices sync as settings; no schema change") and four small fixes (VX-1021, VX-1133, VX-1188, VX-1222). Recommended to her: yes to both, each after "what the gate sees".

### Batch 7 (2026-12-05, in chat; her words verbatim)

- **R-1233-30 — the cast rule relaxed: Opus implements and reviews everywhere; Fable orchestrates.** "also - there's going to be a more major change. i'm going to keep using fable as an orchestrator but from now on, I think Opus 5.5 implementation and reviews are fine, even on sync / editor work. i will ocassionally run fable reviews over more of sync, use fable to design it, etc. but I want to get more done in the app and I'm relaxing the fable review requirement. update all the skills appropriately about this." **Landed the same hour as VX-1283 (PR #63, merge `f02f74a14`):** CLAUDE.md's cast and review lines (the rule's home — the skills defer to it, so the skills alone would not have changed the rule), the architect-phase and run-phase skills, the three agent definitions (the Opus reviewer now reads SyncSpec, CastleRules or TEXTKIT2_NOTES in full when a diff touches those seams), and a note on PhaseSizingGuidance §5. Unchanged: the orchestrator never implements; one `Sync/`-or-custody effort at a time; the ladder. No test or tool reads those files (checked). `Tools/canon-size`: 126,334 / 150,000. Not touched, and named for their owners: VM-271's in-flight row still says Fable reviews every diff of the phone's editor (a shared ledger, changed at a merge moment); VX-1186's planned dual Opus-and-Fable first round (R-1151-11) is now hers to ask for or not.
- **R-1233-31 — VX-1170 and VX-1086 before 1.7.** "also - 1170 and 1086, mark them both as pre 1.7". Both umbrellas and their nineteen sub-issues carry the `1.7` label.
- **Her ask on the 1.7 notes' inaccurate line:** "make sure the 1.7 line that is inaccurate that i brought up from my other session is either fixed or ticketed to be fixed" — ticketed: VX-1259 (Medium, Todo, `1.7`), with the corrected line for her approval.

- **R-1233-32 — every reviewer reads the seam's spec in full; the tag fold loses its dual round; the phone editor keeps Fable.** "I like the addition of reading the area's spec in full. even if fable is reviwing that should be true. remove the side by side opus and fable round on the tag fold run but keep it on the phone editor." Landed: CLAUDE.md's cast line now says it for whichever model reviews, and the Fable reviewer's definition carries it (VX-1283's follow-up, PR #64, merge `2e6d3c6a4`; canon-size 126,529 / 150,000). VX-1186 carries her word that R-1151-11's dual first round is not owed. VM-271's in-flight row stands as written — Fable cold-reviews every diff of the phone's editor — read by me as what "keep it" names; said to her.

### Batch 8 (2026-12-06 just past midnight, in chat; her words verbatim)

- **R-1233-33 — the MCP comment pass runs now.** "also i want the MCP comment pass done now, before the next two MCP umbrellas … can you pull that forward? and should we bring this forward at all?" Answered yes: no MCP branch is open (VX-1166 and VX-1168 merged, VX-1167 and VX-1169 not started), and each later run sweeps its own touched files at its closeout. VX-1184 moved to the docs and comment pass VX-1202 (Todo, Docs, `1.7`); headless only.
- **R-1233-34 — VX-687 and the other look items wait for her final look before 1.7.** "also - can i test 687 now? or would we have to open the debug app for me ? just make a note for me to look at it in my final pre 1.7 look (since it seems several more waves await before 1.7)" → VX-1286 (Task, Needs Lillian, `1.7`): the one checklist for that look — VX-687, VX-1219, the polish round's fixes, the Wings features, the 1.7 notes; each run that closes before 1.7 adds its look items there. Her questions on two lines of VX-982's handoff (what VX-1219 and VX-687 are) answered in chat.

## THE LOOK — her walk through PR #60's Debug build, step by step (her words verbatim; the tracker she asked for)

Her word (2026-12-05): "I need you to keep track of every other step we have to go through, because I will give you feedback on them one by one or a couple at a time."

| # | Where · what to do | What it decides | State |
|---|---|---|---|
| 1 | "this week" — drag a note onto another lane's heading | The drop line under the lane's name (P-1151-B5b-1) | **DONE — "dragging a note looks good."** Accepted as built. |
| 2 | "this week" — a lane's "+" on screen, then one below the bottom edge; the gap under the new note | The least move (R-1151-13); the air under a new note (P-1151-R2-2) | **DONE, with a finding.** On screen: "when i hit new note, the whole page briefly flashed like all the content disappeared (but only the content BELOW the note, not the content above, and the screen didn't move)." → VX-1258. Below the edge: "the page did move just enough to show the new note." The air: "the air under the new note was fine." — P-1151-R2-2 stays as built (one move, never a second). |
| 3 | "this week" ▸ List — let go of a dragged note over the notes of a lane that already has some | VX-1230: should List take that drop | **DONE — RULED (R-1233-8):** "i'd say that the list should accept the drop among a lane's notes, but it's fine for it to be sorted in whatever way that the gathering says." VX-1230 → Todo. |
| 4 | "outdoors" — drag a note into the empty lane, just under its heading; right-click the empty room under it | The empty lane's drop (VX-1146); the room's own menu (P-1151-R1-1) | **THE DRAG: DONE, with a finding** — it lands (her screenshot: the note now under walk, garden empty), and "there's also a stutter when i drag the note back and forth, it takes a second for it to slot into its new home. we should try to improve that." → VX-1270. **THE RIGHT-CLICK: DONE — RULED (R-1233-12), P-1151-R1-1 goes to its alternative:** "actually when I click kind of close to "walk" I can change the lane settings. but the hitbox for it is kind of unintuitive (and i'm not saying make a visible hitbox!) i'm just saying that it's not in the empty room under it. it's fine to only change the settings by clicking on the title of the lane I suppose." The room carries no menu; a lane's menu opens from its title → VX-1271. Before that — her words: "where do i right click? right clicking under the note isn't doing anything." My step said "the empty room under it" without saying which gap; the room is the blank gap directly under the EMPTY lane's heading (now garden's, between "garden" and "walk"), and its menu is that lane's own (Rename Lane…, Edit Rule…, Move Up / Move Down, Remove Lane). The blank page under the last note carries no menu, by design. |
| 5 | "Shared name" ▸ "walk chapter" — the chapter's "+"; drag a note toward the chapter's heading | The least move on a chapter; VX-1228 (the drop line reads as the end of the chapter above) | **DONE, with three findings.** The "+": "the note landed but the page moved a little bit because the line that says "this book has no notes yet" went away. I don't think that's necessarily a huge issue ethough." → VX-1272 (Low). The drag: "also it looks like i can't even drag the note in" then "oh actually i can. that line above is showing it's going into that chapter. bit weird, it shoudl show the line where it inserts" — **RULED (R-1233-13): the drop line shows where the note inserts** → VX-1228 (Todo, Medium, Confirmed). The page: "also this gap between walk chapter and the top is excessively tall" → VX-1273 (Low). The "unfiled" question, closed: her screenshots showed the new note under "unfiled" before the drag. She re-checked — "ok i checked both of those locations and it worked on both. that said, the + at the very bottom (new note in this book) is also filing them under walk chapter (new note on this book from the bottom). this should also be testable, no?" Both of the chapter's own "+" doors file into the chapter. The rule (TRACED, `Domain/BookMintPlacement.swift`, ten headless tests in `BookMintPlacementTests`): a chapter's "+" is that chapter's end, always; the foot doors and ⌥⌘N land beside the note she is on, in its chapter, and with no note selected at the book's end in no chapter — which is "unfiled", and matches her first screenshot if a foot door was pressed in the empty book. Which button that first press was is not known; no bug is shown. Offered to her: whether a foot "+" with nothing selected should ever make an unfiled note in a book that has chapters (not answered). Her read, confirmed: "ah I see. maybe it's because my cursor is in the bottom note? this is the button that goes into a chapter." |
| 6 | Settings ▸ Tags — press a swatch: the twelve | The names and hues (P-1151-B3-2) | **DONE — RULED (R-1233-14):** "the tag colors and names are fine". The twelve stand as built: brick · clay · sand · ochre · moss · sea / lagoon · slate · cobalt · iris · plum · rose. |
| 7 | The colour popover's ways out (a default; a hex and ⏎; the well and the Colors panel; ⎋; a click away) | P-1151-R1-2, -R1-3, -R2-1, -R4-1 | **DONE — RULED (R-1233-15), as built:** "I think 7 is fine - if i press escape, the color is thrown away but the colors panel stays open. i don't think that's necessarily bad because the color i had been hovering on when i hit esc is still there so it might be useful. that seems fine." … "things in 7 seme mostly fine." The Colors panel staying open after ⎋ (P-1151-B3-5) is accepted with it. |
| 8 | `monday`, `garden`, `walk` — custom colours, light and dark | A custom colour's ink (P-1151-B3-3) | **DONE — as built (R-1233-16).** "the tag colors all seem fine.", confirmed by her next message: "7, 8, 9, 10 are all fine aside from the issue i brought up of where the line about the walk lane is." |
| 9 | A tag with no colour — its automatic colour in a dashed ring | P-1151-B3-4 | **DONE — as built (P-1151-B3-4).** "7, 8, 9, 10 are all fine aside from the issue i brought up of where the line about the walk lane is." |
| 10 | "Delete N unused tags…" — the line about the walk lane; cancel | Those words (P-1151-B4-2) | **DONE — the sheet is fine; the lane line itself was not seen, and its words ride the wording family (A9).** "7, 8, 9, 10 are all fine aside from the issue i brought up of where the line about the walk lane is." Why it was not there — the dressing was spent. Her words: "i don't see where the line about the walk lane is ??" Her screenshot lists only `husk-tag` and `sherlock holmes`. Step 4's drag left the note in the walk lane, so `walk` is worn by a note and is no longer unused; the line shows only for an unused tag a lane names. To see it: move that note back to garden in "outdoors", then reopen the sheet — or rule on the words as written ("Also named by the lane “walk” in “outdoors” — the lane will stay, empty."). |
| 11 | New Gathering — two tags, the "a lane for each tag" chip | The quick path (R-1151-14; P-1151-B5b-2) | **DONE — good, with three findings.** "this is good except for the fact that if you choose a lot of tags, the sentence goes off the side, and if it's in the order you picked, it might as well let you re-arrange it." → VX-1275. "and I tried going to the place where you can re-arraneg it right now and it doesn't look very good - the drag is awkward, doesn't have the line showing where it'll drop. we should never have a bad drag mechanic in this app!! we have a good drag mechanic in so many places, and then randomly somewhere like here the drag mechanic will just be bad. it's not good. needs to be fixed" → VX-1274 (the lanes drag in Gathering Settings) and VX-1276 (the sweep of every drag). |
| 12 | VX-1221's seven places a tag's name is uncoloured | Which get colour | **DONE — RULED (R-1233-19): none for now.** "vx-1221: let's just move forward and im fine with all of these locations for now. i'll ask for it to be changed later if i realize i want it changed somewhere later I'll change it then." VX-1221 closed (Canceled) with her words; a place she later wants coloured gets its own ticket at her ask. |
| 13 | VX-1225 — a tag field's list of matching tags draws under the page | Seen, or not | **DONE — seen:** "this doesn't look right" (her screenshot: "h" typed, only the list's top edge showing under the divider). On VX-1225 (Medium, Todo, in the polish round). **THE LOOK IS COMPLETE (22:30).** |

After the look, not tied to a step: `tag.color`'s privacy class (A6) · the smaller calls (A8) · the wording family (A9) · the 1.7 notes (A3) · the dangling-wing question (A12) · the merge (A13).

### Findings from the look

- **F-L1 — a lane's "+" still flashes the notes below the new note (step 2; VX-1258, Medium, Todo, under VX-1232).** VX-1148 was her own report of this flash. VX-1151's record names two mechanisms and shipped the fix for one; the second fix (a flatter Outline column) was built and then reverted as P-1151-R1-4 because its hosted pin stayed green without it — and the same record predicted that with the first fix in, the second mechanism would show as rows going blank ON the page. Her report matches that prediction (a READING until a live trace or a frame-by-frame recording confirms it). The hosted pin passes on this build while the live app flashes. **Hers to choose:** whether this gates PR #60's merge or 1.7, and whether P-1151-R1-4's revert is overturned.

- **F-L2 — a dragged note takes about a second to slot into its new lane (step 4; VX-1270, Medium, Todo, under VX-1232).** Not traced.

- **F-L3 — the first note in an empty book moves the page a little as the "no notes yet" line leaves (step 5; VX-1272, Low).** Her word: not necessarily a huge issue.
- **F-L4 — a chapter heading's drop line lights above the heading and read to her as a refusal (step 5; VX-1228, ruled).**
- **F-L5 — the gap between the page's controls row and its first chapter heading is "excessively tall" (step 5; VX-1273, Low).** The same band stands above a gathering's first lane.

- **F-L6 — New Gathering: with many tags the lane names run off the side, and the lanes cannot be ordered there (step 11; VX-1275).**
- **F-L7 — Gathering Settings: the lanes drag is awkward and shows no drop line (step 11; VX-1274); the class is swept by VX-1276.**

## THE TEST HARNESS — taking stock, for her roadmap session (R-1233-7)

What this sitting and the records it read show about the harness itself. Evidence: MEASURED or checked here unless marked.

1. **The test app is never active and never holds a key window** (INV-FRONT). Tests of focus, key windows and activation run in a state the real app is never in. From VX-1151's run alone: a scroll pin green at 7 pt while the real app moved 175; a flash pin green while her eyes see the flash (VX-1258); a first flash pin green with and without its fix. The outside road to an active test app has never been tried; it runs tonight (R-1233-5).
2. **A gate has no rule for a named flake.** The Esc pin was red in three whole-Mac gates in a row and each was read green because it "passes alone"; VX-982's gate was read green over the soak's red. Nothing says when a flake stops being one, or what a gate does when the run's own diff touches the flake's subject. (Hers to rule; VX-1235 lands the rule.)
3. **Waits that count turns instead of waiting for the thing.** The soak's settle counts turns against a 500 ms autosave debounce (INV-746, TRACED); the Esc pin's precondition is a 20-turn budget; VX-1227's hold is one second. How many harness waits share the shape is not counted.
4. **A known-issue wrapper a failed staging can satisfy.** The Esc pin's boundary accepts any pane as "the keyboard reached a pane", so its failed precondition hides the boundary (VX-984's unit 4, TRACED). Whether other `withKnownIssue` sites are looser than their docs is not swept.
5. **Evidence leaves before its question does.** Closeouts delete a run's logs while its flake is open: the step VX-982's gate reddened the soak at is gone; the window server's focus log lasts about a day, so the green gates of 12-03 could not be set beside the red ones.
6. **A recurring failure can have no open ticket.** VX-337 is Done and VX-746 is its Duplicate; the soak has recurred three times since.
7. **Handoffs say "green" for a run that failed with a named flake** (VX-1151's, dec3's): the run's own result line is not what gets quoted.
8. **One host process, about an hour, 6,900 tests in file-name order.** A failure at minute 44 has not been reproduced by any slice; state earlier suites leave (VX-945's eleven oracles, VX-964's plists, defaults shared with the Debug app) is the standing suspicion (a READING). And each gate holds the Pro's screen about an hour plus the phone leg — five gates filled the night of 12-03.
9. **Already ticketed under VX-1216:** VX-701, VX-1227, VX-1210 and VX-1018 (the MCP socket harness under load), VX-1199, VX-1214, VX-1215, VX-953, VX-964.

**Minted at her word (R-1233-9): VX-1216 promoted, with VX-1260 and VX-1261 beneath it.** The shape as first offered, kept for the record (tonight's runs decide what the fixes are): one harness effort ahead of the next feature runs — the active-host road if it holds (1), the gate rule (2), waits and known-issue oracles swept as classes (3, 4), a keep-the-red's-log rule (5), flake tickets that stay open while the failure recurs (6), the result line quoted in every handoff (7) — with VX-1216's members folded in or beside it.

### What 1.7 now waits for (R-1233-6; a list for her roadmap session, not a ruling)

The tag fold VX-1186 and the marker-16 deploy (her R-1151-10) · the docs and comment pass · the tests fixed (VX-701, the soak, the harness seeing what the real app does) · VX-1258 (the flash under a lane's "+") · VX-1259 (the notes) · whatever her look still rules on VX-1221, VX-1225 and the rest of THE LOOK.

## THE DOCS RECONCILIATION ROUND — inputs gathered, a draft shape for her (nothing here is ruled)

Her words: "once the handoffs are handled, my plan is to do a round of docs reconcillation because there are a lot of docs out of date, the MCP area never got its comments removed, etc. I will start that in a fresh session but plan the work for it with you."

### What exists to reconcile (gathered 2026-12-05)

1. **The docs pass umbrella VX-1202** — thirty-two members by the sub-issue listing at 21:35 (these ten, and VX-1236's intake with its twenty-one, item 2): VX-1192 (the three undo lines, OverallModel included — ruled) · VX-1200 · VX-1191 · VX-1195 (a SurfaceContracts line, and that operation file's comments) · VX-1201 (the site's MCP page) · VX-1193 (the walk kit's README) · VX-1030 · VX-485 (the Castle lifecycle page's never-list) · VX-949 (RESTORE.md) · VX-1235 (the coordinator skill's missing lessons; filed by this sitting).
2. **The Making of Variorum course's accuracy read** — SEATED the same evening by another session at her word (VX-1236, "Docs pass intake": each finding re-checked on main, the record `notes/plans/vx-1236-course-findings-intake.md` on branch `vx-1236-course-findings-intake`, PR #62 held for her merge; the tickets VX-1237 … VX-1257 under VX-1202, the her-call ones in Needs Lillian). The classes as that course's own status file sorted them, kept here for the shape:
   - **A — stale canon or comment; the code is the ruled behaviour (about 27 items).** Loaded canon among them: OverallModel's I3 and I4 wording, CoreDescription's "Home holds the daily Journal", AppSpec §4 (one row per edit), §6 (every uniqueness rule a partial index), §9 ("every change is an operation"), §12 (the Library's views; "no literal colour outside the token layer"; one ⌥⌘Z per AI write). Unloaded: SyncSpec §2, §3 and §7 (five items), SurfaceContracts (Takes' scroll memory, palette counts), `RuleGrammar.swift`'s header, `TextCompare`, and a list of stale code comments.
   - **B — canon and code disagree on behaviour; her call first (9 items):** undo for a saved whole-note version; a scrap's name copied from Snippets; where a branched take lands; the undo after an AI rewrite; where the grant check runs for suggest-rung acts; a refused metadata push re-applying local intent; SyncSpec's "mobile's surface is deliberately narrow" against CoreDescription's pillar 8; an unknown MCP tool's answer; voice switches outside the tokens. For each, the canon wins (a code ticket) or the code wins (the line joins A).
   - **C — Castle wording (4 items), hers alone:** rule 8's "login keychain"; the ledger's "detects and refuses" against rule 21; the lifecycle walk's stage 1 and stage 11.
   - **D — public copy that says more than the code (5 items):** her letter, the site, the MCP server's instructions.
   - **E — records that tell history differently (6 items):** left as they are; at most a dated correction appended.
3. **Comment debt in code:** VX-1184 (the MCP code and tests — "the MCP area never got its comments removed"; Backlog under VX-1046, parked at her pick until the four parity umbrellas merge — two have, VX-1167 and VX-1169 have not) · VX-1215 (comments that still assume parallel hosted suites) · VX-1231 (`GatheringMint.swift`) · VX-1195's comment half · A's stale-comment list.
4. **Open questions that are doc decisions:** QUESTIONS #289 (should AppSpec §9 carry the cross-block compound's fanned-middle rule) and #290 (the in-app pointer cards collide with the app bundle).
5. **What this sitting found said wrongly in records:** VX-1151's handoff (on its branch) and dec3's handoff (on main) both say its whole-Mac gate passed; the run failed with the Esc pin red, read as the named flake. Records are append-only: a dated correction, not a rewrite.
6. **The size it lands in:** `Tools/canon-size` read 125,890 / 150,000 at VX-984's close (126,266 on VX-1151's branch). A's loaded-canon lines change in place; a session never trims canon to fit.

### The decisions the plan needs from her

- **One run or more.** The work falls into three kinds with different gates: (i) canon, specs, runbooks and skills — text only, the VX-1162 doc-residuals shape; (ii) code comments — source files change, so a build and the suites that exercise them gate it, and the MCP pass meets the two parity umbrellas still to run; (iii) the site's and her letter's copy — another repo, and her own words.
- **B's nine calls:** ruled at the round's kickoff sitting (each re-traced first), or left out of the round.
- **VX-1184's timing:** now, ahead of VX-1167 and VX-1169 (each of those runs then sweeps only the files it touches), or after them as first picked.
- **C:** in the round at her hand, or left.
- **Who rules the loaded-canon wordings.** OverallModel and CoreDescription change only at her word; A's lines there need her sentence or her yes to a drafted one.

## THE INVESTIGATION — the orchestrator's readings (repo-first)

### INV-701's interim correction, verified by the orchestrator (its findings file §1; the unit is still building products)

- **VX-1151's whole-Mac gate did not pass.** Its console log (still on the Pro in that session's scratch; read by me) ends "Test run with 6939 tests in 1213 suites failed after 3282.631 seconds with 16 issues (including 13 known issues)", with two failed tests: `VM62MacRefusalWordsPinTests.noMacDoorTakesThePhonesRoad` (the run's own red, fixed by one call and re-run targeted, as its handoff says) and **`TakesFindBoardTests.escWithNoBuiltPaneForTheRingIsANamedBoundary`, `:400` + `:428`** (read as VX-701's named flake, green alone). The handoff's "the whole Mac target passes (6,939 tests)" and dec3's "gated GREEN" both rest on that read.
- **So the Esc pin was red in three whole-Mac runs in a row** (VX-1168's, VX-984's, VX-1151's gates), after at least seven whole-Mac runs that recorded its boundary normally (2026-11-25 → 12-03, VX-982's own gate the last — INV-701's survey, a READING from the records' known-issue counts except where it names a log). Each of the three was read green as the known flake.
- **What the night's runs can and cannot attribute:** VX-982's code alone held the pin once; every red tree carries VX-1168's code too. INV-701's static trace finds no hunk of VX-982 on the pin's focus road and nothing its suites leave before the pin (TRACED, its §2–§3), and says the same of VX-1168's added suites. Something changed that night; the records cannot say whether it is VX-982, VX-1168, the two together, or the machine. Its A/B trees stand at `ea1651659` (before VX-982), `12ab7cea2` (with it), `b4fb8cafc` (with VX-1168 too) and main.
- **R-1233-2's second tick was given before this was known.** My question described VX-1151's targeted re-run without saying that the same whole-Mac run also had the Esc pin red. Put back to her.

### THE WINDOW (claim `vx-1233`, from 2026-12-05 22:34; the orchestrator's hands, `test-without-building` on prebuilt products, the machine's state logged at each leg's start and end — load about 1–2, no other build, no Ambient, no screen saver, the screen unlocked, the terminal frontmost, her hands off the Pro)

| Leg | Products | Time | Verdict |
|---|---|---|---|
| 701-A — the real pin alone | main's code (`81406a289`) | 22:34:01–22:34:42 | GREEN as predicted: 7 tests in 1 suite, 1 known issue (the boundary, recorded). |
| 701-B — the forced moments | main's code | 22:34:57–22:35:57 | **RED — THE FAILURE REPRODUCED.** `control` ×2, `earliest` ×2, `hop1` ×2: HELD (each with `hopsAtOpen=1`). **`hop2-1` and `hop2-2`: STARVED** — "Expectation failed: model.find.fieldHoldsKeyboard", then "Known issue was not recorded"; the sightings' exact pair, with a READ pane holding the keyboard after Esc (`afterEsc=PANE[article|b30 … live=false]`, `knownIssue=NOT-RECORDED`). `hop2-3`: HELD. All three hop2 cases opened with `hopsAtOpen=2`. |
| 701-C — one host, thirty mounts | main's code | 22:36:01–22:38:01 | GREEN as predicted: thirty of thirty HELD. Thirty mounts in one host do not produce it. |

**What leg B shows (MEASURED, one run, three cases):** ⌘F landing within a millisecond of the Takes article's SECOND entry-landing correction leaves the find field without the keyboard, two times of three, on main's code, alone, on a quiet machine. Every HELD case — the pin's own road included — opened after the landing's first correction and before its second. This is the first reproduction of the failure outside a whole-target run, and it matches INV-701's lead from the one red gate log (there `open()` came 18 ms after HOP 2; in the green one, 118 ms).

**What it does not yet show:** which road takes the keyboard in the starved cases (the probe's responder log holds it; a fresh reader names it), whether the same forcing reddens the tree before VX-982 (running next, on all four trees, twice each), and why a whole-target run puts the pin's `open()` after the second correction (leg E).

| 701-D — the 35 suites before the pin, in run order, with the pin | main's code | 22:38:06–22:42:06 | 244 tests in 37 suites; the real pin GREEN (its boundary recorded) as predicted. One other red, not predicted: `TakesExpansionMemoryTests.theWalksNoteLandsOnceAndStays`, the `w2MarginGridP25toP35` case, "Expectation failed: second.articleLandingCorrections == 0" (`:1009`) — the margin-grid arm VX-953 holds as a one-sighting flake (Parked). It counts the same thing the pin's failure turns on: a correction the article's landing was not expected to make. (The runner's "ZERO EXECUTED" line is the plan's count of 300 set too high for this list, not a missing verdict.) |

| 701-B on the four trees, two rounds each (the forced moments) | `ea1651659` (before VX-982) · `12ab7cea2` · `b4fb8cafc` · main's code | 22:42–22:50 | **The forcing starves the field on every tree.** The three `hop2` cases per run, STARVED of 3: before VX-982 **2 and 3**; with VX-982 3 and 3; with VX-1168 3 and 3; main 3 and 3 (and 2 in the first run above). Every `control`, `earliest` and `hop1` case HELD on every tree (48 of 48), each with `hopsAtOpen=1`. |
| 746-L1a–L1d — the soak's redraw moment, both arms, interleaved | `ea1651659` and `12ab7cea2` | 22:50:43–22:53:30 | As predicted, and the same on both arms. FORCED (3 reps a leg): the deferral is there at step 13 (`dirty=true`, projection 4, stored 5); adopting at once reads "RED [seed 21 step 13 forced-adopt] block 0001 strips 4 cards for a fan of 5" in 12 of 12 reps; the board first draws five at the next yield in 9 reps and one sleep later in 3 (one or two a leg on either arm). NATURAL: the adoption lands inside step 14's settle at +616 to +673 ms before VX-982 and +628 to +649 ms with it; steps 14 and 15 green. |
| front-L0 — the baseline | main's code + the probe | 22:53:34 | `active=false`, the terminal frontmost. **A SwiftUI focus request LANDS AND REPORTS in a plain window that is neither key nor active** (and in the panel and the key-claiming window). Focus in the host does not need a key window. |
| front-L1 · L2 · L3 — the app asks to activate (`NSApp.activate()`, `ignoringOtherApps`, `NSRunningApplication.activate`) | same | 22:53:56–22:55:00 | Refused, as predicted: `active=false` after about 4 s, the terminal still frontmost. |
| front-L4 — the activation policy flipped (`.accessory`, then `.regular`), then activate | same | 22:55:03 | **`active=true after 85 ms`, the host frontmost, its plain window key** — predicted refused; it WORKED. An in-process road exists. The terminal was frontmost again at the leg's end. |
| front-L5 — LaunchServices opens the host's own bundle with `activates: true` | same | 22:55:25 | **`active=true`**, one instance only (`instancesOfThisBundleID=[SELF]`), no second instance after. |
| front-L6 + O1 — **from outside**: System Events `set frontmost` on the host's pid (the walk kit's own line), after the author guard | same | 22:56:33 | **`active=true after 638 ms`, the host frontmost, focus landing with `key=true active=true`.** The terminal frontmost again at the leg's end. Her R-1233-5 experiment: it works. |

**What the four-tree forcing shows about her question (MEASURED, 27 forced cases):** the race that fails the Esc pin is in the tree from before VX-982 — five of six forced cases starve there, against six of six on each later tree. VX-982 did not create the mechanism. Five of six against six of six is not a difference these counts can carry, so whether any merge moved the ODDS stays not shown; what moves the pin's own `open()` past the second correction in a whole-target run is leg E's question.

**What the soak's legs show (MEASURED, 12 forced and 12 natural reps):** the traced mechanism is real on both trees — a mint behind a dirty autosave is adopted late, and a check that runs between the adoption and the next draw reads four cards for a fan of five. The timelines before and with VX-982 are the same within the run-to-run spread, so VX-982's code did not move the redraw or the adoption. The soak's red at VX-982's gate is the old race.

**What the activation legs show (MEASURED, one leg each):** the test app CAN be brought forward — from outside (System Events), by LaunchServices, and from inside by an activation-policy flip. INV-FRONT's reading that no in-process road exists is corrected: plain `activate` calls are refused, the policy flip is not. And SwiftUI focus lands in the inactive host without a key window, so the Esc pin's starve is not for want of an active app — it is the landing race above. Still not shown: which suites an active host breaks (its leg F), and whether an active host changes the hop-2 race.

| front-Fctl · front-Fact — ten at-risk suites, in the normal host and in a host brought forward from outside (the hold suite, then System Events) | main's code + the probe | 22:59:51–23:02:35 | Control: 56 tests in 10 suites, GREEN. Activated (`VERDICT HOLD active=true after 370 ms`, the app's window key and main): 57 tests in 11 suites, **two red, both in one suite** — `LibraryWhenGridKeys…`' `keysAddressedToTheKeyParentReachTheGridAndTheFieldKeepsTheCaret` and `aDismissedPopoversGridStopsListening`, each on its own premise guard ("the parent is key (or the inactive host has none) — never the popover's own window"). The other nine suites green in the active host, `TakesFindBoardTests` and the two pointer-injection suites among them. The terminal frontmost again at the end. |
| 701-E — the instrumented whole target | main's code (`81406a289`) | 23:16:35–00:13:19 | "Test run with 6861 tests in 1200 suites failed after 3260.600 seconds with 17 issues (including 16 known issues)". **The Esc pin PASSED** (its boundary recorded as designed). The two in-place copies of its body run right after it both opened with `hopsAtOpen=2` — after the landing's second correction, where the forced cases starve — and both HELD. The soak passed (both seeds). **One red, new:** `BookMintLandingTests.aMintPressedInTheIndexTurnsToTheOutlineAndArrivesLive`, "Expectation failed: liveWithTheCaret(minted, session: session, window: window)" (`:344`) — a note minted from the Index did not arrive live with the caret; not seen at the three gates. The host photo at the pin: `windows=1150 visible=8`, not active, no key window. |

**What the whole-target leg adds (MEASURED, one run; the rest a READING):** on the same code that reddened three gates, the pin passed — but its in-place copies opened AFTER the second correction, as the red gates did, and held by timing. So a whole-target run does carry the pin's ⌘F past the second correction on a quiet machine too; whether it starves is then a matter of tens of milliseconds, run by run. The night of 12-04 is not shown to differ from tonight in anything but which side of that margin it fell. **A harness fact the photos show:** the host holds 21 windows at a solo leg's start, 146 after the 35 suites of leg D, and 1,150 by the pin in the whole run — test windows are not released. That every settle turn gets slower as they pile up (the reader's 1.7 times) is a READING, and if it holds it is one cause for both the hour and the drift that moves ⌘F late; it belongs to VX-1266. **The new red** is a second focus-arrival test failing in a whole run and passing alone untested here — by her gate rule (R-1233-24, line 1) it is a red until it has a ticket and a solo pass; ticketed under VX-1260.

**What the activated slice shows (MEASURED, one run each):** an active test app breaks little — two tests of one suite among the ten most at risk, both on a premise written for the inactive host — and the Esc pin, the two-window pins, the quick-entry focus pin and the pointer-injection suites pass in it.

**A-1233-7 — the long A/B is replaced by the forcing on the four trees**, as INV-701's plan allowed if B or C forced a red: minutes a tree, not hours. Leg E still runs once on main's code to see the natural red (or green) with the instrument armed.

### INV-701-READ's return — the window's logs read (`notes/plans/vx-1233/inv-vx-701.md` §9; its commits pushed, only its file)

- **The road in the starved cases (MEASURED, 25 of 25):** the field editor never becomes first responder. About 95 ms after ⌘F, in the update that inserts the find bar, SwiftUI's own focus bridge carries out the bar's one focus request (`TakesFindBar.swift:87`) and makes block 30's READ pane first responder in place of the field; the keyboard leaves block 40's live pane. Nothing moves it afterwards. In all 56 held cases the same call from the same frames picks the field. None of VX-984's H1–H4; why block 30 is picked is not shown.
- **What separates starved from held (MEASURED):** in all 25 starved cases the column's re-estimate layout pass (the one that follows the landing's second correction) had run before ⌘F; the 2 held `hop2` cases opened 27–29 ms after the correction, before that pass. The count by tree: before VX-982 5 of 6, with VX-982 6 of 6, with VX-1168 6 of 6, main 8 of 9. The road is identical on every tree. **VX-982 did not create or change the mechanism (MEASURED).** Whether any merge changed the odds inside a whole-target run is not shown.
- **Why the real pin passes alone and fails in a whole run:** the pin presses ⌘F after a fixed number of test turns, while the landing's corrections fire on the wall clock (TRACED). Alone, on every tree, ⌘F comes at 531–631 ms into the landing and the second correction at 724–747 ms — ⌘F first. In both whole-target gate logs still on disk ⌘F came near 1,010 ms, after the correction and its layout pass; each turn runs about 1.7 times slower there. Why turns slow in a whole run is not shown (leg E).
- **Leg D's other red:** the same subsystem, a different failure — a margin-grid landing made one 2.43-pt correction where its pin allows none (VX-953's class, older than VX-982); no find bar or focus in it.
- **Her hands:** the moment exists in the product (TRACED: ⌘F has one road in, and every entry into Takes from Write runs a landing that corrects). Whether the misroute happens in an active app with a key window is not shown — every forced case ran in the inactive host. If it does: the bar opens with its field unfocused, typing goes nowhere, Esc does not close the bar.
- **The fix's shapes (none built):** a red pin (wait for the second correction, force one layout pass, then ⌘F with no await between — predicted red, untested); test-side (wait for the landing to end before ⌘F — it stops pinning the race, so never without the red pin beside it); product-side, hers to rule: the bar asks for focus once more, bounded; or the bar is presented a turn later; or an AppKit field that claims focus as it attaches; or read panes refuse the keyboard (in `PaneSurface`, the least contained).

### INV-FRONT's return (the reading written, the probe built, nothing hosted run) — `notes/plans/vx-1233/inv-front.md`

Spot-checked: its commits are on the branch and pushed, only its file added; two of its system-log lines read by me in the Pro's log — at VX-1151's gate launch (2026-12-04 07:39:06) WindowServer logs "CPS: The requested process (pid = 4958) presents 0 windows … Denying the request", and at 06:13:52 and 06:14:01 it rejects the host's own `NSApp.activate()` "due to the activation count being 0".

- **Why the test app cannot come forward (MEASURED in the system log; the macOS rule EXTERNAL and documented):** `xcodebuild` launches the host through LaunchServices asking that it NOT be made frontmost; nothing afterwards grants it activation (no click, no yield from the terminal that stays in front); and since macOS 14 an app's own request to activate is only a request, which the window server refuses here. Nothing in the app, the scheme or the tests causes it, and no code inside the app can change it.
- **What has never been tried:** bringing the host forward from OUTSIDE — the walk kit's own System Events line, which works on the Debug app in walks. Its legs L0–L6 measure the in-process roads (predicted refused) and that outside road (unknown).
- **What an active host would cost (TRACED; the outcomes are READINGS until its leg F):** suites written against the inactive host (`WindowsTests`, `QuickEntryLaunchFocusTests`, three key-window premise guards), 178 test files whose `makeKeyAndOrderFront` would start making windows key for real, the app's became-active hook running in the host, and her keyboard going to the host while it is in front.
- **Its options, not chosen:** (a) leave the host, keep live walks with DEBUG traces for focus-dependent behaviour; (b) the stage road brings the host forward from outside for named runs; (c) a test-side stand-in for focus-dependent pins; (d) an activated lane beside the normal gate.
- **Not shown:** whether an active host would change VX-701 or the kind of miss VX-1151's scroll pin and the flash pin made.
- **A-1233-5 — every whole-target leg tonight saves WindowServer's Focus log for its own span** (`/usr/bin/log show … category == "Focus"`, the full path; the store keeps about a day). INV-FRONT found the host takes key focus without activation about 95 times in each red gate's hour, and the green gates of 12-03 had already aged out of the store, so that comparison could not be made.
- **A-1233-6 — INV-FRONT's legs L0–L6 join the window after INV-746's L1; its O2 (`open` on the host's bundle) and its leg F run only at her word** (a second instance's risk; her keyboard held for about five minutes).

### INV-701's return (static trace written, four products built, nothing hosted run) — `notes/plans/vx-1233/inv-vx-701.md`

Spot-checked: its commits are on the branch and pushed, only its file added; its §1 correction verified by me in the gate's log (above); its four build trees stand at main's code, `ea1651659`, `12ab7cea2` and `b4fb8cafc`.

- **VX-982's hunks against the pin's road: none on the mechanism (TRACED by INV-701, its §2).** The glide's wrapper sits around the board's header and article, and in the pin's world the rail never engages (the fan style is the default stack), so its transaction never fires and its geometry effect draws an identity transform. One READING stays open — whether an identity geometry effect changes how SwiftUI hosts the panes — and the instrument logs every pane attach and detach to settle it. Every other hunk is a door the pin never presses.
- **The serial host's run order is by source file name (MEASURED from VX-1151's gate log, cross-checked on VX-1141's).** The pin was suite 992 of 1,183, about 44 minutes in. The suites VX-982 and VX-1168 put before it are value and model tests that make no window, key window, first responder, monitor or timer (TRACED).
- **Leads from one red log against one green log (MEASURED, one run each — leads, not findings):** in the red, `open()` came 18 ms after the entry landing's second hop (118 ms in the green), the panes were re-measured twice, and 7.5 s passed between `open()` and the staging (0.84 s in the green) — read as a landing pending again after `open()`. Leg B forces exactly that moment.
- **The machine that night:** display sleep is ruled out (MEASURED, the power log). Checked by me now: the screen saver is off (idle time 0) and display sleep is held off by `caffeinate`, so an idle screen saver is not the night's difference either. The screen's lock state during the three gates is not measured.
- **A-1233-3 — the window, once she says her look is done** (R-1233-1), the orchestrator's hands on prebuilt products, each leg's state of the machine recorded at its start and end (load, HID idle, the frontmost app, Ambient and screen-saver processes):
  1. INV-701's legs A–D (the pin alone; the forced moments; the control body thirty times; the 35 suites before the pin in run order).
  2. INV-746's L1a–L1d (the redraw moment on both arms), then L2 and L3 as the night allows.
  3. INV-FRONT's probe legs, if its products are built by then.
  4. INV-701's leg E — the instrumented whole target on main's code.
  5. The A/B, whole-target runs in this order: **the tree before VX-982 first** (`ea1651659`), then `12ab7cea2`, then `b4fb8cafc`, then round again. The first is the cheapest discriminator on record: if the pin reds tonight on the tree before both merges, the code is not what changed that night.
- **A-1233-4 — both investigators' sessions ended past the context line** (about 515k and 566k tokens). Neither is resumed for the legs; a fresh reader is briefed from the findings files if a leg's log needs a second pair of eyes.

### INV-746's first return (static trace written, products built, nothing hosted run) — `notes/plans/vx-1233/inv-vx-746.md`

Spot-checked before relying on it: its commits are on the branch and pushed (through `4816ed302`), only its own file added; the soak's action switch (`TakesBoardSoakTests.swift:264–309`) holds focus, type, choose, expand, branch, blank, style, adopt and page arms and no lock, archive, delete or seal; `:168`'s expectation and message read as it says; `EditorProjectionEngine.decide`'s `if busy { return .deferUntilClean }` is where it says; its two build trees stand at `12ab7cea2` and `ea1651659`. Not re-read by me: the `AutosaveCoordinator` lines it cites.

- **The brief's premise was wrong, and it was mine.** The brief said the soak drives a take's Lock, Archive and Delete. It does not (TRACED by INV-746, spot-checked above). dec3's caveat — VX-982 touches `TakesViewModel`, the soak's subject — is true of the file and not of the doors the soak presses.
- **The mechanism it traces is older than VX-982 and runs through code VX-982 did not touch:** seed 21's step 12 types (a 500 ms autosave debounce starts), step 13 mints a blank take with no flush, the projection engine defers the delivery while the autosave is dirty, and the adoption lands later through the debounce's flush — while the soak's settle counts turns, not time, so the `:168` check can read the new fan before the board has redrawn ("4 cards for a fan of 5"). The defer branch is TRACED; that seed 21 takes it at step 13 is a READING until its first leg runs. The three sightings whose message text survives all name steps 14–15 on that block.
- **What VX-982 put on the soak's road:** `paneEdited`'s snapshot (identical behaviour on seed 21's path, TRACED) and the rail glide's wrapper around the board (animates only when the rail engages; at rest, whether it moves the redraw moment is a READING — the one route by which VX-982 could have moved the odds). Its legs L1a–L1d measure that route on both arms.
- **What stays NOT SHOWN:** which step VX-982's own gate reddened at (the record and the ticket hold only "count == fanCount" at `:168`; the log left with the worktree), and whether VX-982 changed the failure's odds. After the merge the soak was red in 1 of 4 whole-Mac runs on trees with VX-982's code, and five sightings predate it (2026-09-25, 10-14, ~10-27, 11-02, 11-28).
- **A-1233-1 — the with-VX-982 arm is `12ab7cea2`, not main, as INV-746 built it.** Main has since gained VX-984's memory-statistics change, which speeds the very database hops this race turns on; comparing the tree before VX-982 with main would mix the two.
- **A-1233-2 — the orchestrator runs INV-746's legs itself** from the commands in its findings file (`test-without-building` on its prebuilt products), in the window after her look. That session ended past the context line where an implementer's work degrades, so the legs' logs are read by the orchestrator, or by a fresh reader given the findings file.

## THE INVESTIGATION — did VX-982 change the two Takes test flakes?

### What is on record before any new work (pointers, not conclusions)

Two different tests, two tickets:

- **VX-746 — `TakesBoardSoakTests.randomizedBoardSoakHoldsEveryInvariant(seed: 21)`, "Expectation failed: count == fanCount" (`TakesBoardSoakTests.swift:168`).** Sightings the records hold: VX-736's merge gate on main (2026-11-02; that diff touched no Takes-board code), vm-260's whole-Mac run (2026-11-28), and **VX-982's own merge gate (2026-12-03 23:13, whole Mac, 6,801 tests)**. Green alone twice in the same claim each time. dec3 read VX-982's gate GREEN on the precedent, with the caveat that VX-982's diff touches `TakesViewModel`, the soak's subject (the take doors' flush-first, `paneEdited`'s snapshot). The ticket sits in Linear state **Duplicate** (since 2026-11-09) and still took the recurrence comment.
- **VX-701 — `TakesFindBoardTests.escWithNoBuiltPaneForTheRingIsANamedBoundary`, the `:400` precondition (`model.find.fieldHoldsKeyboard` false) with `:428` ("Known issue was not recorded").** Seven whole-target sightings from 2026-10-15 to 2026-11-20 (the table in `notes/plans/fixes/vx-984-test-hygiene-flakes.md`, UNIT 4 RECORD, "THE SIGHTINGS, RE-READ"). VX-984's unit 4 traced it and forced it without a red (thirteen probe cases, five forcings, a 94-suite slice). Then it failed in **all three whole-Mac runs made after VX-982 merged** — VX-1168's gate (02:01), VX-984's gate (04:05) and VX-1151's gate (07:39–08:36; the handoffs' "not in VX-1151's gate" was wrong — see the orchestrator's readings below). All three trees carry VX-1168's code as well as VX-982's. In the two whole-Mac runs before them that night (VX-1166's at 17:13, VX-982's own at 23:13, the one run with VX-982's code and without VX-1168's) it recorded as its usual known issue. VX-701's Linear comments carry each sighting and the two open readings (state an earlier suite left in the host, or focus arriving late under load).

**VX-982's merge:** `12ab7cea2` (PR #57), first parent `ea1651659` (main just before it). Non-test files it changed on or near the Takes board: `Features/Takes/TakesViewModel.swift` (81 lines), `TakesBoardView.swift` (30), `TakesRailGlide.swift` (new, 184 — the margin rail's 0.2 s glide), `TakesBottomBar.swift`, `LensesBoardView.swift`, `Surface/PaneTextAuthority.swift` (34), `WriteTakesPanel.swift` (moved to `Core/Views/`), `Registry/PaletteOverPanel.swift` (new). Test files: 13 changed, 2,718 lines added.

**Facts every reader needs (settled by VX-984):** hosted Mac test runs are SERIAL (the scheme's `parallelizable = "NO"`), so a hosted flake is state an earlier suite left in the one host process, or machine load — never two tests at once. The test host runs inactive with no key window (`WindowsTests.swift`'s measured host facts; VX-1151's process note: the test host "cannot be activated").

### The question, as she asked it

"i'm worried that 982 merged when it shouldn't have." Each unit answers, for its test: **did VX-982's diff change this failure's mechanism or its odds — yes (traced), no (traced), or not shown — and what evidence class is each claim** (TRACED in code, MEASURED in a run, or a READING not yet proven). A reading is never written as a finding.

### The units

| Unit | Ticket | Investigator's tree | Findings file |
|---|---|---|---|
| INV-701 | VX-701 | `~/dev/variorum-vx-1233` (this branch; probes only under the ignored `App/Variorum/VariorumTests/scratchpad/`) | `notes/plans/vx-1233/inv-vx-701.md` |
| INV-746 | VX-746 | a detached build tree `~/dev/variorum-vx-1233-soak` at `origin/main` (never committed to) | `notes/plans/vx-1233/inv-vx-746.md` (committed from `~/dev/variorum-vx-1233`, by path) |
| INV-FRONT | VX-1233 (her ask) | a detached build tree `~/dev/variorum-vx-1233-front` at `origin/main` | `notes/plans/vx-1233/inv-front.md` |

### INV-701 BRIEF — the Esc pin (VX-701) against VX-982's diff, and the instrumented whole-target run

**You investigate; you build no fix.** Nothing you write to source or tests is committed — instruments live under ignored paths and in DerivedData. Your one committed artifact is `notes/plans/vx-1233/inv-vx-701.md`.

**Required reading, yourself:** CLAUDE.md and the canon it loads · this record whole · `notes/SessionResiliencyProtocol.md` · `notes/TEXTKIT2_NOTES.md` §0, §3's macOS 27.0 findings, §4 · in `notes/plans/fixes/vx-984-test-hygiene-flakes.md`: FOR A LATER READER, then UNIT 4 RECORD whole (the sightings, the focus road, who else moves the keyboard, the turn arithmetic and its R-984-6 corrections, the hypotheses H1–H4, the instrument, the window plan, the combined hosted window, A-984-20/-23/-24) · `notes/plans/fixes/vx-984-probes/ZZVX701ProbeTests.swift.txt` · VX-701's Linear comments are summarized above (the two sightings of 2026-12-04 and dec3's observation) · `notes/plans/fixes/vx-982-editor-take-panel-fixes.md`'s FOR A LATER READER and its merge-gate section · `App/Variorum/VariorumTests/TakesFindBoardTests.swift` whole · `Features/Takes/TakesFindController.swift`, `TakesFindBar.swift`, and `PaneSurface.swift`'s keyboard claims (READ ONLY — the editor seam).

**Step 1 — the static trace (headless, start now):**
1. Read VX-982's whole diff (`git diff ea1651659 12ab7cea2 -- App/Variorum`) against this pin's road: `find.open()` → the bar's `.onAppear` focus request → the field editor as first responder → `fieldHoldsKeyboard`; `noteLiveness`'s keyboard claim; `PaneTextView`'s re-attach claim; anything that re-renders, re-creates or re-attaches a pane on the Takes board, makes a pane go live, or adds wall-clock-paced work there (the glide's animation, timers, `asyncAfter`, debounces). A verdict per changed hunk on or near the board: ON THE ROAD (the mechanism, hop by hop) or OFF (why).
2. The serial host's leftovers: which suites run BEFORE `TakesFindBoardTests` in a whole-target run, and what can each leave in the process — a window still open or ordered front, a first responder, an `NSEvent` monitor, a sheet, an animation or timer still running, `NSApp` state, a registry or DEBUG-oracle slot. Start with the suites VX-982 added or changed (they are new to the sequence since the two pre-merge runs). Establish the run order from evidence, not assumption: VX-1151's gate is unmerged, so its logs and result bundles may still be on disk under `~/dev/variorum-vx-1151` (READ ONLY — never write, build or run there) and in that session's scratch; a run's log gives the order and each suite's timing.
3. State plainly what the static trace shows about her question and what it cannot show.

**Step 2 — the window plan (written into your findings file; you run nothing hosted until the orchestrator's GO):**
- **The instrumented whole-target run** VX-701's ticket asks for: the probe rebuilt on this tree, plus a logging form of the REAL pin in its real place in the sequence (a throwaway copy of the test file under the ignored scratchpad path, or the probe placed to run immediately after the real pin — your design; say why), so a red names what held the keyboard, who asked for it and what the window's key and active state was. Every leg runs prebuilt products (`build-for-testing` headless, then `test-without-building` in the window).
- **The A/B design for her question:** the same instrumented whole-target run on the tree just before VX-982 (`ea1651659`) and on a tree with it (`12ab7cea2`, or main), interleaved, enough runs each to say something — and say honestly how many that is given the sighting rates above. Build each tree's products in its own detached worktree (`git worktree add --detach ~/dev/variorum-vx-1233-<tag> <sha>`), list every worktree and DerivedData folder you create in your findings file for the cleanup.
- Anything cheaper that discriminates first (a slice ordered as the whole-target run orders it, a forcing the static trace suggests) goes ahead of the long runs.

**Return** when step 1 is written and the products for step 2's first legs are built — with the plan, the predicted reading of each leg named before it runs, and what you need from the orchestrator. The orchestrator claims the stage and resumes you inside the window.

### INV-746 BRIEF — the Takes board soak (VX-746) against VX-982's diff

**You investigate; you build no fix.** Nothing you write to source or tests is committed — instruments live under ignored paths and in DerivedData. Your one committed artifact is `notes/plans/vx-1233/inv-vx-746.md`, committed by path from `~/dev/variorum-vx-1233`. Your build tree is the detached worktree `~/dev/variorum-vx-1233-soak` (create it: `git -C ~/dev/variorum worktree add --detach ~/dev/variorum-vx-1233-soak origin/main`); the other investigator builds in `~/dev/variorum-vx-1233` — never build there.

**Required reading, yourself:** CLAUDE.md and the canon it loads · this record whole · `notes/SessionResiliencyProtocol.md` · VX-746's ticket text and comment are summarized above · `notes/plans/fixes/vx-736-hotfix-101.md`'s merge-gate section (the first sighting) · the vm-260 record's whole-Mac run (find it: `grep -rn "TakesBoardSoak" notes/plans`) · `notes/plans/fixes/vx-982-editor-take-panel-fixes.md`'s FOR A LATER READER, its merge-gate section, and the sections for the members that changed `TakesViewModel` (the take doors' flush-first — Lock, Archive, Delete; `paneEdited`'s snapshot; the outside-write confirmation) · in `notes/plans/fixes/vx-984-test-hygiene-flakes.md`: FOR A LATER READER and R-984-6's finding (hosted runs are serial) · `App/Variorum/VariorumTests/TakesBoardSoakTests.swift` whole · `Features/Takes/TakesViewModel.swift` whole, as it stands and as VX-982 changed it (`git diff ea1651659 12ab7cea2 -- App/Variorum/Variorum/Features/Takes App/Variorum/Variorum/Surface`).

**Step 1 — the static trace (headless, start now):**
1. What `:168` asserts: how `count` and `fanCount` are each read, through which awaits, and what must have landed for them to agree. Seed 21's own operation sequence up to the failing check (replay the generator headless if the soak's seed logic allows; say which operation precedes the red).
2. The road each soak operation takes through `TakesViewModel` BEFORE VX-982 and AFTER it. VX-982 put a flush of pending typing in front of a take's Lock, Archive and Delete and gave those doors a refusal when a save is stuck; the soak drives those doors and `fanCount` is what they change. Trace whether a door that was synchronous is now awaited, can now refuse or no-op, or now reads a snapshot that can be stale — and whether the soak's check can run before the door's write lands. A verdict per changed hunk: ON THE ROAD (the mechanism, hop by hop) or OFF (why).
3. The two sightings before VX-982 had no flush-first. Say whether the mechanism you trace for the VX-982 gate's red can be the same one as theirs, or whether the same signature now has a second cause. State what the static trace shows about her question and what it cannot show.

**Step 2 — the cheap measurements you may prepare (headless builds only; nothing hosted until the orchestrator's GO):**
- The soak alone, many times, on the tree before VX-982 (`ea1651659`, its own detached worktree `~/dev/variorum-vx-1233-pre982` — the other investigator may create and build it too; agree by checking whether it exists, and never build the same DerivedData path twice at once) and on main: products built with `build-for-testing`, the loop planned for the window.
- A forcing inside the test process that your trace says should red it (a held database queue, a delayed flush, main-actor load) as a throwaway probe under the ignored `App/Variorum/VariorumTests/scratchpad/` path of YOUR build tree.
- The whole-target A/B runs are shared with INV-701's plan; do not plan a second set — name what your test needs logged in those runs (the soak's count read, the door's result) and hand that to the orchestrator.

**Return** when step 1 is written and the products for your window legs are built — with the plan, the predicted reading of each leg named before it runs, and what you need from the orchestrator.

### INV-FRONT BRIEF — why the hosted test app cannot come to the front, and what would let it

Her words: "I also don't know why the test app can't be brought to the front - maybe we should fix that."

**You investigate; you build no fix.** Nothing you write to source, tests, schemes or tools is committed — instruments live under ignored paths and in DerivedData. Your one committed artifact is `notes/plans/vx-1233/inv-front.md`, committed by path from `~/dev/variorum-vx-1233`. Your build tree is a detached worktree you create, `~/dev/variorum-vx-1233-front` (`git -C ~/dev/variorum worktree add --detach ~/dev/variorum-vx-1233-front origin/main`); other investigators' trees are theirs — never build in them.

**What is on record (pointers, to verify, not to trust):**
- `App/Variorum/VariorumTests/WindowsTests.swift` (its measured host facts near the top): in the test host `NSApp.isActive` is false and no window becomes key by itself — measured on macOS 26.5.2, not re-measured on 27.
- VX-1151's run: a hosted pin of a page move passed at 7 pt while the live Debug app moved about 175 pt, and only a DEBUG-logged live trace on the Debug app found the double move. dec3's process note says the test host "runs inactive with no key window and cannot be activated". Find what was actually tried, and how, in `notes/plans/vx-1151-execution-plan.md` on the branch `vx-1151-lanes-colour-polish` (read it with `git show origin/vx-1151-lanes-colour-polish:notes/plans/vx-1151-execution-plan.md`; the worktree `~/dev/variorum-vx-1151` is READ ONLY) — the W-3 walk row and its live trace.
- VX-984's unit 4 (`notes/plans/fixes/vx-984-test-hygiene-flakes.md`, UNIT 4 RECORD): its probe logged `isKeyWindow`, `NSApp.keyWindow` and `NSApp.isActive` per turn and ran a "key steal" forcing; C5 there names the question. The find board's Esc pin (VX-701, INV-701's unit — do not redo it) fails when a SwiftUI field's focus request never lands.
- The walk kit activates the dev-store Debug app from outside with System Events (`Tools/WalkKit/keys.sh`, `click.sh`: `set frontmost of (first application process whose unix id is <pid>) to true`), and that works for the Debug app in walks. VX-531 (Canceled, not reproduced) once saw the Ambient app's activation "declined" when raised from a background shell.
- Hosted runs are launched by `xcodebuild` from a terminal session inside tmux on this Mac; the author is usually remote, so no user input precedes the launch.

**Answer these, each claim labelled TRACED (in code), MEASURED (in a run you name) or a READING:**
1. What state the test host is actually in during a hosted run on macOS 27 — its activation policy, `NSApp.isActive`, its key and main windows, the frontmost process — and WHY: what in the app's launch path, the test bundle's injection, the scheme, or macOS's activation rules for a process the user did not bring forward puts it there. One Sonnet subagent, read-only, may fetch EXTERNAL facts (Apple's documentation on activation since macOS 14, XCTest host launch behaviour).
2. What could make it active with a key window, as candidates to try in one short window, cheapest first: in-process requests (`NSApp.activate`, `NSRunningApplication.current.activate`, an activation-policy change first, `makeKeyAndOrderFront` after activation); the out-of-process road the walk kit already uses (System Events `set frontmost` on the host's pid); a launch-side setting. For each, what you would measure after it: `isActive`, `keyWindow`, the frontmost pid, and whether a SwiftUI text field's focus request then lands.
3. What it would cost: which suites assume the inactive host (search for pins of that fact and for harness code that works around it), what an active test host does to the author's keyboard focus when she is at the machine (the walk guard's author check exists for that reason), and what it does to the pointer-injection suites.
4. The options for her, with what each buys: for example, the stage road bringing the host forward once per run from outside; a helper that focus-dependent pins call; leaving the host as it is and keeping live walks for focus-dependent behaviour. Do not choose for her; say what the evidence supports.

**Step 1 (headless, start now):** the reading and the trace for questions 1 and 3; a throwaway probe suite for question 2's candidates (under the ignored `App/Variorum/VariorumTests/scratchpad/` of YOUR build tree) with its products built by `build-for-testing`.
**Step 2:** the WINDOW PLAN in your findings file — each leg, its command, its predicted reading named before it runs. You run nothing hosted until the orchestrator's GO.

**Return** when step 1 is written and the probe's products are built.

### INV-701-READ BRIEF — read the window's logs: what takes the keyboard, on which trees, and what a fix would be

**You read and write findings; you run nothing hosted and build nothing.** A fresh reader, because the first investigator's session ended past the context line. Your one committed artifact is a new section at the end of `notes/plans/vx-1233/inv-vx-701.md` ("9. THE WINDOW, READ"), committed by path from `~/dev/variorum-vx-1233`, pushed; LIVE STATUS lines at the section's top.

**Required reading, yourself:** CLAUDE.md and the canon it loads · this record's KICKOFF, THE INVESTIGATION (the question as she asked it; the orchestrator's readings; THE WINDOW's table) and ENVIRONMENT TRAPS · `notes/plans/vx-1233/inv-vx-701.md` whole (its §4 leads, §6 the instrument's line formats, §7 the legs' predictions) · `notes/TEXTKIT2_NOTES.md` §0, §3's 27.0 findings, §4 · in `notes/plans/fixes/vx-984-test-hygiene-flakes.md`, UNIT 4 RECORD's focus road, "who else moves the keyboard" (C1–C5) and the hypotheses H1–H4 · the product files those name, READ ONLY (`TakesFindController`, `TakesFindBar`, `PaneSurface`'s keyboard claims, the Takes article's landing — `TakesArticleScroll` and its landing story).

**The logs** (the session's scratch, not the repo — the orchestrator gives you the folder's path; each leg has `<leg>.log`, `.done`, `.meta`, `.focus.log`): `701-A`, `701-B`, `701-C`, `701-D` on main's code; `701-B-<tree>-<round>` for `pre` (`ea1651659`, before VX-982), `at982` (`12ab7cea2`), `at1168` (`b4fb8cafc`) and `main`, two rounds each; later `701-E` (the instrumented whole target) if it has run. The probe's lines start `VX701|`.

**Answer, each claim labelled TRACED (in code), MEASURED (in a named leg's log) or a READING:**
1. In every STARVED case: the road, hop by hop. Did the field editor ever become first responder? Who held or took the keyboard, by which call (the log carries the caller's stack), and which product line is that? Which of H1–H4 is it, or none?
2. The same forcing on the four trees: the count of STARVED against HELD per tree, and whether the road differs between trees. State plainly what it says about her question — did VX-982's diff create or change this mechanism — and what it cannot say.
3. What decides whether the pin's own `open()` falls before or after the landing's second correction: the hop times in the control cases' landing stories, per tree. Does any tree move the second correction earlier or later relative to the mount?
4. Leg D's other red (`TakesExpansionMemoryTests`, the margin-grid case, a landing correction that was not expected): the same family or not, from its log lines.
5. Can her hands reach this in the real app (⌘F as Takes opens, or any other door that opens the find bar inside a landing)? What would she see?
6. The fix's shapes, NOT built: what a test-side fix would be (and what it would stop pinning), what a product-side fix would be (it sits on the editor seam: hers to rule, Fable to review), and what a pin that reds on today's code looks like now that a forcing exists.

**Return** with the section written and pushed, and a final message: the road in three sentences; the per-tree counts; the answer to her question with its evidence class; the fix's shapes; what you did not verify. Watch your context: past about 400k tokens, write what you have and return.

### INV-1225 BRIEF — which merge put the tag field's match list under the page (a live walk across builds)

Her words: "that looks like a bug - ican't see the tag fill in options", and, with a screenshot of her Air's released 1.6 drawing the list over the page: "this is what it looks like right now, where it looks good". VX-1225 is a regression since 1.6 (published 2026-11-29). This unit names the merge.

**You walk and write findings; you fix nothing and change no tracked file.** Your one committed artifact is `notes/plans/vx-1233/inv-vx-1225.md`, committed by path from `~/dev/variorum-vx-1233` and pushed (`git pull --no-rebase` first; never `git add -A`).

**The stage is held for you:** the orchestrator holds claim `vx-1233` and gives you the GO for this walk in its spawn message; you do not claim or release. Read `Tools/WalkKit/README.md` whole first and drive only with its helpers (`click.sh`, `keys.sh`, the capture helper, `guard.sh`): the author guard before every act, the dev-store Debug build only, zero Variorum instances between launches (quit YOUR instance by its pid's own road, never by pattern), captures into a folder ending `-screens` under this worktree's ignored build folder. Never her installed app, never Settings ▸ Protection, never the "record the twelve words" card.

**The builds already made** (each a Debug app at `<tree>/App/Variorum/DerivedData/<tag>/Build/Products/Debug/Variorum.app`): the tree before VX-982 (`~/dev/variorum-vx-1233-701pre`, tag `vx1233-701pre`, `ea1651659`) · with VX-982 (`~/dev/variorum-vx-1233-701at982`, `vx1233-701at982`, `12ab7cea2`) · with VX-1168 (`~/dev/variorum-vx-1233-701at1168`, `vx1233-701at1168`, `b4fb8cafc`) · main before VX-1151 (`~/dev/variorum-vx-1233`, `vx1233-701main`, `81406a289`) · VX-1151's (`~/dev/variorum-vx-1151`, `vx1151walk`, now main's code).

**The check, per build:** launch it on the dev store, open any note in Write, press the note header's "#" door, type one letter that matches a tag, capture the window, and judge: the match list drawn OVER the page (good, as her 1.6 shows) or UNDER it with only its top edge showing (the bug). Quit, confirm zero instances, next build.

**The bisect:** start with the oldest build made. If it is already broken, go earlier by building older merge commits yourself, headless (`xcodebuild build`, scheme `Variorum`, `platform=macOS`, configuration `Debug`, its own `-derivedDataPath DerivedData/vx1233-1225-<sha>` in a detached worktree `~/dev/variorum-vx-1233-1225`), walking back through main's merge commits toward 1.6 — **but never launch a build older than VX-1085's merge on the dev store** (the store's schema is at that run's version; an older build must not open it). VX-1085's merge is the first after 1.6, so that bound still names the merge. No build runs while a walk is on screen.

**Then, read-only:** in the merge you name, the hunk most likely responsible (the list is meant to hang over the page by the masthead's z-order — `Core/Views/TagInlineField.swift` and its hosts), as a READING unless the diff makes it certain.

**Return** with the findings file pushed and a final message: the first bad build and the last good one, by merge; the likely hunk and how sure; every folder you created; what you did not verify.

### ENVIRONMENT TRAPS (binding; every brief carries this section)

- Work only in the trees your brief names. Never touch `~/dev/variorum` (main's checkout) or `~/dev/variorum-vm-271`. `~/dev/variorum-vx-1151` is READ ONLY (its gate evidence); never build, run or write there.
- Instance checks: `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`, discriminated by PATH (the test host matches mid-run). Never quit or kill a real-store instance. No Release build, nothing into `/Applications`. Never put the literal path of the installed app's executable folder in a command line — write it with a bracket, `/Applications/[V]ariorum.app/Contents/MacOS`.
- Headless work needs no stage and runs freely: `swift build` / `swift test` on the package (a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`), and `xcodebuild build` / `build-for-testing` from `App/Variorum/` (scheme `Variorum`, destination `platform=macOS`, configuration exactly `Debug`; `-derivedDataPath DerivedData/vx1233-<tag>` — gitignored). NEVER add a custom build configuration.
- **EVERY `xcodebuild test` / `test-without-building` run and anything on screen needs a HELD stage claim, and the claim comes only through the orchestrator** (claim name `vx-1233`; no coordinator runs this bout). An investigator never claims and never runs a hosted test until the orchestrator's message carries the GO. It prepares a WINDOW PLAN and ends its turn; the orchestrator resumes it inside the window.
- No machine-wide load generator (`yes` or the like). A backlog or contention forced inside one test process is the instrument. Every timing recorded carries `uptime`'s load and what else was running.
- Hosted tests: suite-level `-only-testing` with TYPE names (never file names — a wrong name runs 0 tests silently; a nested suite is named by its PARENT), the list a zsh ARRAY; every run through `Tools/assert-tests-ran` with its result bundle; read the `skipped:` lines; "Executed 0" is no verdict; "Restarting after unexpected exit" means a missing verdict; count the names against the suites executed. zsh `pipestatus` for piped exits.
- Waiting: synchronous foreground waits only. Start a long run in its own session (perl `POSIX::setsid`) and poll its log in separate short calls, each well under three minutes; never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on. A build or test is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- A whole-suite run gets a watchdog you own: a run at 0% CPU for three minutes is `sample`d into your scratchpad, the stack goes in the findings file, and ONLY your own PID is stopped.
- The resiliency protocol binds: commit your findings file per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commit, never bypassed); LIVE STATUS lines at the top of the findings file from its FIRST commit; every unverified claim marked PENDING. Never `git add -A`; add by path. Never rewrite pushed history. No attribution trailer on any commit. Commit messages say `Part of VX-1233` and what the piece found.
- The repo is PUBLIC: every commit message and note is public copy — no personal identifiers, no absolute home paths (write `~/…`), no session scratch paths in tracked files.
- **You change no tracked source or test file.** A probe is a throwaway file under an ignored path, in the build tree only; `git status --porcelain` stays empty except for your findings file. STOP-AND-RETURN before anything else.
- Do NOT write to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md` or Linear — findings come back in your file; the orchestrator files tickets.
- No subagents, except at most one Sonnet subagent (`model: "sonnet"`), read-only, for an EXTERNAL fact. Repo reading is never delegated.

## LIVE STATUS

| # | Item | State |
|---|---|---|
| 1 | Bout start: both repos pulled, the board snapshot committed and pushed | DONE |
| 2 | VX-1233 minted; worktree, branch and in-flight row | DONE |
| 3 | INV-701 (static trace, then its window plan) | THE WINDOW RUNNING — leg B reproduced the failure by forcing (THE WINDOW) |
| 4 | INV-746 (static trace, then its window plan) | STATIC TRACE RETURNED; its hosted legs wait for the stage (after her look) |
| 5 | INV-FRONT (the test app's activation) | RETURNED — the cause measured in the system log; its probe legs wait for the stage |
| 6 | The handoffs' ledger — every open item, owned | WRITTEN; batch 1 ruled (R-1233-1…4) |
| 7 | The Debug app dressed for her look (PR #60's branch on the dev store) | UP on the Pro's screen since 20:13, the dressing seen; the stage held under claim `vx-1233` |
| 8 | The docs reconciliation plan | INPUTS GATHERED, a draft shape written; her decisions owed |
| 9 | Handoff handling as a skill — the ticket, the procedure | VX-1234 filed; the procedure written at the close |
