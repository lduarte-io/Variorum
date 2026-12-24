# The MCP invisibility residuals — the one-place ledger

**Her framing (2026-11-05, the VX-809 morning round):** *"invisible where it would be impossible to hide that **something** exists."* This file is the complete list of those impossibilities — kept in one place at her ask so marketing, the privacy policy and the public MCP page can be aligned against exactly what is promised. The law itself (R-825: every MCP answer is a pure function of the client's reachable state) and its pin (the two-store catalog, 209 arms) are MCPSpec's; this ledger enumerates the recorded exceptions and residuals, each with the exact words the wire speaks.

## What NEVER crosses, residuals included

A connected AI never receives — in any answer, refusal, listing, cursor or log — a hidden thing's **name, title, kind, count, content, tags, dates, or identity**. A private or ungranted thing answers byte-identically to a thing that does not exist (the fence's not-shared shape). The residuals below leak at most ONE bit each: *that something unreachable exists*, in corners where reality makes even that impossible to hide.

## The forced-bit refusal class (a refusal where a hidden-less store would succeed)

These acts cannot lie-and-succeed (ownership, capacity and seals are real), so the refusal itself is the bit.

1. **Capacity (QUESTIONS #218, kept at A-809-4 S-1).** Adding a note to a granted book that hidden (Private) members have filled refuses with her capacity words. The AI learns the book is full — never what fills it. *(On a granted book, unreadable members are by definition Private-marked ones, so this is the residual that brushes "hides its existence" most directly; her #218 word accepted it.)*
2. **Ownership (P-809-2).** `add_note_to_book` on a note an UNREADABLE book claims refuses: *"That note can't be added to this book — something beyond your reach holds it. The author can add it in Variorum."* The owned-vs-membered kind collapses; nothing else crosses. (A READABLE claimant gets her doors' full words instead — those describe reachable state and are not a residual.)
3. **The frozen holder (A-809-4 S-2).** `move_note_to_wing` on a note an UNREADABLE finished or sealed book holds refuses in the move's verb — never "finished" or "sealed" (those are the hidden book's facts).
4. **The book move's two arms (P-809-10 / A-809-15).** `move_book_to_wing` refused by an unreadable frozen stay-behind holder, or because the move would shed a member's privacy fence: *"That book can't be moved — something beyond your reach holds one of its notes. The author can move it in Variorum."*

## The standing residuals outside the refusal class

5. **The tag vocabulary (P-809-9, kept 2026-11-05).** A wing's tag paths are wing-level configuration: answers truthfully say a path was *adopted* even when its only wearer is hidden. One bit — "this word exists as a tag here" — never which note or how many. (The alternative, reporting "made" for an adopted tag, was rejected as a false word on the wire.)
6. **The book cursor (VX-859 — RETIRED 2026-11-06 with the VX-808 run).** The book-page cursor now resumes by the named note's id with the readable ordinal as its wire key; no position bytes cross. The ruled trade that remains is not a leak: a cursor whose note left the book or became unreadable starts the listing again, and a hidden member's id answers exactly as a missing one. The GATHERING cursor took the same rule at VX-891 (the VX-912 run) — the gathering form was an unrecorded instance of this class until then.
7. **A waiting row at a book's Arrivals (A-1169-9, PROVISIONAL P-1169-4).** `list_arrivals` lists the waiting notes the client can read, and that such a note waits at the book, instead of being in it, can depend on a book the client CAN'T read: one that owns the note, one the note stands in while the book it waits at owns its notes, or the one it lives with now after a mend. The same class as `add_note_to_book`'s hidden-cause refusal (2), met in a listing. The wire speaks no words for it: where the stored cause is a fact of another book and no book the client can read explains it, the row carries no `why`; a row a tag or a star rang says that act, and nothing of what kept the note out. **What a missing `why` can tell a client:** its bytes are those of a row from before causes were stamped, but every row the app has put there since carries a cause. So on a row that began waiting recently, a missing `why` can tell the client that another book, beyond its reach, is the reason; never which. It can't be certain, because the same gap is left by a cause this version of the app doesn't know, by a row an older copy of the app wrote, and by a reason that no longer holds (the other book has let the note go since). A note sent back to waiting also keeps its old place in the list while its `waiting_since` is the later moment, so a client can tell it was once in the book: a fact of a book and a note it can read. One bit — something keeps this note waiting — never which book, what holds it or how many. (`notes/plans/vx-1169-execution-plan.md`)

## The scope words (how partiality is said without counting)

Landed answers that list what an act touched carry fixed, always-present sentences — byte-identical whether hidden things exist or not: *"Books beyond your reach, if any, are not listed."* and *"Notes beyond your reach, if any, are not counted."* These are honesty-by-humility, not leaks: a constant sentence can't hint.

## A ready-to-paste public paragraph (hers to place — privacy policy / the public MCP page)

> Variorum hides what you haven't shared by making it not exist, as far as an AI can tell. It can't read an unshared note, search it, list it, or count it, and a private note looks exactly like a note that was never written. Hiding completely is impossible in only one kind of moment: when something hidden is in the way of what the AI asked to do. If it tries to add a note to a book that's already full of notes it can't see, the add can't quietly succeed — so Variorum says no, in as few words as possible: the book is full. Not what fills it, not how many, not what they're called. The AI learns that something is in the way, and nothing else.

*(Her final wording, picked 2026-11-05 on VX-879 — "i like A. do that." — now live on both site pages; it supersedes this file's earlier draft.)*

**Corrected 2026-11-05 (VX-879, the site review's catch — a note on this file's SUPERSEDED earlier draft, not on her final paragraph above):** the paragraph's example now names the OWNING book (a plain unshared holder never blocks a move — verified in `Operations+MCPWingMove.swift`), and the closing sentence says "answer" (residual 5 is a success, not a refusal).

**Her copy lines checked against this ledger (2026-11-05):** the letter's "AI access is impossible when not granted" STANDS (residuals are never access); the site's "Marking a note or book private hides its existence and overrides every grant" STANDS (the precise statement belongs here and on the policy page, not in the marketing line).
