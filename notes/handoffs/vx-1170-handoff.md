# VX-1170 — Takes & Compare follow-ups: the handoff

**STATUS: DRAFT — the gate lines read [GATE PENDING] until the combined gate's results land; everything else is final.**
Run: 2026-12-13/14, overnight at your word, finished in your morning at "let's just get takes and compare to finish". Branch `vx-1170-takes-compare-follow-ups` · the record `notes/plans/vx-1170-takes-compare-follow-ups.md` (LIVE STATUS, A-1170-1…35, P-1170-1…6, R-1170-1, F-1170-1…17 + F-W-1…4, HER BUNDLE) · unit records and the ladder under `notes/plans/vx-1170/`.

## YOUR CHECKLIST

**Three tickets wait on you in "Needs Lillian", each with its choices in a comment:**
- [ ] **VX-1293 (heads the list).** Your find-bar bug, the full story: the forced misroute into a read pane is FIXED and pinned (every known-issue mark off). The walk then found typing right after ⌘F could land in your LIVE take; the cure (the bar holds keys typed after ⌘F and types them into its field) is BUILT, ladder-reviewed (rounds 3–4), and re-walked: **19 of 20, the accent lost** — every word reached the field, nothing in your note, nothing lost; a dead-key accent typed in the first ~200 ms comes out plain (3 of 3; the trace spec is on the ticket). CONFIRM or REVERSE the cure, plus P-1170-6's edges (where held keys land when your click ends the hold / the bound runs out: the find query, never your text).
- [ ] **VX-787.** Your Compare-toggle flicker's remainder: the routine two-pass rebuild is cured; in 2 of 7 runs one committed pass showed re-made panes at the seed for 4–5 ms. The 120 Hz clip of 24 toggles shows ZERO visible frames (`.walkshots-vx1170-screens/a1-toggle20.mov`, gitignored — say if it should outlive the worktree). Accept (~one rare invisible frame) or order the probe-v3 trace (spec on the ticket).
- [ ] **VX-789.** The double-press guard works as ruled (one mint per in-flight pair, pinned) — but a mint lasts tens of ms and a human double-press is 100–300 ms, so the header still makes two notes at your pace. (a) a hold at the system double-click interval · (b) recommended against · (c) keep as ruled, each press an act.

