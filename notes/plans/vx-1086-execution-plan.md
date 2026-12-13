# VX-1086 — Wings: the EXECUTION PLAN and run record

**Ticket** VX-1086 (Umbrella, Books, Medium, `1.7`, `wave 2`) · **Branch** `vx-1086-wings` · **Worktree** `~/dev/variorum-vx-1086` (Pro) · **Shape** `/architect-phase` · **Stage coordinator** dec11 (claim name `vx-1086`) · **Design record** `notes/plans/vx-1036-organizing-inside-a-book.md` (§4f over §4d over §4b; rulings in §5) · **Mockup** `notes/plans/vx-1036/mockup-3-round-2.html`, frames 5–7 (`?only=f5` · `f6` · `f7`, `?theme=dark`; render off-screen, never a window on her screen)

**STATUS — OPEN. Kicked off 2026-12-13 at her kickoff message (§2): an overnight away run, no kickoff sitting — the design is closed. Batch 1 is briefed (§9); nothing is built yet.**

---

## FOR A LATER READER

*(Written whole at the closeout. Until then, the state in lines.)*

- The run builds the three wings features of the closed VX-1036 design — the All Wings Library (VX-1041), Starred by wing colour (VX-1087), Settings ▸ Wings (VX-1088) — and four fixes (VX-1021, VX-1133, VX-1188, VX-1222).
- No schema change and nothing under `Sources/VariorumCore/Sync/`: the choices are five synced `setting` keys (§3, P-1086-A-1), and additional wings reorder through the existing `wing.position` column.
- Four batches, strictly sequential (§4); the live state is §8; each batch's brief is in §9 and its record is the implementer's own file under `notes/plans/vx-1086/`.

---

## 1. The roster (the Linear sub-issue listing, read 2026-12-13 at kickoff — the listing is the roster)

| Ticket | What | Kind | Batch |
|---|---|---|---|
| VX-1088 | Settings ▸ Wings: reorder the wings, a colour for each, the two per-wing switches, rename · Move Everything… · Delete · New Wing, the Starred choice | Feature | 2 |
| VX-1041 | The All Wings Library: "all wings" last in the wing dropdown, its search, the ⌘K row, the Library's line removed | Feature | 3 |
| VX-1087 | Starred across wings: other wings' stars wear their wing's colour | Feature | 4 |
| VX-1021 | A book whose wing was deleted shows on no Bookcase | Bug (ruled 2026-12-05) | 1 |
| VX-1133 | A dangling-wing book's bulk tagging refuses and its outflow skips | Bug (ruled 2026-12-05) | 1 |
| VX-1188 | The Timeline's Entry date, Last touched and Major revision views list notes from every wing | Bug, rider | 1 |
| VX-1222 | After a wing is renamed, the sidebar's Open list keeps the old name | Bug, rider | 1 |
| VX-1331 | Delete Wing's confirm says nothing about the wing's Trash | Wording, rider — seated by her after the kickoff (2026-12-13) | 4 |

Seen on the board and NOT in this run (listed for her in the handoff, never built here): VX-987 (a "wing blind" search — the All Wings Library may answer it), VX-1022 (the switcher can switch into a wing deleted while its list stood open), VX-834 (the view a wing opens on — the design says it "fits this pane"), VX-957, VX-1067.

## 2. Her words for this run, and the rulings that bind it

**The kickoff message (2026-12-13, verbatim):**

> Wings: the All Wings Library, Starred by wing colour, and a Wings pane in Settings. The design is closed and the members are VX-1086's sub-issues. Read first: the ticket VX-1086 (my rulings, the colour ruling of 2026-12-03 included); `notes/plans/vx-1036-orchestrator-handoff.md`; the design record `notes/plans/vx-1036-organizing-inside-a-book.md`, §4f first, then §4d's wings; the mockups it names; SurfaceContracts' sections for the Library, the sidebar, search and Settings. The choices are synced settings: no schema change, and nothing under `Sync/`.
>
> VX-1021 and VX-1133 (a book whose wing was deleted) are ruled on their tickets; VX-1188 and VX-1222 are small fixes that ride. Every drag this run builds shows a line where the drop will land (my rule of 2026-12-05); the Wings pane's reorder is one.
>
> The fence. You own the Library, the sidebar, the toolbar's wing label, search across wings, ⌘K's row and Settings ▸ Wings. The tag fold (VX-1186) owns `Sync/`, `Domain/RuleGrammar` and the tag queries; the polish round (VX-1232) owns lanes, gatherings and book pages, and reuses the tag colour selector you also reuse — if either of you must change the selector itself, say so to dec11 first; Takes & Compare (VX-1170) owns the Takes and Compare boards and the editor seam.
>
> This is an overnight run and I am away: do not wait for me. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. No kickoff sitting is needed: the design is closed; where it is silent, build the most defensible reading, mark it PROVISIONAL and list it for me. The stage coordinator is dec11, a session on this Mac: announce yourself to it and take every stage act and your merge through it. What needs me is held and bundled for the morning while the rest continues; the features I should try with my own hands go onto VX-1286.

**A rider seated after the kickoff (2026-12-13, relayed at her word by her sitting session): VX-1331.** Delete Wing's confirm reads "It's empty. Its shelves go with it; nothing else is touched." and says nothing of the wing's Trash: what was deleted inside the wing and is still in the Trash stays there, reads as Home's from then on, and comes back to Home if put back. It rides this run — the existing confirm and the Delete door of Settings ▸ Wings. Her words on the wording, verbatim: "it can provisionally choose the wording and i'll review the wording before 1.7 is released, in the session that ereleases it." So the sentence is this run's to choose, PROVISIONAL, listed with its place in the handoff and added to VX-1286.

**The rulings, by id (the design record §5 holds her words; nothing here is re-asked):**

| id | What it rules for this run |
|---|---|
| R-1036-9 | Search across wings and Starred across wings are planned whole — "I don't want it to be halfbaked". |
| R-1036-11 | A wing stays out of all-wings Starred by its OWN per-wing setting ("a per wing "exclude from general starred""). |
| R-1036-12 | These choices sync ("i think they should sync"). |
| R-1036-13 | `#tag` in an all-wings search matches that path in every wing taking part (held with her doubt). |
| R-1036-22 | All wings is a wing option showing an All Wings Library — "it should just be a Wing option … it should provide a view of your All Wings library … even though it's not a normal wing that the picker will choose. then you can search several times in all wings". |
| R-1036-23 | The Library's line goes — "everything — sortable, searchable". |
| R-1036-24 | Settings ▸ Wings reorders the wings ("which also changes the default keyboard shortcut for each and lets cycling through be more natural") and colours them. |
| R-1036-25 | Starred across wings by star colour, no wing name — "whatever wing you're in can have the normal star color, and other wings can just have other color stars". |
| R-1036-26 | No line names a left-out wing — "it's a deliberate choice to exclude it, made for privacy." |
| R-1036-27 | ⌘K as drawn — "command K looks good." |
| R-1036-36 | One per-wing switch decides both all-wings search and the All Wings Library. |
| R-1036-41 | Home reorders and takes a colour like any wing; all-wings Starred keeps her one star order; a search in the All Wings Library shows the "in: all wings" chip. |
| the colour ruling, 2026-12-03 (on VX-1086) | A wing's colour is chosen the way a tag's is — "yeah i want wings to follow on being able to choose the color for them." The twelve defaults plus hex; it supersedes W-5′'s fixed token set and widens W-9′'s "token names only" for the colour value; it stays a synced setting, the theme tints the validated-hex precedent. |
| the dangling-wing ruling, 2026-12-05 (on VX-1021 and VX-1133) | Her pick: "It reads as Home's, everywhere" — a book whose wing is gone shows in Home and every door treats it as Home's; nothing of hers is deleted by a sync race. |
| the drag rule, 2026-12-05 | Every drag shows a line where it will drop; the Wings pane's reorder is one. |

**The fence, as this run reads it.** Mine: `Features/Library/`, the sidebar (`SidebarView`, Stars, the Open list), the toolbar's wing label, the wing switcher's faces, the search's wing scope, `Features/CommandPalette/`'s last row, `Features/Settings/` for the new pane, and the core's wing queries and operations. Not mine, and never edited here: `Sources/VariorumCore/Sync/`, `Domain/RuleGrammar`, `Queries/TagQueries.swift` and the queries that read a rule's or a lane's tags (VX-1186); the lanes' and gatherings' faces, book pages, Gathering Settings, New Gathering, the inline tag field (VX-1232); the Takes and Compare boards and the editor seam (VX-1170); the MCP door (no effort's this wave — its answers stay byte-unchanged). Two borders are crossed only as told to dec11 first: the colour selector's door (batch 2) and the search composer's wing predicate (batch 3).

## 3. The design as this run builds it

The design's wings lines (W-1, W-2′, W-3′, W-4′, W-5′ as amended by the colour ruling, W-6, W-8, W-9′, W-10; §4f's wings bullet) are built as written. Where the design is silent, the architect's fill is below, each PROVISIONAL and listed for her in the handoff (ids `P-1086-A-<k>`; batch fills are `P-1086-B<n>-<k>`).

