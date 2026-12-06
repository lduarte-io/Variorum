# VX-1202 — drafts for her: VX-1253 and VX-1254

**Nothing in this file has landed.** These are drafts for her yes, her edits or her own words. The facts behind every line, with file, symbol and the tests that pin each string, are in `notes/plans/vx-1202/drafts-facts.md`. Her rulings: R-1236-3 (VX-1254) and R-1236-4 (VX-1253), in `notes/plans/vx-1236-course-findings-intake.md`.

---

## VX-1254 — what an AI can work out about a book with a note limit

**What is true today.** An AI client can read a book's note limit (`max_notes`, in `list_books`) and can count the notes in that book it is allowed to read. When it tries to add a note and the book is full, it is told "This book is at its note limit." The limit counts every note in the book, including the ones the AI cannot see. So from a full book the AI can work out how many notes it cannot see: at least the limit minus the notes it can read. It never learns which notes those are, what they are called or what they say. She accepted this as built (QUESTIONS #218).

**What the residuals note says today, and the draft for each place.** The file is `notes/mcp-invisibility-residuals.md`. Four places say or imply an AI can never learn a count.

1. **The first sentence of "What NEVER crosses".**
   - Today: "A connected AI never receives — in any answer, refusal, listing, cursor or log — a hidden thing's **name, title, kind, count, content, tags, dates, or identity**."
   - Draft: "A connected AI never receives — in any answer, refusal, listing, cursor or log — a hidden thing's **name, title, kind, content, tags, dates, or identity**. It is never given a count of hidden things either; the one place it can work a count out for itself is a book with a note limit (residual 1)."

2. **The same section's last sentence.**
   - Today: "The residuals below leak at most ONE bit each: *that something unreachable exists*, in corners where reality makes even that impossible to hide."
   - Draft: "Each residual below leaks only *that something unreachable exists*, in corners where reality makes even that impossible to hide. Residual 1 is the exception: it also lets an AI work out how many."

3. **Residual 1 (capacity).**
   - Today: "Adding a note to a granted book that hidden (Private) members have filled refuses with her capacity words. The AI learns the book is full — never what fills it."
   - Draft: "Adding a note to a granted book that hidden (Private) members have filled refuses with her capacity words. The AI learns the book is full. Because it can also read the book's note limit and count the notes it is allowed to read, it can work out how many notes in the book it cannot see: at least the limit minus the ones it can read. It never learns which notes they are, what they are called or what they say."
   - The sentence in brackets after it ("On a granted book, unreadable members are by definition Private-marked ones …") stays as it is.

4. **The ready-to-paste public paragraph** (her final wording of 2026-11-05; the same paragraph is on the site, where it changes later under VX-1201).
   - Today: "Variorum hides what you haven't shared by making it not exist, as far as an AI can tell. It can't read an unshared note, search it, list it, or count it, and a private note looks exactly like a note that was never written. Hiding completely is impossible in only one kind of moment: when something hidden is in the way of what the AI asked to do. If it tries to add a note to a book that's already full of notes it can't see, the add can't quietly succeed — so Variorum says no, in as few words as possible: the book is full. Not what fills it, not how many, not what they're called. The AI learns that something is in the way, and nothing else."
   - Draft: "Variorum hides what you haven't shared by making it not exist, as far as an AI can tell. It can't read an unshared note, search it or list it, and a private note looks exactly like a note that was never written. Hiding completely is impossible in only one kind of moment: when something hidden is in the way of what the AI asked to do. If it tries to add a note to a book that's already full of notes it can't see, the add can't quietly succeed — so Variorum says no, in as few words as possible: the book is full. If the book has a note limit, the AI can then work out how many notes it can't see. It never learns which notes they are, what they're called or what they say."

**Left as it is in every draft:** residual 5's "never which note or how many" (it is about a tag, and stays true), and the fixed answer sentence "Notes beyond your reach, if any, are not counted." (the answer itself gives no count, which stays true).

**Where each piece goes once she has chosen the words.** Places 1 to 4 land in the residuals note, in this pass. The public paragraph's site copy, and the site guide's "count it" and "Not what fills it, not how many", are written onto VX-1201 with whatever she approves here, so the site's page is edited once.

---

## VX-1253 — quiet commits are tidied after 90 days; an AI edit's commits are quiet commits

Her words (R-1236-4): "I don't know if adding a line in the AI door's instructions is the right place for the communication but I feel like on some level the issue should just be that people understand that automatic commits are kept for 90 days by default. and then this can just make it clear it's a quiet commit".

Two separate things follow. Part A names the AI edit's commits as quiet commits where they are described. Part B is her open question: where people learn the 90-day rule.

### The rule itself, exactly as the code runs it (one thing for her to see first)

A take's ten newest quiet commits are always kept, however old they are. Each of its other quiet commits is removed once it is older than 90 days. A commit made with ⌘S is never removed. "Keep every one, forever" in Settings turns the tidying off.

Two sentences in the repo say it slightly differently. Settings' help says "once a take's quiet commits are older than 90 days, only the newest 10 are kept", and OverallModel's I5, as she worded it and as this pass landed it, says "once a take's quiet commits are older than 90 days, only its newest ten are kept". Both can be read as "after 90 days exactly ten remain". A take can hold more than ten: the ten newest, plus any others still younger than 90 days. Nothing was changed for this. If she wants the two sentences to match the code exactly, a wording that does: "A take's ten newest quiet commits are always kept; its older ones are removed once they are 90 days old."

