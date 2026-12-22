# VX-1170 — ladder round 5, SCOPED to unit 8 (the reviewer's findings)

**Scope.** `git diff 1a5fc22b6..d660c3548 -- . ':!notes'` (four files, ten changed lines), the plan's section THE CLOSING SESSION, and `unit-8-source-pins.md`. **The diff touches the editor seam** (`Surface/PaneSurface.swift`): `notes/TEXTKIT2_NOTES.md` was read in full before the diff. Nothing under `Sources/`, `Sync/`, custody, a schema or a default's meaning changed, so SyncSpec, CastleRules and MCPSpec were not needed.

**What I ran.** Headless only: the publish-door walk's own helper, compiled outside the tree and run over five versions of `PaneSurface.swift`; the other two pins' rules and both mutants re-derived in memory over the sources. No hosted run, no build in the worktree. Every green here is a source read. While I read, `dbfe21aac` recorded the hosted leg in the plan ("115 tests in 8 suites passed … with 1 known issue"); it agrees with these reads, and I did not open its evidence folder.

**Verdict.** 0 BLOCKER · 0 MAJOR · 1 MINOR · 4 NIT. No finding asks for a change to product behaviour, and none is bug-class, so none has a red-on-old pin (said per finding). MINOR 1 is a false statement in this effort's own record; it is notes-only. NITs 2 to 5 each edit a file the built product compiles.

## Findings

**[MINOR 1]** · `notes/plans/vx-1170-takes-compare-follow-ups.md`, F-1170-18, "Why no window met them" · **The stated cause is false for the first red, and it hides the real one.**
- The sentence says each red "is a suite TYPE no targeted leg of this run named (the first sits in `PaneSurfaceTests.swift` beside the pane suites the legs did name)".
- Evidence: unit 4's PANE leg named `PanePublishDoorTests` by type (`unit-4-pane-guard.md:262`; `probes/u4-window.zsh.txt:10`; `state-switch-windows.md:167`) and ran it green: "✔ Test run with 60 tests in 9 suites passed" (`unit-4-pane-guard.md:400`), in the window 21:03:50 to 21:17:10 on 2026-12-13, on the product of `5af9b1af3`.
- The walk's own helper over `5af9b1af3`'s source reads `height` 1 write, 1 inside the door: that green was real.
- Both locals arrived in `44d313e57`, committed 22:06:59 the same night, in the same file. No later window script in `probes/` names `PanePublishDoorTests` (u4t, u5, u7, lr1, fw3, r3f, w-nat: none), so the suite was not run again until the rehearsal.
- So the real cause of the first red is that a seam file was rebuilt after its suites' leg and the leg was not re-run. The sentence is right for the second and third reds: no leg named those two types.
- Beside it: `unit-4-pane-guard.md:161` says of the rebuilt guard that "the publish-door walk's rule holds". The rule did hold (no binding is written outside the door), but the walk itself was red at that commit.
- Fix: correct the sentence in place before the closeout carries it into FOR A LATER READER or `AppSpecRecord.md`. Notes only; no pin applies.

**[NIT 2]** · `VariorumTests/TutorialCurrencyTests.swift:640` · **The new string pins a Swift expression as well as the words, so the false red this unit repaired will recur.**
- The test's doc says it exists "so a rename turns the lesson RED". Red 3 came from unit 5 changing only the interpolated expression, with no word renamed. The new string holds the new expression, `\(Self.styleName(headerFanStyle))`, in the same way.
- Evidence (in memory): renaming `headerFanStyle` at the call, with every word unchanged, turns this pin red. The shorter string `VoicedMenu(tokens: tokens, label: "style: \(` stays green there, and is still red under mutant M2 (`style:` to `look:`).
- Fix, at the next touch: stop the string at `label: \"style: \\(`. The neighbouring test in the same file already reads the panel that way (`label: \"style:`). No red-on-old pin is possible: this is the pin.

**[NIT 3]** · `VariorumTests/PaneSurfaceTests.swift`, `PaneSurfaceSource.assignmentCount`'s doc and `theWalkCountsEveryFormOfWritingToABinding()` · **The walk counts a local declaration as a binding write, and nothing says so.**
- The doc has a section on what the walk does not see, but not on what it over-counts. The fixture holds `let other = height` and no `let height = …`. The failure message calls every hit a "write".
- Evidence: the helper returns 1 for `let height = 13`. Unit 8's answer was a naming rule for the whole struct (no local may take a binding's name), and that rule stands only in the run's notes. The first trace of this red also stopped one local short (A-1170-37).
- Fix, at the next touch of that file: one sentence in the doc's limits, and one fixture line with its count raised to 8. A-1170-36 keeps the pin unedited in this unit, so this is for later.

