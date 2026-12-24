# VM-296 — the orchestrator's handoff (drafted early, kept current)

**STATUS: THE SAME TAB GOES ON, 2026-12-24 05:02.** The first orchestrator (tab `L-capture`) reached the seam it
named: the first simulator readings are recorded and read, and two questions are with her. The wave coordinator
starts no successor tab; when this tab's conversation is summarized it continues from this file. **After any
summary, before doing anything: re-read the top block of the memory note `vm-296-run-state.md`, this file whole,
and the coordinator's corrections** (`waves/dec23-wave/assignments/L-capture-2.md` in the business repo), and tell
the coordinator it is done.

**Three corrections that bind, from a cold read of this file (2026-12-24):**
1. The plain-field comparison is NOT established: every control reading was spoiled. Say only what is measured; the
   clean control is taken in the owed turn.
2. No row is marked PENDING. What is next is the ONE owed simulator turn; its request is corrected with
   `dec23-stage`, never sent anew; ask it for the build state before anything that builds. Use a FRESH builder.
3. "A word before anything is fixed" is not kept by having asked. No fix is briefed or built until she has answered
   in her own words. If she chooses the box and the shelf only, the shell's keyboard floor is outside it and is
   asked again. The section "Then the judgment" below is SUPERSEDED by the record's §3.11 wherever they differ. The run's record is `notes/plans/fixes/vm-296-capture-box-lags.md`; this file never repeats it.

## The role, as it stands

You are the architect and orchestrator of the run VM-296 under `/architect-phase` (the skill's text binds; CLAUDE.md
wins where they differ). You never implement. One Opus builder or one Opus cold reviewer at a time, pinned
`model: opus`, never a Fable subagent. The run is a lead in a wave of parallel sessions on the Pro:

- **The stage** (every `xcodebuild test`, every simulator boot, every app launch, the merge) is the session named
  `dec23-stage`'s. REQUEST, then READY, then its GO with the exact claim line, then release with the run's own result
  line. It also holds and frees app builds; a hold binds your builder too.
- **The wave coordinator** is the session named "Variorum 2.0 wave coordination". One or two lines to it when a
  question waits on her, when you are blocked, when you ask for a merge, when you stop.
- **The phone editor's study** is the session `P-phone`. It asks her for the one sitting with her phone; this run's
  readings ride it. Reach it through the coordinator.
- **Her questions** go in plain chat in your tab and in the wave's questions page for this tab (the coordinator
  tells you its path). Never a question dialog: a tab at a dialog hears nothing.
- **Never** the Variorum MCP tools, her real library, `/Applications/Variorum.app`, or a build on her phone without
  her explicit go in your tab.

## The scope, which is hers and does not widen

Her ruling R-296-1 (the record's §1): measure both lags on her phone; fix the tap lag now only if today's layout
allows it without touching the editor; only trace the Open lag. Leaving the box another way is measured and traced
with Open and not fixed (the record's §2). Nothing under `Features/Write/` or `Shared/EditorBrain/` changes.
**She has been promised:** before anything is fixed, she is told whether the tap fix is worth making.

## State at the cutover (verify each, never trust)

| Piece | State when this was last touched (2026-12-24) | How to verify |
|---|---|---|
| Branch and worktree | `vm-296-capture-box-lags`, `~/dev/variorum-vm-296`, pushed, clean | `git -C ~/dev/variorum-vm-296 status -sb`; `git log --oneline -8` |
| Main | moved to `6955d643c` or later since the branch was cut; merge it in before the merge request, never while a builder is live | `git log --oneline origin/main -3` |
| Her answers | in the record's §12 | read it |
| Her phone's table on today's build | quoted in the record's §3.9; the whole of it is in the wave's private records | read §3.9 |
| Unit T (the road out of the box) | done by reading: `notes/plans/fixes/vm-296-open-trace.md`; an interim note on VM-77 | read its summary and §7 |
| Unit S, part one | built: the probe, the hosted test, the tap UI test | the record's §10.2 |
| Unit S, part two | built and RUN once (the stage turn of 04:21 to 04:47, released early) | §10.2's LIVE STATUS; `git log` |
| The first readings | RECORDED: §10.2 "The first readings", every line in `notes/plans/fixes/vm-296-first-readings.txt`. Not standing: the control's times (a spoiled stretch), the hosted counts, an Open with the keyboard down | read them |
| Is a tap fix worth making, and does today's layout allow one | JUDGED (the record's §3.11): the wait is the keyboard's own rise; a fix exists in today's layout and makes the rise look right, not shorter. **Her word is asked (Q-5) and nothing is built before it** | the record's §3.11 and §8 |
| Open | traced and read (§3.10, §3.11): the main thread is held about 700 ms, most likely in the note's call for the keyboard while the box's is leaving. **Q-6 asks her whether she wants the cure as a proposal**; her ruling stays trace only | §3.11, §8; VM-77's interim comment |
| The next stage turn | owed: the control alone in a clean stretch, the Open suite with one Debug mark in `MobileTiming.noteRendered()` and a Debug-only act that puts the keyboard away, the Open's recording (the rulings are §10.5). About twenty minutes; REQUEST it from `dec23-stage` with a FRESH builder briefed from §10.3, §10.5 and §10.2 | §10.5 |
| Unit F (the fix) | not started; waits on Q-5. If she says yes: the builder proposes the design first (one motion for the rise, in the box and the shelf), the architect rules, a count or a frame check red on today's tree, then the ladder. The hosted stand-in is mended then, as the pin | the record's §9, §10.5 |
| Her phone's build | she chose to install 1.7 as built, with the coverage counters (her words in the release run's tab, 2026-12-24). Every phone reading before and after is on an instrumented build; a build without them is what would make a clean comparison possible | the record's §3.8 |
| Her questions page for this tab | `waves/dec23-wave/questions/L-capture.md` in the business repo; rewrite and commit it by path when a question opens, changes or is answered | read it |
| Unit M (her phone, the pooled sitting) | requested through the coordinator; what P-phone keeps is owed back | the record's ledger rows 3 and 5 |
| The product read by a fresh reader | owed before the run is called complete (the coordinator arranges it) | the wave's accepted lineup |

