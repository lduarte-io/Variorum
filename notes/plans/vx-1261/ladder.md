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

**NOT DONE (kept current):** the reviewer's three smaller scan shapes (measured under m1) are NOT handled — not in the disposition, FOR THE ORCHESTRATOR; n4 has no red-on-old pin (the never-moved road has no forcing knob); constraint (e) has no pin of its own after n1 (it rests on the activated legs). Everything else disposed is landed, pinned where a pin was named, and read in the window below. M1 and m3 are the orchestrator's (landed before this session); the plan file and the report are not touched here.

**Pre-fix tree:** `286b9e8e2` (code = `960a8579b`, the reviewed `6a19ec93d`'s code). **AFTER products:** `App/Variorum/DerivedData/vx1261-final`, `build-for-testing` at `47eb7da89` — `** TEST BUILD SUCCEEDED **`, no warning in an edited file. **Reverts in flight: none** — the revert named here before it started (on the committed `47eb7da89`, in the working tree only: (R-m1) `LeftWindowsCoverage.scan`'s helper loop back to the old rule — a private window-maker skipped, every file parsed with the global helpers only; (R-n3) the four lines of `LeftWindows.enterScope` that refuse a second test removed) was built into `App/Variorum/DerivedData/vx1261-fixr` (`** TEST BUILD SUCCEEDED **`, 02:05–02:08) and RESTORED with `git restore --staged --worktree` on the two files: `git diff` empty, `git diff 47eb7da89 HEAD -- App` empty. **Probes in the tree:** none. **Runs I started that are still alive:** none.

### LIVE STATUS

| Finding | What lands | State |
|---|---|---|
| m2 | the two code comments (`LeftWindowsLetGo.swift`'s header, `CommentHostRig.turns(_:)`'s doc) and the two records (unit 2's PIECE 1, the comment pass's table) say what the probe ran: three awaited yields; fewer not measured | DONE (`a95e63a49`) — comments only, SAME by the kept stripper |
| n2 | unit 2's record: the second session's NOT DONE line and "THE TEARDOWN AS BUILT" corrected in place | DONE (`e64fbd6f9`) — words only |
| m1 | the scan treats a file's own private window-makers as helpers of that file; the reviewer's two-file fixture as its own fixture test, red on the old scan by behavioural revert | DONE (`d951eb488`) — RED on the REVERT products (2 issues), GREEN on the AFTER products (the window) |
| m4 | `aSheetStillAttachedIsEnded`: its premise a `#require`; AppKit's end of the sheet waited for under the shared bound, failing by name apart from the claim | DONE (`944ae5dae`) — GREEN in the window (0.753 s) |
| n1 | the hollow key-window pin removed; constraint (e) rests on the activated legs | DONE (`037bcbb05`) |
| n3 | the trait refuses by name a test that enters its scope while another test's scope is open; a pin that enters twice by construction, red without the guard by behavioural revert | DONE (`2e866a9a9`) — RED on the REVERT products (4 issues), GREEN on the AFTER products; the nested scope of the throwing pin let in (the window) |
| n4 | `Rig.type`'s wait fails by name when its bound expires | DONE (`47eb7da89`) — the rig's suites GREEN in the window, six fallback lines, no typing wait failure |
| W | the WINDOW PLAN, READY, the window, the cleanup, the final `build-for-testing` into `DerivedData/vx1261-final` | DONE — the window run and read (02:11:34–02:14:50, every verdict as predicted); the revert products deleted; the FINAL products at `f35921122` (code = `47eb7da89`), no probe |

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
- **Red on old (hosted): MEASURED** in the window — on the REVERT products the test fails with exactly its two expectations ("Expectation failed: report.windowFiles == [\"Rig.swift\", \"Uses.swift\"]", "Expectation failed: report.uncovered.map(\\.test) == [\"u\"]"), on the AFTER products it passes; the real-tree scan green on both.
- **The reviewer's three smaller shapes, measured headless (READING → MEASURED; NOT handled — not in the disposition):** a top-level `let` closure that makes a window (its callers' file is not found), a generic window class `class W<T>: NSWindow` (a file constructing `W<Int>(…)` is not found), and `let w: NSWindow = .init(…)` (not found). None exists in the target today (grep: no generic window class, no inferred `.init(` of a window type; the two top-level closures, `KeychainOffMainTests.swift:94` and `MCPGrantSheetTests.swift:44`, make no window). FOR THE ORCHESTRATOR.

**m4 — the sheet test's wait (as disposed).** `LeftWindowsLetGoTests.aSheetStillAttachedIsEnded` (now `async throws`): the premise "the sheet is attached" is a `#require` (it was an `#expect`, so a sheet that never attached let the test go on to a sweep with nothing to end); the private 1-s poll (`for _ in 0..<50 … Task.sleep(20 ms)`, then an `#expect` worded as the claim) is `HostedEventWait.until(parent, content) { parent.attachedSheet == nil }` under the shared bound, its expiry a `#require` naming the wait ("the wait for the sheet to come off its parent expired: still attached 10 s after the sweep"); the claim's synchronous half — both windows emptied — is a plain `#expect` read right after the sweep, apart from the wait. One detail the reviewer's sketch would have hit: the sweep sets the parent's `contentView` to nil, so `parent.contentView!` after it would trap; the test keeps the parent's content view from before the sweep for the turns (a `#require`d premise). The three turns before the premise stay (they give the sheet's presentation passes, and the premise is read after them by name). Not bug-class: no red-on-old pin applies; its evidence is the suite green in the window (PENDING).

**n1 — the hollow key-window pin removed (as disposed: "removed, or made to fail by revert" — removed).** `LeftWindowsLetGoTests.aSweepLeavesTheKeyWindowAndItsFirstResponderAlone` is gone. Why no revert could turn it red except one already pinned (TRACED, the sweep's code): the sweep acts only on windows born after the snapshot; the test's key window was made BEFORE the snapshot, and the one new window (`LeftMount.plain()`, ordered in by `orderFrontRegardless`, never key) is ordered out and emptied — ordering out a window that is not key moves no key status, and emptying it touches no other window. So the only revert that reaches the key window is dropping the ownership rule, and that is `aWindowThatExistedBeforeIsNeverTouched`'s red already (its old window's content identity). In the normal host its key half compared `false` with `false` (the reviewer's reading; the host is never active). **Constraint (e) — letting a leftover go never moves the running test's key window or first responder — rests on the activated legs:** window 2's ACT-A, the trait on every suite VX-1260 made hold in both shapes ("━ Test run with 47 tests in 9 suites passed after 32.522 seconds with 2 known issues.", unit 2's record), and the merge gate's activated whole run (A-1261-7). Unit 2's record says so where it listed the pin. The suite now holds 8 tests before n3. No pin applies to a removal.

