# VX-24 — the Variorum file: design memo

**STATUS: PROVISIONAL (2026-12-24). Nothing here is frozen.** A format is frozen only after (1) her conversation is complete, (2) the reader's lead has tested real files written by the Mac, and (3) an independent reader outside this run has read this memo. Until then every name, field and extension below may change, and code built to it says so. An independent read came back on 2026-12-24 as a hold (the plan's §6i answers each finding); its re-read is not arranged, so nothing here is frozen and no finding is closed.

Rulings this memo builds: R-24-1, R-24-2, R-24-3 and the three settled sentences (the plan's §1 and §6). Where a decision below is the architect's and not hers it is marked **D-n**.

## 1. One family, two kinds (D-1)

A Variorum file is ONE JSON document. It comes in two kinds of one family: a common header, and a body of its own for each kind.

- **a working copy** — the whole note, for someone to open in their own library and go on working with (R-24-2);
- **a published file** — what a reader gets: the takes the author left ticked and her named readings, and nothing else (R-24-1).

The header is the `variorum` number and the `kind`. A working copy's body is the note: its blocks, each with its takes and its chosen and default take, and Lenses stored sparse (§4). A published file's body is what a reader gets: passages, readings stored fully resolved, and the reading the file opens on (§6). Neither body is the other with fields taken out, and a working copy relabelled `published` is refused. One JSON file, because the browser reader parses it natively, the whole file can be decoded and compared with the author's preview, it travels as one attachment, and it is not a folder (a folder handed to the import door reads as a book today).

The existing text format (`Domain/VariorumDocument`) is untouched: it stays the light, human-typed form, and every door that writes it stays byte for byte.

```json
{ "variorum": 1, "kind": "working" }
{ "variorum": 1, "kind": "published" }
```

A reader of either kind refuses a `variorum` number it does not know, in a plain sentence.

## 2. Identity (D-2)

A file never carries a library's ids. Every block, take, commit, comment, Lens and saved Version gets a FILE-LOCAL id, assigned at export in document order (in a working copy `b1`, `t1`, …; a published file's ids are counted over what is published, §6): the note's blocks, then the archived ones, then the ones left behind, then each Version's. Import mints fresh library ids for everything, so importing one file twice gives two independent notes, and nothing in a file can be matched back to the library it came from.

Identity inside a file is always the id, never the text and never the position: two blocks with identical prose stay two blocks.

The same note, in the same state, with the same choices, exports to the same bytes.

## 3. Text (D-3)

A take's text is the stored text, verbatim: the app's Markdown as it is saved, with newlines inside a block kept as content. A blank take is present with `"text": ""`. A take that is absent is absent. The two are different.

## 4. What a working copy holds (R-24-2)

**Always:**

| Level | Carried |
|---|---|
| note | title (absent when she never named it), tags by path, entry date, profile, the per-note segmentation override, the word target, whether it is sealed |
| block (in order) | name, callout frame (kind, colour token, emoji), block tags by path |
| take (in fan order) | text, label, lock, its parent take when that take is in the file |
| block's choice | the chosen take and the block's default take, each named separately |
| Lens (in order) | name, and its picks exactly as stored: sparse, only where the Lens differs |
| reference | a link (name, address, place in the list), where the address is one the reference panel can load; a file on her Mac is left behind |

**With the "comments" tick (on to start):** each block's live comments (text, when written, when edited) and the note's floating notes. A deleted comment never travels. Which AI client wrote a comment does not travel: that fact is local to one Mac today.

**With the "history" tick (on to start):**

| What | Carried | Where |
|---|---|---|
| a take's commits | text, kind, name, when made | on the take |
| archived takes | as any take, marked archived | in their places in the fan |
| archived blocks | everything a block of the note carries, the date it was set aside, and where it stood | `archivedBlocks` |
| the blocks a merge or a divide left behind | the same: the block, the date it left the note, where it stood | `leftBehindBlocks` |
| lineage links | which block came from which, by what act, and when; only between two blocks that are both in the file | `lineage` |
| saved Versions | the date it was saved, title, profile, segmentation override, floating notes, and its blocks, whole | `versions` |

