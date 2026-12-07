# VX-1261 — the review ladder

Opus cold reviewers (CLAUDE.md's standing cast), a fresh one per round, each running `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `VX-1261`. The reviewed tree: branch `vx-1261-faster-test-runs`, the diff `origin/main...HEAD`; the plan `notes/plans/vx-1261-faster-test-runs.md` (its "Review foci" 1–9 are mandatory). Findings land here repo-first, in the reviewer's own words, before any fix session sees them; every finding gets a written disposition. A round that finds a new BLOCKER or MAJOR earns the next; cap five.

## ROUND 1

*(The reviewer writes its findings below, incrementally.)*

**Reviewer:** Opus, cold, `notes/REVIEW_PROMPT.md` verbatim. **Reviewed SHA:** `6a19ec93d` (branch `vx-1261-faster-test-runs`; merge base with `origin/main` `fcaac2623`). **Seams:** the diff touches no editor-seam file, nothing under `Sources/VariorumCore/Sync/`, no custody/keychain code, no schema and no default's meaning; every code change is under `App/Variorum/VariorumTests/`. So SyncSpec, CastleRules and TEXTKIT2_NOTES were not owed in full.

**What I ran (read-only):** `git diff origin/main...HEAD`; a script over the `-U0` diff that strips the trait from each added line and compares it with the removed line (313 files; 6 non-trait hunks, listed in the clean bill); the comment pass's kept stripper (`probes/comment-strip.py.txt`) on its four files against `5c32e40a8`; `LeftWindowsCoverage.swift` compiled standalone in my scratch folder with a fixture and a variant (finding m1); greps of the kept logs (`App/Variorum/DerivedData/vx1261-evidence/whole-u2/`, `vx1261-u3/w1/`, main's `vx1260-evidence/gate/normal/`). No hosted test, no stage.

### MAJOR

**M1 · [MAJOR] · `notes/plans/vx-1261-faster-test-runs.md` HER BUNDLE (lines 212 and 219), with F-1261-8 (line 131) · Two items in the bundle held for her state premises this run's own measurements refuted, and they are the premises of two author-only calls.**
- **(a) The LEADS item (VX-953's arm, line 212)** says "Whole runs have hidden it, because everything late in a whole run is slow — and this run removes that slowness, so the test will fail in whole runs from here on", and offers "say the word and the pin comes off". Evidence: row 2w's whole-Mac run with the teardown PASSED the arm with its suite at solo pace (35.5 s; "━ Test run with 6967 tests in 1218 suites passed after 2932.726 seconds with 16 known issues.", verified in `whole-u2.log`). F-1261-10 says so, A-1261-13's re-read withdraws the pin ("built only if the arm reds in a whole run before the gate"), and the plan's own "WHERE THE ORCHESTRATOR GOT THINGS WRONG" admits the wrong prediction. No pin exists: the branch's only change to `TakesExpansionMemoryTests.swift` is six trait lines (`git diff origin/main...HEAD -- …TakesExpansionMemoryTests.swift`). F-1261-8's "In whole runs it passes because turns are slower there" stands beside F-1261-10 uncorrected.
- **(b) The L4 item (line 219)** says "Every whole run spends about two and a half minutes after its result line … One xcodebuild option … stops it". Evidence, from the kept logs: the BEFORE run's "Testing started completed" is at 3,429.8 s against its 3,265.5 s line (164.3 s after), with a 2.2 GB bundle; the post-teardown run (whole-u2) has it at 2,948.2 s against 2,932.7 s (15.5 s after), xcodebuild ending 14 s later per `meta.txt` (22:37:34 → 23:26:57), with a 475 MB bundle. Row 2w's own text says the tail "fell from about 178 s to about 30 s". So on the tree this run merges, the option's whole-run saving is about 15–30 s, not about 150 s, while its cost to the kept evidence is unchanged.
- **Why MAJOR, though it is a record and not code:** the closeout writes her handoff checklist from this bundle. As written, she would be asked to trade the gates' system-log evidence for a saving that is now roughly a tenth of the stated one, and told that a test "will fail in whole runs from here on" behind a pin that was never built. Both are her calls (a gate's command; a known issue on a regression), and a false premise there is the class the gate rule exists to stop. Record-class: no pin applies.
- **Proposed fix:** rewrite both items against row 2w and F-1261-10 before the handoff. (a) The arm fails alone 3/3 and in slices, and passed every whole run, the post-teardown one included; the cause is unknown; no pin is built; the bisect brief stands. (b) Give the measured tail with and without the teardown, and the option's remaining saving with its evidence cost. Mark F-1261-8's whole-run sentence as superseded by F-1261-10, in place.