**P-1086-A-1 — storage: five synced `setting` keys, ids, enums, hex and position keys only (the PLAIN promise "enum semantics, no prose" holds; no key carries a wing's name).**

| key | value | absent or malformed reads as |
|---|---|---|
| `starred_scope` | `wing` · `all` | `wing` |
| `wings_out_of_all` | a JSON array of wing ids (`""` is Home): the wings switched OUT of all-wings search and the All Wings Library | none out — every wing takes part, a new wing included |
| `wings_out_of_starred` | a JSON array of wing ids: the wings switched out of all-wings Starred | none out |
| `wing_colors` | a JSON object, wing id → a colour as `TagColorChoice.stored` writes it (a default's name, or `#RRGGBB`); canonical: keys sorted, hex uppercase | no chosen colour — the wing wears its default (P-1086-A-3) |
| `wing_home_position` | Home's place: a fractional-index key in `wing.position`'s own key space | Home first |

Each is one row, written through `upsertSetting` by its own operation, no-op guarded on the canonical string. An id naming no live wing is ignored at read and dropped at the next write of that key; `deleteWing` drops the wing's id from the three id-holding keys in its own transaction. Under sync each key is whole-value compare-and-set: of two devices changing the same key offline, the first change the server takes wins whole and the other device's change is dropped (SyncSpec §6's metadata row) — so two devices each flipping a DIFFERENT wing's switch offline keep only one of the two flips. The alternative for the record: one key per wing (finer merges, an unbounded key space, rows that outlive their wing — `setting` is never tombstoned).

**P-1086-A-2 — the order.** One pure rule (`Domain`) orders Home and the additional wings by `(position, id)`, Home's position being `wing_home_position`; `WingsModel.rows` reads it, so the switcher's list, ⌘L's sheet, ⌘1–⌘9, both cycles, Settings ▸ Wings and the phone's wing list all follow her order. A reorder of an additional wing writes its `wing.position` (the existing synced column, `FractionalIndex.between`); a reorder of Home writes the setting. Her door is undo-less (the wing mint's and rename's posture). **The AI door's `list_wings` stays byte-unchanged** — Home first, then the additional wings in their order (MCPSpec's own words) — a follow-up ticket asks whether it should follow Home's place.

**P-1086-A-3 — a wing with no chosen colour wears a default from the twelve.** Home: sea. An additional wing: by its rank among the live additional wings in creation order (`created_at`, id), through the fixed sequence clay · ochre · plum · slate · rose · brick · sand · moss · iris · lagoon · cobalt · sea, wrapping. The pane's swatch shows it inside the dashed ring (the tag swatch's "none chosen" face) and the popover's "none" returns to it. The alternative for the record: a hue hashed from the id (never shifts when a wing is deleted, but two wings can collide).

**P-1086-A-4 — where a wing's colour shows.** The pane's swatch; a dot per wing in the masthead dropdown and in ⌘L's sheet (the legend); a dot leading every row of the All Wings Library (books, notes, cards, timeline rows, search groups); another wing's ★ in all-wings Starred. The dot's and the star's hover and VoiceOver label name the wing ("in ‹wing›"); nothing on the row does. The Open list's cross-wing indicator stays the wing's name (R-1036-25's own contrast). Every colour resolves through `TagColorInk` — no literal colour outside the token layer.

**P-1086-A-5 — "all wings" in the dropdown.** The masthead ▾ list's last entry on BOTH hosts, drawn only while a second wing exists. On the Library it switches the Library to All wings in place; on the Bookcase it opens the Library in All wings. ⌘L's sheet, ⌘1–⌘9 and the two cycles never reach it ("not a normal wing that the picker will choose").

**P-1086-A-6 — what All wings is.** A view of the Library only, per window, in memory (a launch opens in her wing): the app's standing wing does not change, so the sidebar's "in ‹wing›", new notes, the Bookcase, the Pool, tags, the capture doors, the Trash door and Archived stay where she was. It stays until she picks a wing: any deliberate switch (the ▾ list, ⌘L, ⌘1–⌘9, a cycle) ends it; a press on the Library masthead's word while it reads "all wings" returns to the Library of the wing she stands in; the cross-wing follow ("Now in …") after opening a row never ends it. A wing switched out is absent, the standing wing included, and nothing says so. "The Library remembers where you were" keys All wings as its own place.

**P-1086-A-7 — a row's acts run in the row's own wing.** In the All Wings Library every row act (the tag "+" and its suggestions, add to book, Move or Copy to Wing, share, star, delete, export) reads the NOTE's wing, never the app's. What a bulk act over a selection that spans wings does is an in-batch fork reserved for the architect (batch 3 returns the inventory before building that half).

**P-1086-A-8 — ⌘K.** While more than one wing takes part, the palette's results end with "Search all wings for “‹words›” ›" after "All matches in the Library ›"; pressing it re-asks the same words across the wings taking part, in place, until the palette closes; "All matches in the Library ›" pressed after widening opens the All Wings Library with the words.

**P-1086-A-9 — Starred.** `starred_scope = all` lists every star in her one star order: the standing wing's with the normal ★, another wing's in that wing's colour, none from a wing switched out of all-wings Starred — whose own stars still show while she stands in it. Opening another wing's star is an ordinary open: the app's wing follows it ("Now in …"), a book as a note. **The phone's Starred stays this wing's** and its wing list follows her order; the phone's colour faces and its All Wings Library are MobileSoul rows, not this run's.

**P-1086-A-10 — Settings ▸ Wings.** The twelfth pane, after Tags, as frame 7 draws it: the Starred choice; one card per wing in her order — grip, the ⌘-number its place gives it (the first nine), the colour swatch opening the tag colour popover, the name, what it holds, the two switches; Rename… · Move Everything… · Delete… on every wing but Home; New Wing… below. The reorder is a drag with a line where the card will land, with Move Up / Move Down as its keyboard and VoiceOver road.

**P-1086-A-11 — VX-1331's sentence (PROVISIONAL at her word; hers to review before 1.7).** Delete Wing's confirm, on every door that asks it (the masthead menu's and the pane card's are one ask): "It's empty. Its shelves go with it. Anything deleted from it that is still in the Trash stays there, and comes back to Home if you put it back." Text only, always shown. The alternatives for her: the ticket's draft ("Anything of its still in the Trash stays there, and comes back to Home if you put it back."); or the Trash sentence shown only while that wing's Trash holds something.

**The colour selector's reuse (the colour ruling's "the run's plan settles how").** The brain `TagColorSelector` is used as it is. The popover is extracted from `TagColorDoor.swift` into one Tag-free door taking a title, a stored choice, the "none" face and the write; `TagColorDoor` keeps its name, its init and its behaviour as a wrapper, every existing pin unmodified. dec11 is told before batch 2 starts (her fence line).

## 4. The batches (four, strictly sequential; one acceptance unit per implementer session; a fresh `opus-implementer` each)

| # | Batch | Members | Kind · acceptance evidence |
|---|---|---|---|
| 1 | **The four fixes** | VX-1021 · VX-1133 · VX-1188 · VX-1222 | Operations/domain plus two app call sites — a red-on-old pin per member (behavioural revert), the dangling-wing class sweep table, the core package whole; the hosted pins at the orchestrator's window. |
| 2 | **Settings ▸ Wings** | VX-1088 | UI + operations — the five keys and their operations (state-transition tests), her order everywhere it reads, the pane; hosted pins; the walk, both voices. |
| 3 | **The All Wings Library** | VX-1041 | UI + queries — the reads over a set of wings (query tests, the P1 pin), the dropdown's entry, the rows' dots, the search and its chip, `#tag`, ⌘K's row, the removed line; hosted pins; the walk. |
| 4 | **Starred across wings** | VX-1087 · rider VX-1331 | UI + one read — the across-wings list with the per-wing switch, the stars' colours; the Delete Wing confirm's sentence; hosted pins; the walk. |

Then: the ladder over the COMBINED diff (`opus-reviewer`, `notes/REVIEW_PROMPT.md` verbatim; a fresh reviewer per round; hard cap five), the orchestrator's acceptance walk on the dev-store Debug build, the final comment pass, `origin/main` merged in, the merge gate at dec11's window (the core package whole · the whole Mac target under `Tools/active-host` · the whole phone target, since `App/Variorum/Shared/` changes), the closeout, and the merge through dec11.

**Sizing (for her, in the handoff):** four units under one theme. Two are phase-sized by the guidance's table — the All Wings Library (a new view of the Library) and Settings ▸ Wings (a new pane with its operations) — so the run sits AT the guidance's line, not past it; the fixes and Starred are small.

## 5. Owed at the close (beyond CLAUDE.md's standing ritual)

- **Canon deltas, two-file shape** *(round 2's m2-1 joins this list: AppSpec §7's wing-table note and §8's wing line, and SurfaceContracts' Library isolation sentence, each gains the deliberate all-wings crossings in place)*: AppSpec §7 (the `setting` comment's key list), §9 (the new operations' one line; the dangling-wing doors), §12 (twelve panes; ⌘1–⌘9 "in her order"; the All Wings Library and Starred's choice) · SurfaceContracts (The app — the sidebar's pane count, Settings ▸ Wings, the Open list and Starred, the keyboard family; The Library — All wings, the search's chip, ⌘K's row; The Bookcase and books — the wing switcher's entry and dots, the phone's wing list order) · OperationContracts (the Bookcase operations — the wing choices and the reorder; `tagAllMembers` / `applyAutoTag`; `bookcaseReadings`) · MCPSpec only if a wire answer moves (the plan: none does) · the dated entry and narratives to `notes/AppSpecRecord.md` · `notes/plans/run-finals-ledger.md` · `Tools/canon-size`'s line in the handoff.
- **The design record takes the colour ruling** (`notes/plans/vx-1036-organizing-inside-a-book.md`: W-5′ and W-9′ amended in place with a pointer here; its STATUS line when all three umbrellas have merged).
- **MOBILE PARITY:** `notes/MobileSoul.md` rows — the phone's wing list follows her order (shipped through the shared model); the phone's Starred stays this wing's; wing colours, all-wings Starred and the All Wings Library are not on the phone (VM-133 holds the search).
- **VX-1286** gets this run's hands-on items for her final look, replacing its one wings line, and VX-1331's sentence with its place (her review of the wording before 1.7).
- QUESTIONS: one bundle of every PROVISIONAL, at the merge moment on latest main; the rulings reconciled against what shipped ("every", "everywhere" — the dangling-wing ruling above all); every ticket this run files triaged and seated; the filed-tickets checklist in the handoff and again as the session's last message; the handoff `notes/handoffs/vx-1086-handoff.md` with suggested 1.7 release-note lines for VX-1259 (the notes file itself is not edited here); the in-flight row retired; evidence and build debris deleted after the merge (a red's log kept in the main checkout's ignored `App/Variorum/DerivedData/vx1086-evidence/`); the worktree removed and the branch deleted both sides; memory updated.

## 6. Environment traps (binding; every batch brief carries this section verbatim)

- Work ONLY in `~/dev/variorum-vx-1086` on branch `vx-1086-wings`. Never switch `~/dev/variorum` off `main`; never commit from it. (`~/dev/variorum-vx-1186` is another effort's worktree — one digit away; check the path you type.)
- **Two writers share this worktree: the orchestrator keeps the plan file, you keep your batch record and the code.** Never edit `notes/plans/vx-1086-execution-plan.md`. Commit by PATHSPEC only — never `git add -A`, `git add .` or `git commit -a`. If a file you did not change moves under your reads, write nothing, report, stop.
- **The fence:** zero lines under `Sources/VariorumCore/Sync/`, `Sources/VariorumCore/Domain/RuleGrammar*`, `Sources/VariorumCore/Queries/TagQueries.swift`, `Sources/VariorumMCP/`, the lanes' and gatherings' faces and book pages (`Features/BookView/`), the Takes and Compare boards or the editor seam. No schema change, no migration. A fix that seems to need one of those is recorded with its mechanism and returned to the orchestrator, never made.
- Instance checks use the bracket form so the pattern cannot match itself: `pgrep -fl '[V]ariorum.app/Contents/MacOS'`, and discriminate by PATH (the test host matches mid-run). A real-store instance (`/Applications/Variorum.app`) is never quit or killed. No Release build and no `/Applications` act in this run.
- Headless `swift build` / `swift test` on the core package never needs the stage; a whole-package `swift test` is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`. `xcodebuild build` and `build-for-testing` (from `App/Variorum/`, `-scheme Variorum -destination 'platform=macOS'`) compile without the runner and need no stage. EVERY `xcodebuild test` / `test-without-building` run, every simulator run and anything on screen needs a HELD stage claim: the ORCHESTRATOR asks dec11 for it (claim `vx-1086`) — an implementer never claims the stage, never launches the app and never runs a hosted test; it ends its turn with the hosted runs listed as OWED: the exact `-only-testing` TYPE names (a file can hold several types; nested suites are named by their parent) and, per pin, the one-line behavioural revert that turns it red.
- Never add a custom build configuration. zsh `pipestatus`. A build is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (`git pull --rebase` first; the pre-push guard runs; a refusal is fixed in the commits, never bypassed); your batch record's LIVE STATUS section written at the START and flipped in the same commit as each piece; unverified claims marked PENDING; synchronous foreground waits only (poll a log with a `grep -q … && break; sleep 5` loop — never end a turn waiting on a background run); never spawn subagents except ONE Sonnet at a time for external facts, read-only; commit before any behavioural revert, announce the revert in the record first, restore with `git restore --staged --worktree <file>` and verify by `git diff`.
- Commits: no attribution trailer of any kind; messages say `Part of VX-<member>`. The repo is PUBLIC — every commit message and note is public copy; placeholder vocabulary for identifiers.
- The server is UNTOUCHED: no PAT use, no Supabase act. The dev store (`io.lduarte.Variorum.debug`) is the only store any walk or test touches; `mcp__variorum__*` tools reach her REAL app and are never called.
- A fix needs a self-traced concrete mechanism; every bug-class fix lands with a red-on-old pin verified by behavioural revert; a pin green on both sides exposes the finding as hollow — record it, do not fix it. Ambiguity that does not gate the core: build the most spec-defensible option, mark it PROVISIONAL (`P-1086-B<n>-<k>`) with the alternatives beside it, IN YOUR RECORD — `notes/QUESTIONS.md` is a shared ledger touched only at the merge moment, by the orchestrator. Ambiguity that gates the core: STOP and report.
- Rendered words are sentence case, never capitals for emphasis; a copy-touching change adds `DeadVocabularyTests` and the wording sweeps to its OWED hosted list.
- Comments in code follow CLAUDE.md's comment rule (what is true now and why, at most one pointer; no dates, no her-words, no round ids, no tombstones).

## 7. Binding principles — the 13b constitution, P-1…P-9 (copied byte-verbatim from the `/architect-phase` skill; binding in every batch, with the skill's applying notes beneath)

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

**Applying the constitution — the skill's precisions (copied verbatim; they bind the same way):**

- **P-1's scope is the ROUTED vocabulary, grown incrementally.** The
  registry covers acts routed through shared doors (menu bar, bottom
  bars, take-card context menus, shortcuts, the ⌘K palette);
  surface-local doors that already work are NOT retro-declared
  wholesale — the registry grows to cover them as work touches them
  (the 1b scope call, reviewer-sustained). Acts whose ONLY doors are
  inline on cards/rows declare the `.surface` door case rather than
  mis-filing under `.contextMenu` (the 3D precedent).
- **P-3 keeps TWO deliberate surface kinds.** The FULL-DOCUMENT editor
  (`EditorTextView` + `BlockRangeIndex` + crystallization/reconciler —
  the app's riskiest, best-tested identity machinery, AppSpec §15 risk
  1) is never absorbed into the pane surface; the PANE surface
  (`PaneSurface`) is the one component every pane composes. Both kinds
  consult the ONE authority (`PaneTextAuthority`) and the ONE per-post
  autosave coordinator (`AppSession.autosave(forPost:)`). Any liveness
  extension (cross-post editing, canvas cards) extends the authority's
  one-live-ring contract ON the authority — never a second liveness
  mechanism beside it.
- **Layer placement:** storage-coupled code lives feature-side, never
  in the shared `Registry/`/`Surface/` layers; the storage owner keeps
  its plumbing — cross-seam moves route bytes through a few NAMED
  internal primitives on the owner rather than exposing storage
  internals (the 3C seam). Parity refactors keep every pre-move name
  as computed forwards/typealiases so every existing pin compiles and
  passes UNMODIFIED — zero test edits is the parity proof (the 3C
  pattern).
- **The overlay/sink delivery law (the starved-host and N14 classes,
  each ended in 13b only after recurring adjacent):** every
  equality-gated sink delivers its stored state AT WIRE TIME — wiring
  is the delivery — and overlay geometry refreshes trigger on EVERY
  input axis (storage edits, width reflows, AND the first post-layout
  display pass); state computed before layout exists is garbage that
  equality gates then freeze. The closing form for any recurrence of a
  fixed class is the sweep table: instance × host/path, each cell
  FIXED-with-named-pin or provably SAFE with the mechanism stated.

## 8. LIVE STATUS and ledger

| # | Item | Status |
|---|---|---|
| 0 | Kickoff: preflight, the worktree, the in-flight row (`eef2cd675` on main), the tickets In Progress, dec11 told | DONE 2026-12-13 |
| 1 | Batch 1 — the four fixes (VX-1021 · VX-1133 · VX-1188 · VX-1222) | **CLOSED HEADLESS** (tip `c3bc4801f`; the record `notes/plans/vx-1086/batch-1-record.md`): all four members FIXED with pins; the sweep's C1–C7, C9, O1 and O2 FIXED, each pin red under its own behavioural revert (twelve reverts, restored clean); C8 provisional (P-1086-B1-1), its visibility pin green; the core package whole "Test run with 4605 tests in 643 suites passed after 131.608 seconds with 15 known issues." (the fifteen are main's own); Mac `build-for-testing` and the phone build compile. Two existing pins re-worded their fixture (a LIVE other wing where they used a missing id — the state the rule now reads as Home's): `StarContextTests`, `PoolTuckTests`. **Hosted window DONE (§9):** the tip "✔ Test run with 33 tests in 8 suites passed after 9.550 seconds."; the rename pin and the stamp-lens pin red under their reverts; **H-1 open:** the in-place reload pin is hollow under its own revert — to batch 3 |
| 2 | Batch 2 — Settings ▸ Wings (VX-1088) | **CLOSED HEADLESS** (tip `46362143a`; the record `notes/plans/vx-1086/batch-2-record.md`): the five keys' rules, read and operations (`WingChoices`, `WingOrder`, `WingColor`, `Operations+WingChoices.swift`), the shared model following her order, the dots, the Tag-free colour door (`TagColorSelector.swift` untouched, no tag-colour test edited), the pane with its drag line and Move Up / Move Down; the core package whole "Test run with 4633 tests in 645 suites passed after 340.191 seconds with 15 known issues."; both schemes' `build-for-testing` compile. **Hosted window DONE (§9):** 53 of 54 suites passed; **H-2 open** — the menu dot's colour pin is red every time (this batch's own). **Walked (§9):** the pane works — the drag's line and landing, the popover, the dots, her order, the doors landing in the main window; **WK-1** (a card's Rename… and Delete… collapse beside a longer name) and **WK-2** (a card's refusal speaks twice) go to batch 4 with H-2 (the pin's read is the wrong side) |
| 3 | Batch 3 — the All Wings Library (VX-1041) | **3a, the reads: BUILT** (`fa095fedd`). **3b, the faces: BUILT, compiled** (tip `c6590ce72`; Mac `build-for-testing` succeeded; core neighbours green) — the core package whole and the phone build run by the orchestrator at the QUIET lift; H-1 was real, its pin rewritten. **Hosted window DONE (§9):** 50 of 51 suites passed; R7, R12 and H-1 each red under its own revert (H-1 closed); **H-3 open** — the bulk Untag pin is red every time, to the fix session. **The walk OWED** (with batch 4's, on the post-fix tip) |
| 4 | Batch 4 — Starred across wings (VX-1087), with the riders VX-1331, WK-1 · WK-2, H-2 and `versionPeerSplit`'s order | **CLOSED HEADLESS** (tip `b92db7be2`; the record `notes/plans/vx-1086/batch-4-record.md`): all built; the core package whole "Test run with 4652 tests in 649 suites passed after 280.650 seconds with 15 known issues."; both targets compile. **F-1** (a star door reads the list as shown) ruled into the first fix session. **Hosted pins (three single-revert products) and the walk OWED** |
| 5 | The ladder · the acceptance walk · the final comment pass | **THE LADDER CLOSED AT TWO ROUNDS** (round 1: 2 MAJOR, fixed; round 2: 0 BLOCKER · 0 MAJOR · 2 MINOR · 2 NIT); the final pass (m2-2, the comments, the comment sweep) in flight; the combined walk READY with dec11 |
| 6 | The merge gate (core · whole Mac · whole phone) | — |
| 7 | The closeout and the merge through dec11 | — |

**Preflight, as read (2026-12-13):** CLAUDE.md and its loaded canon; the master plan's in-flight table and latest closeout; `notes/handoffs/vx-1321-handoff.md`; `notes/plans/vx-1036-orchestrator-handoff.md`; the design record's §1, §4b wings, §4d wings, §4e, §4f, §5 and §6; mockup 3's frames 5–7 (rendered off-screen and read as text); SurfaceContracts — The app, The Library, and the wing switcher's line of The Bookcase and books; OperationContracts in full; MCPSpec in full (batch 1 changes `tagAllMembers` and `applyAutoTag`, which the wire reaches); SessionResiliencyProtocol; PhaseSizingGuidance; KnownFlakes; the workflow-transition record's §2–§6; the two agent definitions; the board snapshot and `notes/QUESTIONS.md` searched for wings. SyncSpec, TEXTKIT2_NOTES and CastleRules are not read: the run touches none of their seams.

**The code as surveyed (one read-only survey, spot-checked; file paths are leads to re-trace, never facts to build on):** Home is prepended by `WingsModel.rows` (`App/Variorum/Shared/WingsModel.swift`), which ⌘L's brain, ⌘1–⌘9 (`Workspace/WingNumberKeys.swift`) and both cycles read; `Queries.wings` orders by `(position, id)` and no operation writes `wing.position` after the mint. `Queries.wingScope(column:wingID:)` (`Queries/WingQueries.swift`) is the dangling-wing rule's one SQL home; `sameEffectiveWing` (`Operations/Operations+Tag.swift`) is its operations-side comparison. The Library's listing, its search (`SearchScope(wingID:)`, `SearchComposer`'s injected `wingScope`), `searchCatalog`, `catalogBooks` and `catalogNotesPage` each take ONE wing; `CatalogHit` and `TimelineItem` carry no wing id. `Queries.starred(db)` is store-wide in her star order and `starred(db, wingID:)` filters it; `StarsModel` observes the filtered form. The settings keys have no allow-list anywhere; `ThemeStore` observes only `themeSettings`' own fourteen keys. `SettingsPane` has eleven cases and `DiagnosticsPaneTests` pins the count. The colour popover is `TagColorDoor` (bound to a `Tag`) over the Tag-free brain `TagColorSelector`; colours resolve through `Shared/Theme/TagColorInk`. The Open list draws its own insertion line (`Features/Library/OpenListDrag.swift`); no shared drop-line helper exists. The palette's last row is `PaletteItem.Kind.allMatches`.

## 9. Batch briefs and records

### BATCH 1 — the four fixes (VX-1021 · VX-1133 · VX-1188 · VX-1222)

**For a fresh `opus-implementer`. Your record is `notes/plans/vx-1086/batch-1-record.md` — create it first, with its LIVE STATUS section, and keep it current from the first commit. Read before any code: CLAUDE.md and its loaded canon; this plan's §2, §3, §6, §7 and this brief; `notes/OperationContracts.md` in full; `notes/MCPSpec.md` in full (`tagAllMembers` and `applyAutoTag` are reached by the wire's adds and mints — nothing a client is answered may change); SurfaceContracts' The app (the Open list and Starred bullet) and the wing switcher's line; the four tickets' agent notes as quoted below. §6 binds.**

**The unit.** Four small defects of one family — a wing that is gone, renamed, or not asked about. Pin before fix, PER MEMBER: trace the mechanism yourself, write the pin, watch it fail on the pre-fix tree, fix, watch it pass; a pin green on both sides is recorded as hollow and not fixed. Core pins are verified by a headless behavioural revert; a hosted pin's revert is run by the orchestrator at its window from the one-line recipe you record.

**1. VX-1021 — a book whose wing was deleted shows on no Bookcase.** Her ruling: "It reads as Home's, everywhere". The lead: `Queries.bookcaseReadings` and the count statements beside it (`Sources/VariorumCore/Queries/ShelfQueries.swift` — the member, chapter and arrival counts, and the member-stamps statement the aggregates read) match the wing by literal equality where `Queries.wingScope` states the dangling rule. The pin: a book whose `wing_id` names no live wing lists on Home's Bookcase with its true counts and on no other wing's; a book of a live wing is unchanged; the store-wide arm (`wingID: nil`) is unchanged. The phone reads the same query (`Queries.bookshelf(db, wingID:)`), so the fix is phone-visible: say so in the record.

**2. VX-1133 — a dangling-wing book's bulk tagging refuses and its outflow skips.** The lead: in `Operations+Intake.swift`, `tagAllMembers` compares the tag's stored wing with the reading's and filters member notes by the stored `c.wing_id`, and `applyAutoTag` compares the note's stored wing with the tag's; `writeReadingOutflow` is the fixed precedent (`sameEffectiveWing`). One pin per door, each on a book whose wing dangles holding Home tags and member notes: `tagAllMembers` applies and returns the count; a mint-inside and a hand-add apply the outflow. Hold what must not move: a tag of ANOTHER live wing still refuses (`tagAllMembers`) and still skips (`applyAutoTag`); every application still goes through the one road, so living books hear it; a wire actor's would-be seat still bells (MCPSpec, A-809-11).

**3. The dangling-wing class sweep (the ruling's word is "everywhere").** Enumerate every place under `Sources/VariorumCore/Queries/` and `Operations/` that compares a READING's, a NOTE's or a SHELF's stored `wing_id` by literal equality where a dangling id would give a different answer than Home's, and verdict each in a table in your record — instance × the door or reader it serves × verdict: **FIXED** with its named pin (the same effective-wing swap, on a door she can reach, inside the fence) · **SAFE** with the mechanism stated (a deliberately raw comparison — the wing delete's emptiness guard, a move's source test — or a place a dangling id cannot arrive) · **OUT OF FENCE** (anything under `Sources/VariorumMCP/`, the `Operations+MCP*` files, `Queries/MCP*`, `Queries/TagQueries.swift`, a rule's or a lane's tag reads, `Sync/`) with what a dangling-wing book does there today — these become tickets, never edits. Do the two ticketed doors first and bring the table to a committed seam BEFORE fixing anything beyond them: the orchestrator adjudicates which further FIXED rows this batch takes. The existing suites are your map: `DanglingWingRuleTests`, `DanglingWingReadersTests`, `DanglingWingLaneTests`, `DanglingWingOutflowTests`.

**4. VX-1188 — the Timeline's Entry date, Last touched and Major revision views list notes from every wing.** The lead: `Queries.timelinePage` (`Sources/VariorumCore/Queries/Timeline.swift`) takes no wing, and `TimelineViewModel.loadMore` (`Features/Timeline/TimelineView.swift`) passes the wing only on its `.library` lens. First establish what the ticket could not: which running surface mounts this view model — if none does, record that as the finding's true reach and still fix the query and its caller. The fix: `timelinePage` gains the wing through `wingScope` (a parameter whose default keeps today's store-wide answer, so every existing pin compiles unmodified) and the caller passes the standing wing on all three lenses. Pins: core — pages scoped to a wing, the keyset seek intact across rows of other wings, a dangling-wing note reading as Home's; `PerfBenchmarkTests.timelinePageIsFlatOrUnderBudgetInCorpusSize` re-run and its numbers recorded (VX-942); the caller's pin is hosted (OWED). Batch 3 will pass a SET of wings through this same parameter — shape it so that is a widening, not a rewrite, and say in your record how.

**5. VX-1222 — after a wing is renamed, the sidebar's Open list keeps the old name.** The lead (unverified): `SidebarView` caches each cross-wing row's wing name from a one-shot database read keyed on a string that no rename changes; `WingsModel.rename` reloads its wings and bumps nothing that key reads. The fix must hold on EVERY rename road — her Rename Wing door, a rename arriving by sync, the wire's `rename_wing` (the sighting) — so prefer reading the name at draw from the observable `WingsModel` (which tracks the `wing` table) over adding the rename to a key. Check the neighbouring one-shot read of the note rows' wing ids for the same shape after a note's wing move, and pin or dismiss it. The pin is hosted (OWED): rename a wing while a cross-wing row shows → the row reads the new name.

**Close.** `swift build`; the touched core suites; then the core package whole under the width cap, its result line quoted in the record; `xcodebuild build-for-testing` for the Mac scheme compiling clean; the phone scheme building if a shared file changed. End your turn with: what you did NOT do as the record's first line; every member dispositioned (FIXED with its pin · DISMISSED AS HOLLOW · returned to the orchestrator); the sweep table; the OWED hosted list — `-only-testing` type names and each pin's one-line revert; every PROVISIONAL (`P-1086-B1-<k>`) with its alternatives; anything a later batch should know. Do not start batch 2's work.

*(Batch 1's record: `notes/plans/vx-1086/batch-1-record.md`. The orchestrator's adjudications and the hosted window's result are appended below this line.)*

#### THE ARCHITECT'S RULINGS AT THE SWEEP SEAM (2026-12-13; tip `6c53a3ceb`; the table is the record's §3)

Verified by spot-check before ruling: the four commits and their diff (eight files, the two `Operations+Intake.swift` hunks minimal as the tag fold asked through dec11), the record's sweep table read whole. VX-1021 and VX-1133 stand FIXED with their pins (`DanglingWingBookcaseTests`, `DanglingWingBulkTaggingTests`).

Her ruling's word is "everywhere", and every candidate below is the same one-comparison swap on a door she can reach, so this batch takes them — each a MINIMAL hunk (the comparison and its bound argument; no function restructured, no tag-id handling touched), each with its own red-on-old pin:

| Row | Ruling |
|---|---|
| C1 `writeReadingShelf` | **TAKE.** A book whose wing is gone goes onto a Home shelf. The wire's `set_book_shelf` then lands where it refused — the standing rule's own consequence (MCPSpec already reads a dangling wing as Home's); pin her door and the wire's operation path, its undo included. |
| C2 `shelfMates` | **TAKE.** "My order" is computed among Home's books; a drop before a Home book lands. |
| C3 `filterAssociation` | **TAKE.** |
| C4 `liveTagIDs(of:inWing:)` · C5 `copyLiveTags` | **TAKE**, the wing test only. A note stored in a gone wing keeps its Home tags through Duplicate with Tags, Promote, the forks and the copies; `duplicate_note`'s tag list follows. |
| C6 `starredGatheringRow` · C7 `tourLandmarks` | **TAKE.** Low reach, one line each. |
| C8 the gone wing's own shelves | **NOT BUILT — PROVISIONAL `P-1086-B1-1`:** a live shelf whose wing is gone shows on no strip and its books read as unshelved on Home's Bookcase (a wing's shelves go with the wing — `deleteWing`'s own design). The alternative, for her: such a shelf joins Home's strip. Owed here: ONE pin that a dangling-wing book sitting on such a shelf IS listed, unshelved, on Home's Bookcase — if that pin is red, stop and report. |
| C9 (new, from O5 and its app-side twin) the book name guard | **TAKE, in the guard's one home:** `requireBookNameFree(inWing:)` / `assertBookNameIsFree(_:inWing:)` read the wing they are handed as its EFFECTIVE wing, so every caller that hands a stored id (her Duplicate Book, the gathering row acts, the wire's `duplicate_book`) checks Home's names for a dangling book — the per-wing guard's own contract ("a dangling wing reads as Home's"). No edit under `Sources/VariorumMCP/`, `Operations+MCP*` or `Features/`. |
| The write-side stamps (a fresh row born with the source's dangling id) | **NOT TAKEN.** Each reads as Home's wherever the rule is composed; re-homing on write is a product choice — listed for her. |
| O1 `ruleMatchSQL` · O2 `livingBooks` | **TAKE — the tag fold said yes (through dec11), on its terms:** in `Queries.ruleMatchSQL` (`Queries/ReadingAssembly.swift`) the hunk is the wing predicate and its bound argument ONLY — how a tag term is compiled, the order of the other bound arguments and the function's shape stay as they are; if the signature must change (a parameter for the effective wing), STOP and send the new shape in one line to the orchestrator before committing it (dec11 passes it to the fold); it lands with its red-on-old pin. With it, the one line in `Operations+Intake.swift` (`livingBooks` by the note's EFFECTIVE wing), its own pin. The pins say it in her terms: a gathering whose wing is gone assembles Home's matching notes; a Home gathering and a Home living book collect a note stored in a gone wing; live wings unchanged. |
| O3 · O4 · O6 · O7 · O8 | As the record verdicts them: the fold's, or deliberately raw. O4 and the app-side `tagIsLive(…, wingID: stored)` callers become tickets at the closeout. |

Then, in order: VX-1188, VX-1222, the close as briefed.

#### AT THE QUIET SEAM (2026-12-13; tip `26522ff66`; dec11's QUIET for another effort's timing-sensitive legs — the implementer wrote code and pins only, and ended its turn with builds and tests queued in its record's LIVE STATUS)

What the implementer returned, ruled:

- **`Queries.resolvedShelf` changed with C1 — ACCEPTED as C1's read-back.** A book whose wing is gone, once put on a Home shelf, must read as on that shelf (the Bookcase, `list_books`, a take-off); the comparison is the same effective-wing swap. C8's own state is unchanged and its visibility pin stays the proof.
- **O1 as written satisfies the tag fold's terms:** `ruleMatchSQL`'s signature is unchanged and two lines moved — the first condition and its bound arguments (three leading copies of the wing id where there was one, every later argument in its old order). The shape was sent to dec11 for the fold.
- **VX-1188's reach is the Library's Timeline mode, live in every build**, and the same view's load was keyed on nothing, so a wing switched in place left every lens on the old wing — fixed with it and pinned (hosted, owed). The wing is a residual filter on the keyset walk (no schema change is in this run), the standing shape of the Library's own listing.
- **Tickets owed at the closeout (not built here):** (1) the Open list reads each open note's wing once, so a move made outside this window's model — the wire's `move_note_to_wing`, a sync apply, another window — leaves a row's cross-wing mark stale; (2) the wire's `set_book_shelf` redo goes quiet for a book whose wing is gone (its replay probes the shelf against the stored wing; the undo works) — an MCP-door file; (3) the dangling-wing readers that are the tag fold's or a book face's: a legacy draft rule's path resolution (O4) and the app-side calls that hand a stored wing id to `tagIsLive` — for after the fold merges.
- **For her, in the QUESTIONS bundle:** the fresh rows born with a gone wing's id (they read as Home's; re-homing on write is a product choice), and P-1086-B1-1.

The implementer is at about 520k tokens with only mechanical verification left; it is resumed at QUIET OFF to finish (the resiliency protocol's near-the-end clause), and a narrow closer briefed from its record takes over if it falters.

#### BATCH 1's HOSTED WINDOW (2026-12-13 04:59:15–05:02:17, claim `vx-1086`, dec11's GO; `test-without-building` only, from the pinned checkout `~/dev/variorum-vx-1086-pin`, each product prebuilt headless in its own fresh DerivedData; machine load about 150–160 from four efforts' builds)

- **Leg 1, the tip (`6661a4434`; code tip `c3bc4801f`):** "✔ Test run with 33 tests in 8 suites passed after 9.550 seconds." — `TimelineWingScopeHostedTests`, `OpenListWingRenameTests`, `SidebarNoteRowMenuTests`, `WingPaletteDoorsTests`, `TimelineAndReadingsTests`, `TimelineReachWindowTests`, `VM56MacWingScopePinTests`, `WingDestinationsDeadWingTests`; 33 / 8 executed of 33 / 8 expected.
- **Leg 2, red-on-old (a local-only throwaway commit `f39c79c16` holding the three one-line reverts together; never pushed, no ref):** "✘ Test run with 3 tests in 2 suites failed after 13.566 seconds with 9 issues." — every failure an assertion, none a timeout: `aRenameFromAnyRoadRedrawsTheRowsWingName` at `OpenListWingRenameTests.swift:111` (the row never drew the new name); `everyStampLensListsTheStandingWing` at `TimelineWingScopeHostedTests.swift:81` and `:86`, once per stamp lens (the lenses listed both wings); `aSwitchInPlaceReloadsTheMountedTimeline` at `:130` and `:134`.
- **The gap this left, and its leg:** the third pin's `:130` failure is the wing-argument revert's doing, so the combined product does not show it red for ITS OWN revert (the load task keyed on nothing). A third product with that single revert alone is built for one more two-minute leg — its result is appended here.
- **The single-revert leg (05:16:15–05:17:09, the same claim; a local-only throwaway `68775e46f` holding ONLY the load task keyed on nothing):** "✔ Test run with 2 tests in 1 suite passed after 0.334 seconds." — `aSwitchInPlaceReloadsTheMountedTimeline` PASSES with its own revert in place. **The pin is green on both sides: the finding is HOLLOW as pinned** (H-1). The mounted Timeline already re-lists after a wing switched in place by some other road, or the pin does not reach the stale one. Disposition (the hallucination guard): nothing more is fixed on it; the `.task(id: session.wing.currentID)` hunk in `Features/Timeline/TimelineView.swift` is UNPROVEN and goes to batch 3's implementer, who works in that view anyway — trace whether any real road leaves the mounted Timeline on the old wing after an in-place switch; if one does, pin it red under the single revert; if none does, restore the line and record the finding hollow. VX-1188's own fix (the wing argument on the three stamp lenses) stands proven by `everyStampLensListsTheStandingWing`, red at `:81` / `:86` in leg 2.
- Zero Variorum instances, zero new crash reports, the pin checkout clean after each product.

### BATCH 2 — Settings ▸ Wings (VX-1088)

**For a fresh `opus-implementer`. Your record is `notes/plans/vx-1086/batch-2-record.md` — create it first, with its LIVE STATUS section. Read before any code: CLAUDE.md and its loaded canon; this plan's §2, §3 (every P-1086-A line — they are your design), §6, §7, batch 1's record (`notes/plans/vx-1086/batch-1-record.md`, its first section and anything it left for a later batch) and this brief; `notes/OperationContracts.md` in full; in `notes/SurfaceContracts.md` The app (the sidebar bullet, "A tag's colour", the keyboard family) and the wing switcher's line of The Bookcase and books; the design record `notes/plans/vx-1036-organizing-inside-a-book.md` §4f's wings bullet, §4d's "Wings, as she amended them" and §4b's W-1…W-9; mockup frame 7 (`notes/plans/vx-1036/mockup-3-round-2.html?only=f7` — read the frame's HTML; render it off-screen with a headless browser if you want the look, never in a window on her screen); `notes/plans/vx-1151-execution-plan.md`'s FOR A LATER READER (the colour popover's mechanisms — ⎋ in a popover, the Colors panel) and its batch 3 record. §6 binds.**

**The unit.** One pane and the choices under it: after this batch she can open Settings ▸ Wings, drag her wings into an order that the switcher, ⌘L, ⌘1–⌘9 and both cycles follow, give each wing (Home included) a colour, flip each wing's two switches and the Starred choice, and reach rename · Move Everything… · Delete… · New Wing… from the pane. The two switches and the Starred choice are STORED and SHOWN here; what they do to the Library and to Starred is batches 3 and 4 — build nothing of those.

**1. The store's side (core package; state-transition tests; headless).**
- **The pure rules** (`Sources/VariorumCore/Domain/`, one file per concern, Swift Testing): the five keys' values as §3's table states them — parse tolerant (absent, malformed, an unknown word, an id naming no live wing all read as the default, and reading never rewrites), serialize canonical (the id arrays sorted and deduped, the colour object's keys sorted, a colour exactly as `TagColorChoice.stored` writes it); the order rule (P-1086-A-2 — Home and the additional wings by `(position, id)`, Home's position the setting, absent ⇒ Home first); the default colour by rank (P-1086-A-3) and the one resolution "a wing's colour" every face calls.
- **The read:** one query answering the choices whole (the five keys in one statement, the `themeSettings` shape) — NOT added to `ThemeSettings`; that is the look, and the phone reads it.
- **The operations** (a new `Operations+WingChoices.swift`; every write through `upsertSetting`; each one transaction; no-op guarded on the canonical string so an unchanged value writes nothing and queues nothing; no undo entry; no touch, no churn): set the Starred choice · set one wing's all-wings switch · set one wing's all-wings-Starred switch · set one wing's colour (a `TagColorChoice?`, nil clearing; a custom value past 24 bits refuses `invalidTint` before the transaction, `setTagColor`'s rule) · place a wing before or after another (an additional wing writes its `wing.position` with `FractionalIndex.between` and stamps `updated_at`; Home writes `wing_home_position`; when a move needs Home's place and none is stored, the same transaction writes it). Each refuses an id that names no live wing (`""` is Home and always live) with the wing family's existing refusal. `deleteWing` drops the dead wing's id from the three id-holding keys in its own transaction. Names are yours; one verb per act.
- **Pins:** exact rows per operation — the one `setting` row (or the one `wing` row) changes and nothing else; the outbox holds exactly that row (the synced machinery is honoured, never touched); the no-op writes nothing; a dead id refuses; a stale id in a stored value reads as absent and leaves at the next write; `deleteWing` prunes; two wings swapped round-trip; Home moved to the middle and the end; the order rule under equal positions; the default colours distinct for the first eleven additional wings.

**2. The shared model.** `App/Variorum/Shared/WingsModel.swift` reads the choices beside the wings in its ONE tracked read (so a change arriving by sync redraws every face) and its `rows` follow the order rule — which moves the switcher's list, ⌘L's sheet, ⌘1–⌘9, both cycles and the phone's wing list at once (P-1086-A-2: the phone's list following her order is intended; pin it in the shared brain's tests). If the model grows past one concern, split the choices into a sibling the root composition owns (P-9). Its acts that today speak of "the current wing" — rename, the delete ask, the contents-move ask — take the wing they act on, the current wing staying the masthead menu's argument; no second copy of an act or an alert.

**3. The pane** (`Features/Settings/`; frame 7 is the drawing).
- `SettingsPane` gains `wings` AFTER `tags`: its title, blurb and symbol; its searchable rows in `SettingsCatalog` (the Starred choice, the two switches, the colour, the order, each door); `rowIDsRendered`; the `paneBody` arm. The pins that count or order the panes change with the contract (eleven → twelve; MCP now follows Wings) — name each changed pin in your record beside R-1036-24.
- The body, top to bottom: the Starred choice ("Starred in the sidebar shows" — This wing · All wings — and the one line under it); one card per wing in her order — the grip, the ⌘-number its place gives it (places 1–9 only), the colour swatch, the name, what it holds (the delete ask's own contents read, worded as the frame words it), the two switches, and on every wing but Home Rename… · Move Everything… · Delete…; New Wing… below. Every door is the switcher's existing act with its existing alert and confirm — declared once in the capability registry, the pane joining as a `.surface` door; each NEW act (set a wing's colour, each switch, the Starred choice, reorder) is declared once with its verb and its refusal copy, and the registry walk stays whole.
- **The colour.** Extract the popover from `TagColorDoor.swift` into one Tag-free door — a title, the stored choice, the face its swatch wears with none chosen, the write — over the UNCHANGED brain `TagColorSelector` (do not edit `TagColorSelector.swift`; dec11 and VX-1232 are told and neither edits these two files). `TagColorDoor` keeps its name, its init and its behaviour as a thin wrapper; every existing tag-colour pin compiles and passes UNMODIFIED — zero test edits is the parity proof. A wing's swatch with none chosen shows its default colour inside the dashed ring; the popover's "none" returns to it. Every colour through `TagColorInk`; no literal colour outside the token layer (`NoLiteralColourTests`).
- **The reorder is a drag with a line where the card will land** (her rule of 2026-12-05: every drag shows a line where it will drop). The Open list's idiom is the precedent to copy in behaviour, not to edit (`Features/Library/OpenListDrag.swift`): two half-row drops per card split at its midline, the two halves of one boundary resolving to ONE gap so the 2-pt ring line never flickers, an end zone under the last card, the dragged card's own slot offering nothing, the line drawn only while this pane's own drag is in flight. Move Up and Move Down on each card (its context menu and VoiceOver actions) are the keyboard road to the same operation. The drop writes through the one place operation; the cards redraw from the store.
- **The legend.** A dot in each wing's colour leads its row in the masthead ▾ list (both hosts) and in ⌘L's sheet (P-1086-A-4); its hover and VoiceOver label name nothing new (the row already names the wing). A menu draws a template image in one ink unless told otherwise — verify the dot is coloured in the real menu at the orchestrator's walk; say in your record how you made it so.
- **The words** are PROVISIONAL as a set (`P-1086-B2-…`, each with its place): the frame's own sentences where it has them — "Each wing is a separate library. Drag to set their order — the switcher's, ⌘1–⌘9's and the cycling's — give each a colour, and choose which take part in all wings and in Starred." · "Starred in the sidebar shows" · "This wing" · "All wings" · "A star from another wing wears its wing's colour. These choices are the library's, on every device." · "Take part in all-wings search" · "Show in all-wings Starred" — with one explainer line behind an (i) on the first switch saying it also decides the All Wings Library (R-1036-36). Sentence case; no capitals for emphasis; the wording sweeps join your OWED list.

**4. What must not move.** The MCP door: `list_wings` and every wire answer byte-unchanged (its Home-first read is its own; leave it). The masthead menu's doors and their words. The wing follow, "Now in …", the toolbar label. A store with no choices stored reads exactly as today — Home first, every wing taking part, Starred this wing's — pin that as the batch's parity cell.

**Close.** Core: the touched suites, then the package whole under the width cap, the result line quoted. `xcodebuild build-for-testing` for the Mac scheme and a phone-scheme build compiling clean. End your turn with: what you did NOT do first; the OWED hosted list (type names; one-line reverts for the bug-class pins; the pane's geometry and drag pins named); the walk rows you want the orchestrator's hands on (the pane in both voices, light and dark; a drag with its line captured mid-flight; the colour popover on Home and on an additional wing; the menu's dots; ⌘1–⌘9 after a reorder); every PROVISIONAL with its alternatives; the tip SHA.

*(Batch 2's record: `notes/plans/vx-1086/batch-2-record.md`. The orchestrator's adjudications and the hosted window's result are appended below this line.)*

#### THE ARCHITECT'S READ AT BATCH 2's CLOSE (2026-12-13; tip `46362143a`)

Verified by spot-check: the commits and the diff's file list (33 files; nothing under `Sync/`, `Sources/VariorumMCP/`, `Domain/RuleGrammar*`, `Queries/TagQueries.swift`, `Features/BookView/`, no migration, `TagColorSelector.swift` untouched), the record's design-as-built and its eleven PROVISIONALs.

- **P-1086-B2-1 … -11 stand as PROVISIONAL**, each with its alternatives in the record's §5, and go to her in the QUESTIONS bundle — the words as a set lead (the frame's sentences where it has them; the pane's line split so the header keeps its two lines in Terminal).
- **Five existing pins changed with the contract** (each annotated in place): `DiagnosticsPaneTests` (eleven panes → twelve), `MCPPaneTests` (MCP now follows Wings), `CapabilityRegistryTests` (the pane's surface and context doors), `DragTypeDeclarationTests` (the wing card's drag type), `WingNumberKeysTests` (the refusal no longer says "Home first" — R-1036-24).
- **For the walk, beyond the record's seven rows:** the Settings window holds its own wings model (P-1086-B2-11), so an act taken on a card — a rename, Move Everything…, a delete, a new wing, a reorder — must be seen landing in the MAIN window (its masthead, switcher, Bookcase and Open list) without a relaunch.
- **A rider for batch 4:** `Queries.versionPeerSplit` still lists the other wings in row order, not hers.
- **Hosted:** the Mac list is the record's §7 (two new suites, five changed, the colour door's eight unmodified parity suites, the neighbours and sweeps); the three phone suites ride the gate's phone leg. No bug-class pin, so no revert leg.

#### BATCH 2's HOSTED WINDOW (2026-12-13 05:44:42–05:47:14, claim `vx-1086`, dec11's GO; `test-without-building` from the pinned checkout's product `pin-b2`, built at `1e8032413`; the gate convention — a fresh result bundle, the log, `Tools/assert-tests-ran`)

- **The run's own line:** "✘ Test run with 391 tests in 54 suites failed after 84.449 seconds with 3 issues." — 54 suites of 54 named, 391 tests of 391 counted; the bundle: executed 388 (387 passed, 1 failed), 3 skipped (the opt-in capture harness's own three). 53 suites passed — the colour door's eight UNMODIFIED parity suites, the five pins changed with the contract, the registry walk, the wording sweeps and the no-literal-colour pin among them.
- **H-2 — the one red, this batch's own:** `WingsPaneTests.theMenuDotKeepsTheWingsColourInBothAppearances`, three issues at `WingsPaneTests.swift:208`, `:209`, `:211`: the menu image's dot read #86608F where plum's light ink is #724B7C, and #C6A6CF where its dark ink is #B993C4. Re-run ALONE in the same window: "✘ Test run with 11 tests in 1 suite failed after 0.014 seconds with 3 issues." — the same three lines, so not load and not a flake: a new pin, red every time, never run hosted before. The dot IS coloured and follows the appearance; it reads lighter than the ink by about twenty a channel. Which side is wrong — the pin's bitmap read, or `WingDot.menuImage`'s ink as a menu draws it — is settled by sampling the real menu's dot against the pane's swatch at the walk; the fix is an implementer's.
- Load 25 falling to 8. Zero instances, zero new crash reports, the pin checkout clean.

#### BATCH 2's WALK (2026-12-13 06:15:30–06:25:54, claim `vx-1086`, dec11's GO, a seam taken at 06:21; the orchestrator's hands on the dev-store Debug app from `pin-b2` at `1e8032413`; captures in the ignored `notes/plans/vx-1086-screens/`, `w01`…`w12`; Study and dark before and after)

**Walked and working.** The pane as frame 7 draws it — the Starred choice, one card per wing with its grip, ⌘-number, swatch, name, contents and two switches, the doors on every wing but Home, New Wing… at the foot, the whole scrolling. **The reorder drag:** mid-flight a 2-pt line stands in the gap the card will land in (`w03-drag-midflight-gap`), and the drop lands — the third wing became ⌘2 and the numbers followed (`w03-drag-second-try`); the colours stayed with their wings. **The colour popover** on Home: the twelve defaults, none wearing the default inside its dashed ring, custom, the hex field, the well; a swatch press settles and closes, and the card's swatch turns solid. **The legend:** the ▾ list and ⌘L's sheet list the wings in her new order, each with a coloured dot (`w06`, `w07`). **⌘3** lands on the third wing's Bookcase with "Now in …". **A card's Rename…** asks with the wing's own name and lands at once in the MAIN window's Open list (the cross-wing rows read the new name — VX-1222's fix live, across windows; `w09-renamed`). **Delete…** on a non-empty wing refuses in words. The two switches and the Starred choice write and read back. Terminal and light render (`w12`).

**Findings, each for an implementer (batch 4 carries them):**
- **WK-1 — a card's Rename… and Delete… collapse.** Whenever the wing's name is longer than about nine characters ("Orchard Wing", "the long-winded third wing of walking") the two buttons shrink to slivers — "F" and "[" in Study, empty boxes or "Renam…" in Terminal — while Move Everything… keeps its width; they still press, and cannot be read (`w01`, `w09-renamed`, `w12`). The name must be what yields; the doors keep their words.
- **WK-2 — a card's refusal speaks twice:** on the pane's foot line and as a toast in the main window (`w10`). One home: the pane's line (P-1086-B2-4's own reading).
- **H-2 settled:** the real menu's dot for Home (plum, dark) samples #B395C1 and the pane's own swatch #B394C1 on the same screen — they match, so `WingDot.menuImage` is right and the PIN's bitmap read is the side to fix.
- **The drop under synthetic input:** a first, quick synthetic drop did not land and its line stayed until the next pointer event; a slower one landed. Read as synthetic input, not the pane — and put on her hands-on list (VX-1286) rather than assumed.

**Not this run's, for a ticket:** `Tools/WalkKit/words-guard` withholds whenever the Bookcase's quick-entry box is on screen (its text area answers AXError -25200 for its description), so every Settings capture here was taken with the main window parked on Archived and the guard answering ok.

**Not walked:** Move Up / Move Down, Move Everything…, New Wing… from the pane, Delete… on an empty wing (its confirm is walked with VX-1331's sentence in batch 4), the (i) explainer.

**The dev store as left** (content only): Home (plum chosen), "the long-winded third wing of walking" (empty), "Walk Wing" — in that order; every switch on; Starred shows this wing. The Debug preferences: no key added or removed.

### BATCH 3 — the All Wings Library (VX-1041)

**For a fresh `opus-implementer`. Your record is `notes/plans/vx-1086/batch-3-record.md` — create it first, with its LIVE STATUS section. Read before any code: CLAUDE.md and its loaded canon; this plan's §2, §3 (P-1086-A-4 … A-8 are your design), §6, §7, this brief, and §9's "BATCH 1's HOSTED WINDOW" (H-1 is yours); the records of batches 1 and 2 (`notes/plans/vx-1086/batch-1-record.md` — the dangling-wing rule's homes and `timelinePage`'s wing point; `batch-2-record.md` — the choices' read and the shared model you consume); in `notes/SurfaceContracts.md` The Library (all of it), The app (the sidebar bullet with its search field, the keyboard family) and the wing switcher's line of The Bookcase and books; the design record `notes/plans/vx-1036-organizing-inside-a-book.md` §4f's wings bullet, §4d's W-2′ · W-3′ · W-8 · W-10 and §4b's W-1, W-6, W-7; mockup frame 5 (`notes/plans/vx-1036/mockup-3-round-2.html?only=f5` — 5a the dropdown, 5b the library, 5c a search there); `notes/plans/fixes/vx-819-search.md`'s FOR A LATER READER. §6 binds.**

**The unit.** One more scope of the Library's own surface: picked from the wing dropdown's last entry, the Library lists, sorts, filters and searches the notes and books of every wing taking part, each row wearing its wing's colour, while the app goes on standing in her wing. Nothing else in the app changes scope.

**1. The reads, over a SET of wings (core; query tests; headless).**
- **One SQL home.** `Queries.wingScope` (and its bound-parameter twin from batch 1) widen from one wing to a set; a set holding Home carries the dangling rule (a gone wing's rows are Home's — in the set exactly when Home is). The set of wings TAKING PART is her ordered wings minus `wings_out_of_all` (batch 2's read).
- **Every Library read takes the set:** the listing and its pages (`Queries.library`, `catalogNotesPage`, `searchCatalog`, `catalogBooks`, `catalogTaggedBlocks`), the search family through `SearchScope` (`searchPassages`, `searchGroups`, `searchCounts`, the tag offers and associations), and `timelinePage` (batch 1 left one widening point). Each existing ONE-wing call compiles and answers UNMODIFIED — keep the old names as forwards; zero edits to existing tests is the parity proof.
- **Each row carries its EFFECTIVE wing id** (`CatalogHit`, `TimelineItem`, a search group's note or book): what the dot is drawn from. One read per page, never one per row.
- **`#tag` (R-1036-13)** matches that path in every wing taking part: only the ARGUMENT of the composer's existing wing predicate widens (the lookup `root.path = ? AND <the wing predicate on root.wing_id>`; `applied.wing_id = root.wing_id` already keeps each wing's subtree its own). **The tag fold's border, agreed through dec11:** in `Domain/SearchComposer.swift` you touch the injected wing predicate and what feeds it, in minimal hunks; you do NOT touch how a stored tag id is looked up or bound (the lookups near the composer's rule-tag reads and its `FROM tag root` subtree walk are VX-1186's, which will add a "resolve to the survivor" step beside them). No new tag-reading SQL anywhere; nothing in `Domain/RuleGrammar*`, `Queries/TagQueries.swift` or `Sync/`. A tag OFFERED as a chip is offered once per path, not once per wing.
- **P1 pins:** an all-wings listing page stays flat in corpus size by the standing benchmark's shape, and an all-wings search scales with matches; quote the numbers.

**2. The scope's state (P-1086-A-6).** Per window, in memory, owned where the Library's model is composed (never `WingState`, which the phone shares, and never the store). It ends on any deliberate wing switch (the ▾ list, ⌘L, ⌘1–⌘9, either cycle); a press on the Library masthead's word while it reads "all wings" returns to the Library of the wing she stands in; the cross-wing follow after opening a row never ends it; a launch opens in her wing. "The Library remembers where you were" keys All wings as its own place. With one wing in the store, or once the last other wing is gone, the scope falls back to her wing.

**3. The faces (frame 5 is the drawing).**
- **The dropdown:** "All wings" as the ▾ list's LAST entry on both hosts, only while a second wing exists (P-1086-A-5) — on the Library it switches in place, on the Bookcase it opens the Library in All wings; never in ⌘L's sheet, ⌘1–⌘9 or a cycle. One declared act in the capability registry.
- **The masthead** reads "all wings ▾" in the wing word's place; the line "everything — sortable, searchable" is REMOVED from the Library's masthead in every scope (R-1036-23).
- **The rows:** a dot in the row's wing's colour leads every row in All wings — List rows, Cards, Timeline rows, the Books section, a search's note and book groups — its hover and VoiceOver label "in ‹wing›", no wing name on the row. In a ONE-wing Library there is no dot and every existing geometry pin holds unmodified (the row alignment and controls-row pins are your parity proof).
- **The search band's chip** reads "in: all wings" (R-1036-41). No scope word in the field; no line about a wing switched out, anywhere (R-1036-26).
- **The sidebar's search field** asks the Library's own scope: with the Library in All wings its answer is all wings'.

**4. A row's acts run in the ROW's wing (P-1086-A-7) — INVENTORY FIRST.** Before building this half, list every act a Library row or a Library selection offers (the tag "+" and its suggestions and mints, add to book and its picker, Move and Copy to Wing and their destinations, share with AI, star, rename, delete, export, the info panel's doors, each bulk bar's act) with the wing each reads TODAY and what that does to a row of another wing. Bring the table to a committed, pushed seam and END YOUR TURN with it: the architect rules the mixed-wing bulk acts. Single-row acts need no ruling — each reads the note's own wing, pinned.

**5. ⌘K (P-1086-A-8; R-1036-27).** While more than one wing takes part, the palette's results end with "Search all wings for “‹words›” ›" after "All matches in the Library ›": a new item kind, declared once; pressed, it re-asks the same words across the wings taking part IN PLACE (titles, passages), the wider scope lasting until the palette closes and never remembered; "All matches in the Library ›" pressed after widening opens the Library in All wings carrying the words. The palette's commands and its wing-move doors are untouched.

**6. H-1, from batch 1's window.** `aSwitchInPlaceReloadsTheMountedTimeline` passes with the Timeline's load task keyed on nothing, so the `.task(id: session.wing.currentID)` hunk in `Features/Timeline/TimelineView.swift` is unproven. Trace whether any real road leaves the mounted Timeline listing the old wing after a wing switched in place (the Library masthead's cycling word is the in-place switch): if one does, write the pin that is RED under that single revert; if none does, restore the line and record the finding hollow in your record. Then make the Timeline's lenses pass the SET in All wings.

**7. What must not move.** The standing wing, the sidebar's "in ‹wing›", the quick entry's landing wing, the Trash door, the Pool, Archived, the Bookcase, tags' vocabularies, gatherings (they assemble within their wing), the Library's hide-owned exemption; the MCP door and every wire answer; the phone (its Library stays one wing — shared queries keep their one-wing defaults). `LibraryInfoPanel+Library.swift`'s `outline(rows:)` switch is VX-1232's to touch this wave — stay out of it, and tell the orchestrator before editing that file at all.

**Close.** Core: the touched suites, then the package whole under the width cap, the result line quoted. `xcodebuild build-for-testing` for the Mac scheme and a phone-scheme build compiling clean. End with: what you did NOT do first; the OWED hosted list (type names; ONE revert per bug-class pin — never combined); the walk rows for the orchestrator's hands (the dropdown open on both hosts; All wings in List, Cards and Timeline, both voices, light and dark; a search with its chip; `#tag` across two wings; a wing switched out and absent; ⌘K's row and the widening; opening another wing's row — "Now in …" — and coming back to a Library still in All wings; the tag "+" on another wing's row suggesting that wing's tags); every PROVISIONAL with its alternatives; the tip SHA.

*(Batch 3's record: `notes/plans/vx-1086/batch-3-record.md`. The orchestrator's adjudications and the hosted window's result are appended below this line.)*

#### THE ARCHITECT'S RULINGS AT THE INVENTORY SEAM (2026-12-13; tip `fa095fedd`; the inventory is the record's §2)

Verified by spot-check: the three commits; the record's §1 (the reads over a span of wings — `WingSpan`, `Queries.wingScope(column:span:)`, every Library read's `wings:` form with its one-wing forward, each row's wing id filled in the same statement on the All Wings span only, the composer's injected predicate alone changed) and §2 (22 single-row acts, four bulk acts). Its own lines: the new pins "Test run with 10 tests in 2 suites passed after 2.521 seconds."; the neighbours "Test run with 309 tests in 72 suites passed after 12.111 seconds."; the P1 listing page 6,589 steps at 300 notes against 6,573 at 1,200.

- **Batch 3 is CUT IN TWO at this seam.** The first session built the reads (the operations/domain half) and stands at about 450k tokens with the whole surface still to build, so it is not resumed: **batch 3b — the All Wings Library's faces — goes to a fresh implementer**, briefed by this plan's BATCH 3 brief §2–§7 (§1 is built), the record's §1–§2, and the rulings here. The whole-package run and the builds are 3b's close.
- **R7 (the row's tag "+" suggestions read the standing wing) and R12 (Move / Copy to Wing offers destinations from the standing wing): FIX both in 3b**, each a one-line swap to the row's own wing with its hosted pin and its own one-line revert — P-1086-A-7 as written; no ruling needed.
- **The bulk acts over a pick that spans wings — PROVISIONAL `P-1086-A-12`, the inventory's reading (a): BY PATH, each note in its own wing.** Tag N notes ▸ lists each PATH once (the union of the picked notes' wings' vocabularies) and gives each note ITS OWN wing's tag of that path through the one application road; a note whose wing has no tag of that path is left as it is and said in the act's ONE line (how many were tagged of how many, and which wing has no such tag); nothing is minted by a bulk act. Untag N notes ▸ lists each worn PATH once and takes off each note's own tag of that path. Every note gets its turn in a stated order — one note's refusal never stops the rest (which also ends today's iteration-order partiality). Share and Delete are right as they are. A pick from ONE wing behaves exactly as today, in that wing's vocabulary. The alternatives for her: (b) mint the path in a wing that lacks it; (c) draw Tag and Untag only while every picked note is one wing's.
- **Not built, noted:** the bound-parameter twin of the scope over a span (no Library read uses it).

#### BATCH 3b AT ITS HEADLESS SEAM (2026-12-13; tip `c6590ce72`; the record's "BATCH 3b" section, §3b.1–§3b.12)

A fresh implementer wrote the whole surface under two QUIET windows and compiled it between them. Verified by spot-check: the commits and the record. Its own lines: `swift build --build-tests` "Build complete! (42.32 sec)"; the new core suites "✔ Test run with 11 tests in 2 suites passed after 6.536 seconds."; the core neighbours "✔ Test run with 337 tests in 74 suites passed after 19.221 seconds."; Mac `build-for-testing` "** TEST BUILD SUCCEEDED **" on its second pass (one inference fix in the palette's read). **Two runs were still queued when the second QUIET fell — the core package whole and the phone build — and the orchestrator runs both itself at the lift, from the pinned checkout at this tip, so batch 4 can start.**

- **Built:** the store's span (`Queries.allWingsSpan`); the scope on `LibraryCatalogModel` (per window, in memory, keyed into the re-ask and the remembered place), ended by any deliberate switch through two hooks the root composition wires, never by the follow; the ▾ list's "All wings" entry on both hosts as ONE declared act (`.showAllWings`); the masthead word and the removed line; the rows' dots (hung in the row's leading inset so no geometry moves; inline in the Timeline); the chip "in: all wings"; the sidebar field following the scope; R7 and R12; the Timeline's lenses passing the span; ⌘K's row (`PaletteItem.Kind.searchAllWings`) and the bulk acts by path (P-1086-A-12).
- **H-1 was REAL and its first pin was the hollow part.** The Library keeps the mounted Timeline and its model across a wing switched in place, so without the keyed load the lenses keep the old wing's rows; the first pin loaded the model before mounting, so its premise was already true and the mounted view's first load read the new wing either way. The pin now hands the model over unread and waits for the mounted view's own load before switching. Its own single revert is owed at the hosted window.
- **P-1086-B3-1 … -6 stand as PROVISIONAL** (the record's §3b.10): the words as a set; "All matches in the Library ›" before widening keeps the Library's own scope; the bulk Tag line ("Tagged 2 of 3 notes. Attic has no tag “essays”."); the dot hung in the inset; the widening row leaving once pressed and palette rows wearing no dot; a wing picked from the ▾ list while in All wings landing on that wing's Bookcase as every deliberate switch does.
- **One more ticket owed at the closeout:** in All wings the listing follows only the standing wing's moves — a note made or moved in another wing by the wire, a sync apply or another window shows at her next question or act.
- **Hosted, owed:** the record's final list (three new suite types, one changed with the contract, the neighbours, lints and sweeps) and THREE bug-class pins, each with its own single revert and its own product: R7, R12 (its red is a source-text check at the call site — a context menu cannot be read from a hosted test), H-1.

#### BATCH 3's HOSTED WINDOW (2026-12-13 07:33:30–07:41:10, claim `vx-1086`, dec11's GO; `test-without-building` from the pinned checkout at `71fc7e7d8`, four products each prebuilt in its own fresh DerivedData, ONE revert per red-on-old product; the gate convention)

- **Leg 1, the tip:** "✘ Test run with 367 tests in 51 suites failed after 240.333 seconds with 1 issue." — 367 tests in 51 suites executed of 367 / 51 expected; 50 suites passed. **H-3 — the one red, this batch's own:** `AllWingsLibraryTests.untagByPathTakesEachNotesOwnTagOff` at `AllWingsLibraryTests.swift:262` — for a pick of one Home note and one other-wing note in All wings, the bulk Untag's offers hold no row for the path both wear. Red the same way in legs 2 and 3 (the same suite alone), 0.06 s: not load, not a flake, a new pin never run hosted before. Whether the other wing's rows never get their worn tags loaded (a defect she would see as missing pills) or the pin reads before they land is the fix session's to trace; it joins the round-1 fixes.
- **Leg 2, R7's own revert (`73a291ce0`, local only):** "✘ Test run with 12 tests in 1 suite failed after 5.615 seconds with 2 issues." — `aRowsTagSuggestionsAreItsOwnWings` red at `:195` for its own reason (the suggestions were the standing wing's), beside H-3.
- **Leg 3, R12's own revert (`e3cc0dfc4`; the pin checkout stood at that commit for the leg, its pin reading the call site's source, and returned to the tip clean):** "✘ Test run with 12 tests in 1 suite failed after 5.524 seconds with 2 issues." — `aRowsWingDoorsStartFromItsOwnWing` red at `:216` for its own reason, beside H-3.
- **Leg 4, H-1's own revert (`6a915a31f`):** "✘ Test run with 2 tests in 1 suite failed after 3.215 seconds with 1 issue." — `aSwitchInPlaceReloadsTheMountedTimeline` red at `:142` (after the in-place switch the list was not the new wing's), the other test passing. **H-1 is closed: red under its own revert, green at the tip.**
- Zero instances, zero new crash reports, the pin checkout clean at the tip.

### BATCH 4 — Starred across wings (VX-1087), with the riders VX-1331, the pane's walk findings WK-1 · WK-2, H-2 and one order line

**For a fresh `opus-implementer`. Your record is `notes/plans/vx-1086/batch-4-record.md` — create it first, with its LIVE STATUS section. Read before any code: CLAUDE.md and its loaded canon; this plan's §2 (the VX-1331 rider's paragraph included), §3 (P-1086-A-4, A-9 and A-11 are your design), §6, §7, this brief, and §9's "BATCH 2's HOSTED WINDOW" (H-2 is yours) with whatever the walk recorded under it; the records of batches 2 and 3 (the choices' read, the shared model's colour lookup, the dot, the reads over a set of wings); in `notes/SurfaceContracts.md` The app — "The Open list and Starred" and the confirmation-consistency principle — and the wing switcher's line; the design record §4d's W-4′ and §4b's W-4; mockup frame 6 (`notes/plans/vx-1036/mockup-3-round-2.html?only=f6`). §6 binds.**

