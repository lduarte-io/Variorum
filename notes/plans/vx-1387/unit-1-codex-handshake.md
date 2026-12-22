# VX-1387, unit 1 — Codex's handshake at the AI door (VX-1385)

Brief: `notes/plans/fixes/vx-1387-closing-wave-2.md`, UNIT 1 BRIEF. Branch `vx-1387-closing-wave-2`.

**Not done here, said first:** the use leg on the Debug door is planned, not run (it waits for the orchestrator's GO); no app was launched and no hosted test was run.

## LIVE STATUS

| Piece | State |
|---|---|
| 0 — the real request | DONE — CAPTURED from the real client (codex-cli 0.179.0), not reconstructed |
| 1 — reproduce, trace | DONE — reproduced headless, traced to the line |
| 2 — the proposal | RULED — accepted, object values only (A-1387-5, conditions a–f) |
| 3a — the socket pins, red on the code as it stands | DONE — 5 of 7 red, the two guards green |
| 3b — the fix and the pure rule's pins | DONE — 10 of 10 green |
| 3c — red by behavioural revert, the two mutants | DONE — each red, each restored, `git diff` empty |
| 3d — `VariorumMCPTests` whole | DONE — 954 of 954 passed, 0 skipped |
| 3e — the real client against a harness host, headless | DONE — it finishes on the fix and fails with the ticket's own error on the call put back; restored, `git diff` empty |
| 3f — the package files unmoved | DONE — the stat is empty |
| 4 — the use leg's window plan | READY — planned, NOT RUN; it waits for the orchestrator's GO |

No revert is in flight.

## Piece 0 — the real request (captured)

**How.** The installed client, `codex-cli 0.179.0`, was started for real against a logging stand-in MCP server (`probes/standin-mcp-server.pl`: it writes every byte it reads to a file and answers `initialize`, `ping` and `tools/list` minimally). `codex exec` with a prompt starts a session, and starting a session starts its MCP servers; no sign-in was needed, because the separate configuration names a model provider at a closed local port.

**The fence.** The client ran with `CODEX_HOME` and `HOME` both set to fresh scratch folders, in an otherwise empty environment, under a macOS sandbox profile that denies it any read or write of `~/.codex`, any write in the home folder, any outside network and the keychain service. The profile was proven first with a plain shell (the folder unreadable, the home folder unwritable). The client's own answer confirms the folder it used: `codexHome` is the scratch folder. The separate configuration names only the stand-in. Her global Codex configuration was not read, listed, copied or changed.

**What it sends** (byte for byte in `probes/codex-0.179.0-session-start.jsonl`, four frames, no key in them):

1. `server/discover` on id 0, ahead of `initialize` (the VX-180 class of probe). The stand-in answered -32601 and the client went on.
2. `initialize` on id 1 — the request in question:
   `{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{"experimental":{"codex/auth-change":{}},"extensions":{"codex/connection-lease":{}},"elicitation":{"form":{},"url":{}}},"clientInfo":{"name":"codex-mcp-client","title":"Codex","version":"0.179.0"}}}`
3. `notifications/initialized`.
4. `tools/list` on id 2, with `"_meta":{"progressToken":0}`.

**Why setup looks right.** The client's own status listing (`mcpServerStatus/list` through `codex app-server`, same fence) opens a connection whose `initialize` carries `"capabilities":{"elicitation":{"form":{},"url":{}}}` and nothing experimental (`probes/codex-0.179.0-status-check.jsonl`). Only a working session's request carries the field. `codex mcp list` starts no server at all.

**What the client does with a refusal** (the stand-in made to answer -32603): it starts the server once more, sends `initialize` without the probe, hears the same answer, and gives the server up: "handshaking with MCP server failed: JSON-RPC error: -32603".

The client's other road (`codex app-server`, a thread started) sends the same four frames byte for byte. A tool call it then makes is in `probes/codex-0.179.0-tool-call.jsonl`: `tools/call` with `"_meta":{"threadId":…,"progressToken":1}`.

## Piece 1 — reproduced, then traced

**How.** A throwaway suite over `ServerHarness` and `RawSocket` (the VX-180 pins' harness: a real `MCPServerHost` on a real socket, the setup key's preamble first). It asserts nothing and prints each answer; it is kept as text in `probes/reproduction.swift.txt` and is not in `Tests/`. Client approved with a read grant on one note. `swift test --filter ZZCodexReproductionTests`: "Test run with 4 tests in 1 suite passed" (nothing asserted).

**The refusal, on Codex's captured frames:**

```
REPRO codex-0.179.0-session-start.jsonl << id 0 ERROR -32601 «Method not found»
REPRO codex-0.179.0-session-start.jsonl << id 1 ERROR -32603 «Internal error: The data couldn’t be read because it isn’t in the correct format.»
REPRO codex-0.179.0-session-start.jsonl << id 2 tools []
REPRO codex-0.179.0-session-start.jsonl << then a call: … "Initialize first."
```

The status check's frames on the same harness initialize, list seven tools and read the note.

**The decoder's own words:**

```
TRACE Initialize.Parameters: DecodingError.typeMismatch: Expected value of type String. Path: capabilities.experimental.codex/auth-change. Debug description: Expected to decode String but found a dictionary instead.
TRACE Request<Initialize>: DecodingError.dataCorrupted: Data was corrupted. Debug description: Invalid params field
```

**The mechanism** (SDK paths are in the pinned 0.12.1 checkout, `Sources/MCP/`):

1. The door reads the opening, admits the client by name and key, and hands the frame on untouched: `Sources/VariorumMCP/MCPSession.swift:482`, `replay: [opening.firstFrame]`. The admission does not read capabilities, so it has already succeeded.
2. The SDK decodes the frame as an untyped request, then re-encodes it and decodes it again as `Request<Initialize>`: `Base/Messages.swift:185-189`.
3. That reaches `Client.Capabilities`, whose field is `public var experimental: [String: String]?` — **`Client/Client.swift:128`, the line at fault**. An object where a string is wanted throws.
4. `Base/Messages.swift:129` swallows that error with `try?`, and :146-149 throws "Invalid params field" in its place.
5. `Server/Server.swift:809` turns any error that is not an `MCPError` into `internalError`, which is -32603 (`Base/Error.swift:54`).
6. The SDK's initialize hook never ran, so the connection has no name: it lists no tools and every call hears "Initialize first."

**The SDK is what departs from the protocol, not Codex.** MCP's published schema, 2025-06-18 and 2025-11-25 alike, has `experimental?: { [key: string]: object }`. The one shape the protocol allows is the one the pinned SDK refuses, so any client that declares an experimental capability correctly is refused, not only Codex.

**Is anything else in Codex's request refused once this is past? No.**

| Sent | Answer |
|---|---|
| the captured request, `experimental` removed (`extensions` and `elicitation` kept) | initializes |
| the captured request, `experimental` emptied to `{}` | initializes |
| the captured request, only `extensions` removed | -32603, so `extensions` is not a cause (the SDK has no such field and ignores it) |
| past the initialize, in Codex's own order: `notifications/initialized`, its `tools/list`, its `tools/call` aimed at `read_note` | seven tools listed, the note read, the client named as connected |

**The neighbours on today's code** (what must not move): accepted — `experimental` with string values, `{}`, `null`; no capabilities; `capabilities` null; an unknown capability. Refused -32603 — an `experimental` value that is `true`, a number, an array or null; `experimental` itself an array, a string or a number; `roots.listChanged` a string; `capabilities` an array; `protocolVersion` a number; `clientInfo` without a version. Refused -32000 by the door itself — `clientInfo` without a name.

## Piece 2 — PROPOSAL (waits on the orchestrator's ruling; nothing is built)

**The change.** One pure function in `Sources/VariorumMCP/MCPHandshake.swift`, and one call to it at `MCPSession.swift:482`: the frame replayed to the SDK is the opening's `initialize` with the experimental capabilities the SDK cannot hold left out. Everything the door itself decides or answers from the opening (the name, the key, every refusal's id) still reads the original bytes.

