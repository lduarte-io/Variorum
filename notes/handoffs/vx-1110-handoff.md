# VX-1110 handoff — the Mac's near-constant "Syncing", and the 1.6 release

> **UPDATE, later the same morning (2026-11-29): 1.6 (build 14054) IS PUBLISHED.** You read the
> whole notes in chat and said: "ok looks great, go ahead and publish 1.6. i'm ready for it to
> be out." The appcast was made and verified, the DMG went up first and was verified
> byte-identical, the site was deployed, and the live appcast was verified. Items 1 and 2 of the
> checklist below are done. **What is left of the release:** this Mac's install, at your word —
> through Sparkle from the running 1.5 (Check for Updates), or placed by a session behind a
> safety copy. Items 3 to 6 stand as written.
>
> **UPDATE 2, the same morning: everything on this checklist is answered.** You installed 1.6 on
> the Pro and the Air: "it seems like sync is a lot faster now - looks like it's working
> appropriately." The five provisional calls: "all of the items are approved." VX-1115: "i'm not
> really that concerned about what's leaving my library on the 6th but I will handle that this
> week in its own proper design sitting / approach." The run's tickets are seated in umbrellas
> (VX-1129 sync residuals, VX-1130 what a purge takes, VX-984 test hygiene & flakes); VX-1128
> turned out to duplicate VX-978 and is closed. What is still open is the phone's own check at
> its next install (VM-182, VM-183, VM-262) and your design sitting for VX-1130.

*Written 2026-11-29, overnight, for your morning. The record is
`notes/plans/fixes/vx-1110-mac-always-syncing.md` (FOR A LATER READER at its top). PR #40.*

## Your checklist

1. **Read the 1.6 release notes below and say yes or change them.** The build that is waiting
   has these notes inside it (What's New and the Sparkle alert both read the file), so a changed
   line means one more build before publishing. Your word last night: "I want the 1.6 release
   notes to be made and everything about the release ready to be launched through sparkle & a
   handoff ready for what's in the release notes & to run the release itself."
2. **Say "publish 1.6"** and the release session runs the three steps under "Running the
   release" (the appcast, the site, then this Mac's install at your separate word). 1.6 (build
   14054) is built, notarized and waiting; nothing is public.
3. **VX-1115 needs a decision from you before 2026-12-06.** While building this fix an
   implementer found that today's purge (in the released app, not new) can remove a kept
   original — a merge's source, or the block "Divide choosing takes…" preserved — while one of
   its descendants is still live, and that it cuts the lineage between a live block and its
   originals. Your library holds 30 deleted blocks in that shape. Nothing has been purged since
   2026-10-07 because the purge horizon is frozen; it moves by itself on 2026-12-06 (6 of the 30
   become purgeable), 12-07 (about 12) and 12-21/22 (all 30). Two things are yours: whether the
   rule gets its design sitting and its run before the 6th, and, if it cannot land by then,
   whether the horizon is held a little longer by a small act on the server at your word. After
   1.6 a frozen horizon costs nothing you can see.
4. **The five abandoned device rows stay where they are** (your ruling: removed only at your
   word, after the fix). I put that behind VX-1115: removing them would release the whole
   backlog through today's purge rule at once.
5. **Five provisional calls to accept or change: QUESTIONS #287** (when the cleanup runs; 16
   families a pass; other devices dropping purges one family at a time; a key change mid-round;
   a click into the app with no window open).
6. **After 1.6 is on your Mac:** the sidebar should settle on "Synced" within a few seconds of a
   click into the app. Any session can confirm it from the server's own stamps (your pushes
   should land seconds apart, not 45). The phone gets the same engine at its next install;
   VM-182, VM-183 and VM-262 close on the phone's own numbers then.

## The 1.6 release notes (the file as it stands on main after this merge)

Two lines are this run's: the first two under Fixed, and "slow syncing" in the summary line. The
rest is as VX-1036, VX-1082 and VX-1101 left it; of VX-1101's four lines you said: "I think your
four lines in the 1.6 notes are fine for now - I'll review the full 1.6 note with the other
session."

