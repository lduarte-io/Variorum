# Ladder round 1 — findings (VX-1387)

Reviewed: `git diff origin/vx-1324-what-ran-green...vx-1387-closing-wave-2` at `971eb0761` (base `78c121df6`). The diff touches the MCP door's handshake (`notes/MCPSpec.md` read in full first); no `Sync/`, custody, schema, protection or editor-seam line. COMPLETE.

**0 BLOCKER · 0 MAJOR · 5 MINOR · 4 NIT.** Findings 1 to 4 bear on the shared run and are cheapest to fix before it.

"Reproduced" means: run by this reviewer from a throwaway script outside the repo, over the pins file's own made-up target, against the committed tool. Nothing hosted was run.

## MINOR

### 1. MINOR · `Tools/hosted-run-parts` `Whole.outcome` / `part_lines` · the summary line hides a crash or a red in a part that is itself INCOMPLETE

- **What.** `part_lines` returns `INCOMPLETE` whenever `part.why` is not empty and drops `part.code`. `outcome` then puts that part in `incomplete`, never in `reasons`, so the "besides:" clause names only OTHER parts.
- **Evidence (reproduced).** Part 3 crashed and one of its tests has no result: exit 5, and the summary ends "thin margin: none; VERDICT: INCOMPLETE (5) — no verdict: 1 enumerated test has no result; part 3 INCOMPLETE". The words HOST CRASH are only in the part's body lines. The same for a red part with no close line. For a red part whose bundle is unreadable the file also says "failed: none" and "failed 0" while its log holds the failure.
- **Why it matters.** The summary is the line a gate quotes (A-1387-3, item 8). A host dying at the table's ceiling with a short bundle is the case this tool exists for, and it reads there as a missing reading. The window plan's step 7 then sends the operator to run the part again. It is not a false pass: the folder set aside still counts as HOST CRASH.
- **The record is wrong here.** Unit 3, "What the build settled", item 10: "An INCOMPLETE verdict still names what was red or crashed". That holds for other parts only.
- **Fix.** In `outcome`, for a part that is INCOMPLETE, add `part.counts_against` to `reasons` when it is not None ("part 3 read HOST CRASH"); say "not read by name in part K" on the `failed:` line for an unreadable part.
- **Pin, red on this code.** `{3: {"answers": {"GolfTests/one()": "Failed"}, "crash": True, "drop": ["AardvarkTests/one()"]}}` must give exit 5 and a VERDICT that names part 3's HOST CRASH.

### 2. MINOR · `Tools/hosted-run-parts` `Run.not_ready` and `Whole.trees` · a commit in the checkout during the run voids it, and RUN keeps starting parts

- **What.** `trees()` compares each part's `HEAD` with the enumeration's, and two commits give INCOMPLETE. `not_ready` re-checks the products before each part and never the tree. Neither `--help` nor the window plan says that nobody may commit in that checkout while the run goes.
- **Evidence (reproduced, real `Tools/hosted-run`, git world).** An empty commit made just before part 2: all four parts run and read GREEN, the products' checksum is the same around every part, and the verdict is "INCOMPLETE (5) — no verdict: the parts are not of one tree". No part run by hand can save it, by the window plan's own step 7.
- **Why it matters.** The resiliency protocol has sessions commit a status line per piece. One notes-only commit in the shared tree costs the whole run, and it is learned only at the end.
- **Fix.** Compare the commit in `not_ready` and stop by name, as for the products; add one sentence to `--help` and to window plan step 2.
- **Pin, red on this code.** A commit before part 2: parts run `[1]`, and "NOT STARTED" names the tree.

### 3. MINOR · `Tools/hosted-run-parts` `Products.checksum` · the products watch fails open when a file cannot be read

