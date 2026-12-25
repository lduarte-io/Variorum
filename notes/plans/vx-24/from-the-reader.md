# VX-24 — what the browser reader's lead has handed over

Kept current. Each handover of the reader's page is listed with what was checked on receipt (`proof-with-the-reader.md` §3). The newest is the one this run pins. The page's bytes are in this repo, unchanged: `Sources/VariorumCore/Resources/variorum-reader.html` (`Domain/PublishedPage.swift` names its version, its size and its hash).

## The page, fourth handover (2026-12-25, 00:25) — CURRENT; its side's cold review is done and the page stands

| | |
|---|---|
| Version line | `<meta name="variorum-reader" content="0.1.3">` |
| Size | 34,290 bytes |
| SHA-256 of the page | `03729a5da26dd7775069ced94b13dca7e03faef16353a7cf17a0bf946b649f24` |
| The slot's instructions | SHA-256 `cc823112c8da0a3629707c226e3c5c5c37af773d1afcfc758e5287d67245cb8c` (3,000 bytes); its lead says only the version line changed |
| Where | `public/variorum/reader/variorum-reader.html` in the site repo's worktree, at its local commit `5366b97` |

**Checked on receipt, in the page's bytes, by this run (00:25):** the SHA-256 and the size are the ones sent; the version line occurs once; the opening tag `<script type="application/octet-stream" id="variorum-edition">` occurs exactly once and the element is empty; the page holds none of the 198 distinct lines of ten characters or more found in any string or key of the Mac's own exchange files and of every JSON file under the reader's test folders that reads as UTF-8 (128 files); no path of the machine it was built on, no `http://` or `https://` address, and no name of the site. The instructions' and the shared folder's README's SHA-256 and sizes are the ones sent. Not checked by this run: the 104 shared files against the README's table (its lead did, at 00:24).

**What changed from 0.1.2, as its lead gave it:** only which files are refused (S-1 to S-7); nothing a reader sees and no new word. **Its lead's own gate on it** (00:16 to 00:24, a clean tree, one headless Chromium): "tests 558 · pass 558 · fail 0"; the whole walk "150 checks, 0 failed". **Its cold review is done (told at 00:47 on 2026-12-25): the page stands, no byte changed** (the same size and SHA-256), no blocker, no major, six minor, none in what the Mac carries. The slot's instructions did not change. What the earlier handovers say the publish sheet's web view must do stands for this page.

**The shared cases are handed over.** `scripts/fixtures/edition/shared/` in that worktree: 104 files, read by their bytes (some are not UTF-8, some hold escapes that must stay escapes); `README.md` there (19,649 bytes, SHA-256 `b93faa64aa3dfe63eb109d3bf88075bcf87ab913ce21479e9a63b7e194a6681e`) is the table: each file's name, whether both sides open or refuse it, what it is, its SHA-256. 79 to refuse, 25 to open. A case is changed in `make.mjs` there and never in a file. Its side's answers to the two probes: a trailing comma is refused (`s4-trailing-comma.json`); an unknown value nested 600 deep opens (`s4-opens-600-deep.json`). Both rows stand only once the Mac's own answers are measured.

**One difference from what the two leads agreed, waiting on the Mac's measurement.** S-5 as built refuses a broken character in ANY string of a file, the keys and values of fields the reader does not know included; the words agreed for S-5 list the strings of the known fields. S-6 is built the same way, as its agreed words already say. Four cases rest on that reading and the table marks them not yet settled by both sides: `s5-first-half-in-unknown-field.json`, `s5-second-half-in-unknown-key.json`, `s6-in-unknown-field.json`, `s6-in-unknown-key.json`. If the Mac's parser opens any of them, its lead is told: then that side changes or the rule is restated.

**A correction from its side to place (a) below, the same day:** S-1, S-4, S-5 and S-7 are about a file's text and refuse whatever its kind; S-2 and S-3 are lines of a PUBLISHED file's body, so a working copy that breaks one still gets the working copy's sentence and an unknown kind its own; S-6 is for a published file. **One thing it saw and did not compare, for the Mac's measurements if it is cheap:** a take whose text is only U+200B is shown by the page as a passage with nothing to see, and is not marked as left out (only an empty text is); what the app's Read does with it is not known there. The Mac's answers (the four unsettled cases, the two probes, the three places) go to whoever leads the reader's side then.

