# VX-1387, unit 1 — the use leg, second run: the real Codex client at the Debug app's door, on the final product (VX-1385)

The plan run here: `notes/plans/vx-1387/unit-1-codex-handshake.md`, piece 4 (legs U0 to U9). The rulings: A-1387-6 and A-1387-9. The first run, stopped before the client was started: `notes/plans/vx-1387/unit-1-use-leg.md`. No code is changed by this leg.

**Not done, said first:** PENDING — the leg has not begun; nothing below is verified yet.

**The verdict:** PENDING.

## LIVE STATUS

| Leg | State |
|---|---|
| U0 — the claim, the grants, no Variorum running | NOT STARTED |
| U1 — the Debug app launched, the main window | NOT STARTED |
| U2 — Settings ▸ MCP, the server running | NOT STARTED |
| U3 — a setup key copied for Codex | NOT STARTED |
| U4 — the real client's handshake | NOT STARTED |
| U5 — the approval in the pane | NOT STARTED |
| U6 — a tool call on the same connection | NOT STARTED |
| U7 — the tools the model is offered | NOT STARTED |
| U8 — the Activity tab | NOT STARTED |
| U9 — everything put back | NOT STARTED |

## What it runs on

- The app: the FINAL shared tree's Debug product (tree `13220346c`, in `~/dev/variorum-vx-1387-shared`), version 1.7, `io.lduarte.Variorum.debug`. Nothing is built here.
- The client: the installed `codex-cli 0.179.0`, through `probes/use-leg/client.zsh` with its separate home and its sandbox profile.
- The stage: held by the orchestrator as `vx-1387` (claimed 06:45:02 local, 200 minutes); not claimed, renewed or released here.

## The sanity read the ladder owes (`58ac410f2`, the comment of `declared` in `MCPSetupTabKeyTests.swift`)

The comment is true as written: the code's `codex-mcp-client` is the `clientInfo.name` in the captured `initialize` (`probes/codex-0.179.0-session-start.jsonl`, id 1), and `claude-code` is the name in the `initialize` captured from the installed Claude Code (`CapturedClaudeCode.initialize`, `MCPDiscoverProbeServerTests.swift`); "Any MCP client" is `nil`. Nothing was changed.
