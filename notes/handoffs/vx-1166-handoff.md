# VX-1166 handoff — MCP parity, the structural acts (2026-12-03)

## Handled with you (2026-12-03)

Everything below is ruled, by your picks at the handoff: the AI's cuts stay exact; both counting rules stay; the new refusal sentences stay; the other 25 calls and all the run's words stand as built (the wrong-order sentence too); the typing race is accepted (VX-1190 closed); the three undo lines get fixed, OverallModel included (VX-1192, Todo); the missing contracts entry is ticketed beside VX-1191 (VX-1200); the site's MCP page is ticketed (VX-1201); the Trash after undo is fine as it is; a whitespace-only take will count as blank (VX-1194, Todo). The one thing still yours: re-seed your real store's field guide when you like (item 7). QUESTIONS #291's addendum carries your picks word for word.

## Your checklist

1. **Decide the run's 29 provisional calls** — QUESTIONS #291 in `notes/QUESTIONS.md`, each built to the option named with the alternatives beside it. The three that matter most:
   - Should an AI's cut snap to word edges the way yours does? Today it falls exactly where the quoted words begin or end, so an AI's extract can make a block out of part of a word, which goes past the model's rule that a block is at least a word. Keep it exact, snap it, or refuse an edge inside a word.
   - "The quoted words appear exactly once" is counted two ways on the wire: by bytes for the AI's edit, extract and move-into-a-new-take, by characters for its divide. They differ only for words that sit inside a single character (an accent, one face of a family emoji). Keep both, or pick one.
   - Three refusals now say new words on calls that worked before: a cut inside a character, quoted words with only spaces before them, and a second block that does not exist beside a fanned first block (that last one closes a leak, so it is not really a choice). Every call that landed before still lands the same.
2. **A wording pass over the new tool words** — the five tools' descriptions, their refusals, the receipt and Activity lines, the four new undo labels, and the field guide's two new sentences in lesson 3. They are listed word for word in the run record's "Authored sentences" sections.
3. **The undo lines in the canon** say the ⌥⌘Z stack holds structural acts only, while Delete in Every Take, Replace All in Every Take and the AI's edit and restore also put entries there. One of the three lines is in OverallModel, which is yours: say whether they should name this (VX-1192, waiting on you).
4. **OverallModel's own list of insurance savepoints** names the AI's edit bracket but not its restore bracket (AppSpec and MCPSpec now name both). It points at AppSpec for the full list, so it is not wrong: add it or leave it.
5. **One sentence an AI hears:** naming two blocks in the wrong order, or blocks in two notes, it is told "Something sits between these blocks — a block that hasn't arrived yet, or one that landed since you selected. Nothing was changed." That was already so before this run. Keep it or reword it.
6. **The typing race the walk found:** if your keystrokes are still arriving when an AI's act lands, they land on the old text and the save rescues them — your text stays and the act's becomes a take labelled "conflict". Nothing is lost. Decide whether an act should wait for your typing to settle, or the page should say what happened (VX-1190, waiting on you).
7. **Your real store's field guide** keeps the old lesson 3 until you re-seed it. Re-seed when you like, behind the safety copy.
8. **The site's public MCP guide page** lists the door's acts and does not name these five yet. Update it at your word.
9. **Two gaps in OperationContracts, flagged and not written:** there is no entry at all for Move Take into a Block Below and Turn All Takes into Blocks (say if you want it written), and the plain divide's entry does not say the AI's divide reaches it on a block with one take (VX-1191, a small canon fix).
10. **Something you may notice:** after ⌥⌘Z on a structural act, the blocks that act made sit in the Trash as deleted blocks. Your own ⌥⌘Z does the same; nothing was changed. Say if you want it ticketed.
11. **The merged branch** `vx-1166-mcp-structural-acts`: deleted on GitHub and locally at the closeout; nothing for you to do.

## What the run did

