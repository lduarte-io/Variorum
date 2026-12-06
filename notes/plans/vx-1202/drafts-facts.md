# VX-1202 — the facts for her two drafts (VX-1253, VX-1254)

Gathered by batch 1C on branch `vx-1202-docs-pass`. **Facts only:** each string quoted exactly as the code renders it (Swift escapes rendered: `\u{2318}` as ⌘, `\u{25B8}` as ▸, `\u{B7}` as ·), with its file and symbol, who reads it, and the tests that pin its words (suite, test, assertion). No wording is offered and no place is chosen: the drafts are the orchestrator's, and the choices are hers. Nothing here has landed anywhere else.

The two rulings these facts serve: R-1236-4 (VX-1253) and R-1236-3 (VX-1254), in `notes/plans/vx-1236-course-findings-intake.md`'s SITTING RECORD.

---

## VX-1253 — what the app says about commits staying, and how long quiet commits are kept

### 1. The rule, exactly as the code runs it

**The brain:** `Sources/VariorumCore/Domain/SavepointPruning.swift`, `SavepointPruning.prunable(among:now:)`, with `ageDays = 90` and `keepNewestQuiet = 10`.

- It considers ONE take's commits, and only those whose `kind` is exactly `'auto'` (a quiet commit). Anything else is untouchable.
- It orders that take's quiet commits newest first by `created_at` (a tie broken by id, descending).
- If the take has 10 or fewer quiet commits, nothing is prunable.
- Otherwise the newest 10 are kept whatever their age, and of the rest, each whose `created_at` is earlier than `now − 90 × 86,400 s` is prunable. A quiet commit beyond the newest ten that is younger than 90 days is kept.

**The caller:** `Sources/VariorumCore/Sync/PurgeJanitor.swift` — the janitor's sweep, its step "5. SAVEPOINT PRUNING", and `LocalPurge`'s sweep (a library that does not sync) — both through `PurgeJanitor.prunableSavepoints(_:takesPerPass:now:)`:

- It runs only when `Queries.historyPruning` reads `.standard`. The value is the synced `setting` row `history_pruning`; a missing or unknown value reads as `.standard` (`Sources/VariorumCore/Queries/IdleCommit.swift`). `.never` mints nothing. (`HistoryPruning` in `Sources/VariorumCore/Models/Enums.swift`: "Intents already minted — by this device earlier, or pulled from a peer — are honored regardless".)
- Candidates: LIVE takes (`variant.deleted_at IS NULL`) holding more than 10 quiet commits, ordered by take id, at most `pruningTakesPerPass` takes per sweep (default 64); a commit already named by a purge intent is skipped. A dead take's commits go with its own purge.
- For each prunable id it mints a purge intent (`Operations.requestPurge`, table `commit_point`); the commits are removed on a LATER sweep, once the intent is published past the horizon (synced) or through the local road (`LocalPurge`). A cancelled sweep mints nothing.
- A ⌘S commit is never pruned, in either mode, twice over: the brain looks only at `'auto'` rows, and `requestPurge` refuses a manual row (`OperationError.deliberateSavepointNeverPruned`; its words in `OpsRefusalCopy` contain "never pruned" and "deliberate ⌘S commit").

**Which commits are quiet (`kind = 'auto'`), traced:** the idle backstop and the leave-a-note commits (the cadence); every insurance commit; the AI door's two brackets — `edit_take`'s "before/after ‹client›'s edit" (`Operations+MCPEdits.swift`, `editTakeUnderInsurance`, `insertCommit(… kind: .auto …)`) and `restore_commit`'s "before/after ‹client›'s restore" (`Operations+MCPNoteEdits.swift`, `restoreCommitForClient`); a lock's insurance commit (`Operations+Locks.swift`); `move_span_to_take`'s pre-move commit (`Operations+SpanToTake.swift`).

