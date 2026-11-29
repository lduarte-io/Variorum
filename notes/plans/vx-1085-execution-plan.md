# VX-1085 — Lanes in gatherings: the EXECUTION PLAN and run record

**Ticket** VX-1085 (Umbrella, Books, High) · **Branch** `vx-1085-lanes-in-gatherings` · **Worktree** `~/dev/variorum-vx-1085` (Pro) · **Shape** `/architect-phase` · **Stage coordinator** nov29 · **Design record** `notes/plans/vx-1036-organizing-inside-a-book.md` (CLOSED — §4f over §4d over §4b; rulings R-1036-1…48; mockups `notes/plans/vx-1036/`) · **Predecessors** VX-1036 (PR #31) and VX-1101 (PR #37, `notes/plans/fixes/vx-1101-inside-a-book-second-pass.md`)

**STATUS — OPEN (kicked off 2026-11-29 at her sitting; an overnight away run — she is available only at kickoff).**

---

## FOR A LATER READER

*(Written whole at closeout. Until then, the state in brief.)*

- The design is CLOSED in the design record; this file holds the run: her kickoff rulings (§2), the batches (§3), the LIVE STATUS and ledger (§7), batch briefs (§8).
- **The §12 mirror deploy is HERS and HELD** — nothing touches the server this run; §4 carries the take-over package owed to her.

---

## 1. The roster (the Linear sub-issue listing, read 2026-11-29 at kickoff — the listing is the roster)

| Member | Kind · priority | What it is |
|---|---|---|
| **VX-1111** | Bug (Suspected) · High | A book's List: moving the tags switch with a row scrolled past the top shifts the rows — the List needs a landing of its own (`OutlinePlaceKeeping` covers the Outline only). Her word: "1111 should definitely also be next". |
| **VX-1126** | Bug (Confirmed) · Medium | A book's Outline: the tags switch with a card across the top edge flashes the page down one frame before the put-back returns it (the VX-1101 R1-2 remainder; the design that would remove it is in that record). |
| **VX-1037** | Feature · High | Lanes in a gathering — the ordered rule-made groups, the one new synced column, first-lane-wins, the lane move, lane "+", the Lanes doors, bind→chapters. L-1…L-10 + §4d + §4f. |
| **VX-1109** | Feature · Medium | A colour for each tag, chosen in Settings and synced (rides the same §12 event — her kickoff answer, §2). |
| **VX-1079** | Feature · High | MCP: an agent makes a gathering's lanes, changes them, reads them, and moves notes between them — the same one operation her drag runs. M-1…M-3. |
| **VX-1026** | Bug (Confirmed) · Medium | MCP: `list_notes` on a book lists the stored hand order, not the order she sees (the book's sort, pins, chapters). M-4. |

**Riders, seated at her kickoff answer (sub-issues now):** VX-364 (dangling-wing outflow refusal — the rule-write seam) · VX-610 (a gathering's Bookcase count lagged one wire mint — observation seam) · VX-1050 (rename a tag and its subtree on the wire — her 2026-11-24 ruling in its body: Edit on the tag's whole wing; reaches hidden wearers; the answer names nothing hidden). **VX-571 closed as VX-1109's duplicate** at kickoff. VX-578 offered and NOT seated.

**Lanes are gatherings only (R-1036-4). No editor-seam line is expected anywhere in this run. If a batch finds it needs one (`EditorTextView`, `BlockRangeIndex`, `PaneSurface`, the read tier), it STOPS and reports.**

## 2. The kickoff sitting — 2026-11-29 (her rulings; the run's own ids R-1085-…)

Asked as two question batches plus her one typed message. Her picks verbatim-as-offered; her typed words quoted exactly.

| id | Ruling |
|---|---|
| R-1085-1 | **The overnight mandate** — her pick: "Merge if green + dress store". VX-1036's shape: rule provisionally, merge overnight only if FULLY green (the ladder closed, the whole Mac + phone targets green, nov29's gate), the dev store dressed with a laned weekly gathering + tag colours for her morning look; anything not green HOLDS and bundles for her sitting. |
| R-1085-2 | **The §12 deploy is HERS, HELD** — her pick: "Hold for my sitting", and her typed message, verbatim: "I want you to wait for me to deploy / change what sync is like on the server. things should be left ready and in a place where I can take over from a handoff if you get to that point and I haven't come back." No server act this run; §4's take-over package is owed. Both Macs stay on 1.6/marker 15 and never lose sync; from the merge, main's builds speak marker 16 and visibly refuse production sync until her window (the §12 grammar, the VX-329 precedent). |
| R-1085-3 | **The cast** — her pick: "Opus implements". `opus-implementer` at xhigh for every batch, the Sync/ one included; `fable-reviewer` runs the mandatory cold-review ladder over the whole diff. One agent at a time, strictly sequential; subagent helpers Opus/Sonnet only, model always pinned. |
| R-1085-4 | **Tag colour (VX-1109)** — her pick: "Column + everywhere pills render". A synced nullable `tag.color` column holding a THEME-TOKEN name (the callout-frame precedent — no literal colour outside the token layer), riding the SAME migration and §12 event as the lanes column; chosen in Settings (tag management's home); the colour shows wherever a tag pill or tag name renders (book headers, book List rows, Library rows, the note masthead, lane headings). VX-571 closes as its duplicate. |
| R-1085-5 | **Scope** — her pick: "All five tonight". One run, one branch, one ladder over the whole diff; whatever the night does not reach cleanly is HELD and bundled, never rushed. |
| R-1085-6 | **The wire's lane-move confirm case** — her pick: "Refuse, retry with explicit flag". Where R-1036-32's ask would fire (a move that takes off a tag beyond the source lane's), the wire REFUSES naming the tag, and the tool accepts an explicit acknowledgment (`allow_removing`) to proceed — her ask made the agent's explicit, auditable choice; still one undo entry naming the client. |
| R-1085-7 | **Riders** — her picks: VX-364, VX-610, VX-1050 ride; VX-578 does not. |
| R-1085-8 | **THE DUAL-REVIEWER EXPERIMENT (her words after kickoff, 2026-11-29, verbatim):** "I want you to try running a cold review on opus 5.5 (xhigh) and a fable one. for the next few umbrellas with sync, I want to run fable + opus reviews and see if fable is catching stuff opus doesn't. i'm not sure we still need the fable reviews sync rules." Read as: this run's ladder round 1 runs TWO independent cold reviewers over the same combined diff — `opus-reviewer` (Opus 5.5, xhigh) and `fable-reviewer` — each on REVIEW_PROMPT verbatim, zero framing, NEITHER seeing the other's findings; strictly sequential (one agent at a time). The orchestrator then merges the finding sets, dispositions each (cross-model rules for Fable's findings; the orchestrator arbitrates Opus-on-Opus against the spec), and writes a SIDE-BY-SIDE COMPARISON — overlap, each model's uniques, severities — into this plan and her handoff, as the evidence for her standing-rule decision. A later round earned by BLOCKER/MAJOR re-reviews fixes DUAL where the fixes touch `Sync/`/the schema event, and `opus-reviewer` alone where they are chrome-only (the standing rule would allow that anyway); the five-round cap holds. The Fable-reviews-Sync rule itself is UNCHANGED until she rules on the comparison. |

**Standing rulings this run builds to (from the design record, not re-litigated):** R-1036-3…6 (lanes: the word, gatherings-only, the stored ordered set in the gathering grammar, first-lane-wins + "also" + never twice) · R-1036-31 (the four-step lane move) · R-1036-32 (the tag-removing move asks first — on the Mac, a confirm; on the wire, R-1085-6) · R-1036-41 (empty lane keeps its heading; a lane move is ONE undo step; bind turns each lane into a chapter) · R-1036-16 (the wire is in the wave) · L-2 (one nullable JSON column on `reading`; lane names are her words so the column travels ENCRYPTED — the `arrival_provenance` class; the phone CARRIES the column from the window; drawing lanes on the phone is a catch-up face) · L-3…L-9 as written in §4b, amended by §4d/§4f.

## 3. The batches (five, strictly sequential; one acceptance unit per implementer session)

| # | Batch | Members | Acceptance evidence |
|---|---|---|---|
| 1 | **Tags-switch place-keeping** | VX-1111 · VX-1126 | Red-on-old pins per member (behavioral revert); the List's landing + the Outline's one-frame flash gone; hosted pin runs at a stage window; no regression in `OutlinePlaceKeeping`'s pins. |
| 2 | **The substrate: schema + domain + operations + sync (the Sync/ batch)** | VX-1037 (store half) · VX-1109 (column) · VX-364 (rider — the rule-write seam) | Migration commit SEPARATE from the code that uses it (v1_38-era: `reading.lanes` + `tag.color`); `SyncSchema.lockstepVersion` 15→16; the serializer's encrypted-class registry (lanes ENCRYPTED, color PLAIN-PROVISIONAL); mirror artifact `Server/supabase/18_vx1085_lanes.sql` WRITTEN NEVER RUN + deploy checklist; pure Domain lane rules (first-lane-wins, also-matches, the move planner on `GatheringMint.outcome`); `Operations.moveNoteToLane` (four steps, ONE undo entry, the application road so living books hear it); bind→chapters on `convertSmartReadingToCurated`; two-client fake-server CONVERGENCE tests (a sync change without one is unreviewed); exact state-transition tests; `swift test` green. |
| 3 | **The lanes faces (Mac)** | VX-1037 (faces half) · VX-610 (rider — observation seam) | Lanes everywhere the order renders from the ONE order home (`Queries.assembleReading`): Outline + List + navigator + Index + Book + Read headings, the stepper, "note N of M · ‹lane›"; the drag + Move to Lane ▸ + the R-1036-32 confirm sheet; the lane "+" (navigator row + page heading); the Lanes section of the gathering's settings sheet + New Gathering quick path + heading context menu; "unfiled" trailing group; "also:" mark; empty lane keeps its heading (skipped in Book/Read). Registry-declared doors (P-1); hosted pins + the orchestrator's dev-store walk. |
| 4 | **Tag colours** | VX-1109 (faces half) | Settings ▸ Tags colour picker (the wing-colour token family, shared shape with VX-1088); pills/names wear the token everywhere they render (R-1085-4's list); no literal colour outside the token layer (pinned); dark + light both voices. |
| 5 | **The wire** | VX-1079 · VX-1026 · VX-1050 (rider) | MCPSpec read in full by the implementer; lanes on `create_gathering`; one replace-lanes-whole tool; reads say lanes (listing in lane order, each note's lane + "also" named); the lane move as the SAME operation (R-1085-6's refuse+flag); `list_notes` in the order she sees (sort, pins, chapters — one shared order read with the app); `rename_tag` per her VX-1050 ruling; every write one operation, grant check inside the transaction, one ⌥⌘Z entry naming the client; MCPSpec §9 updated; parity-audit-style doc deltas. |

The ladder runs over the COMBINED diff after the last build batch — **DUAL on round 1 (R-1085-8): `opus-reviewer` AND `fable-reviewer`, independent, sequential, zero framing each; the comparison is a deliverable for her** — then the merge gate at nov29's window (whole Mac target + whole phone target — the phone CARRIES the migration, so the phone leg is mandatory); then merge if fully green (R-1085-1); then the dev-store dressing window; then closeout.

## 4. Owed at the close (beyond CLAUDE.md's standing ritual)

- **HER TAKE-OVER PACKAGE (R-1085-2):** `Server/supabase/18_vx1085_lanes.sql` (additive nullable `reading.lanes` + `tag.color`, the ciphertext-registry delta for `reading.lanes`, marker 15→16) — WRITTEN, REHEARSAL-READY, NEVER RUN; a deploy checklist `notes/plans/vx-1085-deploy-checklist.md` in the 13i-e/13nb shape (verify lines, grant sweep expectation, the one window: mirror → 1.7 publish → both Macs install → phone at her convenience); the handoff `notes/handoffs/vx-1085-handoff.md` written so she can run the window ALONE from it.
- ReleaseNotes-1.7.md drafted on the branch before the merge (public copy, plain style, no ticket ids; the 1.7 label PROVISIONAL, hers) + `MARKETING_VERSION = 1.7` in the same commit (the version guard's rule). NO publish, NO /Applications act (releases only, VX-931). **The 1.7 BUILD is NOT cleared tonight (nov29, three reasons on record: her real-store app is running — no Release build while it lives; a release is hers to call; a marker-16 cut belongs after her deploy window anyway). The one release.sh command goes in her handoff.**
- **Dressing-window rider (her word via nov29, low priority):** delete the dev store's leftover test notes — Pool note "hi there what's up", tags "quick test" and "i like this", the second empty Nov 25 garden-log note, and "The long and winding chronicle of the garden…"; KEEP the field guide. Named in that window's REQUEST.
- **Linear at the merge (nov29's trap, seen last night):** the PR title names ONLY VX-1085; member ids go in the body; after the merge every member's state and assignee is re-checked (Linear auto-closes and auto-assigns off PR-title mentions).
- Canon deltas in the two-file shape: AppSpec §7 (the two columns), §9 (moveNoteToLane; bind→chapters; the wire additions), §12/SurfaceContracts (lanes in the book contract; tag colour; the wire's new tools in MCPSpec §9 + its summary); SyncSpec §12's event entry (HELD-AT-MERGE wording, the VX-329 precedent — gains its result at her window); the dated entry + narratives to AppSpecRecord; `Tools/canon-size` line in the handoff.
- MOBILE PARITY: `notes/MobileSoul.md` rows — the phone carries the column (verification-only) + a VM ticket for the phone's lanes face (the catch-up); tag colour on the phone's pills likewise.
- QUESTIONS entries for every PROVISIONAL; the rulings reconciled against "every/everywhere" wording; tickets triaged (one kind, Evidence, one Area, Priority); the residual umbrella for new tickets (her 2026-11-29 wish); the filed-tickets checklist in the handoff AND as the session's last chat message; worktree removed + branch deleted after the merge; build debris + walk evidence deleted.

## 5. Environment traps (binding; every batch brief carries this section verbatim)

- Instance checks: `pgrep -fl 'Variorum.app/Contents/MacOS'` AND discriminate by PATH (the test host matches mid-run). Real-store instances by STORE, never quit/kill one. No Release builds or /Applications installs while one lives.
- Mac tests from `App/Variorum/`: `xcodebuild -scheme Variorum -destination 'platform=macOS'` with suite-level `-only-testing` (TYPE names, zsh array); confirm the "Test run with N tests" line; "Executed 0" is no verdict. NEVER add a custom build configuration (non-"Debug" builds the packages Release and strips the DEBUG oracles). zsh `pipestatus`.
- Headless `swift build` / `swift test` on the core package never needs the stage. EVERY `xcodebuild test` run and anything on-screen needs a HELD stage claim — REQUEST from nov29 (claim `vx-1085`), GO only with the exact claim line, RELEASE with a result line naming EVERY failing test (on-main-too or not), zero instances, Problem Reporter, new ips count, dev-store posture.
- Walks: dev-store Debug build only (`io.lduarte.Variorum.debug`), cliclick + `Tools/WalkKit/`, under a held claim; `~/.variorum/dev-castle.env` for its lock screen; dismiss What's New. Screens in gitignored `*-screens` dirs.
- The resiliency protocol binds: commit per piece, LIVE STATUS from the first commit, push after each commit (the pre-push guard runs; a refusal is fixed, never bypassed), synchronous foreground waits only. Never `git checkout` over uncommitted work; never rewrite pushed history; no attribution trailers.
- **The server is UNTOUCHED this run (R-1085-2).** No PAT use, no Supabase act, read-only `Tools/prod-read.sh` only if genuinely needed. The prod test road would refuse once the branch speaks marker 16 — expected, visible, not a bug.
- The repo is PUBLIC: every commit message, note and ticket title is public copy; placeholder vocabulary for identifiers.
- A materially better road needing her hands is HELD and bundled (away run), the work that does not depend on it continuing.

## 6. Binding principles — the 13b constitution P-1…P-9 bind every batch, byte-verbatim from the `/architect-phase` skill (its applying notes bind with them). Read them there or in the design record §9; this run adds: lanes/colour gating is DATA in the capability registry (P-1); every new door fires-and-does (P-2); no broadcast carries a lane decision (P-4); invalidation ∝ realized rows and lane resolution ∝ the assembled page, never the corpus (P-8/P1).

## 7. LIVE STATUS and ledger

| # | Item | Status |
|---|---|---|
| 1 | Kickoff: rulings recorded, worktree + branch up, in-flight row pushed (`04b0a3262`), riders seated, VX-571 closed, VX-1085 In Progress | DONE 2026-11-29 |
| 2 | nov29: the Sync/-custody slot GRANTED (05:45 → my hard stop); queue empty; her real-store app RUNNING pid 88736 (no Release builds tonight); baselines main `b97336102` — Mac 6,699/1,172 (14 known + 3 full-run flakes), phone 1,335/239 (6 known, fresh iOS 26.2 sim), core 747/140 + 4,286/593 (5 known, VX-529; PurgeSweepTeardownTests needs a watchdog under parallel runs) | DONE 2026-11-29 |
| 3 | Orchestrator preflight (SyncSpec whole · MCPSpec whole · SurfaceContracts sections · QUESTIONS · resiliency · sizing) | IN PROGRESS |
| 4 | Batch 1 brief + spawn | — |
| 5 | Batches 2–5 | — |
| 6 | The ladder · the gate · the merge · the dressing · closeout | — |

## 8. Batch briefs and records

*(Written at each batch's seam; the brief is the implementer's whole context — self-contained, naming required reading by section.)*

### BATCH 1 — the tags-switch place-keeping (VX-1111 · VX-1126)

**Worktree** `~/dev/variorum-vx-1085`, branch `vx-1085-lanes-in-gatherings` (run all work there by absolute path). **One acceptance unit:** the book's tags switch moves no page that had no reason to move, in List as in Outline, with no displaced frame. **Do not touch lanes, schema, Sync/, MCP or the editor seam** (`EditorTextView`, `BlockRangeIndex`, `PaneSurface`, the read tier — finding you need one is a STOP-and-report).

**Required reading, in this order:**
1. `notes/plans/fixes/vx-1101-inside-a-book-second-pass.md` — FOR A LATER READER whole, then piece A's sections (the `OutlinePlaceKeeping` mechanism, `BookPageKeepHome`, the put-back R1-2 and the VX-1126 design recorded there, piece A's sweep table row "The tags switch × List").
2. `notes/SurfaceContracts.md` → "The Bookcase and books" → the "Inside a book (VX-1036…)" bullet — the switch-move contract is binding: "a switch move never moves a page that had no reason to move — from the top of the book the page stays at its top, on the switch road and the width road alike; partly scrolled, the page stays put when only headings stand above its top edge, and otherwise the row she was reading stays where it stood, the navigator's mark with it."
3. The code: `App/Variorum/Variorum/Features/BookView/OutlinePlaceKeeping.swift`, `Features/BookView/BookPageScroll.swift` (`BookPageKeepHome`), the List host `Features/BookView/BookListPanel.swift`, and the tags-switch road into each page.
4. This plan's §5 (environment traps) and §6; `notes/SessionResiliencyProtocol.md` §implementer rules (commit per piece; LIVE STATUS in this file under your batch from the first commit; push after every commit; foreground waits only; never spawn subagents).

**The two members:**
- **VX-1111 (Suspected, High):** a book's **List**, scrolled so a row sits past the top edge, shifts its rows when the tags switch moves (rows above the edge gain or lose their pill row; nothing re-lands the row she was reading). From the very top nothing moves. VX-1101 fixed the Outline and stopped here because the List has no place-keeping of its own. **Suspected ⇒ the pin comes FIRST as the confirm:** a red pin on today's code confirms and the fix proceeds; a green pin means record-only (write the finding, fix nothing). The expected shape: the List's switch road reads the same pure decision (`OutlinePlaceKeeping.decide` — note its name already covers a second host, recorded in vx-1101) and lands through a keep home of its own on `BookPageKeepHome`; follow the Outline's wiring, do not invent a sibling mechanism.
- **VX-1126 (Confirmed, Medium):** the **Outline**'s keep case — the switch moved with a card across the top edge — shows ONE displaced frame before the put-back returns the row (the R1-2 remainder). The vx-1101 record carries the design that would remove it; build to that design unless reading shows it wrong, in which case STOP and report with your traced mechanism and counter-proposal (the architect rules in-batch forks).

**Evidence (the hallucination guard, binding):** per member, a self-traced concrete mechanism in the record; a red-on-old pin verified by BEHAVIORAL REVERT (commit before you revert; name the revert in the record before starting it; unique gitignored pre-revert dir inside the worktree if you keep copies). App-target pins (`App/Variorum/` suites) need the STAGE for `xcodebuild test` — you NEVER take the stage: build headlessly (`xcodebuild build-for-testing` is stageless), write the exact `-only-testing` lists (suite-level, TYPE names) into your LIVE STATUS, and END your batch with the pins marked PENDING-hosted; the orchestrator runs them at a window. `swift build` / `swift test` on the core package run freely — but these fixes are app-target, so expect no core tests.

**Record:** your LIVE STATUS + per-member mechanism/pin/disposition lands HERE under this brief (edit this file in place, commit with your code). Commits name the members ("Part of VX-1111", "Part of VX-1126"); public-repo wording; no attribution trailers.

**LIVE STATUS (batch 1)** — *(the implementer writes from its first commit)*
