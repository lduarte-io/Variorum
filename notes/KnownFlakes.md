# Known flakes — the gate's written list

The gate rule ("Reading a gate", carried whole in the run-phase, architect-phase and stage-coordinator skills) counts a failure as a known flake only if its test is on this list, its ticket is open, and it passes alone right after. Anything else is a red gate. A stage coordinator may add a line provisionally, and mints a ticket for it when it does, so the line reaches the author without a gate waiting on her. Any other session proposes its line to the coordinator.

| Test | Ticket | What is known |
|---|---|---|
| `MastheadLayoutTests`: the path chip and the tag cluster never intersect (the Study and Terminal cases) | VX-499 | Fails rarely in a whole-Mac run and passes alone. Not traced. |
| `BookMintLandingTests`: a note minted from the Index arrives live with the caret | VX-1287 | Failed once in a whole-Mac run; not reproduced alone or under load. If it fails again its message names which of two suspected causes happened. |
| `BookViewTests`: realization cost stays flat as the reading grows | VX-1388 | PROVISIONAL (added by the wave's closing session as coordinator; the author's to keep or strike). One timed sample of a 20-note and a 200-note first layout against `large < small * 5 + 50`; the margin is a few milliseconds in every whole-Mac run. Failed in two whole-Mac gates, both on a host holding swept pages; passes alone. |

## Not on this list, on purpose

- **A test that fails every time alone is a bug, never a flake.** The Takes margin-grid landing test (VX-953) is one.
- **A known issue marked inside a test is not a flake.** It is counted in the run's own result line ("with N known issues") and is tied to an open bug ticket: the find bar's lost keyboard (VX-1293) is marked this way until its fix lands. A gate line still names any known issue the run itself added.

## Where a kept red log lives

In the main checkout's ignored `App/Variorum/DerivedData/<effort>-evidence/`, until the failure's ticket closes; the ticket names the folder. An effort's worktree is removed at its merge, so a log kept only there is lost.
