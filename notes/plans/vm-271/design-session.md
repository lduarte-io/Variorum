# VM-271 — the phone's editor: the design session's record

**STATUS: OPEN. A design session, opened 2026-12-03 on the Pro (worktree `~/dev/variorum-vm-271`, branch
`vm-271-phone-editor-design`). Understanding comes first: no plan, no reviewers, no subagents and no code until her
word. Nothing in this file is a decision unless its line says "ruled" and quotes her.**

*How to read it:* §1 is for a later reader. §2 is her words. §3 is the order of topics and where each stands. §4 is
the live status. §5 is what was checked about the earlier brief. §6 is the option space as she has opened it. §7 is
the running list of what has to be true. §8 onward is one section per topic, written when the topic is explained to
her and corrected in place when she corrects it.

---

## 1. For a later reader

*Written at the session's close and kept current until then.*

The session is open. Topic 1 (how the Mac does it) is explained and read by her (§8, with her one correction in
8.5). Topic 2 (what the iPhone takes away) is explained and waits for her read (§9). No ruling has been made in this
session. The earlier account is `notes/plans/vm-271-design-session-brief.md`;
its plan (`notes/plans/vm-271-phone-editor-core.md`, draft v2) is not approved and is not the working design.

---

## 2. Her words

### 2.1 Opening the session (2026-12-03)

"hi fable, it's time for us to finally tackle the complex issue of mobile editor design. there are some very
fundamental and core issues that we have to work out together at this point - I want to understand the trade offs
possible to us, we need to consider the challenge of implementing each solution (we can consider the mac solution and
if it would work well), etc. I'm going to give you the previously written design session prompt brief that was
already created, but know that some elements of it might be out of date because it was written several weeks ago."

With it she pasted the kickoff prompt the Nov 22 sitting had drafted for her. That prompt is the earlier session's
wording in her voice, pasted unchanged, including its closing note to her: "'Typing, including Return, should never
visibly wait' is my reading of your objection as a general rule. Cut it if it says more than you mean." She did not
cut it and did not confirm it. Her own sentence, from 2026-11-22, is: "a note that doesn't let you write a newline
because it's waiting on sync is a broken app, honestly."

What the prompt asks of this session, in its words: "Build our understanding of the problem space from the ground
up, slowly, until I understand everything and every trade-off thoroughly. One topic at a time, in plain words." ·
"Only after that, see how it intersects with what the earlier session found." · "No plan, no subagents or reviews,
no code, until I say the understanding is there."

### 2.2 After the first answer (2026-12-03)

"ok - use normal /architect-phase discipline for any files created. I believe the previous worktree was merged, so
you will have to start a new one. the stage coord is dec3 if you have any need of that. we can start with topic 1 -
I like the plan that you've made for what to understand and in order. the challenge shape of the iphone is different
than the mac and we will have to have an iPhone specific solution to the problem, so I'm more than open to that. we
should also make a step for establishing everything that has to be true (i.e. the editor experience, not losing
text, ability to create different blocks, etc.) i'm open to a variety of solutions. if we need to even have a
solution as far out as having a structural edits mode only, and doing work in that, and changing the default
assumptions / ways of handling things for the iPhone, that would be alright. my point is that we can consider a wide
breadth of solutions, but I want to know all of our options and what the best holistic experience we can give is."

### 2.3 On topic 1 (2026-12-03)