**Three places where agreed rules meet, as built on its side, each waiting for the Mac side's yes or no (NOT answered yet: they are answered with the Mac's measurements, in the unit that builds the shared rules):** (a) S-1, S-4, S-5 and S-7 refuse with the plain sentence whatever the file's kind, so a working copy with a doubled key or a broken character gets the plain sentence and not the working copy's own; S-6 alone is for a published file, and a sound working copy still gets its own sentence. (b) A title made only of U+0000 is refused by S-6, not read as no title by S-3. (c) `variorum: 1.5` gets the plain sentence, not the unknown-number one.

## The seven shared rules, as the reader's side builds them (given by its lead on 2026-12-24 at 23:48)

For the Mac's unit that builds S-1 to S-7 (the plan's §6i; she said on 2026-12-24 that the two leads may settle these cases, §6). Nothing here was checked against the reader's files by this run yet: the brief for the Mac's unit reads them first.

- **Its written statement** is in the site repo's worktree, `~/dev/stargazing.tech/wt-vx-1394/notes/runs/vx-1394/format-read-dispositions.md` (read only; nothing is written in that checkout). Two tables give each rule with its cases; its LAST section, "Agreed between the two leads, 2026-12-24", says how each finally stands and wins where the two differ. Its builder's brief is "Unit 5 — brief" at the foot of `notes/runs/vx-1394-edition-reader.md` there.
- **The two counters, as agreed.** S-1: keys are compared scalar by scalar after unescaping, with no normalization. S-2: NFC only inside `picks`; a passage picked twice is refused whatever the two picks are. S-6: U+0000 is refused in any string of a PUBLISHED file; a working copy is the Mac's alone to decide.
- **S-3's blank rule, the exact set.** A string is blank when nothing is left after removing EVERY character, anywhere in it, that has the Unicode White_Space property, or is U+0000, or is one of U+200B, U+200C, U+200D, U+2060, U+FEFF. (White_Space: U+0009 to U+000D, U+0020, U+0085, U+00A0, U+1680, U+2000 to U+200A, U+2028, U+2029, U+202F, U+205F, U+3000.) It is not a trim of the ends: a letter between spaces is not blank and is shown as written. It applies to a reading's name and a callout's kind (blank: the file is refused) and to a title (blank: reads as no title).
- **S-7.** The top-level `variorum` is written as a whole number, with no fraction and no exponent: `1` only today; `1.0`, `1e0` and `1.0000000000000001` are refused. It is checked on the raw text by the same scan as S-1.
- **S-4.** UTF-8 only; a UTF-8 byte-order mark at the very start is accepted and is not part of the text. Its side's answers to the two probes (a trailing comma; an unknown value nested 600 deep) are measured by its builder.
- **The shared cases were handed over on 2026-12-25 (the fourth handover, above).** As first said, they were being built under `scripts/fixtures/edition/shared/` in that worktree: one small file per case, and a README table giving for each whether both sides open or refuse it, with its SHA-256. Some cases are not UTF-8 and some hold escapes that must stay escapes, so they are read by their bytes.
- **Since handed over (above); what was owed when this section was written:** the shared folder's path and hashes; its answers to the two probes; page 0.1.3 with its hash and size; and a plain yes or no on whether 0.1.3 differs anywhere from what the two leads agreed (its builder stops and says so rather than read a rule two ways).

## The page, third handover (2026-12-24, 17:14), replaced by 0.1.3 above

| | |
|---|---|
| Version line | `<meta name="variorum-reader" content="0.1.2">` |
| Size | 32,697 bytes |
| SHA-256 of the page | `ccd076b8c55c70d27a219a2957cf7005cd0c4721291c374764f47eb7ef864f94` |
| The slot's instructions | SHA-256 `4f59bd441c1e1ec148c2890c959e7bb3269b7bf8cf874f306760212b754ada5c` (2,909 bytes). Its lead says that, by diff, only the version line in its example moved; the two texts were not compared by this run |

