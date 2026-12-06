# VX-1202 handoff — the docs and comment pass

## Your checklist

1. **VX-949, the restore runbook — the one item here that is more than wording.** The runbook's §7 (the same text the app writes into every backup as `RESTORE.md`) tells someone who lost a Mac to use Replace All Keys, "so nothing it holds opens anything new". The run traced that this is not true in Standard: Replace All Keys puts the new key under this Mac's existing Apple key and does not replace the account's sync key, so a lost Standard Mac signed into your Apple account keeps a way in. The field guide's recipe (three moves ending in Use Castle) is the true road. Your ruling R-1202-1 said to reuse only the guide's sentences, and they fit only part of the lost-device case, so nothing changed. The mismatch and a marked draft (⟦…⟧ marks every word that is not the guide's or the runbook's own) are in `notes/plans/vx-1202-docs-and-comment-pass.md`, section "VX-949 — held for her". The runbook also names a Settings ▸ Account pane that does not exist. VX-949 is Needs Lillian.
2. **VX-1253 and VX-1254, the two drafts you asked to see before anything landed:** `notes/plans/vx-1202/drafts-for-her.md` (the facts behind each line: `notes/plans/vx-1202/drafts-facts.md`). VX-1254: four places in `notes/mcp-invisibility-residuals.md`, each before and after. VX-1253: four tool descriptions that name an AI edit's commits as quiet commits, then six places the 90-day rule could be taught, none assumed (the session's own suggestion is labelled as such). One thing found while gathering the facts: your I5 sentence and Settings' help line can each be read as "exactly ten remain after 90 days", while the code keeps the ten newest at any age and removes each other quiet commit once it is 90 days old; the drafts file offers a wording that matches the code. Both tickets are Needs Lillian.
3. **The Opus and Fable comparison you asked for (R-1202-4):** PR 1 only, since you moved the run to Opus before PR 2 (R-1202-5). In the record, "THE COMPARISON — PR 1". In short: neither review found a BLOCKER or a MAJOR; their findings did not overlap; more than half of Fable 5.2's were copies of corrected sentences outside the diff (a fourth home of the AI-write sentence among them), and two were errors in sentences PR 1 wrote that the Opus round had read and passed.
4. **One OverallModel sentence the run drafted** under your ruling "Fix all three, OverallModel too" (VX-1192): §3's structural-undo paragraph now names the three operations that rewrite takes' text and the AI door's other writes. Before and after: the record's "THE FABLE 5.2 LADDER CLOSES".
5. **Two Needs Lillian tickets the run filed:** VX-1309 (OverallModel §8 and AppSpec §3, in sections you mark settled, still say every mutation is an operation; PR 1 added sync's own writes as the exception in AppSpec §9) and VX-1311 (your gate rule's "short written list" of known flakes does not exist yet, and a kept red log has no named place once the worktree is removed).
6. **Three test comments outside your allowed test files** still repeat sentences this pass corrected (VX-1303). Say if you want them done; they are one line each.

## What landed

- **PR 1, #68, merge `cbe7a24ce` — canon, specs and skills.** Your six sentences in OverallModel and CoreDescription, character for character; the contract lines every ruling of R-1236 settled (AppSpec, OperationContracts, SurfaceContracts, MCPSpec, SyncSpec); the gate rule and three run rules in the three skills and CLAUDE.md; the walker README's facts; VX-1256's three dated corrections to the lanes-run records.
- **PR 2, #70, merge `c767d17ac` — the comment pass and the Castle wording.** The MCP door's comments (VX-1184: `Sources/VariorumMCP`, its package tests, the app's MCP suites — seven sessions); the thirteen stale comments and their twins (VX-1240); the pointer cards that still stated the retired Fable-review default; your four Castle sentences and rule 27's never-list line on the regenerated walk page, and rule 8 and the ledger line in CastleRules (VX-1251, VX-485). Every changed Swift file is identical to main's with comments stripped, except the walk's fixture and prose, which carry your sentences; the round-1 reviewer proved it with the compiler.
- **The reviews:** each PR's Opus ladder closed at one round with no BLOCKER or MAJOR (PR 1: six minor, four nits; PR 2: four minor, three nits); PR 1 also had the Fable 5.2 review (seven minor, six nits, no dispute).
- **Gates:** core package "Test run with 4567 tests in 633 suites passed … with 15 known issues" (the suites' own declared records), MCP "925 tests in 159 suites passed", Protection "549 tests in 123 suites passed … with 5 known issues"; the hosted gate for PR 2, at `9cde9b86c` (the 57 types its comments touched): "✔ Test run with 362 tests in 57 suites passed after 84.666 seconds." (Tools/assert-tests-ran: executed 355, passed 355, failed 0, skipped 7 — all seven in the six capture suites by their own flags; no restart).
- **The phone leg was waived by the stage coordinator `dec5`:** its own comment-stripped check found all six `Shared/` files the phone compiles comment-only, the condition its predecessor used.
- `Tools/canon-size`: 129,366 / 150,000. MOBILE PARITY: nothing mobile-visible (the six `Shared/` files the phone compiles changed comments only).

## Where it lives

The record: `notes/plans/vx-1202-docs-and-comment-pass.md` (FOR A LATER READER at its top). The intake it applied: `notes/plans/vx-1236-course-findings-intake.md`. VX-1202 stays open, Needs Lillian, for VX-949, VX-1253 and VX-1254.

## Tickets filed

Tickets filed:
- [ ] VX-1311 (Medium, Improvement, Needs Lillian): your gate rule's written list of known flakes does not exist, and a kept red log has no named place.
- [ ] VX-1300 (Low, Umbrella, Todo): VX-1202's residuals — what the docs and comment pass found and left.
- [ ] VX-1301 (Low, Debt, Todo): MCPSpec, the door and its comments disagree in four small places.
- [ ] VX-1302 (Low, Debt, Todo): archiveBlock and unarchiveBlock have no contract entry; AppSpec §7's not-seeded list names the wrong query file.
- [ ] VX-1303 (Low, Debt, Todo): three test comments repeat sentences the docs pass corrected.
- [ ] VX-1304 (Low, Debt, Todo): a string pass — test names, display strings and #expect messages still carry run, unit and status ids.
- [ ] VX-1305 (Low, Debt, Todo): comment pointers the comment pass could not trace (E13, §19, P-2).
- [ ] VX-1306 (Low, Debt, Todo): the editor seam's BlockRangeIndex.swift still carries history in its comments.
- [ ] VX-1307 (Low, Debt, Todo): warnings the comment pass saw.
- [ ] VX-1308 (Low, Improvement, Todo): MCPGatheringIconTests never pins a gathering's own grant lighting the icon.
- [ ] VX-1309 (Low, Debt, Needs Lillian): two settled sentences now sit beside AppSpec §9's carve-out for sync's own writes.
- [ ] VX-1310 (Low, Bug, Todo): the walk helpers stop when vis-ax press exits 2, even when the press landed.
