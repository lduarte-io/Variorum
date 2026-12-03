# The same-name tag fold — what the run found, and the choices

*A design memo for the author, written by the VX-1151 run's architect on 2026-12-03. Nothing here is built. The evidence is in `notes/plans/vx-1151-execution-plan.md`, batch 1; the tickets are VX-1156, VX-1171, VX-1172 and VX-1178.*

## In one paragraph

VX-1156 asked for one thing: a tag's chosen colour should survive a new device's first sync. Fixing it properly meant changing how sync folds two same-named tags into one, and each attempt to change that rule was stopped by a check before any code landed. The last check was a randomized test built for this purpose, and it found that the fold **as it ships today** can lose a note's tag, or a re-made tag, on four rare roads. So this is no longer a polish fix. It is a design decision about the fold, and it is yours.

## What the fold is

A tag is identified by its id, not its name. When two devices each make a tag with the same name before they have synced — or a fresh install's starter tag meets the account's — the server ends up with two tags of one name. Each device then folds them: it picks one to keep, moves the other's applications onto it, and retires the other.

Today the one to keep is whichever has the smaller random id. That is a coin toss, which is how your coloured tag could lose to a fresh install's uncoloured copy.

## What we learned, in order

1. **The keeper.** You ruled that the account's tag should win. Built as "the earlier-created tag keeps", this gives that result when a fresh install joins. It needed two more pieces to be safe: the push must send tags in that same order, and a re-made tag must wait behind the delete of the tag it replaces.
2. **Three sample tags tie.** The sample books' tags (`machiavelli`, `sherlock holmes`, `jekyll and hyde`) are stamped with the book's publication date, so two copies always tie. VX-1171 would stamp them at install time.
3. **Terms go dead.** A pin confirmed that a gathering's rule, a lane or a book's outflow that names the retired tag stops working after a fold (VX-1172).
4. **The shipped fold loses tags.** The randomized test found the four roads below in today's code (VX-1178).

## The four roads

All four need more than one device, work done offline, and an upload that is interrupted or refused. None needs anything unusual from you beyond that.

- **R1 — a re-made tag vanishes.** You delete a tag and make it again. Another device changed that tag a moment earlier, so the server refuses the delete. The new tag goes up first; the other device sees two tags of one name, keeps the old one and retires the new one; then your delete lands. No tag of that name is left.
- **R2 — a note loses its tag after a fold.** Two copies of a tag were folded. Later the surviving tag is edited — given a colour, say. A device that still wears the retired copy on a note it has not uploaded yet now downloads the retirement *before* the survivor, and the note loses the tag.
- **R3 — the same loss by another door.** The retirement reaches that device as a refused upload rather than through its download.
- **R4 — two rules disagree.** One note wears both copies, applied on two devices. One device keeps "the survivor's application"; the other keeps "the application with the smaller id". Each drops the other's, and the note loses the tag.

**How often.** In 1,000 random scripts weighted heavily toward interrupted uploads, today's code lost something in 5. The prototype of the design in point 1 lost something in 3: it closes R1, and R2 and R4 remain. Real use is far gentler than those scripts, so these are rare — but each is a silent loss, and each is in the app that is shipping.

## What is on the branch now

- No change to the sync code.
- The randomized test (`TagPathFoldSoakTests`), holding today's exact failures as known issues, so any change to the fold is measured against it.
- Convergence pins for the weaves found by hand (`TagPathDrainConvergenceTests`, `TagPathFoldTermsTests`).
- Two saved sketches of the designs that were tried.

## The choices

**A — a fold pointer (one new column).** The retired tag records which tag it was folded into. A retirement can then always be told apart from your delete, and it never takes anything with it: whenever any device meets an application — or a rule, a lane, an outflow — under a folded tag, it moves it to the survivor. The order things arrive in stops mattering.
- Closes R2 and R3 by construction, and VX-1172 with it. R4 needs its one-rule fix either way; R1 keeps the "re-made tag waits behind its delete" piece.
- Costs one new column on `tag`. It can ride the marker-16 event you have not deployed yet — the artifact gains one line and your deploy window keeps its shape. After that deploy, the same column would be its own event.
- The largest build: its own design, its own run, and the randomized test green as its bar.

**B — close each road without a new column.** Keep the keeper rule from point 1; make both devices use one rule for R4; and when a tag's death lands on a device that still holds live applications of it, hand those over to a live tag of the same name if one stands when the download finishes.
- No schema change. Closes R4, and R2 and R3 wherever the survivor has arrived by then.
- Weaker than A: it depends on the survivor being present at that moment, and it does nothing for VX-1172.

**C — land the measured improvement now, redesign after.** The keeper rule, the push order, the hold, the colour carry and the sample-tag stamp. This fixes what you reported (the colour) and R1, and stops a fresh install retiring your tag. R2, R3 and R4 stay exactly as they are today.
- The smallest step that helps, and measured: 3 losses in 1,000 scripts against today's 5.
- The fold would then be changed twice, in the riskiest part of the app.

**D — no sync change in 1.7.** The colour can still be lost on a new device. This goes against what you said on VX-1156.

## What I recommend

1. **Treat the fold as its own run**, not a batch of a polish run: VX-1156, VX-1171, VX-1172 and VX-1178 together, designed at a sitting with you, built to the randomized test.
2. **Choice A**, and decide it before the marker-16 deploy, because the column is free to add now and costly later.
3. **VX-1151 finishes as the lanes and colour faces** — its other five batches do not depend on any of this.
4. **1.7 waits for the fold run**, as you said it could. If you would rather not wait, C is the honest interim.

## What I need from you

- A, B, C or D — or a conversation first.
- Whether the fold becomes its own run, and whether 1.7 waits for it.
- VX-1171: the sample books' tags lose their publication-date stamp. Fine?
