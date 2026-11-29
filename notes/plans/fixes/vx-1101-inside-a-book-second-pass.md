# VX-1101 — Inside a book, second pass: the RUN RECORD

**Ticket** VX-1101 (Umbrella, Books, High) · **Branch** `vx-1101-inside-a-book-second-pass` · **Worktree** `~/dev/variorum-vx-1101` (Pro) · **Shape** `/architect-phase` · **Stage coordinator** nov28 · **Predecessor** VX-1036 (`notes/plans/vx-1036-execution-plan.md`, FOR A LATER READER at its top; her checklist `notes/handoffs/vx-1036-handoff.md`; her calls QUESTIONS #285)

**STATUS — OPEN 2026-11-28. Batch 1 briefed (§8). The 1.6 release rides this run's close, in the same session, at her word.**

---

## FOR A LATER READER

*Written at the closeout from the settled facts (CLAUDE.md's rule). Until then the live state is §7's ledger and §8's batch records.*

---

## 1. The roster (the Linear sub-issue listing, read 2026-11-28 — the listing is the roster)

Her look at VX-1036's work on the dressed dev store, 2026-11-28, filed by the nov28 coordinator at her word: "you can make a new umbrella run with the issues i'm pointing out that shouldn't go in the remaining umbrellas for the tag / gathering / etc. overhaul." And the run: "so I want an umbrella of what we're running right now … i'll get a session running that now and then task that same session with releasing 1.6 when it's time."

| Member | Kind · priority | Her words (2026-11-28) |
|---|---|---|
| **VX-1102** | Bug · High | (Harbour notebook, the Outline) "changing what tags are visible scrolls me down to the first chapter, which is jarring. clicking on that button shouldn't move my scroll position & then I have to scroll back up for it." |
| **VX-1103** | Improvement, Wording · Medium | "\"Other tags\" also doesn't make that much sense. it needs to make immediate sense - I imagine this is for tags that aren't part of the rules, but what should we name those? external tags? i'm open to ideas there but other tags doesn't make sense on first read." — then RULED: "honestly, I think just move forward with \"non-rule tags\". it'll be come clearer to people with use and I can't think of anything better at the moment. and yes, it should only appear on gatherings." |
| **VX-1104** | Improvement · Medium | "the scroll on a long title works, but I think it's taking like a second of hovering to start - it should start faster, not if the mouse just briefly is over it while moving around the screen but as soon as it's long enough to tell it's a hover (which is faster than it currently is)." |
| **VX-1105** | Improvement · High | "list: unlike the library, it's not bringing up the contents of the note in a sidebar. that's one of the main functionalities that I wanted, so I'd add that." |
| **VX-1106** | Bug · Medium | "the distance of those 5 options from the top bar is changing when i move between options, and it should not. … it's differently only in index. mint another ticket for fixing that on the index page." |
| **VX-1108** | Improvement · Medium | "i think that in the library view it should show which items in the book have the AI mark - that doesn't need to be present in any other view." |

VX-1107 (a per-book title alignment) was taken out and Parked with its reason; it is not a member.

**Her calls on QUESTIONS #285 from the same look — they land in canon at this run's closeout** (recorded in VX-1101's body by the coordinator; her words):
- L1-3, the × on a gathering's placing pill: "an x on a gathering's tag pill can take the note out of the gathering, i think that's not necessarily an issue." The standing × stays.
- B3-10 / L1-2, AI marks on List rows: ruled by VX-1108's words above — List rows get them; the outline cards do not.
- B2-3, the switch's words: "other tags" is rejected — VX-1103. B2-6's showing of the middle position on every kind is superseded by the same ruling.
- B4-5, the capture tag button: "the quicknote tags look good."
- She also said: "the tags do look good though."

No schema change, no `Sync/`, no custody. **No editor-seam line is expected anywhere in this run. If a batch finds it needs one (`EditorTextView`, `BlockRangeIndex`, `PaneSurface`, the read tier), it STOPS and reports:** that escalates the ladder to a Fable reviewer and adds the TEXTKIT2_NOTES preflight.

## 2. Binding principles, cast, environment

**The 13b constitution P-1…P-9 binds every batch**, copied here byte-verbatim from the `/architect-phase` skill (its applying notes in the skill bind with it):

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

- **Cast (CLAUDE.md's standing default; hers to redirect):** Fable orchestrates (this session, `variorum-d3`); `opus-implementer` at xhigh, ONE per batch, fresh each batch; ONE cold-review ladder over the run's combined diff at the end — `opus-reviewer` (the diff has no editor seam, no custody, no `Sync/`, no default's-meaning content). One agent at a time, strictly sequential. No Fable subagents (her standing word, 2026-11-09).
- **Preflight read by the orchestrator (2026-11-28), complete:** CLAUDE.md + auto-canon · the master plan incl. the in-flight table · `notes/plans/workflow-transition-2026-10-06.md` · the board snapshot (the Books area whole) · `notes/QUESTIONS.md` (#285 whole; the open tail #281–#284 by head) · `notes/SessionResiliencyProtocol.md` · `notes/SurfaceContracts.md` — The app (the sidebar, Open/Starred, the AI section, the status seam, capture tags), The Library (whole, the phone's line aside), The Bookcase and books (whole but the wing switcher, the settings sheet and Delete), the MCP door line · `notes/MCPSpec.md` IN FULL (VX-1108 draws the shared icon and the Private eye on a new host) · the VX-1036 handoff and its record's FOR A LATER READER + §2. TEXTKIT2_NOTES deliberately not required (no editor-seam work; see §1's stop rule).
- **Environment traps (every batch brief carries these):** work ONLY in `~/dev/variorum-vx-1101`; commit by pathspec (`git commit <files> -m …`), never `git add -A`; push after every commit; LIVE STATUS from the first commit (`notes/SessionResiliencyProtocol.md` binds); headless `swift build` / `swift test` and `xcodebuild build` / `build-for-testing` run freely; **EVERY `xcodebuild test` run and any walk, screenshot or Debug launch needs a HELD stage claim, and a claim comes only by the nov28 coordinator's GO relayed through the orchestrator — an implementer never claims the stage itself and never treats a FREE stage as an invitation**; instance checks `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`, discriminating by PATH; never touch a real-store instance; no `/Applications` install (releases only, VX-931); never a custom build configuration; suite-level `-only-testing` (it takes TYPES, not files); zsh `pipestatus`; a build is stopped only by the PID your own command started, never `pkill`/`killall` by pattern; screenshots in gitignored `*-screens` dirs; sentence case in every rendered word, no shouty caps; THE REPO IS PUBLIC — word commits and records as public copy; no commit trailers of any kind.
- **Overlap watched (the in-flight table):** VX-1110 (the Mac's near-constant Syncing — `Sync/`; disjoint, it holds the one `Sync/`-custody slot) · VM-260 (the phone's look; at its merge gate tonight — it changes `Shared/` code the Mac compiles, so this run merges main in after it lands and its own merge gate runs on a tree containing that merge) · VM-271 (design only). **Closeouts serialize.** VX-1103 changes a pure rule in `Sources/VariorumCore/Domain/` that the phone's twin will read — a Core change owes the phone suites at the merge gate (VX-980's lesson).

## 3. The batches — two, strictly sequential, one acceptance unit each

**Sizing said plainly (`notes/PhaseSizingGuidance.md`):** nothing here is phase-sized. Batch 1 bundles four SMALL members on one surface (the book's chrome — the small-run practice); batch 2 is one MEDIUM unit (the List gains its panel) with one small member on the same row. Two implementer sessions, one ladder. Within the guidance's letter.

### Batch 1 — the book's chrome keeps still and says what it means (VX-1102 + VX-1103 + VX-1106 + VX-1104)

- **VX-1102 — a switch move never moves a page that had no reason to move.** Trace first; the at-top pin RED first. The sweep table: every re-land road × host.
- **VX-1103 — "non-rule tags", offered only on a gathering.** Ruled; a pure offered-positions rule in core, the copy app-side.
- **VX-1106 — the mode row sits at one height in every mode.** Trace first; the row's y pinned across five modes × two voices.
- **VX-1104 — a long title starts moving as soon as the pointer is clearly hovering.** A hover-intent lead on the book title's hover arm; the wing label untouched.

**Evidence of its kind (named before the spawn):** the pure rule's Swift Testing tests (`swift test`, headless); `xcodebuild build-for-testing` green; then, at the stage (the orchestrator's window): the touched suites green with counts, every bug-class pin RED on a behavioral revert of its fix; a hands-on walk on the dressed dev store — the tags switch from the top of Harbour notebook (Outline and List), the mode row's height across the five modes in both voices, a long title's hover start, the switch's two positions on a book and three on a gathering.

### Batch 2 — the List shows the note beside it, and its rows wear the AI marks (VX-1105 + VX-1108)

Briefed at batch 1's close, after her rulings on VX-1105's forks (§6). VX-1105: the Library's info panel, moved to the shared home (`Core/Views/`) for its second host, beside the book's List. VX-1108: the shared icon and the Private eye on List rows under the marks' unchanged laws (MCPSpec — the approved-client gate, the `ai_marks` switch, dimmed while the server is off, reads ∝ rows drawn). MCPSpec is required reading for that implementer.

## 4. The ladder, the walks, the closeout, then the release

- **The ladder:** one, over the run's combined diff, after batch 2's acceptance — `opus-reviewer`, `notes/REVIEW_PROMPT.md` verbatim, zero framing; a fresh reviewer per round; findings and dispositions land here before any fix session sees them; hard cap five rounds, a further round only while the last found a new BLOCKER/MAJOR. The sub-issue listing is re-read before the ladder.
- **The merge gate (the coordinator's rule for this run):** the WHOLE Mac target on a tree containing VM-260's merge, plus the phone suites (a Core Domain rule changes; any `Shared/` file that moves is named at the ask).
- **The closeout:** CLAUDE.md's ritual whole — canon deltas in the two-file shape (SurfaceContracts' "Inside a book" and the Private-mark / shared-icon host lists; MCPSpec's shared-icon host list; QUESTIONS #285's ruled calls; the narrative to `notes/AppSpecRecord.md`), `Tools/canon-size`, the rulings reconciled against what shipped (VX-1105 is itself a reconciliation miss of VX-1036's — recorded there), the handoff `notes/handoffs/vx-1101-handoff.md`, the PR as a merge commit.
- **Then 1.6 (her word at this kickoff: "I want this session to culminate in releasing 1.6"):** `ReleaseNotes-1.6.md` gains this run's fixes in her plain style; the notes go to her in chat for approval before `Tools/Release/release.sh`; the release window's GO comes from nov28 and main is frozen from that GO to its RELEASE; publishing and installing each wait for her word.
- **The dev store's put-back** (VX-1036's dress — the list is in `notes/handoffs/vx-1036-handoff.md`): the coordinator's proposal is that it rides this run's close under its last claim. **Her word on it is pending; nothing is put back without it.**

## 5. Riders (the standing duty — open Low and Medium tickets in this run's Area; HER word seats any)

She asked at kickoff which of VX-1036's filed tickets should ride. Offered, with the orchestrator's read:
- **VX-1098** (Low, Bug, Suspected — Read's note-titles switch can move the reading place): recommended, with VX-1102 — the same class, and VX-1102's bug sits in the re-land VX-1098 asks Read to copy. Pin-first as the confirm: red and the fix proceeds, green and it is record-only.
- **VX-1093** (Low, Bug — a pre-mount test that passes only by suite order): recommended, batch 1 — test-only, in the outline suites this run gates on.
- **VX-1096** (Low, Debt — the shared note row still reaches into the Library feature): recommended, batch 2 — the row's next touch.
- VX-1095 (the Library's stale pills after a capture) and VX-1097 (a mint beside a pinned note from a filtered Index): not recommended — neither surface is opened by this run.

**Seated: none yet — her word pending.** A rider seated after batch 1's spawn lands here first, then reaches the implementer by message.

## 6. Open with her (held, bundled)

1. The riders (§5).
2. **VX-1105's forks, before batch 2 is briefed** — where the panel sits and how wide, whether it is closable and remembered, what its Open does, how it meets the sidebar's note box.
3. The dev-store put-back's word (§4).
4. VX-1104's lead (0.4 s, PROVISIONAL) — her eye at the look.

## 7. Ledger (live; one row per item, every row owned)

| # | Item | Owner | Status |
|---|---|---|---|
| 1 | VX-1102 the tags switch moves the page from the top | batch 1 | BRIEFED |
| 2 | VX-1103 "non-rule tags", gatherings only | batch 1 | BRIEFED |
| 3 | VX-1106 Index's mode-row height | batch 1 | BRIEFED |
| 4 | VX-1104 the long title's hover start | batch 1 | BRIEFED |
| 5 | VX-1105 the List's side panel | batch 2 | waits on her forks (§6) |
| 6 | VX-1108 AI marks on List rows | batch 2 | ruled; briefed with batch 2 |
| 7 | Riders VX-1098 · VX-1093 · VX-1096 | — | offered; her word pending |
| 8 | QUESTIONS #285's ruled calls into canon | closeout | open |
| 9 | The dev-store put-back | this run's close, at her word | her word pending |
| 10 | The 1.6 release | this session, after the merge, at her word | open |

## 8. Batch records

### BATCH 1 BRIEF (2026-11-28 — the implementer's required reading, in this order)

**You are the batch 1 implementer for VX-1101.** One batch, one acceptance unit: the book's chrome keeps still and says what it means. Work only in `~/dev/variorum-vx-1101` on branch `vx-1101-inside-a-book-second-pass`. Base: the branch tip at your spawn.

**Read first, yourself, in full:** `CLAUDE.md` (and its auto-loaded canon as your session carries it); this file's §1, §2 (the constitution and the environment traps bind you) and this brief; `notes/SessionResiliencyProtocol.md` (the implementer's CHECKPOINT PROTOCOL binds from your first commit); `notes/SurfaceContracts.md` — the bullets "The book's mode row", "Inside a book", "The Outline follows the page" and, under The app, "Keyboard family"; `notes/plans/vx-1036-execution-plan.md` — its FOR A LATER READER, then the ladder's R1-1 and R2-2 entries (the re-stand and the re-land this batch corrects) and batch 2's record of the switch and the ticker; `notes/QUESTIONS.md` #285 (the last entry). No MCPSpec, SyncSpec, CastleRules or TEXTKIT2_NOTES read is owed: this batch touches none of their seams, and a need for one is a stop-and-report.

**The checkpoint rules, restated:** write this batch's LIVE STATUS block (below the brief, under "BATCH 1 — LIVE STATUS") in your FIRST commit and flip it in the same commit as each piece; commit per coherent piece by pathspec and push after every commit; every unverified claim is marked PENDING; synchronous foreground waits only (poll a log with a `grep -q … && break; sleep 5` loop; never end your turn awaiting a background run); before any behavioral revert, commit first and name the revert in the record; never `git checkout --` over uncommitted work.

**The stage.** You never claim it. Everything hosted (`xcodebuild test`) is run by the orchestrator at the stage after your turn, so your record must make that run mechanical: for each piece, the suite TYPES to run (`-only-testing:VariorumTests/<Type>`), and for each bug-class pin its REVERT RECIPE — the exact commit or hunk whose reversal must turn the pin red, and the pin's name. Your own evidence is headless: `swift test` on the core package for the pure rules, and `xcodebuild build-for-testing` (from `App/Variorum/`, scheme Variorum, destination `platform=macOS`, your own `-derivedDataPath` under `App/Variorum/DerivedData/vx1101-b1`) green at your close. Mark every hosted claim PENDING.

#### Piece A — VX-1102: a switch move never moves a page that had no reason to move (Bug; trace first, pin first)

Her report is §1's. The contract (SurfaceContracts, Inside a book): "a switch move keeps her row at the top of the page". Where it stands: `BookView.swift`'s `.onChange(of: cardTags.position, initial: true)` re-lands `landingBox.topRow` after a re-stand that moved something (the VX-1036 ladder's R2-2), and `BookTagsSwitchPlaceTests` pins a move from deep in a book only.

- **Trace before you fix.** The suspected mechanism, NOT yet traced: with the page at its top, the book's title block sits above the first row, the "top row" resolves to the first chapter heading, and the re-land puts that heading at the page's top edge — scrolling the title block away. Confirm or replace it by reading the code and say what you found in the record. No fix lands without a mechanism you traced yourself.
- **Pin first.** Add the at-top case to `BookTagsSwitchPlaceTests` (the page at its top, a switch move, the page still at its top — the oracle the suite already reads), and the near-top case (the first row partly scrolled). Commit the pins ALONE first, then the fix, so the stage can run them red on the pins-only tree.
- **The behavior to build:** a switch move leaves the page exactly where it was whenever nothing above the page's top edge changed height; when rows above the top edge did change, the row she was reading stays where it was on the page. From the top of the book, the page stays at the top. The fix's shape is yours to propose from the trace (a guard on the re-land, or a re-land that keeps the row's offset instead of snapping it to the top edge) — state the options and the pick in the record.
- **The class sweep (the constitution's closing form — record the table):** every re-land road × host, each cell FIXED-with-named-pin or SAFE with the mechanism stated. The roads at least: the tags switch (the Outline; the List, whose switch sits at its top — `BookListView.swift`), ⌘⇧I's flip to all tags (`BookTagChord`), the width road and the typography/tokens re-stand (`restandOutlineHeights`). The question for each: from the top of the page, and from a first row partly scrolled, does this road move the page? A cell that is the same defect on the width or tokens road is fixed here with its own pin if the fix is the same guard; if it is a different mechanism, STOP that cell, record it, and report — it becomes a ticket, not scope creep.

#### Piece B — VX-1103: "non-rule tags", offered only on a gathering (RULED — §1)

Where it stands: `BookTagsShown` (`Sources/VariorumCore/Domain/NotePlacingTags.swift` — hidden · `otherTags` (stored "other") · `allTags`), `BookTagsSwitchCopy` and `BookTagsSwitch` (`Features/BookView/BookTagsSwitch.swift`), `BookCardTagsModel` / `BookTagsShownPrefs` (`BookCardTags.swift`), both hosts (the Outline's row in `BookView.swift`, the List's top in `BookListView.swift`).

- **The words.** The position is called "non-rule tags": the menu row reads "Non-rule tags", the chip "tags: non-rule" (PROVISIONAL P-1101-B1-1 — the chip's short form; alternative: "tags: non-rule tags"). Sentence case; Terminal lowers its chrome through `tokens.chromeLabel` as today.
- **Offered only on a gathering.** A gathering's switch has three positions — hidden · non-rule tags · all tags; a plain book's has two — hidden · all tags. "A gathering" is the reading's kind, never "a book that has a rule": a living book's rule places nothing (membership rows are truth), which is B2-6's own reading. The offered set is a PURE rule in core beside `BookTagsShown` (so the phone's twin reads the same rule), tested with Swift Testing; the face renders what the rule offers — no per-view if-statement decides it (P-1).
- **A plain book holding a remembered middle position** (possible: a Debug build's memory since VX-1036, or a gathering bound into a book) **shows all tags** — the page it drew before, since on a plain book that position always showed everything (PROVISIONAL P-1101-B1-2; alternative: it reads as hidden). Reading it rewrites nothing; her next pick stores as today. A book un-bound back into a gathering reads its stored value as the middle position again.
- **The stored spelling stays readable** ("other" in the local defaults): no migration, no rewrite on read. Whether the Swift case is renamed is yours; every stored value written before this batch must read back as the same position.
- **The help line** says what is true for the kind it is drawn on: a gathering's names the middle position in its new words; a plain book's does not mention a position it does not offer.
- **Every other speaker of the old words.** Grep the app, `Shared/`, the lesson and tutorial content, the tour and `MCPSession.instructions` for "other tags" / "tags: other": every rendered speaker changes with the switch. If lesson or tutorial content changes, say so in the record (the real store's field-guide re-seed is the author's hands and is already owed for VX-1036).
- ⌘⇧I is unchanged (a book hiding tags turns to all tags).

#### Piece C — VX-1106: the mode row sits at one height in every mode (Bug; trace first, pin first)

Her report is §1's: the gap between the book's title and the row Outline · List · Index · Book · Read is about 13 pt larger in Index than in Read; "it's differently only in index." Where to look: the book masthead's stack in `BookView.swift` (the title line, `BookMastheadModeRow`, `lookDoors`, Read's controls row, Index's `BookIndexGroupingControl`, the state chip) and whatever the masthead is composed into per mode (line ~342's `shown: structure.mode != .index` is one Index-only difference above or beside it — unverified).

- **Trace first:** find what differs above the row in Index only, and say it.
- **Pin first:** the mode row's y (its distance under the book's title line) is ONE value across all five modes, in both voices, at the default window and at one narrow navigator where the dial wraps. Use the masthead's existing DEBUG probe family (`BookMastheadProbe`, `BookOutlineGeometry.mastheadTitleLines`) or extend it DEBUG-only; red on the old code for Index. A mode switch must also not animate the row through another height on the way.
- Fix the cause, not the symptom: no per-mode compensating padding.

#### Piece D — VX-1104: a long title starts moving as soon as the pointer is clearly hovering (Improvement)

Her words are §1's. Where it stands: the book title's ticker is the wing label's `WingMarquee` (`Core/Views/WingToolbarLabel.swift`); its loop sleeps `WingMarqueePlan.rest` (2.5 s) before EVERY pass, the first included; `BookTitleTicker.swift` holds the book's arbiter (`BookTitleTickerRule.mover` — the pointer's note, else the live note, one at a time).

- **The behavior:** under the POINTER, the first pass starts after a short hover-intent lead — **0.4 s (PROVISIONAL P-1101-B1-3; alternatives 0.25 s and 0.6 s — her eye at the look decides)** — long enough that a pointer crossing the title on its way elsewhere starts nothing, short enough to read as immediate. The rest between passes stays 2.5 s. A pointer that leaves before the lead ends starts nothing; a pointer that returns starts the lead again.
- **The live note's arm keeps today's 2.5 s lead** (PROVISIONAL P-1101-B1-4: her words are about hovering; alternative: the live arm takes the short lead too).
- **The wing label is untouched** — its plan and timing byte-same, pinned by its existing tests passing unmodified.
- The lead is a value on the PLAN (pure, in `WingMarqueePlan`), decided by who asks; the view's loop reads it. Pin the plan: the hover arm's first lead is the short one, the between-pass rest is unchanged, the wing label's plan is unchanged. Reduce Motion still moves nothing; "one at a time" still holds.

#### What you never do in this batch

Invent product behavior beyond this brief (an ambiguity that does not gate the batch: write 2–3 options here, build the most spec-defensible, mark it PROVISIONAL with the next free `P-1101-B1-n`; one that gates it: stop and report); touch `Sources/VariorumCore/Sync/`, custody/keychain code or the editor seam; change a schema; add or move a dependency; edit `notes/QUESTIONS.md`, `notes/AppSpec.md`, `notes/SurfaceContracts.md`, `notes/TICKETS.md` or the master plan (the canon deltas are the closeout's, on latest main); widen the batch to batch 2's members; rewrite history or force-push.

**Do not spawn subagents or use the Agent tool, with one exception: you may run at most ONE Sonnet lookup subagent at a time (spawn it with `model: "sonnet"`), strictly for external facts — web searches, Apple documentation, API signatures/availability. It returns facts and quotes; it never edits files and never spawns agents of its own. Never delegate reading of the repo's docs, the phase plan, code, or the diff under review — do that reading yourself, in this session.**

**Report back with:** what shipped per piece and the traced mechanisms (A and C), the sweep table (A), every PROVISIONAL with its options, the commits, the suite types for the stage run and each pin's revert recipe, the headless test counts and the `build-for-testing` result, and anything that needs the author. Write this batch's record below, detailed enough to be reviewed cold against the spec.

### BATCH 1 — LIVE STATUS

*(the implementer's — flipped per piece in the same commit as the piece; every unverified claim is PENDING)*

**NOT DONE BY THE IMPLEMENTER (read first):** no `xcodebuild test` runs in this batch (the brief — the stage is the orchestrator's), so every hosted pin and suite below is PENDING the stage; no walk and no captures (no stage held). No canon deltas, no `notes/QUESTIONS.md` entries (merge-moment work).

*Base: `5cea6f232` (the run record). Required reading done in full before any code: `CLAUDE.md` and its auto-loaded canon; this file's §1, §2 and the batch 1 brief; `notes/SessionResiliencyProtocol.md`; `notes/SurfaceContracts.md` — "The book's mode row", "Inside a book", "The Outline follows the page", "Keyboard family"; `notes/plans/vx-1036-execution-plan.md` — FOR A LATER READER, the ladder's R1-1 and R2-2 rows and the round-1/round-2 fix records, batch 2's record (P4 the switch, P6 the ticker); `notes/QUESTIONS.md` #285. Headless runs and `build-for-testing` only, into `App/Variorum/DerivedData/vx1101-b1`.*

| Piece | Status |
|---|---|
| A — VX-1102 the switch move never moves a page that had no reason to move | DONE — pins `32cd4c290`, fix `144f03640` (next row). **The trace (by reading, settled):** `BookView.outlineAnchorMoved` keeps `landingBox.topRow` = the realized row nearest the page's top edge AT or below it (`top ≥ −tolerance`); the book's TITLE BLOCK (name · expand all · collapse all · the switch) is not an anchor, so at the top of a chaptered book that row is the first chapter's heading, ~100 pt down. R2-2's re-land (`.onChange(of: cardTags.position, initial: true)` → `landOutline(topRow)`) aims `proxy.scrollTo(id, anchor: .top)` — it puts that row AT the edge: from the top it scrolls the title block away ("scrolls me down to the first chapter"); with the first row partly scrolled it snaps the next row up to the edge though nothing above changed height. The width road (`.onChange(of: model.outlineContentWidth)`) is the same re-land and makes the same move from the top. **P-A1 — the PINS, ALONE (this commit):** `BookTagsSwitchPlaceTests` + `fromTheTopOfTheBookASwitchMoveLeavesThePageAtItsTop` (chaptered, at the top, all → hidden: the page offset stays ≤ 1 pt, the first heading within 1 pt), `withTheFirstHeadingPartlyScrolledASwitchMoveLeavesThePageWhereItWas` (the heading straddling the edge: offset within 2 pt, the first card within 4 pt), `withACardAboveTheTopEdgeTheRowSheWasReadingStaysWhereItWas` (no chapters, the first card straddling: the second card stays the top row and within 4 pt of where it was), and the width road's `fromTheTopOfTheBookAWidthChangeLeavesThePageAtItsTop` (in the same suite type: a narrower window moves the column's measure; the page stays at its top). Test-only; the fixture gains `chapters:` (the R2-2 test's closure takes one more argument, its body unchanged). Built: `build-for-testing` green (`App/Variorum/DerivedData/vx1101-b1-bft1.log`, no warning in the file). **Expected at the stage on `32cd4c290`: all four RED at their `#expect`s, the R2-2 test GREEN** (premises `#require`d — a failed `#require` is a premise failure, not a confirm). **P-A2 — the FIX (`144f03640`, below).** |
| A — the fix (P-A2) | DONE (`144f03640`) — see "Piece A — the record" below the table. Headless: the place rule's table `OutlinePlaceKeepingTests` **5/5 green** in a scratch package over the real `OutlinePlaceKeeping.swift`; `build-for-testing` green on the fix's tree (`App/Variorum/DerivedData/vx1101-b1-bft2.log`; the only warnings in a touched file are the two pre-existing `outlineSpace` Sendable lines in `BookView.swift`). PENDING the stage: the four pins GREEN on the fix, red on `32cd4c290`; R2-2's pin still green |
| B — VX-1103 "non-rule tags", offered only on a gathering | DONE (`ae685ed6a`) — a ruled feature, so state and table pins, not red-on-old. **The rule (core, beside `BookTagsShown` in `Sources/VariorumCore/Domain/NotePlacingTags.swift` — the phone's twin reads it):** `BookTagsShown.offered(on: ReadingKind)` — a gathering's three positions, a book's two (hidden · all tags), by the reading's KIND, never by whether it has a rule (P-1036-B2-6's reading); `position.shown(on:)` — an offered position is itself, the middle position on a book shows ALL tags (**PROVISIONAL P-1101-B1-2**, the brief's pick: the page it always drew there; alternative: it reads as hidden). Reading rewrites nothing; a pick stores as today; a book un-bound into a gathering reads "other" as the middle position again. **The stored spelling stays "other"** (no migration, no rewrite); **the Swift case keeps its name `otherTags`** (my call, the brief's leave: renaming would move every pin naming it for no reader's gain — the case's doc now says its words are "non-rule tags"). **The face** (`Features/BookView/BookTagsSwitch.swift`): `BookTagsSwitch` takes `kind: ReadingKind?` (nil before the book's row lands → a book's two, which is also what the pills draw until a gathering's rule is read) and renders the rule's offer and shown position — no per-view decision (P-1); both hosts hand `structure.reading?.kind` (the Outline's title row in `BookView.swift`, the List's top in `BookListView.swift`). **The words:** the menu row "Non-rule tags", the chip "tags: non-rule" (**PROVISIONAL P-1101-B1-1**, the brief's pick; alternative "tags: non-rule tags"); Terminal lowers them through `tokens.chromeLabel` as before. **The help line, per kind** (`BookTagsSwitchCopy.help(on:)`): a gathering's — "Show each note’s tags on its card — all of them, or the non-rule tags only (every tag but the ones that place the note in this gathering). A way of looking: remembered for this gathering on this Mac."; a book's — "Show each note’s tags on its card. A way of looking: remembered for this book on this Mac." ⌘⇧I unchanged (hidden turns to all tags). **Every other speaker:** the only rendered speakers of the old words were the switch's copy and **`Features/WhatsNew/ReleaseNotes-1.6.md`** line 24 ("hidden, other tags, or all tags. "Other tags" leaves off…") — corrected to the plain fact ("hidden or all tags, and on a gathering also non-rule tags, which leaves off the tags that already place a note there") **FOR THE ORCHESTRATOR: this is release-notes copy, which goes to her in chat before 1.6 — the line is changed only so the tree is not false; the wording is hers to approve.** No lesson, tutorial, tour step or `MCPSession.instructions` text speaks the switch (grepped `App/`, `Shared/`, `Sources/`): **no field-guide content changes.** Code comments naming "other tags" refer to the kept case name and stay. **Evidence:** core `swift test --filter NotePlacingTagsTests` **17 tests in 1 suite green** (the two new: `aGatheringOffersThreePositionsAndABookTwo`, `aStoredPositionShowsWhatItAlwaysDrewOnEachKind`); `BookTagsSwitchTests` updated to the ruled words (the chip, the menu per kind, the help per kind, the rejected word gone, the face's kind) — the stage's; `build-for-testing` green (`App/Variorum/DerivedData/vx1101-b1-bft3.log`; no new warning). **Stage suites:** `BookTagsSwitchTests · BookCardTagsTests · BookTagChordTests · BookReadTitlesTests · BookListMountedTests · BookListRowsTests · WhatsNewTests · VX343WhatsNewCaptureTests · VersionSchemeTests` + the phone suites at the merge gate (a core Domain rule gained two functions; no phone code reads them yet) |
| C — VX-1106 the mode row at one height in every mode | IN-PROGRESS — **the trace (by reading, settled):** the masthead (`BookView.bookMasthead`) is a bare `@ViewBuilder` — the title line, the mode row (`BookMastheadModeRow`), `lookDoors`, Read's controls row, the Index grouping control and the state chip are SEVERAL views, not one. Beside every mode but Index it sits in the navigator's `VStack(alignment: .leading, spacing: 6)` (`BookView.navigator`), so its children stand 6 pt apart. In Index the navigator steps aside (`SideColumn(shown: structure.mode != .index)` — line ~342) and the Index column hosts the masthead as `masthead().padding(.horizontal, 14).padding(.top, 12).padding(.bottom, 8)` (`BookIndexView.column`) — and a modifier on a multi-view builder applies to EACH view: every child wears its own 12 pt above and 8 pt below inside the column's `VStack(spacing: 0)`, so the row stands 8 + 12 = 20 pt under the title line instead of 6 — **14 pt lower in Index only** (her "about 13"). The title line itself sits at the same 12-pt inset in both hosts (the navigator's `.padding(12)`; the Index column's `.top, 12`), so the whole difference is the gap. **P-C1 — the PIN, with its probe, ALONE (this commit):** `BookMastheadProbe` gains DEBUG-only `titleLineFrames` / `modeRowFrames` / `modeRowTops` (the window-space rectangles of the title line and the row, keyed by the book; every top the row reported since `forgetRowTops`, bounded at 64), recorded by two DEBUG `onGeometryChange` modifiers in `bookMasthead` — no layout or behaviour change. The hosted pin `BookMastheadRowHeightTests/theModeRowSitsAtOneHeightInEveryMode` (both voices): at the default window and with both columns at their floors and the dial wrapped (a "Major revision ↓" look — `#require`d two lines), through the tabs' own act (`BookOutlineGeometry.modeDoors` → `switchMode`) List → Index → Book → Read → Outline → Index → Outline: the row's gap under the title line is ONE value (±0.5 pt), its top one value per width, and no switch reports the row at another top on the way. Built: `build-for-testing` green (`App/Variorum/DerivedData/vx1101-b1-bft4.log`, no warning in the new or touched files). **Expected at the stage on THIS commit: RED in both voices** (Index's gap 20 vs 6, its top 14 pt lower; the `VX-1106 ROW` line prints every step). **P-C1b — the probe moved (`b8af27fc4`, still pins-only):** `12720dd17` put the row's `#if DEBUG` modifier between the row and `lookDoors`, which breaks `BookMastheadSourceTests/theMastheadIsOneLayoutOverOneSetOfViews` (it scans that exact text, comments filtered, `#if` lines not). The probe now rides the TABS' `HStack` inside the row's closure through a no-op-outside-DEBUG extension (`View.bookModeRowProbe`, beside `bookOrderDialProbe`) — a modifier, so the row still lays out exactly two views, and the tabs are the five options she sees; the scan's five expectations checked by simulating its filter. **The stage's confirm tree for VX-1106 is `b8af27fc4`, not `12720dd17`.** |
| C — the fix (P-C2) | DONE (`8a659a42f`) — **the cause, not the symptom:** `BookView.bookMasthead` is now ONE view, a `VStack(alignment: .leading, spacing: BookNavigatorLayout.mastheadSpacing)` over its parts (`bookMastheadParts` — the old builder, every line unchanged); the navigator's own stack reads the same named constant (6, as before), so the navigator lays out exactly as it did, and a host's padding — the Index column's `.padding(.horizontal, 14).padding(.top, 12).padding(.bottom, 8)` — now frames the masthead ONCE. No per-mode padding anywhere. **A consequence, stated:** in Index the lines under the row (the look's doors, the grouping control, the state chip) stand 6 pt apart as in every other mode instead of 20, so the Index column's header and list sit higher by 14 pt per line removed (the brief's "fix the cause" — one masthead in every host). **Evidence:** `build-for-testing` green (`App/Variorum/DerivedData/vx1101-b1-bft7.log`, only the two pre-existing `outlineSpace` warnings in `BookView.swift`). **For the stage:** the confirm — `-only-testing:VariorumTests/BookMastheadRowHeightTests` RED at `b8af27fc4` in both voices, GREEN on the fix. **Behavioural revert on the final tree** (commit first, revert, run, `git checkout --`, `git diff` clean): in `Features/BookView/BookView.swift` replace `bookMasthead`'s body `VStack(alignment: .leading, spacing: BookNavigatorLayout.mastheadSpacing) { bookMastheadParts }` with `bookMastheadParts` alone → RED (Index's row 14 pt lower). Neighbours to run: `BookMastheadModeRowRuleTests · BookOrderDialNamesTests · BookMastheadStableWidthsTests · BookMastheadModeRowMountedTests · BookMastheadMountedTests · BookMastheadSourceTests · BookMastheadFitsItsColumnTests · BookMastheadTitleLineRuleTests · OutlineRoomTests · BookNavigatorFloorTests · BookIndexColumnHeightsTests · BookIndexColumnTests · BookIndexGroupingTests · BookIndexEditingTests · BookIndexLandingTests · BookFilterBarTests · BookArchivedLineTests · BookCollectingDoorsTests · BookRedesignMountTests · ModesSherlockMeasureTests · TourSpotlightTests · TourEngineTests · TutorialCurrencyTests` |
| D — VX-1104 the long title's hover-intent lead | NOT-STARTED |
| P-final — the stage list (TYPES), the revert recipes, the PROVISIONALs, the headless tally | NOT-STARTED |

#### Piece A — the record (VX-1102)

**The mechanism, traced by reading (settled):** `BookView.outlineAnchorMoved` keeps `landingBox.topRow` — the realized row nearest the page's top edge at or below it. The book's title block (name · expand all · collapse all · the tags switch) is not an anchor, so at the top of a chaptered book that row is the first chapter's heading, about 100 pt down. Both re-stand roads then re-landed it through `landOutline`, whose act is `proxy.scrollTo(id, anchor: .top)`: the row goes AT the edge. That is her place only when the row already sat there (a page a landing settled — R2-2's own pin). From the top it scrolled the title block away (her report); with the first row partly scrolled it pulled the next row up to the edge though nothing above had changed height. A re-stand can move what she sees only through rows ABOVE the edge that change height (a row's own growth is downward and the page keeps its offset — R2-2's measured premise).

**Options (the brief's two, and the pick):** (a) a GUARD alone — leave the page when it stands at its top or when no note row stands above the edge, else the shipped snap: exact for her report and for a heading above the edge, but a card straddling the edge would still pull the next row up by its offset; (b) a KEEP re-land alone — always re-land the top row at its old top: right everywhere on the switch road, but it starts a landing (the follower frozen through the hold) on every move even with nothing to correct, and on the width road at the top it would scroll the title block by the title's own rewrap; **(c) PICKED — both, by one pure rule** (`Features/BookView/OutlinePlaceKeeping.swift`, its header carries the trace): the page at its top → leave (every road); the switch road with no note row above the edge (the title block and headings, which a move never resizes) → leave; the row already at the edge → the shipped snap (R2-2's proven act, unchanged); a note above the edge and the row below it → KEEP it at its own top. The width road below the top keeps 13u2b UNIT 1's snap (see the sweep). Not a PROVISIONAL — the brief names the behavior; this is its shape.

**The fix as built:** the rule (`OutlinePlaceKeeping.decide` — scalars in, `leave` / `land` / `keep` out); `BookView.relandAfterRestand(_:_:)` asks it from both roads (`.onChange(of: cardTags.position, initial: true)` keeps R2-2's three guards; `.onChange(of: model.outlineContentWidth)` keeps `previous > 0`), reading the page's own facts (`landingBox.page.scroll.offset`, `topRow`, the first note row's reported top via `firstNoteOnPage()`); the KEEP home is the Outline landing's third home beside the row top and VX-680's block (`OutlineLandingBox.rowHome` + `landOutline(…, keepingTop:)`): the row's reports carry `top − kept` while it homes (`outlineAnchorMoved`), the seed is set to that distance before the landing (a row that never moves reports nothing), the act moves the page by the distance (`BookView.scrollPage` — AppKit's own clip-view scroll, the road VX-680's `scrollToVisible` and the suites' `scrollPage` already move this page by; it carries no scroll phase, so it is never read as her hand), and the row's true top goes back to the seed table at the end (`finishRowHome` — the block home's duty). The first aim runs before the move's layout has reported, so its distance is 0 and a page with no reason to move never does. The page's scroll view is reached through a one-point probe in the column (`OutlinePageScrollProbe`, read at each act); a page the probe cannot reach keeps the shipped snap. A DEBUG trace line `RESTAND <road> offset=… <decision>` names each decision. No editor-seam, `Sync/`, custody or schema line; `LandingAuthority` untouched.

**The class sweep (every re-land road × host; "from the top" and "the first row partly scrolled"):**

| Road × host | From the top of the page | The first row partly scrolled |
|---|---|---|
| The tags switch × Outline | MOVED on the old tree (the first heading snapped to the edge — her report) → **FIXED** (`leave`); pin `fromTheTopOfTheBookASwitchMoveLeavesThePageAtItsTop` | MOVED on the old tree (the next row snapped up to the edge) → **FIXED**: a heading above the edge → `leave`, pin `withTheFirstHeadingPartlyScrolledASwitchMoveLeavesThePageWhereItWas`; a card above → `keep`, pin `withACardAboveTheTopEdgeTheRowSheWasReadingStaysWhereItWas` |
| ⌘⇧I × Outline | The switch road: `takeTagRequest` → `cardTags.setPosition(.allTags)` → the same `.onChange`; its second half, `openField`, sets the field's note and reads counts — no reveal → **FIXED by the same fix**, covered by the same pins (the shared road) | Same |
| ⌘⇧I × List / Read / Index / Book (it turns to the Outline) | **SAFE** — R2-2's mount guard (`previous != position`): the Outline mounts at the new position and the mode switch's own carry lands | Same |
| The tags switch × List (`BookListView`, the switch at its top) | **SAFE** — the List has no re-land road; a page at its top has nothing above its edge (the controls row keeps its height — only the chip's words change) | **NOT FIXED — a different mechanism, STOPPED and reported.** The List has NO re-land road at all, so rows above the edge gaining or losing their pill row move what she sees uncompensated (by reading; not verified by a hosted run). The fix would be a landing for the List — its own design, a ticket |
| Width × Outline (`.onChange(of: model.outlineContentWidth)`) | MOVED on the old tree (the same snap) → **FIXED by the same guard** (`leave`); pin `fromTheTopOfTheBookAWidthChangeLeavesThePageAtItsTop` | **UNCHANGED, STOPPED and reported:** every row reflows on this road, so a re-land is owed and 13u2b UNIT 1's snap stands (it moves the page by the top row's distance below the edge). Keeping the offset here is a different design, not the same guard: the road fires continuously through a resize drag and supersedes any landing in flight, so a keep home re-captured mid-drift would creep (it wants "reuse the pending home") — a ticket |
| Typography / tokens × Outline (`restandOutlineHeights`) | **SAFE** — no re-land road; a page at its top keeps offset 0 and nothing stands above its edge | **NOT FIXED — QUESTIONS #115(b), recorded and unbuilt since 13u2b:** the voice road re-lands nothing, so the title block, headings and cards above the edge reflow in the new type and the page moves. A missing re-land with #115(b)'s own guards — a different mechanism, STOPPED and reported |

**For the stage (hosted):** `-only-testing:VariorumTests/BookTagsSwitchPlaceTests` and `-only-testing:VariorumTests/OutlinePlaceKeepingTests`. **The confirm:** at the pins-only commit **`32cd4c290`** the four VX-1102 tests are RED at their `#expect`s (the `VX-1102 …` lines print the offsets and tops) and R2-2's `aTagsSwitchMoveLeavesTheRowAtTheTopOfThePageWhereItWas` is GREEN; on the fix all five GREEN. **Behavioural reverts on the final tree** (commit first, revert, run, `git checkout --` the file, `git diff` clean): (1) in `Features/BookView/OutlinePlaceKeeping.swift` `decide`, replace the body with `guard let topRow else { return .leave }; return .land(anchor: topRow.id)` → all four VX-1102 pins RED and `OutlinePlaceKeepingTests` RED (the old snap, everywhere); (2) the keep arm alone: in `BookView.relandAfterRestand`, make `case .keep` `return` → `withACardAboveTheTopEdgeTheRowSheWasReadingStaysWhereItWas` RED (the grown card above pushes the row down). Neighbours to run (what the change touches): `BookOutlineLandingTests · BookOutlineTravelTests · BookOutlineViewedTests · OutlineLandingTeardownTests · LandingAuthorityTests · LandingFloorTests · BookIndexToOutlineBlockLandingTests · BookCardTagsTests · BookTagChordTests · BookCardHeightStabilityTests · BookOutlineHeightsTests`.

## 9. The kickoff (2026-11-28)

Her words at the kickoff, verbatim: "hi fable, I want you to be the /architect-phase orchestrator for an umbrella of fixes before 1.6 is released:  vx-1101. I want this session to culminate in releasing 1.6. Start by getting that code running and in progress, then once all of that is underway, we will work through all of the other handoffs involved in 1.6 together. the coordinator is nov28"

And, as the plan was being written: "also - these are the tickets filed by 1036. which of these do you think should be riders?" — answered in §5; her word on the set is pending.

The ticket named `/run-phase`; she picked `/architect-phase` at the kickoff (the shape is hers to pick each time). The cast is the standing default (§2), stated to her at the kickoff.

The coordinator's answers at the kickoff (nov28, 2026-11-28): REQUEST 1 noted; VM-260 holds the stage for its whole-Mac merge gate and merges next — merge main in after it lands; this run's merge gate is the whole Mac target on a tree containing that merge, plus the phone suites if `Shared/` is touched; walks export the Debug prefs before and diff after (`defaults import` merges), the per-book switch keys ending as they began or reported; the put-back proposal stands and waits for her word.
