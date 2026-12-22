# VX-1387, unit 1 — the use leg, second run: the real Codex client at the Debug app's door, on the final product (VX-1385)

The plan run here: `notes/plans/vx-1387/unit-1-codex-handshake.md`, piece 4 (legs U0 to U9). The rulings: A-1387-6 and A-1387-9. The first run, stopped before the client was started: `notes/plans/vx-1387/unit-1-use-leg.md`. No code is changed by this leg.

**Not done or not verified, said first:**

- Every planned leg ran. Nothing was shared with the client, so no note was read through this door; the headless run read one (`unit-1-codex-handshake.md`, piece 3e).
- The old code was not run against the Debug door. That the handshake fails without the fix rests on piece 3c's pins and 3e's headless run.
- The app was driven in the one voice and appearance it was found in (Study, dark). This leg has no face of its own to compare.
- That the global Codex configuration is untouched rests on the client's fence, its own answer about its home, and the copied command never being run. The folder itself was not looked at, by rule.
- The Debug app's settings were not compared key by key before and after. The leg opened Settings, so a window key there may have moved.

**The verdict: YES.** The installed Codex client finished its handshake with the running Debug app's door, by the plan's own criterion:

```
CLIENT says mcpServer/startupStatus/updated {"durationMs":138,"environmentId":null,"error":null,"failureReason":null,"name":"variorum-dev","status":"ready","threadId":"01a29e31-b129-7870-9da8-8d2071f2b4fb"}
MODEL was offered: list_my_activity
```

## LIVE STATUS

| Leg | State |
|---|---|
| U0 — the claim, the grants, no Variorum running | DONE |
| U1 — the Debug app launched, the main window | DONE — unlocked, on the Bookcase |
| U2 — Settings ▸ MCP, the server running | DONE — already on; no `codex-mcp-client` row |
| U3 — a setup key copied for Codex | DONE — a key file of 65 bytes, mode 600 |
| U4 — the real client's handshake | DONE — `"status":"ready"`, `"error":null` |
| U5 — the approval in the pane | DONE — approved, nothing shared |
| U6 — a tool call on the same connection | DONE — `"isError":false` |
| U7 — the tools the model is offered | DONE — `list_my_activity` |
| U8 — the Activity tab | DONE — no refusal line |
| U9 — everything put back | DONE |

## What it ran on

- The app: the FINAL shared tree's Debug product (tree `13220346c`, in `~/dev/variorum-vx-1387-shared`), version 1.7, `io.lduarte.Variorum.debug`. Nothing was built, and that worktree is clean after the leg.
- The client: the installed `codex-cli 0.179.0`, through `probes/use-leg/client.zsh` with its separate home and its sandbox profile, over the shim inside that app.
- The stage: held by the orchestrator as `vx-1387` before the leg and still held after it; not claimed, renewed or released here.
- The time: 07:38:08 to 07:41:24 local, 2026-12-22.

## What each leg showed

**U0.** Must show the claim held, the grants, no Variorum running. The stage read held as `vx-1387`. "setup ok — helpers compiled, grants AX/SCREEN/System Events held, both typing helpers mode 700, the walk build present". Zero instances; the installed app not running.

**U1.** Must show the main window and the found posture. "plain launch pid 24358 (zero VARIORUM_ keys)". The Bookcase, unlocked, no What's New sheet, no passphrase typed.

**U2.** Must show the status "running", and the state as found. The pane read "running · socket in the app container · serves while Variorum is open" with the switch already on. The whole client list ("all 14 ›") held no `codex-mcp-client`; twelve rows denied, two approved with nothing shared (`claude-code`, `variorum-de`). "Nothing is shared."; the open book off; no connection request waiting.

**U3.** Must show a key file of 65 bytes, mode 600. It did. The pane said "Copied. Run it in a terminal, then start a new Codex session."; the pane masks the key. The copied command was not run, and the clipboard was emptied in the same step (0 bytes).