**[NIT 4]** · `Features/Takes/TakesViewModel.swift:2602-2614` · **Two of the four doors are one body written twice.**
- `setReceipt(m)` is exactly `setReceipt(m, whileStanding: [])`: the same two resets and the same slot write, and `adopt` ignores an empty set (`:575`). The reset pair is now written out four times. A later door that writes the slot without it would leave the previous receipt's blocks armed, and their leaving would clear an unrelated line.
- Delegating would return the slot to three writers. The count cannot tell a door from a bypass: in memory, one door losing its write while a bare write is added elsewhere still reads 4. That limit is older than this unit.
- Fix: optional, at the next touch (with the pin back at three). Behaviour is identical either way, so no pin can prove it. A-1170-36's count of four is correct for the code as built.

**[NIT 5]** · `Features/Takes/TakesViewModel.swift:193-195` and `VariorumTests/StatusSeamVocabularyTests.swift:119-120` · **The comment sentence this unit corrected still carries a false count.**
- It says "this file is 2,600 lines, so 66 call sites wrote the slot directly". The file is 3,860 lines. CLAUDE.md's comment rule bars counts no pin derives and history of deleted code.
- Older than this unit, which changed only "the three doors" there, as ruled. Fix: cut both figures at the next touch. No pin applies.

## Clean bill (checked myself)

- **The door rule holds.** `publishRememberedHeight` (`PaneSurface.swift:2257-2265`) reaches only `PanePublisher.publishRemembered` (`:231-233`), one call of `writeHeight`. That closure is set only in `init` (`:213`) and dropped in `invalidate()` (`:248`). The app builds a publisher in one place (`:2130`), and `:1497` is the one call of the coordinator's `install(…)`; the closure it hands over writes `height = resolved` (`:1501`). No other road reaches the binding.
- **Red 1 is fixed by the two renames together, with the pin and its helper unedited.** The helper reads `height` 3 writes and 1 inside at `1a5fc22b6`, 2 and 1 at `30292ab36`, 1 and 1 at the tip and on main; `canaryMessage` reads 1 and 1 throughout. No local named for a binding is left in the struct.
- **The renames change nothing else.** The seam diff is two hunks. The width guard, the 24-pt floor, the order of `noteRealMeasure` before the return, the deferred turn and its no-width check are as they were. No layout call, `TK(…)` tag or canary moved, so nothing in TEXTKIT2_NOTES is engaged.
- **Exactly four writers of the slot.** `statusSlot` is `private`; its only code writes are at `:2605`, `:2613`, `:2622` and `:2629`, each inside a door whose name is its class. Main has three. No bare `status =` exists in the file. The count stays exact (S-1), and the test's message and comment name the doors truly.
- **`setReceipt(_:whileStanding:)` is a classed door.** It writes `.receipt`, and its two callers are the take-to-block acts (`TakesStructureController.swift:730`, `:764`).
- **Red 3's new string matches the header once** (`TakesBoardView.swift:611`), and main's spelling is gone. The label's words come from the same `styleName(_:)` table (`:1942`). Before the first projection the header names the stored style instead of the placeholder, which is VX-792's own fix.
- **Both mutants re-derived:** M1 reads 5 writes, at the record's own five lines; M2's string is not found.
- **The record's history and counts hold:** both locals came from `44d313e57` and the fourth door from `99b3e10d3`; the cited lines I checked are right; the eight suites hold 15 + 8 + 2 + 18 + 6 + 42 + 21 + 3 = 115 tests, none gated; the rehearsal's part totals add up to 7,225, 7,191 and 34. Only the unit's record changed after the built commit `3a11a4eb7`.
- **No other source-reading test I found is touched by these edits.** The tests that name these files read palette writers, literal colours, font faces and memory seams, not the changed lines.
- **The plan's review foci, as far as this unit reaches them:** 1 (red on old: the rehearsal's three lines), 4 (the seam), 9 (the fence: four files, none another effort's) and 11 (comments: NIT 5 aside) hold. The others concern code this unit does not change.