**Checked on receipt, in the page's bytes, by this run (17:14):** the SHA-256 and the size are the ones sent; the version line occurs once; the opening tag `<script type="application/octet-stream" id="variorum-edition">` occurs exactly once and the element is empty; the page holds none of the 106 distinct lines of ten characters or more found in any string of the Mac's own exchange files and of every JSON file in the reader's test folders (35 files, the reader's copies of the Mac's files among them); no path of the machine it was built on, no `http://` or `https://` address, and no name of the site. The instructions' SHA-256 is the one sent.

**The slot's instructions changed once more (19:20).** One sentence of their §4, as its lead gave it: a changed byte in the script leaves a page that draws nothing; in the style, a working page without its style. The steps are unchanged. They now hash to `af7a72d34a5f6635c183e13d5568d26847bd91f8540b64fd40de9c37caaaa2e9` (3,000 bytes), checked on receipt against the file; the page's own bytes are unchanged.

**What changed from 0.1.1, as its lead gave it:** only how the reader follows the page's address, and the version line; no line of the file's check, no refusal and nothing about the slot. Its cold review found that in a blog post the address and the piece could fall out of step (Back after going between two named readings; a link to a reading written in the post's own text), and that in Firefox, which moves the address a while after a press, very fast presses could undo a take. The reader now follows the address as it is, whatever moved it.

**Its lead's own gate run on it** (the committed state, 17:09 to 17:12, one headless Chromium): every Node test "tests 366 · pass 366 · fail 0 · skipped 0"; the whole browser walk in one run "147 checks, 0 failed", the hand-written files and the Mac's own five on both routes; Firefox, a short run, "6 checks, 0 failed". Not shown on its side: Safari's engine, a real phone, the blog route in Firefox. Its second cold review round then ended with no major finding and three minor ones, none changing the page, so 0.1.2 stands; a later version can only come from her answers to its lead's questions about what a reader sees.

What the first handover says of what the page does, and the two things the publish sheet's web view must do, stand for this page too.

**Three more things the publish sheet's web view must do** (batch 4, beside the two under the first handover):

3. A press on a reading's name now moves the address by script (`location.hash = "#reading=<id>"`) before the press is over, where before it was the link's own default action. In a preview loaded from a string the page's address is `about:blank`, so that is a same-document move to `about:blank#reading=<id>`, and the web view's navigation policy has to let it through. If it is refused the piece still changes, since the reader follows the press itself; only the address stays.
4. The reader listens for `popstate` and `hashchange` only to look at the address again. In a preview nothing should ever fire them.
5. The page is never put in a `srcdoc` frame. There the frame's own address and the base its links resolve against differ, and a press on a reading's name makes the frame leave the piece (seen by its reviewer). The three ways its lead has walked are the only ones: from disk, from a server, or given to a web view as text with no base address (`about:blank`).

## The page, second handover (2026-12-24, 14:59), replaced by 0.1.2 above

| | |
|---|---|
| Version line | `<meta name="variorum-reader" content="0.1.1">` |
| Size | 31,824 bytes |
| SHA-256 of the page | `5250ebca6820af5b857c8016db262b8556973d536eaf5286d4827d19eb038c8a` |
| The slot's instructions | SHA-256 `cc9ba972a257000039d4d2ccf4423daaeaae96ccc7c00269a2dd579aeee76b7c` (2,909 bytes). Its lead says the five steps are the same and only the version line in its example moved; the two texts were not compared by this run |

**Checked on receipt, in the page's bytes, by this run (14:59):** the SHA-256 and the size are the ones sent; the version line occurs once; the opening tag `<script type="application/octet-stream" id="variorum-edition">` occurs exactly once and the element is empty; the page holds none of the 86 distinct lines of ten characters or more found in the titles, names and takes of the Mac's own exchange files and of every file in the reader's test folders (28 files); no path of the machine it was built on, no `http://` or `https://` address, and no name of the site.

**What changed from 0.1.0, as its lead gave it, nothing a reader sees:** the belt holds the twenty agreed names; ids, the keys and values of `picks`, `opening` and the id in a `#reading=` link are compared after NFC; a passage's callout is checked by the Mac's rule and kept, not drawn.

**Its lead's own gate run on it** (the committed state, 14:54 to 14:57, one headless Chromium): every Node test "tests 366 · pass 366 · fail 0 · skipped 0"; the whole browser walk in one run "104 checks, 0 failed". Not shown on its side: Safari's engine; a real phone; Firefox ran a short heart of the walk by mouse only ("6 checks, 0 failed"), not the blog. A cold review of its whole diff began at 14:58: if it changes the page's bytes the version becomes 0.1.2, sent with its hash.

What the first handover says of what the page does, and the two things the publish sheet's web view must do, stand for this page too.

## The page, first handover (2026-12-24, 10:39), replaced by 0.1.1 above

| | |
|---|---|
| Version line | `<meta name="variorum-reader" content="0.1.0">` |
| Size | 30,930 bytes |
| SHA-256 of the page | `363edd19e194f1298b609832b0123739efcb7b6b948fe5f5517791e259e902ee` |
| The slot's instructions | a short text handed over with it, SHA-256 `b34d1452d374fa19f3315779ce55516d1e285b585c8cb1e4247e3950b3b68bdd`; they are `agreed-with-the-reader.md` §1 in five steps: check the file first, find the slot, insert the base64 of the file's exact bytes, change nothing else, check the result |

**Checked on receipt, in the page's bytes, by this run:** the SHA-256 is the one sent; the opening tag `<script type="application/octet-stream" id="variorum-edition">` occurs exactly once and the element is empty; the page holds no text of any example (searched for words of the four examples and of the reader's own two test files), no path of the machine it was built on, no `http://` or `https://` address, and no name of the site.