**Which commits are never tidied (`kind = 'manual'`):** her ⌘S on the Mac; the phone's Commit Take (`MobileBlockHistory.swift`: `ops.commit(variantID, kind: .manual)`); the AI door's `save_commit` (`Operations+MCPDeliberate.swift`, `commitTakeForClient`: `commit(variantID, kind: .manual, …)`).

### 2. The strings that tell a person or an AI client that commits stay, or how long quiet commits are kept

**2a. `MCPSession.instructions`** — `Sources/VariorumMCP/MCPSession.swift`. Its last sentence but one:

> Every change you make is one undo for the author, named after you; commits stay.

- **Who reads it:** every MCP client, at the handshake, before it holds any grant (the server's `instructions`).
- **Its size:** the whole string is 3,098 characters against `MCPSession.instructionsBound = 3_100` (the count matches the source comment's "3,089 → 3,098").
- **Pins on these words:** `MCPAdviceServerTests.theAdviceSaysTheSameFactsTheGuideTeaches` — `#expect(advice.contains("one undo for the author, named after you"))`. No test pins "commits stay" itself (grep over `Tests/` and the app's test targets).
- **Pins on the whole string** (any change meets them): `MCPAdviceServerTests.theAdviceIsBoundedAsStated` — `MCPSession.instructionsBound == 3_100` and `advice.count <= MCPSession.instructionsBound`; `MCPDocsTailTests.theInstructionsStayInsideTheirBound` — the same two; `MCPWireNeutralityTests.theAdviceNamesTheAuthorNeverAPronoun` — no she/her/hers/herself/he/him/his/himself, and it contains "the author", and the bound; `MCPAdviceServerTests.everyToolTheAdviceNamesIsDeclared` — every snake_case word is a declared tool or input. `TutorialMCPChapterTests` also reads it (the quit/lock sentence, the three acts, the organization advice).

**2b. The tool descriptions** — `Sources/VariorumMCP/MCPToolCatalog.swift`. **Who reads them:** an approved client, in `tools/list`, for each tool whose rung its grants reach (`MCPToolCatalog.listed(for:)`); all five below are edit-rung tools (`rung: .edit`).

- **`edit_take`** (`MCPToolCatalog.editTake`):
  > Variorum first commits the words it replaces, named "before <your client name>'s edit" (unless they are already the take's latest commit, or the take is blank and was never committed — then the answer has no before_commit_id), and then the new text, named "after <your client name>'s edit", so the author can always compare and come back; these commits stay even if the edit is undone.

  Pinned: `MCPEditServerTests.editTakesBeforeCommitIsDedupedAndTheDescriptionSaysSo` — `#expect(words.contains(…))` of exactly that sentence, whole; the same test runs the act and asserts the commits survive the undo (`history(...) == ["after claude-code's edit"]`, "the commits stay"). Both commits are quiet (2a's trace).
- **`restore_commit`** (`MCPToolCatalog` declaration `name: "restore_commit"`):
  > Variorum first commits the words it replaces, named "before <your client name>'s restore" (unless they are already the take's latest commit — then that commit holds them and the answer has no before_commit_id), and then the restored text, named "after <your client name>'s restore", so the author can always compare and come back; these commits stay even if the restore is undone.

  No test pins these words (grep for "even if the restore is undone" finds only the catalog). Both commits are quiet.
- **`move_span_to_take`** (`name: "move_span_to_take"`):
  > Variorum first commits the take's words as they were (unless its latest commit already holds them — then the answer has no savepoint_commit_id), so the author can always come back; that commit stays even if the move is undone.

  No test pins these words. The commit is quiet.
- **`lock_take`** (`name: "lock_take"`):
  > If the take holds words not yet in a commit, Variorum commits them first, as the author's own lock does; that commit stays even if the lock is undone.

  No test pins these words; `MCPTakeEditServerTests` asserts the behaviour ("the insurance commit stays"). The commit is quiet.
- **`save_commit`** (`name: "save_commit"`):
  > The commit is stored as "<your client name>: <message>", so the author's history says who saved it. The take's text does not change. A commit is kept for good: the author's undo does not remove it, as it does not remove their own.

  No test pins these words (`MCPCommitEditServerTests` asserts "commits stay" by count). This commit is MANUAL — never tidied — so "kept for good" is true of it.

**2c. Settings ▸ Writing ▸ Commits** (Mac only) — `App/Variorum/Variorum/Features/Settings/SavepointCadenceCopy.swift`, rendered by `AppSettingsView` in its `Section("Commits")`. **Who reads it:** the author, in Settings. The phone has no face for either setting (no `HistoryPruning` or `SavepointCadence` under `App/Variorum/VariorumMobile/` or `App/Variorum/Shared/`).

- `HistoryPruningCopy.title`: "Old quiet commits"
- `HistoryPruningCopy.label(.standard)`: "Tidy them after 90 days (recommended)" (the number interpolated from `SavepointPruning.ageDays`)
- `HistoryPruningCopy.label(.never)`: "Keep every one, forever"
- `HistoryPruningCopy.help`:
  > Tidy: once a take's quiet commits are older than 90 days, only the newest 10 are kept — the rest are deleted for good, everywhere, once every synced device has seen them. Keep every one: nothing is ever thinned. Commits you made yourself with ⌘S are never touched, in either mode.

  (Beside §1: the code keeps the newest ten quiet commits at any age and removes, of the rest, only those older than 90 days.)
- The Settings search row (`SettingsShape.swift`, `SettingsRow(id: "pruning", …)`), its blurb: "Whether old quiet commits are trimmed, and after how long. Never means never, on every device."
- Beside it, the cadence: `SavepointCadenceCopy.title` "Commits Variorum makes for you"; `.help`:
  > Every time I leave a note: closing it, switching away, or quitting leaves one commit for each take you changed — and a note you leave open gets one after about two hours. Only after a note sits untouched: just that two-hour backstop. Only when I press ⌘S: neither. A take you haven't changed is never saved twice, and these quiet commits group into one line in a take's history.

  `.insuranceNote`:
  > Whichever you choose, Variorum still saves a take right before something could make your text unreachable: marking a note complete, locking a take with unsaved changes, undoing a structural change over edits, editing across blocks or in every take at once, moving a selection into a new take, and restoring a commit. It also saves a take before and after an AI edits it. Those aren't a schedule; they're insurance.

  The cadence row's blurb: "How often Variorum makes a quiet commit for you. The insurance occasions stay on in every mode." The pane's blurb (`SettingsPane.writing`): "What typing does to the note — and the commits Variorum keeps for you."
- **Pins:** `TrashPurgeDoorsTests.thePruningWordsCarryHerNumbersAndTheManualImmunity` — `label(.standard).contains("90 days")`, `label(.never).contains("forever")`, `help.contains("newest 10")`, `help.contains("⌘S are never touched")`, and the refusal `contains("never pruned")`. `CommitVocabularyTests.theSettingsPaneSaysCommit` — `SavepointCadenceCopy.title == "Commits Variorum makes for you"`, `HistoryPruningCopy.title == "Old quiet commits"`, no "savepoint" in any of the pane's sentences, labels or catalog rows, `HistoryPruningCopy.help.contains("Commits you made yourself with ⌘S")`. `SavepointHistoryFaceTests.theCadenceSettingsHelpNamesTheInsuranceOccasions` (in `SavepointOnLeaveTests.swift`) — the insurance note contains "complete", "locking a take", "structural", "across blocks", "every take at once", "into a new take", "restoring a commit", "before and after an AI edits it", and not "Fragments". `CommitVocabularyTests.theOldWordStillFindsThePaneItsKeyNamed` — Settings search finds the cadence row by "savepoint" and "commit".

**2d. The field guide's MCP chapter** — `App/Variorum/Variorum/Features/Tutorial/TutorialSeeder.swift`, chapter `TutorialSeeder.mcpChapter` ("AI & the MCP door"). **Who reads it:** the author, in the seeded field guide on the Mac. (A change to a guide passage stales the real store's seeded guide until it is re-seeded.)

- Lesson "what the door is" (`mcpLessons[0]`), third paragraph:
  > A client can only do what you could do yourself, through the same acts. What it writes arrives as takes, notes and commits you can see, and every act it takes comes back out with ⌥⌘Z for as long as this session is open, except a commit, which stays, as yours do. The chapter's last lesson, "seeing, answering, undoing", shows how to watch it, answer it and undo it.

  Pinned: `TutorialMCPChapterTests.lessonOneTheDoorIsShutUntilYouOpenIt` — `text.contains("comes back out with ⌥⌘Z for as long as this session is open")` and `text.contains("comes back out with ⌥⌘Z for as long as this session is open, except a commit, which stays, as yours do.")`. ("A commit" here is the client's own `save_commit` — manual, never tidied — per the seeder's comment above the paragraph.)
- Lesson "how much, where, how long" (`mcpLessons[2]`), the paragraph's last sentences:
  > When it rewrites the words of a take, Variorum first commits the words it replaces, unless the take's latest commit already holds them, and then commits the new words, so you can always compare and come back. Both commits stay even if you undo the edit.

  Pinned: `TutorialMCPChapterTests.lessonThreeHowMuchWhereHowLong` — `text.contains(…)` of exactly those two sentences, whole, and `!text.contains("commits the take just before and just after")`; the same test runs `editTakeUnderInsurance` and asserts the commits survive the undo ("the commits stay"). These two commits are quiet.

### 3. Every place in the app where a person learns what a commit or a quiet commit is

Whether or not it mentions the 90 days. Only 2c mentions the 90 days.

**Mac — the field guide** (`TutorialSeeder.swift`):
1. Chapter "takes", lesson "keeping takes safe", paragraph 1 (the definition — the guide's one "savepoint", per the seeder's comment):
   > Everything autosaves, always. A commit is the deliberate one: ⌘S keeps a savepoint of the take you're in, a version you can always come back to, no matter what you type over it. Commits only ever add; nothing overwrites one.
2. The same lesson, paragraph 2 (⌘S's name field, history, Restore, Name/Rename: "…the name is always editable, the saved text never is. And committing again just adds another."). Pinned: `TutorialBookShapeTests.theSavingLessonTeachesTheNameAndTheSkipKey` (in `TutorialWalkTests.swift`) — the lesson contains "type a name for the moment", "press ⏎ to save it unnamed", "the name is always editable, the saved text never is". `TutorialTakesActsTests.commitHistoryAndRestoreKeepTheTakeSafe` runs the acts, not the words.
3. The same lesson, the quiet-commit paragraph (the only guide passage that says what a quiet commit is):
   > You are not the only one committing. Leaving a note (closing it, switching away, quitting) quietly commits each take you changed while you were in it, and a note you leave open gets a commit after about two hours. A take you haven't changed is never saved twice. The quiet ones are muted and fold into a single "N quiet commits · show" line, so the ones you made yourself stay the ones you see. Settings (⌘,) ▸ Writing has the one switch: every time you leave, only after a note sits untouched, or only when you press ⌘S. Whichever you pick, the app still saves a take right before anything could put your words out of reach.

   No test pins this paragraph's words (grep for its phrases over the test targets finds none). It names Settings ▸ Writing's cadence switch, not the pruning setting beside it.
4. Chapter "the library of things", lesson "the seal": "Sealing quietly commits any unsaved takes first. The guard insures exactly what it protects."
5. Chapter "deleting & getting it back", lesson "what a block leaves behind", and chapter "where things go", lesson "the five places": the History door shows "every take's saved moments on one line".
6. The MCP chapter's two passages (2d).

**Mac — the tour** (`App/Variorum/Variorum/Features/Onboarding/TourScript.swift`, the "write" card): "Notes open in Write. Everything autosaves as you type; commit ⌘S in the bottom bar keeps a savepoint of a moment worth keeping. Scroll to the middle of the note and click into a paragraph there." Pinned verbatim: `TourScriptTests.everyCardIsTheApprovedDraftExceptTheRecordedDepartures` (`TourScriptTests.approved["write"]`, `card.body == expected`).

**Mac — the ⌘/ helper** (`App/Variorum/Variorum/Features/Help/HelperView.swift`, the dictionary entry "commit"): "An immutable saved moment of one take (⌘S). It can carry a NAME — ⌘S offers a field, ⏎ saves it named or not, and so does any other way out of the field but ⎋ — and the name is editable afterwards from Block History. Commits are append-only: restoring one never erases another, and a name never touches the text." Pinned: `CommitVocabularyTests.theHelperSaysCommitOnEveryRow` — `commit.definition.hasPrefix("An immutable saved moment of one take (⌘S).")`. The shortcut row (`Registry/ShortcutCatalog.swift`, `.commitTake`): "commit — an immutable saved moment of the take you're in; name it or press ⏎ — any way out of the field but ⎋ commits it".

**Mac — the commit doors and receipts:** Write's bar (`Features/Editor/CommitBar.swift`) help: "An immutable saved moment of the take under the caret — name it if you like; leaving the field commits it, only ⎋ doesn't"; Takes' bar (`Features/Takes/TakesBottomBar.swift`) help: "An immutable saved moment of the take you're in — name it if you like; leaving the field commits it, only ⎋ doesn't"; the receipts (`Core/Views/SavepointNameField.swift`, `SavepointNameCopy`): "Committed — an immutable saved moment of this take." and "Committed "‹name›" — an immutable saved moment of this take." Pinned: `CommitVocabularyTests.theCommitDoorsSayCommit` (both receipts, exact).

**Mac — Block History** (`Features/History/HistoryWords.swift`, `App/Variorum/Shared/BlockHistoryFace.swift`, `Sources/VariorumCore/Domain/SavepointRuns.swift`): the door's help "Everything this block has been: each take's saved moments, its archived and deleted takes, and the block it came out of"; the face's explainer "Everything this block has been: each take's saved moments, the takes it set aside or deleted, and the block it came out of."; the quiet run's line `SavepointRuns.runLabel` "N quiet commits" with show/hide, and its hover `SavepointRuns.runHelp`:
> Commits Variorum made for you — one per changed take each time you left this note, plus the idle backstop. Settings ▸ Writing sets how often. ⌘S commits are never folded in here.

and a quiet moment's hover `HistoryWords.quietGlyphHelp` "A quiet commit — the app saved this moment on its own" (its one word, `quietMark`, "quiet"). Pinned: `CommitVocabularyTests.blockHistorySaysCommits` — `runLabel(count: 2) == "2 quiet commits"`, no "savepoint" in `runHelp`; `SavepointHistoryFaceTests.theLineNamesWhatItStandsForAndTheHelpDoesNotOverclaim` — `runLabel(count: 4) == "4 quiet commits"`, `runHelp.contains("never folded in")`.

**Mac — Settings:** 2c.

**Phone — the pocket guide** (`App/Variorum/VariorumMobile/Features/Tutorial/MobileTutorialSeeder.swift`), chapter "writing", lesson "blocks & typing":
> Your writing is always autosaved; a commit is the deliberate extra. Commit Take, in ⋯, keeps the exact text of the take you're in, forever — and the moments themselves are read back one door along: ⑂ on the bottom bar opens this block's takes, and each take's own ⋯ carries ‹History›, which opens everything this block has been: every take's saved moments, with restore; the takes it archived or deleted, with a way back; and the block it came out of. A commit from before a divide says so, and asks first: restoring it brings back the whole pre-split text.

(Commit Take makes a manual commit, so "forever" is true of it.) Pinned: `MobileTutorialBookShapeTests.thePocketGuideSaysCommitNeverSavepoint` (in `MobileTutorialWalkTests.swift`) — no "savepoint(s)" anywhere in the guide, and a text contains "a commit is the deliberate extra". The pocket guide's lock and seal paragraphs say each "quietly commits" first.

**Phone — the history sheet** (`App/Variorum/VariorumMobile/Features/Takes/MobileBlockHistory.swift`, `MobileBlockHistorySheetView.swift`): "Committed — a saved moment of this take is kept."; "No saved moments yet — Commit Take in ⋯ keeps one."; the quiet run's line from the same `SavepointRuns.runLabel` as the Mac ("N quiet commits · show"/"hide"). The phone does not render `SavepointRuns.runHelp` (no reference under `App/Variorum/VariorumMobile/`); the words "quiet commit" appear nowhere under that folder, and its guide says only that a lock and a seal "quietly commit" first.

**Outside the app, in this repo:** none that people read. (The site's MCP guide page is the site's repo — VX-1201; a field-guide sentence about the 90 days rides VX-1284.)

---

## VX-1254 — what an AI can count in a capped book

### 4. `notes/mcp-invisibility-residuals.md` — the sentences that say an AI cannot count a hidden note

- "What NEVER crosses, residuals included", its first sentence:
  > A connected AI never receives — in any answer, refusal, listing, cursor or log — a hidden thing's **name, title, kind, count, content, tags, dates, or identity**.

  and the section's last sentence: "The residuals below leak at most ONE bit each: *that something unreachable exists*, in corners where reality makes even that impossible to hide."
- Residual 1:
  > 1. **Capacity (QUESTIONS #218, kept at A-809-4 S-1).** Adding a note to a granted book that hidden (Private) members have filled refuses with her capacity words. The AI learns the book is full — never what fills it. *(On a granted book, unreadable members are by definition Private-marked ones, so this is the residual that brushes "hides its existence" most directly; her #218 word accepted it.)*
- Residual 5 (the tag vocabulary): "One bit — "this word exists as a tag here" — never which note or how many."
- "The scope words": *"Notes beyond your reach, if any, are not counted."* (a fixed sentence on landed answers).
- "A ready-to-paste public paragraph":
  > Variorum hides what you haven't shared by making it not exist, as far as an AI can tell. It can't read an unshared note, search it, list it, or count it, and a private note looks exactly like a note that was never written. Hiding completely is impossible in only one kind of moment: when something hidden is in the way of what the AI asked to do. If it tries to add a note to a book that's already full of notes it can't see, the add can't quietly succeed — so Variorum says no, in as few words as possible: the book is full. Not what fills it, not how many, not what they're called. The AI learns that something is in the way, and nothing else.

  and below it: "*(Her final wording, picked 2026-11-05 on VX-879 — "i like A. do that." — now live on both site pages; it supersedes this file's earlier draft.)*"

### 5. QUESTIONS #218 — the ruling text on the capped book (quoted, not paraphrased)

From #218's "Status: ANSWERED 2026-10-13 …" section:

> **The capacity count, her ruling:** a capped book's `max_notes` and its at-capacity refusal count fenced members too, so an AI can infer how many hidden notes a capped book holds (never which, never their words) — *"if there are notes invisible to AI in there it'll still see that it's hitting the limit, but i think that might be fine"* — accepted as built.

Who the hidden members are, from the same answer: "(… after she asked what hidden members are: the fenced notes — Private, the daily Journal's and ⌘J entries — that a book grant never reaches)". And #262's resolution keeps it: "S-1 capacity keeps your words under #218".

### 6. The code: where the note limit crosses the wire, and where the refusal counts hidden members

**The limit on the wire.** `MCPBookFacts.facts(_:readingID:)` (`Sources/VariorumMCP/MCPBookRules.swift`) sets `facts["max_notes"] = reading.maxPosts` when the book has a cap; its header: "Read for READABLE books only". It is read into:
- `list_books`' entry for each book the client can read (`MCPReadTools`, the book branch: `for (key, value) in try MCPBookFacts.facts(…) { entry[key] = value }`), beside `"notes": readable` — the count of the book's listed members the client may read (`bookListedNoteIDs` — the living members, plus the archived ones with `include_archived` — filtered by `MCPGrantAuthority.decide(…, rung: .read, consumes: false)`; its comment: "a fenced member never lists, so it never counts"). The tool's description names "word_target / max_notes" and "live note count". A gathering's entry takes only `rule`, `rule_unreadable`, `order`, `hide_owned` and the shelf from these facts.
- `set_book_rule`'s answer (`MCPWriteTools+Carriage.swift` — the facts, whole).
- `set_word_target`'s answer (`MCPWriteTools+BookSettings.swift` — `"max_notes"` as now stored), whose description says: "On a book, max_notes is its note cap: once that many notes are in it, adding another is refused, while the notes already in it stay even past a lower cap".
- Pinned: `MCPBookSettingsServerTests.aBooksTargetAndCapLandInOneUndoAndListBooksReadsThemBack` — `list_books` reads back `entry["max_notes"] as? Int == 30`.

**The count behind the refusal.** Every capacity check counts the book's live membership rows, with no fence:

```sql
SELECT COUNT(*) FROM reading_post
WHERE reading_id = ? AND deleted_at IS NULL AND status = 'member'
```

— in `Operations.liveMemberCount(_:readingID:)` (`Operations+Intake.swift`), used by `addPostToReading(_:_:to:at:)` (`Operations+Reading.swift`), by `seatArrival`, by the ownership copy and move (`Operations+Ownership.swift`), and by intake's `IntakeDecision.BookFacts.memberCount` (at or over the cap, a match bells as an arrival instead of seating: `IntakeDecision`, `if let cap = book.maxPosts, book.memberCount >= cap { return .arrival }`); and inline in `assertReadingAcceptsPosts(_ db:_:)` and `newPostInReading`. Each refuses `OperationError.readingAtCapacity(id:)` when the count is at or over `maxPosts`.

**The wire's roads to it:** `add_note_to_book` → `Operations.addNoteToBookForClient` → `addPostToReading`; `create_note` into a book → `mintNoteEntry` → `addPostToReading` (both in `Operations+MCPWrites.swift`). The refusal is spoken by `MCPWireRefusalCopy.spoken` → the host's `MCPHostHooks.refusalWords`, which on the Mac is `OpsRefusalCopy.message(for:)` → "This book is at its note limit." (`App/Variorum/Shared/OpsRefusalTable.swift`). It is not the hidden-cause class: `MCPHiddenCause.swift`'s header says "Capacity (`readingAtCapacity`) is NOT this class: it is a fact of the add-target, which the client reads (QUESTIONS #218 stands — A-809-4 S-1)."

**Pinned:** `MCPTwoStoreCatalogServerTests` (the two-store catalog, R-825) — `exception(_:_:)` lists "create_note · a capped book (a Private member fills it)" and "add_note_to_book · the capped book (a Private member fills it)": store A, whose capped book (`maxPosts: 2`) holds a Private member, refuses with the capacity words while store B, without it, lands (`#expect(aText != bText …)`, `#expect(aError && aText == expected.hiddenWords …)`; in that harness the refusal words are `"Refused: \(error)"`, `MCPServerTests`). `MCPWireRefusalSweepTests.everyCaseTheWireCanCarrySpeaksWordsNeverARawCase` includes `readingAtCapacity` among the cases that must speak words.

**What a client can work out, from those facts:** `list_books` gives `max_notes` and the readable `notes`; a refused add says the live membership is at least `max_notes`. So `max_notes − notes` bounds from below how many members it cannot read (exactly, when the membership equals the cap; the archived members count toward the cap and toward `notes` only with `include_archived`). Never which notes, never their words. Not traced here: whether an `apply_tag` answer says that a match belled rather than seated.