**n3 — the one-test-at-a-time premise, said by name (as disposed).**
- **The guard** (`LeftWindowsLetGo.swift`): a main-actor registry of open scopes (`LeftWindows.enterScope(_:nested:)` / `leaveScope(_:)`, each scope by a token, naming its test by `Test.ID`) and a task-local `LeftWindowsLetGo.inside`, true in the task that runs inside a scope (the test function runs inside `$inside.withValue(true)`) and in the tasks it starts. A scope opened from inside a running test (`inside` true — the trait's own throwing pin does this) is that test's own and is let in. A scope opened from a task outside every scope while one is open is a second test running beside it: refused BEFORE its body runs by throwing `LeftWindowsLetGo.AnotherTestInside`, whose text names the trait, the entering test and the test inside, and says why (the sweep would empty the other's windows). **A throw, not an `Issue.record`:** a refused test makes no window and takes no snapshot, so it can neither empty nor be emptied by the test inside; and the pin then reads it with a plain `#expect(throws:)` — a known-issue capture would have added a known issue to every run's tally. **The sweep is untouched** (A-1261-12): still one main-actor hop before the body (the snapshot, now taken inside `enterScope`) and one after it, on the throw path too; the registry's bookkeeping rides those same two hops.
- **The pin:** `LeftWindowsLetGoTests.aSecondTestEnteringWhileOneIsInsideIsStoppedByName` — inside its own scope (premise `#require(LeftWindowsLetGo.inside)`), it enters the scope a second time from a task with `inside` unset, which is what a test running beside it is (Swift's task-locals are bound per task tree: a sibling test's task, started by the runner, never sees this test's binding): `#expect(throws: AnotherTestInside.self)`, the body never runs (an `Issue.record` there), the error names the test inside and the trait; then a scope opened from inside the test is let in and its body runs.
- **Headless evidence (MEASURED; a scratch Swift package in the session's scratch folder, `swift test`, the guard's code copied verbatim from the file with only the window snapshot and sweep stubbed — no app there):** serial (`--no-parallel`, the hosted scheme's shape) "✔ Test run with 7 tests in 2 suites passed after 0.974 seconds." (the body sees `inside`; a parameterized test's three cases in turn; the pin refuses by construction and lets the nested scope in); parallel (`swift test`'s default) "✘ Test run with 7 tests in 2 suites failed after 0.208 seconds with 8 issues." — every test that entered while `SiblingTests/s4()` was inside refused by name ("Caught error: `.leftWindowsLetGo`: GuardTests.SiblingTests/s3()… entered its scope while GuardTests.SiblingTests/s4()… was inside one…"); the guard's throw removed, serial: "✘ Test run with 7 tests in 2 suites failed after 0.974 seconds with 3 issues." — the pin's three ("Issue recorded" from the body that ran, "an error was expected but none was thrown", `refused?.inside`), nothing else.
- **Red on old (hosted): MEASURED** in the window — on the REVERT products the pin fails with exactly its four issues ("Issue recorded" from the body that ran; "an error was expected but none was thrown"; `refused?.inside`; `refused?.description`), the trait's other eight pins green; on the AFTER products it passes, and so does `aTestThatThrowsIsLetGoAndItsErrorStands`, whose nested scope the guard lets in.
- **What it changes for a whole run (READING, said for the gate):** nothing while the scheme runs one test at a time — row 2w's whole run with the sweep passed, which it could not have if two traited tests had overlapped. Under in-process parallelism (the report's option 4) every mounted test that overlapped another would now fail by name instead of being emptied silently.

**n4 — the typing wait fails by name at its bound (the disposition's first branch; the never-moved fallback goes with it).** `LibraryControlsGeometryTests.Rig.type`: when its wait's bound expires the test now fails through `#require` with the wait's own text (the act's event landed or not, the reads asked and listed, the theme, the last frames) — in every case. Before, a query that never moved waited the whole 10-s bound and then returned `false` with the failure text discarded, so the pin went on through `ask` with nothing in the log. **Which branch and why:** (1) H-1 — that was the rig's one wait whose expiry was not a failure; (2) no measured road reaches it: in every launch of unit 3's window the field's binding ran INSIDE the insert (each `[library rig typed]` line shows the query at the insert's return already holding the chunk), so the query always moved; (3) the road the pin's fallback is FOR is untouched — a later chunk replaces the field's text instead of adding to it (the field editor selects all when the field is made first responder again), the query moves to the chunk alone, the wait lands, and `type` returns `false` (`model.query != before + chunk`), so the pin asks the same text through the binding as before (six "typing fell back" lines a launch, unit 3's measurement). A host where keystrokes stopped reaching the binding would now say so by name instead of testing the binding silently (H-4: the pin holds at least what it held). The doc comment says what is true now; unit 3's S7 row is corrected in place. `type`'s other early `return false` (no field editor at all) is not a wait and is untouched. No pin is named for it and none applies: the never-moved road is reached by no measured leg, so a red-on-old would need a forcing knob the rig does not have; the window's evidence is the rig's suites green with the same six fallback lines a launch (PENDING).

### WINDOW PLAN — the round-1 fix window (every leg RUNS prebuilt products, `test-without-building`; no build, no source or scheme edit inside the window)

1. **The products.** AFTER: `App/Variorum/DerivedData/vx1261-final`, `build-for-testing` (scheme `Variorum`, `platform=macOS`, `Debug`) at `47eb7da89` — the code of all seven fixes; no probe (no `scratchpad/` folder exists). REVERT: `App/Variorum/DerivedData/vx1261-fixr`, the same tree with R-m1 and R-n3 applied in the working tree (above), built 02:05–02:08, restored. Every later commit is notes only (`git diff 47eb7da89 HEAD -- App` empty).
2. **Preconditions at the GO:** zero Variorum instances by both strict forms (`pgrep -lx Variorum`; `pgrep -lf "MacOS/Variorum$"`, read by path); `git status --porcelain` empty; `git diff 47eb7da89 HEAD -- App` empty; `uptime`; no other `xcodebuild`/`swift-build`/`swift-frontend`; the `Variorum-*.ips` count; Problem Reporter; the Debug defaults domain's top-level key count (1,388 at 02:12 — unit 2's windows read 1,389 by `defaults read … | grep -c ' = '`, a count that also takes in one nested key, so no key went; nothing of this session's touched it) *(corrected in place at ladder round 2, r2-n3; it said "one fewer than unit 2's windows read")*.
3. **The command, each leg:** unit 3's runner `notes/plans/vx-1261/probes/u3-leg.zsh.txt` UNCHANGED (sha256 `aaf4946c…`), driven in order by `probes/r1fix-w.zsh.txt` (the scratch copy identical but the scratch path), started in its own session (perl `POSIX::setsid`), polled for `R1FIX.alldone` in calls under three minutes: `xcodebuild test-without-building -xctestrun <products>/Build/Products/*.xctestrun -destination 'platform=macOS' -resultBundlePath "$W/LEG.xcresult" "${only[@]}" > "$W/LEG.log"`, then `Tools/assert-tests-ran "$W/LEG.xcresult" "$W/LEG.log" --expect-at-least <n>`; `LEG.meta` carries the tree, start/end `uptime`, other builds, instances by path at both ends, the `.ips` count at both ends, Problem Reporter, the run's line, restarts. `W=DerivedData/vx1261-final/w-r1fix`. No knob on any leg. The normal host; nothing activated.
4. **The legs, in this order, each predicted before it runs:**

| Leg | Products | TYPE names (count) | Expected | PREDICTED |
|---|---|---|---|---|
| OWN | AFTER | `(LeftWindowsLetGoTests LeftWindowsCoverageTests)` (2) | 16 executed (9 + 7), 0 skipped | GREEN: "✔ Test run with 16 tests in 2 suites passed after" about 5 s. The new and changed tests green: m1's `aRigThatMakesItsWindowThroughAPrivateMakerReachesItsUsers`, m4's `aSheetStillAttachedIsEnded`, n3's `aSecondTestEnteringWhileOneIsInsideIsStoppedByName`; the nested scope of `aTestThatThrowsIsLetGoAndItsErrorStands` let in (the guard does not refuse a test's own nested scope); the real-tree scan's line "left-windows coverage: 872 files, 316 make a window, 383 helpers, opt-outs none" and 0 uncovered (helpers 344 → 383 is m1's, measured standalone) |
| REVERT | REVERT | `(LeftWindowsLetGoTests LeftWindowsCoverageTests)` (2) | 16 executed, 0 skipped | **RED ON PURPOSE**, by exactly two tests: "✘ Test run with 16 tests in 2 suites failed after" about 5 s "with 6 issues." — `LeftWindowsCoverageTests.aRigThatMakesItsWindowThroughAPrivateMakerReachesItsUsers()` (2 issues: the window files are `Rig.swift` only; nothing uncovered) and `LeftWindowsLetGoTests.aSecondTestEnteringWhileOneIsInsideIsStoppedByName()` (4 issues: the second scope's body ran; no error thrown; `refused?.inside`; `refused?.description`). Everything else GREEN: the old scan still reads the target's 316 window files with 0 uncovered (the same set, standalone), and the trait's other eight pins hold (the sweep is the same code on both sides) |
| RIG | AFTER | `(LibraryControlsFlowRuleTests LibraryControlsStableWidthsTests LibraryControlsGeometryTests VX350NarrowLibraryTests LibraryControlsU3cProbe)` (5) — the rig's four suites and the env-gated probe suite in the same file | 26 executed, 3 skipped (the probe suite, no `VARIORUM_U3C_PROBE`) | GREEN: "✔ Test run with 29 tests in 5 suites passed after" about 71 s (unit 3's AFTER launches 71.0–71.1 s; not a timing claim here). n4's evidence in the log: eight `[library rig typed]` lines, six `[VX-175 U3b] … typing fell back to the binding` lines (the replacement road, unchanged), no "typing …: not landed" failure |
| CPH | AFTER | `(CommentPanelHostSuites)` (1) — its file's comment edited (m2) | 6 executed (passed 3, expected failures 3) | GREEN with VX-229's cells as known: "━ Test run with 6 tests in 3 suites passed after" about 42–47 s "with 9 known issues." (window 2 and row 2w read the same) |

5. **Red on purpose:** only REVERT, and only by the two named tests; a red anywhere else, in any leg, is a red to explain.
6. **Minutes, honestly:** the four legs' tests about 2 min, xcodebuild's launch and tail about 20–30 s a leg → about 4–5 min; **asking 10**. **QUIET: no** (verdict legs; no timing is compared). One host at a time.
7. **After the window:** `Tools/stage release --who vx-1261`; one result line per leg in the ENVIRONMENT TRAPS' form; the REVERT products deleted; `git status --porcelain` empty; then the final `build-for-testing` at the final SHA into `DerivedData/vx1261-final` (no probe: checked by `ls` of `scratchpad/` and `strings`/`nm` on the built `VariorumTests` for the probe names this run used).

### THE WINDOW, READ (MEASURED; GO from dec5, claim 02:11:34 for 10 min, released 02:14:50; no renew spent; no build inside the window; only the four listed legs)

**Machine:** at the claim zero Variorum instances by both strict forms; `git status --porcelain` empty at `1e462baea` (`git diff 47eb7da89 HEAD -- App` empty); no other build; 0 `Variorum-*.ips` in `DiagnosticReports`, 1 in its `Retired/` (from 2026-12-06 20:41, before this session); no Problem Reporter; the Debug defaults domain at 1,388 top-level keys; load 2.42 5.94 5.00 (the 5- and 15-minute figures still carrying the revert build). At the release: zero instances by both forms; 0 `.ips` newer than 02:11 anywhere under `DiagnosticReports` (the `Retired/` count unchanged at 1); no Problem Reporter; the Debug defaults at 1,388 top-level keys (no delta); load 2.62 4.37 4.52. No restart in any leg. Logs and bundles: `App/Variorum/DerivedData/vx1261-final/w-r1fix/` (ignored).

| Leg | Products | Start (load) → end (load) | The run's own line | `assert-tests-ran` | Against the prediction |
|---|---|---|---|---|---|
| OWN | AFTER `vx1261-final` | 02:11:43 (2.39) → 02:11:55 (2.73) | "✔ Test run with 16 tests in 2 suites passed after 4.480 seconds." | executed 16 of 16 expected (passed 16), skipped 0 — GREEN | as predicted: m1's fixture, m4's sheet test (0.753 s), n3's pin and the throwing pin (its nested scope let in) all pass; the scan's line "left-windows coverage: 872 files, 316 make a window, 383 helpers, opt-outs none", 0 uncovered |
| REVERT | REVERT `vx1261-fixr` | 02:11:55 (2.73) → 02:12:21 (3.07) | "✘ Test run with 16 tests in 2 suites failed after 3.875 seconds with 6 issues." | executed 16 of 16 expected (passed 14, failed 2), skipped 0 — RED, on purpose | **exactly as predicted**: failing `LeftWindowsCoverageTests.aRigThatMakesItsWindowThroughAPrivateMakerReachesItsUsers()` (2 issues, `:103` and `:105`) and `LeftWindowsLetGoTests.aSecondTestEnteringWhileOneIsInsideIsStoppedByName()` (4 issues, `:164` ×2, `:172`, `:173`); nothing else red |
| RIG | AFTER | 02:12:21 (3.07) → 02:13:44 (2.37) | "✔ Test run with 29 tests in 5 suites passed after 70.713 seconds." | executed 26 of 26 expected (passed 26), skipped 3 (the env-gated U3c probe suite's three tests) — GREEN | as predicted: 8 `[library rig typed]` lines, 6 "typing fell back to the binding" lines (the replacement road, unchanged), 0 "not landed and held still" |
| CPH | AFTER | 02:13:52 (2.34) → 02:14:44 (2.67) | "━ Test run with 6 tests in 3 suites passed after 41.811 seconds with 9 known issues." | executed 6 of 6 expected (passed 3, expected failures 3), skipped 0 — GREEN | as predicted: VX-229's nine known issues recorded as known; VX-257's suite passed |

**After the window:** `DerivedData/vx1261-fixr` and its build log deleted (nothing else deleted — the older product sets are the orchestrator's to prune); `git status --porcelain` empty; the scratch `u3-leg.zsh` and `r1fix-w.zsh` live only in the session's scratch folder (their texts are `probes/u3-leg.zsh.txt` and `probes/r1fix-w.zsh.txt`).

**THE FINAL PRODUCTS (MEASURED):** `App/Variorum/DerivedData/vx1261-final`, `build-for-testing` (scheme `Variorum`, `platform=macOS`, `Debug`) at `f35921122`, whose `App/` is `47eb7da89`'s (`git diff 47eb7da89 HEAD -- App` empty: every commit since is notes only) — `** TEST BUILD SUCCEEDED **` (02:16:39; incremental over the window's AFTER products, the same code). No probe in them: no `VariorumTests/scratchpad/` folder exists; `strings -a` on the built `VariorumTests` binary — 0 lines matching `U2CENSUS|U2BPROBE|U2PROBE|U1PROBE|ZZ VX-1261|VX1261_PROBE`; `nm` — 0 symbols matching `ZZVX1261|U2Census|U2bAProbe|U2bBProbe|U1Probe`. The fixes are in them: 41 `AnotherTestInside` symbols, the guard's text, and the names of m1's and n3's pins (one string each); the removed key-window pin's name: 0. The window's evidence (`w-r1fix/`) sits inside this folder and was not touched by the build.

### FOR THE ORCHESTRATOR

1. **The scan's three smaller shapes are still missed (MEASURED headless under m1; not in the disposition, so not handled).** Each was compiled into the scan standalone with a fixture; none exists in the target today (grep). For a ticket:
   - **A top-level closure stored in a `let` or `var` that makes a window**, e.g. `let makeOne = { _ = NSWindow(…) }` in one file and `makeOne()` in a suite of another file. The closure's own file is counted (it calls `NSWindow(` directly), but the scan records helpers only from DECLARATIONS that open braces (types, extensions, global functions), and a `let`/`var` opens none, so `makeOne` never becomes a helper and the calling file is not counted. Measured: the fixture's `LetUser.swift` was not a window file, its test not reported.
   - **A generic window class**, e.g. `final class GenericWindow<T>: NSWindow {}` and a suite constructing `GenericWindow<Int>(contentRect: …)`. `windowClasses(in:)` requires `:` right after the class's name, so a generic parameter list hides the superclass and `GenericWindow` is never a window class; and the construction site's `GenericWindow<Int>(` is not a name followed by `(`. Measured: the fixture's user was not a window file.
   - **An initializer called on an inferred type**, e.g. `let w: NSWindow = .init(contentRect: …)`. The call is `.init(` after a dot, which the scan skips (a member access); the type name stands before `=`, not before `(`. Measured: the fixture's file was not a window file.
   The trait's header ("fails by name for any test in a file that makes a window") and the scan's header define "makes a window" by the shapes they read; neither names these three. Whether to handle them or say them in the headers is yours (it was not disposed here).
2. **Unit 3's record, S7 row, corrected in place under n4** (one marked clause: the never-moved road now fails by name), and **unit 2's record's pin list marked under n1** — outside the two records m2 and n2 name, said here so the edit is seen; nothing else in either changed.
3. **n3's guard changes what a parallel run would do (READING, for the report's option 4 and the gate):** under the scheme's one-test-at-a-time runs it never fires (this window, and the scratch package's serial run). If in-process parallelism is ever turned on, every mounted test that enters while another mounted test is inside fails by name with `AnotherTestInside` before its body runs, instead of the silent emptying the reviewer traced. The report's option 4 would need the trait reworked, and the guard now makes that loud.
4. **n4 has no red-on-old pin:** the road it changes (the keystrokes never reaching the field's binding) is reached by no measured leg and the rig has no knob to force it; the window shows the road the pin's fallback exists for unchanged (six fallback lines, eight typed lines).
5. **The Debug defaults domain read 1,388 top-level keys** before and after this window, against 1,389 in unit 2's windows. No key went: the two numbers are two ways of counting. 1,389 is `defaults read io.lduarte.Variorum.debug | grep -c ' = '` (the method unit 1's and unit 3's records name), which counts every top-level key and also the one key nested inside AppKit's `"NSToolbar Configuration com.apple.NSColorPanel"` dictionary; 1,388 is the domain's top-level keys (what `defaults export` holds). Nothing of this session wrote the domain. *(Corrected in place at ladder round 2, r2-n3, measured there; it said "One key went between those windows and this one … Not traced".)*

### NOT VERIFIED (by this session)

- No whole-Mac run: the guard (n3) and the scan's new rule (m1) are read on this window's 9 + 7 + 26 + 6 tests and the standalone scan over the real tree, not on a whole run. The gate's whole runs are the first that will (A-1261-7).
- No activated leg: constraint (e) after n1 rests on window 2's ACT-A and the gate's activated run, neither re-run here.
- m4's wait was never seen to expire, and n4's by-name failure was never seen to fire (no leg reaches either road).
- The three smaller shapes were measured only on fixtures, standalone.

## ROUND 2

**Reviewer:** Opus, cold, `notes/REVIEW_PROMPT.md` verbatim. **Reviewed SHA:** `6fe27ec08` (branch `vx-1261-faster-test-runs`; merge base with `origin/main` `fcaac2623`; its code is `47eb7da89`'s — `git diff 47eb7da89 HEAD -- App Tools Sources` is empty). **Seams: none.** Every code change is under `App/Variorum/VariorumTests/`. The diff touches no editor-seam file (`BlockRangeIndex`, `EditorTextView`, `PaneTextAuthority`, `PaneSurface`), nothing under `Sources/VariorumCore/Sync/`, no custody or keychain code, no schema and no default's meaning. So SyncSpec, the sync postmortem, CastleRules and TEXTKIT2_NOTES were not owed in full. **Anchor:** ROUND 1's findings, its DISPOSITIONS and the ROUND 1 FIXES record above.

**What I ran (read-only):**
- `git diff origin/main...HEAD` whole, and `git diff 6a19ec93d HEAD` (round 1's fixes).
- A script over the `-U0` diff of the 312 one-line files: it strips the trait from each added line and compares the result with the removed line.
- The expectation lines of `LibraryControlsFlowTests.swift`, main against HEAD.
- `LeftWindowsCoverage.swift` compiled standalone (`swiftc -O`, my scratch folder) over the target at HEAD, and over a fixture of the three smaller shapes.
- Greps of the kept logs: `vx1261-final/w-r1fix/` (OWN, REVERT, RIG, CPH) and `vx1261-evidence/whole-u2/`.
- Greps of the product's teardown roads (`onDisappear`, `teardown()`, `CommandRouter.unregisterDetail`, the per-note memory writers, `.standard` writers) and of the ObjectIdentifier-keyed DEBUG oracles.
- `defaults read` and `defaults export` of the Debug domain, both read-only (finding r2-n3).

No hosted test was run and the stage was not used.

### BLOCKER / MAJOR

None.

### MINOR

**r2-m1 · [MINOR] · `notes/plans/vx-1261/report-more-than-one-process.md:72–75` (option 4), with `:16` · Option 4's "what it does, measured" describes the tree from before round 1's n3 guard. On the tree that merges, the same switch would stop many more tests than the three it reports.**
- **Evidence (TRACED + the kept records).**
  - Leg C ran on `DerivedData/vx1261-u3`, built at `ca4db55ad` (`unit-5-processes.md:81`). That is before `2e866a9a9`, the commit that added the guard.
  - On the merging tree, `LeftWindows.enterScope` (`LeftWindowsLetGo.swift:97–101`) throws `AnotherTestInside` for any test that enters from outside every scope while another scope is open.
  - In leg C all six suites started at once in one host (`unit-5-processes.md:140`).
  - Its two mounted suites both carry the trait: `BookIndexColumnHeightsTests.swift:92` and `MembershipChoiceTests.swift:122`.
  - So on this tree, every test of either suite that starts while a test of the other is inside is refused by name before its body runs. That is not "three of them failed in a small try". The pure suites carry no trait and are unaffected.
- **Why it matters.** Option 4 is the one-flag option on her list, and this line is its evidence for a call only she makes. It is the same class as round 1's M1 (a premise the run's own later change altered). The stake is smaller: the option's conclusion (a large rewrite) does not flip. The fix record's FOR THE ORCHESTRATOR 3 already words the change; the report does not carry it.
- Record-class: no pin applies.
- **Fix:**
  - Option 4: say leg C ran before the guard. On the tree that merges, the switch stops every window test that starts while another is running, by name, before its body runs.
  - `:16` "assumes one test at a time in a process" → "assumes, and since this run's last fixes enforces by name, one test at a time in a process".

### NIT

**r2-n1 · [NIT] · `App/Variorum/VariorumTests/CommentPanelHostLifecycleTests.swift:17` · m2's residual: "each time a test awaits, AppKit's window work autoreleases every window" is still in the header.**
- It is the same unmeasured per-await generalization m2 reworded at `LeftWindowsLetGo.swift:9–12`: "Each time a test awaits" became "While a test awaits … (three awaited yields in the measured cases; fewer was not measured)".
- Round 1's m2 named this file only at `:134` (fixed). The header line was not named, so it was not touched.
- Unit 2's record keeps "every time a test awaits" in its mechanism paragraph, but qualifies it in the next sentence.
- **Fix:** the same caveat, comments only (SAME by the kept stripper).

**r2-n2 · [NIT] · `App/Variorum/VariorumTests/LeftWindowsCoverage.swift:10–15` and `LeftWindowsLetGo.swift:36–37` · The scan's three smaller shapes are still undisposed (the fix record's FOR THE ORCHESTRATOR 1), and both headers claim more than the scan reads.**
- **Reproduced at HEAD.**
  - My standalone build over the target: "files 872 window 316 helpers 383 uncovered 0 unparsed []".
  - The fixture held: a generic `class GenericWindow<T>: NSWindow` with a suite constructing `GenericWindow<Int>(…)`; a top-level `let makeOne = { _ = NSWindow(…) }` with a suite calling `makeOne()`; and `let w: NSWindow = .init(…)`.
  - The scan found only the closure's own file (plus a control file using `NSWindow(contentViewController:)`). The three users were not found.
- **Where the headers overclaim.**
  - `windowClasses(in:)` (`:286–287`) requires `:` right after the class's name, so a generic class is missed. The scan's header line "or the initializer of a window class the target declares" is therefore false for a generic class.
  - The trait's header, "fails by name for any test in a file that makes a window", is false for all three shapes.
- **Today:** none of the three exists in the target (the fix session's grep; my run shows 0 uncovered). No bug today, so no pin today.
- **Fix:** a disposition is owed. Either handle the generic class (one fixture, red on the old scan, pins it) and name the other two in the scan's header, or name all three there. Either way, narrow the trait's header to "a file the scan reads as making one".

**r2-n3 · [NIT] · the fix record's FOR THE ORCHESTRATOR 5 ("One key went between those windows and this one … Not traced"), with its window's "1,388 keys" · No key went: the two numbers come from two ways of counting.**
- MEASURED by me, read-only, 2026-12-07, on the same domain in the same minute:
  - `defaults read io.lduarte.Variorum.debug | grep -c ' = '` gives 1,389. That is unit 1's method (`unit-1-profile.md:383`), and units 2 and 3 quote the same 1,389.
  - The top-level keys of a `defaults export` of the domain number 1,388.
- Unit 5's record already says so (`unit-5-processes.md:124`: "dec5 counted 1,389 by its own read; the export holds 1,388").
- **Fix:** say that no key went, and name the counting method beside every key count in the records (or settle on one method).

**r2-n4 · [NIT] · `notes/plans/vx-1261-faster-test-runs.md:127` (F-1261-4) · The VX-953 test is named under the wrong type.**
- F-1261-4 names it `TakesExpansionMemoryTests.theWalksNoteLandsOnceAndStays(_:)`. Its suite is `TakesSeededEntryLandingTests` (`TakesExpansionMemoryTests.swift:634`; the test is at `:899`).
- An `-only-testing` built from that line runs zero tests silently, which is the plan's own ENVIRONMENT TRAP.
- F-1261-8, row 2w and the bisect brief name it right.
- **Fix:** put the type name in place.

**r2-n5 · [NIT] · `notes/plans/vx-1261/report-more-than-one-process.md:81–82` · Question 1's third answer and question 2 ask the same thing.**
- Q1 offers "Yes, with small test-only changes in the app". Q2 asks whether the app may carry those lines.
- Two answers to one choice can disagree: "kept apart by a list only" on Q1 and "yes" on Q2.
- The page says each question can be answered on its own (focus 9).
- **Fix:** Q1 asks split or not; Q2 carries the app-lines choice. Or Q1 keeps its three answers and Q2 goes.

### ROUND 1's FIXES, re-checked

- **M1 (the orchestrator's): holds.**
  - HER BUNDLE's LEADS item now says: red alone, green in every whole run, cause unknown, no pin.
  - Its L4 item gives the stake as about 15–30 s a whole run.
  - F-1261-8's slow-turns sentence is corrected in place against F-1261-10.
  - A-1261-9's L4 line agrees.
  - The tail figures match `whole-u2/meta.txt`: 22:37:34 → 23:26:57 against the run line's 2,932.7 s.
- **m1: holds.**
  - A private window-maker is a helper of its own file only (`LeftWindowsCoverage.swift:301–323`). A non-private declaration that calls it becomes a global helper. The private name never leaves its file, so `Namesake.swift` stays out.
  - The pin is red on the REVERT products by exactly its two expectations (`LeftWindowsCoverageTests.swift:103`, `:105`, read in `REVERT.log`) and green on the AFTER products.
  - The real tree's window-file set is unchanged (my run: 316, 0 uncovered).
- **m2: holds in the two comments and two records it named.** Exception r2-n1.
- **m3 (the orchestrator's): holds.**
  - "since the test target was made in July; no decision to make it so is on record" is true: `parallelizable = "NO"` arrived with `b18ce7fcd`, 2026-07-06, "author's pre-created app target".
- **m4: holds.**
  - The premise is a `#require` (`LeftWindowsLetGoTests.swift:261`).
  - The sheet's coming off is waited for with `HostedEventWait.until` under the shared bound. Its expiry is a `#require` naming the wait, apart from the claim (`:265–269`).
  - The claim's synchronous half is read right after the sweep.
  - Keeping the pre-sweep content view for the turns is correct: `parent.contentView!` after the sweep would trap.
  - The three presentation turns before the premise are the one fixed count left. They fail as the premise, by name.
- **n1: holds.**
  - The hollow pin is gone.
  - Constraint (e) is said to rest on window 2's ACT-A and the gate's activated run, both before n3's guard. The gate's activated leg is the first activated reading of the guard.
- **n2: holds.** The three lines are corrected in place and marked.
- **n3: holds.** Traced:
  - A recursive suite trait gets a scope per test case (the default `scopeProvider` returns nil for the suite itself). So each case enters from a task outside every scope.
  - A second scope inside a running test (a doubled trait instance, or the pins' explicit `provideScope`) sees `inside` through `$inside.withValue(true)` around `function()`, and is let in.
  - `leaveScope` runs on both the return and the throw path.
  - A refused test throws before its snapshot, so it neither sweeps nor is swept.
  - Hosted evidence, read in `OWN.log`: the parameterized `eachCaseIsLetGoBeforeTheNext(_:)` ran its three cases in turn under the guard and passed. The throwing pin's nested scope was let in. RIG's and CPH's parameterized suites passed too.
  - Red on old, read in `REVERT.log`: exactly the pin's four issues (`:164` ×2, `:172`, `:173`).
- **n4: holds.**
  - `Rig.type` now fails by name at its bound in every case (`LibraryControlsFlowTests.swift:771`). Main's version (`origin/main`, `:600–611`) returned false for a query that never moved and fell back.
  - So the pin now holds more than main's, never less (H-4).
  - The replacement road still returns false (`:772`). RIG's log shows six fallback lines, as unit 3 measured.

### CLEAN BILL (each Review focus named)

- **Focus 1 — waits.**
  - Every wait the run changed waits for its event under `HostedEventWait.bound`.
  - The rig's `wait` (`LibraryControlsFlowTests.swift:623–650`) waits for three things: the act's own event; `catalogLanded`; and the frames and model facts equal across one more forced draw. After n4, every wait of the rig fails by name: through `settle` (`:668–671`) and through `type` (`:771`).
  - m4's wait is `HostedEventWait.until`.
  - No shorter sleep and no smaller turn count against a clock was introduced.
- **Focus 2 — nothing pins less.**
  - Every `#expect`/`#require` line of main's `LibraryControlsFlowTests.swift` is in HEAD's (91 → 93). The two added lines are the rig's failure `#require`s.
  - In the 312 one-line files, every hunk is the trait alone, with six exceptions:
    - five comment hunks: `CommentPanelHostLifecycleTests.swift` ×4 and `TakesEntryBandTests.swift` ×1;
    - `@Suite(.leftWindowsLetGo)` on `TakePaneMeasureTests`, an implicit suite before (an unnamed `@Suite` keeps the type's name).
- **Focus 3 — the teardown hides no leak, crash or state.** I traced what the sweep's late disappearance runs after a test's body:
  - **The per-note memory.** The detail's `onDisappear` → `CommandRouter.unregisterDetail` persists the leaving note's current block to the shared per-note memory suite (`CommandRouter.swift:155`, `CurrentBlockMemory.persist`). That is the app's own write when a note leaves the screen, and `remember` already wrote that key at the block change. Only the offset can be fresher.
  - **The test's own session.** Write's, Takes' and Canvas' teardowns write only to the test's own session and in-memory store (`EditorViewModel.swift:648–699`, `TakesViewModel.swift:647–659`, `CanvasViewModel.swift:176–184`). Their flush Tasks land in the next test's first awaits, against the old session.
  - **Standard defaults.** No product `.standard` writer sits on a teardown road (grep).
  - **Read's landing story.** Read's `landing.end()` writes no story line (`HostedEventWait.swift`'s note on `readEditLandingEnded`).
  - **Address reuse.** The sweep now frees boards whose addresses a later board may reuse. `ArrivalFlashOracle`'s three readers each `reset()` first (`RestoreLandingTests.swift:259`, `ModeSwitchFeelTests.swift:406`, `TakesEntryBandTests.swift:518`, `:552`, `:575`, `:610`). The other identity-keyed oracles release by owner or by session on disappear (`HelperViewOracle.release`, `TourOfferCardOracle.release(owner:)`, `BoardCommentFaceOracle`).
  - **Known issues.** VX-229's cells still record their known issue: CPH "━ Test run with 6 tests in 3 suites passed after 41.811 seconds with 9 known issues.".
  - **Crashes.** A crash at teardown would show as a restart, and row 2w had none (`meta.txt`: "restarts: 0", "ips at end: 0").
- **Focus 4 — split and parallel untouched.**
  - `git diff --name-only origin/main...HEAD` lists only `App/Variorum/VariorumTests/` and `notes/plans/vx-1261*`. The schemes, the project file, `Package.swift` and `Tools/` are byte-identical. No test plan exists.
  - `parallelizable = "NO"` stands (`Variorum.xcscheme:34`).
  - The guard changes no setting. Under the serial scheme it never fires (OWN, RIG, CPH).
- **Focus 5 — fence.** No product file, canon, skill, CLAUDE.md, QUESTIONS, TICKETS or AppSpecRecord changed.
- **Focus 6 — numbers.** I read the fix window's four result lines in their logs, and they match the record:
  - OWN: "✔ Test run with 16 tests in 2 suites passed after 4.480 seconds."
  - REVERT: "✘ Test run with 16 tests in 2 suites failed after 3.875 seconds with 6 issues."
  - RIG: "✔ Test run with 29 tests in 5 suites passed after 70.713 seconds."
  - CPH: "━ Test run with 6 tests in 3 suites passed after 41.811 seconds with 9 known issues."
  - `OWN.meta` names tree `1e462baea`, whose App equals `47eb7da89`'s.
  - `whole-u2/meta.txt` quotes "━ Test run with 6967 tests in 1218 suites passed after 2932.726 seconds with 16 known issues.", with 0 restarts and 0 `.ips`.
  - Predictions are marked as predictions. Exception: r2-m1's stale line.
- **Focus 7 — comments.**
  - The round-1 comment edits follow the rule: what is true now, one pointer, no ids.
  - Measured AppKit mechanism notes and oracle explanations are kept.
  - The n3 error text and the trait's header say the same thing.
  - Exception: r2-n1.
- **Focus 8 — `Tools/`.** No script was added or changed.
- **Focus 9 — the report.**
  - Measured and reading are marked line by line.
  - Four options are offered without a choice.
  - m3's line is now verified.
  - Exceptions: r2-m1 and r2-n5.

**NOT VERIFIED by me (said for the gate):**
- **The activated host.** The Library rig after L2, before or after n4, has run only in the normal host (unit 3's window and the fix window). n3's guard has never run activated. The gate's activated leg is the first activated reading of both. A difference would now show as a named red, not a silent fallback.
- **Whole runs.** No whole run has carried the guard or the new scan rule yet.

### DISPOSITIONS — round 2 (the orchestrator, 2026-12-07; no BLOCKER and no MAJOR, so this is the ladder's final round — its fixes get the orchestrator's line-by-line check against each finding)

- **r2-m1 — ACCEPTED; fixed by the orchestrator (the report).** Option 4 now says its try ran before the teardown's guard and what the switch would do on the tree that merges; the "what a whole run costs" line says the teardown now says so by name.
- **r2-n1 — ACCEPTED; the comment session.** `CommentPanelHostLifecycleTests.swift`'s header line takes the same caveat m2 gave the trait's file: what was measured is a test that awaited (three yields), not "each time a test awaits".
- **r2-n2 — ACCEPTED as words; the handling is a ticket.** Both headers (`LeftWindowsCoverage.swift`, `LeftWindowsLetGo.swift`) name the three shapes the scan does not see — a generic window class, a top-level closure that makes a window, an initializer on an inferred type — and say none is in the target; teaching the scan to see them is a Debt ticket filed at the closeout (it changes the scan's parser, which wants its own fixtures and its own review, not a final-round edit).
- **r2-n3 — ACCEPTED; the comment session corrects the fix record in place:** no key went; 1,389 is `defaults read | grep -c ' = '`, 1,388 is the top-level keys of `defaults export`.
- **r2-n4 — ACCEPTED; fixed by the orchestrator (the plan's F-1261-4):** the type is `TakesSeededEntryLandingTests`. The first comment on VX-953 carries the same slip and is corrected on the ticket at the closeout.
- **r2-n5 — ACCEPTED; fixed by the orchestrator (the report):** question 1 is yes or no; question 2 is the list against the app's lines.

### ROUND 2 COMMENT SESSION BRIEF (a fresh implementer; COMMENTS AND ONE RECORD ONLY — no code line)

Read: CLAUDE.md's "Comments in code" · this file's ROUND 2 findings r2-n1, r2-n2, r2-n3 and their dispositions · `notes/plans/vx-1261-faster-test-runs.md`'s F-1261-6 (the measured fact) and ENVIRONMENT TRAPS. Do exactly three things: (1) r2-n1's comment in `CommentPanelHostLifecycleTests.swift`; (2) r2-n2's sentences in the two headers; (3) r2-n3's correction in this file's ROUND 1 FIXES, in place. Prove comments-only with the kept stripper (`notes/plans/vx-1261/probes/comment-strip.py.txt`: SAME for each Swift file). Then `build-for-testing` (scheme `Variorum`, `platform=macOS`, `Debug`) into `DerivedData/vx1261-final` at the final SHA; say how you checked no probe is in it and that the coverage scan's headless reading is still 0 uncovered. No stage window is owed for a comment-only change. Record: a "ROUND 2 FIXES" section at the end of this file. Do not edit the plan file or the report.

## ROUND 2 FIXES (the comment session: Opus implementer, fresh; comments and this record only — no code line)

**NOT DONE (kept current):** the other records' key counts (units 1, 2, 3 and 5) are not touched, because the disposition names this file's ROUND 1 FIXES only. Teaching the scan the shapes is not done either (the closeout's Debt ticket). No hosted run and no stage window: none is owed for comments, and the edited suites were not run. The plan file and the report are not touched here. Everything disposed to this session has landed, and so has the orchestrator's correction to r2-n2 (the absence clause out of both headers). The final products are rebuilt at the correction's SHA `62a932d59` (P2).

**Pre-fix tree:** `4a788f4af` (code = `47eb7da89`'s: `git diff 47eb7da89 4a788f4af -- App Tools Sources` empty).

### LIVE STATUS

| Finding | What lands | State |
|---|---|---|
| r2-n1 | `CommentPanelHostLifecycleTests.swift`'s header: "each time a test awaits" → "while a test awaits", with the caveat the trait's header carries (three awaited yields in the measured cases; fewer was not measured) | DONE (`de207ef17`) — SAME by the kept stripper |
| r2-n2 | both headers name the three shapes the scan does not see and say none is in the target; the trait's header narrowed to a file the scan reads as making a window | DONE (`52e085d93`) — SAME by the kept stripper ×2; each shape MEASURED unseen on the scan compiled standalone; the absence re-grepped |
| r2-n3 | ROUND 1 FIXES corrected in place: no key went; 1,389 and 1,388 are two counting methods | DONE (`eef253bc0`) — words only; the two methods MEASURED on the same domain in the same second, the one extra line found |
| P | the stripper over the three Swift files against `4a788f4af`; the scan headless over the target; the final `build-for-testing` into `DerivedData/vx1261-final`, no probe | DONE (`4f20717f4`) — SAME ×3; 872 files, 316 window files, 0 uncovered; `** TEST BUILD SUCCEEDED **` at `eef253bc0`, no probe. Superseded as the final products by P2 |
| r2-n2′ | the orchestrator's correction: "none is in this target" out of both headers (an absence claim no pin derives — CLAUDE.md's comment rule); the grep's absence stays in this record, dated | DONE (`62a932d59`) — SAME by the kept stripper ×2 against `4a788f4af` |
| P2 | the final `build-for-testing` into `DerivedData/vx1261-final` at the correction's SHA, the same no-probe check | DONE (this commit) — `** TEST BUILD SUCCEEDED **` at `62a932d59`; no probe; the scan headless 872 · 316 · 0 uncovered |

### Per finding

**r2-n1 — the comments panel's host header (as disposed).** Words only; no pin applies. `CommentPanelHostLifecycleTests.swift`'s header, the sentence on why the runner keeps the dismissed hosts' panels: "each time a test awaits, AppKit's window work autoreleases every window — … — into the runner's never-popped main-thread pool, which no pool of this rig reaches (`notes/plans/vx-1261/unit-2-leftovers.md`, PIECE 1)" → "while a test awaits, AppKit's window work autoreleases every window — … — into the runner's never-popped main-thread pool, which no pool of this rig reaches (three awaited yields in the measured cases; fewer was not measured — `notes/plans/vx-1261/unit-2-leftovers.md`, PIECE 1)". The caveat is the trait's header's, word for word (F-1261-6: three yields in the measured variants; fewer was not measured). Kept stripper against `4a788f4af`: "SAME     App/Variorum/VariorumTests/CommentPanelHostLifecycleTests.swift (comment lines 172 -> 173; lines 667 -> 668)", exit 0.

**r2-n2 — the scan's three unseen shapes, said in both headers (as disposed: words; teaching the scan is the closeout's Debt ticket).**
- **The scan's header** (`LeftWindowsCoverage.swift`): "or the initializer of a window class the target declares" → "or the initializer of a window class the target declares (the generic ones aside, below)"; and a new paragraph names the three shapes and why each is unseen — a generic window class and every class below one (a class is read as a window class only when `:` follows its name, and `W<Int>(` is no name followed by `(`); a top-level closure stored in a `let` or `var` that makes a window (its own file is counted, but a stored closure is no declaration, so it never becomes a helper and its callers' files are not counted); an initializer called on an inferred type, `let w: NSWindow = .init(…)` (a member access, the type before `=`, so a file whose only window is made this way is not counted) — and says none is in this target.
- **The trait's header** (`LeftWindowsLetGo.swift`): "fails by name for any test in a file that makes a window when no suite around it carries the trait." → "fails by name for any test in a file the scan reads as making a window when no suite around it carries the trait. The scan does not see a generic window class, a top-level closure that makes a window or an initializer called on an inferred type, and none is in this target (`LeftWindowsCoverage`'s header says why)."
- **Each shape MEASURED unseen** (the scan file compiled standalone with `swiftc -O` in the session's scratch folder, before and after the edit — the same code): a fixture of ten files — `GenericWindow<T>: NSWindow` and a suite constructing `GenericWindow<Int>(…)`; `BelowGeneric: GenericWindow<Int>` and a suite constructing it (the "every class below one" clause, beyond the reviewer's three); a top-level `let makeOne = { _ = NSWindow(…) }` and a suite calling `makeOne()`; a suite making `let w: NSWindow = .init(…)`; controls `NSWindow(contentViewController:)` and a plain `PlainSub: NSWindow` with its user — reads "windowFiles [\"Control.swift\", \"LetClosure.swift\", \"PlainSubUser.swift\"] uncovered [\"c\", \"p\"]": both controls found, the closure's own file counted, the four unseen users not.
- **None in this target (MEASURED by grep on 2026-12-07 at `52e085d93`, not by a pin — so it is said here and not in the headers):** the target's generic classes are five private `Box<…>` holders with no superclass; the one class below a generic parent is `CountingHost: NSHostingView<AnyView>` (no window); the two top-level stored closures (`KeychainOffMainTests.swift`'s `noNetwork`, `MCPGrantSheetTests.swift`'s `utc`) make no window; no inferred `.init(` in the target makes a window (the window-shaped arguments `contentRect`, `backing`, `styleMask`, `contentViewController` never follow one, single- or multi-line; the one `NSPanel.init(` is a fixture's string literal, with its type named).
- Kept stripper against `de207ef17`: "SAME     App/Variorum/VariorumTests/LeftWindowsCoverage.swift (comment lines 40 -> 49; lines 357 -> 366)" and "SAME     App/Variorum/VariorumTests/LeftWindowsLetGo.swift (comment lines 57 -> 59; lines 159 -> 161)", exit 0.

**r2-n2′ — the orchestrator's correction: the absence claim out of both headers.** The disposition's "say none is in the target" put an absence claim no pin derives into code, which CLAUDE.md's comment rule keeps out (this record's FOR THE ORCHESTRATOR 1). The orchestrator ruled it out of both headers, changing nothing else. The two sentences now stand as:
- `LeftWindowsCoverage.swift`: "Three shapes make a window the scan does not see." (it was "Three shapes make a window the scan does not see, and none is in this target.")
- `LeftWindowsLetGo.swift`: "The scan does not see a generic window class, a top-level closure that makes a window or an initializer called on an inferred type (`LeftWindowsCoverage`'s header says why)." (it was "…an initializer called on an inferred type, and none is in this target (`LeftWindowsCoverage`'s header says why).")
- The absence stays in this record only, dated, in r2-n2's "None in this target" line above. No file of the target says "none is in this target" (grep).
- Kept stripper against the pre-fix tree `4a788f4af`: "SAME     App/Variorum/VariorumTests/LeftWindowsCoverage.swift (comment lines 40 -> 49; lines 357 -> 366)" and "SAME     App/Variorum/VariorumTests/LeftWindowsLetGo.swift (comment lines 57 -> 59; lines 159 -> 161)", exit 0.

**r2-n3 — the key counts, corrected in place in ROUND 1 FIXES (as disposed).** Words only; no pin applies.
- **MEASURED** (read-only on `io.lduarte.Variorum.debug`, nothing written to the domain, 02:35:45 — the same second for both): `defaults read io.lduarte.Variorum.debug | grep -c ' = '` gives 1,389; the top-level keys of `defaults export io.lduarte.Variorum.debug <file>` number 1,388. The extra line, found by indentation: 1,388 of the counted lines sit at the top level (four spaces) and one sits a level deeper, `"TB Is Shown" = 1;`, inside AppKit's `"NSToolbar Configuration com.apple.NSColorPanel"` dictionary. So the grep counts every top-level key plus that one nested key, and 1,389 and 1,388 are one count by two methods.
- **In place, each marked as corrected at round 2:** the WINDOW PLAN's precondition (2) — "1,388 at 02:12 — one fewer than unit 2's windows read" now says unit 2's 1,389 is the grep count, which also takes in one nested key, so no key went; FOR THE ORCHESTRATOR 5 — "One key went between those windows and this one … Not traced" now says no key went and names both methods and the nested key. Unmarked, two words: the window's release reading "the Debug defaults at 1,388 keys" now says "top-level keys", so every count in ROUND 1 FIXES names its method beside it (the reviewer's fix).

### The proof and the final products (MEASURED, headless; no stage)

- **Comments only.** `git diff --name-only 4a788f4af eef253bc0` lists the three Swift files and this record, nothing else. The kept stripper (`probes/comment-strip.py.txt`) against the pre-fix tree `4a788f4af` reads "SAME     App/Variorum/VariorumTests/CommentPanelHostLifecycleTests.swift (comment lines 172 -> 173; lines 667 -> 668)", "SAME     App/Variorum/VariorumTests/LeftWindowsCoverage.swift (comment lines 40 -> 49; lines 357 -> 366)" and "SAME     App/Variorum/VariorumTests/LeftWindowsLetGo.swift (comment lines 57 -> 59; lines 159 -> 161)", exit 0. The same three are SAME against round 1's code tree `47eb7da89`. `git diff --name-only 47eb7da89 eef253bc0 -- App Tools Sources` lists only those three files.
- **The coverage scan, headless.** `LeftWindowsCoverage.swift` at `eef253bc0` was compiled standalone with `swiftc -O` in the session's scratch folder. It ran over the target's sources with `scratchpad/` skipped, as the real-tree test runs it: "real: files 872 window 316 helpers 383 uncovered 0 unparsed []". The window-file set is identical, by `diff`, to the same scan built from the pre-edit file. It matches round 2's reviewer ("files 872 window 316 helpers 383 uncovered 0 unparsed []") and the round-1 window's hosted line (872 files, 316 window files, 383 helpers, 0 uncovered).
- **The final products.** `App/Variorum/DerivedData/vx1261-final` was built with `build-for-testing` (scheme `Variorum`, `platform=macOS`, `Debug`) at `eef253bc0`, from 02:37:26 to 02:38:14 (incremental; load 1.98 2.17 2.64 at the start; no other build running): `** TEST BUILD SUCCEEDED **`. The three edited files were recompiled. The build has no warning in an edited file: its one compiler warning is `SurfaceSizeMemoryTests.swift`'s, which is not touched here. Log: `DerivedData/vx1261-final-r2-build.log` (ignored).
  - **No probe in the products.** No `VariorumTests/scratchpad/` folder exists. On the built `VariorumTests` binary (stamped 02:38:13), `strings -a` finds 0 lines matching `U2CENSUS|U2BPROBE|U2PROBE|U1PROBE|ZZ VX-1261|VX1261_PROBE`, and `nm` finds 0 symbols matching `ZZVX1261|U2Census|U2bAProbe|U2bBProbe|U1Probe`.
  - **Round 1's fixes are in the products:** 41 `AnotherTestInside` symbols, and one string each for m1's and n3's pin names.
  - **Nothing deleted:** the round-1 window's evidence (`vx1261-final/w-r1fix/`) and `DerivedData/vx1261-evidence` are untouched.
- **The final SHA** is the commit that lands this section. It is notes only on top of `eef253bc0`, so the products are its code. *(Superseded by P2 below: the products were rebuilt at `62a932d59`.)*
- **P2 — the products rebuilt at the orchestrator's correction (MEASURED).** `App/Variorum/DerivedData/vx1261-final` was rebuilt with `build-for-testing` (scheme `Variorum`, `platform=macOS`, `Debug`) at `62a932d59`, from 02:40:52 to 02:41:34 (incremental; load 2.25 2.19 2.53 at the start; no other build running): `** TEST BUILD SUCCEEDED **`. Both edited files were recompiled, and neither has a warning; the one compiler warning is still `SurfaceSizeMemoryTests.swift`'s. Log: `DerivedData/vx1261-final-r2b-build.log` (ignored).
  - **No probe:** no `VariorumTests/scratchpad/` folder exists. On the rebuilt `VariorumTests` binary (stamped 02:41:33), `strings -a` finds 0 lines matching the probe pattern above and `nm` finds 0 probe symbols.
  - **Round 1's fixes are in it:** 41 `AnotherTestInside` symbols, and one string each for m1's and n3's pin names.
  - **The scan, headless, from the file at `62a932d59`:** "real: files 872 window 316 helpers 383 uncovered 0 unparsed []", the window-file set identical by `diff`.
  - **Nothing deleted:** `vx1261-final/w-r1fix/` and `DerivedData/vx1261-evidence` are untouched.
  - **The final SHA** is the commit that lands this paragraph. It is notes only on top of `62a932d59`, so the products are its code.

### FOR THE ORCHESTRATOR

1. **"none is in this target" in both headers is an inventory claim no pin derives.** CLAUDE.md's comment rule names that class: "counts or caller inventories no pin derives". It was written because the disposition asked for it, and it rests on this session's grep (above). **Settled:** the orchestrator ruled it out of both headers (r2-n2′ above); the absence stays in this record, dated.
2. **The scan's header names a fourth case beside the reviewer's three:** every class below a generic window class. It is MEASURED unseen: `BelowGeneric: GenericWindow<Int>` and its user. It is the same root as the generic class (the parent's name stops at `<`), so the header folds it into that shape. The Debt ticket's fixtures should carry it.
3. **Outside this session's three edits, not acted on:** `CommentPanelHostLifecycleTests.swift`'s header still carries a date and batch and window ids from before this run ("2026-10-14", "U5", "u5b", "u5c", "W1"). A-1261-15 scoped this run's comment pass to claims it falsified, so these are named here only.
