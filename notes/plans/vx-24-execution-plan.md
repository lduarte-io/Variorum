# VX-24 — the variorum edition: a working copy to share, a published edition, the reader's file

**STATUS: OPEN (2026-12-23). The opening conversation with her is under way: round 1 answered, round 2 with her. No format is fixed and no batch has started.**

Flagship ticket VX-24 (project "13m — The variorum edition") · member VX-47 (the full-fidelity export) · branch `vx-24-13m-variorum-edition` · worktree `~/dev/variorum-vx-24` on the Pro · shape `/architect-phase`. The browser reader (VX-1394) is built in the site repo by its own lead. Nothing here merges into `main` until 1.7 is released; the run builds to ready-to-merge.

## FOR A LATER READER

*Kept current. Read this section; read the rest only when reopening the effort.*

- **What the run gives a writer.** Three things: (1) a working copy of a note that someone else can open in their own library and go on working with; (2) a way to prepare a publication, with a preview of exactly what a reader receives, written to a file that holds only what the author chose; (3) the file the browser reader opens, on her blog and from disk without an upload. The reader itself is the site repo's.
- **Where it stands.** The opening conversation is under way: round 1 is answered (R-24-1…3, §6), round 2 is with her, round 3 follows. No format is fixed and no implementer has started. §6 holds every question put to her and her answers in her words.
- **Settled by her before kickoff** (§1): a reader may change any take in a published story; named Lenses are published; publishing produces a file to download.
- **Her rulings in this run** (§6). R-24-1: publishing starts with everything ticked and she unticks what stays private; nothing deleted goes. R-24-2: a working copy is the whole note, with two switches (comments; history). R-24-3: notes in this run; a whole book as a working copy is the next run.
- **Unchanged by this run.** The text format (`Sources/VariorumCore/Domain/VariorumDocument.swift`) and every export door that writes it stay as they are, byte for byte.
- **Outside this run unless she adds it.** A typographic PDF; the published description of the format (VX-747); a hosting service; a contest's intake.
- **Two things are reported apart at the end.** The Mac side ready to merge, and the Mac and the reader proven together on the same files.
- **Open items.** Everything in §6 until she answers.

## 1. Her words that govern

- 2026-12-23: "I wanted to weigh in on the format and questiosn for publishing and the browser reader - that's another one that I think was supposed to have a design sitting? or should at least ask me questions."
- 2026-12-23: "I think that a reader should be able to change any takes that they want in a story, but there should be published lenses."
- 2026-12-21: "publish should download - not be hosted by me".

What these settle: readers may mix takes; named Lenses are published; publishing produces a file. None of the three is asked again. Her own blog showing an edition stays in scope: a file she downloads can be placed on her blog.

Earlier canon this run fulfils: the master plan's future row 13m ("A post travels with its takes, commits, and lineage — and the blog displays it") and the 2026-10-09 sitting's R-13n-8 ("the import format IS the export format; full fidelity lives at 13m"), `notes/plans/phase-13n-sitting-record-2026-10-09.md`.

## 2. Scope

**In.** A working copy of a note, exported and imported (both are this run's). The publish flow on the Mac with its preview and the public file. A shared provisional example and the readings expected from it, agreed with the reader's lead before any format is frozen. How far books go is hers to say (§6).

**Out unless she adds it.** A typographic PDF. The published description of the format (VX-747). Any hosting of ours. A contest's intake. A public deploy of anything needs her explicit go.

**Seams.** No `Sync/`, custody or editor-seam line is planned. A schema change is not planned; if her answers call for one it is said to her and to the stage holder before any work on it.

## 3. What exists today (traced at kickoff, 2026-12-23)

**A note's export doors.** File ▸ Export Note… (⌥⌘S, also ⌘K, the note ▾ menus and the sidebar's note rows) and Copy full text write the text format: a header line (`{t:"…"}` and `{#tag}` tokens), each block's chosen take in place, and after a block with takes an `--- Alternates for this block ---` section listing its other takes. The Library row's Export menu offers Markdown…, Markdown with Takes… and PDF…. File ▸ Export Block as Markdown… writes one block. File ▸ Export Library… writes every note as that same text plus `Pools/` and `Readings/` folders.