- **What.** On an `OSError` it returns the text "unreadable: …". Every comparison is string equality, so two unreadable readings are "the same". The early return also skips every other file.
- **Evidence (reproduced).** One file of mode 000 in the app's `Contents/MacOS`, and the test bundle rebuilt under part 2: RUN exits **0, GREEN**, and prints "checksum unreadable:  (the same around every part)". Without that file the same rebuild is INCOMPLETE (the pin `run-products-change`).
- **Likelihood.** Very low on this Mac. It is listed because it is the one road found to a GREEN that should not be.
- **Also.** The class doc says "The built app, its test bundle and the run file". It reads only the app's `Contents/MacOS`, the test executable and the run file, not `Contents/Frameworks` (Sparkle, SQLCipher) or `Resources`. Say what it covers.
- **Fix.** Raise on an unreadable file: refuse at the start (70), and stop or mark INCOMPLETE afterwards.
- **Pin, red on this code.** The case above must not exit 0.

### 4. MINOR · `Tools/hosted-run-parts` `Whole.listed` · CHECK points at a `missing.txt` that may not exist

- **What.** A list over 20 names is cut with "(the run wrote them all to missing.txt)". Only RUN writes that file; CHECK writes nothing.
- **Evidence (reproduced).** RUN stopped by the guard before part 2; parts 2 to 4 run by hand with failures. CHECK prints "… and 10 more (the run wrote them all to missing.txt)"; no such file exists. If RUN did write one, it is the older list.
- **Why it matters.** After a part run by hand, CHECK's printed text is what the gate quotes (window plan, step 7). The names past 20 are then in no summary list.
- **Fix.** CHECK prints the lists whole, or says the list is cut and where the names can be read.
- **Pin, red on this code.** After a by-hand completion with more than 20 failures, every failed name is in CHECK's output, or the text names no file that is absent.

### 5. MINOR · comments and help text the diff leaves out of date (no pin; wording only)

- `Tools/hosted-run:22-23` and `Tools/assert-tests-ran:35` explain `--targeted --gate` as the leg for "the tests the in-front road skips" (the first adds "run in a normal-host pass beside it"). The parts are now `--targeted --gate` legs that run IN FRONT. Both files are fenced for this unit, rightly. But unit 3's closeout lines only add a sentence after the `--whole` example and never mention `Tools/hosted-run`'s header. Add both to the closeout list.
- `Sources/VariorumMCP/MCPSocketTransport.swift:16-18` says the opening's frame is replayed "so the SDK reads the connection whole". The SDK may now be handed the frame without its object-valued experimental entries. Point at `MCPHandshake.replayed`.
- Already owned, not counted again: `MCPSetupClient.expectedName` in `MCPPaneCopy.swift` (A-1387-6).

## NIT

### 6. NIT · `Sources/VariorumMCP/MCPHandshake.swift:246-278` · a rewritten frame can change the request's id

- **What.** The whole frame goes through the SDK's `Value`, which reads any string shaped like a data URL as data and writes it back in base64. The doc justifies this as the round trip the SDK gives every request's PARAMETERS; the SDK reads the `id` with its own `ID` type, which does not do that.
- **Evidence.** The pinned `Value.swift`, `ID.swift` and `Data+Extensions.swift` compiled alone: `"id":"data:,one"` comes back as `"data:text/plain;base64,b25l"`. With an object entry present, the answer would carry an id the client never sent.
- **Weight.** No known client sends such an id. Codex's is a number.
- **Fix.** Put the frame's own id back untouched, or say the exception in the doc. **Pin:** add `"data:,one"` to the ids in `onlyObjectEntriesLeaveAndEverythingElseIsEqual`.

### 7. NIT · `Tools/vx` `sync` · an empty answer replaces the snapshot with an empty board

- **What.** With the team filter, a key for another workspace or a renamed team answers with no issues at all. `sync` then writes "*0 open tickets.*" and exits 0, and the bout-start rule commits and pushes it. The write of an empty answer was reproduced with the pins' stand-in; that a wrong key answers empty is reasoning, not tried.
- **Fix.** Treat zero kept issues as "snapshot left as-is", with a notice. **Pin:** an empty answer leaves the snapshot's bytes.

### 8. NIT · `Tools/hosted-run-parts` `Run.let_go` · the claim's line vouches for parts it did not see

