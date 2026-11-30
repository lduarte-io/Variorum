# Variorum 1.7

Lanes in gatherings, a colour for each tag, and AI tools for organizing gatherings.

## Fixed

- Changing which tags a book shows could scroll the page in a book's List, and in the outline the row you were reading could flash out of place for a moment. Fixed: the page keeps still in both.
- A gathering's count on the Bookcase could lag one note behind after an AI client added a note to it. Fixed: the count moves with the add.
- An AI client's listing of a book showed the stored hand order instead of the order you see. Fixed: it lists the book's own order, pinned notes and chapters included.
- A book whose wing was deleted refused new outflow tags. Fixed.

## New

- **Lanes in gatherings.** A gathering can carry an ordered set of lanes — each one a rule, as simple as a single tag — and every note files under the first lane it matches. A weekly gathering can hold a lane for each day, with Tuesday's notes under tuesday. Lanes show everywhere the gathering reads. Drag a note to another lane, or use Move to Lane, and its tags follow — the app asks first if a move would take off a tag beyond the lanes' own. Each lane has its own "+" for a new note born in that lane. Make lanes in the gathering's settings — one by one, or a lane for each tag under a family.
- **A colour for each tag.** Pick a colour per tag in Settings ▸ Tags. The colour shows on the tag's pills across the app, and it syncs.
- **AI tools for lanes and tags.** A connected AI client can create a gathering with lanes, change a gathering's lanes, move notes between lanes — asking by refusal before it removes a tag beyond the lane's own — and rename a tag. Each change is a single undo named for the client. The notes it lists now come in your order.
