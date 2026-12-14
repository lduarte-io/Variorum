# VX-1186 handoff — the tag fold

## Your checklist

1. **The fold is built and merged.** When sync merges two same-named tags, the kept one is the earlier-created, the other is retired with a pointer to what it became, and nothing that named the retired copy changes what it shows or does — rules, lanes, a book's collecting and tagging list, group-by, labels, Arrivals reasons, the Index's remembered grouping, what a shared gathering lets an AI client read, and a chosen colour, which is carried. Nothing stored is rewritten; everything reads through one resolver. The bar you set — the randomized test with no known issue left in it — is met: green on every invariant over seeds 1–1000. PENDING(gate result lines).
2. **The heal was built, then dropped under your own amendment (VX-1325, Needs Lillian).** Its four tests could not refuse one case: a tag you deleted OFFLINE that was never worn, whose same-named twin (made elsewhere, before the delete) reached the server first. Healing that pair would revive rules and lists you meant dead — the thing R-1186-9 forbids. Rather than chase a fifth test, the unit came out whole; one revert restores the build if you rule the other way. The fold ships without it; 1.7 does not wait. **You are asked:** heal only worn tags later, or no heal ever — it's written as options in VX-1325.
3. **Two Prince books are real (VX-1187, Confirmed, Needs Lillian).** A fresh install that seeds The Prince and then joins your account ends with two Prince books on every device — confirmed by a two-device test, held as a known issue. The fix would give the furniture fold a Prince grain or the pristine dedupe a Prince fact, which bends the 17y "any doubt keeps both" design you ratified. **You are asked:** whether to fold a pristine fresh-install Prince, and by which of the two roads.
4. **A sync bug that is NOT the fold: VX-1334 (High, Needs Lillian).** A change made right after an upload whose reply was lost is silently dropped at the device's next sync — confirmed for a tag's colour AND a note's title, so it is any detail of any row. Found by the randomized test (14 of 1,000 scripts). The fix changes what every table's merge does when a never-acknowledged row meets its own upload coming back, and has a corner after a mirror reset, so it was pinned (`LostReplyChangeTests`, failing loud the day it's fixed) and left for your ruling. **You are asked:** whether its fix rides before 1.7.
5. **The marker-16 artifact gained the fold column; the deploy is still yours alone.** `Server/supabase/19_vx1085_lanes.sql` and `notes/plans/vx-1085-deploy-checklist.md` were amended in place and never run. One NEW checklist requirement: every syncing device must carry a build from this run's merge or later BEFORE the deploy — a main build cut between PR #46 and this merge speaks marker 16 without the column and would fail its first pulled tag with an unknown-column error instead of the clean "update first" refusal. **You are asked (small):** keep marker 16 with that checklist line, or move the undeployed event to 17 for the clean refusal — one changed line in the artifact, my recommendation if any pre-merge marker-16 build might still be installed anywhere.
6. **The rest of the morning bundle** (the plan's section 9): the cascade trigger's one added condition (a retirement cascades nothing — the run's one trigger change, D-3); the design's PROVISIONAL decisions D-1…D-6 with alternatives; the colour's four recorded costs (rare races, none losing a colour you chose on the tag you kept); whether a fold should make a living book catch up (it doesn't today; gatherings show the notes at once); the E2EE disclosure line (the pointer says two of your tags once shared a name's place, never the name).
7. **Nothing of the tag-delete work was touched** (your fence): `deleteTag`, the unused sweep and their words are as they were. The tag-delete build (VX-1323) starts now that this has merged; how it tells sync's retirement from your delete is in the run record's FOR A LATER READER.

## The gate (every line the run's own)

- PENDING(core result line)
- PENDING(whole-Mac under active-host result line)
- PENDING(phone whole-target result line)
- PENDING(the four revert legs: each hosted pin green → red on the reverted hunk → restored)
- Known issues in the whole-Mac run, each named to its ticket: PENDING.

## Tickets filed by this run

- [ ] VX-1334 (High, Bug, Needs Lillian): a change right after a lost-reply upload is dropped at the next sync — any detail, any row; fix is a merge-rule change, your call.
- [ ] VX-1335 (Medium, Bug, Todo): book settings' lanes rows (name and colour) and the rule editor's pill colour still read a retired tag as dead — the second merger of VX-1186/VX-1232 makes the bounded hunk.
- [ ] PENDING(closeout Lows, minted at the close: the shelf chip's twice-listed survivor path; the small faces list)

## Standing state

- MOBILE PARITY: nothing mobile-visible of its own — the fold and the read-through live in core and `Shared/`, which compile into the phone; the phone's faces list live tags only. (No `notes/MobileSoul.md` row owed.)
- `Tools/canon-size`: PENDING(line).
- The `Sync/`-custody slot: released to dec11 at this run's hard stop ("nothing further owed"); dec11 then starts VX-1323 per your standing instruction.
- The run record (FOR A LATER READER first): `notes/plans/vx-1186-execution-plan.md`. The design: `notes/plans/vx-1186/design.md`. Her rulings: `notes/plans/vx-1186/design-sitting.md`. The cold design read: `notes/plans/vx-1186/design-read-opus.md`. The ladder: `notes/plans/vx-1186-ladder-r1-opus.md` (closed at round 1: 0 BLOCKER, 0 MAJOR, 5 MINOR, 2 NIT, all dispositioned).