**Exactly what it tolerates.** Only in a frame whose method is `initialize`, only at `params.capabilities.experimental`, and only when that is an object: each entry whose value is a JSON object is left out. That is the one shape MCP defines. Codex's request reaches the SDK with `"experimental":{}`.

**What it leaves alone.** A string entry stays, as today. With no entry to leave out, the function returns the same bytes, so every client that connects today is replayed byte for byte. Every other shape reaches the SDK as sent and is refused as today: a value that is `true`, a number, an array or null; `experimental` itself not an object; and any other fault beside a tolerated entry.

**How the frame is rewritten.** Decoded and re-encoded through the SDK's own `Value` type. The SDK already gives every request's parameters that same round trip (step 2 above), so nothing is lost that it does not lose now. A frame that will not decode that way is returned as it came.

**What the door answers about itself.** Unchanged: `"capabilities":{"tools":{"listChanged":true}}`, with no `experimental`, which is how MCP says a server does not support one. The stand-in answered the same way and the real client went on to `tools/list`. Nothing in the door reads a client's capabilities, and the SDK reads only `sampling`, `elicitation` and `roots`, only in its strict mode, which the door does not use; so leaving an entry out changes no later answer.

**MCPSpec.** Silent: the word "capabilities" does not occur in it. What it says of the handshake (the pre-initialize window, the admission, the bytes behind the `initialize` served whole, the held connection while locked) is untouched. A contract line is owed at the closeout; the orchestrator owns it. Suggested: "The handshake leaves a client's experimental capabilities out of the `initialize` it hands the SDK when they are objects, as MCP spells them (the pinned SDK types them as text and refuses the request); a string entry passes, and every other shape is the SDK's to refuse (VX-1385)."

