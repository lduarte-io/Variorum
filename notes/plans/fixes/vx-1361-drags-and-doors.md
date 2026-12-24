# VX-1361 — The drags and doors the drag sweep wrote down

**STATUS: OPEN — kickoff 2026-12-23.** Ticket: VX-1361 (an umbrella; its members are its sub-issues) · Branch: `vx-1361-drags-and-doors` · Worktree: `~/dev/variorum-vx-1361` · the Pro. The run: /run-phase; Fable orchestrates, Opus implements and cold-reviews; the stage holder is the session `dec23-stage`. The predecessor is VX-1232 (`notes/plans/vx-1232-execution-plan.md`, FOR A LATER READER), whose drag sweep (VX-1276) wrote these members down.

## FOR A LATER READER

*(Written at closeout from the settled facts. Until then: LIVE STATUS below carries the state, and a fresh session can pick the run up from this file alone.)*

**What this run is.** The drags and doors VX-1232's sweep found on surfaces it did not own: a dragged row whose payload is plain text, drops that act with nothing lit or say nothing, a receipt that never fades, raw errors on Mac faces, a grip that lights its own slot. Ten members (THE ROSTER), six batches (THE BATCHES), each closed on a walk in the Debug app.

## THE KICKOFF MESSAGE (given verbatim to each batch's implementer, `N` filled in, with the phase skill's implementer addendum after it)

> You are the implementer of BATCH N of VX-1361, the drags and doors the drag sweep wrote down. Work only in `~/dev/variorum-vx-1361` on branch `vx-1361-drags-and-doors`. Read first, yourself, in this order: `CLAUDE.md` and its loaded canon; `notes/plans/fixes/vx-1361-drags-and-doors.md` — FOR A LATER READER, THE ROSTER, THE BATCHES, THE TWO MECHANICS TO COPY, HER QUESTIONS, THE FENCE, ENVIRONMENT TRAPS, THE LOOK, LIVE STATUS and your own BATCH N BRIEF, with every record that brief names; `notes/SessionResiliencyProtocol.md`; `notes/SurfaceContracts.md`'s sections for the surfaces your brief names; and, where your brief says the editor seam, `notes/TEXTKIT2_NOTES.md` in full. Then build the batch: for each member, trace the mechanism yourself, write the pin and see it fail on the old code, fix, and see it pass. Keep your batch record (`notes/plans/vx-1361/batch-N-<slug>.md`) current from your first commit, LIVE STATUS first. You never claim the stage and never message another session: when both trees are built and your WINDOW PLAN is exact, commit, push and end your turn with the word READY.

## THE ROSTER (the Linear sub-issue listing of VX-1361, read 2026-12-23 at kickoff; re-listed before the ladder)

| Ticket | Priority | What it says | Batch |
|---|---|---|---|
| VX-1336 | High | A dragged row's plain-text payload can land as a raw id in a note's text (the Library row, the Pool row, other rows) | 1 |
| VX-1337 | Medium | Sidebar drops act with no light and no sheet: any string imports a note, and a book row takes a membership silently. Its comment adds: the Open list's row reorder moved nothing in three driven takes; a Pool row held over the sidebar lights nothing. **Batch 1 found the book row of its walk (leg E6) was the Bookcase's, not a sidebar row** (the kept still; no sidebar row takes a note), so the membership half goes with batch 3 | 2 (the import, the Open list) · 3 (the book row) |
| VX-1338 | Medium | The "Imported 1 note." receipt in the sidebar's foot never fades | 2 |
| VX-1357 | Medium | Bookcase drops act without lighting (a book onto a shelf chip; a chip reorder), and a file dropped on a book row shows a raw refusal | 3 |
| VX-1358 | Medium | Snippets' dashed drop zone takes a file and does nothing, saying nothing | 3 |
| VX-1391 | Medium | Write: a block's grip lights a drop line at its own slot | 4 |
| VX-1359 | Low | Unplacing a Canvas card draws nothing: no card image rides the drag and no target lights | 4 |
| VX-1362 | Medium | No raw error on any Mac face: the table's last resort, the view models' describing-writers, the copy list's tail | 5 |
| VX-1348 | Low | Quick entry filed with only tag tokens empties the box, mints nothing and says nothing | 5 |
| VX-1339 | Medium | While a drag hovers over another window, that window can redraw its note as an empty Untitled page and flip its mode row | 6 |

**Not a member, same fault: VX-1354** (Low) — the reorder grips in Lenses and Compare carry plain text (`lens-move:` and `compare-move:`), so a grip dragged into a note can put a raw token into her writing. Offered to her as a rider at kickoff (HER QUESTIONS, 1). **Until she adds it, this run fixes the ten members and that one known id-paste remains**; batch 1's pin names it on its allow-list with the ticket number, so it cannot be forgotten.

**Riders offered at kickoff** (the open Low and Medium tickets in the code this run opens): VX-1354 (recommended), VX-118 (recommended: the sidebar's and Snippets' file drops go through the document importer, the same two drops VX-1337 and VX-1358 open), VX-38 (not recommended: untraced, Debug-only). VX-375 (a driven drag never reaches a sidebar drop target) is not a rider; it is a risk to this run's evidence (THE LOOK).

## THE BATCHES (acceptance units, strictly sequential; a fresh `opus-implementer` each; the evidence named before the first spawn)