"ok, makes sense. the only thing i'll say is that I do sometimes have to pause and wait for a structural act, or
wait for the editor to catch up to the fact that I can do something (i'll see a temporary refusal) but that's always
generally been fast, to the point where I haven't ticketed it as a bug or issue. we can continue onto topic 2."

---

## 3. The order of topics

Proposed 2026-12-03 and accepted by her the same day ("I like the plan that you've made for what to understand and
in order"). Step 5 is the step she added; its place in the order is this session's proposal and is hers to move.

| # | Topic | State |
|---|---|---|
| 1 | How the Mac does it, both halves: typing and structure | Explained 2026-12-03 (§8). Read by her; one correction, in 8.5 (§2.3) |
| 2 | What the iPhone takes away, and for each piece whether it is a known fact or an unmeasured guess | Explained 2026-12-03 (§9). Waits for her read |
| 3 | The structural keys, one at a time: what each must produce and what it must know at the instant of the key | Not started |
| 4 | Two devices in one note | Not started |
| 5 | Everything that has to be true (her step): the bar every option is judged against | Not started. Candidates gather in §7 from the first topic on |
| 6 | The options, across the wide field she opened (§6): what each is like in her hand, what it costs to build, what it rests on | Not started |

Reading owed before a topic is explained (reading is never delegated):

- Topic 3: `notes/SurfaceContracts.md` (The note), `notes/OperationContracts.md`, the first cold review's §3 and the
  second's §3 for the Mac's results as tables.
- Topic 4: `notes/SyncSpec.md` whole; the sync-focused review.
- Before the options: `notes/MobileSoul.md` §2, §3, §5; plan v2 for its vocabulary; all three reviews whole.

---

## 4. Live status

- DONE — the workspace: branch and worktree made, the in-flight row updated on main (`b2f4a81f5`), VM-271 moved to
  In Progress.
- DONE — read whole: the brief, the proposal page, the editor audit, `notes/TEXTKIT2_NOTES.md`,
  `notes/SessionResiliencyProtocol.md`, the architect-phase skill.
- DONE — read for topic 1, in the Mac's code and the shared brain: `EditorViewModel.shouldChangeText`,
  `storageDidEdit`, `fallbackVerdict`, `runTypedReturn`; `EditorSurfaceController.applyStructural`, `runStructural`,
  `applyStructuralResult`, `applyDifferentialStructural`, `runTypedReturnAct`, `runSeamMerge`;
  `EditorTextView`'s keystroke deferral; `Shared/EditorBrain/EditorEditRouting.swift`, `TypedReturn.swift`, and the
  arm list in `EditorEditRoute.swift`.
- DONE — topic 1 explained in chat; §8 is its record. She read it and added one correction (§2.3, 8.5).
- DONE — read for topic 2: `notes/plans/vx-1033/ios-text-input-research.md` whole; her device trace in
  `notes/author-reports/2026-08-23-device-walk-and-product-asks.md`; the VM-64 record's section for a later reader
  and its batch 2 trace ("Iteration r1 → r2", "Iteration r2"); in the phone's code, `MobileEditorTextView.insertText`,
  the two sites that set `isEditable`, and `EditorEditRoute.phoneArms`.
- DONE — topic 2 explained in chat; §9 is its record.
- IN PROGRESS — waiting for her read of topic 2 before topic 3.
- No stage claim is held and none has been needed. The coordinator is dec3.

---

## 5. What was checked about the earlier brief (2026-12-03)

Still true:

- The phone's editor code is the same as on 2026-11-22. The commits to `VariorumMobile/Features/Write`,
  `Shared/EditorBrain` and `Shared/AutosaveCoordinator.swift` since then are the look run (VM-260), VM-281's keyboard
  bar fix and the comment-only pass (VX-1141).
- VM-250 and VM-252 are open. Nothing was patched.
- Nothing has been measured since: the phone session (VM-13) and the probe screen have not run. The sync-round
  umbrella (VM-278) has not run.

Changed:

- The Nov 22 sitting is merged (VX-1033), so every file in the brief's reading order is on main and its worktree is
  gone.
- A Mac editor fixes run (VX-982) is in flight in another session. It does not change how the Mac's editor is built.
  A Mac fact this session leans on is re-checked against the code when it is leaned on.

Checked in the code for this session's first answer, and holding: on the Mac, the Return key that makes a block runs
the operation in the library before the page changes (`EditorSurfaceController.runStructural`; the door's own words
are "The store leads — the surface is never pre-written optimistically").

---

## 6. The option space, as she has opened it

Her words (§2.2): the iPhone "will have to have an iPhone specific solution to the problem"; "i'm open to a variety
of solutions"; "even … a solution as far out as having a structural edits mode only, and doing work in that, and
changing the default assumptions / ways of handling things for the iPhone, that would be alright"; "I want to know
all of our options and what the best holistic experience we can give is."

So topic 6 is not limited to the proposal page's five options or to the three shapes tried inside option D. Shapes
named so far, by anyone, to be laid out there and not before:

- the proposal page's A to E;
- the three shapes inside D (the page leads; the editor decides and the library follows; the library leads);
- the second review's split door;
- a structural-edits mode (hers, 2026-12-03);
- different defaults on the phone, including her earlier question "should the phone default to not making new
  blocks on new lines?"

---

## 7. What has to be true — candidates, not ruled

Gathered from her words so far, for step 5. Each line names where she said it. None is ruled as a requirement of the
new editor until step 5.

- "the editor experience", "not losing text", "ability to create different blocks" (2026-12-03, §2.2).
- Selecting across paragraphs: "a writing app where you can't select across multiple paragraphs is going to be
  difficult to use / be happy with for people" (2026-11-22).
- The Mac is not changed to suit the phone: "i don't want the phone's compromises to affect the mac editor's
  experience" (2026-11-22).
- Structure is deterministic: "we need it to be deterministic and follow a set of rules, not changing randomly with
  whatever non keyboard input showed up, or the block system wouldn't make sense to people" (2026-11-22).
- Waiting: "a note that doesn't let you write a newline because it's waiting on sync is a broken app, honestly"
  (2026-11-22). The general form "typing, including Return, should never visibly wait" is the earlier session's
  wording, unconfirmed (§2.1). Her experience of the Mac, which bears on where the line sits: "I do sometimes have
  to pause and wait for a structural act … but that's always generally been fast, to the point where I haven't
  ticketed it as a bug or issue" (2026-12-03, §2.3).
- The proposal page's six: it is one page · the keyboard just works · every word lands in its block · nothing is
  lost or saved wrong · it stays fast · the Mac stays as it is. These were the page's own list; she chose from that
  page but did not rule the list line by line.

---

## 8. Topic 1 — how the Mac does it

Explained to her 2026-12-03. Checked against main at `b2f4a81f5`. Plain names used with her: the **page** is the
text view, the **map** is the editor's private list of which characters belong to which block (`BlockRangeIndex`),
the **library** is the database.

### 8.1 The setup

The whole note is one long string in one text view. Blocks follow one another with a single line break between
them. The map says where each block starts and how long it is. A block's text is saved into the library as that
block's take.

### 8.2 Typing inside a block: ask, change, check

1. Before any change reaches the page, AppKit asks the editor whether these characters may be replaced by this text
   (`EditorViewModel.shouldChangeText`). On the Mac this question comes for keys, paste, autocorrection, drag and
   find-and-replace.
2. The editor reads the map. A change that lies inside one block is approved, and the approval is remembered with
   its block, its range and its size (`ArmedEdit`).
3. The page changes. The text storage reports what changed (`storageDidEdit`). The editor accepts the remembered
   approval only if it still describes the report; otherwise it works the block out again from the report. It moves
   the map by the change's size and queues that block's text to be saved, with the text it believed was there before
   as a check.
4. A change that would touch two blocks is refused before it happens. The page does not change. The editor works
   out which structural act the gesture is (`EditorEditRoute.route`, the Mac's declared list of arms) and runs it on
   the next turn through the structural door (8.3).
5. If the map and the page ever disagree, the editor drops its map and redraws the page from the library
   (`desyncRecovery`). The Mac reaches this rarely.

### 8.3 Structure: the library first, the page second, keys held

The Return key with the note's "newlines make blocks" switch on, step by step:

1. The key is claimed (`EditorTextView.insertNewline` → `EditorViewModel.runTypedReturn`). The decision is the pure
   rule `TypedReturn.act`. No line break is typed and the page has not changed.
2. From the claim, every key press is put in a queue instead of reaching the page
   (`EditorTextView.beginDeferringKeystrokes`).
3. On the next turn the act decides again against the page as it then is, so two fast Returns compose
   (`runTypedReturnAct`). Then, inside `runStructural`: the page is made non-editable; pending typing is saved to the
   library; if that save is refused the act stops and says so; the operation runs in the library.
4. The note is read back from the library, and the page is brought to it with one small edit, not a redraw
   (`applyDifferentialStructural`). If the result is not the shape the small edit expects, the page is redrawn from
   the library. The caret is placed by the block's identity. Text undo is cleared.
5. The queued keys are replayed in order (`replayDeferredKeystrokesIfIdle`). They land at the caret's new place.

A refusal from the library leaves nothing to undo, because the page never changed.

The same door serves Return inside a paragraph (a divide; a caret inside a word takes the whole word down), Return
at a paragraph's start (an empty block above), backspace at a block's start (join the two, or remove an empty one),
a selection across blocks that is typed over or deleted, and a selection of whole blocks that is deleted.

Facts the door reads from the library at that moment and never from the page: for a backspace join, how many live
takes each side has (`runSeamMerge` → `liveActiveFans`; more than one on either side refuses in words).

### 8.4 New text at the end of a note

Text typed past the last block is not a block yet. It becomes one when the paragraph is finished and the next is
begun. This is held for topic 3.

### 8.5 What the Mac's design stands on

1. Every change asks first, and a refusal is obeyed.
2. Keys arrive as separate events the editor can catch, hold and replay. A physical keyboard keeps no picture of
   the text.
3. The page can be frozen for a moment and patched, and nothing else is mid-word with its own idea of the page.
4. The library answers quickly. The wait is sometimes felt: she sometimes pauses for a structural act, or sees a
   refusal that clears a moment later, and it has always been fast enough that she has not ticketed it (§2.3). No
   measured number for it was found in the records read so far.

### 8.6 Where the Mac's own design gives

- Input that does not arrive as key presses (dictation, Services, an accessibility insert) is discarded if it
  arrives while a structural act is landing. The code states this as a known residual.
- The redraw-from-the-library road exists on the Mac too.
- VX-1031 is an open exploration of whether any Mac road changes the text without asking.
- With two devices in one note the Mac has the stranded-words hole the sync review found (topic 4).

---

## 9. Topic 2 — what the iPhone takes away

Explained to her 2026-12-03. Each line carries how sure it is:

- **her phone** — measured on her phone (the edit trace of 2026-08-23, on iOS 26; not re-measured on iOS 27);
- **simulator** — measured in the phone suites' simulator (iOS 26.2), recorded in `notes/TEXTKIT2_NOTES.md` §3;
- **reported** — from outside sources, with their age, in `notes/plans/vx-1033/ios-text-input-research.md`;
- **unmeasured** — nobody has measured it.

### 9.1 Asking first (the Mac's support 1)

On the iPhone the keyboard is a separate program that changes the text through several doors. Some ask, some do not.

- her phone: a typed key asked before it landed; so did a delete and an autocorrection on space. Dictation's running
  guesses arrived with no question (ten changes in a row); its final words asked.
- The audit reads her recording of 2026-11-21 as the grey prediction appearing with no question.
- simulator: the system's own replace door asked in none of 24 tries. A programmatic insert or delete never asks.
- reported: the double-space period and a suggestion tapped over a selected word do not ask (2020). Swipe typing does
  not ask (one unanswered report, 2023). Composing keyboards (Chinese, Japanese) ask, but the change they describe
  can differ from the change made (2025). Apple documents the question for typing and deleting only, and lists its
  one-range form as ending at iOS 27.0, replaced by a several-ranges form (iOS 26).
- unmeasured on her phone: a prediction-bar tap, the spelling menu's fix, text replacements, swipe typing, shake to
  undo, Writing Tools, iOS 27's proofreading, drag and drop; and everything above on iOS 27.
- A refusal of a plain key works today (backspace at a block's start is refused that way). What the keyboard does
  when an autocorrection or a prediction is refused is unmeasured.

Standing: gone as a foundation. Where it asks today, Apple does not promise it.

### 9.2 Holding keys (support 2)

The iPhone keyboard does not send key presses. It sends finished instructions: insert this text, delete backward,
replace this range, here is text still being formed.

- her phone and simulator (the VM-64 run, 2026-11-19): for a typed key the keyboard asks first and sends the insert
  only after a yes. The run built the Mac's hold-and-replay for the phone and removed it at its first stage window:
  a refused key never arrives to be held, and an approved key lands. What shipped is refuse and say
  (`notes/plans/fixes/vm-64-timing-and-lags.md`, batch 2, "Iteration r1 → r2").
- reported: in a text view subclass an override of the insert instruction is called for typing; an override of the
  replace instruction is not called (2014 to 2024); text being formed arrives through its own door.
- reported: React Native (October 2026) declines the keyboard's edit at the question and makes the edit itself as a
  small replace on the next turn, only when the text has not changed meanwhile and nothing is being formed.
- unmeasured: whether her keyboard stays in step after a key is declined and the edit is made a moment later. The
  VM-64 run's objection also stands unanswered: a question does not promise an edit. (The audit later showed the
  trace line it leaned on, "most gate calls before one edit: 4", counted the editor's own refused deletes, so that
  trace shows it neither way.)

Standing: the Mac's mechanism does not exist on the iPhone. A substitute exists on paper and in one large outside
codebase.

### 9.3 Freezing and patching the page (support 3)

- Freezing: today's phone code sets the page non-editable only where it also wants the keyboard gone
  (`MobileEditorViewModel.standDown`). A page that stays up with its keyboard cannot be locked the way the Mac locks
  it; the phone leaves the page editable and refuses keys. That a non-editable page loses its keyboard is UIKit's
  ordinary behaviour and was not separately measured here.
- The keyboard keeps its own picture of the text: the word it may correct, a grey prediction it has placed,
  dictation's range. reported (Apple, WWDC 2023): the keyboard runs out of process and learns of text changes with a
  delay.
- Her recording: after the page was redrawn, the keyboard wrote at old positions and the result was saved.
- reported: re-setting a text view's text while autocorrection or inline predictions are on drifts the caret and
  inserts characters mid-word (React Native, 2024, also seen in native apps). Setting the whole text kills dictation
  and breaks Korean input.
- reported, high confidence, not logged for a plain text view: the grey prediction is real characters on the page
  while it shows, as text still being formed. One documented setting turns it off for one text view and leaves the
  bar above the keyboard.
- reported (Apple engineers, 2023 and 2026): change text through the text view's own insert and replace calls, never
  through its storage; decide nothing about text still being formed until it settles. Today's phone editor writes the
  storage directly on every programmatic road and never tells the keyboard (the audit's F2, checked: the editor
  touches no input delegate).
- unmeasured: whether the keyboard stays in step when the page is changed through the right door while nothing is
  being formed. This is the largest open fact.

Standing: the page cannot be frozen, and patching it has rules the current editor does not follow. Whether following
them is enough is unmeasured.

### 9.4 A fast library (support 4)

- unmeasured: how long a structural act takes on her phone.
- Known and ticketed: a first catch-up's save is one transaction that holds the library's writer for minutes (VX-497,
  VM-184, confirmed, open). A structural key pressed then waits that long under any design where the library goes
  first. This is the real form of "waiting on sync".
- her phone (2026-11-24): a sync round's median was 43.6 s. That is the whole round, mostly the network. How long an
  ordinary round holds the writer is unmeasured (VM-232 splits the round).
- On the Mac, a faster machine, she sometimes feels the pause (§2.3).

### 9.5 Two more the Mac never needed

- **Marks on typed characters.** simulator: a typed character on iOS takes the look of the character before it and
  never a custom mark. reported (2021–22): a system replacement drops custom marks from what it replaces. So a page
  that carries its own block marks has to have them put back after every change. Whether a mark on a paragraph break
  survives every road is unmeasured.
- **Being able to test.** The simulator's keyboard asks before every key, so the doors that do not ask are reached
  only on a real phone. No test today types the way a real keyboard does. Each iOS release can change the answers.

### 9.6 What the iPhone does not take away

- One page with the system's own selection across paragraphs.
- Every change, by any door, reaches the text storage and is reported. simulator: the report's first notice carried
  exactly the changed characters on all 55 edits of a walk and on the replace door. Whether every door on her phone
  reports that way is unmeasured and expected.
- A plain typed key: asked first, exact, in its block (her phone).
- Return arrives through an instruction the editor already catches for list continuation
  (`MobileEditorTextView.insertText`).
- Typing inside one block as "accept every change, then read it" survived three reviews (the brief, §7).

### 9.7 The unknowns that decide the most

1. Does the keyboard stay in step when the page is changed through the text view's own calls, while nothing is being
   formed?
2. What does the grey prediction write when it appears, is accepted and is rejected, and does iOS say when it has
   settled?
3. What does the keyboard do after a key is declined and the edit is made a moment later?
4. Which doors on her phone, on iOS 27, change text without asking?
5. How long does a structural act take on her phone, alone and while sync is saving?
