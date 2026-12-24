# Variorum 1.7

Lanes in gatherings, a colour for each tag, all your wings in one Library, clearer tag deletes, more for connected AI tools, and fixes for Codex, the find bar in Takes and typing that could be missed.

## Fixed

- Codex could not connect to Variorum: its setup looked right, but it got no tools. Fixed.
- In Takes, typing right after ⌘F could put the letters into your note instead of the find field, or lose them. Fixed: what you type after ⌘F goes into the find field.
- The find bar in Takes could open with the keyboard somewhere else, so typing did nothing and Esc didn't close it. Fixed.
- Words typed in the last half-second before an undo, a lock, an archive, a delete or a seal could be missed, or saved as a "conflict" take. Fixed: your typing is saved first.
- With a take panel open in Write, ⌘K did nothing and there was no way to open History & Lineage. Fixed: the palette opens over the panel, and the panel has its own history button.
- In the margin grid, the text column jumped when a note's first takes appeared. Fixed: it glides.
- Coming back to Takes could show "Nothing here yet" for a moment on a note full of text. Fixed.
- A callout in Takes could show more than one emoji. Fixed: it shows one, as in Write.
- Turning takes into blocks made a block out of a take that held only spaces or line breaks. Fixed: such a take counts as empty.
- Undoing Move Take into a Block Below left a "block" row in the Trash. Fixed.
- In Lenses and Compare, a drag could show a drop line where nothing would move. Fixed.
- If two devices each made a tag with the same name before syncing, a gathering or book that used the other copy could stop matching. Fixed: from now on, everything that named either copy keeps working.
- A book whose wing was deleted could vanish from the Bookcase and refuse new tags. Fixed: it shows in Home.
- The Timeline's Entry date, Last touched and Major revision views listed notes from every wing. Fixed: they list the wing you are in.
- After a wing was renamed, the sidebar's Open list kept its old name. Fixed.
- Pressing "+ new note" inside a book could jump the page so the new note sat at the very top, and the page could flash before the note appeared. Fixed: the page stays still when the new note is already in view, and otherwise scrolls only as far as needed.
- Dragging a note or a chapter in a book could show its drop line in the wrong place, or show none. Fixed: one line shows where the drop will land, and nothing shows where a drop would do nothing.
- The list of matching tags under a tag field showed light-mode colours in dark mode, and on a book's card it could be cut off at the card's edge. Fixed.
- In a book's outline, changing which tags the book shows could make the row you were reading flash out of place for a moment. Fixed.
- A gathering's count on the Bookcase could lag one note behind after an AI client added a note to it. Fixed.
- An AI client's listing of a book showed the stored hand order instead of the order you see. Fixed.
- A new tag made in Settings ▸ Tags right after switching wings could land in a different wing from the one the list showed. Fixed.
- An idle Mac with a long wing name in the toolbar kept a processor core busy while the name scrolled. Fixed.
- The ring around the chosen palette in Settings showed in system blue instead of the app's accent. Fixed.
- When a book you had open was deleted from somewhere else, by sync or by an AI client, its page stayed behind, empty. Fixed: the page goes back to the Bookcase.

## New

- **Lanes in gatherings.** A gathering can carry an ordered set of lanes. Each lane is a rule, as simple as a single tag, and every note files under the first lane it matches. A weekly gathering can hold a lane for each day, with Tuesday's notes under tuesday. Lanes show everywhere the gathering reads. Drag a note to another lane, or use Move to Lane, and its tags follow; the app asks first if a move would take off a tag beyond the lanes' own. Each lane has its own "+" for a new note born in that lane. Make and reorder lanes in the gathering's settings, or when you make a new gathering from two or more tags.
- **A colour for each tag.** Pick one of twelve colours for a tag in Settings ▸ Tags, or any colour with the colour picker or a hex code. Every colour is adjusted to stay readable in light and dark. The colour shows on the tag's pills across the app and on tag names in book headings, the rule editor, a book's settings and the tag pickers, and it syncs.
- **All your wings in one Library.** With more than one wing, All wings, at the end of the wing menu's list of wings, shows every wing's notes in the Library, each row marked with its wing's colour. Search there covers every wing, and ⌘K's last row, "Search all wings for…", widens ⌘K the same way. Opening a note takes you to its wing, and Back returns you to All wings.
- **Starred across wings.** Starred can show this wing's stars or every wing's.
- **A Wings pane in Settings.** Put your wings in order (the order ⌘1–⌘9 follow) and give each a colour. Rename a wing, move everything in it to another wing, or delete it. Choose which wings take part in All wings and in Starred.
- **Deleting a tag says what goes with it.** The confirm lists the lanes that go, the gatherings that go to the Trash for 30 days, and the books that stop tagging or collecting. One Undo Delete Tag puts all of it back while the app stays open. What a deleted tag leaves behind says so, with a button beside it to remove or edit it. Delete Unused Tags no longer offers a tag that a lane, a rule or a book still names.

## For connected AI tools

- **Lanes and tags.** An AI client can create a gathering with lanes, change a gathering's lanes, move notes between lanes (a move that would take off a tag beyond the lane's own is refused the first time, naming the tag, and goes ahead only when the client asks again and says so), and rename a tag.
- **Splitting and joining blocks.** With Edit, an AI client can pull the start or end of a block out as its own block, move a passage into a new take, turn takes into blocks, and divide or merge blocks with each of the choices in the divide and merge sheets.
- **Books, shelves and wings.** With Edit, an AI client can set a word target on a note or a book and a book's note cap, pin a note to the top of a book, turn date-stamped entries on or off, put a book on a shelf, give one book its own copy of a note, put a note or a book back from the Trash, and restore a deleted chapter. With Write new on a book's wing, it can duplicate a book it can read. With Edit on a whole wing it can rename the wing and manage its shelves.
- Each change is a single undo named for the client. Deleting a tag stays yours: no AI tool can delete one.
