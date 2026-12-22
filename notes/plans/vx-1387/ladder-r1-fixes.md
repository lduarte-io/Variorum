# VX-1387 — the fixes of ladder round 1

Brief: `notes/plans/vx-1387/ladder.md`, THE FIX SESSION'S BRIEF. The findings: `notes/plans/vx-1387/ladder-r1-findings.md`. Branch `vx-1387-closing-wave-2`.

**ALL NINE FINDINGS AND A-1387-8 ARE FIXED.** None was hollow: finding 9's pin was red too.

**Not done here, said first:** nothing hosted was run by this session (no enumeration, no test host, no app). What the driver does over a real run stays the shared run's to show, and VX-1385's use leg on the Debug door is still owed on the final product (A-1387-9).

## LIVE STATUS

| # | Finding | Pin, red on the code as it stands | Fix | State |
|---|---|---|---|---|
| 1 | the summary hides a red or a crash in a part that is itself INCOMPLETE | RED (`check-incomplete-names-its-red`) | `Whole.outcome` | DONE |
| 2 | a commit in the checkout during the run | RED (`run-tree-moves`) | `Run.not_ready` | DONE |
| 3 | the products watch over a file that cannot be read | RED (`run-products-unread`) | `same_products`, `Products.not_the`, `do_run` | DONE |
| 4 | CHECK points at a `missing.txt` that is not there | RED (`check-long-list`) | `Whole.listed` | DONE |
| 8 | the claim's line vouches for a part run by hand | RED (`run-claim-line`) | `Run.let_go`, `Whole.unasked` | DONE |
| 9 | a host left over by an enumeration that timed out (pin first; green means record only) | RED (`enum-leaves-a-host`): not hollow | `Run.whole`, `Run.host_gone`, `Run.let_go` | DONE |
| A-1387-8 | a part set aside only for losing the front does not count once run again | RED (`check-lost-front`) | `Reading.lost_the_front`, `Whole.aside_lines`, `Whole.outcome` | DONE |
| 6 | the rewritten handshake frame keeps the request's id | RED (`onlyObjectEntriesLeaveAndEverythingElseIsEqual`, and over the socket `theAnswerCarriesTheIDAsItWasSent`) | `MCPHandshake.replayed` | DONE |
| 6b | the MCP product whole; the real client again, headless and fenced | — | — | DONE |
| 7 | an empty answer leaves the board snapshot as it is | RED (`Q3`) | `sync` in `Tools/vx` | DONE |
| 5 | the wording, and the final comment pass | — (wording) | in place | DONE |
| — | the closing runs of step 5 | — | — | DONE — on `dba0d6f83` |

No revert is in flight.

**The baseline, before any change** (`9fc8793c1`): "hosted-run-parts-pins: 62 pins, 62 hold, 0 fail" and "vx-pins: 14 expectations, 14 hold, 0 fail".

## THE FINDINGS, ONE BY ONE

### Finding 1 — the summary names what a part that is itself INCOMPLETE read

**The mechanism.** `part_lines` answers INCOMPLETE for any part with a reason to give no verdict, and `outcome` put that part's word in the list of voids alone. What the part had read (RED or HOST CRASH) reached the body and never the summary line.

**The pin on the code as it stood** (`check-incomplete-names-its-red`: a crashed part with one test unread; a red part with an unreadable bundle; a red part with no close line; and an INCOMPLETE part that read neither, which gains nothing):

> FAIL check-incomplete-names-its-red — … no 'VERDICT: INCOMPLETE (5) — no verdict: 1 enumerated test has no result; part 3 INCOMPLETE — besides: part 3 read HOST CRASH\n' in: … VERDICT: INCOMPLETE (5) — no verdict: 1 enumerated test has no result; part 3 INCOMPLETE

**The fix.** For an INCOMPLETE part, what counts against it (`Reading.counts_against`, the same reading a folder set aside is judged by) joins the reasons: "— besides: part 3 read HOST CRASH". A part whose bundle cannot be read is said where the failures are counted: "failed: none; not read by name in part 2", and "failed 0 (not read by name in part 2)" in the summary.

