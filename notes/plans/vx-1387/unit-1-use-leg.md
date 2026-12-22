# VX-1387, unit 1 — the use leg: the real Codex client at the Debug app's door (VX-1385)

The plan run here: `notes/plans/vx-1387/unit-1-codex-handshake.md`, piece 4 (legs U0 to U9). The ruling: A-1387-6. No code is changed by this leg.

**Not done, said first:** the leg STOPPED in U1, before the real client was started. U2 to U8 did not run. No setup key was copied, no client connected, nothing was approved, and the handshake against the Debug door is NOT shown. VX-1385's use evidence is still owed.

**The verdict:** no verdict on the handshake. The leg was stopped by the plan's own rule: someone was at the machine.

## LIVE STATUS

| Leg | State |
|---|---|
| U0 — the claim, the grants, no Variorum running | DONE |
| U1 — the Debug app launched, the main window | LAUNCHED, then STOPPED: a key was pressed on the built-in keyboard while the app was up |
| U2 — Settings ▸ MCP, the server running | NOT RUN |
| U3 — a setup key copied for Codex | NOT RUN |
| U4 — the real client's handshake | NOT RUN |
| U5 — the approval in the pane | NOT RUN |
| U6 — a tool call on the same connection | NOT RUN |
| U7 — the tools the model is offered | NOT RUN |
| U8 — the Activity tab | NOT RUN |
| U9 — everything put back | DONE for what had been touched: the app quit, the work folder deleted |

## What it ran on

- The app: the provisional shared tree's Debug product (tree `0496e52fb`: this run's branch at `971eb0761` with Takes & Compare merged in), version 1.7, `io.lduarte.Variorum.debug`. Nothing was built here.
- The client: never started.
- The stage: held by the orchestrator as `vx-1387` before the leg began and still held after it; not claimed, renewed or released here.

## What each leg showed

**U0.** The plan asks for the claim held, the grants, and no Variorum running. The stage read held as `vx-1387`. "setup ok — helpers compiled, grants AX/SCREEN/System Events held, both typing helpers mode 700, the walk build present". Zero instances; the installed app not running.

**U1.** The plan asks for the main window and the found posture. "plain launch pid 13393 (zero VARIORUM_ keys)" at 05:24:12 local. The main window came up on the Bookcase, unlocked, with no What's New sheet. One capture, `U1-launch`.

## Why it stopped

Two presses were read at the built-in keyboard, at about 05:19:52 and 05:24:20 local. The second came 8 seconds after the app's window appeared.

- **How they were read.** `pmset -g assertions` names the device behind the last user activity: "service:AppleHIDKeyboardEventDriverV2 product:Apple Internal Keyboard / Trackpad eventType:3", its age equal to the system's idle clock both times.
- **Not this leg's own.** No key, click or press was sent at any point. The acts that ran near those moments (a window capture, the grant check, opening System Events, the window and words reads) were run again with the idle clock watched: it climbed from 76.9 to 87.7 seconds through all of them without a reset.
- **What is not known:** who pressed, or why. Each was a single press with the idle clock climbing after it; 4 minutes and 11 seconds of quiet were watched between the two, and the launch was made on the strength of that.
- **`guard.sh --author` passed every time it was asked.** It refuses only when the last input is under 2 seconds old, so it does not see a press made between two acts. The stop was made on the plan's words ("someone at the machine (never retried)"), not on the guard's exit.

## The posture found and left

| | Found | Left |
|---|---|---|
| The library | unlocked at launch; no passphrase typed | the same |
| Sync | "Sync off (dev store)", with the restore-hold bar and its Resume Sync button | the same; never pressed; the hold marker still there |
| The MCP server | its socket was present within 9 seconds of the launch, so the switch looks on; not read in the pane | untouched; the socket went with the quit |
| Client rows and grants | not read | untouched |
| Appearance | dark, by the local preference; the voice was not read in Settings | untouched |

The launch itself did what every Debug launch does: it wrote one backup pair, copied it to the picked backups folder, and moved the app's own backup stamps in its preferences.

## Put back

- The app was asked to quit by its recorded PID, after checking that the PID ran from the walk's own bundle: "terminate accepted: true", then zero instances at 05:26:03.
- The leg's work folder was deleted whole. It never held a key. The clipboard was not touched.
- No process of the leg is running: no app, no client, no shim, no model stand-in.
- Kept in the gitignored evidence folder (`App/Variorum/DerivedData/vx1387-walk-evidence`): the one capture, the app's log, the walk log, the compiled helpers.

## For the next runner

- Everything up to the main window works as planned, and there is no unlock to do. Start again from U0; nothing is half done.
- Before each act, read the device line above as well as the guard. A press whose device is the built-in keyboard or trackpad, newer than the leg's start, is a person.
- The leg needs the machine to itself for about 30 minutes, so it is worth asking for that, or putting the ambient up, before the GO.
