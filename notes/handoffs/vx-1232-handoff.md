# VX-1232 — handoff (lanes and tags polish, round 2)

**Written 2026-12-14 at the gate, with the merge still open: both whole-Mac gate runs ended in the test host's own crash (VX-1363, not this branch — the gate section below quotes the runs), so the PR waits for that fix and one passing run. Everything else is done and recorded.** The run record is `notes/plans/vx-1232-execution-plan.md` (FOR A LATER READER at its top); the test-evidence ledger is `notes/plans/vx-1232/orchestrator-cutover.md`.

## YOUR CHECKLIST

1. **Nothing to wave through.** The merge is blocked on VX-1363 (vx-1324 is on it); when its cure lands, one passing gate merges this branch — dec11 sequences it. Your find-bar "yes" was never needed: the mark recorded fine in both runs.
2. **Your hands-on rows are VX-1286's comment** (the lane "+", the drop lines, the cross-window refusal, the end zones, the palette ring, the two sheets, the empty book's line, the two walk questions). Try them on the Debug app after the merge.
3. **Your calls, bundled:** `notes/QUESTIONS.md` #299 — this run's provisionals in plain sentences (the one real choice: **P-1232-B4-4**, a cross-window drop refuses as built, or works lit in every window). The lane-door steering memo's three questions: `notes/plans/vx-1232/memo-lane-door-steering.md` (VX-1183 stays open for your ruling).
4. **VX-1270 (the lane-drag "stutter") is Needs Lillian:** measured at 0.49–0.55 s per move at low load, not reproduced as a second; the numbers, recordings and what to try with your hand are on the ticket and in HER BUNDLE.
5. **VX-1335** (the fold's lanes-section sentence): executed here as second merger (both colour halves); the remainder is VX-1323 batch 4's, on that ticket — its close is dec11's or your morning call.

## THE GATE (quoted; never called green)

- **Run 1 (00:12–01:05, `vx1232-b4g2`, tip `5e9f07964`):** the test host crashed 00:58:36 — `AG::data::table::grow_region` ("exhausted data space"), the tour-card test a bystander (solo "✔ 8 tests in 1 suite passed" ×3). The restarted segment's own line: "✘ 999 tests in 169 suites failed after 364.586 with 1 issue". `assert-tests-ran`: 7,071 executed, VERDICT HOST CRASH. `realizationCostStaysFlatAsTheReadingGrows` missed its bound by 2.4% (288.668 ms vs 282.004) and passed alone right after.
- **Run 2 (01:52–02:41, same tree):** the same crash at 02:34:38 — the `.ips` carries `AG::data::table::grow_region`/`alloc_page`; the bystander this time `aSwitchInPlaceReloadsTheMountedTimeline` (VX-1188's suite). The restarted segment's own line: "✘ Test run with 1035 tests in 177 suites failed after 380.494 seconds with 1 issue." `assert-tests-ran`: "executed 7071 (passed 7064, failed 2, expected failures 5) - skipped 34 … VERDICT: HOST CRASH (3)" — the only two failures are the crashed test and the close suite's no-hold complaint (the restart's consequence). `realizationCost` passed; the find-bar mark recorded as an Expected Failure both runs.
- **The read (dec11's, agreed):** two crashes at the same table, ~42–46 min in, a different bystander each time, every suite of this branch green before each — the cumulative ceiling, not this diff. The memory legs showed main's and this branch's products climbing alike (peaks 935 vs 1,212 MB; the biggest keepers pre-existing suites). The cure is VX-1363 (High, vx-1324's). Evidence: `App/Variorum/DerivedData/vx-1232-evidence/` (both `.ips`, both xcresults, logs, the memory legs) — stays until VX-1363 closes.
- **Core whole, headless, width 24, at the tip:** "━ 4736 tests in 664 suites passed after 191.283 seconds with 15 known issues."
- Every batch window's own line (red-on-old pins name-by-name, fixed-green legs) is in the cutover record's ledger.

## WHAT SHIPPED (by member)

- **VX-1258 · VX-1229** — the Outline's insert-proof row identity (A-1232-2): the lane "+" flash is gone (the look: the old app emptied the page 2 presses of 3, the fixed app 0 of 4; the walk later: 0 flashes in both voices), the known-issue mark removed from the test and from `notes/KnownFlakes.md` (VX-1293's half kept), the expand re-mounts gone with it.
- **VX-1228 · VX-1230 · VX-1276** — one rule for where a book drag's line stands (`BookDropLine`): the landing slot, nothing over a no-op or in a frozen book, the chapter whole in a stamp order, lane heading + rows' outline in List, the end zones, declared drag types ending the raw-payload hazard (our half; the app-wide remainder is VX-1336), cross-window drops refused (P-1232-B4-4, yours). The sweep walked all 38 drags; other efforts' and nobody's surfaces were written down, not edited (the filed tickets below).
- **VX-1274 · VX-1275** — the lanes reorder as real rows with the insertion line in Gathering Settings, and New Gathering lists its lanes as reorderable rows (P-1232-B3-1).
- **VX-1225** — the inline tag field's match list lifts above the page (both sites, the trait probe's evidence).
- **VX-1271 · VX-1269 · VX-1272 · VX-1273 · VX-1185 · VX-1196 · VX-1231** — the small ones: the lane menu on its title only; "Created ↑ ▾" for the gathering's fallback order; the empty book's line in the controls' foot band (first mint moves nothing); the first heading's 32-pt gap; the Settings rings in the voice's accent; the Mac's own plain sentence for an unworded failure (the remainder is VX-1362); the comment-only id cleanup.
- **VX-1183** — the steering memo only, as ruled (A-1232-4); open for you.
- **Canon:** SurfaceContracts' Bookcase-and-books lines changed in place (the drop-line rule bullet, the sheets, the order name, the menu, the spacing); the dated entry in `notes/AppSpecRecord.md`; QUESTIONS #299; the finals-ledger row.

