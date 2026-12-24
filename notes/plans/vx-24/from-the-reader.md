# VX-24 — what the browser reader's lead has handed over

Kept current. Each handover of the reader's page is listed with what was checked on receipt (`proof-with-the-reader.md` §3). The newest is the one this run pins. The page's bytes are not in this repo yet: the batch that builds the publish sheet carries the page that is current then.

## The page, second handover (2026-12-24, 14:59) — CURRENT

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

## Owed to the reader's lead

The Mac's own files with the author's ticks, the written check and a SHA-256 beside each (batch 3), and everything else `proof-with-the-reader.md` lists.