> # Variorum 1.6
>
> Tags inside a book, a List view for books, new notes that land ready to type, chapters in search, and fixes for slow syncing, word deletion, deleting notes and opening a library.
>
> ## Fixed
>
> - Sync had a bug where the sidebar said "Syncing…" most of the time. After every sync, a cleanup pass re-checked every note and block deleted more than 30 days ago, which could take most of a minute. Fixed: a sync with nothing to send takes a few seconds, and the cleanup runs afterwards on its own without showing as syncing.
> - Clicking into Variorum with two windows open started two syncs. Fixed: one click starts one.
> - A new note made inside a book could land at the bottom of a long book, out of sight and not ready to type. Fixed: it now appears on the page with the cursor in it, from every door — after the note you're on, or in a chapter when you use that chapter's own "+ new note".
> - Option-Delete had a bug where, on an empty list item, an empty line or a line of only punctuation, it deleted a word from the line above. Fixed: Option-Delete and Option-Forward-Delete never take a word from another line.
> - Search had a bug where a chapter found by its name showed up only as its book, and a book's own search said nothing matched. Fixed: the chapter gets its own row, and one click opens the book at that chapter.
> - Opening a library could wait a long time when a backup folder lived in iCloud. Fixed: the open reads that folder in the background, and the restore list now says which place each copy comes from.
> - Switching a book to its outline could show a note's title over a blank card for a moment. Fixed.
> - The × on a tag pill sat lower than its text. Fixed: it's centred.
> - In the Terminal voice the book navigator's view tabs were a point wider than its narrowest width, and a book's search field could spill over the sidebar in a narrow column. Fixed.
> - The Trash flashed "The Trash is empty." when you changed its filter or order. Fixed.
> - A notice could cover the encryption card on the Bookcase, and a long message on the bottom bar could run into "⌘J today · ⌘N new note". Fixed.
> - A dash beside a tag was quoted in the search band. Fixed: the band shows just the tag.
> - The shared mark on a note didn't say on hover which other books the note lives in. Fixed: it has its own symbol, says so on hover, and one click lists the other books.
> - In a note's list of books, an archived gathering didn't say it was archived, and a gathering offered Diverge. Fixed.
> - The daily Journal's own menu didn't show "Use as Daily Journal" as ticked. Fixed.
> - In a book's Index, the row of views sat lower under the book's name than in the other views. Fixed: it stays at one height.
>
> ## New
>
> - A book has a new List view: the Library's own rows — titles, days, tags and edited stamps — in the book's order under its chapters. Click a row to read the note in a panel beside the list, as in the Library.
> - A book's List shows which notes are shared with AI and which are Private, with the same marks the Library uses.
> - Tags show inside a book. A per-book switch shows them on the outline's cards and the List's rows: hidden or all tags. Where a gathering's or a book's rule collects by tags, the switch also offers non-rule tags, which leaves those tags off.
> - Add a tag right on a card: a small + beside a note's tags opens a field that suggests your most-used tags first. ⌘⇧I now works in books too, opening that field on the note you're on.
> - Deleting a single note no longer asks first. A notice says it went to the Trash, with Undo, which brings it back with its saved versions. Deleting several notes at once still asks.
> - Picking an order on a gathering, or on a book that isn't hand-ordered, now saves it as the book's order. On a hand-ordered book a pick is a way of looking, with "Save as this book's order" and "Back to manual order" shown while it's on.
> - A long note title in a book rests cut with an ellipsis and scrolls like a radio ticker under the pointer, one title at a time.
> - Note titles can be shown while reading: a quiet line above each note in Read's scroll, remembered per book.
> - Quick notes can be tagged as you write them: a tag button sits beside the title suggestion on the new-note box and on the menu-bar quick note.

## Running the release

**Where it stands (2026-11-29, 05:08): 1.6 (build 14054) is BUILT, notarized and waiting. Nothing
is published and nothing is installed.** `/Applications` still holds the published 1.5 (13416).

What ran overnight, on main at the merge commit `91812f834`:

- **Step 0, the first-run gate: PASSED.** The headless drill ran green inside the merge gate. The
  scripted first-run walk passed both arms on the production test road with the Standard test
  account: turning sync on in a fresh library reached "Synced" about four seconds after the
  confirm, and a second fresh library joined the account in about six. A first try stopped in
  its join arm on the walk's own "someone is at the machine" guard (a keypress on the Pro at
  about 04:49), so it was run once more; the test account is back at rest and the dev store was
  restored byte for byte. The log: `notes/plans/vx-1110/step0-walk.md`.
- **`Tools/Release/release.sh --version 1.6 --stop-before-appcast`: done in eight minutes, exit
  0.** The app and the DMG are both notarized by Apple (0 issues each) and stapled; the app
  inside the final DMG passed all 58 checks. `Variorum-1.6.dmg` · 34,547,308 bytes · sha256
  `b384b1e3ef1908a90bf66beb64b9b18cfa2ec4a15a4d6dcf51b67f811daa9e72`.
- The DMG sits at
  `~/dev/variorum/App/Variorum/DerivedData/release/release-1.6-20261129T120005Z.noindex/Variorum-1.6.dmg`
  (**that folder must not be swept before publishing: it is the only copy**); the records and
  dSYMs are filed at `~/Library/Developer/Variorum/Releases/1.6/`.

**What is left, each at your word, in this order** (the release session runs them; you are at
the Mac for the first, because it reads your Keychain):

1. **The appcast** (signs the update for Sparkle and copies the DMG into the feed folder):

   ```
   cd ~/dev/variorum
   Tools/Release/make-appcast.sh --release \
     --dmg App/Variorum/DerivedData/release/release-1.6-20261129T120005Z.noindex/Variorum-1.6.dmg \
     --version 1.6 --build 14054 \
     --notes App/Variorum/Variorum/Features/WhatsNew/ReleaseNotes-1.6.md
   ```

