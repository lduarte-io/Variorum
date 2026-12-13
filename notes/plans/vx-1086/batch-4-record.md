# VX-1086 — BATCH 4 record: Starred across wings (VX-1087), with the riders VX-1331, WK-1 · WK-2, H-2 and `versionPeerSplit`'s order

**NOT DONE (first line, kept current):** nothing is built yet; QUIET is in effect (no build or test has run). No hosted suite will run in this session (the orchestrator's window), no walk, no capture, no screen act; no canon, QUESTIONS or plan-file line is touched (the close's).

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by `notes/plans/vx-1086-execution-plan.md` §2, §3, §6, §7 and §9 BATCH 4 (with §9's "BATCH 2's HOSTED WINDOW" and "BATCH 2's WALK" for H-2, WK-1 and WK-2). Worktree `~/dev/variorum-vx-1086`, branch `vx-1086-wings`, from `71fc7e7d8`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon; the plan's §2 (the VX-1331 rider's paragraph included), §3 (P-1086-A-4, A-9, A-11), §6, §7, §9 BATCH 4, BATCH 2's hosted window and walk; batch 2's and batch 3's records whole; SurfaceContracts — The app ("The Open list and Starred", the confirmation-consistency principle) and the wing switcher's line of The Bookcase and books; the design record §4b W-4 and §4d W-4′; mockup frame 6 (its HTML, read as text); `notes/SessionResiliencyProtocol.md`.

## LIVE STATUS

| # | Piece | Status |
|---|---|---|
| 0 | This record | DONE (this commit) |
| 1 | Core: the rule (`WingChoices.showsStar`), each starred item's effective wing (`StarredItem.wingID`), the one read (`Queries.sidebarStarred`) + its pins (`StarredAcrossWingsTests`) | WRITTEN (this commit) — NOT YET COMPILED (QUIET); its run PENDING |
| 2 | The model (`StarsModel` reads the across-wings list standing in her wing) and the face (another wing's ★ in its colour, "in ‹wing›" on hover and VoiceOver); the hide-starred neighbour; hosted pins (`StarredAcrossWingsModelTests`) | WRITTEN (this commit) — NOT YET COMPILED (QUIET); hosted pins OWED |
| 3 | Rider VX-1331 — the Delete Wing confirm's Trash sentence (P-1086-A-11's words) + its pin (`WingSwitcherTests.theDeleteConfirmSaysWhatBecomesOfTheWingsTrash`) | WRITTEN (this commit) — NOT YET COMPILED (QUIET); hosted pin OWED |
| 4 | Rider — `Queries.versionPeerSplit` in her order + its red-on-old core pin (`VersionPeerWingOrderTests`) | IN-PROGRESS — the PIN is committed ahead of the fix (this commit); at QUIET OFF: run it red on this tree, then the fix (sort `otherWings` by `WingOrder.orderedIDs` over the wings' positions and `wingChoices.homePosition`), then green |
| 5 | Rider H-2 — the dot pin's bitmap read | NOT-STARTED |
| 6 | Rider WK-1 — a card's doors keep their words; the name yields + its geometry pin (`WingsPaneCardTests.aLongNameYieldsAndTheCardsDoorsKeepTheirWidthsInBothVoices`) | WRITTEN (this commit) — NOT YET COMPILED (QUIET); hosted pin and its single revert OWED |
| 7 | Rider WK-2 — a refusal born in the pane speaks on the pane's line only + its pins (`WingsPaneCardTests.aCardsRefusalIsSaidOnThePanesLineAndNotInTheMainWindow`) | WRITTEN (this commit) — NOT YET COMPILED (QUIET); hosted pin and its single revert OWED |
| 8 | Close: core suites, core whole, Mac `build-for-testing`, phone build, OWED list, walk rows | NOT-STARTED |