**What it does, as its lead gave it:**

- With the slot filled it opens straight on the piece, with no chooser. With the slot empty it opens on its chooser.
- It draws the app's own Markdown by a port of `Domain/MarkdownSyntax.swift` and `Domain/MarkdownRendering.swift`, compared against the Swift over 200,000 made-up texts with no difference in spans. A link opens only an `http` or `https` address; a refused link stands as typed.
- It reads `#reading=<id>` from its address and nothing else.
- Loaded with no address (`about:blank`) it shows no download control. Elsewhere it offers "Download this edition", which hands back the carried bytes exactly, under a fixed stand-in name until she has answered round 4's question on names.
- It makes no request and stores nothing.

**Two things the publish sheet's web view must do** (batch 4):

1. A link in a take's text asks for a NEW WINDOW. A web view that answers that request with nothing leaves the press without effect, so the sheet's web view has to answer it (open the address in the browser) or say plainly that links are not followed in the preview.
2. The page's security policy is `default-src 'none'`, with its own one style and one script named by hash. Loading it from a string must inject no script and no style into it, and no byte of the page but the slot's content may change: a changed byte in the style or the script leaves a page that shows nothing.

**What has been shown on the reader's side so far:** every check ran in one engine, headless Chromium, on the hand-written examples only (67 browser checks and 324 Node tests, none failed, on the committed state, 2026-12-24). No WebKit yet: this run's preview will be the page's first run in WebKit, and anything that differs there, however small, goes back to its lead.

**It will change again.** One more unit and a cold review are ahead on the reader's side. Any change to the page's bytes changes its version line too; each new version comes with its hash and is said to be current.

## The two test files

Unchanged since their hashes were sent: `5-out-of-order.json` `f81bbcc9a442ced59edd453e80122f469c0771313897a2498b811848710dd18f` and `ids-that-are-field-names.json` `dc664368f20e96415a53af4a09ca3b02e02c92ba21147e4f43112741b02a54a7` (batch 3 tests the Mac's check and the published file's import on both).

## Two more files in its folder (its outcome for each, given 2026-12-24 at 12:01 and again at 14:53)