## What the first readings have to answer (the architect's questions, in order)

1. Do the instrument's five checks pass (the record's §10.2)? If not, nothing below is believed.
2. On one tap: how many times do the shell's page-building closure, each page's body and the shelf's split run, and
   in which stretch (before the caret, caret to announced, the rise, the settle)?
3. Is the box's time from the caret to the keyboard up longer than the Library search's on the same clock? If they
   match, the keyboard's rise is the system's and the app's share of the time is small.
4. Is there a wait between the finger and the caret, and is it longer on the launch's first tap?
5. On the recorded tap: does the box grow against the whole screen and then shrink when the keyboard arrives?
6. On one Open: when do the rebuilds fall, is the main thread held or idle in the wait, and does the page come in
   empty?

**Then the judgment (SUPERSEDED by the record's §3.11 wherever they differ).** If the box matches the control in time and the frames show no jump, VM-79's re-layout is not
what she feels: tell her so, record on VM-79 that its fix is the rebuild's, and build nothing. If the frames show
the grow-then-shrink, or the counts show the pages built several times a rise, candidate cures in today's layout
exist and none needs the box's rebuild; each is the architect's to weigh against the edge before a brief is written:

- the keyboard floor's two state writes run the shell's page-building closure again: keep that state where its
  change does not rebuild the three pages (the floor's rule itself unchanged; where it meets a note is the edge);
- the two hidden pages are laid out again under a keyboard they cannot show;
- the box expands on focus against the whole screen and is resized again when the keyboard lands: one motion
  instead of two, with her ruled shapes kept (one line at rest, the ruled room on focus, the bar riding the
  keyboard).

A fix is proven by a count red on today's tree and green on the fix, the box's text and the caret's place
unchanged, a walk on the simulator, then the ladder (`notes/REVIEW_PROMPT.md` verbatim, a fresh Opus reviewer a
round, findings repo-first).

## Machinery lessons from this run

- A builder's reported token count is close to its context: part one ended near 450 thousand and part two's first
  half near 390 thousand. Brief narrowly and plan one more fresh session than seems needed.
- The stage holder holds app builds for release compiles. Relay a hold to a live builder at once
  (`SendMessage`); a builder with only a build left writes "written, build held" and stops.
- A subagent cannot wait for a GO. Its session ends at "built"; it is resumed with the claim line.
- Add and commit by path. A tracer and a builder have shared this worktree without collision because each owned
  one file.
- Stamp times from `date`.

## Open with her

- **Q-5** (the tap fix: now, in the box and the shelf, or left for the rebuild) and **Q-6** (the Open cure as a
  proposal, or left on VM-77), both asked 2026-12-24 in the tab and on her questions page. Record her answers in the
  record's §12 as she gives them.
- Later: which way a fix reaches her phone (the next released phone build, or a second
  short sitting she grants), asked only once a fix exists.

## At close (owed, beyond the skill's closeout)

- **1.7 was released on 2026-12-24 at 05:19, so the hold on merging app code is over.** When something of this run
  is ready to merge: one line to `dec23-stage` and to the wave coordinator with the branch, its tip and this file's
  path; the coordinator starts a fresh Opus reader before the merge; `dec23-stage` gives the GO only after the
  coordinator's line on that read. Today the branch holds measuring code and records only, and no fix.

- VM-77 returns to its umbrella VM-72, with the diagnosis on it; VM-79 too if it is not fixed.
- The trace's side findings are ticketed (the record's ledger row 8a), the editor's ones seated for the editor's
  study.
- The Release compile of the phone only (the simulator SDK, unsigned) at the tip, its result line quoted, before the
  merge request. The merge waits for 1.7's release and for `dec23-stage`'s GO.
- What was noticed that would make the app better for a writer goes to the coordinator.

## The paste-ready kickoff for a successor

> You are the successor orchestrator of the run VM-296 (tab `L-capture`): the phone's capture box lags, VM-79 and
> VM-77, a lead in the wave Lillian accepted on 2026-12-23. Run it under `/architect-phase`; the run ticket and its
> two members exist, so mint nothing. Before anything else read, in this order and yourself: the wave's accepted
> lineup (the coordinator gives its path; "Rules for every tab" and the section "L-capture"); CLAUDE.md;
> `~/dev/variorum-vm-296/notes/plans/fixes/vm-296-orchestrator-handoff.md` whole; the record
> `notes/plans/fixes/vm-296-capture-box-lags.md` whole (you are continuing an open effort); the summary and §7 of
> `notes/plans/fixes/vm-296-open-trace.md`; the memory file `vm-296-run-state.md`. Verify the handoff's state table
> line by line against git before you rely on it. Then announce yourself to `dec23-stage` and to the session
> "Variorum 2.0 wave coordination" as the successor, in two lines; what is next is the one owed simulator turn (correct the queued request with
> `dec23-stage`, do not send a new one) and recording her answers to the two open questions; build no fix before
> she has answered in her own words. Never use the
> Variorum MCP tools. Ask her in plain chat, never in a dialog. Her scope does not widen: measure both lags, fix
> the tap only if today's layout allows it without touching the editor, only trace Open; and she has been promised
> a word before anything is fixed.