- `blocks` is only what the note reads. A block that is out of the note is never in that list, so nothing that walks the note can take it for part of it.
- "Where it stood" is a count: how many of the note's blocks came before it. An archived block that had no place of its own (it was set aside after it had already left the note) takes the note's end, which is where Put back lands it.
- `lineage` is one list for the whole file. A link is `derived` (this block was made from that one) or `version` (the same passage in the note and in a Version, or in two Versions). A Version must be tied to a block of the note by a `version` link: that link is what makes it a Version of this note.
- A Version is sealed by nature, wears no tags and has no day, so the file says none of those.
- The blocks left behind are the ones the note's own tray keeps. Where a joined block was given to another note, what it was joined from stays with the first note, and its link does not travel.
- History is earlier wording: a commit can hold a sentence deleted since, and a saved Version a whole paragraph. The export sheet says so beside the tick.

```json
"archivedBlocks": [ { "id": "b4", "left": "2026-12-05T08:00:00.000Z", "place": 1, "chosen": "t7", "default": "t7",
                      "takes": [ { "id": "t7", "text": "A cold bench." } ] } ],
"lineage":  [ { "block": "b2", "from": "b5", "kind": "derived", "act": "merge", "made": "2026-12-05T09:00:00.000Z" },
              { "block": "b6", "from": "b1", "kind": "version", "act": "manual", "made": "2026-12-05T10:00:00.000Z" } ],
"versions": [ { "id": "v1", "saved": "2026-12-05T10:00:00.000Z", "title": "Platform", "blocks": [ … ] } ],
"references": [ { "name": "The line", "address": "https://example.com/line" } ]
```

**Never:** anything deleted, nor what is leaving with it (a merged block's originals leave with the merged block, on the tray's own clock: **PROVISIONAL (P-24-B1b-1)**, the alternative is to carry them until that clock runs out); links to other notes; the book and wing it sits in; whether the note is archived (it lands in view); stars; AI sharing and Private marks; sync state; which Mac it came from.

**When a tick is off,** the things it covers are simply absent. A Lens pick that names an absent archived take, or a block that is out of the note, is dropped, which reads the same: neither shows anything while it is archived.

## 5. Importing a working copy (D-4)

One operation, one transaction, one structural-undo entry, in the shape `importDocument` already has: the inverse does what deleting the note by hand does — the note and its Versions go to the Trash on one stamp — and the redo revives those rows. The blocks that had already left the note stay live behind it, as they do behind any deleted note, and are its tray again when it comes back.

- The note lands bookless, in the standing wing, like any imported file.
- Tags adopt or mint by path through the one application road, so a living book that hears a tag picks the note up exactly as it would from a file import today.
- Order is kept everywhere: blocks, takes within a block, Lenses, comments, commits, links to the web, Versions.
- Dates that ARE the content are kept: a commit's, a comment's, a Lens's, a lineage link's (the "this commit is from before the split" warning compares the two), the day a block left the note, a saved Version's. The note's own creation stamp is the import's, never forged; an undated, untitled note takes its source's creation day as its date, by the rule the duplicate doors already use (`Domain/DuplicateDay`).
- An archived block lands archived, listed in the note's tray, and Put back returns it to where it stood. A block a merge or a divide left behind lands behind the note, reached from what was made of it and from the tray. A Lens's pick on either waits with it.
- A saved Version lands as a saved Version of the imported note: listed under Note ▸ Versions with the date it was saved, out of the Library and Archived, sealed, with Restore and Promote working on it as on any other. Its record is made on the day it was saved, not the day of the import: that is how a library tells a Version from a note that was set aside.
- A Version hangs on a block of its note. Where that block has been deleted the file hangs the Version on the note's first block instead; where the note has no block left at all, the file gives it one empty block. **PROVISIONAL (P-24-B1b-2):** the alternative is to leave such a Version out.
- A sealed note arrives sealed; a locked take arrives locked. **PROVISIONAL (P-24-1):** the alternative is to land everything open. Words that land sealed or locked with no commit of their own get one quiet savepoint, as any seal or lock gives them.
- A journal entry's working copy lands with its journal profile and its day, as a duplicate does. **PROVISIONAL (P-24-3):** the alternative is to land it as an ordinary note that keeps its date.
- The file is checked whole before anything is written: a block with no live take, an id named twice, a pick, a choice or a link that names nothing in the file, the same link twice, a Version tied to no block of the note, a place outside the note, an address nothing can load, an unknown `variorum` number or kind. A refusal names what it found. Nothing is ever half-imported.
- The source note and the text export are never touched: export writes no row.

