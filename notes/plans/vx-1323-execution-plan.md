# VX-1323 — the tag-delete build: execution plan and record

**STATUS: OPEN 2026-12-13 — kicked off by her message (section 2), started by the coordinator dec11 once the tag fold had merged (PR #80). Preflight done, the design written, batch 1 briefed; no code yet.**

Ticket: VX-1323 (the umbrella; its sub-issues are the members) · Branch: `vx-1323-tag-delete` · Worktree: `~/dev/variorum-vx-1323` (the Pro) · Shape: `/architect-phase`.

Her rulings this run builds: `notes/plans/vx-1186/design-sitting.md` (R-1186-1, -4, -5, -6, -7, -8, and her two confirmations after round 2). The design: `notes/plans/vx-1323/design.md`. The background: `notes/plans/vx-1278/memo-tag-delete.md` with its trace table in `notes/plans/vx-1278/record.md`.

## FOR A LATER READER

*(Kept current while the run is open; rewritten from the settled facts at the close.)*

**What this run is.** A deleted tag takes what can never match again with it, and what is left says so. Her own delete removes a lane or a gathering whose rule can never match again (a gathering to the Trash) and the tag's entry in a book's tagging list, the confirm lists them, and one Undo Delete Tag puts all of it back while the app is open. A rule that still works is never edited; nothing is ever widened; nothing is removed by a deletion that arrives by sync. What is left over (by sync, or from an older build) shows the name the tag had and says why, with its own way out. Delete Unused Tags never offers a tag that anything names. No AI road deletes a tag.

**Where things stand.** Section 7 (LIVE STATUS) is the resume point. The design's decisions are D-1 … D-8 in `notes/plans/vx-1323/design.md`; its PROVISIONAL calls and every sentence the app says are listed for her in section 9 here and in the design's section 11.

**Not this run's, and kept possible:** Put back after the session (VX-238) and the view of everything that references a tag (VX-1322).

## 1. The roster (the Linear sub-issue listing, read 2026-12-13 at kickoff; the listing is the roster)

| Ticket | What | Built by |
|---|---|---|
| VX-1277 | a tag that a lane or a rule still names is not "unused": Delete Unused Tags never offers it (R-1233-17, widened by R-1186-5) | batch 1 |
| VX-1326 | deleting a tag removes the lanes and gatherings that can never match again; the confirm lists them and one undo puts them back, on the Mac and the phone (R-1186-1, R-1186-7) | batch 2 (the act and its undo) and batch 3 (the two doors) |
| VX-1327 | what a deleted tag leaves says so: the name it had, the empty lane or gathering saying why with its own Remove, the stopped book (R-1186-1, -4, -6) | batch 4 (the faces) and batch 5 (what an AI client is told) |
| VX-1294 | binding a gathering whose unnamed lane has lost its tag makes a chapter named "(deleted tag)" | batch 4, its confirm pin first |
| VX-1295 | a rule made only of deleted tags still promises "new matches keep joining", and reads as collecting to an AI client | batch 1 (the one predicate), batch 4 (the doors), batch 5 (the wire), its confirm pin first |
| VX-1328 | MCPSpec: no AI road deletes a tag (R-1186-8) | batch 5 and the closeout's canon lines |

The roster is listed again from Linear before the ladder.

## 2. The kickoff (2026-12-13; her words, verbatim)

> /architect-phase VX-1323
>
> The tag-delete build: a deleted tag takes what can never match again with it, and what is left says so. Read first: `notes/plans/vx-1186/design-sitting.md`, whole (my rulings; nothing in it is asked again); the tag fold's record, its FOR A LATER READER (how to tell a tag that sync retired from one I deleted); `notes/plans/vx-1278/memo-tag-delete.md`, whole, with the trace table in `notes/plans/vx-1278/record.md`; `notes/OperationContracts.md` in full; SurfaceContracts' sections for tags, lanes, gatherings and books; MCPSpec in full before any line about what an AI client is told. The members are VX-1323's sub-issues.
>
> What is ruled: R-1186-1, -4, -5, -6, -7 and -8, and my two confirmations after round 2. The rule under all of it: the app never edits the inside of a rule and never widens one; my own delete removes a whole lane or gathering whose rule can never match again, and only on the device that deletes. A leftover can still arrive by sync or from an older build, and it must read honestly. The exact sentences of the confirm and of each leftover are PROVISIONAL: build them plainly, and list every one for me with its place.
>
> Later, and not this run's: Put back after the session (VX-238) and the view of everything that references a tag (VX-1322). Build nothing that makes either impossible.
>
> This touches no `Sync/` line. The phone's delete changes through the shared code: say what the phone owes in the MOBILE PARITY line. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. The stage coordinator is dec11, a session on this Mac: announce yourself to it and take every stage act and your merge through it. If I am away, do not wait for me: what needs me is held and bundled while the rest continues; what I should try with my own hands goes onto VX-1286.

**The cast (CLAUDE.md's standing default, confirmed by the kickoff):** Fable orchestrates; `opus-implementer` builds, one batch a session; `opus-reviewer` cold-reviews; no Fable review round.

**The preflight (read by the orchestrator, 2026-12-13):** CLAUDE.md and the loaded canon · the master plan's in-flight table · the board snapshot · QUESTIONS' latest bundles (#294 to #298) and the tag entries · `notes/plans/vx-1186/design-sitting.md` whole · the fold's record, FOR A LATER READER with its paragraph for this run · the memo whole and the trace table · `notes/OperationContracts.md` in full · SurfaceContracts: The app's sidebar and Settings ▸ Tags, a tag's colour, the phone's Settings, the confirmation-consistency principle, the quick note; The Bookcase and books from the Bookcase to Pinned notes · `notes/MCPSpec.md` in full · the resiliency protocol, the sizing guidance, the known-flakes list, the workflow transition · the tickets, each member in full.

**The fence (agreed with dec11 at the announce; amended here when it changes):** this run owns the tag operations and their undo (`Operations+Tag.swift`), `Queries/UnusedTagQueries.swift` and the new reads beside it, the new pure functions in `Domain/RuleGrammar.swift`, the delete confirm's shared copy (`Shared/TagDeletionCopy.swift`), the sweep sheet's copy (`Features/Settings/TagManagerCopy.swift`) and the two delete doors. `BookSettingsSheet.lanesSection` and `Features/Readings/RuleEditor.swift` are VX-1232's until VX-1335 merges; the lanes' and gatherings' faces and book pages are VX-1232's while it is open. Batch 4 starts only after VX-1232 has merged, on a branch that has merged main in. A line this run needs earlier in another effort's file is asked through dec11 first.

**The stage protocol (dec11's, 2026-12-13; the orchestrator's to run, never an implementer's):** REQUEST early (what, minutes, claim name `vx-1323`); READY is a separate ping once built and able to start now; GO comes only from dec11 with the exact claim line, and a free stage is never an invitation; RELEASE, then one line per leg: the run's own result line quoted, executed against expected, every failing test by name, any new `.ips`. Every `xcodebuild test`, simulator boot, Debug launch, pointer, key or capture act needs a claim; outside one no walk helper runs, not even as a rehearsal. A QUIET arrives as its own message with a start time and binds implementers and reviewers through the flag file (section 5); an answer to a QUIET call is read from `pgrep`, with PIDs. The dev store stays signed out, never Resume Sync; walks run only on builds that contain the fold. The whole-Mac gate runs under `Tools/active-host` while she is away, the whole phone on the iPhone 17 Pro simulator dec11 names (never erased), the core headless at width 24; her gate rule and `notes/KnownFlakes.md` bind. Known before the gate: `TakesFindBoardTests.commandFRightAfterTheLandingsSecondCorrectionMisroutesTheFieldsFocus` fails on main tonight ("Known issue was not recorded"); VX-1170's branch cures it and should be on main first; if it is not, it goes to dec11.

**Riders offered, none built without her word (CLAUDE.md's rider rule):** VX-1355 (small faces that still treat a tag sync retired as second-class: the same files as batch 4) is the one natural rider; VX-1344 (the dangling-wing `tagIsLive` callers) touches the same reads. Both are held in section 9.

## 3. The batches (strictly sequential; one agent at a time; a fresh `opus-implementer` per batch)

| # | Unit | Its evidence |
|---|---|---|
| 1 | **The reads and the sweep's rule.** The pure "can never match again" and its honest twin (design D-1); what names a tag (D-2); "unused" by R-1186-5, the sweep's write re-checking it, the sheet's lane lines retired (D-6, VX-1277); VX-1295's confirm pin | the pure suite with its randomized oracle against a truth table; the references' state-transition suite; the sweep's pins red on old by behavioural revert; the whole core package; the hosted Settings ▸ Tags suites |
| 2 | **The delete and its undo.** The plan read (D-3), the act that never removes more than its confirm listed (D-4), one undo and its redo (D-5), the fold's three cautions | the state-transition suite; a headless soak (a random wing of rules, lanes, tagging lists and folds: delete then undo leaves the rows as they were; redo removes the same again); the whole core package |
| 3 | **The two doors.** The Mac's confirm that lists what will go, on both of its delete doors, and what the act says afterwards; the phone's confirm in shorter words through the shared copy (R-1186-7) | copy pins; the hosted Mac and phone suites; the orchestrator's walk in the Debug app on the dev store, which also walks batch 1's sweep |
| 4 | **The leftover's honest reading** (D-7): the name it had at every site (the sweep table), the dead gathering's page and the dead lane saying why with their own way out, the stopped book, the corrected bind, spawn and collect sentences, VX-1294's chapter name. Starts only after VX-1232 has merged | the sweep table, every row FIXED with a named pin or SAFE with its reason; the hosted suites; the orchestrator's walk over a dev store holding real leftovers |
| 5 | **The AI door** (D-8): a deleted tag's term read and taken back, `collecting`, the pin that no tool deletes a tag, the description's words | the wire suites with the two-store catalog; the whole core package |
| L | The ladder over the whole diff (`notes/REVIEW_PROMPT.md` verbatim, a fresh `opus-reviewer` per round, up to five rounds) | findings and dispositions repo-first |
| C | Closeout: canon in the two-file shape, the final comment pass, the gate through dec11, the PR | the gate's own result lines |

**Sizing, said plainly for her:** five ordinary acceptance units under one theme, none of them phase-sized (no new mode or board, no schema, no lockstep event), one unit per implementer session. Inside the guidance; nothing is split.

## 4. Owed at the close (beyond CLAUDE.md's standing ritual)

- Every sentence the app says, with its place, listed for her (the design's section 11, carried into the handoff), and every PROVISIONAL call with its alternative (section 9).
- Canon, each line in place with one pointer: OperationContracts' `deleteTag` and `deleteUnusedTags` entries and the structural-undo paragraph's `deleteTag` sentence; AppSpec §9's two one-liners and §12's MCP rules (the twin of MCPSpec's new line); SurfaceContracts' Settings ▸ Tags line, the book settings sheet, Lanes in a gathering and the empty states; MCPSpec (no AI road deletes a tag; the deleted term's reading). The dated entry and the narrative in `notes/AppSpecRecord.md`.
- The MOBILE PARITY line: what the phone's delete now does through the shared code, and what the phone still owes (a `notes/MobileSoul.md` ledger row).
- The retired mechanism's comment grep: the sweep sheet's lane lines (VX-1157's vocabulary).
- The residual tickets: her delete losing to a fold (design section 10) and anything the batches stop on, seated under a residual umbrella.
- Anything for her own hands onto VX-1286.

## 5. Environment traps (binding; every batch brief carries this section verbatim)

- Work ONLY in `~/dev/variorum-vx-1323` on branch `vx-1323-tag-delete`. Never switch `~/dev/variorum` off `main`; never commit from it.
- **The QUIET flag.** The coordinator dec11 can call QUIET on this Mac: while it holds, no new `swift build`, `swift test` or `xcodebuild` starts from this run; a build already running finishes and is never frozen with a signal. Immediately before starting ANY build or test, check for the file `App/Variorum/DerivedData/vx1323-QUIET` in this worktree; if it exists, do not start, whatever the last message said. The orchestrator writes it when a QUIET is called and removes it at the lift; an implementer or reviewer never creates, edits or deletes it. While it stands, read, trace and write; where only builds remain, wait on it in the foreground (`until [ ! -f App/Variorum/DerivedData/vx1323-QUIET ]; do sleep 20; done`, repeated past the Bash timeout), and after three such waits with nothing else to do, commit, say so in the record and end your turn.
- Headless `swift build` / `swift test` on the core package never needs the stage; a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`. EVERY `xcodebuild test` run and anything on screen needs a HELD stage claim: the ORCHESTRATOR requests it from dec11 (claim `vx-1323`). An implementer never claims the stage itself; it ends its turn with the hosted runs listed as OWED and the exact `-only-testing` type list. `xcodebuild build-for-testing` compiles without the runner and needs no stage, but still waits for builds to be open.
- Mac tests from `App/Variorum/`: `xcodebuild -scheme Variorum -destination 'platform=macOS'` with suite-level `-only-testing` (TYPE names, since a file can hold several types and a parameterized pin cannot be picked by its function name, as a zsh ARRAY); confirm the "Test run with N tests" line; "Executed 0" and "0 tests in 1 suite" are no verdict; "Restarting after unexpected exit" means a missing verdict. `-only-testing` drops a file name or a nested suite silently: count the names asked against the suites started. Never add a custom build configuration. zsh `pipestatus`.
- A red-on-old revert that needs its own build product gets a fresh DerivedData folder of its own, deleted once read (five efforts share this disk).
- A copy-touching window adds the vocabulary pins to its type list (`DeadVocabularyTests` and the wording sweeps), and new strings in folders those pins do not scan (`Sources/VariorumMCP`) are checked against the banned list by hand.
- Instance checks use the bracket form so the pattern cannot match itself: `pgrep -fl '[V]ariorum.app/Contents/MacOS'`, and discriminate by PATH (the test host matches mid-run). A real-store instance (`/Applications/Variorum.app`) is never quit or killed. No Release build and no `/Applications` act in this run.
- A build is stopped only by the PID your own command started; never `pkill` or `killall` by pattern.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commits, never bypassed); the batch record's LIVE STATUS written at the START and flipped in the same commit as each piece; unverified claims marked PENDING; synchronous foreground waits only (poll a log with a `grep -q … && break; sleep 5` loop; never end a turn waiting on a background run); never spawn subagents except ONE Sonnet at a time for external facts, read-only; commit before any behavioural revert, announce the revert in the record first, restore with `git restore --staged --worktree <file>` and verify by `git diff`.
- A hosted pin's red-on-old is a BEHAVIOURAL revert when the pin compiles against new API: empty the mechanism and keep the API; a whole-file revert breaks the test target's compile.
- Other sessions share this machine and other worktrees share this repository: stage and commit by explicit path only, never `git add -A` or `git commit -a`.
- Commits: no attribution trailer of any kind; messages say `Part of VX-<member>`. The repo is PUBLIC: every commit message and note is public copy; placeholder vocabulary for identifiers.
- **No `Sync/` line, no custody or keychain code, no schema or migration, no editor-seam file.** If the work reaches one, STOP and report.
- The dev store (`io.lduarte.Variorum.debug`) is the only store any walk or test touches; `mcp__variorum__*` tools reach her REAL app and are never called.
- A fix needs a self-traced concrete mechanism; every bug-class fix lands with a red-on-old pin verified by behavioural revert; a pin green on both sides exposes the finding as hollow: record it, do not fix it. Ambiguity that does not gate the core: build the most spec-defensible option, mark it PROVISIONAL (ids `P-1323-B<n>-<k>`) with the alternatives beside it. Ambiguity that gates the core: STOP and report.
- **Every sentence the app says is PROVISIONAL and is entered, as built and with its place, in the table of `notes/plans/vx-1323/design.md` section 11, in the same commit that adds or changes it.** Rendered text is sentence case and plain.
- Comments in code follow CLAUDE.md's comment rule (what is true now and why, at most one pointer; no dates, none of her words, no round or batch ids, no tombstones for deleted code).
- Out of this run's hands, STOP if reached: Put back after the session (VX-238), the view of what references a tag (VX-1322), any tag-delete tool on the AI door, a face another open effort of the wave owns (section 2's fence).

## 6. Binding principles — the 13b constitution, P-1…P-9 (copied byte-verbatim from the `/architect-phase` skill; binding in every batch, with the skill's applying notes)

- **P-1 — One capability registry.** Every user-facing act is declared
  exactly once: verb, scope (block/take/post/book), per-mode availability
  rule, its doors (menu / context / bar / shortcut / palette), and its
  refusal copy. Surfaces render their doors FROM the registry; gating is
  data, never per-view if-statements. A registry-walk test asserts every
  declared door exists and every rendered door is declared. This kills the
  D3/D4 class structurally — the capability matrix stays green by
  construction instead of by audit.
- **P-2 — Fire-and-DO (R115).** A rendered door either performs the act —
  including any mode-switch choreography, done visibly for the user — or
  delivers the operations layer's real refusal. A door that can never act in
  its context isn't rendered. Lecture-and-redirect is retired.
- **P-3 — One text surface, one liveness authority.** ONE TK2 surface
  component (live + read modes; one measurement brain — the width-gated
  remeasure; the shared canary) that every pane composes; the live editor
  core's identity machinery (`BlockRangeIndex`, crystallization) becomes its
  live mode, not a sibling implementation. "What text does this pane show,
  and is it live" is answered by ONE pure, unit-tested authority
  (`PaneTextAuthority`); views never re-derive it. Its invariants stated as
  code: exactly one live pane; the live pane is buffer-authoritative; read
  panes are projection-authoritative once caught up.
- **P-4 — Broadcasts carry signals, never decisions.** NotificationCenter
  may announce that something happened (mode changed, post opened); no
  listener derives business state or availability from a broadcast, and no
  flow's correctness depends on broadcast ordering. Cross-feature flows
  route through composition. (Stage 0's survey enumerates today's
  notification bus; Stage 1 disciplines it.)
- **P-5 — The friction doctrine (R116).** Repeated pushback against a rule
  marks an under-architected feature. The response is never another patch:
  write the feature's DESIGN MEMO — intended behavior whole, edge cases
  enumerated on paper, refusal wordings, undo story — get the author's
  rulings on the product-flavored edges, then build to the memo. Happy path
  ships first, but the edges are *decided at design time*, not discovered by
  the author. First two memos owed: **merge** and **the W ceremony**.
- **P-6 — The tutorial is the executable spec (R113).** The guided tutorial
  flow is the contract for every happy path. It stays green — automated
  where the harness allows, screenshot-walked otherwise — and any change
  that breaks a tutorial step is a regression by definition.
- **P-7 — Find bugs before she does.** Every layer keeps a proactive
  harness: the ops-layer soaks (exist), the board/view-model invariant soak
  (Stage 1), the registry walk (P-1), the per-batch scripted screenshot
  walkthrough. Red-on-old stays absolute: no bug-class fix without a pin
  that fails on the pre-fix code.
- **P-8 — Standing law, consolidated.** P1–P3 performance invariants bind
  the rebuilt layer exactly as they bind the substrate (invalidation ∝
  realized rows; one live editor; virtualized long views). Overlays, never
  rendering attributes. Chrome `fixedSize` texts always carry a `lineLimit`
  (the b6dae25 class). `Theme/VoiceControls.swift` is THE chrome vocabulary.
  Complexity lives in the store; restraint lives in the UI.
- **P-9 — No god objects in the frontend either.** A view model mixing
  board layout, text authority, and gesture routing splits by concern
  (`TakesViewModel` at 890 lines is the standing counterexample). Same
  hygiene rule as the substrate, applied where it was being waived.

**This run adds:** her rule (the design's section 1) binds every batch above any convenience: no write changes a term inside a stored rule, and nothing is removed by anything but her own delete on the device where she makes it. P-1 and P-2 bind the doors this run touches: the delete door's confirm and the leftover's own ways out are the registry's existing acts (Delete Tag…, Delete Gathering…, Remove Lane), drawn where the design says, never a second routing. P-7 is the spine of batches 1 and 2: the randomized oracle and the soak are written with the mechanism and the build lands only behind them. A class fixed here that recurs adjacent gets its sweep table (batch 4's is the first).

## 7. LIVE STATUS and ledger

| # | Item | Status |
|---|---|---|
| 1 | Workspace seated: branch, worktree, the in-flight row on main (`41356184a`), VX-1323 In Progress | DONE 2026-12-13 |
| 2 | Preflight reading (section 2's list) | DONE |
| 3 | The design (`notes/plans/vx-1323/design.md`, D-1 … D-8, six PROVISIONAL calls) | DONE |
| 4 | Announce to dec11: branch, worktree, surfaces, files, the stage acts foreseen | DONE — seated by dec11; `Domain/RuleGrammar.swift` and the rule-reading queries are free (the fold is closed); batch 4 waits for VX-1232's merge, whose SHA dec11 sends; the stage protocol recorded under section 2 |
| 5 | Batch 1 — the reads and the sweep's rule | BUILT and verified by the orchestrator (`da6bac546`; core whole: "Test run with 4755 tests in 666 suites passed after 136.971 seconds with 15 known issues."); two corrections ruled (A-1323-1, A-1323-2) and riding batch 2; the hosted window (16 types) REQUESTED of dec11, PENDING |
| 6 | Batch 2 — the delete and its undo (brief: `notes/plans/vx-1323/batch-2-brief.md`) | SPAWNED 2026-12-13 after batch 1's report |
| 7 | Batch 3 — the two doors | NOT STARTED |
| 8 | Batch 4 — the leftover's honest reading (after VX-1232's merge) | NOT STARTED |
| 9 | Batch 5 — the AI door | NOT STARTED |
| 10 | The ladder | NOT STARTED |
| 11 | Closeout | NOT STARTED |

## 8. Batch briefs and records

### BATCH 1 — the reads and the sweep's rule (a fresh `opus-implementer`)

**You build:** design D-1 (both pure functions), D-2 (the references read) and D-6 (the sweep's rule), and VX-1295's confirm pin. Members: VX-1277 whole; VX-1295's domain half.

**Read first, in this order:** this plan's sections 2, 5 and 6 and this brief · `notes/plans/vx-1323/design.md` whole · `notes/plans/vx-1186/design-sitting.md`, its FOR A LATER READER through "What follows from them" · `notes/plans/vx-1186-execution-plan.md`, FOR A LATER READER only (the paragraph "FOR VX-1323") · `notes/OperationContracts.md` in full (you touch `Operations/`) · SurfaceContracts, The app's sidebar bullet (Settings ▸ Tags) · `notes/SessionResiliencyProtocol.md`, the implementer's protocol. The memo (`notes/plans/vx-1278/memo-tag-delete.md`) is background for what happens today.

**The pieces, each its own commit, pushed:**

1. **`RuleGrammar.canNeverMatch` and `RuleGrammar.collects`** (design D-1), pure, in `Sources/VariorumCore/Domain/RuleGrammar.swift`, with a Swift Testing suite: the sitting's table (`walk`; `garden and walk`; `garden or walk`; `garden and not walk`; `not walk`), the dead term `""`, the star and the legacy terms as free terms, nested groups such as `(walk or garden) and not garden`, the twelve-term bound on both sides, and a RANDOMIZED ORACLE: random small rule trees over a handful of terms, each answer compared with a plain truth table written independently in the test. `hearsApplyingActs` keeps its behaviour for intake's callers; correct its doc comment in place. Add VX-1295's confirm pin: a rule whose only tag is dead does not collect; `garden and walk` with walk dead does not collect; `walk or star` with walk dead does.
2. **`Queries.tagReferences`** (design D-2), in a new file beside `UnusedTagQueries.swift`. State-transition tests for each of the four places (rule, a lane's rule, the tagging list, the stored group-by) across: a live reading, a finished one, an archived one, one in the Trash that could come back, one in the Trash past its window or with a purge intent (not counted), a reference to a copy a fold retired (counted as its survivor's), a tag under the asked tag, another wing's reading (not counted) and a dangling wing (Home's). Trace the Trash predicate to `Queries.isTrashRow(book:)` and use its own rule; do not write a second one.
3. **The sweep's rule** (design D-6): `Queries.unusedTags`, `deleteUnusedTags`'s in-write re-check and `unusedTagRegions` read the references too. Pins, each red on old by behavioural revert: a tag named only by an empty lane, by a gathering's rule, by a book's collecting rule, by a tagging list, by a stored group-by, by a finished, an archived and a Trash-revivable reading, and through a retired copy, is NOT listed; a stale sheet that confirms such a tag deletes nothing of it; a tag nothing wears or names is still listed and deleted; the listing wakes when a rule or a lanes value changes and does not wake on an autosave.
4. **The sheet's lane lines retire** (VX-1157): `Queries.laneTagUses`, `TagManagerCopy.laneLines` and their callers in `Features/Settings/AppSettingsView.swift`, with their tests, and a repo-wide grep of that vocabulary in comments. If the door's or the sheet's remaining words say or imply "nothing wears it" as the whole test, propose the corrected sentence and enter it in the design's section 11.
5. **The whole core package** green (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test`), its result line quoted in your record; the hosted suites you need listed as OWED with the exact type list (the Settings ▸ Tags and tag-manager suites, the vocabulary pins).

**Not yours:** `deleteTag`'s behaviour, its confirm and its undo (batch 2 and 3); any face beyond the sweep sheet; the AI door; canon files (the closeout's). `Queries.tagSubtreeIsWorn` keeps its meaning: the AI door's `tag_unused_in_reach` reads it and must answer as today (design D-6).

**Your record:** a section "BATCH 1 RECORD" appended under this brief, with LIVE STATUS from your first commit, each piece's commit, each pin's red-on-old line, every PROVISIONAL call (`P-1323-B1-<k>`) with its alternatives, and your self-assessment against the design.

#### BATCH 1 RECORD (the implementer, `opus-implementer`, 2026-12-13)

**NOT DONE HERE (by the brief's fences):** no hosted suite was run — the 16 types listed under "The hosted window, OWED" are the orchestrator's, under a stage claim; no walk (the sweep is walked with batch 3's doors, section 3); no canon line (the closeout's: SurfaceContracts' Settings ▸ Tags line still describes VX-1157's lane sentence, and OperationContracts' `deleteUnusedTags` entry still says "unused" by wearers alone). Everything else in the brief is built, pinned and green.

**LIVE STATUS** (a fresh session with only the repo finishes the batch from here):

| # | Piece | Status |
|---|---|---|
| 1 | `RuleGrammar.canNeverMatch` + `RuleGrammar.collects` (D-1), the pure suite with its randomized oracle, VX-1295's confirm pin, `hearsApplyingActs`' doc corrected | DONE (`9f739a0af`) — `RuleCanNeverMatchTests` 7 tests green (the oracle 4 seeds × 1,500 rules); R-1 red on old |
| 2 | `Queries.tagReferences` (D-2), `Queries/TagReferenceQueries.swift`, its state-transition suite `TagReferencesTests` | DONE (`7db4385c2`) — 7 tests green; a new read, red on old by construction |
| 3 | The sweep's rule (D-6): `unusedTags`, `deleteUnusedTags`' in-write re-check, `unusedTagRegions` | DONE (`0ee513b7d`) — `UnusedTagsTests` + the new `UnusedTagsNamedTests` green filtered (30 tests across the five touched suites); R-2 and R-3 red on old. The hosted `VX1157UnusedTagLanesTests` no longer compiles at this commit (it calls `unusedTags` without `now:`, and its premise — an empty lane's tag counts unused — is retired); piece 4 retires it |
| 4 | The sheet's lane lines retire (VX-1157) + the vocabulary grep + the sweep's words | DONE (`1b799b164`) — retired: `Queries.LaneTagUse`/`laneTagUses` with `LaneTagUsesTests`; `TagManagerCopy.laneLines`/`laneLineCap`/`laneWords`; the sheet's `laneUses` and its lines and the pane's `sweepLanes`; `TagsViewModel.laneTagUses` and `unusedWingID` (its one reader was the lane read); the hosted `VX1157UnusedTagLanesTests` (its premise retired). The comment grep for the vocabulary (`VX-1157`, `LaneTagUse`, `laneTagUses`, `laneLines`, `laneLineCap`, "Also named by", "lane(s) will stay", `unusedWingID`, `sweepLanes`) is empty over `Sources`, `App`, `Tests`. The door's hover and the sheet's line said only what wears a tag: corrected and entered in design §11 (rows 1–3). The core rebuilt with it and the touched suites green: "✔ Test run with 30 tests in 6 suites passed after 0.212 seconds." (22:35 tree; with `theSubtreeDecidesTagByTag` added, "✔ Test run with 31 tests in 6 suites passed after 0.203 seconds." at 22:57); the app target builds for testing (row 5) |
| 5 | The whole core package; the hosted suites listed OWED | DONE — `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test` at `833bb3051`'s tree (code identical to the tip), 22:58–23:01, exit 0: "━ Test run with 4755 tests in 666 suites passed after 136.971 seconds with 15 known issues." (and "✔ Test run with 926 tests in 160 suites passed after 25.363 seconds."); the 15 known issues are the standing set the fold's gate recorded (VX-1334's 8, the Castle pair's 5, VX-1187's 2). `xcodebuild -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1323-b1 build-for-testing` from `App/Variorum/`, 23:01–23:05, exit 0: "** TEST BUILD SUCCEEDED **" (the app target compiles with the lane lines retired; the folder is kept for the hosted window). The OWED list is written below |

Machinery: builds were CLOSED (QUIET) at spawn; reading and tracing ran under it; the orchestrator opened builds at 22:14; QUIET again from 22:36:16; the five-suite `swift test` started 22:35:59 (allowed to finish) printed "✔ Test run with 30 tests in 6 suites passed after 0.212 seconds." at 22:38 — an earlier note here that it printed no verdict was my polling loop breaking early (its `pgrep` pattern never matched), corrected.

**Self-assessment against the design.** D-1 as written: the fold, the exact residue search, the bound of twelve counted on the residue, sound in the stated direction; the oracle states SQL's three-valued letter independently and agrees on 6,000 random rules, so the two-valued search is exact there, not only sound. D-2 as written, plus P-1323-B1-1; the Trash arm is the Trash listing's own text, and the suite checks it row by row against `isTrashRow(book:)`. D-6 as written: both halves, the act's re-check inside its write (read once over the confirmed tags' wings, so the write's cost is the wing's readings once, not per candidate), the region grown and pinned both ways; `Queries.tagSubtreeIsWorn` is untouched, so the AI door's `tag_unused_in_reach` answers as before. VX-1295's confirm pin red on old. Piece 4 retired whole, its vocabulary grepped out, and the two sentences that said only "nothing wears it" corrected (design §11). Risk worth a reviewer's eye: the observation's fixed `now` (noted above) and the two `RuleTerm?` `#expect` spellings.

**PROVISIONAL calls (each built as the most spec-defensible option):**

- **P-1323-B2-1 — a gathering that goes is planned WHOLE.** Its tagging list and stored group-by stay on its row with its lanes value, so Put back returns it exactly as it was (D-3 says this of the lanes; "returns it whole" is the reason, and it holds the same for the other two places). The alternative: also remove its tagging-list entry and clear its group-by before it goes.
- **P-1323-B2-3 — a stopping book's other places are planned by their own rows.** Its rule is only named (D-3's row 5), but its tagging-list entry for the tag is removed and its group-by cleared (rows 3 and 4): the table is per place, and only a gathering that goes keeps its places (B2-1). The alternative: a stopping book is left whole, its dead entry a leftover that reads "(deleted tag)".

**Red-on-old, each announced here before it runs (behavioural reverts, the API kept; restored with `git restore`, verified by `git diff`):**

- **R-1 (VX-1295's confirm pin, `RuleCanNeverMatchTests.aRuleThatCannotCollectNeverPromisesTo`):** `RuleGrammar.collects`' body becomes `hearsApplyingActs(term)` — the predicate the doors read before it. Expected red: the dead-only rule and `garden and walk` with walk dead (and the never-matching starred rule). Result: RED as expected, 22:32 — `aRuleThatCannotCollectNeverPromisesTo` failed at lines 265 (`collects(.tag("walk"))`), 266 (`garden and walk`) and 273 (`star and not star`), line 267 (`walk or star`) green; the oracle's `collects` comparison failed on all four seeds. Restored by `git restore`; `git diff` on the file empty.
- **R-2 (the sweep's naming half — `UnusedTagsNamedTests`, every "not listed" / "deletes nothing"):** `Queries.NamedTagSubtrees.holds` answers `false`. Expected red: every named-tag expectation; the controls green. Result: RED as expected, 22:33 — `UnusedTagsNamedTests` 8 issues: `whatANamedTagIsNeverListed` (65), `whereTheNamingReadingStands` (99, 102), `throughARetiredCopy` (121), `eachWingsReadingsHoldItsOwn` (135), `aStaleSheetDeletesNothingANamedTag` (169 `taken == [idle.id]`, 170 the live paths), `aTagNothingWearsOrNamesIsStillSwept` (188 — its listing holds the named `other`; its deletion lines 189–190 green); the seven VX-840 `UnusedTagsTests` green. Restored by `git restore`; `git diff` empty.
- **R-2b (`UnusedTagsNamedTests.theSubtreeDecidesTagByTag`, added after R-2 ran):** R-2's revert again (`NamedTagSubtrees.holds` answers `false`). Expected red: the listing expectation (a, a/b, a/b/c and Home's x would list) and the tag-by-tag agreement on those four tags. Result: RED as expected, 22:58 — 5 issues: line 207 (the listing) and line 216 × 4 (the four named-subtree tags); restored by `git restore`, `git diff` empty. The touched suites before it: "✔ Test run with 31 tests in 6 suites passed after 0.203 seconds." (22:57).
- **R-3 (the listing's region — `UnusedTagsTests.theRegionHoldsEverythingTheReadTouchesAndNoKeystroke`):** `unusedTagRegions()` without its `reading` and `purge_intent` entries (the old region). Expected red: "read but not named" on the reading and purge-intent columns, and the reading/purge-intent wake expectations. Result: RED as expected, 22:33 — 25 issues: line 225 (read but not named, the reading and purge-intent columns), 231 (their insert/delete events), 271 × 8 (the reading and purge-intent wake expectations); the other six `UnusedTagsTests` green. Restored by `git restore`; `git diff` empty.

**PROVISIONAL calls (each built as the most spec-defensible option):**

- **P-1323-B1-1 — a bound book's kept lanes value still names a tag.** `Queries.tagReferences` reads the `lanes` column on books too (the bind keeps it on the row so an un-bind brings the lanes back; the wing move's own "what names a tag" read carries a book's lanes the same way), so the sweep never offers a tag only such a value names, and the reference says `kind: .book` so the delete's plan (batch 2) can leave a book's kept lanes alone. The alternative: read lanes on gatherings only, as the faces do (`Queries.gatheringLanes` answers `[]` for a book).

**Built to the design's letter, noted:** `tagReferences` is exact over the asked tags (a tag under one is named only when asked; the sweep and the plan ask a subtree); a reading in another wing holding this wing's tag id does not name it; the listing's Trash window is the observation's `now`, fixed for its life as the Trash listing's own is (a reading passing out of the window while the pane is open keeps its tag off the list until the pane restarts — the conservative direction; the act re-asks at its own moment).

**Found while building (for later batches):** inside `#expect`, a top-level implicit-member argument `.tag(…)` to a `RuleTerm?` parameter (`collects`, `hearsApplyingActs`) does not evaluate as `RuleTerm.tag(…)` — the expectation silently tests something else; spell `RuleTerm.tag(…)` there (`CatalogDetailWordsTests` already does). Nested `.tag` inside `.and([…])` is unaffected.
- **For batch 4 / the design (D-1):** `collects` counts a live tag named only under a `not` as heard (the design's letter: `hearsApplyingActs` with dead ids left out), so `not walk` and `not star` "collect" though no applying act can seat a note into them (applying walk makes the rule false; an un-tag is a non-event). Built as designed; the promise sentence's door may want to know.
- **For batch 2 (D-3/D-4):** `Queries.TagReference.Lane.lane` is the lane exactly as stored (D-4's match key); `kind` tells a book's kept lanes from a gathering's; `standing == .trash` readings are the plan's "anything in the Trash: nothing is written". `Queries.NamedTagSubtrees` (internal) is the "nothing names it" half if the plan wants it.
- **The hosted window, OWED to the orchestrator (no `xcodebuild test` run here):** `typeset -a owed=(TagSweepTests SettingsTagsWingFollowTests VX889GatheringMintWingTests VX960CreateTagWingTests TagsRefusalWordsTests TagAndFolderTests FreeTypedTagTests VX1149RowSwatchTests TagColorSelectorTests TagColorDoorTests CapabilityRegistryTests VM56MacWingScopePinTests DeadVocabularyTests VocabularySweepTests CommitVocabularyTests Phase13pCopySweepTests)` — 16 types, `-only-testing:VariorumTests/<type>` each; the retired `VX1157UnusedTagLanesTests` is gone from the target. The new strings are in `Features/Settings`, which the vocabulary pins scan.


#### BATCH 1 — the architect's dispositions (the orchestrator, 2026-12-13, after its own check of the report)

**Verified, not trusted:** the thirteen commits are on the branch and pushed (`c6e9a99cc` … `da6bac546`), the tree clean; `RuleGrammar.canNeverMatch` and `Queries.tagReferences` read line by line against design D-1 and D-2 (the fold, the exact search, the bound, the soundness comment; the wing scope by effective wing, the Trash arm by the Trash listing's own SQL, every stored id read through its fold class); the record's red-on-old lines and result lines are quoted from the runs. The hosted window (16 types) is OWED and requested of dec11; its result is entered below when it runs.

- **A-1323-1 — P-1323-B1-1 is OVERRULED: a lanes value is read on a gathering only.** A bound book's kept lanes value is inert: no face reads it and nothing she can see names the tag, so it must not hold a tag out of Delete Unused Tags where she cannot find why. The un-bind is safe without it: it is a session undo, and structural undo is last-in first-out, so a sweep made after a bind is undone before the bind can be. The correction rides batch 2 as its piece 0, with its pin.
- **A-1323-2 — `collects` is tightened to its own name** (the implementer's note on `not walk`, traced by the orchestrator in `Operations+Intake.swift`: `intakeAfterTagging` reaches a book only for a tag falling under one its rule names, then seats only if the rule matches; `intakeAfterStarring` only a rule with a star term). The design's D-1 is amended in place; the change is PROVISIONAL P-1323-D7 for her, since it also stops the bind and spawn doors promising for a rule made only of exclusions. It rides batch 2 as its piece 0, with its pins.
- **The observation's fixed `now`** (a reading leaving the Trash's window while the pane stays open keeps its tag off the list until the pane restarts): ACCEPTED as built: the conservative direction, the Trash listing's own posture, and the act re-asks at its own moment. Left for the ladder's eye.
- **The sheet line's limit raised from 3 lines to 4:** ACCEPTED (P-8's line-limit rule kept).
- **The two new sentences** (the door's hover and the sheet's line): in the design's section 11, rows 1 and 2, PROVISIONAL like every sentence.
- **Lesson for every later brief:** inside `#expect`, write `RuleTerm.tag(…)`, never a bare `.tag(…)`, as an argument to a `RuleTerm?` parameter.

#### BATCH 2 RECORD (the implementer, `opus-implementer`, 2026-12-13)

**NOT DONE HERE (by the brief's fences):** PENDING — written at the close.

**LIVE STATUS** (a fresh session with only the repo finishes the batch from here):

| # | Piece | Status |
|---|---|---|
| 0a | A-1323-1: `tagReferences` reads `lanes` on a gathering only; `TagReferencesTests` + `UnusedTagsNamedTests` gain the bound book's case; the `TagReference.lanes` comment corrected | DONE (`7c89168c5`) — R-0a red on old; the three suites green |
| 0b | A-1323-2: `RuleGrammar.collects` = some HEARD term (a live named tag, or the star) read as TRUE leaves the rule satisfiable, `canNeverMatch`'s fold and search per heard term, past the bound true; the five pins; the oracle's `collects` half restated by an independent truth table | DONE (`4ddc53876`) — `RuleCanNeverMatchTests` 9 tests green ("✔ Test run with 9 tests in 1 suite passed after 0.053 seconds."); R-0b red on old |
| 1 | The plan read (D-3): `Queries.tagDeletionPlan` + `Queries.TagDeletionPlan`, `Queries/TagDeletionPlanQueries.swift` | DONE (`6690e92d6`) — `TagDeletionPlanTests` 17 tests green ("✔ Test run with 17 tests in 1 suite passed after 0.186 seconds."); a new read, red on old by construction |
| 2 | The act (D-4): `deleteTag(_:removing:)`, `@discardableResult`; `writeTagDeletion` (the one body), `Operations+TagDeletionParts.swift` (`writeTagDeletionParts`) | DONE (`248a19e49`) — `TagDeleteActTests` 7 tests + `TagDeleteUndoTests` + `TagDeletionPlanTests` + `TagReferenceOperationsTests` green: "✔ Test run with 47 tests in 4 suites passed after 0.931 seconds." (the existing pins unmodified); R-2 and R-2m red on old |
| 3 | The undo and the redo (D-5) with the fold's two cautions: `undoTagDeletion` / `redoTagDeletion`, `reviveTagRows` (the fold's two cautions), `restoreTagDeletionParts` | DONE (`937056b14`) — `TagDeleteUndoPartsTests` 10 tests with `TagDeleteUndoTests`, `TagDeleteActTests`, `TagFoldWriteSideTests`, `UnusedTagsTests`, `UnusedTagsNamedTests` green, every existing pin unmodified: "✔ Test run with 69 tests in 12 suites passed after 2.448 seconds."; R-3a … R-3f red on old (`937056b14`) |
| 4 | The soak (P-7), `TagDeleteSoakTests` | DONE (this commit) — default seeds 1–24: "✔ Test run with 1 test in 1 suite passed after 6.412 seconds."; `TAG_DELETE_SOAK_SEEDS=1-200`: "✔ Test run with 1 test in 1 suite passed after 35.780 seconds." — every invariant (a)–(f) checked on all 200 seeds; its coverage line: "200 deletes; gatherings to the Trash 102 (archived 9, dangling wing 10); lanes removed 129; list entries removed 188; group-bys cleared 40; stopping books 63; kept rules naming the subtree 61; kept lanes naming it 37; removals through a retired copy 33; deletes in the second wing 50; edited lanes that stood 199". Its teeth: under R-3a "✘ Test run with 1 test in 1 suite failed after 4.224 seconds with 61 issues." |
| 5 | The whole core package; `xcodebuild build-for-testing` (`-derivedDataPath DerivedData/vx1323-b2`) | NOT-STARTED |

**The settled shape (written before the code, so a successor builds the same thing):**

- `Queries.TagDeletionPlan` (`Equatable`, `Sendable`, facts and no sentence): `gatheringsToTrash` · `lanes` (per staying gathering: its index, heading and the lane exactly as stored) · `taggingListEntries` (a reading and the subtree tag its list names) · `groupBys` (a reading and the subtree tag) · `stoppingBooks` (named, never written). Each reading carried as id, name, kind and whether archived. `.empty`.
- `Queries.tagDeletionPlan(db, tagID:, now:)` reads `tagReferences` over the live subtree, with "dead" = already dead (the fold class not live) or a live root inside the subtree; Trash rows plan nothing; a gathering that goes plans nothing else on itself.
- `deleteTag(_ id:, removing confirmed: Queries.TagDeletionPlan = .empty)` — with an empty confirm the plan is not even read: today's write, byte for byte, the same one clock read. Otherwise, in the one transaction on the one stamp: the plan read again, the intersection, the parts written, then `tombstoneTagSubtree` unchanged. Returns `Operations.TagDeletion` (the tag ids and the plan entries it acted on).
- The undo entry keeps its label and its machinery: `revertTagDeletion(_ pass:)` keeps its signature and answer (the fold suites call it); a new full inverse runs it and the parts in one write; the redo runs the act's body over the revived tags with the revived parts as the confirm.

**PROVISIONAL calls (each built as the most spec-defensible option):**

- **P-1323-B2-1 — a gathering that goes is planned WHOLE.** Its tagging list and stored group-by stay on its row with its lanes value, so Put back returns it exactly as it was (D-3 says this of the lanes; "returns it whole" is the reason, and it holds the same for the other two places). The alternative: also remove its tagging-list entry and clear its group-by before it goes.
- **P-1323-B2-3 — a stopping book's other places are planned by their own rows.** Its rule is only named (D-3's row 5), but its tagging-list entry for the tag is removed and its group-by cleared (rows 3 and 4): the table is per place, and only a gathering that goes keeps its places (B2-1). The alternative: a stopping book is left whole, its dead entry a leftover that reads "(deleted tag)".

**Red-on-old, each announced here before it runs (behavioural reverts, the API kept; restored with `git restore --staged --worktree`, verified by `git diff`):**

- **R-0a (A-1323-1 — `TagReferencesTests.aBoundBooksKeptLanesNameNothing`, `UnusedTagsNamedTests.aBoundBooksKeptLanesHoldNothing`):** `tagReferences` decodes `lanes` on every kind again (`storedLanes` without the gathering test). Expected red: the bound book listed by its kept lane; `walk` not offered and not swept. Result: RED as expected — "✘ Test run with 15 tests in 2 suites failed after 0.223 seconds with 4 issues.": `aBoundBooksKeptLanesNameNothing` at line 245 (`references(db, [walk.id]).isEmpty`), `aBoundBooksKeptLanesHoldNothing` at lines 144 (the listing), 145 (the sweep's answer), 146 (the live paths); every other test of the two suites green. Restored; `git diff` empty. Green with the fix: "✔ Test run with 22 tests in 3 suites passed after 0.259 seconds." (with `UnusedTagsTests`).
- **R-0b (A-1323-2 — `RuleCanNeverMatchTests.aRuleMadeOnlyOfExclusionsDoesNotCollect`, `collectsPastTheBoundAnswersTrue`, the oracle's restated `collects` half):** `collects`' body back to batch 1's ("names a live tag or the star, and is not `canNeverMatch`"). Expected red: `not walk`, `not star` and `not walk and not garden` collect; the thirteen-tag contradiction collects (batch 1's whole-rule bound keeps it); the oracle's `collects` comparison on every seed. Result: RED as expected — "✘ Test run with 9 tests in 1 suite failed after 0.062 seconds with 308 issues.": `aRuleMadeOnlyOfExclusionsDoesNotCollect` at lines 295 (`not walk`), 296 (`not star`), 301 (`not walk and not garden`); `collectsPastTheBoundAnswersTrue` at 314 (the thirteen-tag contradiction); the oracle's `collects` comparison (line 256) on all four seeds, the other 304; the six earlier tests green. Restored; `git diff` empty; green again: "✔ Test run with 9 tests in 1 suite passed".
- **R-2 (D-4 — `TagDeleteActTests`):** `writeTagDeletionParts` returns `.none` before writing anything (the mechanism emptied; the API kept). Expected red: every "goes", "removed", "cleared" and answer expectation of `theConfirmedPlanIsWrittenOnTheDeletesOneStamp`, `neverMoreThanTheConfirmListed`'s "goes" line, `aLaneListedOnceGoesOnce`, `aGatheringGoesWholeAndAnArchivedOneStaysArchived`'s stamp line, `noNoteIsTouched`'s reading-outbox count; `nothingConfirmedIsTodaysDelete` and `noRuleIsEverWritten` green (controls). Result: RED as expected — "✘ Test run with 7 tests in 1 suite failed after 0.218 seconds with 11 issues.": `theConfirmedPlanIsWrittenOnTheDeletesOneStamp` lines 111, 112, 113, 117, 119, 126; `neverMoreThanTheConfirmListed` 189, 196; `aLaneListedOnceGoesOnce` 213; `aGatheringGoesWholeAndAnArchivedOneStaysArchived` 228; `noNoteIsTouched` 244; the two controls green. Restored; `git diff` empty.
- **R-2m (the query_spec pin, by mutation since it pins an absence — `TagDeleteActTests.noRuleIsEverWritten`):** the act clears each stopping book's `query_spec` (a line added to `writeTagDeletionParts`). Expected red: `noRuleIsEverWritten` on the stopping book's rule. Result: RED as expected — "✘ Test run with 7 tests in 1 suite failed after 0.148 seconds with 3 issues.": `noRuleIsEverWritten` line 141, and with it `theConfirmedPlanIsWrittenOnTheDeletesOneStamp` 121 (the stopping book written) and `noNoteIsTouched` 244 (a fourth reading row in the outbox). Restored; `git diff` empty.
- **R-3a (D-5 — the parts' undo emptied):** `restoreTagDeletionParts` returns `.empty` before writing. Expected red: `oneUndoReturnsEverything`, `aLanesValueSheEditedSinceStands` (the gathering, list, group-by), `aGatheringPutBackByHandIsLeftAlone` (the group-by), `aSameNamedReadingDoesNotWedgeTheUndo`, `theRedoRemovesExactlyWhatTheUndoReturned`, `undoRedoUndoRoundTrips`, `aDuplicatePathRefusalReturnsNothingAndKeepsTheEntry`'s second half. Result: RED as expected — "✘ Test run with 10 tests in 1 suite failed after 0.257 seconds with 11 issues.": `oneUndoReturnsEverything` 122; `aDuplicatePathRefusalReturnsNothingAndKeepsTheEntry` 146, 148; `aLanesValueSheEditedSinceStands` 165, 166, 167; `aGatheringPutBackByHandIsLeftAlone` 182; `aSameNamedReadingDoesNotWedgeTheUndo` 210; `theRedoRemovesExactlyWhatTheUndoReturned` 290; `undoRedoUndoRoundTrips` 312, 318. Restored; `git diff` empty.
- **R-3b (all or nothing):** the parts put back in a transaction of their own BEFORE the tags (`undoTagDeletion` runs `restoreTagDeletionParts` in a separate write first). Expected red: `aDuplicatePathRefusalReturnsNothingAndKeepsTheEntry` (the gathering back though the tags refused). Result: RED as expected — "✘ Test run with 10 tests in 1 suite failed after 0.280 seconds with 2 issues.": lines 139 (the rows moved), 140 (the gathering back). Restored.
- **R-3c (a gathering put back by hand, or gone for good, is left alone):** both guards of the gathering step dropped (still dead on the act's stamp; still a Trash row) — every recorded gathering is handed to `restoreReadingRows`. Expected red: `aGatheringPutBackByHandIsLeftAlone` (`readingNotDeleted` thrown — the wedge the guard prevents), `aGatheringGoneForGoodIsLeftAlone`. Result: RED as expected — "✘ Test run with 10 tests in 1 suite failed after 0.294 seconds with 3 issues.": line 174 "Caught error: .readingNotDeleted", lines 193 and 194 (her purge intent voided). Restored.
- **R-3d (the fold's first caution):** `AND folded_into IS NULL` dropped from `reviveTagRows`. Expected red: `aTagSyncRetiredSinceIsNotRevived`. Result: RED as expected — "✘ Test run with 10 tests in 1 suite failed after 0.370 seconds with 3 issues.": lines 235, 236, 237. Restored.
- **R-3e (the fold's second caution):** the parent read as stored (`Tag.fetchOne(parentID)`, live), not through the resolver. Expected red: `aRevivedChildFindsItsParentThroughTheResolver`. Result: RED as expected — "✘ Test run with 10 tests in 1 suite failed after 0.322 seconds with 3 issues.": lines 265, 267, 268. Restored.
- **R-3f (the redo's confirm):** `redoTagDeletion` passes `.empty` as the confirm. Expected red: `theRedoRemovesExactlyWhatTheUndoReturned`, `undoRedoUndoRoundTrips`. Result: RED as expected — "✘ Test run with 10 tests in 1 suite failed after 0.228 seconds with 5 issues.": lines 290, 293, 294, 314, 315. Restored; after the last, `git diff` empty.

## 9. Held for her (the bundle; nothing here stops the run)

**PROVISIONAL calls of the design, each built as written (`notes/plans/vx-1323/design.md`):**

1. P-1323-D1 — an archived gathering whose rule can never match again goes to the Trash like a live one, marked "(archived)" in the confirm. Or: leave it, as a leftover that says why.
2. P-1323-D2 — a lane or gathering that was already dead goes too when it names the tag being deleted. Or: remove only what could still match before this delete.
3. P-1323-D3 — the rule editor's Save keeps a deleted tagging-list entry she did not remove. Or: today's silent drop.
4. P-1323-D4 — VX-1294: the bound chapter takes the name the tag had, plain. Or: no chapter for a lane that can never hold a note; or "Lane N".
5. P-1323-D5 — an AI client reads a deleted tag's term as `{"deleted_tag": {"id", "name"}}` in place of `{"tag": null}`.
6. P-1323-D6 — an AI client may send a deleted tag's term back only when the stored rule already holds it; it is stored as it was. Or: keep refusing.
7. P-1323-D7 — a rule made only of exclusions ("not walk") is not said to keep collecting: the only tagging it hears is the one that makes it false. Binding or spawning a book from such a rule no longer promises that new matches keep joining, and an AI client is told it is not collecting. Or: keep today's promise for such a rule.

**Riders offered:** VX-1355 and VX-1344 (section 2). Not built without her word.

**The sentences:** the design's section 11.

**For her own hands (VX-1286):** nothing yet.
