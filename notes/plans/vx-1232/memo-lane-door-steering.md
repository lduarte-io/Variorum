# When a lane's "+" greys but a note could still go there

*A design memo for Lillian (VX-1183). Nothing in it is built or decided. It lays out what happens today, the two kinds of false grey, the options and what each costs, and a recommendation, for you to rule on at a sitting. Every example and count here was checked against the planner by a throwaway probe; its output lines are quoted under "Checked", and the probe's text is kept in the batch record, `notes/plans/vx-1232/batch-6-memo.md`.*

## 1. What a lane's "+" does today

Every lane in a gathering has its own "+ new note": on the lane's heading on the page, on its row in the navigator, and on its heading in List. The door promises a new note that lands in that lane.

A gathering holds nothing, so a note is "in" a lane only by the tags it wears. The door gives the new note the tags the gathering's rule asks for and the tags the lane's rule asks for, and no more: only what a rule asks for, and the star where a rule asks for one. A "not" never makes it add a tag. "Not #edited" is kept by leaving #edited off.

A note goes to the first lane it matches. So before the door goes live, it checks where that new note would really go. If an earlier lane would catch it, the door asks again, this time also telling the planner to stay out of every earlier lane. If that fails, it asks once more in a simpler way (the fix for VX-1138). If no ask gets the note into the lane, the "+" greys, and its hover says:

> A new note here would file under ‹the earlier lane›, which comes first.

When the door is live, its hover lists what the note will wear. In a gathering of #week with a lane "Tuesday" (#tuesday), it says "A new note tagged #week #tuesday, in Tuesday".

The same grey reaches the "+ new note" at the foot of the page and ⌥⌘N while you are on a note in that lane, because those doors make their note in the lane of the note you are on.

The weak spot: "stay out of an earlier lane" is itself a "not". When the earlier lane is a "not" too ("not #edited"), staying out of it means "not not #edited", which is wearing #edited. The planner never adds a tag to meet a "not", so it never finds that way in.

*Checked:* `press "Tuesday" +: LIVE — A new note tagged #week #tuesday, in Tuesday`

## 2. The two kinds

