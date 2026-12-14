# VX-1323 — BATCH 3: the two doors (a fresh `opus-implementer`)

**You build:** the confirm that lists what her delete will remove, on the Mac's two delete doors and on the phone, each handing the confirmed plan to the delete (R-1186-1, R-1186-7). Member: VX-1326, its doors half. Batch 2 built the read and the act; you connect the doors and write the words.

**Read first, in this order:** `notes/plans/vx-1323-execution-plan.md` sections 2, 5 (ENVIRONMENT TRAPS, binding) and 6, and its BATCH 1 and BATCH 2 RECORDs (the reads and the act as built) · `notes/plans/vx-1323/design.md` whole, with care for sections 4, 5 and 11 · `notes/plans/vx-1186/design-sitting.md`: R-1186-1, R-1186-4 and R-1186-7 in the SITTING RECORD, each with the option as she read it (the phone's example sentence there is an illustration, not ruled wording) · SurfaceContracts, The app: the sidebar bullet (Settings ▸ Tags), the phone's Settings, the confirmation-consistency principle, and "Messages carry a kind on the one status seam" · `notes/OperationContracts.md` in full · `notes/SessionResiliencyProtocol.md`, the implementer's protocol.

## What is fixed

- **One confirm, one plan.** A door reads `Queries.tagDeletionPlan` when she asks to delete, draws its confirm from THAT value, and passes THAT value to `deleteTag(_:removing:)`. It never reads the plan a second time between the confirm and the act: the operation does that, and removes only what is in both (design D-4).
- **With nothing beside the tag to remove, both confirms read exactly as today**, byte for byte, and today's copy pins pass unmodified.
- **The words live once**, in `App/Variorum/Shared/TagDeletionCopy.swift` (`TagDeletion`), pure and pinned: the Mac's full form and the phone's shorter form are two functions over the same plan, never two copies of one sentence.
- **The confirm says what goes and whom it stops; it does not list what keeps working.** In order: today's consequence sentence (its sub-tag arm unchanged); the lanes that go, by gathering; the gatherings that go to the Trash (an archived one marked); the books whose new notes will no longer be tagged with it; the books that keep their notes and stop collecting (R-1186-4: the confirm names the book); then the road back, which says that one Undo Delete Tag puts all of it back while the app stays open. Long lists take the shape the sweep sheet used: two by name, more by count.
- **The phone says the same in shorter words** (R-1186-7), though it names lanes it has no screen for.
- **Every sentence is PROVISIONAL**: plain, sentence case, no clever framing; each entered as built, with its place, in the design's section 11 in the commit that adds it.

## The pieces, each its own commit, pushed

1. **The shared words**: `TagDeletion`'s full and short consequence over a plan, with a pure pin for every arm (nothing; one lane; two lanes in one gathering; lanes in several gatherings; many; one gathering; several; an archived gathering; a tagging list; a stopping book; several kinds at once; the sub-tag arm with each). `DeadVocabularyTests` and the wording sweeps stay green.
2. **The Mac's doors** (`Features/Settings/AppSettingsView.swift`, `Features/Tags/TagsViewModel.swift`): the trash door and the context row both read the plan through the session's reader before the ONE confirm is presented, hold it with the delete target, and pass it on Delete. The read is off the main thread (P2); a plan that cannot be read speaks the pane's refusal line and presents nothing. View-model pins: the plan shown is the plan passed; a cancelled confirm reads and writes nothing more.
3. **What the act says afterwards.** Trace what a tag delete says in the pane today (the sweep has a line, `sweepLine`). Where the act removed something beside the tag, the pane says what it actually did, from the operation's own answer, in the pane's existing idiom (PROVISIONAL; if the pane's idiom cannot carry it, propose the alternative in your record and build the plainest one). Where the act did less than the confirm listed, the line says what was done, never what was confirmed.
4. **The phone's door** (`VariorumMobile/Features/Shell/MobileTagManager.swift`): the same read before its confirm, the shorter words, the plan passed. Its undo door is where it is today; you add none. Pins in the phone's own suite.
5. **The orchestrator's walk script**: in your record, the exact steps for a hands-on walk in the Debug app on the dev store, in both voices: make a tag, a lane on it, a gathering on it, a book that collects by it and a book that tags its new notes with it; delete the tag from each of the two Mac doors (one each, with an undo between); read the confirm; check the lane gone, the gathering in the Trash, the tagging list trimmed, the book's rule untouched; ⌥⌘Z; check all of it back. And batch 1's sweep: a tag named only by a lane is not offered by Delete Unused Tags. You run no walk helper yourself.
6. **`xcodebuild build-for-testing`** for the Mac scheme and the phone scheme; the hosted suites OWED, as a zsh array of type names per scheme, the vocabulary pins among them.

## Not yours

The leftover's faces and every sentence a leftover says (batch 4); the AI door (batch 5); the operation and its undo (batch 2: a defect you find there is reported with its traced mechanism, fixed only if it blocks you, with its own pin); canon files (the closeout's). No new door, no new capability: Delete Tag… is the registry's existing act on both platforms.

## Your record

A section "BATCH 3 RECORD" appended to the END of `notes/plans/vx-1323-execution-plan.md` section 8: LIVE STATUS from your first commit, each piece's commit, each pin, every PROVISIONAL call (`P-1323-B3-<k>`) with its alternatives, the walk script, the hosted suites OWED, your self-assessment, and for the closeout the contract line as you would state it for SurfaceContracts' Settings ▸ Tags bullet (a draft only).