## 6. What a published file holds (R-24-1)

```json
{
  "variorum": 1, "kind": "published",
  "title": "Platform",
  "opening": "r1",
  "passages": [
    { "id": "p1", "takes": [ { "id": "p1a", "text": "A moth rests on the timetable." } ] },
    { "id": "p2", "callout": { "kind": "callout", "color": "blue", "emoji": "💡" },
                  "takes": [ { "id": "p2a", "text": "The porter has gone home.\n\nOne blue lamp remains." } ] },
    { "id": "p3", "takes": [ { "id": "p3a", "text": "Your train is early." },
                             { "id": "p3b", "text": "I am late." } ] }
  ],
  "readings": [
    { "id": "r1", "name": "Original", "picks": { "p3": "p3a" } },
    { "id": "r2", "name": "Night",    "picks": { "p3": "p3b" } }
  ]
}
```

- **Passages** are the note's blocks in order. Each holds the takes left ticked, in fan order, and the block's callout frame where it has one. A passage with one take needs no pick, and the Mac writes none; `picks` itself is always there, empty where there is nothing to pick. A block whose every live take is blank is no passage.
- **Readings** are the named ways through: the note as it reads when published, if she leaves it ticked, under a name the author gives it ("Original" until she does: **PROVISIONAL**, hers in the third round), and each ticked Lens. **Every reading is stored fully resolved (D-5):** it names its take for every passage that has more than one. Nothing in a published file falls back to anything, so no later change to the source can move a published reading, and the file never has to carry a take only so that a fallback can resolve.
- **`opening`** is the reading a reader starts on, one of the ticked ones.
- **`title`** is absent when the note was never named.
- A take that no reading picks is still in `takes`, and a reader can choose it. A reader builds its choices from `takes`, never from `readings` alone.
- A reader's own mix is a set of picks that matches no named reading. It lives in the reader, never in the file.
- **Ids** are counted over what is published (`p1`, its takes `p1a`, `p1b`; `r1`), so nothing in the numbering says that something was left out, and none is a library's or a working copy's. The same note with the same choices gives the same bytes. Nothing reads a pattern in an id: another writer's may be spelled any way.

**The defaults in the publish sheet (R-24-1):** every live take with words is ticked; every Lens is ticked; the note's own reading is ticked and opens. A blank take starts unticked. An archived take is not offered.

**Where a choice leaves a gap,** the file is still whole and the sheet is told, before anything is saved, by one notice for each:

| The gap | What is published | The notice names |
|---|---|---|
| the note's own take on a passage is not ticked | the passage's first ticked take in fan order stands in | each reading that follows the note there, the take it reads in the note, the take it reads when published |
| a Lens picks a take that is not ticked, or is archived | that Lens reads the passage's first ticked take | the same |
| a reading then reads exactly as another ticked one | both, each under its own name | the two readings |
| every live take of a block is blank | no passage for it, whatever is ticked there | the block |

**Choices that are refused,** each by name: a passage the note shows whose every take is archived (**PROVISIONAL (P-24-F-1)**: the alternative is to publish without it, with a notice); a block with words and no take ticked (**PROVISIONAL (P-24-2)**: the alternative is to let a whole passage be left out); no reading ticked; an opening that is not ticked; the note's own reading ticked with a blank name; a note with no words at all; a tick on something the note does not offer (an archived take, or an id from another read of the note).