**Mutants:** `incomplete-hides-its-red`, `failures-unread-unsaid`: both red.

### Finding 2 — a commit in the checkout under the run

**The mechanism.** `trees()` holds every part's commit against the enumeration's and voids a run of two commits, but only at the end; `not_ready` asked about the products, the stage and the guard before each part and never about the commit, so the parts after it ran for nothing.

**The pin on the code as it stood** (`run-tree-moves`: an empty commit lands while part 1 runs):

> FAIL run-tree-moves — … exit and parts: (5, [1, 2, 3, 4]), not (5, [1])

**The fix.** `not_ready` reads the commit before each part and starts none when it moved: "part 2 of 4 — NOT STARTED — the checkout is not at the commit enumerated: <one commit> then, <another> now". The part the commit came under keeps its own reading, since its folder says the commit it started at; so a commit under the LAST part costs nothing, and after any other the parts left can be run by hand once the checkout is back at the commit enumerated. Uncommitted changes are not asked about, as before: the products' own checksum watches what runs. `--help` says that nobody commits in that checkout while a run goes.

**Mutant:** `commits-unwatched`: red.

### Finding 3 — the products watch over a file that cannot be read

**The mechanism.** `Products.checksum` answers the text "unreadable: …" when a file cannot be read, and every comparison was string equality. The same file unreadable at every reading gave the same text every time, so the readings "agreed" whatever had happened to the other files.

**The pin on the code as it stood** (`run-products-unread`, the reviewer's staging: a file of mode 000 beside the app's executable, the test bundle rebuilt under part 2):

> FAIL run-products-unread — … exit and parts, a file unreadable from the start: (0, [1, 2, 3, 4]), not (70, [])

That is the false GREEN: exit 0 over a rebuilt test bundle.

**The fix.** One comparison, `same_products`: a checksum that could not be taken is the same as nothing, another like it included. Every reader goes through it. At the start an unreadable product refuses the run (70, before the evidence folder is made; nothing started, no claim released). Before a part, it stops the run by name: "the products cannot be checksummed, so nothing shows they are the ones enumerated (unreadable: …)". A part whose own reading before or after failed is INCOMPLETE: "the products could not be checksummed around it (…)". A part run by hand is INCOMPLETE on the same words. If a file is unreadable just after a part and can be read again before the next, that part alone is INCOMPLETE and the run goes on, as it already did for products that change and change back.

The class's doc now says what the checksum covers (the run file, the test executable and the files beside the app's executable) and that the app's frameworks and resources are not in it.

**Mutants:** `unread-products-agree` (exit 0 again), `unread-products-start`, `unread-products-agree-in-check`: all red. `products-unwatched`, `hand-products-unread` and `part-products-unread` were re-pointed at the new lines and are red as before, the last two on this pin too.

### Finding 4 — CHECK's pointer to a `missing.txt`

**The mechanism.** `listed` cut every list over twenty names and said the run had written it to missing.txt. RUN does write it, after its reading; CHECK writes nothing. So after a part run by hand the names past twenty were in no text and in no file.

**The pin on the code as it stood** (`check-long-list`: the guard stops RUN before part 2, parts 2 to 4 are run by hand with 30 failures):

> FAIL check-long-list — … CHECK's exit and the failed names it leaves out: (1, ['SkippedTests/one()', 'SkippedTests/two()', 'KiwiTests/one()', …]), not (1, [])

**The fix.** CHECK cuts a list and names missing.txt only when that file holds that very list, whole; otherwise it prints every name. "There" is read as "there and holding this list" because the reviewer's evidence has both cases: no file at all, and an older list RUN left before the parts were run by hand (the pin's second staging). RUN still cuts and then writes the file, so CHECK of a folder nobody changed prints the result file's own bytes (`run-long-list` now asks that too).