**A book's export doors.** The Bookcase row menu's Export Markdown… and Export PDF… write ONE document: `# name`, a heading per chapter, a heading per note, and each note's plain text — the chosen take of every block and nothing else.

**What the text format carries** (`VariorumDocument`'s own doc comment is the authority): the prose, every live non-blank take, take labels on the alternates, the title and the tags. **What it does not carry:** a blank take, an archived take, the chosen take's own label and its place among the takes, a chosen take that differs from the block's default, Lenses, block names, comments, callout frames (they export as blockquotes), commits, lineage, locks, book settings. A book's one-document export carries no takes at all.

**What it means for sharing.** Export Note… writes every live take a block has. A line the author set aside as a take goes out with the file, and a Lens does not, so the file can neither hold back a draft nor name a reading.

**Import today.** File ▸ Import… and the Bookcase drop read the text format: a file becomes a bookless note, a folder becomes a book (subfolders are chapters). One import is one transaction and one structural-undo entry (`Operations+DocumentImport.swift`).

**Lenses today.** A Lens is a named, synced, sparse set of picks on one note (`Models/Lens.swift`): where it names a take the note reads that take, elsewhere it follows the note's own choice (`Queries.renderPost(_:containerID:throughLens:)`). A pick whose take is gone falls back to the note's choice.

**A whole-note copy today.** Save a Version copies a note's blocks, takes and comments inside one library (`Operations+NoteVersions.swift`).

**The reader's prototype.** One unpushed commit, `be407eb`, on `vx-1394-edition-reader` in the site repo's worktree. It switches between whole readings; it does not let a reader choose a take per passage, and no export of ours has been matched to it. It is kept.

## 4. The example and the proof

The shared provisional example is a short poem with: an opening that has two takes; a middle that is one block of two paragraphs; an ending with two takes, a deliberately blank take and a line the author set aside; a comment on the ending; an earlier wording kept in history; one named Lens that changes only the ending; and a second note beside it in the same book. Its exact files are named in §6 after her conversation, with the readings expected from each, and exchanged with the reader's lead as real files.

**The run is proven when all of these hold** (a smaller proof can pass while a published take is lost):

1. The first example publishes with its second opening kept private: both readings read as expected, and the private opening is nowhere in the file's bytes.
2. The second example publishes two openings and two endings: all four combinations read, and each named Lens can be returned to.
3. A third ending that no Lens chose is published and can be selected, from disk and on the blog route.
4. The whole public file is decoded and compared with the author's preview and her exclusions: set-aside text, comments, history, labels, metadata.
5. The working copy is imported twice beside its source and one copy is edited: fresh identities, order, the block of several paragraphs, a blank take as against an absent one, labels, the chosen take as against the default, a Lens's fallback. The source and the ordinary text export are unchanged.
6. The same working file opens in a separate, empty test library with no access to the source: a take edited, Lenses switched, quit and reopened, with the choices and every relationship she agreed would travel checked from the imported material alone. In the first library both copies are reopened after one is edited; the other copy and the source are unchanged.
7. The source is edited after publishing: the old edition's bytes and readings are unchanged.

## 5. Binding principles

The 13b constitution, carried verbatim as this phase's binding principles (`.claude/skills/architect-phase/SKILL.md`). Deviations are recorded here with reasons, never silent.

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

**Cast.** Fable orchestrates and never implements. Opus implements (`opus-implementer`) and cold-reviews (`opus-reviewer`), both at xhigh, one at a time, a fresh implementer per batch and a fresh reviewer per ladder round. An independent reader outside this conversation reads the format before it is frozen and reads the run's product choices before it is called complete.

## 6. The opening conversation (the sitting record)

*Her answers are recorded here in her words, the same turn they arrive. Until a question is answered nothing is built on it.*

The page shown to her: `notes/plans/vx-24/sitting-1-the-poem.html` — the example poem as it sits in a library, today's Export Note… file and today's book export for it (both written by the app's own export code, run on the poem by a throwaway test), the three new things said on the poem, and round 1's questions. She was told the example will sit in the public repo as a test fixture and can be swapped for a poem she chooses.

**How the questions are brought:** three at a time, the context inside each question, the recommendation first; after a round her answers are recorded here and the next round waits for her word.

### Round 1 — what is inside the two files (put to her 2026-12-23)

**Q1. How the author chooses what goes into a published story.** Example: she wants readers to get opening A with ending C or D, and never opening B or the set-aside line. Before anything is saved the sheet shows the poem in the same reader a visitor gets, with a list of what is in the file and what is left out.
- (a) *Recommended — start from readings.* She ticks the readings to publish: the note as it reads now, and any Lens. Every take those readings show goes in. Everything else stays out unless she ticks that take herself, which is how a third ending that no Lens uses gets in. A forgotten tick leaves something out and never lets a draft out.
- (b) Everything unless unticked. All takes with words start ticked; she unticks what stays private.
- (c) Mark takes while writing. A lasting mark on each take, set in Takes; Publish gathers the marked ones. New synced data (a schema change and a server change at her go).

**Q2. What travels in a working copy.** Under every option: the blocks in order, every take (blank ones too) with its label and place, which take is chosen, locks, Lenses, block names, callouts, the title, tags and date. Left behind under every option: links to other notes, the book the note sits in, files on her Mac that it refers to, stars, AI sharing and Private marks.
- (a) *Recommended — whole, with two switches.* The file holds everything; two ticks on the export sheet, both on to start: comments, and history (commits, archived takes, the earlier blocks a merge or divide left behind, saved Versions).
- (b) Always the whole note, no switches.
- (c) The writing only: comments and history never travel.

**Q3. How far books go now.** A Lens belongs to one note, so a published book would be a contents page over notes that each keep their own readings. Books as well as notes is more than one run should hold (the sizing guidance: at most two phase-sized units), so anything beyond notes is a second run started right behind this one.
- (a) *Recommended — a book's working copy next.* This run: notes, all three pieces. Right behind it: a whole book as a working copy. A published book waits until she has used a published note.
- (b) Notes only for now.
- (c) Books in all three, a published book in the reader included.

**Her answers (2026-12-24, in the dialog; her words):**

- **Q1 → (b), R-24-1.** "everything unless unticked - I think it's annoying to have to add everything to a lens just to publish. people should work with the idea that sending out a "variorum format" DOES include the takes (though not the deleted stuff)"
- **Q2 → (a), R-24-2.** "Whole, with two switches (Recommended)"
- **Q3 → (a), R-24-3.** "Book working copy next (Recommended)"

**What is built from them.**

- **R-24-1.** The publish sheet opens with every live take ticked and every Lens ticked; she unticks what stays private. Nothing deleted is ever offered or written. The preview and its list of what is in the file and what is left out are the guard against a forgotten untick.
- **R-24-2.** A working copy holds the whole note. The export sheet has two ticks, both on to start: comments, and history (commits, archived takes, the earlier blocks a merge or divide left behind, saved Versions). Always inside: the blocks in order, every take (blank ones too) with its label and place, which take is chosen, locks, Lenses, block names, callouts, the title, tags and date. Always left behind: links to other notes, the book the note sits in, files on her Mac that it refers to, stars, AI sharing and Private marks.
- **R-24-3.** This run is notes, all three pieces. A whole book as a working copy is a second run started right behind this one. A published book for readers waits until she has used a published note.

**Three calls made for her inside R-24-1, each told to her the same turn (hers to reverse):**

1. *An archived take is not offered in the publish sheet.* It is out of view in the note, and her "not the deleted stuff" does not name it either way; a working copy carries it with history. To publish one she brings it back first. Archiving is also the lasting, synced way to keep a draft out of every publication.
2. *A blank take starts unticked,* the one exception to "everything": a reader would meet an empty choice. She ticks it when leaving the passage out is a reading she means to offer.
3. *A published file never holds comments or history in this run.* Only a working copy does. Notes written for readers would be their own later piece.

**The wave's rule since 2026-12-24:** a question for her is asked in plain chat and written to her questions page, never put in a dialog (a tab at a dialog reads nothing; this tab sat at round 1's for two hours). Round 2 was asked that way.

### Round 2 — the reader's side (put to her 2026-12-24, in plain chat and on her questions page)

**Q4. A reader's own mix: kept, shared, or neither.** Example: a visitor opens the poem on the reading she chose, changes the ending to D and the opening to B. Named Lenses stay as published under every option.
- (a) *Recommended — the page's address carries the mix.* Reloading keeps it, and a copied link sends that exact mix. Nothing is saved on the reader's device. From a file on disk the mix lasts while the page is open.
- (b) Also remembered on the reader's device between visits.
- (c) Neither: a mix lasts until the page closes; only named Lenses can be linked.

**Q5. What Publish hands the author.** Example: she publishes the poem to put it on her blog and to send it to someone without a Mac.
- (a) *Recommended — two files from one press:* the edition (a small data file that her blog and the reader page open) and a web page holding the same poem with the reader built in, which anyone opens by double-clicking, offline, nothing uploaded.
- (b) The edition file only; a person opens it through the reader page.
- (c) The web page only; her blog would embed that page.

**Q6. Which file opens where.** Example: a reader of the poem on her blog has Variorum and wants to try an ending of their own.
- (a) *Recommended — an edition opens in both.* The browser reader shows it; File ▸ Import… in Variorum makes an ordinary new note holding exactly what was published. Her blog page offers "Download this edition". A working copy opens only in Variorum, and the browser reader refuses it in a plain sentence, so a file holding comments cannot be put on a blog by mistake.
- (b) Reading only: no download link, and an edition never imports into Variorum.
- (c) Everything opens everywhere: the browser reader also opens working copies, showing takes and Lenses and ignoring comments and history.

**Her answers:** (pending)

### The riders offer (put to her 2026-12-24)

Three open tickets in the import and export area, offered at kickoff as the run rules ask: VX-118 (Medium, a bug: a Variorum text file dropped on the sidebar or on Snippets lands with its markers as text; route those drops through the one importer), VX-120 (Low, a bug: a bundle handed straight to Import walks in as a book), VX-581 (Low: export save dialogs remember a folder per wing). Recommended: add VX-118 only, since the new files are tried at those same drop doors anyway. VX-1000 (a book as a folder of notes that Import reads back) is left for the next run, the book's working copy. VX-262 stays parked at her earlier word.

**Her answer:** (pending)

### Round 3 — the details (not yet put to her)

What a reader sees about the piece (title, author line, take labels) · whether an untick is remembered the next time she publishes the same note, and on her other Mac (it matters more under R-24-1: a remembered untick is what keeps a draft out of a republication) · what the two files and their doors are called.

The publish sheet's screen comes to her separately, drawn over screenshots of today's app (ledger row 4).

## 7. Ledger

| # | Item | Owner | Status |
|---|---|---|---|
| 1 | The opening conversation with her | orchestrator | open |
| 2 | The shared provisional example and its expected readings, named for the reader's lead | orchestrator | waits on 1 |
| 3 | The plan of batches (acceptance units, each with its evidence) | orchestrator | waits on 1 |
| 4 | A look at today's export doors and Lenses in the running Debug app before any screen is designed | orchestrator | requested of the stage holder; READY owed with the Debug build's path and commit |
| 5 | The import's doors: try a working copy, an edition and an unsupported file at each of the four places a drop imports today (the sidebar column, the Snippets listing and its dashed zone, the Bookcase board) — the intended act or a clear refusal, one import, the right destination, undo. The drags run is changing how those drops light and refuse; say when near | the import's batch | open |
| 6 | Every builder's and reviewer's brief carries: no debugger (lldb among them) and no tool that makes macOS ask for a password or a permission; if such a prompt appears nobody types a password and the stage holder is told at once | orchestrator | standing |
| 7 | A whole book as a working copy (R-24-3): a second run right behind this one; its ticket is minted when this run's working copy is proven | orchestrator | open |
| 8 | Queries added by this run go in files of their own (another run is adding reads in `Queries/` at the same time) | the batches | standing |

## 8. LIVE STATUS

| When | What |
|---|---|
| 2026-12-24 | Round 1 answered (R-24-1…3); three calls made for her inside R-24-1 and told to her; round 2 put to her in plain chat and on her questions page. Main at `18ed1f540` merged in. The riders offer put to her. |
| 2026-12-23 | Round 1 of the opening conversation put to her (three questions, §6); the page committed. |
| 2026-12-23 | Kickoff: branch and worktree made, the in-flight row on `main` (`a2e6faddb`), VX-24 and VX-47 In Progress, the record opened. Read in: the accepted lineup, her Dec 21 and Dec 23 words, the text format, the export and import code, Lenses, the reader's prototype and its closeout, the two example files. Today's exports of the example poem were produced by the real export code, with a throwaway test that is not committed. |
