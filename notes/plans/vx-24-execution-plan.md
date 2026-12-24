# VX-24 — the variorum edition: a working copy to share, a published edition, the reader's file

**STATUS: OPEN (2026-12-23). Kickoff is done. The effort waits for its opening conversation with her. No format is fixed and no batch has started.**

Flagship ticket VX-24 (project "13m — The variorum edition") · member VX-47 (the full-fidelity export) · branch `vx-24-13m-variorum-edition` · worktree `~/dev/variorum-vx-24` on the Pro · shape `/architect-phase`. The browser reader (VX-1394) is built in the site repo by its own lead. Nothing here merges into `main` until 1.7 is released; the run builds to ready-to-merge.

## FOR A LATER READER

*Kept current. Read this section; read the rest only when reopening the effort.*

- **What the run gives a writer.** Three things: (1) a working copy of a note that someone else can open in their own library and go on working with; (2) a way to prepare a publication, with a preview of exactly what a reader receives, written to a file that holds only what the author chose; (3) the file the browser reader opens, on her blog and from disk without an upload. The reader itself is the site repo's.
- **Where it stands.** Kickoff only. The opening conversation with her comes before any format, any plan of batches and any implementer. §6 holds the questions put to her and, as they arrive, her answers in her words.
- **Settled by her before kickoff** (§1): a reader may change any take in a published story; named Lenses are published; publishing produces a file to download.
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

**Her answers:** (pending)

### Round 2 — the reader's side (not yet put to her)

Whether a reader's own mix is kept or can be shared · what Publish hands the author and what a reader can download · which file opens where (an edition opened in Variorum; a working copy handed to the reader).

### Round 3 — the details (not yet put to her)

What a reader sees about the piece (title, author line, take labels) · whether Publish remembers what was included last time · what the two files and their doors are called.

The publish sheet's screen comes to her separately, drawn over screenshots of today's app (ledger row 4).

## 7. Ledger

| # | Item | Owner | Status |
|---|---|---|---|
| 1 | The opening conversation with her | orchestrator | open |
| 2 | The shared provisional example and its expected readings, named for the reader's lead | orchestrator | waits on 1 |
| 3 | The plan of batches (acceptance units, each with its evidence) | orchestrator | waits on 1 |
| 4 | A look at today's export doors and Lenses in the running Debug app before any screen is designed | orchestrator | waits on a stage turn |

## 8. LIVE STATUS

| When | What |
|---|---|
| 2026-12-23 | Round 1 of the opening conversation put to her (three questions, §6); the page committed. |
| 2026-12-23 | Kickoff: branch and worktree made, the in-flight row on `main` (`a2e6faddb`), VX-24 and VX-47 In Progress, the record opened. Read in: the accepted lineup, her Dec 21 and Dec 23 words, the text format, the export and import code, Lenses, the reader's prototype and its closeout, the two example files. Today's exports of the example poem were produced by the real export code, with a throwaway test that is not committed. |