## TICKETS FILED (also the run's very last message)

Tickets filed:
- [ ] VX-1363 (High, Bug · Test-only, In Progress — vx-1324's): the test host runs out of AttributeGraph table space late in a whole-Mac run; both of this run's gates crashed on it.
- [ ] VX-1336 (High, Bug, Todo): a dragged row's plain-text payload can land as a raw id in a note's text (the declared-token pattern to copy is named on the ticket).
- [ ] VX-1361 (Medium, Umbrella, Todo): VX-1232 residuals — the drags and doors the sweep wrote down (holds the eight below and VX-1362).
- [ ] VX-1362 (Medium, Bug · Wording, Todo): no raw error on any Mac face — the shared table's last resort, the view models' describing-writers, the copy list's tail (VX-1196's remainder; every site named on the ticket).
- [ ] VX-1337 (Medium, Bug, Backlog): sidebar drops act with no light and no sheet — any string imports a note, a book row takes a membership silently.
- [ ] VX-1338 (Medium, Bug, Backlog): the "Imported 1 note." foot receipt never fades.
- [ ] VX-1339 (Medium, Bug, Backlog): a drag hover over another window can redraw its note as an empty Untitled page and flip its mode row (stills kept while open).
- [ ] VX-1357 (Medium, Bug, Backlog): Bookcase drops act without lighting; a file on a book row shows the raw refusal string.
- [ ] VX-1358 (Medium, Bug, Backlog): Snippets' dashed zone takes a file, does nothing, says nothing.
- [ ] VX-1348 (Low, Bug · Suspected, Backlog): quick entry filed with only tag tokens empties the box, mints nothing and says nothing.
- [ ] VX-1359 (Low, Bug, Backlog): the Canvas unplace drag draws nothing (Debug-only surface).
- [ ] VX-1356 (Low, Wording, Backlog — under VX-1340): six MCP files still say "switcher order" after her-order wings; the grant pickers share list_wings' Home-first order.

## THE REST OF THE RITUAL

- **Riders not taken (A-1232-6 — your message fixed the roster):** the open Books-area Low/Mediums outside it stayed untouched — VX-1223 (the ghost book pane after ⌥⌘Z), VX-1198, VX-1218, VX-1204 (the VX-1212 cluster), VX-1211; VX-238 stays Parked; VX-1355 and VX-1344 are the fold's and Wings' residuals.
- **MOBILE PARITY: nothing mobile-visible.** `App/Variorum/Shared/` and `VariorumMobile/` are untouched vs main; the one core-package file changed (`Domain/GatheringMint.swift`) is comments-only.
- **Canon size at the closeout:** 131,875 of 150,000 — headroom 18,125 (`Tools/canon-size`).
- **Rulings reconciled** (A-1232-1…18, R-B4P2-1 re-read against what shipped at the gate): every "every/everywhere" claim shipped or has its named seat; the remainders already ticketed — VX-1336 (the app-wide payload half), VX-1362 (VX-1196's other faces); A-1232-10's two accepted limits stand as recorded (the n-th-heading id re-keys in one rare shape; tag-path headings reachable by no door of today's app).
- **Incident, said plainly (I-1232-1):** batch 3's look driver posted ~14 s of real pointer events with no stage claim into Takes & Compare's running test window (2026-12-13 08:04); reported to dec11 at once with times and points; THE LOOK's rules now forbid any pointer/key tool outside a held claim, stubbed or not.
- **Process calls of mine for you to overrule (A-1232-12, A-1232-9):** a batch's look ran beside the next batch's implementer (never beside a build); looks were driven by a fresh session and read frame-by-frame by the orchestrator.
- **The PR, ready for the passing gate:** title `VX-1232: lanes and tags polish, round 2`, bare description, MERGE COMMIT only; the ask goes through dec11; main's notes-only tip (`41356184a`) is taken in just before the merge with no re-test (dec11's ruling). After the merge: members closed (VX-1270 stays Needs Lillian, VX-1183 to Needs Lillian, VX-1286 stays open), branches `vx-1232-lanes-tags-polish-2` + `vx-1232-comment-pass` deleted, the worktrees and the b4g2/mainref2 trees removed; the evidence folder and ticket-cited screens stay.