**The unit.** The sidebar's Starred list, across wings: with her Starred choice on "All wings" (batch 2 stores and shows it), the list shows every star in her one star order, the standing wing's with the normal ★ and another wing's in that wing's colour, no wing named on a row.

**1. The read.** One read answers the stars across wings, each item with its EFFECTIVE wing id (a gone wing's star is Home's): scope `all` lists the items of the standing wing plus those of every wing NOT in `wings_out_of_starred` — a wing switched out is absent from other wings' lists and still shows its own stars while she stands in it; scope `wing` is today's list, byte for byte. Her one star order is the store-wide list's own (the stored order, then the column-only starred books' tail as today) — never regrouped by wing (R-1036-41). `Queries.starred(db, wingID:)`, which the phone reads, is NOT changed: the phone's Starred stays this wing's (P-1086-A-9). ∝ the stars, one statement per kind, never one read per row.

**2. The model and the face.** `StarsModel` observes the choices and the standing wing together, so a flipped choice, a switch, a recoloured or renamed wing, or a star arriving by sync redraws the list. The row's ★ wears `tokens.star` for the standing wing and the wing's colour (the shared model's one lookup, through `TagColorInk`) for another wing; its hover and VoiceOver label add "in ‹wing›" for another wing's row; nothing else on the row changes — no wing name, no dot (R-1036-25). Frame 6 is the drawing: the same list standing in Home and standing in Fieldwork.

**3. A row's acts.** Opening another wing's star is an ordinary open and the app's wing follows it with "Now in …" — check that the follow covers a starred BOOK as it covers a note; if it does not, bring the gap to the orchestrator before building a new road. Unstar, the row's context menu and its other doors act on the item in its own wing. If the Starred list has its own reorder drag, it moves her ONE order and shows a line where the drop will land (her rule of 2026-12-05) — and say plainly in the record that a sidebar drop cannot be walked by synthetic input.

**4. The neighbour.** "Hide starred notes from Open" (a local setting) keeps a starred note's row in Starred only: it must hide a note from Open only while that note's row is IN the Starred list as shown — so another wing's starred note stays in Open while Starred shows this wing, and leaves it while Starred shows all wings and that wing takes part. Pin both arms.

**5. The riders.**
- **VX-1331 (her rider, seated after the kickoff; §2).** Delete Wing's confirm gains the Trash sentence — exactly P-1086-A-11's words — in the confirm's ONE home, so the masthead menu's Delete and the pane card's Delete… speak it alike. Text only, always shown. Pin the sentence where the confirm's words are pinned; the wording sweeps join your OWED list; the commit says `Part of VX-1331`.
- **H-2.** `WingsPaneTests.theMenuDotKeepsTheWingsColourInBothAppearances` is red every time, alone too (the dot read #86608F for plum's light ink #724B7C, #C6A6CF for its dark ink #B993C4). Trace why the pin's bitmap reads lighter than the ink (its canvas, its colour space, how a handler-drawn image is cached), fix the READ, and leave the pin proving that the dot keeps the wing's ink in both appearances.
- **One order line.** `Queries.versionPeerSplit` lists the other wings in row order; it follows her order now (the rule batch 2 built), with its pin.
- **WK-1, from batch 2's walk (§9, "BATCH 2's WALK").** On a Settings ▸ Wings card, Rename… and Delete… collapse to slivers whenever the wing's name is longer than about nine characters — "F" and "[" in Study, empty boxes or "Renam…" in Terminal — while Move Everything… keeps its width. Trace the row's layout yourself; the NAME is what yields (one line, cut with "…", its whole text on hover), the three doors keep their words at every pane width the Settings window allows, in both voices. Pin it as geometry, red on the current tree: a card whose wing has a forty-character name draws all three doors at their intrinsic widths.
- **WK-2, from the same walk.** A refusal raised from a card (Delete… on a wing that still holds something) speaks twice — on the pane's foot line and as a toast in the main window. One home: the pane's line; the main window says nothing for a message born in the pane. Pin both halves.
- **H-2's side is settled by that walk:** the real menu's dot matched the pane's swatch on screen, so `WingDot.menuImage` is right and the pin's bitmap read is what you fix.

**6. What must not move.** The Bookcase's virtual starred shelf (per wing); the union star and `set_starred` on the wire; the phone; the Open list's cross-wing indicator (the wing's name — R-1036-25's own contrast); a store with no choices stored shows exactly today's Starred.

**Close.** Core: the touched suites, then the package whole under the width cap, the result line quoted. `xcodebuild build-for-testing` for the Mac scheme and a phone-scheme build compiling clean. End with: what you did NOT do first; the OWED hosted list (type names; ONE revert per bug-class pin, never combined); the walk rows (frame 6's two standings; a wing switched out of all-wings Starred; the choice flipped in Settings and the list following; opening another wing's star; the Delete Wing confirm from the menu and from a card); every PROVISIONAL with its alternatives; the tip SHA.

*(Batch 4's record: `notes/plans/vx-1086/batch-4-record.md`. The orchestrator's adjudications and the hosted window's result are appended below this line.)*

#### THE ARCHITECT'S READ AT BATCH 4's CLOSE (2026-12-13; tip `b92db7be2`; then `origin/main` merged in at `9b2625987` — main's `6a5aeebcb`, notes only, no conflict)

Verified by spot-check: the twelve commits and the diff's file list (seventeen files outside `notes/`; nothing under `Sync/`, `Sources/VariorumMCP/`, `Domain/RuleGrammar*`, `Queries/TagQueries.swift`, `Features/BookView/`, no migration), the record whole. Its own lines: the core package whole "Test run with 4652 tests in 649 suites passed after 280.650 seconds with 15 known issues."; the touched core suites "✔ Test run with 40 tests in 6 suites passed after 1.398 seconds."; the Starred read flat at 1,263 steps as notes go ×10; Mac and phone `build-for-testing` "** TEST BUILD SUCCEEDED **". Batch 3b's two queued runs, run by the orchestrator from the pinned checkout at `71fc7e7d8`: the core package whole "━ Test run with 4644 tests in 647 suites passed after 347.869 seconds with 15 known issues." and the phone `build-for-testing` "** TEST BUILD SUCCEEDED **".

- **Built:** Starred across wings (`WingChoices.showsStar`, `Queries.sidebarStarred` in her one star order with each row's effective wing, `StarsModel` observing the choices with the standing wing, another wing's ★ in its colour with "in ‹wing›" on hover and for VoiceOver; "Hide starred notes from Open" following the list as shown; the phone's `Queries.starred(db, wingID:)` untouched). A starred BOOK of another wing opens by the same follow as a note — pinned, no new road. The Starred list has no reorder drag of its own.
- **The riders:** VX-1331's sentence, word for word, in the confirm's one home (`WingCopy.deleteMessage`); `versionPeerSplit` in her order (its pin red on the old tree: "✘ Test run with 1 test in 1 suite failed after 0.086 seconds with 2 issues."); **H-2's mechanism measured** — the pin's retagged bitmap still named a calibrated space, so reading a colour back lightened it; the pin now reads the canvas's own samples; **WK-1** — a card's three doors keep their own widths and the name is what is cut; **WK-2** — the Settings window's wings model speaks into its own status centre, so a card's message shows on the pane's line only.
- **P-1086-B4-1 … -3 stand as PROVISIONAL** (the record's §6).
- **F-1, found by the implementer and RULED INTO THIS RUN:** every star door asks `StarsModel.isStarred`, which reads the Starred list AS SHOWN, not the store. So on a row of a note starred in a wing the list does not show — an Open row, and now an All Wings Library row — the door says "Star" and pressing it does nothing. The All Wings Library makes that reachable on this run's own surface, so it is fixed here, by the first fix session after the ladder's round 1: the model holds the store-wide star set and `isStarred` reads it; a hosted pin, red under its own single revert.
- **Hosted, owed:** the record's §4 — `StarredAcrossWingsModelTests`, `WingsPaneCardTests`, `WingsPaneTests`, `WingSwitcherTests` and the neighbours, lints and sweeps — and three single-revert products (WK-1, WK-2, H-2). **The walk** covers batches 3 and 4 together on one product at the merged tip.

## 10. THE LADDER

One ladder over the COMBINED diff (`origin/main...vx-1086-wings`), a fresh `opus-reviewer` per round running `notes/REVIEW_PROMPT.md` verbatim with zero framing; findings land repo-first in `notes/plans/vx-1086-ladder-r<n>-opus.md` before any fix session sees them; the orchestrator arbitrates against the spec (same-model flow); each round that finds a new BLOCKER or MAJOR earns the next; hard cap five. Known and already ruled when round 1 starts, so a reviewer need not rediscover them: F-1 (above), the hosted pins and walks still owed for batches 3 and 4, and the tickets owed at the closeout.

### ROUND 1 (opus-reviewer, REVIEW_PROMPT verbatim; the tree at `da7715ec8`) — findings `notes/plans/vx-1086-ladder-r1-opus.md` (committed verbatim, `94d05bbda`). 0 BLOCKER · 2 MAJOR · 7 MINOR · 3 NIT ⇒ ROUND 2 EARNED.

**The dispositions (same-model flow: the orchestrator arbitrates against the spec; every finding was read whole and its mechanism checked against the code it names).**

| Finding | Disposition |
|---|---|
| **M-1** `createWing` never reads Home's place, so once Home is last a new wing lands before it about half the time | **CONFIRMED — FIX.** The new wing's key is bounded from below by the larger of the last wing's position and Home's validated key, read in the one transaction; the op's doc says what it does. The two core pins as the finding states them, red on the old tree. |
| **M-2** the pane's "what it holds" read is keyed on her ORDER, so every reorder re-runs one whole-wing count per wing | **CONFIRMED — FIX (P1).** Key the read on the SET of wing ids and the act generation; the hosted pin is the read counter that must stay at 1 across a reorder, with its own single revert. P-1086-B2-5 goes to her restated: the count on each appearance of the pane scales with the store too. |
| **m-1** Move Everything… from a Settings card leaves the main window's one-shot wing reads stale | **CONFIRMED — FIX.** One act generation for the session, read by every window's brain; the hosted pin as stated, its own revert. |
| **m-2** a wing switched out (or back in) while the All Wings Library shows stays listed (or missing) until her next question | **CONFIRMED — FIX** (P-1086-A-6: a switched-out wing is absent). The switched-out set joins the re-ask key while All wings shows, for the Library and the Timeline; the place-memory key stays as it is. Hosted pin, own revert. |
| **m-3** the All Wings pick comes back when a wing is made after the last other one went while the Library was not mounted | **CONFIRMED — FIX** (P-1086-A-6: the scope falls back to her wing). The pick clears when the count falls to one, not when a read happens to run; the existing pin loses the `search()` call that hid it. |
| **m-4** New Wing… and Delete… from Settings ▸ Wings move the main window's standing wing with nothing said there | **PRODUCT SILENCE — PROVISIONAL `P-1086-R1-1`, built as (a):** the pane's New Wing… makes the wing WITHOUT switching to it (the pane is where she arranges, not where she goes; the masthead's New Wing… still switches); Delete… of the wing she stands in must move her, so that one switch is said in the MAIN window ("Now in “Home”."). The alternatives for her: (b) the pane's New Wing… switches as the masthead's does and the main window says "Now in …"; (c) as first built — it switches and nothing is said. Pins for both arms. |
| **m-5** the stated sync outcome ("the later write wins") is not SyncSpec §6's | **CONFIRMED — WORDING.** The code comment is corrected by the fix session; this plan's P-1086-A-1 is corrected above (the first change the server takes wins whole). AppSpec §7's own "the later edit wins whole" on `reading.lanes` is a canon line for her — a ticket at the closeout, never an edit here. |
| **m-6** fifteen comments still say "Home first" | **CONFIRMED — FIX the thirteen in this run's files** ("in her order — Home first until she places it"). The two in VX-1232's files this wave (`BookRowMenu.swift`, `BookSettingsSheet.swift`) are told to dec11 and left to whichever effort merges second. |
| **m-7** every All Wings listing read re-reads every wing's whole tag vocabulary | **CONFIRMED — FIX.** The span's vocabularies are read once per span and refreshed after a tag-making act, never per keystroke. Not bug-class; a read-count pin where one is cheap. |
| **n-1** production comments cite the inventory's row ids | **FIX** (the comment rule: state the rule, one pointer). |
| **n-2** the Timeline reads a constant off the Library's model | **FIX** — the All Wings key moves to one shared name both features read. |
| **n-3** the bulk Tag line counts a note that vanished since the pick | **FIX** — "of N" counts the notes still live. |
| **F-1** (ruled before the round) a star door reads the Starred list as shown | **FIX** — the model holds the store-wide star set and `isStarred` reads it; hosted pin, own revert. |
| **H-3** (from batch 3's hosted window, after the round) the bulk Untag pin is red every time: its offers hold no row for a path worn across two wings | **TRACE, THEN FIX THE WRONG SIDE** — the product if another wing's rows never get their worn tags loaded in All wings (the pin is then its red-on-old, with its own revert), else the pin (saying how the product was proved right). |

### ROUND-1 FIXES — the brief (a fresh `opus-implementer`)

**Your record is `notes/plans/vx-1086/round-1-fixes-record.md` — create it first, with its LIVE STATUS section. Read before any code: CLAUDE.md and its loaded canon; this plan's §2, §3, §6, §7; in §9, batch 4's "THE ARCHITECT'S READ" (F-1); in §10, ROUND 1's dispositions above; and `notes/plans/vx-1086-ladder-r1-opus.md` WHOLE — the reviewer's own words carry each finding's trace, its pin and its proposed fix, and you take them verbatim from there; `notes/OperationContracts.md` in full (M-1 changes `createWing`); `notes/SyncSpec.md` §6 and §8 (m-5's wording; M-1 writes a position key). §6 of this plan binds, every line.**

The work is the table above, nothing else: every row marked FIX, with P-1086-R1-1 built as (a). Per finding: trace it yourself; a bug-class row gets its red-on-old pin first (core pins verified by a headless behavioural revert; hosted pins written, compiled and OWED with ONE one-line revert each, never combined), then the fix, minimal, in place. The order: M-1, M-2, F-1, m-1, m-2, m-3, m-4, m-7, then the wording and comment rows (m-5, m-6, n-1, n-2, n-3). m-6's two files outside this run's fence (`Core/Views/BookRowMenu.swift`, `Features/BookView/BookSettingsSheet.swift`) are NOT touched. The fence is §6's; `Domain/SearchComposer.swift`'s stored-tag-id lookups stay the tag fold's.

Close: the touched core suites; the core package whole under the width cap, its line quoted; Mac `build-for-testing` and the phone build compiling clean. End with: what you did NOT do first; each row's disposition as built with its pin's name; the OWED hosted list (type names checked by grep; one revert per bug-class pin); every PROVISIONAL (`P-1086-R1-<k>`, k from 2) with its alternatives; the tip SHA.

*(The fix session's record: `notes/plans/vx-1086/round-1-fixes-record.md`. Round 2 follows its close.)*

#### THE ROUND-1 FIX SESSION AT ITS CLOSE (2026-12-13; tip `fdb6b4d47`; the record `notes/plans/vx-1086/round-1-fixes-record.md`)

Verified by spot-check: the eleven fix commits and the diff's file list (32 files outside `notes/`; the fence clean — nothing under `Sync/`, `Sources/VariorumMCP/`, `Domain/RuleGrammar*`, `Queries/TagQueries.swift`, `Features/BookView/`, `BookRowMenu.swift` untouched). Its own lines: the core package whole "━ Test run with 4655 tests in 649 suites passed after 257.009 seconds with 15 known issues."; the touched core suites "✔ Test run with 114 tests in 23 suites passed after 3.440 seconds."; Mac and phone `build-for-testing` "** TEST BUILD SUCCEEDED **".

| Row | As built |
|---|---|
| M-1 | `createWing` mints past the last wing's position AND Home's stored place; core pins `aWingMadeAfterHomeWasPlacedLastLandsAfterHome` · `eachWingMadeAfterHomeWasPutLastLandsLast`, red on the old tree ("✘ Test run with 13 tests in 1 suite failed after 0.080 seconds with 3 issues."). |
| M-2 | the pane's "what it holds" read keyed on the sorted SET of wing ids; hosted pin `WingsPaneHoldsReadTests` (a read counter), its own revert owed. |
| F-1 | `Queries.sidebarStars` answers the shown rows beside every live star in the store; `StarsModel.isStarred` reads the store-wide set; core pin green; hosted pin `StarDoorStoreWideTests`, its own revert owed. |
| H-3 | **the PIN was wrong, the product right:** the pin's own second extras call found the pages loaded, read nothing and wrote an empty result over the rows' tags; the listing's own read does load another wing's rows' tags. The pin is rewritten to prove that, and still proves Untag by path. |
| m-1 | one act generation for the session (`WingState.actGeneration`), every window's brain forwarding to it; hosted pin `WingActAcrossWindowsTests`, own revert owed. |
| m-2 · n-2 | the switched-out set joins the re-ask key of the Library and the Timeline; the All Wings key lives in one shared place (`Core/Views/AllWingsLibraryKey.swift`); hosted pins `AllWingsSwitchedOutTests` (one test each), an own revert each owed. |
| m-3 | the pick clears when the last other wing goes, wired at the root composition; the pin without its hiding `search()` call, own revert owed. |
| m-4 | **P-1086-R1-1 as (a):** New Wing… from the pane does not switch; deleting the wing she stands in from the pane says "Now in Home." in the main window; hosted pins `WingsPaneArrangesTests`, both arms. **P-1086-R1-2** — the words: the pane's "Made the wing “‹name›” — a separate library."; the alternatives are in the record. |
| m-5 · m-6 | the `WingChoices` doc states SyncSpec §6's outcome; fourteen "Home first" comment lines in eleven of this run's files corrected. The two in VX-1232's files stand (told to dec11). |
| m-7 · n-1 | the span's vocabularies read once per span and again after a row act; the read-count pin; the comments state the rule. |
| n-3 | the bulk Tag line's "of N" counts the notes still live; pin, own revert owed. |

**Noted by the session, ruled here:** m-7's vocabularies refresh only on the listing's own acts, so a tag made or deleted elsewhere reaches a row's "+" at the next row act — accepted as the read's stated cost, into the closeout's tickets with the listing's other-wing staleness; two lanes comments outside the fence carry m-5's wording (`Operations+Lanes.swift`, `Operations+MCPLanes.swift`) — they go with AppSpec §7's lanes line in the same closeout ticket; batch 4's WK-2 revert recipe is superseded by the fix record's (the pin file's header is current).

### ROUND 2 (opus-reviewer, REVIEW_PROMPT verbatim; the tree at `3639e1f77`; the session died once at the Opus weekly limit and was resumed at her word — "you can opus review now") — findings `notes/plans/vx-1086-ladder-r2-opus.md` (committed verbatim, `c3f2d25ee`). **0 BLOCKER · 0 MAJOR · 2 MINOR · 2 NIT ⇒ THE LADDER CLOSES AT TWO ROUNDS.** Every round-1 fix re-checked and closed as built (H-3's trace held; m-4 as P-1086-R1-1 (a)).

**The dispositions.**

| Finding | Disposition |
|---|---|
| **m2-1** three canon sentences (AppSpec §7's wing note, §8's cardinality line, SurfaceContracts' Library "wings isolate totally") become false at this merge | **CLOSEOUT CANON — taken into §5's delta list:** the isolation lines gain the deliberate crossings (the All Wings Library with its search and ⌘K row, all-wings Starred — each a switch-governed choice of hers), as contract lines in place with this plan as the pointer. No code. |
| **m2-2** in All wings, the STANDING wing's rows draw tag suggestions from the per-span snapshot while the window holds that wing's vocabulary live, so a tag renamed or deleted in Settings is still suggested and re-mints its old path | **CONFIRMED — FIX in the final pass** (the reviewer's own pin and fix, red-on-old; the standing wing's rows read the live vocabulary, other wings' keep the snapshot). Its hosted pin and single-revert leg run at the merge gate's window, from the gate tip's own product. |
| **n2-1** three comments still say the re-ask keys on `wingKey` | **FIX** in the final pass. |
| **n2-2** the fix record's first line stutters; four LIVE STATUS rows say "this commit" | **FIX** in the final pass (the record's own hygiene). |

### THE FINAL PASS — round-2 fixes and the final comment pass (one small `opus-implementer`; its fixes get the orchestrator's line-by-line check, since no later round reads them)

The work: m2-2 exactly as the reviewer's file states it (the pin first, red on the old tree headless where the model can be driven headless; the hosted arm OWED to the gate window with ONE revert of its own); n2-1's three comments; n2-2's record lines — and CLAUDE.md's closeout comment pass over every file this effort touched: claims the effort falsified corrected in place, comments reduced to what is necessary, no batch ids in production comments, the retired-vocabulary grep ("Home first" among them, the two files of VX-1232's excepted). Nothing else; the fence as ever.