| File | SHA-256 | The reader | The Mac (batch 2a's first session, the same day) |
|---|---|---|---|
| `callouts.json` | `aca1f290724d69e99982fb625f41a009b236d236622557c3def3c38190198aca` | OPENS, on the reading "Once" ("The bell rings once." / "Somebody answers." / "Nobody comes."); the reading "Still" reads "The bell is still." in the first passage | opens |
| `refused-callout.json` | `5a7800496f3ea67f602292c6c5d02b98112154e54602b6ef83d8450bed3f53f6` | REFUSED: its passage's callout has no `kind`; its mark is REFUSED-CALLOUT-2257 | refused, `malformed(at: "passages[0].callout.kind")` |

In `callouts.json` each callout is well formed (a made-up non-blank kind, an empty colour and emoji; inside one callout the keys `default`, `comments` and an unknown one, passed over because the belt is not held inside a callout), and a `callout` key at the top level, on a take and on a reading is an unknown field there and passed over. None of the sixteen earlier files changed. The Mac's folder test gains the two rows in the plan's §6h.

## Its run on the Mac's own files (inside its gate run of 14:54 to 14:57 on 2026-12-24, reported by it apart from the hand-written set)

The Mac's five files, copied byte for byte against this run's hashes. As its lead gave it:

1. Every line of the examples through the controls a reader sees, on both routes: example 1 (the opening offers no choice), example 2's eight steps, example 3 (the third ending with either opening, each named reading restored), example 4 (each repeated passage alone, both, restored). On the reader's page: carried, through the chooser, and given as text with no address, by mouse, by touch at 320 px and by keyboard. On the blog: a made-up post for each file, by mouse, touch and keyboard.
2. Both ways in, on example 2: from the blog's list through the eight steps to "Download this edition"; that download opened in the reader from disk and from a server with the network off; the site's built reader kept on disk (choose, mix, a named reading, close, choose again: the mix is gone).
3. What was left out, each file held against its own ticks file (every quoted string on "Not in the file", the unticked readings' names, the comment's, the commit's and the other note's marks): none found in the file, in the page carrying it, or in any of the 189 files of a site copy built with its post, searched raw, as UTF-16, escaped, and inside base64 at every offset. The bytes in the slot equal the Mac's file in the page and in the built post; the saved download equals it on both routes.
4. The edit after publishing: the first edition still hashes to `6752a8b2…` and reads as it did, on a carried page, through the chooser and on the blog, showing nothing of the second; the second reads as its what-changed file says.
5. The three marked files: refused at both of its doors and at the chooser, each in its own plain sentence, nothing written, no mark in any output.

No fault was found in the page, the core, the route or the Mac's files. This is the reader's side's evidence, by its own runs; nothing of it was repeated here.

**One thing for the Mac side.** The ticks files never mention the callout, though examples 1 to 3 carry one on the middle passage (a kind, the colour "blue", an emoji). Owed by the batch that next touches the exchange files: each ticks file names the callout frame among what is in the file. And one question for her: a published file carries the passage's callout frame today, and she has not been asked whether it should (the plan's §6, "Noted for her").

## The Mac's answers to what the fourth handover left open (2026-12-25; the reader's side had stopped by then, so nobody there has read these)

- **The four unsettled cases:** the Mac refuses all four, as the page does. S-5 and S-6 reach every string of a file.
- **The two probes:** a trailing comma is refused by the Mac too. A value nested 600 deep is REFUSED by the Mac and opened by the page: the Mac's decoder stops at 512 levels, the file's own object counted, and its scan holds the same bound. Proposed as a shared line: both sides refuse past 512 levels, and `s4-opens-600-deep.json` flips in `make.mjs`. Until that side answers, it is the one row of the 104 the Mac answers differently, named in its folder test.
- **The three places where rules meet:** yes to (a), (b) and (c). The Mac's order: the file's text (S-4, JSON, S-1, S-5), the number (S-7), the kind, then a published file's own lines (S-2, S-3, S-6).
- **A take only of U+200B** is blank to the app: it starts unticked, and alone in its block it makes no passage. A take only of U+200C, U+200D, U+2060 or U+FEFF counts as words and is published.
- **The Mac's sentences are its own:** each new refusal has a phrase in the Mac's one table (the plan's §6k); the page's plain sentence is not copied.
- **On item 3 of its run on the Mac's own files, above (the format's read, finding 19):** that search does not find zero everywhere. Its test compares the site with a control build, where one of the words occurs seven times with no piece in it. Read the line as: no occurrence that the piece adds.

## Owed to the reader's lead

The Mac's own files with the author's ticks, the written check and a SHA-256 beside each (batch 3), and everything else `proof-with-the-reader.md` lists.
