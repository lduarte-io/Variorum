# VX-24 — where this run's drops meet the drags run (VX-1361)

Her ruling R-24-7 added VX-118 to this run and asked that the drags run be told what this run touches before VX-118 is built. Told on 2026-12-24, before any of it was briefed; this file is what came back and what was agreed. The drags run took VX-118 off its own riders list on that reading.

## What the drags run's branch changes at the same sites

As its lead gave it on 2026-12-24, on `vx-1361-drags-and-doors` at `531395bd2`, none of it merged, and still able to move a little in its third batch's fixes and in review:

- `Features/Library/SidebarView.swift`: the `.onDrop(of: [.fileURL, .plainText])` is gone. The column's drop is a delegate, `Features/Import/PlainImportDrop.swift` (new), with a lit outline from `Core/Views/ImportDropOutline.swift` (new; the Bookcase's outline moved to that shared home). The sidebar's foot no longer carries the import's words.
- `Features/Import/ImportModel.swift`: `handleDrop(_:into:saying:)` hands each gesture's outcome once to its door, which says it on the status seam; `loadPlainText` now tells words from a file.
- `Features/Pool/BlocksAreaView.swift` and `SnippetsSurface.swift`: Snippets' two drops light and speak, through the same `handleDrop`.
- `Features/Shelf/ShelfView.swift`, `BookcaseStrip.swift`, `ShelfViewModel.swift`, and new `OnBoardDrop.swift`, `BookcaseDropLight.swift`, `NoteRowDrop.swift`: the Bookcase's lights; a file held over a book's row or a section header is handed to the board's own import.
- `Core/Views/NoteDragToken.swift` (new) and one line each in `LibraryCatalogView.swift` and `PoolPostsView.swift`: a note's row drags a declared type, so it no longer reaches any import door.
- **`Features/Import/DocumentImporter.swift` is not edited by the drags run, by a fence in its plan. It is this run's.**

What a drop DOES changes there in two places only; the rest is light, refusal and words:

1. A `.md` or `.txt` dropped from Finder on the sidebar or on Snippets becomes a plain note or snippet. Before, it imported nothing and said nothing. The read is `ImportModel.loadPlainText`, which is exactly where this run would send a file to `DocumentImporter` instead.
2. On the Bookcase a file over a row reaches the board's import, where before it was refused raw and then swallowed.

## What this run's drop batch will meet

- **The sidebar's light is decided by type** (`PlainImportDrop.types` and its rule: lit for `.md`, `.txt` and words, dark for a picture or a folder). The two new files need a place in that rule.
- **Its pins name every drop target and the types it takes on allow-lists that fail on an unlisted one** (`DragPayloadTests`, `SidebarImportDropTests`, `SnippetsDropTests`). A new type is an edit to those lists, never a loosening.
- **Its record says a Variorum document dropped on the sidebar becomes one plain note with its markers left in the text.** That is VX-118, and this run changes it.

## Agreed

- The drags run merges first, and this run's drop batch builds on it, touching only what a dropped FILE does once it is accepted. Its lighting and refusal rules stay as it leaves them.
- If this run's drop batch comes due before that merge, the two leads pick together: this run cuts from the drags run's branch at a named tip, or the drags run lands its first three batches as their own merge first.
- The drags run tells this run when its third batch is closed on its evidence, and again at its ready line.

## What follows for this run's batches

The working copy's doors split into two units, each with evidence of its own:

- **2a, the sheet and the menu door:** Export Working Copy… with its sheet; File ▸ Import… reading both new kinds through `DocumentImporter`. None of the drags run's files is edited.
- **2b, the drops (with VX-118):** the sidebar's and Snippets' file drops routed through the one importer, the two new kinds given their place in the light rule and on the pins' allow-lists, the Bookcase's file drop reading the new kinds. Built on the drags run's merge, or on a named tip of its branch.

## What its lead said on 2026-12-24 at 19:25

Its third batch has its whole hosted evidence and is not closed; its walks were set for that evening. `main` is merged into its branch through `6ad788f43`. Three things changed that day in `Features/Import/ImportModel.swift`, none in `DocumentImporter.swift` or `DocumentImportCopy.swift`:

1. The import's two raw-error arms say sentences (words only).
2. A drop's files and pieces of text go in as ONE batch, with one line and one undo entry; a piece of text that could not land beside something that did is named "dropped text" in the Skipped line (provisional there).
3. The sidebar's Open list and AI section rows no longer stand in front of the sidebar's import, so a file dropped on one reaches it.

**One finding it handed to this run, taken into batch 2b (PROVISIONAL until that batch is briefed):** the Bookcase's outline lights for ANY file, a picture included, and now over the rows and headers too, where the drop can only refuse it. The rule is `BookcaseImportDrop`'s, in `DocumentImporter.swift`, which is this run's file. It is against the rule that a drop outline lights only where the drop would act. Batch 2b traces it first: whether this run's own change to what the import door offers is its cause, and what the light can know of a file before the drop, since the two new kinds are told by their bytes and never by their names.
