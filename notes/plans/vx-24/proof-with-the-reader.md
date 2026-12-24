# VX-24 — what the Mac side owes the proof with the browser reader

The browser reader's lead started on 2026-12-24 in the site repo. It reads the examples of this branch at `177de780c` (that revision stays reproducible: the folder may grow, history is never rewritten) and writes nothing here. An independent reader read its assignment before it went, and asked the following of the Mac side. This file is the Mac side's list; the plan's §4 is the run's own proof and still stands.

"The two sides proven together" is reported by both leads jointly, only on files the Mac itself wrote, and only when §3 below has been shown.

## 1. For each of the Mac's own published files

The preview and its lists are made from the file's bytes, so they cannot be the check on those bytes. Beside each file the Mac side therefore gives:

- **the author's ticks as they stood before anything was encoded:** for each block, every take with ticked or unticked beside it (a blank take and an archived take named as such), every reading ticked or not, and which reading opens;
- **what is in and what is out, as those ticks say,** written from the ticks and the note, never read back from the file;
- **the result of checking the decoded file against those ticks,** item by item, the blank take the author left out included, written out beside the file and not only asserted in a test;
- **the result of checking the preview against those ticks,** item by item. *The preview does not exist until the publish sheet is built (batch 4). The files batch 3 writes say so in their check, in these words: "the preview: not checked, it does not exist yet". The preview's check is owed with batch 4 and is sent then, for the same files or for files made again from the same ticks;*
- **the exact bytes checked** (the file and its SHA-256).

No library id is assumed to travel: the comparison from source to export goes by position and words, never by an id.

## 1a. An edit after publishing

The source is edited after a file is published, and the old edition must read as it did. The Mac side gives the reader's lead a pair made from one note:

- the edition as first published, with its ticks, its check and its SHA-256;
- what was then changed in the source, in plain words (the note's chosen opening, a Lens pick, a take's words);
- the edition published again after the edit, with its own ticks, check and SHA-256, and where the two differ;
- the first file's SHA-256 taken again after the edit.

The reader's lead reopens the FIRST edition on both routes and reports its bytes and its readings unchanged. Batch 3 gives the pair from the core. Batch 5 repeats it through the app's own doors: published from the Debug app, the note edited there, the first file opened again.

## 2. Refusals on the Mac's side

Three made-up files, each carrying a mark that appears nowhere else: a working copy, a file of an unknown kind, and a file of an unknown `variorum` number. For every road on the Mac that takes a file as input, each is offered, and what the road leaves behind is searched for the marks. The evidence (the three files, the test names, their result line, where the marks were searched) is sent to the reader's lead.

- **The import door.** The file of an unknown kind and the file of an unknown `variorum` number are each refused in a plain sentence with nothing of them imported: the library's rows are searched for both marks and neither is found, and the sentence itself quotes nothing from the file. The working copy imports as a working copy, which is what that door is for; a published file imports as a published file.
- **Any road on the Mac that makes a page from a file.** The optional web page is only ever made from a published file the Mac has just built and checked in the same act; no door hands it a file from disk. That fact is shown in the code and pinned. The step that puts bytes into the page checks them again all the same: handed the three marked files directly in a test, it refuses each and writes nothing, and no page comes out to search.

## 3. The page the Mac carries

- Agreed early with the reader's lead: one versioned, reusable, self-contained reader page, and written instructions for putting a file's bytes into it (`agreed-with-the-reader.md` §1).
- On receipt the Mac side checks the page it is handed: its SHA-256 is the one sent, the opening tag occurs exactly once and the element is empty, and the page holds none of the examples' text and no path from the machine it was built on. The page's bytes are expected to change at least once after the first handover; the newest is the one pinned.
- Shown by the Mac side: two different exports of its own, inserted by the Mac's own code; the same reader in the publish sheet's preview and in the saved optional page; the bytes inside each compared with the default data file; mixing and returning to a named reading in both; the saved page reopened with the network off.
- Sent back to the reader's lead: that evidence, and the two saved optional pages themselves as files with their SHA-256, so that everything a saved page holds can be decoded and inspected from the other side.

## 4. The format

- Nothing is frozen before the two leads have exchanged the Mac's own files and the built page, and an independent reader has read the format against that evidence.
- A format choice that changes what a reader can open, see or do stays provisional until she has answered it or said it is the two leads' to settle. Two are known: which Markdown the reader draws, and whether an unknown field is refused. The reader's lead owes this run both, each with its cases.

## 5. Two more small files

Made by the reader's lead in the site's tests, to shapes agreed with this run (`agreed-with-the-reader.md` §3 and §5). Their final bytes come to this run, and the Mac's decoder and the published file's import are tested on both.

- "Crossing": the reading the file opens on is not the first reading listed and has different picks from the first; ids out of order and following no pattern; one take of two paragraphs; a middle take published empty and a named reading that picks it.
- A file whose passage ids are the words `default` and `chosen`: it must open on both sides.

## What this adds to the batches

- **Batch 3** writes, beside each of the exchange files, the ticks as chosen, the written check of the decoded file against them (saying that the preview is not checked yet) and the file's SHA-256; its tests assert what is in and out from the ticks, independently of the bytes. It writes the pair of §1a from the core, and tests the decoder and the import on the two files of §5.
- **The published file's import** (R-24-6) pins the refusals of §2 with the marked files and the search of the library.
- **Batch 4** (the publish sheet) owes §3 whole, the preview's check of §1, and the page road's half of §2, and pins that the page is made only from a file built in the same act.
- **Batch 5** repeats §1a through the app's own doors.