**Other roads considered.**

- *Leave out any value that is not a string* (`true`, numbers, arrays, null too). Harmless, since nothing reads the field, but it accepts requests MCP calls malformed and that are refused today. Not recommended under review focus 1; one condition wider if the orchestrator prefers it.
- *Drop `experimental` whole, always.* Rewrites requests that work today and lets `"experimental":5` through.
- *Keep the entry as text* (`"{}"`). Invents a meaning nobody reads.
- *A newer SDK.* The author's alone.

**The pins** (a new file, `Tests/VariorumMCPTests/MCPClientCapabilitiesServerTests.swift`, the captured frames as literals equal to the probes):

1. Codex's real opening replayed in Codex's order behind its setup key: the probe -32601 on id 0; the `initialize` answered with a result on id 1, its capabilities exactly the door's own; the tools listed; Codex's own `tools/call` frame reads the note; the client named as connected. **Red on old: -32603 on id 1.**
2. The same opening on a connection held while the library is locked, served after the unlock. Red on old for the same reason.
3. A string entry is still accepted, and it survives beside an object entry that is left out.
4. Same bytes back for Claude Code's captured `initialize`, Codex's status check, string entries, `{}`, null and no capabilities; and in a rewritten frame everything except the left-out entries is equal, a string id included.
5. The malformed neighbours above still refused -32603 on their own id, three of them carrying Codex's entry beside the fault (`roots.listChanged` a string, `clientInfo` without a version, `protocolVersion` a number).
6. Codex's request behind another client's key still hears the one key sentence, -32000 on id 1.

