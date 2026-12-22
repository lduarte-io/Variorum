# VX-1387, unit 2 — the board snapshot keeps only the two Variorum boards (VX-1386)

Brief: `notes/plans/fixes/vx-1387-closing-wave-2.md`, UNIT 2 BRIEF. Branch `vx-1387-closing-wave-2`.

**Not done here, said first:** the titles already in earlier commits stay (a history rewrite is the author's alone), and `notes/TICKETS.md` still holds its last snapshot: it is rewritten only by the first `Tools/vx sync` on main after the merge.

## LIVE STATUS

| Piece | State |
|---|---|
| 1 — the pin, red on the tool as it stands | DONE — 11 of 14 red, the three guards green |
| 2 — the fix in `Tools/vx` | DONE — 14 of 14 green |
| 3a — the mutants | DONE — 9 of 9 red |
| 3b — red by behavioural revert | DONE — the same 11 red; restored, `git diff` empty |
| 4 — the one live check, into a file outside the repo | DONE — 699 issues, every one VX or VM; the file deleted |

No revert is in flight.

## The mechanism, traced

`fetch_open_issues` sends `QUERY`, whose filter is `state: { type: { nin: ["completed", "canceled"] } }` and nothing else, so Linear answers with every open issue the key can read, whatever its team. The nodes it asks for carry no team at all, so `render` could not tell one team's issue from another's: it writes a row for each, groups it under its project's name (or "No project"), and again under "Needs Lillian" when that is its state. Three roads for a title, one for a project's name.

## The design

- One constant names the two team keys, `VX` and `VM`. The query's filter is written from it, and the query asks for each issue's team key.
- `render` keeps an issue only when its team's key is one of the two; an issue that names no team is left out. The team decides, never the identifier's prefix or a title.
- `vx sync --out <file>` writes the same text to the file named instead of the snapshot. Arguments the tool cannot read write nothing and ask nothing (before this, `vx sync <anything>` was a plain sync, so a mistyped option would have rewritten the snapshot).

## Piece 1 — the pin, before the fix

`Tools/vx-pins.py` (`python3 -I Tools/vx-pins.py`), headless: made-up issues, a stand-in for Linear that takes no notice of the filter and answers a node's team only when the query asks for it, a made-up key, the snapshot path pointed at a temporary folder, the Keychain and the network closed. On the tool as it stands at `014f1678f` (unchanged on this branch):

```
PASS R1 — the two teams' rows render byte for byte as they did before the tool knew about teams
FAIL R2 — a third team's issue brings neither its row nor its project's heading — …
FAIL R3 — a third team's issue inside a project of ours brings no row — …
FAIL R4 — a third team's issue with no project, or waiting on her, brings no row and no heading — …
FAIL R5 — a third team's parent brings no row, and its child of ours still has one — …
FAIL R6 — the team decides: a third team's issue that reads VX- everywhere is left out — …
FAIL R7 — an issue that names no team is left out — …
FAIL R8 — our board among a third team's issues is our board alone, the count line included — …
FAIL Q1 — every page's request asks Linear for the VX and VM teams and no other — the filter names these teams: none
FAIL Q2 — an answer wider than the request still writes our board alone, and says nothing of theirs — it said: vx sync: wrote notes/TICKETS.md (13 open tickets).
PASS S1 — a plain sync writes the snapshot and says so in the same words
FAIL S2 — sync --out writes to the path named and leaves the snapshot alone — the snapshot itself was written
FAIL S3 — a sync whose arguments it cannot read writes nothing and asks nothing — `sync --out` wrote the snapshot
PASS S4 — the repo's own notes/TICKETS.md is untouched
vx-pins: 14 expectations, 3 hold, 11 fail (R2 R3 R4 R5 R6 R7 R8 Q1 Q2 S2 S3)
```

(`…` stands for the made-up rows the pin prints; "the snapshot" in S2 and S3 is the temporary folder's stand-in.) R1 green on the old tool is what makes its text the old renderer's own bytes: the fix has to keep it green.

## Piece 2 — the fix

As designed, in `Tools/vx` alone: `TEAMS`, the query's team filter and the team key it asks for, `of_our_teams` at the top of `render`, `--out`, and the refusal of arguments it cannot read (the usage text, exit 2). When an answer is wider than the request, `sync` says how many issues it left out, by count alone. The pins on the fix, on the Homebrew Python 3.12 and on macOS's own `/usr/bin/python3`: "vx-pins: 14 expectations, 14 hold, 0 fail". R1 is among them, so the two teams' board is the old renderer's text byte for byte.

## Piece 3 — red without the fix

**The mutants** (`python3 -I Tools/vx-pins.py --mutants`; each takes one rule out of a copy held in memory):

```
RED the query has no team filter — wants Q1 — red: Q1
RED render leaves nobody out — wants R2 R3 R4 R5 R6 R7 R8 Q2 — red: R2 R3 R4 R5 R6 R7 R8 Q2
RED the identifier's prefix decides — wants R6 R7 — red: R6 R7 R8 Q2
RED an issue that names no team is ours — wants R7 — red: R7
RED the query does not ask for the team — wants Q2 S1 — red: Q2 S1 S2
RED the phone's board is forgotten — wants R1 Q1 — red: R1 R8 Q1 Q2 S1 S2
RED the count is of all that was answered — wants Q2 — red: Q2
RED --out is not heeded — wants S2 — red: S2
RED arguments it cannot read are a plain sync — wants S3 — red: S3
vx-pins: 9 mutants, 9 red, 0 not
```

**The revert, named before it starts:** `Tools/vx` given its text from before the fix (`ea514e9f8`), the pins run against it, then `git restore --staged --worktree Tools/vx` and `git diff` empty. **Done:** on the old text "vx-pins: 14 expectations, 3 hold, 11 fail (R2 R3 R4 R5 R6 R7 R8 Q1 Q2 S2 S3)", the same eleven as before the fix; restored, `git diff` and `git status` empty; on the restored file "vx-pins: 14 expectations, 14 hold, 0 fail".

## Piece 4 — the one live check

`Tools/vx sync --out <a file in the scratch folder, outside the repo>`, run once on 2026-12-22, with the API key read by the tool's own road. It said "vx sync: wrote <file> (699 open tickets)." and nothing about issues left out, so Linear honoured the team filter and the second belt had nothing to catch. The file, counted by a script and then deleted:

| What | Count |
|---|---|
| Issues (one row each under the project headings) | 699, all distinct; the file's own count line says 699 |
| With a `VX-` identifier | 472 |
| With a `VM-` identifier | 227 |
| With any other prefix | 0 |
| Rows repeated under "Needs Lillian" | 39 (37 `VX-`, 2 `VM-`), each also under its project |
| Headings | 17: "Needs Lillian", "No project" and 15 projects, each with at least one `VX-` or `VM-` row under it and no other row |
| Lines that are neither the header, a heading, a row nor the count | 0 |

`notes/TICKETS.md` was not written: its checksum, here and in main's checkout, was the same before and after, and no commit of this unit touches it.

## FOR THE ORCHESTRATOR

1. **The first plain `Tools/vx sync` on main after the merge** rewrites the snapshot without the third team's rows. Until then main's file still carries that team's rows.
2. **A project's name is published when one of our issues sits in it.** That is unchanged and is what the snapshot is for; if a project is ever shared with another team, its name reaches the file through our issue. All 15 project names on today's board read as Variorum's own; whether Linear also seats another team in one of them was not looked up.
3. **`vx sync` with an argument it cannot read now prints the usage and exits 2** instead of syncing. No caller in the repo passes one (every spelling of the command in the tracked files was listed: all plain).