**Mutants:** `missing-file-taken-for-granted`, `any-missing-file-will-do` (an older list is taken for this one), `kept-list-unread`: all red.

### Finding 8 — the claim's line

**The mechanism.** `let_go` wrote "held as 'X' at every part" whenever the claim stood at the end, whatever had been started, and CHECK prints RUN's line as RUN left it. A part's written command carries no `--claim`, so nothing asks the stage for a part run by hand.

**The pin on the code as it stood** (`run-claim-line`: the guard stops RUN before part 3, parts 3 and 4 are run by hand; a part set aside and run again; a run with no part started):

> FAIL run-claim-line — … RUN's line: "the claim: held as 'hrp-pins-68338' at every part; not released (no --release)", not "the claim: held as 'hrp-pins-68338' before the enumeration, before parts 1, 2 and at the end; not released (no --release)"

So the line overstated even before anything was run by hand: two of its four parts had never started.

**The fix.** RUN's line says the launches it asked the stage before, and the end: "held as 'X' before the enumeration, before parts 1, 2 and at the end"; a lapse keeps the first half and then says "no longer held as 'X' at the end (…)". CHECK adds "; parts 3, 4 were run by hand, and this script did not ask the stage for them". Two earlier pins' wording moved with it (`run-green`, `run-claim-lapses`).

**Mutants:** `parts-asked-unsaid`, `by-hand-vouched-for`: red; `lapse-unsaid` was re-pointed at the new line and is red as before.

### Finding 9 — a host left over by an enumeration that timed out (pin first)

