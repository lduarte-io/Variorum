# VX-24 — what the browser reader's lead has handed over

Kept current. Each handover of the reader's page is listed with what was checked on receipt (`proof-with-the-reader.md` §3). The newest is the one this run pins. The page's bytes are not in this repo yet: the batch that builds the publish sheet carries the page that is current then.

## The page, first handover (2026-12-24, 10:39) — CURRENT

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

## Owed to the reader's lead

The Mac's own files with the author's ticks, the written check and a SHA-256 beside each (batch 3), and everything else `proof-with-the-reader.md` lists.