**U4.** Must show the client's home inside the leg's folder, then `ready` with a null error. `CLIENT home <WORK>/codex-home`, `CLIENT thread started`, `"status":"starting"`, then the `ready` line quoted above. The client was not approved yet: the handshake finishes for a waiting client too.

**U5.** Must show the request, then the row "connected now", "approved · nothing shared". The pane read "Connection request — codex-mcp-client", "First seen now. No access until approved." Its "Approve…" was the only one on screen. The sheet opened on "Nothing yet" ("Approved, it reaches nothing until you grant it something."). After the press the row read "codex-mcp-client", "connected now · approved · nothing shared", and the request was gone.

**U6.** Must show a call answered on the same connection, with no reconnect. `CLIENT call answered {"content":[{"text":"{\"acts\":[]}","type":"text"}],"isError":false}`. No second startup line appeared in the session's log.

**U7.** Must show the model offered a tool of the door. `MODEL was offered: list_my_activity`: the one tool an approved client with nothing shared is listed, as the plan predicts.

**U8.** Must show the call and the disconnects, no refused connection. "codex-mcp-client disconnected (2 times)" and "codex-mcp-client checked its recent activity"; no "was refused" line for this client among the lines the tab shows.

**U9.** "Deny codex-mcp-client?", "It can't connect again until you approve it and run its setup again.", then "Deny". The row reads "last seen 38 seconds ago · denied".

## Input that was not this leg's

None. Before every act the device line of `pmset -g assertions`, the idle clock, the guard and the installed app's absence were read. The last outside event was the key of 05:24:20 local, more than two hours before the leg. The leg sent two key presses of its own (⌘, at 07:38:37 and ⌘W at 07:41:10); macOS names those "service:IOHIDSystem … process:System Events", where a hand on the keyboard reads "AppleHIDKeyboardEventDriverV2 product:Apple Internal Keyboard / Trackpad". Every other act was an accessibility press, which posts no event, and the idle clock climbed through all of them.

## What differed from the plan

- The shared tree's product was used, as A-1387-6 rules; the plan's own build line was not needed.
- The confirming "Deny" press answered an error (`vis-ax` exit 2) and landed, as the walk kit's README warns. It was judged by the row.

## The posture found and left

| | Found | Left |
|---|---|---|
| The library | unlocked; no passphrase typed | the same |
| Sync | "Sync off (dev store)", with the restore-hold bar and its Resume Sync button | the same; never pressed; the hold marker still there, its date unchanged |
| The MCP server | on, running | on (the socket went with the quit) |
| The open book · grants | off · none | off · none |
| Client rows | 14, none of them Codex's | 15: one more, `codex-mcp-client`, denied |
| Voice and appearance | Study, dark | the same; not touched |

What stays in the dev store: that one denied row and its Activity lines.

## Put back

- The app quit by its identity after its PID was matched to the shared tree's product: "quit requested — accepted", "zero instances", checked again as its own step.
- The leg's work folder, which held the key, was deleted whole. No kept file holds the key (searched before the deletion). The clipboard is empty.
- No process of the leg is running: no app, no client, no shim, no model stand-in. Codex processes of other sessions, started on 2026-12-21, were there before and were not touched.
- No new crash report.
- Kept in the gitignored evidence folder (`App/Variorum/DerivedData/vx1387-walk-evidence-2`): eleven captures (`U1-launch` · `U2-found`, `-all-clients`, `-shared` · `U3-copied` · `U5-request`, `-sheet`, `-approved` · `U8-activity` · `U9-deny-ask`, `-denied`), `session.log`, `tools.log`, the app's log and the walk log.

## The sanity read the ladder owes (`58ac410f2`, the comment of `declared` in `MCPSetupTabKeyTests.swift`)

The comment is true as written: the code's `codex-mcp-client` is the `clientInfo.name` in the captured `initialize` (`probes/codex-0.179.0-session-start.jsonl`, id 1), and `claude-code` is the name in the `initialize` captured from the installed Claude Code (`CapturedClaudeCode.initialize`, `MCPDiscoverProbeServerTests.swift`); "Any MCP client" is `nil`. Nothing was changed.
