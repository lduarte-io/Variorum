# VX-1168 — ladder round 1 (opus-reviewer, cold)

Reviewer: a fresh `opus-reviewer` session (her ruling R-1168-4), `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `vx-1168`, one environment line naming the worktree and the stage rule, zero framing. Tree reviewed: `vx-1168-mcp-books-shelves-wings` at `63925c9cc` (code at `da324b6f7`). The review was read-only; this file is the orchestrator's repo-first copy of its final message (2026-12-03, ~22:30 MST), with the dispositions below each finding.

**Result: 0 BLOCKER · 0 MAJOR · 7 MINOR · 4 NIT.** No new BLOCKER or MAJOR, so no round 2 is earned (the ladder rule); the fixes below are this round's — a final round's fixes, checked by the orchestrator line by line. Scope check by the reviewer: nothing under `Sync/`, no custody or keychain code, no editor seam, no schema, no default's meaning changed — the round stays an `opus-reviewer` round.

## Findings and dispositions

**F1 [MINOR] · `Operations+MCPRestore.swift:234-236` (`retrashBook`) · a physically purged note wedges the undo of a book restore.** The guard `Container.fetchOne(db, key: postID)?.deletedAt == nil` passes for a row that no longer exists (`nil == nil`); `tombstoneNoteFamily` then throws `containerNotFound`, and `UndoStack.undoReporting` keeps a throwing entry on top, so every later ⌥⌘Z throws. Mechanism: a client's `restore_book` brings back B with N1, N2; she deletes N1, Delete-Nows it, the purge removes the row; her ⌥⌘Z on the client's entry throws. `revertImportedBook` and `retrashNote` use the right form. **Disposition: CONFIRMED — fix with a red-on-old pin** (the reviewer's pin: purge N1 through the purge road, undo; expected B and N2 back in the Trash on the original stamp, N1 skipped). Fix: `guard let note = try Container.fetchOne(db, key: postID), note.deletedAt == nil else { continue }`.

**F2 [MINOR] · the wire's put back revives a family member she Delete-Now'd** (`restoreNoteFamily` revives versions dead on the note's stamp; `restoreReadingRows` revives notes dead on the book's stamp; each voids the live purge intent; the book receipt counts it). `isTrashRow` refuses a Delete-Now'd thing named directly, not one reached through its family. This is ledger row 24's behaviour in her own Put back (Suspected 7e), which this run gives a client a second road to. **Disposition: HELD FOR HER — not fixed here.** Changing the shared bodies changes her Put back too, a product call. The row-24 ticket names both roads, with the reviewer's mechanism and pin; QUESTIONS gets the question (should a restore skip family members carrying a live purge intent, on every road?).

**F3 [MINOR] · `Operations+MCPRestore.swift:205-216` (`notesDeletedWithBook`) · the "which notes come back with a book" rule lives twice** — a hand copy of the join inside `restoreReadingRows`, on which the undo's re-delete set and her receipt's count depend. **Disposition: CONFIRMED — fix:** one shared query both sites call (`Queries.notesDeletedWithBook(db, readingID:, stamp:)` or the reviewer's equivalent), her `restoreReadingRows`' result unchanged (her suites unmodified as the proof).

**F4 [MINOR] · A-1168-14's unnamed consequence:** a client restores N on day 29, she writes in it for an hour, then ⌥⌘Z — the original stamp goes back (still inside the window), so her later work gets about one day of Trash recovery instead of 30. **Disposition: as ruled; to her bundle** beside A-1168-14's PROVISIONAL window fallback, so she rules it knowing this. No code.

**F5 [MINOR] · two postures for an undo that would remove a book made THE daily Journal since:** `restore_book`'s inverse refuses and keeps its entry (P-1168-B4-12); `duplicate_book`'s inverse (through `revertImportedBook`) deletes the duplicate anyway, stamping `'daily_deleted'` — as `create_book`'s and `create_gathering`'s undos already do. **Disposition: HELD FOR HER — a QUESTIONS entry** (one posture for client-named entries whose inverse removes a book: refuse and keep the entry, or delete), with a ticket for the class; this run's two postures stay as built until she rules.

**F6 [MINOR] · `Operations+MCPRestore.swift:5-9` · the header says the restore bodies run before the guard**, false for `restoreChapterForClient` and the live-id branches. **Disposition: CONFIRMED — fix the comment:** the dead-row road (`restoreFromTrash`) restores then decides; a chapter, and any live id, is decided first.

**F7 [MINOR] · `MCPWriteTools+HideOwned.swift:28-30` · the comment says every refused row logs the id the client sent (`book`)**; a refusal inside the act logs `gathering` through `land`'s catch. No R-825 leak (the same call had found the gathering readable). **Disposition: CONFIRMED — fix the comment** to what the code does (the behaviour stays).

**N1 [NIT] · `Operations+MCPBookSettings.swift:5-17`** — the header's list of wrapped doors leaves out Show or Hide Owned Notes. **Fix the comment.**

**N2 [NIT] · `MCPDuplicateBookStanding`** carries the guard's decided standing for `restore_note` and `restore_book` too. **Fix: rename to a neutral name (e.g. `MCPAuthorizedStanding`)** — the type is this run's own and VX-1166 has merged, so the no-rename rule no longer protects anything.

**N3 [NIT] · `MCPWriteTools+DuplicateBook.swift:142`** — the left-out Activity row is written with `try? log(…)`, so a failed write is silent, where VX-775's `land` reports a failed landed line to her through `onActivityLogFailure`. **Fix: route it through the same report** (a pin where the existing VX-775 harness allows; else recorded as unpinnable with the reason).

**N4 [NIT] · `MCPToolCatalog+Restore.swift:74-75`** — `restore_chapter`'s description says "Its notes are filed under it again: they never left the book." Only notes whose pointer still names the chapter come back under it. **Fix the description** (PROVISIONAL copy), and whatever `TutorialMCPChapterTests` reads from it.

## The reviewer's clean bill (summarized; the full text is in the orchestrator's session)

Every review focus (§8) checked and named solid: R-825 on every new path (two-store arms per tool and per refusal arm); the guard first inside each act's own transaction, the restores' dead road the deliberate exception with once grants spent inside and a refusal rolling back; no widening (owned and the journal trait are no fence legs; `copyable` leaves fenced members out; diverge refuses a fenced source in snapshot and guard; hide-owned decided on the wing in both); G-6 (no road writes `ai_private_at`, `sealed_at` or `owned`; the four name pins each with one exact-name exemption); one client-named entry per act, every wrapped door compare-and-set both ways; the restores' rollback pinned with no outbox row; the Trash predicate shared by key with the listing's SQL unchanged; P1 (each act ∝ one row, the book's members or the wing's shelves); the refusal sweep updated; all 17 new schemas closed with identifiers classified; her side's words and title-free twins; G-12's keys. Also: her suites over the extracted bodies 224 tests in 25 suites green (the reviewer's own run); the run's own suites (core 111 in 9; MCP 108 in 10, the two-store walk included) green; A-1168-13 sound; the original stamp cannot be purged before its re-delete is published (the janitor waits on `server_seq`); `JournalTraitOrder` matches her door; the Bookcase after a client's `delete_shelf` sound and pinned.

## Round 1 fixes — LIVE STATUS

The fix session (a fresh Opus implementer) applies the CONFIRMED fixes only — F1, F3, F6, F7, N1, N2, N3, N4 — one commit each, by pathspec, each pushed. F2, F4 and F5 are held for her and change no code here. Unverified claims are PENDING.

| Fix | State |
|---|---|
| F1 — a purged note no longer wedges a book restore's undo (`retrashBook`'s guard) | DONE (pin c8b167b3d RED; fix in the commit that flips this row) — the pin `MCPRestoreBookActsTests.aReturnedNoteSincePurgedIsSkippedAndTheUndoLands` (restore with both notes; she deletes one, Delete Now, `LocalPurge` sweeps the row away; ⌥⌘Z) RED on the pre-fix tree: `Caught error: .containerNotFound(id: …0006)` thrown out of the undo, the entry left on top. The fix: `guard let note = try Container.fetchOne(db, key: postID), note.deletedAt == nil else { continue }`, its doc line saying a purged note stays as it is. Green: the pin, and `MCPRestoreBookActsTests` + `MCPRestoreChapterActsTests` 22 tests in 2 suites |
| F3 — one shared "notes deleted with this book" query | NOT-STARTED — `Queries.notesDeletedWithBook(db, readingID:, stamp:)` called by `restoreReadingRows` and the wire's restore; one pin that the undo's re-delete set equals the set her body revived |
| F6 — `Operations+MCPRestore.swift`'s header | NOT-STARTED — comment only |
| F7 — `MCPWriteTools+HideOwned.swift`'s logging comment | NOT-STARTED — comment only |
| N1 — `Operations+MCPBookSettings.swift`'s header names Show or Hide Owned Notes | NOT-STARTED — comment only |
| N2 — `MCPDuplicateBookStanding` renamed `MCPAuthorizedStanding` | NOT-STARTED |
| N3 — the left-out Activity row's failure reaches her (`onActivityLogFailure`) | NOT-STARTED — pin in `MCPActivityLogFailureServerTests` if the VX-775 harness reaches it |
| N4 — `restore_chapter`'s description says which notes come back under the chapter | NOT-STARTED — PROVISIONAL copy |
| Verification | PENDING — `swift build`; the touched suites; her restore, Journal put-back, section, Trash and duplicate suites unmodified; the whole MCP module; `build-for-testing` into `DerivedData/vx1168-r1` |
