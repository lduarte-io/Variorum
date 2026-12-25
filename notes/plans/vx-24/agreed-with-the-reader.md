# VX-24 — agreed with the browser reader's lead

Agreed on 2026-12-24 between this run and the lead building the browser reader in the site repo. **PROVISIONAL, like the format itself** (`format-memo.md`): two of these lines change what a reader can open or see and stay provisional until she has answered them or said they are the leads' to settle. The Mac's decoder and the reader are built to exactly these lines, so the two cannot drift.

## 1. How a file rides inside the reader's page

- The reader is ONE HTML file. It holds exactly one element, `<script type="application/octet-stream" id="variorum-edition"></script>`.
- Empty, the page opens on its file chooser. To carry a file, the base64 of the file's exact bytes (RFC 4648 §4: the standard alphabet, padding, no line breaks) is inserted between that opening tag and its closing tag, and nothing else in the page changes.
- The opening tag occurs exactly once in the page. If it does not, the Mac stops and writes nothing.
- The page sets its own tab title from the piece. It carries its own version in `<meta name="variorum-reader" content="…">`.
- The page reads two things from its address: an optional `#reading=<id>`, which is how a named reading is linked (with no fragment it opens on the file's opening reading), and whether it has an address of its own at all (the next line).
- Loaded with no address of its own (the publish sheet's preview), the page shows no "Download this edition" control; a saved page and the blog page show it. The sheet says in words that the saved page offers the download.
- Carrying a file, the page opens straight on the piece. It works loaded from a string with no base address and from disk, with no network, and fetches nothing.
- The reader's lead hands this run the built page with its version, its SHA-256 and the instructions. The Mac carries the page unchanged and pins two things: the opening tag occurs exactly once in the page it carries, and that page's hash is the one handed over. A changed byte fails in one of two ways: in the page's script it leaves a page that draws nothing, in its style a working page without its style. So the page is held equal byte for byte everywhere outside the slot.

## 2. The published file's lines

a. A passage with one take needs no pick. A reading that has no pick for a passage with several takes is refused; nothing falls back. A pick given for a one-take passage is allowed when it names that take; the Mac's exporter writes none.
b. `title` may be absent (a note she never named). The Mac never writes an empty one; a file that holds an empty title reads as having none, on both sides.
c. A reading's `name` is a string that is not empty after its surrounding whitespace is trimmed; a name of only spaces is refused on both sides. (The app already refuses a blank Lens name and stores names trimmed.) `opening` is present and names a reading. `readings` is never empty.
d. No id is named twice anywhere in the file: passages, takes and readings share one namespace. Nothing reads a pattern in an id.
e. A passage has at least one take. A take's `text` is always a string; empty is allowed and means a take published empty on purpose.
f. A pick that names a passage or a take not in the file, or a take of another passage, is refused.
g. A passage may carry `callout`. *The authoring convention, which is what Variorum writes:* a kind from the app's list, a colour as a token NAME (never a colour value), one emoji. *The file's own rule is line j, and it is wider.* A reader may draw it as a quiet frame in its own colours or pass over it; the reader's page draws no frame today.

*Added on 2026-12-24, after the Mac's own check was built and each side said what it does where the lines above were silent:*

h. A known field that holds `null` is of the wrong type and is refused, in every known field (`title`, `passages`, `takes`, `id`, `text`, `readings`, `name`, `picks`, `opening`, `variorum`, `kind`, `callout` and the fields inside it).
i. Every reading has `picks`, an object. A reading with no `picks` at all is refused, even where no passage offers a choice; an empty object is how such a reading is written.
j. `callout`, exactly (the file's rule, which both checks hold): it may be absent; when the key is there its value is an object. `kind` is required, a string, not blank (blank as in the known differences below). `color` and `emoji` may each be absent; when there, each is a string, and an empty one is accepted. Nothing checks that `color` is a token name or that `emoji` is one character: a writer other than the Mac may spell a colour as a value, and a reader that does not know a name draws its own default frame. Any other key inside a callout is passed over, and the belt is not held against the keys inside a callout. `callout` is read on a passage only. So a frame can hold words of its own, and the author's list of what is in a file shows each value as it is written.
k. Accepted on both sides: an empty `passages` (a reader shows the title and the readings' names and no text; the Mac's own publishing never writes one, since a note with no words has nothing to publish); two readings with the same name.
l. Ids are compared as Swift compares strings, by canonical equivalence: the reader compares ids, the keys and values of `picks` and `opening` after NFC, so two ids that differ only in how an accented letter is composed are one id on both sides and are refused as named twice.

## 3. Unknown and misplaced fields (provisional until she answers)

- A field neither side knows is passed over. A known field of the wrong type is refused. The `variorum` number changes when a file comes to mean something new.
- **The belt.** In a file whose kind is `published`, these twenty names are refused at the four places a field name can stand (the top level, a passage, a take, a reading), because only a working copy uses them: `blocks`, `archivedBlocks`, `leftBehindBlocks`, `lineage`, `lenses`, `versions`, `references`, `comments`, `commits`, `floatingNotes`, `tags`, `profile`, `segmentation`, `wordTarget`, `sealed`, `locked`, `archived`, `parent`, `chosen`, `default`. Each is spelled as a working copy's JSON spells it (checked against the Mac's code on 2026-12-24, when two names on the first list, `tagPaths` and `entryDate`, turned out to be the Mac's inner names that no file carries: `tags` took the first's place and the second was dropped). Left off on purpose: `label` (whether take labels are published is with her), `name` (a reading's) and `date` (it may become a published field if she answers that a piece shows its date). *The Mac's check holds the corrected list since `dcd48cc95` (2026-12-24), pinned by `theBeltIsTheAgreedList`, `aPublishedFileThatCarriesTagsIsRefused` and `everyFieldAPublishedFileRefusesIsOneThisFileSpells`.*
- **The belt is held against field names only**, wherever a field name can stand: the top level, a passage, a take, a reading. It is never held against the keys of `picks`, which are ids: nothing limits how an id is spelled, so a passage whose id is the word `default` is a legal file. The reader's lead keeps a test file whose passage ids are `default` and `chosen`; it must open on both sides.
- **What the belt does not promise.** Checking a file that someone supplies removes nothing from it. Inside a callout, or inside a field neither side knows, a file may hold text that neither side shows, and the page's download hands back the original bytes whole.

## 3a. Known differences between the two sides, recorded and not closed in this run

*Since 2026-12-25 the first three below are closed on both sides by S-1, S-3 and S-2 of §8 (on the Mac: built and tested, not reviewed). They stay as the record of what was measured.*

- **A key written twice in one JSON object.** Neither exporter ever writes one; it can only be a hand-made or damaged file. Measured on 2026-12-24: the Mac's decoder (Foundation's, on macOS 27.0.1) keeps the FIRST value and reports nothing; a browser's parser keeps the LAST and reports nothing. So the two sides can read such a file's `kind` differently. The belt of §3 is what keeps that harmless in the one case that matters: a file the browser reads as `published` that carries a working copy's fields is refused. Closing the difference would take a hand-written JSON scan on one side or both; it is left for the independent read of the format to weigh.
- **Which characters make a name blank.** A reading's name and a callout's kind are blank on the Mac when nothing is left after every U+0000 is removed and Foundation's whitespace and line breaks are trimmed; in a browser, when `trim()` leaves nothing. The two differ at U+FEFF, U+0085 and U+0000. Neither exporter can write such a name. Left for the independent read of the format, beside the doubled key.
- **One passage picked twice in one reading, in two compositions of one letter.** With ids compared by canonical equivalence (line l), a reading whose `picks` holds two keys that are one id is refused by the reader. Run on the Mac on 2026-12-24 (`aPassagePickedTwiceInTwoCompositionsOfItsId`, in the published file's codec suite): the Mac's check refuses nothing and opens the file, and the reading reads the pick written FIRST; one key written twice byte for byte does the same. So the two sides differ on such a file: the reader refuses it and the Mac opens it. No source was changed for it. Neither exporter can write such a file. Recorded on 2026-12-24 as the reader's lead gave it, beside the doubled key above, for the independent read of the format.
- **The piece's language.** A published file cannot say what language it is in, and the app does not know a note's language. A browser page has to declare one, and a screen reader pronounces by it. Recorded as a thing the file cannot say today.
- **The download's name.** The bytes carried inside a page bring no file name, so a page with the reader built in offers its download under one fixed name. On the blog the download keeps the data file's own name.

## 4. What the reader draws (provisional until she answers)

The app's own Markdown as `Domain/MarkdownSyntax.swift` and `Domain/MarkdownRendering.swift` define it: bold, italic, strikethrough, code, links, headings, bullets, checkboxes shown and never toggled. A single newline is a line break; a blank line is a paragraph break inside the one passage. Everything else, raw HTML included, is text. Links go only to `http` and `https`, and nothing is ever fetched. The reader's lead ports the app's tokenizer test cases so the two cannot drift, and brings both this section and §3 to her with a working page, once.

## 5. A fifth test file

The reader's lead makes one more file in the site's tests, "Crossing": an opening that is the second reading listed, ids out of order and following no pattern, one take of two paragraphs, one take published empty and a named reading that picks it. Its final bytes come to this run: the Mac's decoder and the published file's import are tested on the same file.

## 6. Who asks her what

- The reader's lead asks her §3 and §4, and what a friend who receives only the data file is to do with it.
- This run asks her the names of both files and their doors, once, with the drawn screens (`sitting-2-the-screens.html`); the reader's lead does not ask it and uses whatever she answers.

## 7. A file's name (the reader's side, as its lead gave it on 2026-12-24)

- Nothing on the reader's side reads a file's NAME: the chooser, the slot, the blog's build and the refusals read bytes only. A published file renamed to anything opens; a working copy renamed to anything is refused.
- The reader's file chooser filters by no type and no extension, and stays so: a filter for an extension a phone does not know can leave the file greyed out and unchoosable.
- On the blog a post's data rides inside the post's page, so her host never serves the data file as a file of its own; "Download this edition" saves under the data file's own name.
- One place needs the extension: a page with the reader built in carries bytes and no name, so its download is named "<the piece's title, made safe for a file name>.<the published file's extension>" once she has answered. Until then it is a stand-in.
- The reader's lead wants ONE word from her for the published thing and puts it in every sentence of the page; "edition" is the word in the one sentence that is already hers.

## 8. The seven shared rules (agreed 2026-12-24; she said the same day that the two leads may settle such cases between them)

One rule is under all seven: a file the app and the page would read differently is refused by both, and a file Variorum itself wrote always opens. The reader's side holds them from its page 0.1.3; the Mac's side builds them in the plan's §6k. The cases both sides answer are 104 small files with a table, kept with the reader's tests and read by their bytes (`from-the-reader.md`, the fourth handover).

- **S-1.** An object that names one key twice is refused, whatever the object is. Keys are compared scalar by scalar once their escapes are read, with no normalization.
- **S-2.** Inside `picks` keys are compared after NFC too: one passage picked twice is refused, whatever the two picks are. Line l stands for ids.
- **S-3.** A reading's name and a callout's kind may not be blank; a blank title is no title. Blank is nothing left after removing every character, anywhere in the string, that has Unicode's White_Space property or is U+0000, U+200B, U+200C, U+200D, U+2060 or U+FEFF. It is not a trim: a name with a letter in it is kept as written. This is the "blank" of lines c and j.
- **S-4.** A file is UTF-8. A byte-order mark at the very start is accepted and is no part of the text.
- **S-5.** Every string is well formed: one that holds half a character (a lone surrogate escape) is refused, never mended.
- **S-6.** No string of a PUBLISHED file holds U+0000. A working copy is the Mac's alone to decide.
- **S-7.** `variorum` is written as a whole number, with no fraction and no exponent.
- **Which kind each holds for.** S-1, S-4, S-5 and S-7 are about a file's text and hold whatever its kind. S-2, S-3 and S-6 are lines of a published file.
- **Answered with the Mac's measurements (2026-12-25, the plan's §6k):** S-5 and S-6 reach every string of a file, keys and values, in fields neither side knows too; a trailing comma is refused. The Mac holds all seven since `f14bc835c` (built and tested, not reviewed): of the 104 shared cases it answers 103 as the table does. **One known difference stays:** a file nested past 512 levels is refused by the Mac (its decoder's bound, which its scan holds too) and opened by the page. A shared line, both refuse past 512 levels, is proposed and NOT agreed.