Reverts and mutants for piece 3: the call at :482 put back to `opening.firstFrame` (1, 2 and 3's mixed case red); "leave out every value" and "drop the field whole" (5 red).

**One addition to the evidence, headless:** before the use leg on the Debug app, the real Codex client can be run (same fence, separate configuration) with its stdio carried to a harness host's socket, so the real client finishes its handshake against the fixed server code with nothing on screen. It does not replace the use leg.

## Piece 3 — the pins, then the fix

### 3a. The socket pins, on the code as it stands

`Tests/VariorumMCPTests/MCPClientCapabilitiesServerTests.swift`, seven pins over a real `MCPServerHost` with raw lines. They name nothing of the rule, so they compile without it. `swift test --filter MCPClientCapabilitiesServerTests` before any fix:

`✘ Test run with 7 tests in 1 suite failed after 3.279 seconds with 9 issues.`

| Pin | Before the fix |
|---|---|
| Codex's captured handshake finishes and serves | RED — the `initialize` hears -32603 on id 1 |
| Codex arriving while the library is locked: answered, then served after the unlock | RED — the same answer, and never named |
| Codex's waiting setup: answered, then served at her Allow | RED — the same answer |
| What is pipelined behind Codex's `initialize` in the same write, the last frame torn in half, is served whole (condition b) | RED — the `initialize` hears -32603 |
| A string entry is accepted alone and beside an object entry | RED on the second case; the first is accepted today |
| Thirteen malformed requests are still refused, -32603 on id 1 | green (a guard; the mutants turn it red) |
| The door's own refusals read the request as it came (condition d): another client's key on a string id, a name holding a null character | green (a guard) |

The pins of the pure rule itself (same bytes back, everything else equal) must name the function, so they land with the fix and are shown red by the mutants.

**Condition (c), the search.** `grep -rn "MCPSocketTransport(\|replay:" Sources App/Variorum --include=*.swift` finds one construction of the transport in the product, `MCPSession.swift:481-482`, and `replay:` is the only way a frame read before the transport reaches the SDK. The ordinary admission, the held connection and the waiting setup are three branches above that one line. All three are pinned, since each ends in a different state.

### 3b. The fix

`MCPHandshake.replayed(_:)`, pure, and its one call at `MCPSession.swift:482` (`replay: [MCPHandshake.replayed(opening.firstFrame)]`). It is the proposal as ruled: the object-valued entries of `params.capabilities.experimental` in an `initialize` are left out; with none to leave out the same bytes come back. The comment at the SDK's naming check now says the frame arrives through it. Nothing else in the door changed.

Three pure pins land with it (`MCPReplayedFrameTests`, same file): a frame with nothing to leave out is the same bytes (condition a; nineteen frames, Claude Code's captured `initialize` and Codex's status check among them, and a non-`initialize` frame carrying the entry); Codex's request loses its one entry and nothing else; only object entries leave and everything else is equal, across six kinds of id.

`✔ Test run with 10 tests in 2 suites passed after 0.437 seconds.`

### 3c. Red on old, and the mutants

Each is one edit to a committed file, run, then restored with `git restore --staged --worktree <file>` and checked with an empty `git diff`:

- **R1**, `MCPSession.swift`: the call put back to `replay: [opening.firstFrame]`.
- **M1**, `MCPHandshake.swift`: "leave out every value" — `kept` is always empty.
- **M2**, `MCPHandshake.swift`: "drop the field whole" — `experimental` removed whatever its shape.

| Edit | The run's own line | What went red |
|---|---|---|
| R1 | `✘ Test run with 10 tests in 2 suites failed after 3.278 seconds with 9 issues.` | the same five socket pins with the same nine issues as before the fix (3a); the pure pins do not see the call, so they stay green |
| M1 | `✘ Test run with 10 tests in 2 suites failed after 0.435 seconds with 13 issues.` | the malformed pin on its five entry cases (true, a number, an array, null, true beside an object); the same-bytes pin; the everything-else-equal pin |
| M2 | `✘ Test run with 10 tests in 2 suites failed after 0.440 seconds with 23 issues.` | the malformed pin on those five and on the four where the field is no object (an array, an array of objects, a string, a number); all three pure pins |

`git diff` was empty after each restore.

### 3d. The MCP product whole

`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test --filter 'VariorumMCPTests\.'`:

`✔ Test run with 954 tests in 166 suites passed after 27.934 seconds.`

954 executed, 0 skipped, 0 failed (its log holds no `skipped` line and no `✘`). It did not hang (VX-1018 not seen).

### 3f. The package files

`git diff --stat f7e8c34df HEAD` over `Package.swift`, `Package.resolved`, the workspace's `Package.resolved` and `project.pbxproj` prints nothing: unmoved since the unit began (condition f). Outside `notes/`, the unit changes three files: `MCPHandshake.swift`, `MCPSession.swift` and the new pin file.

### 3e. The real client, headless (added evidence; it does not replace the use leg)

The installed `codex-cli 0.179.0`, fenced as in piece 0 with one more allowance (the harness socket's own folder), its separate configuration naming one server: the shim. The host is a throwaway test that serves an in-memory library through `ServerHarness` until told to stop; it is not in `Tests/`. The client is driven through its own `app-server` door: start a thread, wait for the server's startup status, call `read_note` on that session's connection.

**What is not the product's own in this leg, said plainly:** the shim is `Sources/VariorumMCPSocket` with the shipped `main.swift`, compiled with one line changed (its home is a scratch folder, so it finds the harness's socket and could never find an installed app's); the library is in memory; the approval was given by an operation, not in the pane.

On the fix:

```
CLIENT says mcpServer/startupStatus/updated {"durationMs":96,…"error":null,…"name":"variorum","status":"ready",…}
CLIENT read_note answered {"content":[{"text":"{t:\"the dunes\"}\n\nmarram on the dunes","type":"text"}],"isError":false}
HOST 1782 initializeAnswered named=codex-mcp-client
```

With the call put back to `opening.firstFrame` (R1), the same client on the same road:

```
CLIENT says mcpServer/startupStatus/updated {"durationMs":274,…"error":"MCP client for `variorum` failed to start: MCP startup failed: handshaking with MCP server failed: JSON-RPC error: -32603: Internal error: The data couldn’t be read because it isn’t in the correct format.…","name":"variorum","status":"failed",…}
HOST E7F6 initializeAnswered named=-
```

That is the ticket's symptom, from the real client, gone with the one call.

**The tools, as the model gets them.** The client's status listing opens a connection of its own without the experimental field, so it would list the tools on the old code too and proves nothing here. What proves it is a real session with a prompt, its model a stand-in on localhost that keeps the request: the client offered the model a namespace `mcp__variorum_dev` holding `export_note, list_my_activity, list_note_lineage, list_notes, read_note, search, show_in_app`. On the fix only; the old code never gets that far.

The scripts are kept as text in `probes/use-leg/`, and piece 4 uses them as they stand: `fence.sb`, `client.zsh`, `drive.pl`, `model.pl`, and the throwaway host `harness-host.swift.txt`. Their last headless run, with the shim's bundle under the home folder as the real one will be, answered on both roads.

## Piece 4 — THE USE LEG'S WINDOW PLAN (planned, not run)

**What it proves:** the installed Codex client, with no sign-in, finishes its handshake with the door of a running Variorum (the Debug app on the dev store) through the shim that ships inside that app, after an approval given in the pane; the model is offered the door's tools.

**It needs, all before the first act:** her real app quit by her (`Tools/WalkKit/guard.sh --author` passes); the GO with the exact claim line, about 30 minutes; nobody at the machine. No other Debug app or test host may run meanwhile: it is the same store and the same socket.

**The build.** Either the shared tree's own Debug product, if it is frozen by then (better: the code that ships, and no extra build), or this branch's: from `App/Variorum/`, `xcodebuild -scheme Variorum -configuration Debug -destination 'platform=macOS' -derivedDataPath DerivedData/vx1387-walk -disableAutomaticPackageResolution build`, then `git status --porcelain`. A build only; it may run before the GO. The dev store's schema is no obstacle: neither this branch nor Takes & Compare changes `Persistence/` against main.

**The pieces, by path.** `APP` = the product's `Variorum.app`. The shim is `APP/Contents/MacOS/variorum-mcp`: it finds the socket from its own bundle's id, so the Debug one can only reach the dev app. The socket is `~/Library/Containers/io.lduarte.Variorum.debug/Data/mcp.sock`, the one socket the fence allows. The client's separate configuration is written by `client.zsh` into the leg's own folder and names one server, `variorum-dev`. `WORK` is a fresh folder under the session's scratch folder, **not under the home folder**: the client cannot open its own databases there under this fence (tried).

**Set up** (each shell call sources it again):

```
export WK_REPO=~/dev/variorum-vx-1387 WK_EV=$WK_REPO/App/Variorum/DerivedData/vx1387-walk-evidence WK_APP=<APP>
source $WK_REPO/Tools/WalkKit/castle-walk-lib.zsh
U=$WK_REPO/notes/plans/vx-1387/probes/use-leg   SOCK=~/Library/Containers/io.lduarte.Variorum.debug/Data/mcp.sock   WORK=<fresh scratch folder>
```

| Leg | Do | It must show |
|---|---|---|
| U0 | `Tools/stage claim …` (the orchestrator's line); `wk_leg U0; wk_setup; wk_zero` | the claim held; the grants; no Variorum running |
| U1 | `wk_leg U1; wk_launch_plain`; dismiss What's New by its button if it shows; if the library opens locked, focus the passphrase field, `wk_dev_secret passphrase`, `wk_enter` | the main window. Write down the found posture: locked or not |
| U2 | Settings (`wk_keys 'keystroke "," using command down'`), the MCP pane; read "Enable the MCP server" and turn it on if off | the status reads "running". Write down: the switch as found; any Clients row named `codex-mcp-client`, its state and grants; the open book's state. `wk_capture U2-found` |
| U3 | the Connect tab, "Codex" in the setup's header, press "Copy setup command". Then `( umask 077; pbpaste \| grep -oE 'vmk2_codex-mcp-client_[A-Za-z0-9_-]{43}' \| head -1 \| tr -d '\n' > $WORK/key ); pbcopy < /dev/null` | a key file of 65 bytes, mode 600. **The copied command is never run**: it would write her global Codex configuration. The key is never printed; a capture is safe, since the pane masks it |
| U4 | start the client in its own session and keep it open (perl `POSIX::setsid`, output to `$WORK/session.log`): `$U/client.zsh $WORK $WK_APP $SOCK $WORK/key 18765 session` | **the handshake:** `CLIENT home` is a folder inside `WORK`, then `startupStatus/updated … "error":null … "status":"ready"`. On the old code this line is `"status":"failed"` with -32603 |
| U5 | in the pane, above the tabs, "Connection request — codex-mcp-client": press "Approve…", leave Where at "Nothing yet", press "Approve codex-mcp-client". `wk_capture U5-request` before and `U5-approved` after | the Clients row reads "connected now", "approved · nothing shared". If the name was already approved here, the tab's own key binds with no press and there is no request: say so and go on |
| U6 | `print -r -- 'list_my_activity {}' > $WORK/call` | `CLIENT call answered … "isError":false` on the same connection, with no reconnect |
| U7 | `touch $WORK/stop`; wait for its end; then `$U/client.zsh $WORK $WK_APP $SOCK $WORK/key 18765 tools` | **`MODEL was offered: list_my_activity`** — the one tool an approved client with nothing shared is listed. With the open book on, or a grant found in U2, the read tools too |
| U8 | the Activity tab, `wk_capture U8-activity` | the client's `list_my_activity` line and its disconnect lines; no "refused connecting" line |

**The handshake counts as finished** when U4's status is `ready` with a null error AND U7's line names a tool of the door.

**Put back.** U9: the Clients row's "Deny…", confirm "Deny" (the binding released, any grant revoked); the switch as found; close Settings; `wk_quit`, then `wk_zero` as its own step. If the quit is refused, end only the walk's own app, by the PID `wk_launch_plain` recorded. Then copy `session.log` and U7's output into `$WK_EV`, delete `WORK` whole (it holds the key), check that no `client.zsh`, `drive.pl` or `model.pl` of this leg is still running, and release the claim. What stays: one denied client row `codex-mcp-client` in the dev store, or, if one was there before, that row denied. Dev-store content is the agents' to manage; say which it was.

**Stop, and say so, on:** her app running or someone at the machine (never retried); a second Variorum instance; a consent prompt (the author's to answer); `"status":"failed"` with any code. For a failure, keep `session.log`, and read whether the error is the door's own -32000 sentence (the key or the approval), "Variorum must be open" (the switch or the socket), or -32603 (this fix). If the fence itself refuses something (`Operation not permitted`), stop the leg; widen it only for the Debug bundle or the Debug socket, never for the home folder or `~/.codex`.

**Traps read from the pane's code.** A denied client's row also carries "Approve…"; the request's stands above the tabs, so it is the first match, but confirm by capture before pressing. The switches and the header's client choice answer an accessibility press, not a click. Guarded acts keep 2.6 seconds apart.

**If the real client could not be driven** (it can: no sign-in is needed, shown in 0 and 3e), the nearest leg would be its captured frames sent byte for byte through the same shim; `probes/codex-0.179.0-session-start.jsonl` holds them.

## FOR THE ORCHESTRATOR

- **Seen, not proposed:** any `initialize` the SDK's decoder refuses leaves the connection open, admitted and unnamed, and speaks Foundation's sentence ("The data couldn’t be read…"). That is today's behaviour for the malformed neighbours and stays so here.
- **Seen, not proposed:** a second `initialize` on a connection already serving is the SDK's to answer and is not rewritten; with an object entry it hears -32603 rather than "already initialized". Refused either way.
- **To rule for the use leg:** which product it runs on, the shared tree's or this branch's own (piece 4, The build).
- **A comment outside this unit's files is now out of date:** `MCPSetupClient.expectedName` in `App/Variorum/Variorum/Features/MCP/MCPPaneCopy.swift` says Codex's name was looked up in its source and "never seen live". It has been now, in piece 0's capture: `codex-mcp-client`, as the code has it. Not touched.
- **Owed at the closeout, yours:** the MCPSpec contract line (suggested in piece 2).