PR #56 (merge `e3cec9c21`) gives an AI client your structural acts at the edit level: it can pull a passage at a block's start or end into its own block (your Extract, the passage named by the words it starts or ends with), move a passage out of a take into a new take, turn a take — or every take a block has except the one it shows — into blocks below, divide a block with its other takes kept on the top block or the bottom one, copied to both, or placed take by take, and merge two blocks bringing every take, joining only the two shown, or pairing takes by hand. Each lands as one ⌥⌘Z entry naming the client, after your pending typing. A call that names none of the new forms lands exactly as it did; three of its refusals say new words (the checklist's first item). Found and fixed on the way: `merge_blocks` could tell a hidden second block from a missing one beside a fanned first block; it now answers them alike. Your two riders are in canon: the AI's restore bracket named beside its edit bracket, and the full contract of the operation behind Delete and Replace All in Every Take.

The evidence: the door's whole test target 815 tests in 150 suites green, the core suites the batches named 714 in 74; the pins of the old calls byte-identical from start to end; three staged windows of the app's tests green, the last 156 tests in 24 suites with the tutorial walk; one cold review round with no blocker or major finding; and the closing walk on the dev-store Debug app — a real client calling every new tool and form while your side was watched, every line green. The merge gate: green on both legs — your whole Mac test target (6,748 tests) and the whole phone target (1,335 tests), with only the known issues main already carries.

## Your rulings, against what shipped

Each shipped as you ruled. The ladder ran on Opus by your ruling after the Fable limit. Your "exactly as today" holds for every call that lands, with the three refusal wordings in call 1. The run left the older comment markers for the ticketed MCP pass, as you picked. Your two riders shipped in exactly their places; what they surfaced is items 3 and 4. The full reconciliation is the record's THE RULINGS RECONCILED.

`Tools/canon-size`: 125,330 / 150,000 (headroom 24,670) on the branch — re-read on the merged tree: 125,330 / 150,000, no crossing.

MOBILE PARITY: nothing mobile-visible — the MCP door runs only in the Mac app, the operations it wraps are unchanged for the phone, and lesson 3's new sentences reach a phone only as synced note text after your re-seed.

The record (FOR A LATER READER at its top): `notes/plans/vx-1166-execution-plan.md`.

## Tickets filed by this run

Tickets filed:
- [x] VX-1179 (Medium, Bug, Done): the AI's merge could tell a hidden second block from a missing one when the first block had several takes — found and fixed in the run.
- [x] VX-1189 (Low, Umbrella, Canceled): MCP residuals — dissolved at your word; its doc tickets moved to the docs pass VX-1202, the MCP comment pass to the parity umbrella VX-1046.
- [ ] VX-1202 (Low, Umbrella, Todo): your docs pass — every ticket that updates the canon, the specs, runbooks and READMEs, or the site's copy, each tagged Docs.
- [x] VX-1190 (Low, Improvement, Canceled — accepted as the safety net): an AI act that lands while your keystrokes are still arriving leaves its change and your typing side by side, with a conflict take.
- [ ] VX-1192 (Low, Debt, Todo — fix all three, OverallModel too): canon says structural undo is for structural operations only, which three operations contradict; one of the lines is in OverallModel.
- [ ] VX-1194 (Low, Improvement, Todo — count whitespace as blank): turning takes into blocks makes a block of a take that holds only spaces or line breaks.
- [ ] VX-1191 (Low, Debt, Todo): OperationContracts' divide line doesn't say the AI's divide reaches it on a block with one take.
- [ ] VX-1193 (Low, Improvement, Todo): the walk's lessons, for the walk kit's README.
- [ ] VX-1195 (Low, Debt, Todo): Delete and Replace in Every Take have no SurfaceContracts line, and their operation file's comments break the comment rule.
- [ ] VX-1184 (Low, Debt, Backlog): a comment pass over the MCP code and tests after the parity umbrellas merge — your pick.
- [ ] VX-1200 (Low, Debt, Todo): OperationContracts has no entry for Move Take into a Block Below and Turn All Takes into Blocks.
- [ ] VX-1201 (Low, Improvement, Todo): the site's MCP guide page names the five new acts.