The sweep that found this (VX-1138's) pressed every lane's "+" in 2,000 random gatherings with lanes, drawn heavy with "not": 10,480 lane doors, half on your own door and half through the MCP door's planner. It found **703 greys where some note could still land in the lane**, about one lane door in fifteen. No MCP tool asks for a note in a lane today. **On your own door it is 318 of 5,240 doors, about one in sixteen**: 210 of kind 1 and 108 of kind 2.

*Checked:* the sweep in the repo, re-run: its four seeds' lines say 157, 181, 198 and 167 after the fix (703), of which 94, 100, 120 and 106 need a tag the rules name only under a "not" (420, so 283 the other kind). The probe's replay of the same draw gives the same 703, 420 and 283.

### Kind 1 — the way in is a tag only a "not" names (420 of 703; 210 on your door)

An earlier lane says "not #x", so only notes wearing #x get past it. But no rule asks a note to wear #x: the earlier lane names it only to keep notes out.

**Example 1a.** The gathering "Essays" shows every note tagged #essay. Its lanes, in order:
1. "Not yet edited" — not #edited
2. "Long reads" — #long

You press "+ new note" on "Long reads". The door would make a note tagged #essay #long. That note files under "Not yet edited", so the "+" greys: "A new note here would file under Not yet edited, which comes first." Yet a note tagged #essay #long #edited sits in "Long reads". Every note in "Long reads" wears #edited, because "Not yet edited" catches the rest. With such a note in the lane, the "+" still greys.

*Checked:* `press "Long reads" +: GREY — A new note here would file under Not yet edited, which comes first.` · `a note tagged #essay #long #edited files under "Long reads"`

**Example 1b.** The gathering "Recipes" shows every note tagged #recipe. Its lanes:
1. "To try" — #quick and not #tried
2. "Weeknight" — #quick

"+ new note" on "Weeknight" greys: "A new note here would file under To try, which comes first." A note tagged #recipe #quick #tried sits in "Weeknight". Here the earlier lane is not a bare "not". It is "#quick and not #tried", and a quick recipe gets past it only by wearing #tried.

*Checked:* `press "Weeknight" +: GREY — A new note here would file under To try, which comes first.` · `a note tagged #recipe #quick #tried files under "Weeknight"`

### Kind 2 — the way in is a tag the gathering or the lane already asks for (283 of 703; 108 on your door)

Here the tag the note needs is one the gathering's or this lane's own rule names, often as one choice of an "any of". But the planner settled that choice with another tag, and the earlier lane's "not" turns the needed tag into a "not not", which it never adds.

**Example 2a.** The gathering "Travel" shows notes tagged any of #travel, #food. Its lanes:
1. "Food at home" — #food and not #travel
2. "Everything else" — not #food
3. "Trips to plan" — #travel and not #booked

"+ new note" on "Trips to plan" would make a note tagged #travel. That note has no #food, so "Everything else" catches it, and the "+" greys: "A new note here would file under Everything else, which comes first." A note tagged #travel #food sits in "Trips to plan", and #food is one of the gathering's own tags. This shape comes about easily: a catch-all lane, then a new lane added under it ("+ add lane" adds at the end).

*Checked:* `the first ask plans #travel — such a note files under "Everything else"` · `press "Trips to plan" +: GREY — …` · `a note tagged #travel #food files under "Trips to plan"`

**Example 2b.** The gathering "Writing" shows notes tagged any of #book, #essay. Its lanes:
1. "Unpublished" — not #published
2. "Out in the world" — any of #published, #book

"+ new note" on "Out in the world" would make a note tagged #book, which meets both "any of"s at once. "Unpublished" catches it: "A new note here would file under Unpublished, which comes first." A note tagged #book #published sits in "Out in the world". #published is named by the lane itself, so this is kind 2. But the tag the door would add is a claim about the note, as #edited and #tried are in kind 1. The line between the kinds is where the rules name the tag, not what the tag means.

*Checked:* `the first ask plans #book — such a note files under "Unpublished"` · `a note tagged #book #published files under "Out in the world"`

**For contrast, an honest grey.** The gathering "Mail" (any of #letter, #postcard) has lanes "All mail" (any of #letter, #postcard), then "Postcards" (#postcard). No note can ever reach "Postcards", because "All mail" takes every postcard first. Its "+" greys with the same sentence, and there it is simply true. On your door the sweep met 727 greys like this, beside the 318 false ones.

*Checked:* `press "Postcards" +: GREY — A new note here would file under All mail, which comes first.` · `a note tagged #postcard files under "All mail"`

### How often, in lane sets a person would make

- **Lanes made with the one-click doors never meet it.** A lane per tag from New Gathering, "a lane for each tag under ‹family›", and "+ add lane" with a tag all make one-tag lanes. 125 of the sweep's draws had only one-tag lanes, and they hold no false grey.
- **Every one has an earlier lane with a "not" in it**, which only the rule editor makes: all 318 on your door. The lane that catches the note is a bare "not #x" catch-all in 187 of them. In 61 it is "#x and not #y", and in 62 it is "not (#x and #y)". In 8 it is a lane with no "not" of its own, and another "not" lane further up blocks the way round.
- **Taking out the draws nobody would make on purpose does not make it rarer.** That means a deleted tag in a rule, one tag named twice in one rule, or two lanes alike. It leaves 895 of the 2,000 draws, and 172 of your door's 318 false greys (110 kind 1, 62 kind 2): about one door in thirteen there. What makes this rare in life is a "not" lane standing above others.
- The draw is heavy with "not" on purpose. 251 of its 2,000 gatherings are VX-1138's own three-lane shape (61 of your 318 came from them), and about half of its lane rules carry a "not". So one in fifteen is a rate for lane sets full of "not", not for the lanes you have.

## 3. The options

**A. The grey stays, and says how a note gets in.** *(Either kind.)*
- *You would see:* the "+" stays greyed. Its hover names the way in: "A new note here would file under To try, which comes first. A note gets past it by also wearing #tried." (A draft; the words are yours.)
- *To build:* small. The sentence has one home. Naming the tag means reading which tags sit inside the earlier lane's "not". No door changes what it does.
- *Could surprise you:* nothing new. ⌥⌘N still greys while you are on a note in that lane.

**B. The door adds the tag the "not not" needs, if the gathering or the lane already asks for it.** *(Kind 2.)*
- *You would see:* the "+" is live, and its hover shows the extra tag before you press: "A new note tagged #travel #food, in Trips to plan".
- *To build:* one more ask, made only where today's door greys, so nothing that works today can change. That is how VX-1138's fix was built, and the same sweep proves it. The planner's own walk is not touched. **The ticket's own version is not enough.** It makes an earlier lane that is a bare "not #x" a reason to take #x, and that closes only 32 of your door's 108. Turning every earlier lane's "not" inside out closes 102 of the 108 (61 of the 62 in the plausible draws). For example, "not (#quick and not #tried)" becomes "not #quick, or #tried". The 6 left keep today's grey and words.
- *Could surprise you:* the note wears a tag you did not press for. Every living book that collects that tag hears it, and the note may join it or wait at its Arrivals. In 2b the extra tag is #published, on a note you have just begun.

*Checked (the option asked of the planner, only where today greys):* `option b2+ (all nots, named): plans #travel #food → files in "Trips to plan"` · `option b2+ (all nots, named): plans #book #published → files in "Out in the world"`

**C. The door may add a tag that only a "not" names.** *(Kind 1.)*
- *You would see:* the "+" is live: "A new note tagged #recipe #quick #tried, in Weeknight".
- *To build:* B without its guard. Turning every earlier "not" inside out with no guard closes 209 of your door's 210 kind 1, and with B, 316 of the 318 together. The ticket's bare-"not" version closes 123 of the 210 (it misses 1b, whose earlier lane is not a bare "not").
- *Could surprise you:* the most. The tag is one no rule asks for, and often a word about the note's state (#edited, #tried, #done) that is not yet true of a note you have not written. Books that collect it hear it too.

*Checked:* `option b1+ (all nots, any): plans #recipe #quick #tried → files in "Weeknight"` · `option b1+ (all nots, any): plans #essay #long #edited → files in "Long reads"`

**D. The door never greys for this reason: it makes the note where it can, and says where it went.** *(Both kinds.)*
- *You would see:* the "+" is live, unless no note could match the gathering and the lane at all. Pressing "+" on "Weeknight" makes the note in "To try", the page lands on it there, and a line says so: "New note in To try. Weeknight takes only notes tagged #tried." (A draft.) The hover says where the note will go before you press.
- *To build:* the most. The door's promise changes from "a note in this lane" to "a note, in this lane when it can be". The act that makes the note now refuses one that lands elsewhere, and would have to allow it. The status line gains a sentence, and the landing moves to another lane. It also changes the honest greys. In the sweep, 1,045 of your door's 5,240 doors would make their note in another lane, and 727 of those are lanes like "Postcards", which no note can reach.
- *Could surprise you:* you press a lane's "+" and the caret lands in another lane.

## 4. The promise: "a lane that holds a note can always take a new one"

That sentence is what the lanes' tests call "no false grey". What the app guarantees today is less.

**Guaranteed for every lane set:** a live "+" always makes a note that lands in its lane, because the act checks it with the store's own rule before it keeps the note. A grey never leaves a stray note behind, and the act's refusal says the hover's words.

**Not guaranteed:** that a lane holding a note has a live "+". The tests check it on the eleven lane sets they list, and their own description says it is "the soak's, not a law of every rule". The sweep shows it failing at the 703 doors above. It also fails outside this ticket, for a lane whose rule has a group inside a group. In "Essays", a lane "Quick reads" (any of: all of #short, #finished; #poem) greys "Its rule can't match a new note." while a note tagged #essay #poem sits in it.

*Checked:* `press "Quick reads" +: GREY — Its rule can't match a new note.` · `a note tagged #essay #poem files under "Quick reads"`

**What each option would make true:**
- **A** keeps the promise where it is today, and makes the grey point at the way in.
- **B**, built with every "not" turned inside out, makes it true wherever the note needs only tags the gathering or the lane asks for. That is 102 of the 108 measured. The tests could then check it on random lane sets full of "not".
- **B and C together** make it true for nearly every lane made of tags, the star and "not" (316 of 318). Groups inside groups stay outside unless the planner learns them.
- **D** makes a different promise: a lane's "+" always makes a note while any note can match the gathering and the lane, and lands it in that lane when one can be.

## 5. What a build touches

- **Every option:** the lane door's asks live in `Sources/VariorumCore/Queries/GatheringMintQueries.swift`, and the grey's words in `Sources/VariorumCore/Domain/GatheringMint.swift` (`Blocker.filesUnderLane`). The faces read them: the lane's "+" in `BookLanes.swift` and the gathering's door in `GatheringNoteDoor.swift`. The foot "+" and ⌥⌘N wear the lane's face, so they follow. The MCP door's planner shares the road but passes no lane today, and the phone has no lane "+".
- **A:** the words, and a small read that finds the tag to name; the wording sweeps.
- **B and C:** one more ask in the lane door, and a small step that turns an earlier lane's "not" inside out. Then a pin for each worked example (`MintInLaneTests`), and the sweep re-run as the proof that nothing else moved (`LaneMintSweepTests`). The soak's "no false grey" check is widened to lane sets heavy with "not" (`LanesSoakTests`). The planner's walk stays as it is. In the review of the lanes' first build it took one blocker and three majors, each from a small local change that moved a defect. So a build adds an ask where today's door greys and touches nothing upstream.
- **D:** the lane door, the act that makes the note (`newPostInGathering(inLane:)`), the hovers, a new line on the status seam, and where the page lands.
- **This wave changes what a rule's tags mean.** The tag fold (VX-1186) makes a merged tag's old id read as its survivor in every rule and lane. While it runs, it owns `Domain/RuleGrammar` and the queries that read a rule's or a lane's tags. The tag-delete build (VX-1323) removes the lanes and gatherings that can never match again once a tag is deleted, and leaves a longer rule that still works showing the deleted tag's name. Both change the rules this door reads. So a build waits until both have merged, then re-runs the sweep on the rules as they will be.

## 6. Recommendation, and three questions

**Recommendation (mine, not a ruling).**
- **For kind 2, option B:** the door adds the tag only where the gathering or the lane already asks for it, with every earlier "not" turned inside out. It is built as one more ask where today's door greys, after the tag fold and tag delete have merged.
- **For kind 1, option A:** the grey stays and says which tag gets a note past the earlier lane, so you can add it by hand if you mean to.

The tests would then hold this promise, on lane sets heavy with "not": "a lane that holds a note can take a new one, whenever that note needs only tags the gathering or the lane asks for".

This keeps the rule that the door adds only what a rule needs; first-lane-wins makes the doubled "not" a real need. It never puts a tag on a note that no rule asks for, and it changes nothing where the door works today. It is Low, as the ticket is.

**1. Should a lane's "+" add a tag the gathering or the lane already asks for, when that is the only way past an earlier lane?** In "Travel", "Trips to plan" sits below the catch-all "Everything else" (not #food), so every note in "Trips to plan" wears #food as well as #travel. Its "+" greys today, though #food is one of the gathering's own tags. Should it make the note tagged #travel #food, or stay greyed? The hover would show both tags before you press, and books that collect #food would hear it.

**2. When the only way past an earlier lane is a tag no rule asks for, what should the "+" do?** In "Recipes", "To try" (#quick, not #tried) comes before "Weeknight" (#quick), so only a note wearing #tried ever reaches "Weeknight". Its "+" greys today. Should it:
- (a) stay greyed and say "a note gets past it by also wearing #tried" (recommended),
- (b) make the note tagged #tried, or
- (c) make the note in "To try" and say where it went?

**3. Should "a lane that holds a note can always take a new one" be a promise for every lane set you can make?** Today the tests check it only on the lane sets they list. The other choice is a promise for lanes whose notes need only tags the gathering or the lane asks for, with every other grey saying why (recommended). If it should hold for every lane set the rule editor can make, kind 1 needs (b) or (c) in question 2. A lane with a group inside a group, such as "any of (all of #short, #finished), #poem", would also need the planner to learn groups.
