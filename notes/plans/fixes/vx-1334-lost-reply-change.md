# VX-1334 — a change made right after an upload whose reply was lost is kept

**STATUS: OPEN (2026-12-23).** `/architect-phase`, one ticket. Branch `vx-1334-lost-reply-change`, worktree `~/dev/variorum-vx-1334` (the Pro). Cast: Fable orchestrates; `opus-implementer` builds, `opus-reviewer` cold-reviews, both at xhigh, one at a time. The window's one `Sync/` slot was granted by the stage coordinator on 2026-12-23. Nothing of this effort merges into `main` before the 1.7 release; it builds to ready-to-merge and queues.

## FOR A LATER READER

*Written at the closeout. Until then: section 8 (LIVE STATUS) is the state, sections 2 to 4 are the mechanism, the design and her rulings as they stand.*

## 1. Kickoff, for a fresh session

Read, in this order: `CLAUDE.md` and its loaded canon; `notes/SyncSpec.md` whole; `notes/sync-postmortem-fragments.md`; `notes/SessionResiliencyProtocol.md`; this file whole (the effort is open, so whole, not only the first section). Then `git -C ~/dev/variorum-vx-1334 status` and `git log --oneline -8`, and section 8 here. The ticket is VX-1334 on the Linear board; the sibling it must not swallow is VX-1279. Nothing is built before section 4 holds her ruling.

## 2. The mechanism (traced in the code, then confirmed by a probe)

**The state.** A device sends a row to the server. The server accepts it and stores it at the next version. The reply never reaches the device: the connection drops, or the app is suspended or quit while the request is out. The device's copy keeps its old version number and stays in the outbox. She then changes that row again.

**Road 1, the next download.** `SyncEngine.pullRound`'s row loop finds the row in the outbox and the arriving row's version above the local one, so it calls `merge` (`Sync/Merge.swift`). The merge starts from the server's row (`var merged = server`) and lets nothing of the local row ride except a delete mark, the Journal's delete mark, a fold pointer, and the text rescue. The row that lands equals the server's, so the outbox entry is cleared. Her later change is gone from this device and will never upload.

**Road 2, the next upload, when it runs before a download sees the row.** `push` sends the changed row at the stale version. The server refuses it and answers with its current row, which is this device's own earlier upload. The same `merge` runs, with the same result. The scheduler's round downloads before it uploads, but the server hides rows written in the last two seconds from a download (SyncSpec §5, the visibility horizon), so a quick retry takes this road.

**Why the standing guard does not catch it.** The download path already refuses to merge a row that is "not newer than local state" (SyncSpec §5, the echo guard: `item.row.syncVersion > local.syncVersion`). That protects a row whose reply arrived, because the reply raised the local version. With the reply lost the local version is still behind, so the device's own upload comes in looking like the server's newer truth.

**Text.** For `variant.working_text` nothing is deleted: `rescueLosingText` gives the row to the server's text, which is her older text, and moves her newer text into a `conflict` take. She sees her words go back and a conflict take appear, with no second device involved.

**What the ticket says, and what is true.** The ticket describes a new row's first upload (found by the tag fold's randomized test, seed 131; pinned for a tag's colour and a note's title in `LostReplyChangeTests`). The same thing happens to a row that was synced long ago. Typing in a note stamps the note's own row, so the note's row rides nearly every upload: lose one such reply, retitle the note, and the title is dropped.