| # | The unit | Members | Its evidence |
|---|---|---|---|
| 1 | **A note row's drag carries a declared type.** No drag that begins in the app publishes plain text unless plain text is what it carries | VX-1336 | Pins red on old: every drag source hands a declared token and no in-app target reads a string as an id (a source walk with a named allow-list); the editor's whole four-step drop refuses the token's pasteboard and its text is unchanged. The walk: a Library row and a Pool row dropped on the sidebar's empty area, into Write's text and on Snippets' zone — nothing minted, nothing typed; a row dropped on a book's row still joins that book |
| 2 | **The sidebar's drops light where they act and say what they did** | VX-1337 · VX-1338 | Pins red on old for each traced fault; the walk of each drop in both voices, held and dropped. Where a driven drag cannot reach a sidebar target (VX-375), the orchestrator brings her the choice of roads |
| 3 | **The Bookcase's and Snippets' drops** | VX-1357 · VX-1358 · VX-1337's book-row half | Pins red on old; the walk: a book over a shelf chip, a chip reorder, a note's row over a book's row (lit where it will join, and a line saying it landed), a file on a book row, a file on the dashed zone |
| 4 | **The grips** | VX-1391 · VX-1359 (and VX-1354 if she adds it) | Pins red on old; the walk in both voices. VX-1391 is beside the editor seam (`Features/Editor/BlockDecor.swift`) |
| 5 | **Words where a door fails or does nothing** | VX-1362 · VX-1348 | A source sweep pinned (no error's case name or description reaches a Mac face); each reachable face walked; VX-1348 built to her answer (HER QUESTIONS, 2) |
| 6 | **The other window under a drag** | VX-1339 | A trace first (a DEBUG trace and a two-window walk on today's code). A fix only on a traced mechanism; without one the finding is recorded and returned to her |

Sizing, said plainly (`notes/PhaseSizingGuidance.md`): six small units, none phase-sized, one per implementer session — inside the guidance. The orchestrator may reorder batches 4 to 6. Each batch closes only on its walk.

## THE CAST

Fable orchestrates and never implements. One `opus-implementer` per batch, fresh, briefed by this file's named sections; fix passes go back to the same implementer while its context allows. One `opus-reviewer` per ladder round, fresh, on `notes/REVIEW_PROMPT.md` verbatim, over the whole run's diff after the last batch closes; it reads `notes/TEXTKIT2_NOTES.md` in full (batch 4 is beside the editor seam). A hosted window is run by the orchestrator's own hands from the batch's WINDOW PLAN. A look is driven by a fresh Opus session when no other agent is live, else by the orchestrator's own hands, and read by the orchestrator from the captures (the VX-1232 precedent, A-1232-9, with one change: an agent never drives a look beside another agent). One agent at a time, always. **A batch's source pins read this worktree's files**, so the next batch's implementer writes nothing under `App/` until the orchestrator's LIFT says the earlier batch's hosted window has run.

## PREFLIGHT (2026-12-23; said plainly where it was partial)

Read in full by the orchestrator: CLAUDE.md and its loaded canon (CoreDescription, OverallModel, AppSpec); `notes/SurfaceContracts.md` (whole — the run touches the app, the Library, the Bookcase, the note and the import door); `notes/OperationContracts.md` (whole — the drops call `addPostToReading`, the import operations and the ownership consult); `notes/TEXTKIT2_NOTES.md` (whole); `notes/SessionResiliencyProtocol.md`; `notes/plans/workflow-transition-2026-10-06.md`; `notes/PhaseSizingGuidance.md`; `notes/REVIEW_PROMPT.md`; `notes/KnownFlakes.md`; the ten members and VX-1354 from the live board, with their comments. **Read in part:** the master plan (the in-flight table and the latest closeout); `notes/QUESTIONS.md` (its head and #127 — the file is over a megabyte); the predecessor's record (its FOR A LATER READER, traps, look rules, tickets and bundle; `vx-1232/batch-4-fixes.md` to its part 2). **Not read, and why:** `notes/SyncSpec.md`, `notes/MCPSpec.md`, `notes/CastleRules.md` — no line of sync, the door or protection is in reach, and THE FENCE makes any such line a stop.

## THE TWO MECHANICS TO COPY (VX-1232 landed both; one pointer per piece)

- **The declared drag token.** A `Codable, Transferable` value with its own exported type and no plain-text form: `Features/BookView/BookDragToken.swift` (`io.lduarte.variorum.book-item`), declared in `App/Variorum/VariorumInfo.plist`, pinned by `DragTypeDeclarationTests` and `BookDragPayloadTests`; its siblings are `BookPanelDragToken`, `ReorderRowToken`, `SidebarView.OpenNoteDragToken`, `MCPTrailDragToken`, `BookcaseDragToken`, `WingCardDragToken`. The record: `notes/plans/vx-1232/batch-4-fixes.md`, THE ONE MECHANIC (fix 7).
- **The one drop-line rule.** A drag lights one line or one lit target exactly where its drop will land, and nothing over a drop that would change nothing: `Features/BookView/BookDropLine.swift` for a book's drags, `Features/Takes/ReorderDropRule.swift` for a reorder, `Core/Views/ReorderLineList.swift` for a reorderable list's lit line. SurfaceContracts states it as the false-offer rule ("a drop outline lights only where the drop would act").

**Her rule, which binds every batch:** never a bad drag in the app (R-1233-18, `notes/plans/vx-1233-dec-5-sitting.md`). A hosted test cannot drive a SwiftUI drop, so a pin proves the rule and the payload and the walk proves the drag.

**VX-1336's mechanism, as traced off screen at kickoff (re-prove it inside the pin):** `.draggable(hit.id)` hands SwiftUI a `String`; `String.exportedContentTypes()` is `public.utf8-plain-text` alone; the drag's pasteboard therefore offers the bare id as plain text, a plain `NSTextView` takes that board (`readSelection(from:)` answers true) and the id stands in the text; the sidebar's `.onDrop(of: [.fileURL, .plainText])` takes the same board as an import.

## HER QUESTIONS (asked in the run's own tab 2026-12-23 at kickoff; each has a default the run builds to until she answers)

1. **Riders:** VX-1354, VX-118, VX-38 (above). OPEN. Default: none added.
2. **Quick entry holding only tag tokens (VX-1348).** Traced at kickoff: `QuickEntryBar.fileTypedText` clears the box and returns when the capture's text is empty after its tokens are taken out — a provisional call (QUESTIONS #127(f)), never ruled. Options: (a) keep what she typed and say why nothing was filed; (b) file an empty note wearing the tags (and the title, if a title token was there); (c) as it is. OPEN. Default: (a), marked PROVISIONAL.
3. **A file dropped on a book's row in the Bookcase (VX-1357).** Options: (a) the row takes no file, and the drop does what it does anywhere else on the Bookcase; (b) the file is imported as a note into that book (new behaviour). OPEN. Default: (a).

## OBJECTIONS ON RECORD (from an independent read of this run's scope, 2026-12-23; each has an owner and the retest that settles it, and only the one who raised it or a fresh reader closes it)

| # | The objection, in this record's words | Owner | The retest |
|---|---|---|---|
| OB-1 | All ten walks can pass while a Lenses or Compare grip still pastes a token into prose, if VX-1354 stays out | the orchestrator | Her rider answer checked against THE ROSTER before the ladder. Out: the handoff's first lines say the one id-paste remains. In: a grip dragged into Write's text types nothing, walked |
| OB-2 | A walk of the happy drop proves little. Each drag this run touches must also be tried where it is refused, onto itself, cancelled, undone, against text from another app, and onto a destination that has nothing to do with it | the orchestrator (every look's checklist) | Each look's table carries, per surface: an eligible drop · a refused drop · a self drop where one exists · a cancel (Esc mid-drag, and a release over nothing) · undo after a landed drop where the act has one · text dragged in from another app · one unrelated destination. The closeout says what is left, by surface |
| OB-3 | A driven drag may miss a sidebar target (VX-375) and the miss be read as a pass or as a fault | the orchestrator | THE LOOK's rule: NOT DRIVABLE is reported with what was tried, and she is offered a short check by her own hand |
| OB-4 | This run's drags and VX-1397's lighter inactive pane share focus and selection; each can pass alone | both runs' orchestrators | Before this run is called done, on a build holding both branches: one drag repeated beside the divider after switching the active pane; then a cancelled drag followed by typing; then Find and undo. The wave coordinator is told when this is near |
| OB-5 | A drop on the sidebar or on Snippets can be an import, and the publishing run will add a new kind of file | the orchestrator (a list, nothing to build) | Batch 1's inventory marks every target that IMPORTS; the list goes to the wave coordinator. If she adds VX-118, a plain text file, a Variorum document and an unsupported file are each dropped on every importing target: the intended act or a refusal in words, one import, the right destination, undo, no literal id in the prose |
| OB-6 | One High member does not make ten fixes one result; the claim at the close can outrun what was retested | the orchestrator at the closeout | The closeout sets the verified member list and the changed surfaces beside the sweep's inventory (`notes/plans/vx-1232/batch-4-drag-sweep.md`), retests each KIND of harm (an id in prose, a note minted from a drag, an unlit act, a silent door, a raw error, a false line), and lists the same-fault omissions that remain |

## Review foci (written at plan time, before any implementation; each is a mandatory check for the cold reviewer)

1. After the run, can any drag that begins in the app still put a raw id or token into a note's text, mint a note from it, or be read as an id by a target it was not meant for? Name every remaining road, with its ticket.
2. Does every pin that claims red-on-old fail on the old code for the traced reason, and not for a compile error or a missing symbol?
3. Does any light or line draw where the drop would do nothing, or fail to draw where it acts (the false-offer rule), on every face the run touched?
4. Did any change alter what a drop DOES (a landing, a membership, an import) beyond what this file records as ruled or PROVISIONAL?
5. Does any error's case name, `String(describing:)` or localized system description still reach a Mac face on a road the run claims closed; and did the phone's refusal road stay untouched?
6. For every line under `Features/Editor/`: is the change free of TextKit 1 API, of layout forced from mid-document, and of any write to the storage; is `notes/TEXTKIT2_NOTES.md`'s drag sequence (entered, updated, prepare, perform) honoured by any pin that drives a drop?
7. Do the declared types match between each token, `VariorumInfo.plist` and `DragTypeDeclarationTests`?
8. Comments: does every touched file's comment state what is true now, with no dates, ladder or batch ids, tombstones or status words?

## THE FENCE WITH THE WAVE'S OTHER EFFORTS

Open beside this run: VX-1259 (the 1.7 release notes and skills), VX-1334 (`Sources/VariorumCore/Sync/`), VX-1397 (the window's pane shell: `Workspace/`, `RootView`'s pane fork, the note's header and mode row in a split, `ReadPostView`, `ReadTakesView`, the Library in a pane — and it may touch `Features/Library/LibraryCatalogView.swift`'s layout), VX-1169 (the MCP door's reads), and design studies that write no app code. This run owns the drag sources and drop targets named in its in-flight row. **Before a batch's first commit the orchestrator checks its file list against every open wave branch** (`git diff --name-only origin/main...origin/<branch>`); commits in a file another effort also touches stay small and separate. VX-1339's likely home is the fork that decides which window's pane is live (`Workspace/WorkspaceNavigation.swift`, `WindowRegistry`), which is VX-1397's: batch 6 traces there and changes nothing there without the orchestrator's word. The stage holder trial-merges the branches before either merges; the second one in re-runs what the first touched.

## ENVIRONMENT TRAPS (binding; every batch brief carries this section — an implementer reads it here)

- Work ONLY in `~/dev/variorum-vx-1361` on branch `vx-1361-drags-and-doors`. Never touch `~/dev/variorum` (main's checkout; READ `notes/TICKETS.md` and the kept evidence folders there, nothing else) or another effort's worktree. Other sessions build on this Mac at the same time.
- Instance checks: `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`, discriminated by PATH (the test host matches mid-run). Never quit or kill a real-store instance. No Release build, nothing into `/Applications`, and never open or touch the installed app. Never put the literal path of the installed app's executable folder in a command line — write it with a bracket, `/Applications/[V]ariorum.app/Contents/MacOS`. The `mcp__variorum__*` tools reach her REAL app and are never called.
- Headless work needs no stage and runs freely: `swift build` / `swift test` on the package (a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`), and `xcodebuild build` / `build-for-testing` from `App/Variorum/` (scheme `Variorum`, destination `platform=macOS`, configuration exactly `Debug`; `-derivedDataPath DerivedData/vx1361-b<N>` — gitignored, one per batch, plus `-old` for the reverted tree). NEVER add a custom build configuration.
- **EVERY `xcodebuild test` / `test-without-building` run and anything on screen needs a HELD stage claim, and the claim comes only through the orchestrator** (the stage holder is `dec23-stage`; claim name `vx-1361`). An implementer never claims the stage, never messages another session, and never runs a hosted test until the orchestrator's message carries the GO with the exact claim line. It writes its WINDOW PLAN, commits, pushes, and ends its turn with the word READY; the orchestrator resumes it inside the window. After the window's last leg it releases the claim (`Tools/stage release --who vx-1361`, or the run's own `--claim`) and reports the result lines.
- **Every hosted run goes through `Tools/hosted-run`** (`Tools/assert-tests-ran --help` prints the invocation convention: `--targeted --evidence <a fresh folder> --expect-at-least <N> -- xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' "${only[@]}"`). Suite-level `-only-testing` with TYPE names (never file names — a wrong name runs 0 tests silently; a nested suite is named by its PARENT), the list a zsh ARRAY; count the names against the suites executed; read the `skipped:` lines; "Executed 0" is no verdict; Swift Testing's count includes skipped tests. A leg that needs the test app in front goes through `Tools/active-host`.
- **The result line of every hosted run quotes the run's own line** ("Test run with N tests in M suites passed|failed after … with K issues (including J known issues)"), names EVERY failing test, and adds: zero instances by path, the count of new `~/Library/Logs/DiagnosticReports/Variorum-*.ips` (and under `Retired/`) since the leg began, and `pgrep -fl "Problem Reporter"`.
- **The red tree.** Commit the fix and the pins first. Then make the old tree WITHOUT touching history or the index: `git worktree add --detach ../variorum-vx-1361-b<N>-old HEAD`, and in THAT throwaway checkout reverse only the product fix (`git show <fix-sha> -- <product files> | git apply -R`, never the test files), build it into its own `DerivedData/vx1361-b<N>-old`, and name it in the record before the window. Remove the throwaway worktree after the window (`git worktree remove --force`). Never `git checkout <commit> -- <file>` in the effort's worktree. A pin that cannot compile on the old tree is split: what the old tree needs to compile (a type, a declaration) is its own earlier commit, kept on the old tree, so the pin fails there for the traced reason.
- Waiting: synchronous foreground waits only. Start a long build or run in its own session and poll its log in separate short calls, each well under three minutes (`grep -q '<EXIT LINE>' <log> && break; sleep 5`); never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on; never end your turn waiting on a run. A build or test is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- Throwaway probes live ONLY under the ignored `App/Variorum/VariorumTests/scratchpad/` (every file under `VariorumTests/` compiles into the hosted target), are named `ZZ…`, are deleted before the batch's final build, and their source is kept as text under `notes/plans/vx-1361/probes/` when they produced evidence. Walk captures go in the ignored `App/Variorum/DerivedData/vx1361-b<N>-screens/`, never a tracked path.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commit, never bypassed); the batch record's LIVE STATUS from the FIRST commit, flipped in the same commit as each piece; every unverified claim marked PENDING. Never `git add -A`; add by path and commit by path (`git commit <paths> -m …`). Never rewrite pushed history. No attribution trailer on any commit.
- Commit messages say `Part of VX-<member>` and state the traced mechanism and the pin. The repo is PUBLIC: every commit message and note is public copy — no personal identifiers, no absolute home paths (write `~/…`), no session scratch paths in tracked files.
- A fix needs a self-traced concrete mechanism; every bug-class fix lands with a red-on-old pin verified against the old tree; a pin green on both sides exposes the finding as hollow — record it, do not fix it. Ambiguity that does not gate the core: build the most spec-defensible option, mark it PROVISIONAL (`P-1361-B<n>-<k>`) with the alternatives beside it. **A change to what a drop DOES (a landing, a membership, an import, a refusal that becomes an act) is never a silent fix:** it is PROVISIONAL with its alternatives, or a stop where the brief reserves it.
- **STOP-AND-RETURN (say what and why in the batch record, commit, push, end your turn, before writing the line):** any line under `Sources/VariorumCore/` (operations, queries, domain, sync, a schema or migration), `Package.swift` or a dependency; `App/Variorum/Variorum/Workspace/`, `RootView` or `WindowRegistry`; `Features/Editor/EditorTextView.swift`, `Surface/PaneSurface.swift`, `Shared/EditorBrain/` (batch 4's brief opens `Features/Editor/BlockDecor.swift` alone); `Features/Takes/` (unless the brief says VX-1354 was added); the MCP door (`Features/MCP/`); any file under `App/Variorum/Shared/` (it adds the phone's suites to the merge gate — the orchestrator must tell the stage holder first); canon (`notes/AppSpec.md`, `notes/SurfaceContracts.md`, `notes/OperationContracts.md`), a skill file or CLAUDE.md.
- Comments in code follow CLAUDE.md's comment rule: what is true now and why, at most one pointer; no dates, no her-words, no ladder, round or batch ids, no status words, no tombstones. Test oracle explanations and measured TextKit/AppKit/SwiftUI mechanism notes are kept.
- New user-facing words are sentence case, never capitals for emphasis, and every one is PROVISIONAL for her. A window that runs over changed words adds `DeadVocabularyTests`, `VocabularySweepTests`, `CommitVocabularyTests`, `StatusSeamVocabularyTests`, `SnippetsVocabularyTests`, `CopyRegisterPinTests` and `Phase13pCopySweepTests`.
- No subagents, except at most one Sonnet subagent (`model: "sonnet"`), read-only, for an EXTERNAL fact. Repo reading is never delegated.
- Watch your context: past about 400k tokens, commit, write what remains in the record's LIVE STATUS, and return.

**The WINDOW PLAN an implementer leaves in its batch record before READY:** (1) the built trees' SHAs and DerivedData paths, fixed and old; (2) each leg — the TYPE-name array, the knobs, normal host or `Tools/active-host`, the expected totals, and the predicted reading named before it runs; (3) for each old-tree leg, exactly what is reversed, what is predicted RED and what stays green; (4) minutes per leg, honestly; (5) the walk checklist for the batch's look: each row a place, a gesture, and what the captures must show.

## STAGE & COORDINATION

`dec23-stage` holds the stage between grants. REQUEST early (what, minutes, claim `vx-1361`); READY as a separate message when built and able to start now; GO only from `dec23-stage` with the exact claim line; RELEASE, then one result line quoting the run's own. A hosted window and a walk are separate requests; a leg or walk of 4 to 20 minutes can slot between longer windows. The stage holder clears other app instances before a walk's GO. Merges go to `dec23-stage` too, one at a time, on its GO. **No app code merges into main until 1.7 is released** (her ruling of 2026-12-23): the run builds to ready-to-merge and queues.

## THE LOOK — how a batch's live evidence is gathered (binding on whoever drives)

- **No pointer or key tool is EXECUTED outside a held claim — not in a rehearsal, not behind a stub** (VX-1232's incident I-1232-1). In preparation a driver only COMPILES helpers and reads.
- Only inside a window the orchestrator opened. Read `Tools/WalkKit/README.md` first ("Build the helpers", "The osascript recipe", "Pitfalls met", the VisualWalk section and the drag-walk facts) and check the terminal host's grants before any act (Accessibility and Screen Recording; if either is false the look is HELD, never worked around).
- The app is the batch's own built product (`App/Variorum/DerivedData/vx1361-b<N>/Build/Products/Debug/Variorum.app`) on the DEV store (`io.lduarte.Variorum.debug`). It stays signed out; Resume Sync is never pressed; no Castle or posture change; a What's New sheet is dismissed if it shows. Zero instances by path before the launch and after the quit; the quit is the quit Apple Event to YOUR pid, never a kill by name; `Tools/WalkKit/guard.sh --author` before every act (her app running or her hands at the machine stops the look — final, never retried around).
- The quit ladder: the quit Apple Event to YOUR pid first; if a drag loop shows in `sample`, a second mouse-up, then the per-pid quit again; the BUNDLE-ID quit (`io.lduarte.Variorum.debug`, never `io.lduarte.Variorum`) only when exactly one instance runs, its path is your own DerivedData product, and `/Applications/[V]ariorum.app/Contents/MacOS` matches nothing. Any of the three failing: stop and report. Never a signal.
- The pointer is `cliclick` (`c:`, `dd:` `dm:` `du:`, `w:`); every key goes through `Tools/WalkKit/keys.sh`. A drag is driven in small steps with waits, and captured WHILE held over each target (the lit line is the evidence), then dropped and captured again.
- **Every look's checklist carries the seven cases per surface** (OBJECTIONS ON RECORD, OB-2): an eligible drop, a refused drop, a self drop where one exists, a cancel (Esc mid-drag, and a release over nothing), undo after a landed drop where the act has one, text dragged in from another app (TextEdit serves), and one unrelated destination. A case that does not exist on a surface is written as such, never left out.
- **A driven drag may not reach a drop target in the sidebar** (VX-375, proven on main in October: the image moves, the source's session runs, and no sidebar `.dropDestination` is consulted; VX-1232's leg E did land `.onDrop` imports there). A sidebar row whose landing cannot be driven is reported as NOT DRIVABLE with what was tried — never as a pass, never as a product fault. The orchestrator then brings her the roads: her own hand on the Debug app, or a UI test that drags.
- Dev-store content is the agents' to dress: make whatever notes, books and shelves the checklist needs through the app's own doors, and say in the record what was made. **Notes titled "CMP …" belong to another effort's study: never drag, edit or delete one**; a walk's drag sources are its own throwaway notes. At release the stage holder is told which notes and books the walk made and whether they are still there. TextEdit is quit without saving into iCloud.
- Captures go ONLY under the ignored `App/Variorum/DerivedData/vx1361-b<N>-screens/`: stills by `walk-cap`; motion by a screen recording of the window's rect, raw and uncut. Name each file for its checklist row. Run `words-guard` before any capture that could include Settings.
- The driver's report is a table: checklist row · the file(s) · what was done · nothing about whether it "passed". The orchestrator reads the files.

## LIVE STATUS (the orchestrator flips rows; an implementer flips its own batch record's lines in its own commits)

| # | Item | State |
|---|---|---|
| 0 | Kickoff: worktree, branch, the in-flight row on main (`577748a99`), VX-1361 In Progress, announced to the stage holder, this plan | DONE 2026-12-23 |
| 1 | Batch 1 — a note row's drag carries a declared type (VX-1336) | **BUILT; THE HOSTED WINDOW RUN 2026-12-23 23:45–23:54** ("BATCH 1 — THE WINDOW, RUN" below): the old tree red in exactly the five predicted tests, the fixed tree green on the pins, 619 of 619 runnable regression tests passed. The record `notes/plans/vx-1361/batch-1-note-row-token.md`; the fix `4539799e3`, the pins `e62378be7`, the seam `805435a7f`. **NOT WALKED YET** — the walk is queued with the stage holder; the batch stays open until it is read |
| 2 | Batch 2 — the sidebar's drops (VX-1337's import and Open-list halves · VX-1338) | BRIEFED; LIFT given (batch 1's hosted window has run); its implementer spawned 2026-12-23 23:58 |
| 3 | Batch 3 — the Bookcase's and Snippets' drops (VX-1357 · VX-1358) | NOT STARTED |
| 4 | Batch 4 — the grips (VX-1391 · VX-1359) | NOT STARTED |
| 5 | Batch 5 — words where a door fails or does nothing (VX-1362 · VX-1348) | NOT STARTED |
| 6 | Batch 6 — the other window under a drag (VX-1339) | NOT STARTED |
| 7 | The ladder (REVIEW_PROMPT verbatim, a fresh `opus-reviewer` per round) | NOT STARTED |
| 8 | The final comment pass and the closeout docs | NOT STARTED |
| 9 | Ready to merge: told to the stage holder and queued; the merge waits for 1.7 | NOT STARTED |

## INCIDENTS (said plainly; each in the handoff)

None.

## TICKETS FILED BY THIS RUN (triaged at the closeout; listed in the handoff)

None yet.

## HER BUNDLE (held for her; each built to the stated default and flipped at her word)

The three kickoff questions (HER QUESTIONS). Every PROVISIONAL a batch makes is added here by the orchestrator when the batch closes.

- **P-1361-B1-1 — what a file, or words from another app, do on a book's row in the Bookcase** (it arrives with batch 1's fix, and is HER QUESTIONS 3's default (a)). Built: the row takes a note's row and nothing else; a file dragged there reaches the Bookcase's own import under it (predicted; the walk's row C6b proves or refutes it), and words from another app are taken by nothing. Before: the row read both as a note id and refused. Alternatives: the file or the words become a note inside that book (new behaviour); the row takes them only to refuse in words of its own.
- **For her to know (batch 1):** a note's row dragged out of Variorum into another app now drops nothing, where it dropped the raw id.

## OWED AT THE CLOSE (gathered as the run goes; beyond CLAUDE.md's standing ritual)

- SurfaceContracts lines, in place with one pointer each, for whatever the run changes on the sidebar's drops, the Bookcase's drops, the Snippets zone, the status seam's import receipt and the quick-entry box; the dated entry in `notes/AppSpecRecord.md`; `Tools/canon-size`.
- `notes/QUESTIONS.md`: ONE bundle entry for this run's PROVISIONALs, at the merge moment.
- A residual umbrella for whatever this run files (search for an existing one first).
- If VX-1354 is not added: the handoff says so in its first lines, in the words of THE ROSTER.
- **Main moved to `6955d643c` (PR #88, the 1.7 notes; no compiled code) on 2026-12-23.** Merge it into this branch at a seam where no implementer is live, and before the merge request. With it the phase skills' "Reading a gate" changed: a whole-Mac gate always takes the screen, waits while she is using the Pro, and runs in parts through `Tools/hosted-run-parts`. The orchestrator re-reads that section from the merged skill file before the gate.

## THE LADDER

*(Findings and dispositions land here, repo-first, before any fix session sees them.)*

## BATCH BRIEFS AND RECORDS

### BATCH 1 BRIEF — a note row's drag carries a declared type (VX-1336)

**The fault, in her terms.** Dragging a note's row out of the Library or the Pool can put the note's internal id into her writing, or make a new note whose whole text is that id.

**Read beside this brief:** the ticket VX-1336 (in `~/dev/variorum/notes/TICKETS.md` by title; its body is quoted here: "a Library row's drag carries its bare note id as plain text, so dropping it on the sidebar mints a note whose text is the id, and any plain-text editor accepts it as words; the Pool row and other row drags carry bare ids or raw tokens the same way"); `notes/plans/vx-1232/batch-4-fixes.md` — THE ONE MECHANIC, THE PINS, and FOR THE ORCHESTRATOR item 1 (the accept sides on others' ground, written down by the session that built the book token); `notes/plans/vx-1232/batch-4-drag-sweep.md` — THE INVENTORY (both tables) and leg E; `notes/plans/vx-1232/batch-4-look-b.md` — rows E1, E2, E5, E6; `notes/TEXTKIT2_NOTES.md` — the drag destination sequence finding (13f W12) and its pin `PoolDragTests.theWholeAppKitDropSequenceReachesThePoolBranch`. SurfaceContracts: The app (the sidebar; the Open list), The Library, The Bookcase and books (the Bookcase; the membership choice sheet), The note (the editor language).

**What to build.**
1. **The inventory first, in your record.** List every drag SOURCE in `App/Variorum/Variorum` (`.draggable(`, `.onDrag`, `ChipDragSource`, an `NSItemProvider`, an AppKit dragging session) with the type each publishes, and every drop TARGET (`.onDrop(of:`, `.dropDestination(for:`, a `DropDelegate`, `registerForDraggedTypes`) with the types it takes and what it does with them. Mark each source that publishes plain text and each target that reads a dropped string as an id or a token.
2. **A note row's drag publishes a declared token and no plain text.** At least the Library's note row (`Features/Library/LibraryCatalogView.swift`, `postRow`'s `.draggable(hit.id)`) and the Pool's row (`Features/Pool/PoolPostsView.swift`, `.draggable(item.postID)`); plus every other source your inventory finds publishing a bare id or a raw token — EXCEPT the Lenses and Compare grips (VX-1354, not a member: leave them, and name them on the pin's allow-list with that ticket). The token follows THE TWO MECHANICS: its own exported type in the `io.lduarte.variorum.` family, declared in `VariorumInfo.plist`, a line in `DragTypeDeclarationTests`. A view or type two features consume lives in the shared home (`Core/Views/`).
3. **The targets that are meant to take a note's row take the token, and nothing reads a dropped string as an id.** The Bookcase's book row (`Features/Shelf/ShelfView.swift`, the `.onDrop(of: [.plainText])` that calls `model.addPost`) and whichever sidebar row took leg E6's drop must keep working for a note's row and must stop reading arbitrary text as a note id. What each of those drops DOES stays exactly as it is (the same call, the same refusals, the same sheet or none): this batch changes the payload's type and nothing else. Lights, sheets and words on those drops are batches 2 and 3.
4. **The foreign-text doors stay** (the sidebar's import, the Snippets area's drops, the editor's own text drop): text dragged in from another app, or prose dragged out of an editor, is text. After this batch no drag that begins on a row reaches them.

**The pins (each red on the old tree for the traced reason).**
- A source walk, app-wide, in the shape of `BookDragPayloadTests`: every drag source hands a declared token type; every target that takes plain text or `String` is on a NAMED allow-list with its reason (a foreign-text door, or VX-1354). A new unlisted source or target fails the pin.
- The token is never text: its exported types hold nothing that conforms to `public.text`.
- The editor refuses it: the pasteboard a row's drag publishes, driven through the whole four-step sequence on a mounted `EditorTextView`, ends with the note's text unchanged; on the old tree the same drive ends with the id in the text. (Pin only: a product line in `EditorTextView.swift` is a stop.)
- The add road still works: a note token delivered to the book row's drop joins the book, through the row's own handler.

**The walk checklist you leave in your WINDOW PLAN** covers at least: a Library row and a Pool row, each held over and dropped on (a) the sidebar's empty area, (b) Write's text in a second window, (c) the Snippets area's dashed zone — nothing minted, nothing typed, no "Imported" line; (d) a Library row dropped on a Bookcase book row in a second window — the note joins; (e) the same onto the sidebar row of leg E6. Say for each whether the pointer shows the copy badge during the hold.

**Reserved (STOP-AND-RETURN, beyond the traps' list):** any wish to change what a drop does; any source whose honest payload is unclear (is this text, or an id?); the Snippets rows' `PoolViewModel.dragProvider(blockID:)` if it publishes anything but its own declared type — write down what it publishes and stop before changing it, because the editor's pool branch reads it.

### BATCH 1 — THE WINDOW, RUN (2026-12-23 23:45:27–23:53:57, claim `vx-1361` on the stage holder's GO, the orchestrator's hands; every leg `test-without-building` through `Tools/hosted-run --targeted` on the prebuilt trees of the batch record's WINDOW PLAN; normal host; load 34 at the claim, 19 at F2's start; evidence in the ignored `App/Variorum/DerivedData/vx1361-b1-w/`)

| Leg | The run's own line | Read |
|---|---|---|
| O1 — the pins on the OLD tree | "✘ Test run with 36 tests in 4 suites failed after 23.323 seconds with 27 issues." | 36 executed, 4 suites named and 4 executed; 5 failed, 31 passed. **Exactly the five predicted:** `DragPayloadTests.everyDragHandsADeclaredToken` (4 issues) · `.everyTargetThatTakesTextIsNamed` (1) · `.aBooksRowTakesANotesTokenThroughItsOneHandler` (2) · `.aNotesRowDroppedInANotesTextLeavesItsWordsAlone`, both rows (8) · `.aNotesRowDroppedOnAnImportDoorMintsNothing`, both rows (12). Each red for its traced reason (the old rows hand a `String`; the editor's four steps accept it and the id stands in the text and the store; each import door takes it), none for a compile error. No pin is hollow |
| F1 — the pins on the FIXED tree | "✔ Test run with 36 tests in 4 suites passed after 22.810 seconds." | 36 executed, 4 of 4 suites |
| F2 — the 103 regression suites, FIXED | "✔ Test run with 631 tests in 103 suites passed after 379.355 seconds." | **Not as predicted in one number:** 619 executed against the plan's floor of 620, so the runner's own verdict reads "ZERO EXECUTED (2)" and the leg is not called green by that verdict. From the result bundle: all 103 named suites are in it; 101 executed, 619 passed, 0 failed; 2 are opt-in suites skipped whole by their own knobs — `DebugOracleSingletonWindowTests` (7 tests) and `LibraryListFaceRigTests` (5). 631 − 12 = 619: the plan's floor was miscounted by one (the two gated suites were left in the mechanically derived list). Nothing failed and nothing ran zero by a wrong name |

After each leg: zero Variorum instances by path, 0 new `Variorum-*.ips` since 23:45, no Problem Reporter. The throwaway old worktree is removed. The result lines went to the stage holder with the miscount said; a re-run at a floor of 619 is its call.

### BATCH 2 BRIEF — the sidebar's drops light where they act and say what they did (VX-1337's import and Open-list halves · VX-1338)

**LIFT first.** Batch 1's source pins read this worktree's files, and its hosted window has not run. Until the orchestrator's message says LIFT you write nothing under `App/`: read, trace, and write your record (`notes/plans/vx-1361/batch-2-sidebar-drops.md`). If you are ready to edit before LIFT, commit the record, push, and end your turn with the words WAITING FOR LIFT.

**The faults, in her terms.** (1) Dropping text or a file on the sidebar makes a note, and nothing lights while she holds it there, so she cannot tell the drop will act. (2) After such a drop, "Imported 1 note." stands in the sidebar's foot until the app quits. (3) Dragging a row of the Open list to reorder it moved nothing in three driven takes.

**Read beside this brief:** batch 1's record whole (`notes/plans/vx-1361/batch-1-note-row-token.md` — its inventory with the IMPORTS column, FOR THE ORCHESTRATOR, the pins you now inherit); the tickets VX-1337 (with its comment) and VX-1338 by title in `~/dev/variorum/notes/TICKETS.md`; `notes/plans/vx-1232/batch-4-look-b.md` rows E1, E5 and the end note of leg E; `notes/plans/vx-1232/batch-4-look-d.md` rows G1, G1b, G1c and I1; `notes/plans/fixes/vx-283-sidebar-library-polish.md` — its FOR A LATER READER and "U2c — THE MAIN-BUILD CONTROL" (a driven drag reaches no sidebar drop target: VX-375); the Bookcase's import drop as the pattern for a lit import (`Features/Shelf/ShelfView.swift`, the `BookcaseImportDrop` delegate with its `targeted` binding and outline; `Features/Import/DocumentImporter.swift`). SurfaceContracts: The app (the sidebar; the Open list and Starred; the status seam's paragraph, whole), Doors to the outside (Import).

**What to build, each on its own traced mechanism and its own red pin.**
1. **The sidebar's import lights while a drop there would act, and only then** (VX-1337). After batch 1 the only drags that reach it are files and text from outside the app. The light follows the Bookcase's import outline (the false-offer rule: nothing for a drag the door would not take). What the drop does is unchanged.
2. **The import's words go through the one status seam** (VX-1338): a receipt for what landed, a refusal for what did not, each with the seam's own lifetime under `receipt_style`; nothing left standing in the sidebar's foot. Trace where today's line is written and why it has no lifetime before choosing the road. Where the receipt then shows is PROVISIONAL (`P-1361-B2-<k>`), with the alternative (the foot's own line, given a lifetime) beside it. The words themselves stay as they are unless the seam's vocabulary pins refuse them.
3. **The Open list's reorder: a trace, and a fix only on a product fault.** VX-375 says a driven drag never consults a sidebar `.dropDestination`, on main itself, so three driven misses prove nothing about her hand. By reading and by the hosted pins (`OpenListDragFaceTests`, `OpenListDragMountTests`, `OpenListDropDoorTests`, `OpenListDropRuleTests`), decide which it is: a product fault you can state as a mechanism and pin red, or no fault found. No fault found is a finding: write what you ruled out and what a hand check would show, and the orchestrator asks her for that check. Never a speculative change to `Features/Library/OpenListDrag.swift`.
4. **A Pool row held over the sidebar lights nothing** (the ticket's comment): after batch 1 nothing there takes a note's row, so dark is the honest face. Say so in your record with the pin that holds it; build nothing.

**If she adds VX-118** (the sidebar's FILE drops go through the document importer) the orchestrator sends it as a separate message. Until then the sidebar's file drop keeps its plain import, and your record says in one line what a Variorum document dropped there does today.

**The pins.** For 1: the door's lit state as a pure rule or an oracle the mounted column answers (lit for a file or foreign text, dark for a note's token, a book's token and an Open row's token). For 2: the import's receipt reaches the seam as a receipt and nothing writes the foot's line; red on old because the old line never clears. For 3: only if a fault is traced. Batch 1's `DragPayloadTests` allow-list is edited wherever a target's accepted types change, never loosened.

**The walk checklist you leave** carries the seven cases (THE LOOK) for the sidebar's import in both voices: a Finder file and a line of TextEdit text, each HELD over the sidebar's empty area (the light), dropped (the note, the receipt, the receipt gone after its lifetime), cancelled with Esc and by a release outside; ⌥⌘Z after the import; a note's row and a book's row held there (dark); an Open row dragged to another slot (reported as driven or NOT DRIVABLE, never as a pass).

**Reserved (STOP-AND-RETURN, beyond the traps' list):** any change to what the sidebar's drop does with text or a file; any change to the Open list's drop rule without a traced fault; `Features/Import/DocumentImporter.swift` unless VX-118 was added.

