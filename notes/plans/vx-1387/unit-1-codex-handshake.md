# VX-1387, unit 1 — Codex's handshake at the AI door (VX-1385)

Brief: `notes/plans/fixes/vx-1387-closing-wave-2.md`, UNIT 1 BRIEF. Branch `vx-1387-closing-wave-2`.

**Not done here, said first:** no fix line and no pin is written in this session (pieces 0–2 only); no app was launched and no hosted test was run.

## LIVE STATUS

| Piece | State |
|---|---|
| 0 — the real request | DONE — CAPTURED from the real client (codex-cli 0.179.0), not reconstructed |
| 1 — reproduce, trace | IN PROGRESS |
| 2 — the proposal | NOT STARTED |
| 3 — pins, then the fix | NOT STARTED — waits on the orchestrator's ruling |
| 4 — the use leg's window plan | NOT STARTED |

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