**The probe** (the orchestrator's throwaway test on `1dd1a0d53`: two clients, the fake server, the fault-injecting transport, the production engine; never committed). Its lines:

```
P1 acked=1 server=2 local=1 pull(applied=0 merged=1) title=first queued=false      final A=first B=first
P2 push(accepted=0 rejected=1) title=first queued=false                             final A=first B=first
P5 typingQueuedTheNoteRow=true titleAfterPull=draft                                 final A=draft B=draft
P3 pull(applied=0 merged=2) text=[One. Two.] conflicts=1     final A=[One. Two.] B=[One. Two.] conflictsA=1 conflictsB=1
P4 push(accepted=1 rejected=2) text=[One. Two.] conflicts=1  final A=[One. Two.] B=[One. Two.] conflictsA=1 conflictsB=1
```

- P1: a note already synced; a retitle to "first" uploads and its reply is lost; a second retitle to "second"; the next download drops "second" and both devices end on "first".
- P2: the same, with the upload running first: the refused upload drops "second".
- P5: she types in a synced note (the note's row is queued by the typing), that upload's reply is lost, she retitles the note "final": both devices end on the old title "draft".
- P3, P4: she types "One. Two.", the reply is lost, she types on to "One. Two. Three.": on both roads the take goes back to "One. Two." and a conflict take holds the longer text, on both devices.

Batch 0 turns each of these into a pin (section 9).

**Where this was already known in part.** `notes/sync-postmortem-fragments.md`, lesson 2 ("lost-ack echo"), covered the retry of an UNCHANGED row: the refused row comes back byte-equal and nothing is minted. `FaultInjectionSyncTests` pins that. A row changed between the lost reply and the retry was never covered.

## 3. The design memo — what the rule should be

### 3.1 What she should get

After an upload whose reply was lost, whatever she changes next on that row stays on the device, uploads at the next sync, and reaches her other devices. Her text is not moved into a conflict take against herself. Nothing is shown, because nothing went wrong from where she sits. Done means both devices end on her later change.

### 3.2 The options

**A. The device remembers what it sent (recommended).** Before each upload call the device writes down, for every row in the call, a short check value of the row as sent (a digest of its synced columns in a canonical form). When a row with a change waiting meets a server row, on the download or on a refused upload, the device first compares the server's row with what it wrote down. If they are identical, the server's row is this device's own upload: the local row stands whole, takes the server's version number, stays in the outbox, and uploads. If they are not identical, everything runs exactly as today.

The rule in one sentence: **a row arriving from the server that is identical to a row this device itself sent is not news.**

- Covers new rows and rows synced long ago, both roads, every table, text included.
- Fires only on identity. A wrong "this is mine" would need the server's row to equal what this device sent, and then the server holds nothing the device did not already have. When the comparison is unsure, the device does what it does today.
- Needs one small local-only table on each device (the class of `sync_row_seq` and `sync_pull_stage`): a local migration, no column on the server, no lockstep event, the marker stays 16, nothing to deploy.
- Cost: one small local write per upload call, and one indexed read per arriving row that has a change waiting. Nothing grows with the library (P1).

**B. The ticket's proposal: judge by version numbers.** A row this device has never had acknowledged (local version 0) meeting the server's first version (1) keeps the local row whole.

- Fixes only a new row's first upload. P1, P2, P5 and the text cases stay broken, and those are the everyday ones.
- Has the corner the ticket named, and a second one. Version 0 against version 1 does not prove the server's row is this device's upload: after the server's tables are emptied and re-filled by another device, and on a left-behind device's reload (`resyncReinitialize` sets every local row to version 0), the server's first version is another device's copy. Under B this device's older copy would then be kept and uploaded over the other device's newer one. She would have to rule what happens there.
- Needs no table.

**C. Leave the rule and say something when a change is dropped.** Recorded for completeness. It keeps the loss.

### 3.3 The edges under A, enumerated

| # | Case | What happens under A |
|---|---|---|
| E1 | A new row; its first upload's reply is lost; she changes it (the ticket's shape; the two pinned tests) | Her change stays, uploads, both devices end on it |
| E2 | A row synced long ago; an upload's reply is lost; she changes it (P1, P2) | The same |
| E3 | She types, that upload's reply is lost, she retitles the note (P5) | The same. The note's row carries a number the wire writes two ways (5.0 and 5), so the comparison reads numbers by value |
| E4 | Text (P3, P4) | The take keeps her newer text. No conflict take is minted |
| E5 | She deletes the row after the lost upload | It stays deleted (as today) |
| E6 | She uploaded a delete, its reply was lost, she put the thing back | It stays put back, and the put-back uploads. Today the delete wins and her put-back is undone |
| E7 | Two uploads' replies lost in a row, then a change | Each returning copy is one she sent: her newest row stands |
| E8 | An upload that only half landed (the randomized test's shape) | Rows that landed are recognized when they return. Rows that did not land upload again as before |
| E9 | Another device changed the same row in the gap | The server's row is not identical to anything this device sent, so today's rule runs: the server's row wins whole (a delete mark and the text rescue aside). This effort does not change it. It is VX-1279 |
| E10 | The server emptied and re-filled; a left-behind device reloading | What was written down is cleared by the reload, and another device's rows match nothing this device sent: today's rule runs. The corner the ticket named does not arise |
| E11 | The app quits, or the phone suspends it, while the upload is out | The check value was written before the call, so it is there at the next launch |
| E12 | A library restored from a backup or opened as a copy on another Mac | The copy carries what was written down, like the outbox it already carries. A match still means the server holds only what that store once sent |
| E13 | A purge | The purged family's check values leave with it |
| E14 | The apply-time repairs (SyncSpec §7) | A recognized own upload changes no local row, so no repair has anything new to do. An unrecognized row lands through `merge` and every repair runs as today |
| E15 | A check value that fails to match because of how the server wrote a value back | That row falls back to today's behaviour: the bug remains for it and nothing new breaks. Guarded by comparing numbers by value, by pins that pass rows through the wire's JSON coding, and by one real round at the gate |

### 3.4 What stays exactly as today

- Two devices changing one row (E9): VX-1279. A's record of what was sent is not a record of which fields changed, and this effort makes no rule for two devices.
- Every repair in SyncSpec §7, the tombstone rules, conflict-as-variant between two devices, the round's order, the wire, the server.
- What the app says: no new message, receipt or status.

### 3.5 Canon lines that change if she rules A (applied at the closeout, exactly as ruled)

SyncSpec §3 (the new local-only table), §4 (the check values written before the call; a refused upload whose current row is this device's own), §5 (the echo guard's second half), §6 (the metadata row's sentence and the text row's); AppSpec §7's local-only list. The dated narrative goes to `notes/AppSpecRecord.md`.

## 4. Her rulings

*None yet. The call (section 3.2) and the riders were put to her on 2026-12-23 in this effort's tab. Her words land here the turn she gives them, as R-1334-1 onward.*

## 5. Acceptance — one unit, and its evidence

**The unit:** a change made right after an upload whose reply was lost is kept, and both devices end on it.

**The evidence, each of a kind that is not the fix checking itself:**

1. **The failing replays first** (batch 0): the pins of section 9, red on the tree as it stands, each held as a known issue naming this ticket. After the fix the same pins pass as plain expectations, each ending with both devices byte-identical AND on her later change.
2. **The randomized tag-fold test** (`TagPathFoldSoakTests`) with its set-aside for this class removed (the ORACLE's I5 exclusion and its `unacknowledged` ledger), green on the default seeds and on seeds 1 to 1000. That oracle was written before this fix and by another run.
3. **The pins that must not move** (section 9, the documenting pins): two devices changing one row; the reload; the server emptied and re-filled. Green before and after.
4. **The whole core package**, then the hosted suites that drive real rounds on the Mac and the phone, at a stage window.
5. **One real round on the real server**, on the dev store's test accounts (`Tools/WalkKit/first-run-walk.sh`). Main's builds speak marker 16 and production is at 15 until the 1.7 release's server update, so this can run only after that update. The merge waits for the release anyway.

## 6. Environment traps (binding; every batch brief carries this section verbatim)

- Work ONLY in `~/dev/variorum-vx-1334` on branch `vx-1334-lost-reply-change`. Never switch `~/dev/variorum` off `main`; never commit from it.
- Instance checks use the bracket form so the pattern cannot match itself: `pgrep -fl '[V]ariorum.app/Contents/MacOS'`, and discriminate by PATH (the test host matches mid-run). A real-store instance (`/Applications/Variorum.app`) is never opened, quit or killed. No Release build and no `/Applications` act in this effort.
- Headless `swift build` / `swift test` on the core package never needs the stage; a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`. EVERY `xcodebuild test` run, every simulator boot and anything on screen needs a HELD stage claim: the ORCHESTRATOR requests it from the stage coordinator (claim `vx-1334`). An implementer never claims the stage itself; it ends its turn with the hosted runs listed as OWED and the exact `-only-testing` TYPE names. `xcodebuild build-for-testing` compiles without the runner and needs no stage.
- Mac tests from `App/Variorum/`: `xcodebuild -scheme Variorum -destination 'platform=macOS'` with suite-level `-only-testing` (TYPE names, as a zsh ARRAY); confirm the "Test run with N tests" line; "Executed 0" is no verdict; "Restarting after unexpected exit" means a missing verdict. Never add a custom build configuration. zsh `pipestatus`.
- Swift Testing's "Test run with N tests" counts skipped tests: read the `skipped` lines before claiming a gated suite ran.
- A build is stopped only by the PID your own command started. Never `pkill` or `killall` by pattern.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commits, never bypassed); the batch record's LIVE STATUS written at the START and flipped in the same commit as each piece; unverified claims marked PENDING; synchronous foreground waits only (poll a log with a `grep -q … && break; sleep 5` loop; never end a turn waiting on a background run); never spawn subagents except ONE Sonnet at a time for external facts, read-only; commit before any behavioural revert, announce the revert in the record first, restore with `git restore --staged --worktree <file>` and verify by `git diff`.
- Other sessions share this machine and other worktrees share this repository: stage and commit by explicit path only, never `git add -A` or `git commit -a`.
- Commits: no attribution trailer of any kind. The repo is PUBLIC: every commit message and note is public copy; placeholder vocabulary for identifiers.
- **The server is UNTOUCHED.** No PAT use, no Supabase act, no deploy, no production read. The integration suite (`SupabaseIntegrationTests`) stays env-gated and is not run.
- The dev store (`io.lduarte.Variorum.debug`) is the only store any walk or hosted test touches. The `mcp__variorum__*` tools reach her REAL app and are never called.
- A fix needs a self-traced concrete mechanism; every bug-class fix lands with a red-on-old pin verified by behavioural revert; a pin green on both sides exposes the finding as hollow: record it, do not fix it. Ambiguity that does not gate the core: build the most spec-defensible option, mark it PROVISIONAL (ids `P-1334-B<n>-<k>`) with the alternatives beside it. Ambiguity that gates the core: STOP and report.
- Comments in code follow CLAUDE.md's comment rule (what is true now and why, at most one pointer; no dates, no her-words, no round ids, no tombstones). Test ORACLE explanations are always kept.
- Out of this effort's hands, STOP if reached: custody or keychain code; an editor-seam file; anything under `Server/`; any §7 repair's rule or rank; a merge rule for two devices changing one row (VX-1279); any face or wording the app shows.

## 7. Binding principles — the 13b constitution, P-1…P-9 (copied byte-verbatim from the `/architect-phase` skill; binding in every batch, with the skill's applying notes)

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

**This effort adds:** the fix changes no door and adds none, so P-1, P-2, P-3, P-6 and P-9 bind only by exclusion: nothing user-facing is touched. P-4 has no purchase: the engine reads rows, never a broadcast. **P-7 is this effort's spine:** the failing replays come first, the randomized test is the independent oracle, and red-on-old is absolute. **P-5 is why section 3 exists:** the rule was written down whole, with its edges, before any line of it is built, and the build follows her ruling on it. P-8: cost stays with the rows of one upload call and one download, never the library.

## 8. LIVE STATUS and ledger

| # | Item | Status |
|---|---|---|
| 0a | Preflight; the worktree and branch; the in-flight row (on `main` inside `e5661b292`, carried by another effort's kickoff commit made in the same minute); the announce to the stage coordinator; the `Sync/` slot's grant; the ticket In Progress | DONE |
| 0b | The trace and the probe (section 2) | DONE |
| 0c | The design memo (section 3) and this record | DONE (this commit) |
| 0d | The call and the riders put to her | ASKED 2026-12-23; waiting |
| 1 | Batch 0 — the failing replays (pins only; no production line) | DONE — BATCH 0 RECORD in section 9: 120 new red assertions held, the put-back confirmed, the pins that must not move green |
| 2 | Batch 1 — the fix, to her ruling | NOT STARTED — waits on section 4 |
| 3 | The review ladder | NOT STARTED |
| 4 | The hosted suites at a stage window; the gate | NOT STARTED |
| 5 | The real round on the test accounts | WAITS on the 1.7 release's server update |
| 6 | Closeout (canon lines as ruled, the record's first section, the handoff, the PR queued with the stage coordinator) | NOT STARTED |

**Riders offered at kickoff** (open Castle & sync tickets near this code; hers to add): VX-969 (three apply-time repairs still rank by each device's own server sequence; the measure to move them to is already ratified), VX-1121 (a device's own pushed rows come back in its next download and cost a second download call), VX-1279 (two devices changing different details of one row; needs a design of its own). Her answer lands in section 4.

## 9. Batch briefs and records

### BATCH 0 — the failing replays (a fresh `opus-implementer`)

**Why this batch exists.** Her done-means for this effort is "the failing replay first". Section 2's probe showed the loss on five roads; this batch makes each a pin in the repo, red on the tree as it stands, before anything is fixed. **No production line changes in this batch.** It does not depend on her ruling.

**Required reading, in full:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole) · `notes/sync-postmortem-fragments.md` · `notes/SessionResiliencyProtocol.md` · this file's sections 2, 3, 5 and 6. Code: `Sync/SyncEngine.swift` (the push's reject branch, the pull's row loop and its echo guard, `recordAccepted`, `resyncReinitialize`), `Sync/Merge.swift`, `Sync/SyncSchema.swift` (`SyncRow`, `SyncValue` and its Codable), `Sync/PullStage.swift` (how staged rows are coded), `Sync/SupabaseTransport.swift` (how the real wire decodes a pushed outcome and a pulled row). Tests: `LostReplyChangeTests.swift`, `FaultInjectionSyncTests.swift`, `Support/FaultInjectingTransport.swift`, `Support/SyncTestHarness.swift`, `Support/ProductionRound.swift`, and `TagPathFoldSoakTests.swift`'s ORACLE doc (I5's exclusion and the `unacknowledged` ledger).

**Deliverables, each its own commit, pushed; open `#### BATCH 0 RECORD` under this brief FIRST with a LIVE STATUS table.**

1. **A wire-shaped road for the pins (test support only).** In production a refused upload's current row and every downloaded row have passed through JSON: a whole-valued REAL comes back as an integer (`SyncValue`'s decoder tries `Int64` first), and the note's row carries one (`churn_accumulator`). The fake server hands back its in-memory rows on the reject road. First READ and RECORD what the real transport does to a row in each direction (`SupabaseTransport`'s encode and decode; the server answers `to_jsonb(row)`), and what the pull stage does. Then give the pins a transport wrapper under `Tests/VariorumCoreTests/Support/` that passes pushed outcomes' current rows and pulled windows through the same JSON coding the real transport applies, composed with `FaultInjectingTransport`. Show with one small test that a whole-valued REAL reaches the engine as an integer through it on BOTH roads. If the fake already does this on some road, say so and cover only the gap.
2. **The red pins**, in `LostReplyChangeTests.swift` (the two existing tests stay as they are), every one on the wire-shaped road, every one asserting positive activity first (the upload landed: the server's version rose; the device never heard: its local version did not), then the state after the next round half, then `productionQuiescence` + `convergedByteIdentical` + BOTH devices on her later change. Read values outside the `withKnownIssue` closure, as the file does. Each red assertion is held as a known issue naming VX-1334.
   - a. A note synced long ago: a retitle uploads, its reply is lost, a second retitle; the next DOWNLOAD (probe P1).
   - b. The same; the next UPLOAD runs first (probe P2).
   - c. She types in a synced note, that upload's reply is lost, she retitles the note; both roads (probe P5). Arrange the typing so the note's `churn_accumulator` is a whole number at the lost upload, and say in the test why.
   - d. Text: she types, the reply is lost, she types on; both roads. Her newer text is the take's text on both devices and NO conflict take exists on either (probes P3, P4).
   - e. One whole production round (`productionRound`, the scheduler's order) after the lost reply, for one metadata case and the text case.
   - f. Two uploads' replies lost in a row, a change after each; then the round.
   - g. An upload that dies mid-chunk (`armFailNextPush(afterRows:)`): a row that landed keeps her later change; a row that did not land uploads again.
   - h. A lock: she locks a take right after a lost upload that carried that take (a second kind of metadata on a third table).
3. **One CONFIRM pin** (red confirms, green means record-only and the pin is kept as a plain expectation): she deletes a note, that upload lands and its reply is lost, she puts the note back before the next sync. Asked: the note is live on both devices at the end. Record what the tree shows, for the note's row and for its blocks, takes and placements.
4. **The pins that must NOT move** (plain expectations, green now; they hold what the fix may not change). A red one here is a finding: STOP and report it.
   - i. Another device changed the same row in the gap (A pulls B's landed row, changes a different detail, pushes; B changes its own detail; B's next round): today's outcome, whatever it is, written as the expectation, with a comment naming VX-1279 as the ticket that changes it.
   - j. The reload: device B holds older details of rows that device A has since changed and pushed; B runs `resyncReinitialize`; after quiescence both devices hold A's rows.
   - k. The server emptied and re-filled: both devices reinitialized against an emptied fake server (find how the existing wipe-and-repush tests model it), A drains first, B holds an older detail of one row: after quiescence both devices hold A's detail.
   - l. Point at, do not duplicate: `FaultInjectionSyncTests`' lost reply with no later change (empty outbox, no conflict take).
5. **Runs.** The file alone: the result line, and for each test what is red and what is held. Then the whole core package (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test --skip PurgeSweepTeardownTests`, then that suite alone — the earlier closes' shape): counts and every known issue by test name. Expected before this batch, by the last close on `main`: the Castle pair's 5, this ticket's 8, VX-1187's 2.

**Out of scope, STOP if reached:** any production line; any change to `TagPathFoldSoakTests`; the fix; a new migration; anything in section 6's last bullet.

**If a pin you expect red is green,** do not bend the test until it fails: record the script, the values and your trace of why, and report it. That is information about the mechanism.

**The record:** LIVE STATUS first; for each pin its script in one line, what the tree shows and how it is held; deliverable 1's findings about the wire; the CONFIRM pin's verdict; the two result lines; anything found outside. Your final message is a short summary pointing at the record. **The environment traps: this file's section 6, binding verbatim.**

#### BATCH 0 RECORD

**BATCH 0 IS CLOSED (2026-12-23). Not done: no teeth run for the pins that must not move (it would need a changed production line; deliverable 4 says what stands in for it), and nothing on a real server.** No production line changed. No hosted run is owed by this batch: it is core tests and test support only.

##### LIVE STATUS

| # | Piece | Status |
|---|---|---|
| R | Required reading | DONE |
| 1 | The wire-shaped road (what the real transport and the pull stage do to a row, read and recorded; the wrapper; its own small test) | DONE (this commit): `Support/WireShapedTransport.swift`, `WireShapedTransportTests` 2 of 2 green |
| 2a | A note synced long ago, two retitles, the download road | DONE (the red-pins commit): RED, held — `aSecondTitleOnALongSyncedNoteSurvivesTheNextSync`, `.download` |
| 2b | The same, the upload road | DONE (the red-pins commit): RED, held — the same test, `.upload` |
| 2c | Typing, then a retitle; both roads | DONE (the red-pins commit): RED, held — `aTitleSetAfterTypingInALongSyncedNoteSurvivesTheNextSync`, both halves |
| 2d | Text; both roads | DONE (the red-pins commit): RED, held — `wordsTypedOnInALongSyncedTakeSurviveTheNextSync`, both halves |
| 2e | One whole production round; a metadata case and the text case | DONE (the red-pins commit): RED, held — the 2a and 2d tests, `.round` and `.roundInsideTheHiddenWindow` |
| 2f | Two replies lost in a row, a change after each | DONE (the red-pins commit; tightened in this commit so each note's server copy is a different sending): RED, held — `changesMadeAfterTwoLostRepliesInARowSurviveTheNextRound` |
| 2g | An upload that dies mid-chunk | DONE (the red-pins commit): RED, held — `afterAHalfLandedUploadTheLandedRowKeepsHerChangeAndTheOtherUploadsAgain` |
| 2h | A lock after a lost upload | DONE (the red-pins commit): RED, held — `aLockPutOnATakeWhoseUploadReplyWasLostSurvivesTheNextSync`, both halves |
| 3 | CONFIRM: a delete whose reply was lost, then a put-back | DONE (the confirm-pin commit): RED, confirmed and held — `aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack`, all four roads |
| 4i | Two devices, one row (must not move) | DONE (the standing-rules commit): green — `LostReplyStandingRuleTests/anotherDevicesChangeInTheGapStillWinsTheRowWhole` |
| 4j | The reload (must not move) | DONE: green — `aReloadingDeviceTakesTheOtherDevicesNewerRows` |
| 4k | The server emptied and re-filled (must not move) | DONE: green — `afterTheServerIsEmptiedTheDeviceThatRefillsItFirstStands` |
| 4l | The pointer to the existing pin | DONE: the suite's doc comment names both `FaultInjectionSyncTests` pins |
| 5 | The runs: the file alone; the whole core package | DONE: both green; the result lines are under Deliverable 5 |

##### Deliverable 1 — what the wire does to a row (read in the code; the last line of each is what the fix's comparison meets)

- **Out.** The engine seals the encrypted columns (`SyncPayloadCrypto.encryptForWire`; a fresh nonce each time, so the same words sealed twice are different bytes on the wire), then `SupabaseTransport.push` writes each row as a `PushItem`: `columns` is bare JSON scalars, `sync_version` rides as `base_version`. Foundation's encoder writes a whole-valued REAL without its fraction: `.real(5)` leaves as `5`, `.real(-0.0)` as `-0`.
- **At the server.** `jsonb_populate_record` types the row, and both answers are `to_jsonb(t)` less `sync_version`, `server_seq`, `server_written_at` (and `owner_id` on the tables whose client row has none): `13_phase13i_wings.sql` for the push, `maintenance/vx495-pull-keyset.sql` for the pull. Three columns in the whole mirror are not text or whole numbers: `container.churn_accumulator`, `canvas_layout.x`, `canvas_layout.y` (`double precision`). A column by column read of the numbered SQL chain against the registry (a throwaway script) found every table's column set equal, so an answered row carries exactly the keys the device sent.
- **Back, both roads.** `PushResult.current` and `[PulledItem]` decode through `SyncValue`, which tries `Int64` first: `5` arrives as `.integer(5)`, `-0` as `.integer(0)`, a fraction as `.real`. The rows are opened after that (`decryptFromWire`).
- **The pull stage** (`PullStage.encode`, `rows`) passes every downloaded row through JSON once more, with the same `SyncValue` coding, before the apply reads it. So on the download road a whole REAL is an integer at the apply whatever the transport did.
- **On the device** the column's REAL affinity turns the integer back into a REAL on write, so the same row reads `.real(5)` locally and `.integer(5)` from the server: `local.columns == server.columns` is false for EVERY note's row, always (`churn_accumulator` is there at 0 too), and for every canvas position that is whole. Churn is a sum of whole character counts, so in practice it is always whole. The comparison by value is needed for the first case, not only for the typing one.
- **The fake server already does this on both roads.** `FakeSyncServer.push` stores `normalized(accepted)`, the row through JSON with the same `SyncValue` coding, and both the refused row and the pulled window are that stored row. The brief's premise (the reject road hands back in-memory rows) holds for the object but not for the numbers. The gap the wrapper covers is therefore narrow: the pins rest on the real transport's own wire types (`PushItem`, `PushResult`, `PulledItem`) and not on that detail of the fake. `WireShapedTransportTests` shows both: the wrapper alone, over a transport that hands rows back untouched; and the fake alone.
- **Not covered by any in-process test:** Postgres' own text for a `double precision` value. It prints the shortest digits that read back to the same number, so the value should hold; the real round of section 5 is the evidence (E15).

##### Deliverables 2 and 3 — the red pins

All in `Tests/VariorumCoreTests/LostReplyChangeTests.swift`, suite `LostReplyChangeTests`, on the wire-shaped road, B being the device that loses the reply. Each lost upload asserts first that the server's version of the row rose, that B's did not, and that the row is still queued (`LostReplyWorld.upload`); each next sync asserts that it met the row by the road it names (`LostReplyWorld.sync`). Then every pin settles (`productionQuiescence`, `convergedByteIdentical`, both green everywhere) and reads both devices. The two devices agree in every case; they agree on the older change.

Four roads (`NextSync`): the download alone, the upload alone, the scheduler's round, and the scheduler's round inside the two seconds in which a download does not serve a new row (the fake server's horizon). The last one is how the upload road happens in production: the round's download brings nothing and its upload is refused.

| Pin | Script | What the tree shows (every road run) | Held |
|---|---|---|---|
| a, b, e | A synced note is retitled "first", the reply is lost, retitled "second"; all four roads | B reads "first" after its next sync, nothing queued, the server not holding "second"; both devices end on "first" | 16 |
| c | Typing (+5 characters) queues the note's row, the reply is lost, the note is retitled "final"; download, upload | Both end on "draft". The typed words stand and no conflict take is minted (plain). `churn_accumulator` reads `.real(5)` on B and `.integer(5)` from the server (plain) | 8 |
| d, e | "One. Two." uploads, the reply is lost, she types on to "One. Two. Three."; all four roads | The take goes back to "One. Two." on both devices, and each holds one conflict take | 28 |
| f | Two uploads in a row go unanswered, a change after each; the round. Note one: the first lands and the second is refused. Note two: the first never reaches it and the second lands | Note one ends on "one, first", note two on "two, second"; both should be on the third title | 8 |
| g | Two retitled notes; the upload dies after one row; the landed one is retitled again; the round | The landed note ends on its first title. The other uploads again and reaches both devices (plain) | 4 |
| h | Typing in a take, the reply is lost, the take is locked; download, upload | Unlocked on both. The words stand, no conflict take (plain) | 8 |
| 3, CONFIRM | A note is deleted, the reply is lost, the note is put back; all four roads | **CONFIRMED, red.** The delete wins: the note's row, its block, its take and its placement are each back on the delete's stamp after B's next sync, and on both devices at the end. The note is in the Trash; its words are intact there and can be put back again | 48 |

**How they are held.** One assertion to one known issue (`held`), the value read before the issue opens. 120 new, with the two older tests' 8 that makes **128 known issues for this ticket, where the last closes counted 8**. When a road is mended, or part of one, the run fails with "Known issue was not recorded" at the exact line.

**The control (thrown away, never committed).** The same scripts with every reply arriving: all 120 held assertions of the new pins reported "Known issue was not recorded", both devices settled byte-identical, and the only plain expectation that failed was pin f's reading of what the server holds after a refusal, which cannot happen when the replies arrive. So each expectation can be met, and each red comes from the lost reply alone.

##### Deliverable 4 — the pins that must not move

Suite `LostReplyStandingRuleTests`, same file, all plain, all green on the tree as it stands. None is red, so there is nothing to stop for.

| Pin | Script | Today's outcome, written as the expectation |
|---|---|---|
| i | B's retitle "first" lands unheard; A downloads it, dates the note, uploads; B retitles "second"; B's round | The server's row wins whole: "first", with A's date, on both; B's "second" is dropped with nothing left queued. The comment names VX-1279 |
| j | B's retitle and take label land unheard; A downloads, changes both, uploads; B runs `resyncReinitialize` | A's title and label on both, no conflict take |
| k | A holds a newer title; the server is wiped and both devices reinitialize (the existing wipe tests' shape); A uploads first, so the row is at the server's version 1 while B's older one is at 0; B's round | A's title on both |
| l | Pointer only, in the suite's doc comment | `FaultInjectionSyncTests`' two pins for a lost reply with no later change |

Their teeth are by reading, not by a run, since a run would need a changed production line: k's versions (0 against 1) are exactly a new row's lost first upload, so option B's rule by version numbers would keep B's older title and turn it red. Batch 1's reverts can show it.

##### What the pins say about the fix (facts for batch 1; no decision taken here)

1. **One check value per row is not enough.** Pin f shows both halves. After a lost reply the row's base is stale, so every later upload of that row is refused until B learns the version; the server then holds an EARLIER sending than B's last. And when the first upload never arrived, it holds the last. The device cannot tell which, so what it wrote down has to survive a second upload of the same row, until the row's version is learned. Section 3.2's text ("for every row in the call, a short check value") does not say this, and E7 depends on it.
2. **Every note's row needs the comparison by value**, not only one she typed in: `churn_accumulator` is a REAL at 0 as well. A comparison of raw `SyncValue`s would pass the text and lock pins and fail every note pin.
3. **A put-back of a row B never heard was accepted meets an earlier guard.** `push` defers a refused row whose current state is a tombstone while the local row is live at version 0, before any merge. By reading, that is safe (the row stays queued and the next download meets it), but the own-row question then has to be answered on the download. Not pinned: the confirm pin's note was synced before, so its version is not 0.
4. **The two standing "only this column differs" checks** (`textIsTheOnlyDivergence`, `colourIsTheOnlyDivergence`) compare raw values across the wire too. Neither `variant` nor `tag` has a REAL column, so neither is affected.
5. **A candidate for batch 1's standing pins,** not built because the brief did not name it: pin i's shape with text (A types over B's landed words, B types on), where today's outcome is a real two-device conflict take that must keep being minted.

##### Deliverable 5 — the runs

- **The files alone** (`swift test --filter "LostReply|WireShaped"`): `Test run with 14 tests in 3 suites passed after 0.484 seconds with 128 known issues.`
- **The whole core package, first run** (at `a27354510`, before pin f was tightened; width 24, `--skip PurgeSweepTeardownTests`): `Test run with 4822 tests in 676 suites passed after 513.703 seconds with 135 known issues.` No issue outside the known ones: this ticket's 128, the Castle pair's 5 (`theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` 4, `theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` 1), VX-1187's 2 (`twoDevicesPrinceSeedsMeetingAtSignIn`). The count includes gated suites that were skipped (the measurement probes, and `basicOfflineEditsConvergeOverTheRealServer`, which needs a real server and was not run).
- **`PurgeSweepTeardownTests` alone:** `Test run with 4 tests in 1 suite passed after 3.727 seconds.`
- **The whole core package, final run** (at `41985ee70`, the same command): `Test run with 4822 tests in 676 suites passed after 171.410 seconds with 135 known issues.` The same three sets: 128, 5 and 2; no other issue.

##### Found outside the batch

Nothing that needs a ticket. The one correction is to this file's own text: the brief said the fake server hands back in-memory rows on the reject road; it does, but it stores them already passed through JSON (deliverable 1).