2. **The site, DMG first** (`~/dev/stargazing.tech/stargazing-tech`, its runbook
   `notes/variorum-releases.md`; pull that repo first):
   - upload the feed's DMG:
     `npx wrangler r2 object put variorum-downloads/variorum/Variorum-1.6.dmg --remote --file ~/Library/Developer/Variorum/Releases/feed/Variorum-1.6.dmg --content-type application/x-apple-diskimage --cache-control "public, max-age=31536000, immutable"`
   - `Tools/Release/verify-published.sh dmg ~/Library/Developer/Variorum/Releases/feed/Variorum-1.6.dmg`
     must print `VERDICT: PASS` before anything else moves;
   - only then copy the feed's `appcast.xml` to the site's `public/variorum/`, set
     `src/data/variorum.json` to 1.6 and its DMG address, `npm run build && npm run deploy`;
   - `Tools/Release/verify-published.sh appcast ~/Library/Developer/Variorum/Releases/feed/appcast.xml`
     must print `VERDICT: PASS`; then commit and push the site repo.
   From that moment 1.6 is offered to every 1.5 through Sparkle.
3. **This Mac's install**, at your separate word: Variorum quit, a safety copy of the store into
   `Backups/safety-copies/` first, then the published DMG's app into `/Applications`, its
   signature verified. The Air takes 1.6 through Sparkle.

**If you change a line of the notes:** the notes are inside the built app (What's New) as well
as in the appcast, so a changed line means building again. `release.sh` refuses to build a
version whose records folder already exists, so the unpublished
`~/Library/Developer/Variorum/Releases/1.6` folder is set aside first, at your word, and the
build takes about ten minutes with you awake or asleep. If the line you want changed is one
only the update alert needs, say so and we can talk about whether the app's own What's New may
keep the built text; my advice is to keep the two the same.

**Not in the notes, by your word** ("yeah 1.6 can be released"): the tags switch can still show
one displaced frame in one case (VX-1126).

## What was wrong, in four sentences

After every sync, while the sidebar still said "Syncing", a cleanup pass looked again at every
note, book and block deleted more than 30 days ago that it was not yet allowed to remove, and
each look read two whole tables. It was not allowed to remove any of them because five device
identities abandoned in October still counted as devices that might come back, so nothing
deleted since 2026-10-07 had been cleared and the pile grew every day. A round took 41–55
seconds on your Mac, and every click into the app started one. The phone runs the same engine:
you were right that it was every app.

## What changed

- The cleanup skips what it cannot remove yet, and its two whole-table reads use indexes that
  already existed.
- A release of the backlog is taken 16 families at a time; other devices drop what was removed
  one family at a time.
- The cleanup no longer runs after every sync or counts as "Syncing". It runs after the first
  sync once the library opens, then about hourly, and after a Delete forever.
- A sync with nothing to exchange makes four calls to the server, where it made thirteen.
- One click into the app starts one sync, with any number of windows.

No schema change and no server change. Measured on a store shaped like your library: the cleanup
with nothing to remove went from about 14 seconds to about 0.13 (in memory); a full release of
1,400 families is 88 short passes, the longest about three and a half seconds on the encrypted
store.

## The gate

Core package: 4,286 tests in 593 suites, green. The whole Mac target: 6,699 in 1,172, 0 failed
after one existing test that read the old hook's file was pointed at the new one (the run's only
edit to an existing test). The whole phone target: 1,335 in 239, 0 failed, main's six known
issues. One Fable cold review: no blockers, no majors, one minor (wording, done), two nits.

One hang on the way, in an existing purge test that waits ten seconds for something a busy run
can deliver late, and then cannot clean up (VX-1128). It passed before and straight after.

`Tools/canon-size`: 144645 total (harness limit 150000, headroom 5355).

Mobile parity: PL-86 in `notes/MobileSoul.md`.

## Tickets filed

- [ ] VX-1115 (High, Bug, Needs Lillian): a purge can delete a kept original while a descendant is still live, and cuts lineage.
- [ ] VX-1117 (Medium, Bug, Backlog): a comment on a kept original stops its deleted family from ever purging.
- [ ] VX-1123 (Medium, Improvement, Backlog): an abandoned device identity freezes purging for 60 days; let a device retire its old one.
- [ ] VX-1128 (Medium, Bug, Backlog): the purge teardown tests can hang the whole core suite.
- [ ] VX-1118 (Low, Bug, Backlog): savepoint pruning picks the same takes for ever while their purges wait.
- [ ] VX-1119 (Low, Bug, Backlog): the starter-content fold can re-run on every pull.
- [ ] VX-1120 (Low, Improvement, Backlog): a PDF page turn and re-picking a book's order write when nothing changed.
- [ ] VX-1121 (Low, Improvement, Backlog): a device's own rows come back in its next pull; any arriving row costs a second call.
- [ ] VX-1122 (Low, Improvement, Backlog): Restore's count and two small purge reads still walk a whole table.
- [ ] VX-1124 (Low, Debt, Backlog): tidy the new test helpers; one wiring comment.

Reworded, not filed: VM-182, VM-183 and VM-262 are verification-only under VM-278.
