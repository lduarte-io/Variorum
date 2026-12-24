# VX-1321 — the Dec 11 sitting: wave 1's handoffs, the tag design sitting, wave 2's kickoff

**STATUS: CLOSED 2026-12-13 at her word ("we're good to close out here"). Her read of three sets of words is the run VX-1329's.** A sitting, not a build: tickets, rulings and kickoff messages only. Worktree `~/dev/variorum-vx-1321`, branch `vx-1321-dec-11-sitting`.

## FOR A LATER READER

**What it was.** The author's sitting on the five wave 1 handoffs (the dec5 coordinator's, VX-1260, VX-1261, VX-1202, VX-1278), the design sitting for the tag fold and for what a tag's deletion does to what names it, and the composition and kickoff of wave 2. Nothing was built.

**What it settled.**

- **Wave 2 is one wave** (R-1321-1): the tag fold (VX-1186), Takes & Compare (VX-1170), Wings (VX-1086) and the lanes and tags polish round (VX-1232) together; the tag-delete build (VX-1323) when the fold has merged; the harness, part three (VX-1324) after the wave's first merge. Only the fold touches `Sync/`.
- **The tag design sitting: twelve rulings, R-1186-1 … R-1186-12**, in `notes/plans/vx-1186/design-sitting.md`. 1.7 waits for the fold and for the tag-delete build.
- **The bugs she meets in the app are in this wave** (R-1321-3): VX-1258 first in the polish round; VX-1293 and VX-953 in Takes & Compare.
- **The 90-day rule's behaviour stays; its two sentences are corrected** (R-1321-2; VX-1253).
- **The gate's written list exists:** `notes/KnownFlakes.md` (VX-1311), named in the three skills. A stage coordinator may add a line provisionally and mints a ticket when it does (R-1321-10); a kept red log lives in the main checkout's ignored evidence folder until its ticket closes.
- **Her answers to QUESTIONS #295 and #296** are their addenda, both entries answered in full.

**The handoff, with every kickoff message as pasted:** `notes/handoffs/vx-1321-handoff.md`.

**Open, all hers.** Her read of the words for VX-949, VX-1254 and VX-1253's four tool descriptions, which the run VX-1329 brings to her. `vx1233-evidence` stays until VX-1287 closes: it holds that failure's only log.

## SITTING RECORD (her words verbatim)

### The kickoff (2026-12-11)

Her ask: "i'd like for us to handle the handoffs from the last session and get wave 2 out. we're still focused on getting everything done for 1.7. I know that we have to go through the tag fold design sitting - we'll handle that in this session. I want you to give me your take on what we should do about all of the handoffs and the different issues that they raised. I don't really see why wave 2 & 3 have to be separate ? I don't see a sync effort that collides, but maybe I've missed that."

On the kickoff to come: "Once we're done, I'll have you kick off in new tmux shells all of the wave 2 orchestrators + a stage coordinator (should be dec11). i'll do fable 5.2 orchestrators, opus 5.5 builders & reviewers. once we know all of the final tickets that will be in there and such."

On the disk: "the disk seems low. do we need to clear that one folder that had a ton of things in it before? … the build caches should also be deleted."

On the coordinator's handoff: "I want the bugs found in it that i'll hit in the app fixed".

On the docs pass's handoff: "I'm not sure how to handle some of these issues (the 10 newest being at any time, not just after 90 days, is one of the bigger issues imo), but then also we do need to handle the testing / flakes / etc."

### Batch 1 (2026-12-11, in chat)