**Provisionals to confirm or reverse (QUESTIONS entries land at the merge; the bundle carries each):**
- [ ] P-1170-2 — the margin rail never glides at a note's FIRST showing (this is VX-953's fix; your R-982-8 glide is untouched on notes already showing).
- [ ] P-1170-1 — the Takes board draws the bare page until its projection arrives (no empty-state flash; VX-792's fix).
- [ ] P-1170-3/-6 — the find bar's re-ask + the key hold (above).
- [ ] P-1170-4 — VX-1351/VX-1352 were seated into the run on your drop-line rule (both fixed, pinned).
- [ ] P-1170-5 — a second "make outline note" press mid-mint is absorbed silently (the alternative is one flip: the in-flight refusal).
- [ ] C-U6-1 — "That take is empty" could say "blank" (held: the twin sentence is in `Shared/`, which brings the phone suites into a gate).
- [ ] The offered `take_to_block` catalog sentence ("A take with no words (empty, or only spaces and line breaks)…" — the current one is not false, just narrower).

**Your own hands (added to VX-1286):**
- [ ] Takes on a margin-grid note with fans open: the article at its place at once, no sideways slide; a fan open/close still glides as you ruled.
- [ ] Open `show ▾` with the saved "walk lens" (the popover refuses synthetic presses).
- [ ] A two-grapheme callout glyph on the Takes board, via your store's phone door (unstageable on the dev store without a custody road, which was refused).

**Also yours:** VX-784 stays open (the ride-through fix was withdrawn on measurement — the full trace is on the ticket; option (c), no reveal at all, reverses R-18l-13 and is yours, QUESTIONS #158). VX-794 stays unbuilt for your taste call (unit 4's before/after numbers are in its record). The rider offer (A-1170-7, nothing built): VX-1205, VX-1217, VX-1220, VX-242, VX-315, VX-700, VX-1306, VX-327, VX-702. The archive clone fed ONE old-tree build during VX-953's bisect (A-1170-11's guards held; nothing written to it) — say if you'd rather it never feed a build.

## WHAT SHIPPED (members, each pin-before-fix, red-on-old by named revert)

VX-953 (the first-showing glide — the bisect named `bbf867206`; the Debug look answered your question: the quarter-second jump did NOT show in the app, a ~130-pt sideways slide did and is gone) · VX-1293's forced shape + the key hold (above) · VX-788 (the premise REVERSED by a natural-cycle probe — no wrong-height commit exists; the real costs fixed: write-during-update 305→0/48→0/920→8, and the reframed no-fabricated-height guard with `PaneHeightMemory`, re-keyed per-identity after the ladder's eviction find) · VX-787's two-pass (cured; the seed residue is your question above) · VX-792 (the bare page) · VX-786 (stale fan pages) · VX-783 (one grapheme) · VX-789's in-flight guard (the scope question above) · VX-791's board share (the pane component's deliberate in-update publish is the successor ticket, with D791's measured numbers) · VX-651 (already fixed by VX-739 — now guard-pinned; the receipt nit fixed) · VX-650 (the Trash clause) · VX-1194 (whitespace-blank, one home, the wire inheriting) · VX-1351/VX-1352 (the drop lines). WITHDRAWN HONESTLY: VX-784's one-line fix (the discrimination read fix-caused; your R-1170-1 endorsed the road). CLOSED NOT-A-BUG: VX-1349 (measured: the probe read the band's top edge where `.foot` rests below-page blocks).

## THE TESTS — what to review (your ask at the compaction)

The per-member detail — every pin's approach, each red-on-old's named revert, the two staging iterations on the click pin, the discrimination tables, the withdrawn fix's story — is in `notes/plans/vx-1170/orchestrator-cutover.md` §THE TESTS (units 1–6) and the ladder record `notes/plans/vx-1170/ladder.md` (rounds 1–4: the height-memory eviction find with its two-sided pins; the replay-burst MAJOR with its measured `currentEvent` fact; the board stall pin REMOVED as hollow-by-staging with MINOR-3 standing on two-sided rig pins). The walk: 24 rows passed in both voices (`acceptance-walk.md`); the re-walk's 19-of-20 above. Known-flake discipline held all night: nothing was called green that wasn't; the one mark that remains anywhere is the old `ringHoldsIt` (QUESTIONS #157 (7)).

## THE GATE [GATE PENDING]

One shared whole run at your "yes" — this branch + #83 + the wave's last run on main, on the measured-exact union tree `d3dc6d248` (this tip `f56b1daa1` · #83 `78c121df6`). Core whole at this tip, both runs green: "✔ Test run with 945 tests in 164 suites passed after 38.350 seconds." (MCP) · "━ Test run with 4814 tests in 675 suites passed after 153.290 seconds with 15 known issues." (the standing set: VX-1334's 8, the Castle pair's 5, VX-1187's 2). [GATE PENDING: the whole-Mac line + the graph-table line + the reask-revert leg's reading + the LRU leg + CapabilityRegistry/ShellChrome + TagColorEscape, each quoting the run's own line.]

## TICKETS FILED (again as the session's last message, per your rule)

Tickets filed:
- [ ] VX-1351 (Medium, Bug, fixed in this run): Lenses' grip lit a drop line at its own slot.
- [ ] VX-1352 (Medium, Bug, fixed in this run): Compare drew a landing line where the drop refuses.
- [ ] VX-1353 (Low, Bug, Todo, yours): the slot-height bar's double-click restore needs two.
- [ ] VX-1354 (Low, Bug, Todo, yours): the grips' plain-text drag payload (the second-window drop noted on it).
- [ ] VX-1360 (Low, Bug, Todo): the article restore's missing way back (the two-window road added).
- [ ] VX-1376 (Medium, Bug, Todo): a deep-scrolled stack board goes blank at its end (identical on main; the clip kept).
- [x] VX-1349 (Medium, Bug, Canceled on measurement).
- [ ] [MINT AT CLOSE] the A-1170-27 successor (Low, Debt, Editor): the pane's in-update publish, D791's numbers, the height memory's home.
- [ ] [TRIAGE] the seven shared files' older comment markers (~820 lines; VX-1141-tier-2-sized).
- Reopened: VX-1018 (the MCP transport hang's second sighting; no third all night).

## MOBILE PARITY: [verify at close — expected "nothing mobile-visible"; no `App/Variorum/Shared/` file in the run's diff]

## Pointers
The plan (the ONE record) · `orchestrator-cutover.md` (the mid-run cutover, §THE TESTS) · `ladder.md` · `acceptance-walk.md` · `gate.md` · `state-switch-windows.md` (for vx-1324's VX-1363: no suite-level suspect; the builds-not-suites lead) · `closeout-drafts.md` (every closeout text, pre-drafted). Evidence log rules are in the plan's "Kept for this run" + closeout-drafts §7.
