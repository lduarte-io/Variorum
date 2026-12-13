# VX-1086 — THE FINAL PASS record (round 2's fixes and the closeout comment pass)

**NOT DONE (first line, kept current):** no hosted suite runs here — m2-2's Mac pin is compiled and OWED to the merge gate's window with its one revert (§OWED); no walk, no capture, no screen act; no canon, QUESTIONS, plan-file or ladder-file line is touched; `Core/Views/BookRowMenu.swift` and `Features/BookView/BookSettingsSheet.swift`'s "Home first" comments are NOT touched (VX-1232's this wave). Builds and tests wait for QUIET OFF.

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by `notes/plans/vx-1086-execution-plan.md` §10 "ROUND 2 … The dispositions" and "THE FINAL PASS". Worktree `~/dev/variorum-vx-1086`, branch `vx-1086-wings`, from `86867be3b`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon (the comment rule, VX-1141, above all); the plan's §6 and §10 (round 1's and round 2's dispositions, the round-1 fix session's close, THE FINAL PASS); `notes/plans/vx-1086-ladder-r2-opus.md` whole; `notes/plans/vx-1086/round-1-fixes-record.md` whole (n2-2's subject); `notes/SessionResiliencyProtocol.md`'s implementer protocol.

## LIVE STATUS

| # | Row | Status |
|---|---|---|
| 0 | This record | DONE (`4f1467bb4`) |
| 1 | m2-2 — the pin (hosted, Mac; no headless arm: `LibraryCatalogModel` is the app target's, so nothing of it runs under `swift test`) | DONE (`f04398cde`, committed BEFORE the fix) — `AllWingsLibraryTests.theStandingWingsRowsSuggestItsLiveTags`: All wings listed, Home's `essays` renamed to `essay` through `renameTag` (Settings ▸ Tags' road, not a row act); Home's row must suggest `essay` (the old tree: the held `essays`), Studio's row its own `drafts`, the bulk Tag menu `drafts`·`essay` (the old tree: `drafts`·`essays`); then the cross-wing follow to Studio with a Studio tag made outside a row act: Studio's row reads live (`drafts`·`sketches`; the old tree: `drafts`), Home's row is never handed Studio's vocabulary. Its one revert is in the suite header and §OWED. Compiles: PENDING QUIET OFF |
| 2 | m2-2 — the fix | DONE (`f1de5c55b`) — `LibraryCatalogModel.vocabulary(ofWing:standing:)`: the wing she stands in (`session.wing.currentID`) reads `standing`, the window's live vocabulary; another wing reads the span's held read. `suggestedTags` and `bulkTagOffers` both read it, so ONE revert line turns both arms red. Each caller keeps its old fallback for a wing absent from the held reads (the row: `standing`; the bulk menu: none) — other wings' rows are byte-for-byte as before |
| 3 | n2-1 — three comments name the re-ask's key as `wingKey` | DONE (`703b959ba`) — `WingsModel.cycleInPlace` and `LibraryCatalogModel.showAllWings()` name `LibraryCatalogView.listingKey`; `wingKey`'s doc says it keys the remembered place and a one-wing listing's re-ask. `cycleInPlace`'s doc also loses its run/batch ids and two of its three pointers (the comment rule; the block was this effort's) |
| 4 | n2-2 — the round-1 fix record's first line and its "this commit" rows | DONE (this commit) — the first line keeps its first, fullest sentence; rows 9 and 10 cite `21a39f9b1` (m-5 and m-6 landed together), row 11's n-3 `9b893f876`, row 12 `fdb6b4d47` with `bcfc7d1cc` (the queue, OWED list, provisionals) and `ffa72c0eb` (the Mac compile). The reviewer's list paired row 10 with `9b893f876`; `git show --stat` puts m-6's eleven files in `21a39f9b1` and n-3 in `9b893f876`, so the SHAs follow `git log` |
| 5 | The final comment pass over every file this effort touched; the "Home first" grep | NOT-STARTED |
| 6 | Close: the touched core suites, Mac `build-for-testing` | NOT-STARTED — PENDING QUIET OFF |