- **R-1321-1 — one wave.** "one wave - yes." Asked after the trace: only the tag fold touches `Sync/`; Wings' ticket says "No schema change (the choices are synced settings)"; the two waves had been cut for load and for one dependency — the polish round held three tag-delete tickets (VX-1277, VX-1294, VX-1295) that wait on the design sitting. Those three leave the polish round for the tag-delete build, whose home is decided at the end of the design sitting. `wave 2` now labels VX-1186, VX-1170, VX-1086 and VX-1232.
- **R-1321-2 — the 90-day rule: the behaviour stays, the sentences are fixed.** "90 dya behavior - fix the sentences for now." Told first what the code does (`Domain/SavepointPruning`): a take's ten newest quiet commits are kept at any age; every other quiet commit is removed once it is 90 days old; nothing younger than 90 days is ever removed; a ⌘S commit never is. So a take she stopped editing keeps its last ten, and a take she edits weekly keeps the last 90 days and no quiet commit older than that. OverallModel I5 and Settings' help line take the draft's wording ("A take's ten newest quiet commits are always kept; its older ones are removed once they are 90 days old."). On VX-1253.
- **R-1321-3 — the recommendations stand.** "I agree with your recommendations." As offered, each one:
  - VX-1258 (the lane "+" flash): fixed first in the polish round; the known-issue mark stays until the fix, which removes it. Raised to High.
  - VX-1293 (the find bar's lost keyboard): first batch of Takes & Compare.
  - VX-953 (the Takes landing jump): seated under Takes & Compare, relabelled a confirmed bug, the bisect first; whether the jump shows in the app is still unwatched.
  - VX-949 (the restore runbook's lost-Mac advice): fixed for 1.7; the words are hers and come to her as a before and after.
  - The Mac test run is not split into two processes for 1.7; VX-1266's cheaper levers come first.
  - A merge gate runs with the test app in front when she is away and in the background when she is at the Pro; one in-front run on main at the wave's end. *(Its clause for when she is at the Pro is replaced by R-1259-1: `notes/plans/fixes/vx-1259-release-17-ready.md`.)*
  - The written list of known flakes is written before the kickoff, with VX-499 and VX-1287; VX-953 is not on it.
  - VX-1315: `-collect-test-diagnostics never` for targeted runs, not for gates. VX-1316: after Takes & Compare merges. VX-1317: parked until the fold merges.
  - The coordinator's overnight calls stand (the phone leg accepted on the run's own line; the two phone waivers; the conditions for a known-issue mark; the two-host measurement's shape), and VX-1260's other three calls: the popover test runs in the background only; the unrun Fable review is dropped.
  - The harness's next run trails this wave: the coordinator starts it after the wave's first merge. It is not needed for 1.7.
  - VX-1309 and VX-1303 ride the docs residuals (VX-1300).
- **R-1321-4 — the Fable limit is not expected to bite.** "wave 1 only stopped because I told it to use fable implementers as well, since I was on the last day of my week. I don't think it'll be an issue this time."
- **The disk.** "i deleted the symbol cache, was at 33GB." Before that this session removed, at her word on build caches, VX-1151's leftover global build folder and the 26 per-run folders of 2026-12-05 (5.2 GiB), after checking that no kept build folder pointed into them. Kept: `vx1260-evidence` until VX-1258 and VX-1293 close; main's own build folders.

### The design sitting (2026-12-11 to 2026-12-13, by the question tool, three questions a round)

Its record is its own file, `notes/plans/vx-1186/design-sitting.md`: four rounds, R-1186-1 … R-1186-12, each her pick as offered or her own words, with what she said between the rounds. Between rounds 1 and 2: "it's now a new day - it's december 13th at 1am. I still want to move forward with what our plans were".

### The launch (2026-12-13, by the question tool)

- **R-1321-5 — "Start now, I'm away (Recommended)".** Asked with the two acts named — merging this sitting's notes-only PR (#74) so the new sessions read their records from main, and opening five windows in the Pro's `variorum` tmux session with their kickoff messages pasted (dec11 on Opus; vx-1186, vx-1170, vx-1086 and vx-1232 as Fable orchestrators with Opus implementers and reviewers) — and with what the messages say: she is away overnight, no session waits for her, each holds what needs her for the morning, and merge gates run with the test app in front. The option as she read it: "Merge #74 and start all five windows with the messages as written: an overnight run, nobody waits for you, gates run with the test app in front."

### What followed from the rulings (this session's acts, each from a ruling)

- VX-1322 filed at her word in round 2 ("maybe file a ticket for that"), then widened in her words and moved to Todo.
- The tag-delete umbrella VX-1323 minted at R-1186-12, with VX-1277, VX-1294 and VX-1295 moved under it and three members born from the rulings (VX-1326, VX-1327, VX-1328). VX-1325 (the past-folds heal) born under the fold's umbrella.
- The harness's next run minted as VX-1324 under VX-1216, from R-1321-3's agreed line that it trails the wave; thirteen small test tickets moved under it. Minted without a separate word from her: listed in the handoff for her to overrule.

### The closeout's lines

- Canon: no line changed. `Tools/canon-size`: 129,366 / 150,000. The three skills gained one pointer line each, naming `notes/KnownFlakes.md`.
- MOBILE PARITY: nothing mobile-visible; the tag-delete build owes the phone a line when it builds (R-1186-7).
- Rulings reconciled: every ruling here is a ticket, a line in a kickoff message, or the design sitting's record; none was built.

### After the closeout (2026-12-13, in chat; her words verbatim)

- **R-1321-6 — a run ticket for the docs pass's held words.** "yeah you can mint a ticket for an orchestrator to do the docs pass - I'm going to have a more extensive docs effort soon in any case." → VX-1329 (under VX-1202; holds VX-949, VX-1253, VX-1254; not started).
- **R-1321-7 — a ticket for a wiki.** "I'm going to paste you a bit of a chat I had with a different session because I want a ticket minted for switching many things over to a stargazing.tech wiki." → VX-1330, carrying her words from that chat and that session's shape as a proposal, nothing ruled. On the wording fix that session had offered for the wing-delete confirm: "that session didn't file it - you can go ahead and file it." → VX-1331, under the Wings umbrella (VX-1086), with what `deleteWing` does to the wing's Trash traced first; its sentence is a draft for her.
- **QUESTIONS #296 (b) and (f), answered.** She had not followed either as first worded: "i don't know what "place a file" its own subagent was refused means. i also don't know what its "before" line is about." Told in plain words, then: "that's fine for an orchestrator to save the file that its helper coudln't save. agree with the line you'd hold. the "before" is fine - it was more of an overall test speedup effort, not a huge issue." The line, as offered: it never becomes a way around a rule about what may be written or where.

- **R-1321-8 — VX-1331 goes to the Wings session, its wording provisional.** Asked whether to pass the ticket to the already-running Wings session with the draft sentence marked as needing her approval: "yes, pass that along. it can provisionally choose the wording and i'll review the wording before 1.7 is released, in the session that ereleases it." Pasted into the `vx-1086` window the same hour, with her words; the run lists the sentence in its handoff and on VX-1286.
- **R-1321-9 — VX-687 and VX-1287 do not gate 1.7.** Told they carried the `1.7` label with no run behind them: "also, these two ticket's shouldn't gate 1.7". Both labels removed; VX-687 stays on her final-look list, VX-1287 on the gate's written list.

- **R-1321-10 — the close, and one change to the flake list's rule.** Shown the three things written without her read (the known-flakes file's sentence that a line lands only at her word; the VX-1324 umbrella; the kickoffs' fence lines), the OverallModel §3 sentence the docs pass landed, and why `vx1233-evidence` stays (it holds the only log of VX-1287's one failure): "this is fine" (the OverallModel sentence), then "ok that's fine on everything that you've said - though I do think that coordinators can provisionally add to the test-flake list and that they just need to mint a ticket when they do, so it doesn't fall through the cracks but doesn't stall waiting on me. on the whole it's fine though, and we're good to close out here." `notes/KnownFlakes.md` says so now. That any other session proposes its line to the coordinator is this session's reading of "coordinators".

## Corrections to what the handoffs said

- The VX-1278 handoff's message for the design sitting says to start with the fold memo's choice between A, B, C and D. That choice is ruled: A, a fold pointer (R-1151-8, 2026-12-03), with the account's tag winning and the colour carried (R-1151-3). The sitting does not ask it again.
- The coordinator's handoff reads the wave's stop at the Fable limit as the orchestrators' own use; her account is R-1321-4.