- After a part is run by hand, CHECK still prints RUN's "held as 'X' at every part". RUN asked before its own parts only, and `plan/part-K.command` carries no `--claim`, so nothing shows the stage was held for that part. Say "at every part this run started".

### 9. NIT · `Tools/hosted-run-parts` `Run.enumerate` · a leftover host is not named when the enumeration times out

- **SPECULATIVE as to the machine.** On the 300 s stop, `stop_child` signals `xcodebuild` alone and RUN refuses (74) without calling `host_gone`; with `--release` it then lets the stage go. Whether the host outlives its `xcodebuild` there was not shown. Naming what still runs at the products' path would cost one call.

## Noted, no finding

- A part whose only failure is the in-front close is RED, and set aside it still counts (A-1387-7, question 4). So one lost front in any part costs a whole fresh run. It follows from the ruling and fails closed; worth knowing before the night's run.
- Three things stay unproven until the shared run, as the record says: about 350 `-only-testing` names, the guard between parts, and the products' checksum across a real run.
- VX-1385's use leg on the Debug door is owed, and so is the MCPSpec contract line; both are recorded.

## The review foci

1. **VX-1385 tolerates only what it must:** holds. Object values only; thirteen malformed neighbours still answer -32603 on their own id; `Package.swift`, `Package.resolved` and the project are not in the diff. One exception to "nothing else is rewritten": finding 6.
2. **The pin replays Codex's real request:** holds. The five captured literals in the test equal the probe files byte for byte (compared by script). The cause was traced in the pinned SDK 0.12.1: `Client.swift`'s `experimental: [String: String]?`. The red-on-old run was read from the record, not repeated.
3. **The handshake's other rules stand:** holds. The probe's answer, the name, the key, the null-character refusal and every refusal's id read the original frame. `MCPSocketTransport(` is built in one place in the product, below the ordinary, locked and waiting branches, and all three are pinned.
4. **VX-1386 filters on the team key:** holds, in the query and again in `render`. An issue with a VX- identifier and another team, and one with no team, are both left out.
5. **VX-1363's after-check:** holds for a dropped suite, a doubled test, a part never started and the instruments. The arithmetic was checked on the reproduced runs. Finding 3 is the one false GREEN found, and it is about the products, not the tests. Finding 1 is about what the summary says.
6. **The driver's reach:** holds. It signals only the child it started, asks `Tools/stage` only for `status` (and `release` with `--release`, never forced), and posts no event.
7. **Comments and canon:** no canon contract file, skill or CLAUDE.md line is changed. Comments: finding 5.

## Clean bill (checked and found solid)

- **The handshake pins:** "Test run with 10 tests in 2 suites passed". **The MCP product whole**, re-run here: "Test run with 954 tests in 166 suites passed after 26.738 seconds", the record's counts.
- **Bytes behind the `initialize`** go to the transport apart from the rewritten frame, so VX-952's rule stands; pinned with a torn frame.
- **The snapshot tool:** 14 of 14 expectations hold, 9 of 9 mutants red, re-run here.
- **The parts driver:** 62 of 62 pins hold, 66 of 66 mutants red, re-run here. `Tools/hosted-run`'s 38 pins and `Tools/comment-only`'s 23 hold (their mutants not re-run).
- **The reader over real evidence:** of 79 kept run folders on this Mac, 73 agree between the names, `Tools/assert-tests-ran`, the verdict written down and the run's own line (the missing close line of older runs aside); 6 hold no bundle and read "cannot be read by name". The record says 78, 72 and 6.
- **The fenced tools** `Tools/hosted-run`, `Tools/active-host`, `Tools/assert-tests-ran` and `Tools/stage` are unchanged from PR #83's branch.
- **The alarm's and the close's real printed formats**, read in their sources, match the driver's patterns, "not read" and "CLOSE FAILED" included. The target holds no XCTest case, so the run line's count and the bundle's can agree.
- **The records** hold no absolute home path; no commit carries an attribution trailer.