**Never in a published file** (a list of the note's metadata and of what hangs on it, not a filter on what she typed): an unticked take; an archived or deleted take; comments; commits; lineage; saved Versions; tags; the note's list of references (its links to the web); locks; the book, the wing or any other note; stars and marks; any library id; any of the note's dates; block names, in this run. **What she typed in a ticked take travels whole:** a date written in the prose goes out with it, and so does the address behind a link's words, which a reader's page can make a link. The publish sheet says so. Whether take labels, an author line and a date are shown to readers is hers to say (the conversation's third round); until then none is written.

**The preview is the file.** The sheet builds the bytes first, then shows them in the same reader a visitor gets. The list of what is in the file and what is left out is made from the correspondence the ticks gave, which block and which take of the note each published one is, and held against those same bytes, decoded; no take is looked for by its words, and the file still holds none of the note's ids. It names each callout frame that goes out, its kind, its colour's name and its emoji, as the file holds them. What is left out is counted over the blocks the note reads; what an earlier block or a saved Version holds is counted as that block or that Version.

**The check** refuses a file whole, naming what it found: an id named twice; a passage with no take; a pick of a passage or a take that is not there, or of another passage's take; a reading with no pick for a passage that has several takes; an opening that names no reading; no reading at all; a reading whose name is blank; a known field that is missing or of the wrong type; a field that only a working copy has, at the top level, on a passage, a take or a reading; an unknown `variorum` number or kind. The lines, and the list of a working copy's fields, are agreed with the browser reader's lead (`agreed-with-the-reader.md` §2 and §3): the Mac and the reader refuse the same files. Seven shared rules for files written oddly by something other than Variorum are agreed beside them (§8 there: one key twice, one passage picked twice, blank names, UTF-8 only, half a character, U+0000, the number's spelling); the Mac's side of them is the plan's §6k.

**Imported into Variorum (R-24-6),** a published file becomes an ordinary note through the working copy's import and its one undo: its passages as blocks, its takes as takes, the opening reading as what the note reads (each block's chosen take and its default), every other reading as a Lens that picks only where it differs from the opening one, the title as the title. The opening reading's name has no place in a note and is not kept. A Lens's date is the import's, since the file has none. One thing in a file is changed on the way in: a reading's name becomes a Lens's name with the spaces and line breaks around it trimmed, as the app keeps every Lens name. **Published again from that note,** the piece gives the same reading texts where three things hold: the note has not been edited since; every take that was published blank is ticked again (a blank take starts unticked); and the opening reading is given its name again (it comes back as "Original"). A piece whose only take is empty, or that has no passage, imports as a note with no words, which cannot be published; and a block whose every take is blank is no passage the second time. That is a fresh publication: the saved file's own bytes never change.

## 7. What waits

| Waits on | What |
|---|---|
| her second round | whether the reader's address carries a mix; whether Publish also writes a web page with the reader built in; whether a published file imports into Variorum and whether the reader refuses a working copy |
| her third round | what a reader sees about the piece (the name of the note's own reading, an author line, a date, take labels, block names); whether an untick is remembered; what the two files and their doors are called, and their extensions |
| the reader's lead | whether unknown fields are refused or ignored; the Markdown the reader draws (the app's own subset is `Domain/MarkdownRendering.swift`); how a link names a mix |
| an independent read | this memo, before anything is frozen |

## 8. The shared examples (provisional)

Four files, written by hand first and replaced by the Mac's own exports as soon as they exist. The text is the example poem.

| # | The author did | Readings expected | Must be absent from the bytes |
|---|---|---|---|
| 1 | unticked the second opening, the blank take and the set-aside line | Default: A, middle, C (opens) · Night: A, middle, D | the second opening, the set-aside line, the comment, the earlier wording, the other note's name |
| 2 | published both openings and both endings; the note's own reading named Morning; Night picks opening B and ending D | Morning: A, middle, C (opens) · Night: B, middle, D · a reader reaches A+D and B+C and returns to each named reading | the set-aside line, the comment, the earlier wording, the other note's name |
| 3 | as 2, plus a third ending that no reading picks | as 2, and the third ending can be chosen with either opening | as 2 |
| 4 | a piece with the same sentence in two separate passages, each with a second take | changing one passage changes only that passage | — |