### MINOR

**m1 · [MINOR] · `App/Variorum/VariorumTests/LeftWindowsCoverage.swift:308–312` (`guard let top, !top.isPrivate else { continue }`), with its header (lines 10–14) and `LeftWindowsLetGo.swift:33–34` · The coverage scan cannot see a rig that makes its window through a PRIVATE top-level maker in its own file, so a suite that mounts through such a rig is neither marked as making a window nor reported uncovered.**
- **Mechanism (TRACED):** a private top-level declaration that calls `NSWindow(` makes its own file a window file but is never added to `helpers`. A non-private declaration in the same file whose body calls that private maker never matches the window-maker test either (the maker's name is not in `helpers`), so it is not promoted. Every other file that calls it is therefore invisible to the scan.
- **Reproduced:** I compiled the scan standalone with the fixture `Rig.swift` = `private func make() { _ = NSWindow(…) }` + `enum SharedRig { static func mount() { make() } }` and `Uses.swift` = `struct UsesTests { @Test func u() { SharedRig.mount() } }`. Result: `windowFiles ["Rig.swift"]`, `uncovered []`. `Uses.swift` mounts a window and the scan passes it silently.
- **Today's tree:** a variant that promotes private makers (over-inclusive) adds exactly one file, `WingToolbarLabelTests.swift` (10 tests). That is a namesake false positive: its own private `mount` hosts an `NSHostingView` with no window. So there is no current gap; the hole is latent.
- **Consequence of a future miss:** that suite's windows are never swept, so the run silently loses the saving for it and the leftovers return. The trait's header ("fails by name for any test in a file that makes a window") and the scan's header ("a rig declared in one file reaches every file that uses it") overclaim by exactly this shape.
- **Pin (red on old, shown above):** add that fixture to `aRigInAnotherFileReachesTheSuitesThatUseItAndAPrivateOneDoesNot`, expecting `Uses.swift` in `windowFiles` and `u` uncovered.
- **Fix:** while parsing a file, treat that file's own private window-makers as local helpers, so a non-private declaration that calls one becomes a helper.
- **Smaller shapes the scan also misses (READING, not reproduced):** a top-level `let` closure that makes a window (no declaration on the stack, so no helper); a generic window class `class W<T>: NSWindow` (`windowClasses` requires ':' right after the name); `.init(` with an inferred type. Worth one line in the scan's header if not handled.

**m2 · [MINOR] · "one await / one `Task.yield()` is enough" stated as MEASURED; the probe measured three · F-1261-6 (plan, "one `Task.yield()` is enough"); `unit-2-leftovers.md:266` and `:269` ("a window that has lived through one await"); `comment-pass.md:54`; and in code, `LeftWindowsLetGo.swift:9–11` ("Each time a test awaits … so a window that lived through one await outlives its test") and `CommentPanelHostLifecycleTests.swift:134` ("and one pass is enough").**
- **Evidence:** the kept probe text `probes/ZZVX1261U2ProbeTests.swift.txt:249–256` runs `V4-yield3` as `for _ in 0..<3 { …; await Task.yield() }`, and `V9-drained` also yields three times. No leg ran a single await.
- Mechanistically plausible, but untested. A comment states what is true; the measured-mechanism allowance covers what was measured. Not bug-class; no pin applies.
- **Fix:** either measure it (one probe variant with a single `Task.yield()`) or reword to "after three awaited yields (V4) the window outlived its test; a single await was not measured", in the records and the two comments alike.

**m3 · [MINOR] · `notes/plans/vx-1261/report-more-than-one-process.md:16` · "Nobody chose that. It was Xcode's default when the test target was made, and it has stayed." is neither measured nor marked as a reading (focus 9).**
- **Evidence:** unit 5's record reads the schemes' `parallelizable = "NO"` and the `.xctestrun`'s `InProcessParallelizationEnabled = False` (`unit-5-processes.md:22`) and says nothing about why, or about Xcode's default. The line has been in the scheme since its first commit (`b18ce7fcd`, "author's pre-created app target"). Since then her R-984-6 ruled around the serial runs (QUESTIONS #272 addendum 2), and this run's own trait now depends on them (report option 4).
- "Nobody chose that" frames her question 1 as undoing an accident, which is not shown.
- **Fix:** "It has been the setting since the target was made; why is not recorded. The project's rules and this run's teardown now rely on it." Or trace Xcode's default with one external lookup and cite it.

**m4 · [MINOR] · `App/Variorum/VariorumTests/LeftWindowsLetGoTests.swift:228–232` (`aSheetStillAttachedIsEnded`) · A new wait that does not follow H-1.**
- After the sweep it polls `parent.attachedSheet == nil` under a private 1-s bound (`for _ in 0..<50 where … { Task.sleep(20 ms) }`) for AppKit's sheet-end, instead of `HostedEventWait.bound`. On expiry it fails as the CLAIM ("the sheet was ended (waited at most 1 s)") rather than as a wait by name. On a slow host a late sheet animation would read as the sweep failing to end the sheet.
- Its premise, the sheet attached after three fixed turns, is an `#expect`, not a `#require`.
- SPECULATIVE that it ever reds (green in every leg). Hygiene against the run's own binding principle, not a product bug.
- **Fix:** `HostedEventWait.until(parent, parent.contentView!) { parent.attachedSheet == nil }`, failing by name apart from the claim, and `#require` the premise.

### NIT

**n1 · [NIT] · `LeftWindowsLetGoTests.swift:237–253` (`aSweepLeavesTheKeyWindowAndItsFirstResponderAlone`) · Hollow as a pin of constraint (e).**
- `keyed` exists before the snapshot, so the ownership rule alone keeps the sweep off it, which `aWindowThatExistedBeforeIsNeverTouched` already pins.
- In the normal (inactive) host `wasKey` is very likely false (SPECULATIVE; not run by me), so the key half compares false with false.
- I can name no revert that turns it red. Constraint (e)'s real evidence is window 2's ACT-A leg.
- **Fix:** `#require(keyed.isKeyWindow)` under an active-host-only enabling trait, or let its doc say that ACT-A carries (e) and this test pins only the ownership rule.

**n2 · [NIT] · `notes/plans/vx-1261/unit-2-leftovers.md:3`, `:26`, `:30` · Unit 2's working record still describes the build as it was before it closed.**
- The second session's NOT DONE line says the orchestrator's whole-Mac run "has not run" (it ran: row 2w).
- "THE TEARDOWN AS BUILT (TRACED — the code; its hosted behaviour PENDING window 1)" still names a rule pin "a run-time-made subclass of `NSWindow` … left exactly as it was". That pin was rebuilt at `15d5074ff` into class names plus a real `NSPopover` window (`LeftWindowsLetGoTests.swift:171–218`), as the record's own window-1 section says.
- **Fix:** correct those three lines in place (or say "superseded below"). The FOR A LATER READER section at closeout should not inherit them.

**n3 · [NIT] · `LeftWindowsLetGo.swift:30–31` (the serial premise) · Nothing makes a violation of the serial premise loud.**
- The trait is correct only while one test runs at a time per host. Its header says so, and so does the report's option 4.
- Under in-process parallelism, one test's sweep empties a concurrently running test's window, and the red lands on the other test with nothing naming the sweep. Unit 5's leg C had three mounted reds that were not traced per red (`unit-5-processes.md:140`).
- **Optional hardening:** a main-actor count of open scopes; if a scope opens while another is open, `Issue.record` naming the trait. That turns a silent cross-test emptying into a named failure if her answer ever leads to option 4.

**n4 · [NIT] · `LibraryControlsFlowTests.swift:758–777` (`Rig.type`) · The fallback now waits silently for the full bound.**
- When the keystrokes never move the query, the fallback waits the whole 10-s bound and discards the failure text (`if let failure { try #require(model.query == before, …); return false }`). It was 0.6 s before.
- That road was never taken in any measured leg: the binding runs inside the insert (MEASURED, unit 3's `[library rig typed]` lines). So it costs nothing today.
- If the field-editor road ever stops reaching the binding, each chunk silently costs 10 s (4 chunks × 2 voices).
- **Fix:** print the failure on that road, so a stall shows in the log.

### CLEAN BILL (each Review focus named; everything else checked and found solid)

- **Focus 1 — waits:** every fixed settle in the Library rig (mount 1.2 s, panel 1.0 s, resize 0.5 s, acts 0.35 s, keystroke 0.6 s) is now `Rig.wait`. It waits for the act's own event, then for the catalog's reads to land and the theme store to hold the test's settings, then for the frames and model facts to read the same across one more forced draw. It runs under `HostedEventWait.bound` and fails by name through `#require`. No shorter sleep and no smaller turn count were introduced. The forcing evidence is in the kept logs: LATE "✔ … 8 tests in 1 suite passed after 81.752 seconds" with 24 `[library rig hold]` lines; NEVER "✘ … 2 tests in 1 suite failed after 40.599 seconds with 4 issues"; AUDIT 588 waits audited, 0 moved (summed from the per-test lines). The instruments are inert in an ordinary run (`hold.mode == nil` installs no gate; `audit` false). `listingAnswerGate` is a pre-existing DEBUG seam on main (`LibraryCatalogModel.swift:463`, `:807`), not a new product line.
- **Focus 2 — nothing pins less:** the one restructured file keeps its expectations (the record's 90; the rig's waits are new `#require`s), and unit 3's case table covers all ten tests. The theme now must land before any read, which is stricter than the old fixed settle. In the other 312 files every hunk is the trait alone, except six: four comment corrections (`CommentPanelHostLifecycleTests.swift` ×3, `TakesEntryBandTests.swift`) and one `@Suite(.leftWindowsLetGo)` on `TakePaneMeasureTests`, previously an implicit suite with the same name.
- **Focus 3 — leaks and protection:**
  - The sweep runs after the test function, so every within-test release pin is untouched. The weak-reference pins I found (`PaneLifecycleTests:286`, `EditorUndoLifecycleTests:226`, `LanePlusLandingTests`) are within-test.
  - The class rule excludes SwiftUI's sheet and popover windows, so VX-229's nine known issues are still recorded (16 known issues in row 2w).
  - No suite keeps a window in a static across tests (grep).
  - No product file constructs `NSWindow(`/`NSPanel(` or declares a window subclass (grep), so the class rule cannot reach an app-made window.
  - Emptying a window newly runs the app's `onDisappear` for about 230 of 283 window-making files whose tests did not clear their content themselves (51 did). The app's DEBUG oracles release by owner (`LibraryPanelOracle.release(owner:)`, `InfoPanelOracle`, `PostDetailOracle`, `BoardCommentFaceOracle.forget(…mount…)`), so a late disappearance cannot clear a live test's record.
  - `ArrivalFlashOracle` is keyed by the board's `ObjectIdentifier`, but `TakesEntryBandTests` resets it at each test's start (`:518`), so a freed board's reused address cannot collide. The corrected comment there reads true.
- **Focus 4 — split and parallel untouched:** the project file, the schemes, `Package.swift` and `Tools/` are byte-identical to `origin/main`, and no test plan exists. `VariorumTests` is a `PBXFileSystemSynchronizedRootGroup`, so the four new files needed no project edit. `parallelizable = "NO"` is unchanged (`Variorum.xcscheme:34`). The run order changed only by adding the two new suites.
- **Focus 5 — fence:** `git diff --name-only origin/main...HEAD` lists only `App/Variorum/VariorumTests/` (including `Protection/`) and `notes/plans/vx-1261*`. No product file, canon, skill, CLAUDE.md, QUESTIONS, TICKETS or AppSpecRecord changed.
- **Focus 6 — numbers:** each matches its kept log.
  - BEFORE: "━ Test run with 6952 tests in 1216 suites passed after 3265.475 seconds with 15 known issues."
  - whole-u2: "━ Test run with 6967 tests in 1218 suites passed after 2932.726 seconds with 16 known issues."; `meta.txt` names tree `0096a9be8`, whose `App`, `Tools` and `Sources` equal `7eaeaed3c`'s.
  - 41,008 "Invalid view geometry" lines.
  - The tests' own durations sum to 3,264.0 s over 6,919 lines.
  - Unit 3's alone launches: 71.145 · 71.149 · 71.033 against 279.812 · 279.761 · 280.194 s.
  - Predictions are marked as predictions (about 2,720 s; 205–215 s). The exceptions are M1 and m2.
- **Focus 7 — comments:** I re-ran the kept stripper on the four files the comment pass touched against `5c32e40a8`: SAME ×4. Oracle explanations and the measured AppKit/SwiftUI mechanism notes are kept. Ladder, unit and date ids are gone from comments; they remain only in string literals and identifiers (`LibraryControlsU3cProbe`, `[VX-175 U3c`), which the rule does not govern. Exception: m2.
- **Focus 8 — `Tools/`:** no script was added. Nothing in the diff acts on the screen, an app, the stage or a store.
- **Focus 9 — the report:** measured and reading are marked line by line; four options are offered without a choice; four questions can each be answered alone; the trait's serial assumption is stated (option 4). Exception: m3.
- **The trait itself:** it sweeps on the throw path and rethrows the test's own error. The snapshot holds `ObjectIdentifier`s only and errs to the safe side on address reuse. Its own reads sit in a local pool, so nothing is added to the runner's. The class test reads `className`, which key-value observing leaves as the declared class. Sheets are ended innermost first. The PIN-R/PIN-A pair is a real red-on-old by behavioural revert ("✘ Test run with 9 tests in 1 suite failed after 2.110 seconds with 7 issues." against "✔ Test run with 15 tests in 2 suites passed after 4.127 seconds.", per the record).
- **The scan itself:** it blanks comments and every string-literal form; follows braces; promotes non-private helpers to a fixed point; resolves extensions to the declaring file; and refuses unbalanced files. It reads 872 files, 316 making a window, 0 uncovered, 0 unparsed, both in my standalone build and in the hosted leg the record quotes.

### DISPOSITIONS — round 1 (the orchestrator, 2026-12-07; same-model flow: arbitrated against the plan and CLAUDE.md, the implementer applies the confirmed fixes)

- **M1 — ACCEPTED; fixed by the orchestrator (its own records, no code).** HER BUNDLE's VX-953 item now says what was measured (red alone, green in every whole run, nothing built, no pin on offer); its log-archive item says the option's stake is now about 15–30 s a whole run; F-1261-8's "because turns are slower" sentence is corrected in place against F-1261-10; F-1261-9 and A-1261-9's L4 line say the same. The handoff is written from the corrected bundle.
- **m1 — ACCEPTED; the fix session.** The scan treats a file's own private window-makers as helpers; the reviewer's two-file fixture becomes a fixture test, red on the old scan (shown by revert).
- **m2 — ACCEPTED; reworded, not re-measured.** "One yield is enough" becomes what the probe ran: a test that awaited while the window existed (three yields in the measured variants; fewer was not measured) — in the two code comments, unit 2's record and the comment pass's record; the plan's F-1261-6 by the orchestrator.
- **m3 — ACCEPTED; fixed by the orchestrator** (the report's line 16 now says what is on record and what rests on the setting).
- **m4 — ACCEPTED; the fix session.** The wait takes the shared bound and fails by name apart from the claim; its premise is a `#require`.
- **n1 — ACCEPTED; the fix session.** A pin that cannot fail is removed, or made to fail by revert; if removed, the record says constraint (e) rests on the activated legs.
- **n2 — ACCEPTED; the fix session** (unit 2's record: the NOT DONE line and the pre-rebuild rule pin under "as built").
- **n3 — ACCEPTED; the fix session.** The trait says by name when a second test enters its scope while one is inside (the one-test-at-a-time premise the report's fourth option would break), with a pin.
- **n4 — ACCEPTED; the fix session.** The fallback's wait fails by name when its bound expires, or the fallback goes if no road reaches it — the session says which and why.

### ROUND 1 FIX BRIEF (a fresh implementer; test code and this run's records only)

Read: CLAUDE.md and its canon · `notes/plans/vx-1261-faster-test-runs.md` whole (ENVIRONMENT TRAPS, A-1261-12, S-1…S-6 bind) · this file's ROUND 1 whole, findings and dispositions · the files each finding names. Apply m1, m2 (the code comments and the two records), m4, n1, n2, n3, n4 exactly as disposed; nothing else. Each code fix lands with its pin where one is named (m1's fixture red on the old scan by behavioural revert; n3's guard with a test that enters the scope twice by construction); m2 and n2 are words only. Record: a "ROUND 1 FIXES" section at the end of this file — per finding: the commit, what changed, the pin and its revert result, or why none. Then a WINDOW PLAN for one short window (the trait's and the scan's suites, the Library rig's four suites, and any suite whose file you edited; the revert leg red on purpose) and READY in the plan's form; after the window, the result lines, the cleanup, and the final `build-for-testing` into `DerivedData/vx1261-final` (no probe). M1 and m3 are the orchestrator's and already landed: do not edit the plan file or the report.

## ROUND 1 FIXES (the fix session: Opus implementer, fresh; test code and this run's records only)

**NOT DONE (kept current):** every finding below is still to land; no hosted run has been made; nothing was built. M1 and m3 are the orchestrator's (landed before this session); the plan file and the report are not touched here.

**Pre-fix tree:** `286b9e8e2` (code = `960a8579b`, the reviewed `6a19ec93d`'s code). **Reverts in flight:** none. **Probes in the tree:** none. **Runs I started that are still alive:** none.

### LIVE STATUS

| Finding | What lands | State |
|---|---|---|
| m2 | the two code comments (`LeftWindowsLetGo.swift`'s header, `CommentHostRig.turns(_:)`'s doc) and the two records (unit 2's PIECE 1, the comment pass's table) say what the probe ran: three awaited yields; fewer not measured | DONE (`a95e63a49`) — comments only, SAME by the kept stripper |
| n2 | unit 2's record: the second session's NOT DONE line and "THE TEARDOWN AS BUILT" corrected in place | DONE (`e64fbd6f9`) — words only |
| m1 | the scan treats a file's own private window-makers as helpers of that file; the reviewer's two-file fixture as its own fixture test, red on the old scan by behavioural revert | DONE (the commit after `e64fbd6f9`) — headless: the fixture red on the old scan and green on the new, every other fixture the same, the tree's window files the same set; the HOSTED red-on-old is the window's revert leg, PENDING |
| m4 | `aSheetStillAttachedIsEnded`: its premise a `#require`; AppKit's end of the sheet waited for under the shared bound, failing by name apart from the claim | NOT STARTED |
| n1 | the hollow key-window pin removed; constraint (e) rests on the activated legs | NOT STARTED |
| n3 | the trait refuses by name a test that enters its scope while another test's scope is open; a pin that enters twice by construction, red without the guard by behavioural revert | NOT STARTED |
| n4 | `Rig.type`'s wait fails by name when its bound expires | NOT STARTED |
| W | the WINDOW PLAN, READY, the window, the cleanup, the final `build-for-testing` into `DerivedData/vx1261-final` | NOT STARTED |

### Per finding

**m2 — reworded, not re-measured (as disposed).** Words only; no pin applies (no behaviour changed).
- `LeftWindowsLetGo.swift`'s header: "Each time a test awaits … so a window that lived through one await outlives its test" → "While a test awaits, AppKit's per-pass window work autoreleases every window of the app into that pool, so a window that existed while its test awaited outlives the test (three awaited yields in the measured cases; fewer was not measured)".
- `CommentPanelHostLifecycleTests.swift`, `CommentHostRig.turns(_:)`'s doc: "hands that loop a pass too, and one pass is enough: AppKit's window work there autoreleases every window …" → "hands that loop passes too, and AppKit's window work there autoreleases every window, the dismissed hosts' among them, into that pool (a window outlived its test after three awaited yields, the fewest measured)".
- Unit 2's record, PIECE 1 (its V-table's reading and "The mechanism"): "one `Task.yield()` is enough (V4)" and "a window that has lived through one await" now say three awaited yields, fewer not measured. The comment pass's record: its table row for `turns(_:)` keeps the text that pass wrote and says the clause was reworded here; its evidence cell says three yields (V4) and three for V9 (the probe text, `probes/ZZVX1261U2ProbeTests.swift.txt`, yields three times in both).
- **Proof it is comments only:** the kept stripper (`probes/comment-strip.py.txt`) against `867472453` — "SAME     App/Variorum/VariorumTests/LeftWindowsLetGo.swift (comment lines 46 -> 47; lines 116 -> 117)" and "SAME     App/Variorum/VariorumTests/CommentPanelHostLifecycleTests.swift (comment lines 171 -> 172; lines 666 -> 667)", exit 0.
- The plan's F-1261-6 is the orchestrator's (already reworded); not touched here.

**n2 — unit 2's record corrected in place (as disposed).** Words only; no pin applies. In `notes/plans/vx-1261/unit-2-leftovers.md`: the SECOND SESSION's NOT DONE line no longer says the orchestrator's whole-Mac run "has not run" (it ran after that session closed: the plan's row 2w); the heading "THE TEARDOWN AS BUILT" no longer says its hosted behaviour is "PENDING window 1" (windows 1 and 2 measured it, below it in the same record); its pin list no longer names the first build's run-time-made `NSWindow` subclass as the class-rule pin — it names the rebuilt pins (class names, and a real `NSPopover`'s own window, `15d5074ff`) and says why the first one went. Each correction is marked in place as made here. The record has no FOR A LATER READER section yet (that is the closeout's).

**m1 — the scan follows a file's own private window-makers (as disposed).**
- **The fix** (`LeftWindowsCoverage.scan`): while the helpers grow to their fixed point, a window-making top-level declaration that is PRIVATE becomes a helper of its own file only (`fileHelpers[file]`), and that file is parsed with the global helpers plus its own; a non-private declaration that names it is then a window-maker and, being non-private, a helper for every file — as the reviewer's fix says. The private name never leaves its file, so a same-named private declaration in another file that makes nothing stays out (the over-inclusive variant's `WingToolbarLabelTests` false positive cannot happen). The header (lines 10–15) now says how a private helper reaches.
- **The pin:** `LeftWindowsCoverageTests.aRigThatMakesItsWindowThroughAPrivateMakerReachesItsUsers` — the reviewer's two files (`Rig.swift`: `private func make()` making the window + `enum SharedRig { static func mount() { make() } }`; `Uses.swift`: a suite calling `SharedRig.mount()`) plus `Namesake.swift` (a private `make()` that makes nothing, called by its own suite): window files exactly `Rig.swift` and `Uses.swift`, uncovered exactly `u`.
- **Headless evidence (MEASURED, the scan compiled standalone with `swiftc -O` in the session's scratch folder, the old file from `e64fbd6f9` against the new):** the reviewer's fixture — old "windowFiles [\"Rig.swift\"] uncovered [] helpers []" (his reproduction), new "windowFiles [\"Rig.swift\", \"Uses.swift\"] uncovered [\"u\"]". Every fixture of `LeftWindowsCoverageTests` re-run under both: identical lines but the new one's (old "files [\"Rig.swift\"] uncovered []", new "files [\"Rig.swift\", \"Uses.swift\"] uncovered [\"u\"]"). The real target (872 files): old and new both "316 window files … 0 uncovered, unparsed []", the window-file SET identical (`diff` empty); helpers 344 → 383 (non-private declarations that call a private maker of their own file — every one in a file already counted).
- **Red on old (hosted): PENDING** — the window's revert leg (`DerivedData/vx1261-fixr`, the scan's fix lines reverted), predicted red on this one test only.
- **The reviewer's three smaller shapes, measured headless (READING → MEASURED; NOT handled — not in the disposition):** a top-level `let` closure that makes a window (its callers' file is not found), a generic window class `class W<T>: NSWindow` (a file constructing `W<Int>(…)` is not found), and `let w: NSWindow = .init(…)` (not found). None exists in the target today (grep: no generic window class, no inferred `.init(` of a window type; the two top-level closures, `KeychainOffMainTests.swift:94` and `MCPGrantSheetTests.swift:44`, make no window). FOR THE ORCHESTRATOR.