**The pin on the code as it stood** (`enum-leaves-a-host`: a stand-in enumeration runs past its limit while a process runs at the built app's path):

> FAIL enum-leaves-a-host — … no '\nleft running: a process still runs the built app 1 s after the enumeration (pid 81348; not signalled)\n' in: … REFUSED (74) — the enumeration: xcodebuild (pid 81346) had not ended after 1.5 s and was stopped | no part was started | the claim: held as 'hrp-pins-81043' before the enumeration and at the end; Tools/stage release --who hrp-pins-81043 (exit 0): STAGE RELEASED (was 'hrp-pins-81043')

Neither named nor held: the finding is not hollow. That a real host outlives its `xcodebuild` there is still not shown; the pin shows what the tool would say if one did.

**The mechanism.** The wait for the last host to be gone ran before each part and after the last one. A refused enumeration and a stop during it went straight to the release.

**The fix.** On every way out after the enumeration has started, the driver waits for the host as it does between parts and names what is still there: "left running: a process still runs the built app 30 s after the enumeration (pid N; not signalled)". A release then says what it was made over: "; released over a process that still runs the built app (pid N)". Nothing is signalled and the release is not withheld. A stop that already names the process (it did not go away between two parts) neither waits a second time nor says it twice. Told to stop, the driver looks once and does not wait, and the seconds it says are the seconds it waited.

**Mutants:** `host-at-the-end-unlooked-for`, `refusal-keeps-it-quiet`, `stop-keeps-it-quiet`, `released-over-it-unsaid`: all red.

### A-1387-8 — a part set aside only for losing the front

**The mechanism.** Any folder set aside that read RED counted toward the verdict (A-1387-7, answer 4), whatever had failed in it.

**The pin on the code as it stood** (`check-lost-front`):

> FAIL check-lost-front — … exit with part-4.aside-1, {'answers': {'ActiveHostCloseTests/closes()': 'Failed'}, 'close': 'active since 06:35:21.301 (586 s); 3 event(s); verdict: 1 failure(s)'}: 1, not 0

**The fix.** A folder set aside whose every failing test is in `ActiveHostHoldTests` or `ActiveHostCloseTests` does not count once its part has been run again. The result file lists it — "set aside: part-4.aside-1 — RED — lost the front; run again, so it does not count" — quotes its close line and names its failing tests; the summary ends "VERDICT: GREEN (0) — part 4 was run again: part-4.aside-1 lost the front". It still counts, as before, in each of these, all in the pin: one other failing test; a crash; an issue outside every test; a bundle whose names cannot be read (nothing then shows which tests failed); a part not run again yet; a folder whose name does not say which part it was. A second run that loses the front too is RED by its own reading. "Outside every test" is read by an allow-list of the words `Tools/assert-tests-ran` has for failing tests, so a finding of any other kind counts.

**Against real runs:** the three kept RED run folders in the December worktrees were read with the new rule: none reads as a lost front (their failures are other tests), and their findings are word for word the ones the allow-list expects. No kept run on this Mac ever failed its close, so the rule has met a lost front only in the pins.

**Mutants:** `lost-front-still-counts`, `any-red-is-a-lost-front`, `lost-front-over-a-crash`, `lost-front-over-an-outside-issue`, `lost-front-not-run-again`, `run-again-unsaid`: all red.

### Finding 6 — the rewritten frame keeps the request's id

**The mechanism.** A rewritten frame is decoded and encoded through the SDK's `Value`, whose DECODER turns any text shaped like a data URL into data and whose encoder writes data back in base64. The SDK reads every request's parameters through that trip anyway; it reads the id with its own `ID` type, which does not. So the one field the rewrite changed was a text id of that shape, and the answer came on an id the client never sent.

**The pins on the code as it stood.** `"data:,one"` joined the ids of `onlyObjectEntriesLeaveAndEverythingElseIsEqual`:

> ✘ Test onlyObjectEntriesLeaveAndEverythingElseIsEqual() recorded an issue at MCPClientCapabilitiesServerTests.swift:333:13: Expectation failed: try canonical(MCPHandshake.replayed(sent)) == canonical(left) — ↳ id "data:,one"

and the symptom itself, over the real host's socket (`theAnswerCarriesTheIDAsItWasSent`, added):

> ✘ Test run with 11 tests in 2 suites failed after 0.479 seconds with 2 issues.

**The fix, and why this road.** The text id is read from the frame as plain text and put back into the rewritten request: `Value` holds a text as it is when it is handed one; only decoding converts it. An id that is a number or null goes the way it went. The other road, rewriting the whole frame as plain JSON, was tried in a throwaway and turned down: `JSONSerialization` reads `-1e999` as an infinite number and then raises an Objective-C exception on writing it, so a client could have ended the app with one number in its `initialize`.

> ✔ Test run with 11 tests in 2 suites passed after 0.486 seconds.

### Finding 6, continued — the MCP product whole, and the real client again

`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test --filter 'VariorumMCPTests\.'`:

> ✔ Test run with 955 tests in 166 suites passed after 29.359 seconds.

955 executed, 0 skipped, 0 failed (no `skipped` line and no `✘` in its log); 954 before, and the one added pin.

**The headless real-client leg, as piece 3e ran it.** The scripts are the committed ones (`probes/use-leg/`: `client.zsh`, `drive.pl`, `model.pl`, `fence.sb`, the throwaway host), driven by a copy of that session's own last dry-run script over fresh folders. The installed client (`codex` 0.179.0) ran in the same fence: its own fresh home and configuration folder, the sandbox profile that denies it the global configuration folder and any outside network, nothing on screen. As in 3e and said again: the shim is the product's sources with its home folder changed to a scratch one, the library is in memory, the approval was given by an operation. On the fixed code:

> CLIENT says mcpServer/startupStatus/updated {"durationMs":12,"environmentId":null,"error":null,"failureReason":null,"name":"variorum-dev","status":"ready",…}
>
> CLIENT call answered {"content":[{"text":"{t:\"the dunes\"}\n\nmarram on the dunes","type":"text"}],"isError":false}
>
> MODEL was offered: export_note, list_my_activity, list_note_lineage, list_notes, read_note, search, show_in_app
>
> HOST CF46 initializeAnswered named=codex-mcp-client

The throwaway host was in `Tests/` only while it ran and was never staged. This does not replace the use leg on the Debug door (A-1387-9).

### Finding 7 — an answer with no issue of ours

**The mechanism.** `sync` wrote whatever `render` made of the answer. With no issue of the two teams that is a header and "*0 open tickets.*", and the exit was 0.

**The pin on the tool as it stood** (`Q3`: an empty answer and an answer of a third team's issues alone, plain and with `--out`; the tool writes in a temporary folder of the pins' own):

> FAIL Q3 — an answer with no issue of ours leaves the snapshot as it was, writes no other file, and says so — 0 issues answered, none of ours, and it wrote the snapshot, saying: vx sync: wrote notes/TICKETS.md (0 open tickets).

**The fix.** With no issue of the two teams it writes nothing, says "vx sync: Linear answered no open issue of the VX and VM teams — snapshot left as-is." and exits 0, as it already does with no key or no network. The usage text says so.

**Mutant:** "an empty board is written": red. `notes/TICKETS.md` was not touched, here or by the pins (`S4`); the tool's `sync` was never run.

### Findings 8 and 9 again — two edges found by this session's own read of its diff

Each pinned first, red on the driver as findings 8 and 9 had left it:

- **Told to stop while it waits for a host between two parts**, the driver named no process: the stop's reason is the signal, and finding 9's fix took it that a reason had named the host. `run-told-while-waiting`: "FAIL … the process is not named". Now only a stop whose own reason names the process is taken as having named it.
- **A part `Tools/hosted-run` refused to start, then run by hand,** did not read as run by hand, so the claim's line still vouched for it (RUN had written down no start to compare). `run-claim-line`, one case more: "FAIL … no 'part 2 of 4, run by hand — GREEN (0)'". Now a part RUN saw end is its own only if the folder's run is the one it wrote down.

Mutants: `host-named-twice`, `refused-then-by-hand-unseen`: red; `host-at-the-end-unlooked-for` is red on the first of these pins too.

### Finding 5 — the wording, and the comment pass

- `Tools/hosted-run`'s header: a merge gate's named leg is "a part of the whole Mac run, in front, as Tools/hosted-run-parts types it; or the tests the in-front road skips, run in a normal-host pass beside it". One line added and a bracket moved.
- `Tools/assert-tests-ran --help`: the pointer to `Tools/hosted-run-parts` after the `--whole` example, in the ruled words, laid out as the examples around it are; and "A part of the whole Mac run, in front, takes --targeted --gate too." The `convention` pin's three sentences stand as they were.
- `MCPSocketTransport.swift`'s header: the stream's first line is the opening's frame "as it came, or rewritten without the experimental capabilities the SDK cannot read (`MCPHandshake.replayed`)".
- `MCPSetupClient.expectedName` in `MCPPaneCopy.swift`: both names were seen live, each in the installed client's own `initialize`.

**The sweep of the files this run touched** found two more: the naming check's comment in `MCPSession.swift` said the frame is handed over with "the name as it came", which the trip through `Value` does not promise for a name shaped like a data URL (the SDK reads it so in any case, and a name that differs is refused there), so the bracket went; and `Tools/vx`'s first line carried a ruling's date. The driver's help was rewrapped. No ladder, round, finding or ruling id is in any of them.

`Tools/comment-only --base HEAD~1 Sources App`, over the wording commit (`495825e5b`):

> SAME        App/Variorum/Variorum/Features/MCP/MCPPaneCopy.swift (lines 2481 → 2479)
> SAME        Sources/VariorumMCP/MCPSession.swift (lines 790 → 790)
> SAME        Sources/VariorumMCP/MCPSocketTransport.swift (lines 467 → 469)
> comment-only: YES — 3 changed Swift file(s), each identical with comments stripped

And over the whole run, `Tools/comment-only --base origin/vx-1324-what-ran-green App/Variorum Sources/VariorumMCP/MCPSocketTransport.swift`: "comment-only: YES — 2 changed Swift file(s), each identical with comments stripped" (no app file of this run's own diff changes code).

The suites that read these files as text: the provider-name scan with the handshake pins, "✔ Test run with 13 tests in 3 suites passed after 14.492 seconds."; the verdict tool's own pins (`TestRunGateTests`), "✔ Test run with 7 tests in 1 suite passed after 0.582 seconds."

## THE CLOSING RUNS (step 5), on the final code

Each line as it printed (the folder names left out of two of them), on `dba0d6f83` with a clean tree:

| Run | Its own line |
|---|---|
| `python3 -I Tools/hosted-run-parts-pins.py` | hosted-run-parts-pins: 70 pins, 70 hold, 0 fail (the same under the system's Python 3.9) |
| … `--mutants` | hosted-run-parts-pins: 89 mutants, 89 red, 0 not |
| `python3 -I Tools/vx-pins.py` | vx-pins: 15 expectations, 15 hold, 0 fail |
| … `--mutants` | vx-pins: 10 mutants, 10 red, 0 not |
| `zsh Tools/hosted-run-pins.zsh` | hosted-run pins: 0 failing of 38 |
| … `--mutants` | hosted-run mutants: 21 of 21 went red |
| `zsh Tools/comment-only-pins.zsh` | comment-only pins: 0 failing of 23 |
| … `--mutants` | comment-only mutants: 15 of 15 went red |
| the handshake pins | ✔ Test run with 11 tests in 2 suites passed after 0.471 seconds. |
| the MCP product whole, again on the final tree | ✔ Test run with 955 tests in 166 suites passed after 28.285 seconds. (955 executed, 0 skipped) |

The two neighbouring pin files read as they did before (38 and 21 of 21; 23 and 15 of 15). `git diff --stat` over `Package.swift`, the `Package.resolved` files and the project file prints nothing, since this session began and over the whole run. `Tools/active-host` and `Tools/stage` are byte for byte PR #83's; `Tools/hosted-run` and `Tools/assert-tests-ran` differ from it by the wording above alone (3 and 6 lines). `notes/TICKETS.md` was not touched.

## FOR THE ORCHESTRATOR

**To carry to the shared run and the closeout (nothing here asks for a ruling):**

1. **The driver changed after the rehearsal started.** A rehearsal on the provisional tree exercises the driver as it was before these fixes; the final shared tree needs this branch's tip.
2. **The window plan (unit 3's record, 2.5) is behind the tool in two places.** Step 2 wants the sentence `--help` now has: nobody commits in the shared tree while the run goes. Step 7 may now send a part back for one more reason: its app lost the front.
3. **The skills' closeout line drafted by unit 3** says a part is run again "only for want of a reading, never to turn a red into a pass". With A-1387-8 it should read: "only for want of a reading or because its app lost the front, never to turn any other red into a pass".
4. **A comment I may not touch:** `App/Variorum/VariorumTests/MCPSetupTabKeyTests.swift`, at `declared`, still says Codex's name comes from an external lookup and that "Codex is not installed on the Pro". Both are now false. It is a hosted test-target file, so it was left alone.

**Read as I built them, in case you read a disposition differently:**

5. Finding 4: "names that file only when it is there" is built as "only when it is there and holds this very list", because the reviewer's evidence includes an older file left by RUN.
6. Finding 3: products unreadable just after a part and readable again before the next make that part INCOMPLETE and do not stop the run, as products that change and change back already did.
7. Finding 9: the release is said to have been made over the process; it is not withheld.

**Not shown, so not claimed:** no kept run on this Mac ever failed its in-front close, so A-1387-8 has met a lost front only in the pins; and no real host has been seen to outlive its enumeration.

**Traced, not run, and not of this run's making:** the SDK's own trip through `Value` covers a client's declared name too, so a client whose name is shaped like a data URL would be refused at naming with the one key sentence, with or without an experimental entry. No known client is named so.