### Part A — naming an AI edit's commits as quiet commits

The before and after commits around an AI's `edit_take` and `restore_commit`, the commit before `move_span_to_take`, and the commit before `lock_take` are all quiet commits. `save_commit` makes a ⌘S-kind commit, which is never tidied, so its words ("A commit is kept for good") are true and need no change.

Drafts, each a small change to one sentence. All four are tool descriptions an AI client reads (`MCPToolCatalog.swift`).

1. **`edit_take`.**
   - Today: "… so the author can always compare and come back; these commits stay even if the edit is undone."
   - Draft: "… so the author can always compare and come back; both are quiet commits, and undoing the edit does not remove them."
   - Pinned whole by `MCPEditServerTests.editTakesBeforeCommitIsDedupedAndTheDescriptionSaysSo`; the test's expected sentence changes with it.
2. **`restore_commit`.**
   - Today: "… so the author can always compare and come back; these commits stay even if the restore is undone."
   - Draft: "… so the author can always compare and come back; both are quiet commits, and undoing the restore does not remove them."
3. **`move_span_to_take`.**
   - Today: "… so the author can always come back; that commit stays even if the move is undone."
   - Draft: "… so the author can always come back; it is a quiet commit, and undoing the move does not remove it."
4. **`lock_take`.**
   - Today: "If the take holds words not yet in a commit, Variorum commits them first, as the author's own lock does; that commit stays even if the lock is undone."
   - Draft: "If the take holds words not yet in a commit, Variorum makes a quiet commit of them first, as the author's own lock does; undoing the lock does not remove it."

**The door's instructions** (`MCPSession.instructions`) end "Every change you make is one undo for the author, named after you; commits stay." That is true of undo, which is what the sentence is about. The string is 3,098 characters against a limit of 3,100. The draft is to leave it as it is, which follows her doubt about the instructions being the place. If she wants it to say more, the limit has to move first.

**The field guide's sentence** ("Both commits stay even if you undo the edit.", the MCP chapter, lesson "how much, where, how long") would become "Both are quiet commits, and undoing the edit does not remove them." A guide change means re-seeding her real library's guide, so this sentence is written onto VX-1284 (the chapter on undoing), where the guide is re-seeded once. It is not part of this pass.

### Part B — where the 90-day rule could be taught (her choice; none is assumed)

Today exactly one place says it: Settings ▸ Writing ▸ Commits ("Old quiet commits: Tidy them after 90 days (recommended)" and its help line). These are the other places where a person or an AI meets commits. Each could carry the rule; any number of them, or none.

| # | Place | What it says today | A draft sentence it could gain | What it costs |
|---|---|---|---|---|
| 1 | The field guide, chapter "takes", lesson "keeping takes safe": the paragraph that explains quiet commits | Explains what a quiet commit is and names Settings ▸ Writing's "how often" switch. Says nothing of tidying | "Quiet commits don't pile up forever: a take keeps its ten newest, and older ones are removed once they are 90 days old. The ones you made with ⌘S are never removed. Settings ▸ Writing can turn this off." | A guide change, so it rides VX-1284 and the one re-seed. No test pins this paragraph today |
| 2 | Block History, the hover on the "N quiet commits" line (Mac) | "Commits Variorum made for you — one per changed take each time you left this note, plus the idle backstop. Settings ▸ Writing sets how often. ⌘S commits are never folded in here." | Add: "A take keeps its ten newest; older ones are removed once they are 90 days old." | One app string; two tests read this help and stay true; lands in the second PR. The phone shows the line but no hover |
| 3 | The ⌘/ helper's dictionary | Has an entry for "commit" (the ⌘S kind). No entry for "quiet commit" | A new entry, "quiet commit": "A commit Variorum makes for you: when you leave a note you changed, after about two hours on an open one, and right before anything could put your words out of reach. A take keeps its ten newest; older ones are removed once they are 90 days old." | One new helper row; lands in the second PR |
| 4 | The AI's tool descriptions (the four in Part A) | After Part A they would say "quiet commit" and nothing about 90 days | Add to `edit_take` only: "Quiet commits are tidied after 90 days by default." | Tells the AI, not the person. She doubted the door's instructions as the place; this is the description, not the instructions, but it is the same audience |
| 5 | The site's MCP guide and help pages | Nothing about tidying | A sentence written onto VX-1201 | Outside this pass; the site's page is edited once, later |
| 6 | The phone | The history sheet shows "N quiet commits" with no explanation, and the phone has no setting for tidying | A line in the pocket guide, or a note under the history sheet's line | Mobile's own work (a VM ticket), not this pass |

**The session's suggestion, labelled as the session's:** places 1 and 2. Place 1 is where the guide already teaches quiet commits, and place 2 is where a person is looking at them when the question comes up. Place 4 only if she wants the AI told.

### What lands from VX-1253, and when

Nothing until she approves words. Then: Part A's four descriptions and any of places 2 to 4 land in the second PR with the tests that pin them; place 1 and the guide's Part A sentence go onto VX-1284; place 5 onto VX-1201; place 6 becomes a VM ticket.
