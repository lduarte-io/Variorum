//
//  Capability.swift
//  Variorum (Mac)
//
//  The capability model (P-1): every user-facing act
//  the interaction layer routes is declared EXACTLY ONCE (verb, scope,
//  doors, per-context availability, Takes access per R118). Surfaces render
//  their doors FROM these declarations; gating is data, never per-view
//  if-statements. The declarations themselves live in
//  `CapabilityRegistry.swift`; this file is the pure model plus the routed
//  command vocabulary.
//
//  Pure Swift (no AppKit/SwiftUI): the registry walk test evaluates
//  availability over synthesized contexts without mounting anything.
//

import Foundation

// MARK: - The routed command vocabulary

/// The take lifecycle's keyboard family (R73), routed through
/// `CommandRouter`: registered handlers, and an unhandled command SPEAKS —
/// never a broadcast that drops silently where no listener is mounted.
nonisolated enum TakesCommand: String, Sendable {
    case toggleFan      // ⌘⇧T — open/close takes at the block you're in
    case closeAll       // ⎋ / menu — back to the plain page
    case branch         // ⌘T — new take (branch from shown)
    case blank          // ⌥⌘T — new blank take (never chooses — R90)
    case blankChoose    // ⇧⌥⌘T — the power variant: blank AND chosen
    case choose         // ⌘⏎ — choose the take you're in
    case stepPrev       // ⌃⌘← — previous take (ring / column pick)
    case stepNext       // ⌃⌘→ — next take
    case archive        // ⌘⇧A — archive the take you're in
    case saveLens       // ⌘⇧L — save current choices as a lens
}

/// The structural verbs, registry-side. The Editor feature maps these onto
/// its `StructuralGesturePlanner.Command` — the registry never imports the
/// planner (layering: features consume the shared layer, never the
/// reverse).
nonisolated enum StructuralAct: String, Sendable, CaseIterable {
    case divide, extract, makeBlock, merge
    /// **The two DELIBERATE ceremony doors.** The fanned defaults run without
    /// a ceremony (AppSpec §9's presets — keep-on-top for divide); the
    /// ceremonies survive as summoned options with a keybind of their own
    /// ("never only a buried menu item"). They are their own ACTS rather than
    /// a flag on the two above: each carries its own key, its own verb and its
    /// own honest refusal, and a mode hidden inside another act's
    /// implementation is exactly what P-1 forbids. Both plan through their
    /// twin's planner command — the plan SHAPE is identical and only the
    /// execution differs.
    case divideWithCeremony, mergeWithCeremony
}

/// The callout frame's edits (A13(a) — callouts in Takes, Compare and
/// Lenses, plus a shortcut). One payload, so
/// every surface's door applies the SAME transform to the stored frame
/// (`CalloutEditRule`) rather than each re-deriving read-modify-write
/// semantics. `.toggle` is the shortcut's single act — a frame is one
/// thing you either have or don't, so ⌥⌘C is honest as a toggle where a
/// colour submenu could never be a key.
nonisolated enum CalloutEdit: Equatable, Sendable {
    /// Set the frame to this palette-token name; `nil` REMOVES the frame.
    case color(String?)
    /// Set (or, with `nil`, clear) the emoji, keeping the colour — minting
    /// the default colour when the block has no frame yet.
    case emoji(String?)
    /// Frame it if it is plain, un-frame it if it is a callout.
    case toggle
}

/// The in-post FIND family (L6). Registry-side, in the app's own vocabulary:
/// the Editor feature maps these onto `NSTextFinder.Action`, and the registry
/// never imports AppKit — the `StructuralAct` →
/// `StructuralGesturePlanner.Command` layering, same reason (features consume
/// the shared layer, never the reverse).
///
/// Deliberately distinct from `findAnything` (⌘K, the palette): that searches
/// the whole LIBRARY — titles, names and body passages; this searches the TEXT
/// of the post you are in, over its chosen takes. The takes-aware REPLACE is
/// `replaceAllInEveryTake` below.
nonisolated enum FindAction: String, Sendable, CaseIterable {
    case show          // ⌘F — the find bar
    case showReplace   // ⌥⌘F — the find bar with its replace field
    case next          // ⌘G
    case previous      // ⇧⌘G
    case useSelection  // ⌘E — search for what's selected
    /// The takes-aware half — deliberately a SCOPE EXTENSION of
    /// the shipped bar rather than a second find surface: it takes the find
    /// bar's own two strings and its own matches, and carries each one into
    /// every OTHER live take of the blocks the matches touch — the
    /// Delete-in-Every-Take apply-and-report shape, one act over.
    case replaceAllInEveryTake
}

/// Everything the menu bar / palette / bars route to "whichever post
/// surface is mounted". One channel, exhaustively typed — a surface handler
/// switches over this and the compiler keeps the four handlers complete.
nonisolated enum RoutedCommand: Equatable, Sendable {
    case find(FindAction)  // QoL batch 3 (L6)
    case takes(TakesCommand)
    case structural(StructuralAct)
    case deleteInEveryTake
    case commit          // ⌘S — commit the focused/caret take
    case addBlockAtEnd   // D3's third leg: a new block at the post's end
    case insertBlockBelow  // 13b 4D (N28/S4-13): a new block BELOW the caret/focused block
    case deleteBlock     // 13c 1B (A8): delete the caret/focused block
    /// Set the caret/focused block ASIDE, kept — the third verb beside
    /// delete (30 days) and move-to-scraps.
    case archiveBlock
    case toggleSeal
    case comments        // ⌘⇧' — the target block's comments panel
    case callout(CalloutEdit)  // 13c R2-2 (A13(a)): the target block's frame
    case pageFan(Int)    // ⌥⌘←/→ — page the focused block's take cards
    case copyAllTakes    // 13e E6 (A21): the target block's whole fan → the clipboard
    case takeToBlockBelow  // 13e E5 (A20): the take you're in becomes the block below
    case takesToBlocks     // 13e E6b (A21/A45): every other take becomes its own block
    /// The released original behind the caret/focused block. Routed because
    /// the ⌘K row has no target in hand — the surface names the block it is
    /// standing in, exactly as `.deleteBlock` does, and speaks the honest note
    /// where the block has no original (P-2). It opens the block's History
    /// pane at its came-from region, which shows ALL of a merge's originals.
    case showOriginBlock
    /// The caret/focused
    /// block's **History pane**. Routed for `.showOriginBlock`'s reason
    /// exactly — the bar's door and the ⌘K row both have to ask whichever
    /// surface is mounted which block she is standing in.
    case showBlockHistory
    /// The note's **VERSIONS**.
    /// Routed for the same reason its two neighbours are: a bar door and a ⌘K
    /// row both have to ask whichever surface is mounted which note it is
    /// showing, and the panel lives in the post detail's inspector.
    case showNoteVersions
    /// …and **⌘⇧S**, the save door. Routed rather than acted directly so the
    /// note it saves is always the one on screen — the same address ⌘S uses
    /// one grain down (the pairing IS the teaching: this take's moment ·
    /// this note's moment).
    case saveNoteVersion
    /// …and the note's TRAY, routed. Its NAMED door is the masthead icon,
    /// which needs no routing; this is the ⌘K row, and it is what gives a
    /// book spread's inline note a way in at all — that pane mounts an editor
    /// with no post detail around it, so it has no masthead to carry the icon.
    case showNoteTray
    /// File ▸ Export Block as Markdown…, asked of a surface that names its
    /// own block (Write's take panel). Unclaimed, the door exports the block
    /// under the caret (`ShellActions.exportCaretBlock`).
    case exportBlock
    /// ⌃⌘↑ (−1) / ⌃⌘↓ (+1) — the caret to the previous or next block. Unclaimed,
    /// the door moves the caret it names (`ShellActions.jumpToAdjacentBlock`).
    case adjacentBlock(Int)
}

// MARK: - Choreography intents (the ONE mode-switch choreography's payloads)

/// A fire-and-DO landing in Write (move-and-execute, R115/R118): where the
/// caret/selection lands, and what runs once the editor is live. One-shot —
/// parked on the `CommandRouter`, consumed by the arriving editor's first
/// render. Cross-mode text safety rides the per-post AutosaveCoordinator
/// (Stage 1a): the leaving surface's pending text and the arriving
/// surface's flushes serialize on one instance.
///
/// Staleness discipline: the intent is
/// STAMPED with its post and valid for exactly the round that parked it —
/// the parker clears it when the mode switch refuses (`requestMode` false),
/// the router clears it when the detail changes post or unmounts, and the
/// consuming editor takes it ONLY for its own post. This is the machinery
/// that can run a structural gesture without a user gesture at the moment
/// of execution — it must never fire from a stale parking.
nonisolated struct WriteIntent: Equatable, Sendable {
    enum FollowUp: Equatable, Sendable {
        case structural(StructuralAct)
        case deleteInEveryTake
    }

    /// The post the intent was parked FOR — the consumption gate: an
    /// editor consumes only an intent stamped with its own post.
    var postID: String
    /// The block to land in (nil ⇒ use `caretAtDocumentEnd` / start).
    var blockID: String?
    /// UTF-16 offset within the block (clamped on landing).
    var offsetInBlock: Int = 0
    /// A carried selection's length (0 = caret only).
    var selectionLength: Int = 0
    /// Land at the document's end (the add-block-at-end landing in Write).
    var caretAtDocumentEnd = false
    /// What runs after the caret lands — the "and-execute" half. The
    /// follow-up plans against the REAL landed selection, so its refusal
    /// (if any) is the operation's own, spoken — never a lecture.
    var followUp: FollowUp?
}

/// A fire-and-DO landing in Takes (e.g. Lenses' ⌘⇧T: blooms live in Takes —
/// so GO there and bloom, visibly). Same staleness discipline as
/// `WriteIntent` (post-stamped, one round): a stale landing consumed by an
/// unrelated board would bloom a foreign block AND eat that board's
/// landing focus.
nonisolated enum TakesLanding: Equatable, Sendable {
    case bloom(postID: String, blockID: String)

    var postID: String {
        switch self {
        case .bloom(let postID, _): postID
        }
    }
}

/// **A Lenses-board landing** (`show_in_app`'s lens target and a receipt's
/// "Open ›" on a saved lens): show THIS saved lens on the arriving (or
/// mounted) Lenses board — its column if one shows it, else a new column
/// (the "+ Column → lens" door), else, with the board's four columns full,
/// the LAST column swapped for it (R83's replace-in-place door —
/// PROVISIONAL). Post-stamped and one round, `TakesLanding`'s discipline.
nonisolated struct LensLanding: Equatable, Sendable {
    let postID: String
    let lensID: String
}

// MARK: - Availability context

/// The pure context availability rules read. Assembled by `CommandRouter`
/// from its registrations; synthesized freely by tests.
nonisolated struct CapabilityContext: Equatable, Sendable {
    /// The mounted post detail's mode (nil = no post open in the detail —
    /// shelf, library, book view, pool, …).
    var mode: PostMode? = nil
    /// A full-document Write editor is attached somewhere (the detail
    /// editor, the book view's inline editor, or a pool's scraps editor) —
    /// structural gestures can act directly.
    var writeEditorAttached = false
    /// The attached Write editor owns ITS OWN scroll view — i.e. it is the
    /// post detail's full-document editor, not the book/spread/pool inline
    /// one.
    ///
    /// Why this is a separate fact from `writeEditorAttached` and not a
    /// refinement of it: the inline editors have no scroll view of their own,
    /// but they are mounted INSIDE SwiftUI `ScrollView`s, which are
    /// `NSScrollView`-backed and conform to `NSTextFinderBarContainer` — so
    /// "there is no find bar there" is something that has to be ENFORCED, not
    /// assumed. Without this field the find doors would render enabled over a
    /// book page and either do nothing or mount a bar above every post on the
    /// spread (the enabled-into-nil class the registry exists to kill).
    ///
    /// The shape and the reason of `takesBoardAttached`: enablement must
    /// track the surface that actually acts, never the container around it.
    var writeEditorOwnsScrollView = false
    /// A TAKES BOARD is mounted somewhere. Inside a post detail
    /// `mode == .takes` already says this; the BOOK SPREAD's takes page
    /// mounts the same board with no detail around it, so the board reports
    /// its own attachment — the `writeEditorAttached` shape, for the other
    /// editable surface kind. Without it the take family would be greyed out
    /// over a mounted, fully working board: a new editable surface joins the
    /// availability AND registers a handler.
    var takesBoardAttached = false
    /// READ's `edit` face is on screen (R-cor-7): the one tab named Read
    /// hosts an EDITABLE index surface
    /// behind its in-place `edit · read` switch, and a read-only page behind
    /// the other. The mode alone cannot say which face shows, so the host
    /// reports the editable one exactly as a takes board reports its
    /// attachment — and the editing families are honestly available in
    /// `edit` and honestly grey in `read` (the enabled-into-nil class the
    /// registry exists to kill, from both sides).
    var readEditAttached = false
    /// **Write's take panel is up, in any window** (VX-154). The
    /// panel is a sheet over Write showing ONE block's takes; while it is up,
    /// the verbs that cut, join or add blocks where she writes cannot act from
    /// it — their results land on blocks the panel never shows — so they are
    /// grey by this fact rather than live doors that fall through to Write's
    /// caret beneath the sheet. Reported by the panel itself, the takes
    /// board's attachment shape; why any window counts is
    /// `CommandRouter.writeTakesPanelAttached`'s.
    var writeTakesPanelAttached = false
    /// A connected AI client's write landed this session and has somewhere
    /// to show — "Show the AI's Last Change" acts.
    var aiLastChangeAvailable = false
    /// The structural undo stack has an entry.
    var undoAvailable = false
    /// The structural REDO stack has an entry (A10).
    var redoAvailable = false
    /// How many notes the window has OPEN. The
    /// `undoAvailable` shape: an app-scope act gated on a stack, not on a
    /// mode. Zero ⇒ the Open Notes menu is honestly grey, because ⌘⇧1 with
    /// nothing open can only ever be a dead key.
    var openNoteCount = 0
    /// The active pane has somewhere to go back to.
    var canNavigateBack = false
    /// …and somewhere to go forward to.
    var canNavigateForward = false
    /// How many panes the window shows. >1 ⇒ a split exists, which is exactly
    /// when Close Split can act.
    var paneCount = 1
    /// There is a note the split could put beside the current one — the
    /// most recently opened note no pane shows. False ⇒ Open Beside is
    /// honestly grey rather than a menu item that can only refuse.
    var canOpenBeside = false
    /// The focused pane is showing a NOTE or a BOOK — i.e. a thing a star
    /// can point at. The shelf, the library, the pool
    /// and the recovery surface are places, so ⌘K's Toggle Star is honestly
    /// grey there. Only the ⌘K door reads this: the ROW doors carry their
    /// own target and apply the per-target condition themselves (the
    /// `.diffAgainstChosen` / `.showOriginBlock` split, P-2).
    var canStarCurrent = false
    /// The pane's note is in at least one book — i.e. the ascent has
    /// somewhere to go. The `canStarCurrent` family (a fact about what the
    /// pane is SHOWING, never a stack depth): the bar renders the book icon
    /// GREY with a tooltip on a bookless note (QUESTIONS #55(b)/(g)), which
    /// is exactly what `.unavailable` means in this registry.
    var canAscendToBook = false
    /// **The focused pane is showing a NOTE** (VX-287) — a
    /// `.post`, the kind the Open list tracks — i.e. Close Note (⌘⇧W) has a
    /// note to close. The `canStarCurrent` family: a fact about what the
    /// pane is SHOWING. A book, a place or a scraps container is not a note
    /// the Open list holds, so the key is honestly grey there.
    var focusedPaneShowsNote = false
    /// **The focused pane is showing a BOOK** (VX-570) — a
    /// `.reading`, in any book mode — i.e. ⌥⌘N "New Note in This Book" has a
    /// book to mint into. The `focusedPaneShowsNote` family: a fact about what
    /// the KEY window's focused pane is SHOWING. A note open in its own pane
    /// is not a book context (C-570-1 — which of its books would it mean?).
    var focusedPaneShowsBook = false
    /// **The KEY window's kind**; nil while no window has registered. The
    /// sidebar toggle's gate — only a FULL window has a sidebar — as registry
    /// data the walk can see (P-1: gating is data, never per-view
    /// if-statements). The `paneCount` family: a fact about the window she is
    /// in, wired by the shell to the window registry through
    /// `CommandRouter.windowKind`.
    var windowKind: WindowRegistry.Kind? = nil
    /// **How many wings the library has** (Home
    /// included). ⌘L's gate: with ONE wing the switcher can only close, so
    /// "Switch Wing…" is honestly grey (P-2) — the `openNoteCount` family, a
    /// fact about the library, wired through `WingState`.
    var wingCount = 1
    /// **The mounted detail's note has at least one saved
    /// version** (the detail's held `observeLatestNoteVersion`, through
    /// `CommandRouter.activeNoteLatestVersionID`). "Compare with Latest
    /// Version"'s gate: with no moment it could only refuse, so it is not a
    /// live door (P-2).
    var noteHasSavedVersion = false
    /// **VX-587 — the mounted detail's note has an entry date** (a valid day
    /// key — `EntryDateShift.doorShows`), through the router's
    /// `activeNoteEntryDate`, reported by the detail's held header
    /// observation. "Shift date a day earlier"'s gate for its ROUTED doors
    /// (⌘K, the menu bar): with no date it could only refuse (P-2). The
    /// `note ▾` rows carry their own note and read its date directly.
    var noteHasEntryDate = false
}

// MARK: - The capability declaration

nonisolated struct Capability: Identifiable, Sendable {
    enum Scope: Sendable { case block, take, post, book, app }

    /// Where the act's doors are rendered. The registry walk asserts every
    /// declared door is rendered by its surface and every rendered door is
    /// declared.
    ///
    /// `.surface`: rendered INLINE on a board/panel
    /// surface — an act whose target is pointed at directly (an archived
    /// take's own card) rather than routed by context. Surfaces that render
    /// surface-doored acts declare them in a `surfaceCapabilities` static,
    /// and the walk asserts declared ⇔ rendered exactly like the four
    /// routed door tables.
    enum Door: Sendable, Hashable, CaseIterable {
        case menuBar, contextMenu, bottomBar, palette, surface
        /// The MENU-BAR EXTRA — the status-item door that reaches her
        /// whatever app is frontmost. Deliberately distinct from `.menuBar`,
        /// which is the
        /// app's own menu bar and only exists while Variorum is
        /// frontmost; the walk asserts declared ⇔ rendered for this one
        /// too, so a second row appearing in the extra later cannot go
        /// undeclared.
        case menuBarExtra
        /// The SYSTEM HOT KEY — a chord the system hands us
        /// while any app is frontmost (`RegisterEventHotKey`). Its own case
        /// for the `.menuBarExtra` reason, one step further out: `.menuBar`
        /// exists only while Variorum is frontmost, the extra exists
        /// whatever is frontmost but must be clicked, and this one needs
        /// neither. The walk asserts declared ⇔ registered
        /// (`GlobalHotKeyCenter.registered`), so a chord asked of the system
        /// can never go undeclared — and a declared one can never go
        /// unregistered, which would be a key she reads about and presses to
        /// no effect.
        case systemHotKey
    }

    /// R118 — TAKES PARITY, part of the declaration: how the Takes surface
    /// reaches an EDITING capability. `native` = acts right there;
    /// `moveAndExecute` = the one mode-switch choreography performs it.
    /// Write is never the privileged surface.
    enum TakesAccess: Sendable { case native, moveAndExecute }

    enum Availability: Equatable, Sendable {
        /// Acts in this context (natively).
        case act
        /// Acts via the fire-and-DO choreography, landing in this mode.
        case actElsewhere(PostMode)
        /// Genuinely inapplicable here — the door disables (grey), it is
        /// never rendered enabled-but-void.
        case unavailable
    }

    let id: CapabilityID
    /// The act in the app's own vocabulary (menu titles, palette rows).
    let verb: String
    let scope: Scope
    let doors: Set<Door>
    /// Display shortcut ("⌘⇧D") — nil for unshortcut acts. The SwiftUI key
    /// wiring lives with the menu (`EditorCommands.keyEquivalent`); the
    /// walk asserts every shortcut label has a key mapping.
    let shortcutLabel: String?
    /// R118 parity — non-nil for every editing capability.
    let takesAccess: TakesAccess?
    /// What invoking answers where nothing can act (honest, ops-shaped
    /// copy — the router speaks this for an unhandled dispatch).
    let unavailableNote: String
    let availability: @Sendable (CapabilityContext) -> Availability
    /// The SYSTEM chord — the one a `.systemHotKey`-doored act
    /// wears while any app is frontmost ("⌃⌥⌘N").
    ///
    /// Separate from `shortcutLabel` because they are separate keys reaching
    /// separate mechanisms: `shortcutLabel` is the in-app chord SwiftUI wires
    /// (⌘⇧N for the quick note), this is the chord Carbon registers with the
    /// system, and an act can honestly wear both. It is the ONE source for
    /// the system registration — `GlobalHotKeyChord` parses it into the pair
    /// `RegisterEventHotKey` takes — so the words in the helper and the keys
    /// the system grabs cannot drift.
    ///
    /// `var` with a default, deliberately: a `let` with a default is omitted
    /// from the memberwise initializer entirely, and the point of the default
    /// is that the many declarations that own no system chord say nothing.
    var systemShortcutLabel: String? = nil
    /// **A second key for the same act** (VX-560),
    /// reached by its own door rather than a menu key equivalent ("⌘←" on
    /// Back — `BrowserNavKeyMonitor`, live only while no text holds the
    /// keyboard). The MENU keeps showing `shortcutLabel`; this is the
    /// registry's record of the alternate, and the helper (⌘/) shows it.
    /// VX-563: also the record of a key that is an act's ONLY key because a
    /// menu key equivalent would steal it from every text view — ⌘↑ / ⌘↓ on
    /// Previous / Next Note in This Book (`BookNoteStepKeyMonitor`), whose
    /// `shortcutLabel` is nil (no menu item).
    var alternateShortcutLabel: String? = nil

    /// **A door's label with its DECLARED chord appended** — "Copy All Takes
    /// (⌘⇧C)" — and the ONE formatter that composes the two, so a key she
    /// re-picks moves in the registry alone.
    ///
    /// The declaration is the source, so a re-picked chord (⌥⌘⏎ / ⇧⌥⌘⏎ are
    /// hers to re-pick — AR-1(e)) visits one home rather than the registry,
    /// the menu row and the helper list separately; `TakeCardMenuCopy`'s pin
    /// is the guard.
    ///
    /// `title` overrides the verb where a door speaks in its own words (the
    /// card's "＋ New take — branch of this one" is a sentence, not a menu
    /// verb); an unshortcut act renders its words unchanged.
    func menuTitle(_ title: String? = nil) -> String {
        let base = title ?? verb
        guard let shortcutLabel else { return base }
        return "\(base) (\(shortcutLabel))"
    }
}

/// Every routed act's identity, declared once in `CapabilityRegistry`.
///
/// **One act, one declaration.** Doors that differ in their words, key,
/// enablement, refusal or confirm are SEPARATE declarations, never a mode on
/// one act — one declaration could not say that (P-1). A family of ordinal
/// keys wired per index by the menu is ONE declaration (`switchMode`,
/// `openNote`). An act whose target is the thing she points at — a card, a
/// row, a column, the pane she is looking at — is a `.surface` act, never a
/// routed context command that would have to guess which one she meant.
nonisolated enum CapabilityID: String, CaseIterable, Sendable {
    // Structural (block scope)
    case divide, extract, makeBlock, merge, deleteInEveryTake, addBlockAtEnd
    // The two ceremony doors (the Block menu, the block context menu and ⌘K),
    // on ⌥⌘⇧D / ⌥⌘⇧M — the plain chord plus ⌥, the "deliberate variant"
    // modifier the ⌥⌘Z family wears.
    case divideWithCeremony, mergeWithCeremony
    case insertBlockBelow  // 13b 4D (N28's second half; S4-13: native in BOTH editors)
    case deleteBlock       // 13c 1B (A8): the delete door where she writes
    // Block ARCHIVE — kept forever in this note's tray, no clock; two
    // summoned doors: the Block menu and the block's own context menu.
    case archiveBlock
    // The take family (take scope)
    case showTakes, newTake, blankTake, blankTakeAsChosen, chooseTake
    case previousTake, nextTake, archiveTake, saveChoicesAsLens, closeAllTakes
    case pageFanBack, pageFanForward
    case divergeHere, diffAgainstChosen
    // The lineage door back to a RELEASED original (block scope, rendered
    // only where one exists — P-2).
    case showOriginBlock
    // The per-note TRAY — what this note has deleted, and what a divide/merge
    // preserved whole (post scope; two doors, one act).
    case showNoteTray
    // THE BLOCK HISTORY PANE: its door sits in the bottom chrome beside
    // Commit — history is commit's natural pair.
    case showBlockHistory
    // THE COMMITS FACE's own acts (VX-801) — `.surface` acts on the moment
    // the pane shows.
    case restoreCommit, bringBackCommitAsTake, compareCommits, renameCommit
    // THE LINEAGE FACE (VX-801): its door (block ▾'s Lineage row on both
    // bars, "lineage ›" on the Commits face) and its member header's
    // `.surface` acts — Put back · Bring back as take · Compare with now,
    // and a cross-wing node named with its wing, go-to only.
    case showBlockLineage
    case putBackLineageBlock, bringBackLineageAsTake, compareLineageWithNow, goToLineageWing
    // THE WHOLE-NOTE VERSIONS DOOR: a saved moment is an archived copy of the
    // note made at a point in time. Two acts, post scope: saving a moment
    // (⌘⇧S) and opening the listing of them.
    case saveNoteVersion
    case showNoteVersions
    // The newest saved moment seated beside the live note in Compare, in one
    // press (R-440-1).
    case compareWithLatestVersion
    // DUPLICATE A NOTE (VX-372): the copy WEARS the note's tags, applied so
    // books that collect a tag hear it (`Operations.DuplicateTags.applied`),
    // or wears none — two acts.
    case duplicateNoteWithTags
    case duplicateNoteWithoutTags
    // DELETE NOTE — the note she is standing in, or a row's: ONE act, four
    // renderers (both bottom bars' `note ▾` menus and the two note-row
    // lists).
    case deleteNote
    // …and its bulk twin, over the Library's ⌘-click selection — its own
    // door on its own surface with its own enablement (a selection exists).
    case deleteSelectedNotes
    // ARCHIVE THIS NOTE: the third verb on a note row, beside delete and
    // open. Declared so the door-set is checkable the way `.deleteNote`'s
    // is, and so the receipt (`RecoveryCopy.archivedNoteReceipt`) names where
    // the note went — an archive acting in silence on a list that then drops
    // the row reads exactly like a deletion.
    case archiveNote
    // RENAME A NOTE (VX-425): one act, two renderers — the Library's row and
    // the sidebar's note rows read its verb.
    case renameNote
    // The Trash's two purge doors: `.surface` acts rendered by the Trash
    // surface ALONE — never from within a note, which the surface-walk union
    // enforces by construction. Both confirm: Delete Now EVERY time (no
    // session-scoped don't-ask), Empty Trash once naming the FULL count by
    // kind.
    case deleteNow, emptyTrash
    // The Trash's THIRD purge door (VX-800), the same `.surface` shape and
    // the same one renderer: it purges every Trash block row R-828-1 calls
    // empty with no history, confirmed EVERY time with the count it takes.
    case deleteEmptyBlocks
    // Move a selected span out of its take into a NEW take on the same
    // block (R-13u4-4): MOVE alone, with the quiet savepoint of the take it
    // left as her cover. Its own declaration rather than a mode on
    // `.extract`: extract mints a BLOCK beside this one from a
    // boundary-adjacent span; this mints a TAKE on this one from any span.
    case moveSelectionToTake
    // The takes lifecycle
    case unarchiveTake, labelTake, renameLens
    // A take's LOCK and DELETE — the take-card grammar (Archive · Label ·
    // Lock · Delete), uniform on every card.
    case lockTake, deleteTake
    // Restore a DELETED take: a `.surface` act, the `.unarchiveTake` class —
    // the target is the ROW she points at in the History face.
    case restoreTake
    // Reorder takes: two `.surface` acts — the target is the CARD she points
    // at, and each renders its own enablement (the first card cannot move
    // earlier).
    case moveTakeEarlier, moveTakeLater
    // Merge the ⌘-clicked blocks: ONE act with two door families — the
    // article cell's context menu, and the selection banner the board raises
    // while a selection exists. The ⌘-click itself is not a door; it names
    // the target, like a text selection in Write.
    case mergeSelectedBlocks
    // Delete the selected blocks — over the SAME block selection
    // `.mergeSelectedBlocks` reads, hosted by both post surfaces that can
    // carry one (Write's editor, the Takes board), which is why its
    // availability is the take family's rather than the board's.
    case deleteSelectedBlocks
    // Every newline becomes a block, any take staying at the top paragraph of
    // its block (U-6): three acts — the whole NOTE, the block she is
    // standing in, and the blocks she picked.
    case splitEveryNewlineIntoBlocks
    case splitBlockAtNewlines
    case splitSelectedBlocksAtNewlines
    // Copy all takes: the block's whole fan as text, in the app's own export
    // shape (the shown take, then its labeled "Alternates" section). Reads
    // only; writes no row.
    case copyAllTakes
    // A take → a new block beneath (one TAKE), and every take → its own
    // block (a whole FAN), each with its own key. Mint-copy, the source take
    // ARCHIVED (AR-1).
    case takeToBlockBelow, takesToBlocks
    // Scrap tagging: the scrap rows' registry-declared door, beside the
    // canvas's.
    case tagBlock
    // Scrap DELETION from the scrap row's own context menu — its own act, not
    // a door on `.deleteBlock`: the target is the row she right-clicked,
    // never a caret in an open note (the registry's declaration carries the
    // argument).
    case deleteScrap
    // The scrap row's third verb, ARCHIVE — declared like its harsher twin
    // above, for the same reason.
    case archiveScrap
    // NOTE tagging: the chips' ＋ / ✕ doors, wherever they render — the
    // context bar and the Library's note rows. ONE act, the `.tagBlock`
    // pattern one scope up.
    case tagNote
    // The canvas BANK: the strip's own toggle, and the card door that sends a
    // placed card back to it.
    case toggleCanvasBank, returnCardToBank
    // Commit + structural undo/redo
    case commitTake, structuralUndo, structuralRedo
    /// The AI-write offer door's KEYBOARD road — "Show the AI's Last
    /// Change" (⌥⌘O), session-scoped (R-13nb-23).
    case showLastAIChange
    // Post scope
    case sealPost
    // Write-editor-scoped doors the menu renders
    case previousBlock, nextBlock, blockComments, callout, exportCaretBlock
    // THE COMMENTS PANEL'S DOORS (VX-183) — `blockComments` above is the door
    // INTO the panel; these are the acts the panel renders inline on its own
    // rows (`.surface` — each acts on the comment it sits beside): the
    // composer's Add; a live comment's Save and Revert (only while it holds
    // unsaved changes) and Delete; a deleted comment's Restore and Delete
    // forever… (the fold is a trash surface). Which row renders which is the
    // pure `CommentsPanelDoors` rule — gating as data.
    case addComment, saveComment, revertComment, deleteComment
    case restoreComment, deleteCommentForever
    // In-post find & replace (L6), one declaration per act: four carry a
    // KEY, and an undeclared key in the one place keys are declared is P-1's
    // collision-drift class.
    case findInPost, findNext, findPrevious, findAndReplace, useSelectionForFind
    // The takes-aware replace — the family's member, a distinct act with its
    // own verb and its own honest refusal.
    case replaceAllInEveryTake
    // SPELLING, the macOS-standard pair (VX-798): ⌘: and ⌘;, one-shot acts
    // down the responder chain; neither turns the A24 continuous level on
    // (`SpellingDoor`).
    case showSpellingPanel, checkSpelling
    // The FORMATTING acts over markdown-as-content (F-1…F-3), one declaration
    // each (two carry a KEY). `.formatHeading` alone owns a submenu (Heading
    // 1/2/3) — the `.callout` shape, where the sizes are the act's shades and
    // only the act itself is a capability.
    case formatBold, formatItalic, formatStrikethrough, formatCode
    case formatHeading, formatBulletList, formatChecklist
    // The link door (F-5) — without it a link is made only by typing the
    // brackets.
    case formatAddLink
    // Nesting: Tab indents; ⇧Tab and these two menu rows outdent. Declared
    // like the keyless formatting acts,
    // and deliberately WITHOUT a `shortcutLabel`: Tab is not a menu key
    // equivalent and must never become one (⇥ as a menu chord would steal
    // Tab from every control in the app), so the keys live where ⏎'s does —
    // in the surfaces' own `insertTab`/`insertBacktab` overrides.
    case formatIndent, formatOutdent
    // Modes + app scope
    case switchMode
    // The NAVIGATION core: the window's open notes and the pane's
    // back/forward. `openNote` is ONE declaration for the whole ⌘⇧1…⌘⇧9
    // family, exactly as `switchMode` is one for ⌘1–⌘7 — a family of ordinal
    // keys wired per index by the menu, every one a menu item (R73/R91/R93).
    case openNote, navigateBack, navigateForward
    // CLOSING from the keyboard and the menu (VX-287 / VX-289): ⇧⌘W closes
    // the note and lands in the next one on the list; Close All closes every
    // row — one needs a note in the pane, the other an open row. Both
    // VIEW-ONLY: a row and a pane are view state; no note is touched.
    case closeNote, closeAllNotes
    // The masthead has ONE tag door: ⌘⇧I is `.tagNote`'s, the act itself.
    // The SIDEBAR's own show/hide — a toolbar door and a View-menu item on
    // the platform's ⌃⌘S (the flat `ShellSplit` makes it ours). App scope;
    // only a full window has a sidebar (the gate is the context's
    // `windowKind`).
    case toggleSidebar
    // The SPLIT (W1/A25 — two panes): app-scope stack gates like the
    // navigation family — one needs a note to put beside, the other a split
    // to close.
    case openBeside, closeSplit
    // "Open in New Window" on a note — the lightweight note-only window
    // (W2). ONE declaration on the note-row family, exactly as `.openBeside`
    // is (the Open strip, the Library catalog and the Pool render it from
    // here). `File ▸ New Window` deliberately has NO declaration: it is a
    // system-standard File item, and nothing in this registry duplicates one.
    case openInNewWindow
    // STARS (W4): ONE act — the note-row menu (the `.openBeside` family),
    // the shelf's book rows, and ⌘K by name. No key: an invented chord would
    // owe a collision sweep no ruling asked for.
    case toggleStar
    // The QUICK NOTE (W5). ONE declaration behind four doors: the menu-bar
    // extra (clicked whatever app is frontmost), the system-wide hotkey
    // ⌃⌥⌘N (`.systemHotKey`, `GlobalHotKey.swift`), the menu bar's File
    // item with ⌘⇧N, and ⌘K by name.
    case quickNote
    // File without opening (VX-911): the new-note band's second filing — the
    // note is made and the band clears for the next one, nothing opens. A
    // `.surface` act (the band's own button), its only key the capture box's
    // focus-scoped ⌘⏎.
    case fileWithoutOpening
    // The peer column's open door in Compare — a `.surface` act; its target
    // is the column she points at.
    case openPeerPost
    // DIVERGE FOR THIS BOOK (W23): a `.surface` act — its target is the BOOK
    // ROW she points at in the membership chip.
    case divergeForBook
    // THE BOOK ASCENT: ONE act, two door families (the membership chip's book
    // rows, the context bar's book icon).
    case openBookAtNote
    // THE ARRIVALS FACE's two judgment doors, Add · Dismiss: `.surface` acts
    // whose target is the ARRIVAL ROW she points at — the `.archiveNote`
    // class.
    case seatArrival, dismissArrival
    // THE ARRIVALS REVIEW AREA's four bulk doors (VX-821): the header's Add
    // all · Dismiss all and the bar's Add N · Dismiss N over the pick — each
    // its own words and refusal (nothing waits · nothing is picked); every
    // one drives the per-row `seatArrival` / `dismissArrival`, never a new
    // operation.
    case addAllArrivals, dismissAllArrivals, addSelectedArrivals, dismissSelectedArrivals
    // THE RULE EDITOR's door: one act on a shelf row's menu, for a
    // gathering's rule and a book's intake.
    case editRule
    // THE TWO STRENGTHENING DOORS, visibly different: BIND makes the
    // gathering's own row a book in place (it keeps collecting), and SPAWN
    // seeds a sibling book from the rule.
    case bindIntoBook, makeBookFromGathering
    // THE BOOK'S STATE DOORS (R-13ic-3): three PAIRS, each its own door with
    // its own words and its own confirm (or none). Which of each pair a book
    // renders is DATA (`BookStateDoorSet`), never a per-view if; the shelf and
    // the settings sheet render them from one declaration each.
    case finishBook, reopenBook, sealBook, unsealBook, ownBook, unownBook
    // DELETE A BOOK (or a gathering) to the Trash: rendered on the rule
    // editor ("Delete this gathering…", R-13ic-4), the shelf's "Delete Book",
    // the owned-book two-choice confirm and the settings sheet — one act,
    // never a second id.
    case deleteBook
    // THE MEMBERSHIP CHOICE's two ceremonies: copy in (the original keeps its
    // lives) or move in (other memberships severed, listed) — `.surface` acts
    // whose target is the choice sheet's pair or the ARRIVAL ROW she points
    // at.
    case copyIn, moveIn
    // THE REMOVE/RELEASE DOOR: ONE act whose verb is a per-target function
    // ("Remove from This Book", "Release from This Book" on an owned book —
    // `RemoveFromBookCopy.verb(owned:)`), rendered by the book's note-row
    // menus, the note box's book context, the membership chip's rows and
    // Manage Notes…. A gathering holds no membership, so its honest door is a
    // SECOND act — `.removeRuleTag` ("Remove the #tag", `removeTag`), the
    // chip's: a different op, different words, a different refusal.
    case removeFromBook, removeRuleTag
    // DUPLICATE BOOK…: the shelf row's menu. ONE act whose verb follows the
    // book ("Duplicate with Copies…" on an owned book —
    // `DuplicateBookCopy.verb(owned:)`).
    case duplicateBook
    // The Bookcase row's four doors — Rename…, Manage Notes…, Length &
    // Extent… and Use as Daily Journal — declared once and read by both their
    // renderers, the Bookcase and the Library's book row menu (VX-829).
    // `.renameBook` is not `.renameNote`: a different row, op and name guard.
    case renameBook, manageBookNotes, setBookExtent, useAsDailyJournal
    // THE BOOKCASE'S doors: the shelf name's right-click (Rename · Set Glyph ·
    // Make Default · Delete · Move to Start / Move to End), the "+ shelf"
    // word (the one `.surface` door), and a book row's Move to Shelf ▸ and my
    // order's Send to Top / Send to Bottom — each its own words and
    // enablement. The view-local controls (the strip's solo, the № census,
    // order ▾, details, a header's collapse) are NOT acts — they change what
    // she sees, never the store — exactly as the Library's `sort ▾` and day
    // filter are undeclared.
    case newShelf, renameShelf, setShelfGlyph, makeDefaultShelf
    case moveShelfToStart, moveShelfToEnd, deleteShelf
    case moveBookToShelf, sendBookToTop, sendBookToBottom
    // THE BOOK PANEL: ONE `.surface` door opens it — the note masthead's book
    // icon, drawn only while the note is a member of a book (P-2). Its
    // `.contextMenu` acts are its structure doors, each the MENU TWIN of a
    // drag inside the panel (every drag keeps a menu twin for
    // discoverability and AX), all composed over the EXISTING ops
    // (`assignPostToSection`, `reorderReadingPost`, `reorderSection` — no new
    // semantics), each its own words and enablement (Move Up hides on a
    // chapter's first note). The panel's other doors are declared already:
    // the click-through is `.openBookAtNote`, the remove door
    // `.removeFromBook`, a gathering's untag offer `.removeRuleTag`.
    case showBookPanel
    case fileNoteInChapter, moveNoteUpInBook, moveNoteDownInBook
    case moveChapterUpInBook, moveChapterDownInBook
    // PIN TO TOP (VX-803): ONE act whose verb follows the membership ("Pin to
    // Top" / "Unpin" — `PinNoteCopy.verb(pinned:)`, `.removeFromBook`'s
    // per-target shape), rendered by the book's note-row menus (the
    // navigator's and Outline's), the Book Panel's note menu and the Index
    // row's ⋯ menu. `setMembershipPinned`.
    case pinNoteInBook
    // MOVE TO LANE (VX-1037): a laned gathering's one lane move
    // (`Operations.moveNoteToLane`:
    // the destination's tags on, the source lane's off, ONE ⌥⌘Z entry), its
    // tag-removing case asking first. The note-title menus' "Move to Lane ▸"
    // (`.contextMenu`, beside Move to Chapter's seat) and the Index row's ⋯
    // (`.surface` — the table's derived face); a drag under another lane's
    // heading is its twin (the drags' class — `.fileNoteInChapter`'s).
    case moveNoteToLane
    // MAKING AND CHANGING LANES (VX-1037), each its own words and enablement:
    // a lane heading's right-click (Rename Lane… · Edit Rule… · Move Up /
    // Move Down · Remove Lane — `.contextMenu`, on the page, the navigator's
    // row and the List's heading) and the gathering settings sheet's Lanes
    // section (Edit… · Remove · "+ add lane" · "a lane for each tag under…" —
    // `.surface`; its rows' drag has Move Up / Move Down as its twins, on each
    // row's right-click). Every one writes the whole lane set through
    // `setGatheringLanes` (undo-less — the rule editor Save's class); removing
    // a lane never untags. New Gathering's lanes list renders Move Up / Move
    // Down too, on lanes not made yet: they order the lanes the mint makes.
    case renameLane, editLaneRule, moveLaneUp, moveLaneDown, removeLane
    case addLane, addLanesForTagFamily
    // THE COLLECTING PANE'S DOORS and THE FILTER BAR's one write: opening the
    // book settings sheet (from the book's ⋯ menu and the Bookcase row's
    // context menu — a door onto a surface IS a user-facing act), the
    // journal-trait row, and "Save this filter as a gathering". The
    // grouped-by control and the filter's terms are NOT acts — they change
    // what she sees, never the store (the Library `sort ▾` precedent).
    case openBookSettings, setJournalTrait, saveFilterAsGathering
    // SEARCH WITHIN A BOOK (R-13o-14): the masthead's magnifying glass,
    // expanded only when clicked — a door onto a surface, declared for the
    // `.openBookSettings` / `.showBookPanel` reason; the field's words and
    // its chips are not acts (they change what she sees, never the store).
    case searchThisBook
    // A NEW NOTE BORN INSIDE A GATHERING (VX-217) — minted wearing what the
    // rule needs (`Operations.newPostInGathering`). Its own act beside
    // `.newNoteInBook`: different words, different refusals. `.surface` — the
    // gathering's navigator foot and the Outline flow's end, both drawn
    // ALWAYS and greyed with the reason where the act can't land
    // (R-VX214-3), never hidden.
    case newNoteInGathering
    // ⌥⌘N mints a member of the book the focused pane shows (VX-570),
    // through the SAME act the book's own foot door runs (a note, an entry on
    // a journal-trait book, the planner's note on a gathering); the foot's
    // and the Outline flow's "+ new note"/"+ new entry" are its `.surface`
    // renderers.
    case newNoteInBook
    // A NEW NOTE IN THIS CHAPTER (VX-1039) — the book's one mint act, born at
    // the chapter's end and landed live. Its own act beside `.newNoteInBook`:
    // different words, a different place. `.surface` — the outline page's
    // chapter heading and the List mode's chapter heading.
    case newNoteInChapter
    // A NEW NOTE IN THIS LANE (VX-1037) — born wearing what the gathering's
    // rule AND the lane's need (`Operations.newPostInGathering(_:inLane:)`),
    // landed live in that lane.
    // Its own act beside `.newNoteInGathering` / `.newNoteInChapter` on their
    // grounds: different words, a different place. `.surface` — the lane's
    // page heading, its navigator row and its List heading.
    case newNoteInLane
    // SAVE AS THIS BOOK'S ORDER (VX-1040) — `setReadingSort` from the book's
    // order dial: a pick on a gathering or a non-manual book IS this act. Its
    // `.surface` renderers: the dial's saving picks, its "Save as This Book's
    // Order" row, and the hand-ordered look's "save as this book's order"
    // under the mode row. The looks stay undeclared (they change what she
    // sees, never the store — the Library `sort ▾` class).
    case saveBookOrder
    // The previous / next note in the book the focused pane shows, in
    // Outline, Read and Book (VX-563) — each its own key and its own end's
    // words. The door is the book view's key monitor (`.surface` —
    // `BookNoteStepKeyMonitor`), never a menu key (it would steal document
    // start/end from every text view); the keys are
    // `alternateShortcutLabel`s, shown in the helper.
    case previousNoteInBook, nextNoteInBook
    // A BOOK'S ARCHIVED LINE: its row doors are **Unarchive** (the archived
    // line and the Library's Archived view's rows are its renderers) and the
    // shared `.removeFromBook`. And a
    // GATHERING's hide-owned chips in the settings sheet
    // (`setReadingHideOwned`), rendered by the sheet.
    case unarchiveNote, setReadingHideOwned
    // WINGS (R-13id-2): the switcher's three acts are its menu's `.surface`
    // doors (the Bookcase masthead — `WingSwitcherMenu`); picking a wing in
    // that menu is a view choice (a local memory, never the store) and stays
    // undeclared — ⌘L and the cycling word are `switchWing`'s doors. The two
    // note doors join the NOTE-ROW grammar (`SidebarView.contextMenuCapabilities`
    // — the Library's and the Pool's rows render them; the Open strip does
    // not, `.deleteNote`'s reason).
    case newWing, renameWing, deleteWing
    case moveNoteToWing, copyNoteToWing
    // THE BOOK-MOVE HALF (R-13id-6): the Bookcase book row's "Move to Wing ▸"
    // (`.contextMenu`, books AND gatherings, the daily Journal included —
    // VX-435; `WingBookMoveDoor.drawn`) and the switcher's "Move Everything to
    // Another Wing ▸" (`.surface`, additional wings only).
    case moveBookToWing, moveWingContents
    // SETTINGS ▸ WINGS (VX-1088): the pane's own acts on her wing choices —
    // a wing's place in her order (the card's drag, with Move Up / Move Down
    // on its context menu and VoiceOver actions as the keyboard road), its
    // colour (the swatch's popover), its two switches, and the Starred
    // choice. `.surface`, the pane their only renderer (the switcher's three
    // acts and Move Everything join it as `.surface` doors already declared).
    case reorderWing, setWingColor, setWingInAllWings, setWingInAllStarred, setStarredScope
    // THE ALL WINGS LIBRARY (VX-1041): the masthead ▾ list's last entry on
    // both hosts — the Library shows every wing taking part as one library
    // (in place on the Library; the Bookcase opens the Library in it).
    // `.surface`, the switcher its one renderer; never a wing the pickers
    // choose (⌘L, ⌘1–⌘9, the cycles).
    case showAllWings
    // BOOK ARCHIVE (R-13ie-1): a book — or a gathering — put away under
    // Archived, kept forever, out of the Bookcase. Each its own door with its
    // own words (Archive may ask on an OWNED book — the delete confirm's
    // twin; Unarchive never asks). WHICH of Archive · Unarchive · Delete a
    // book renders is DATA (`BookArchiveDoorSet`): Delete renders beside
    // Archive on every book, the daily Journal included (VX-436).
    case archiveBook, unarchiveBook
    // `.importFiles`: File ▸ Import… is the VARIORUM DOCUMENT
    // FORMAT's door (a file, or a folder that becomes a book — R-13n-8), and
    // its second renderer is the Bookcase's drop (`.surface`).
    case newPost, todaysEntry, findAnything, importFiles, exportLibrary
    /// The note in the Variorum document format onto the clipboard, for any
    /// chat anywhere (R-13n-11). Post scope; the two
    /// `note ▾` menus and ⌘K render it. Reads only.
    case copyForAI
    /// VX-125: Copy full text's text as a `.md`
    /// FILE — File ▸ Export Note… (⌥⌘S), ⌘K and both `note ▾` menus. Post
    /// scope; reads only.
    case exportNote
    /// The whole note as one file, for another library to open and go on with —
    /// `.exportNote`'s neighbour, behind a sheet with two ticks
    /// (`WorkingCopyExport`). Post scope; reads only.
    case exportWorkingCopy
    /// The note as a file for readers, and a web page with the reader built in
    /// where asked — behind a sheet that chooses what goes out (`PublishAct`).
    /// Post scope; reads only.
    case publish
    /// VX-587: "Shift date a day earlier" — a dated note's `entry_date` one
    /// day back (`EntryDateShift`, the one act). Post scope; both `note ▾`
    /// menus, the menu bar (⌥⌘J) and ⌘K render it while the note HAS a date
    /// (`noteHasEntryDate`).
    case shiftEntryDateEarlier
    case toggleSeams, helper
    case restoreTutorial
    /// Sherlock's restore — rendered Restore “the adventures of sherlock
    /// holmes” (the id keeps the retired "sample library" name — R-105-4).
    /// Unlike
    /// the tutorial's replace, this door only MINTS WHAT IS MISSING
    /// (`SampleLibrarySeeder`'s resumable seed) — nothing of hers is ever
    /// deleted, so no confirm gates it.
    case restoreSampleLibrary
    /// *The Prince*, bilingual — the launch's seeded book — through the same
    /// mint-what's-missing door (VX-633). A note deleted from it comes back FRESH,
    /// its takes with it (the take pass runs on every fresh import).
    case restorePrinceBook
    /// The Jekyll book's restore — the same mint-what's-missing door, for
    /// the book that holds takemania. A deleted takemania note comes back
    /// FRESH, history and all (R-18l-12).
    case restoreJekyllBook
    /// The readme's restore (VX-105) — Help ▸ Restore “readme”, the seeded
    /// doors' rule: a live readme refuses; otherwise the one mint makes the
    /// seeded shape again (a tombstone ignored — a press is her word).
    case restoreReadme
    /// The classics GATHERING's restore (R-13s-37) — adopt-or-mint on
    /// Welcome from the `#classics` tag, behind an explicit door.
    case restoreClassicsGathering
    /// **The tour's ONE entry** — the first-open offer card's "yes"
    /// (`.surface`) and Help ▸ Take the Onboarding Tutorial (`.menuBar`). App
    /// scope; always available as an act — it starts the tour engine at step
    /// 1 (Q12: a mid-tour request starts over; no resume state exists).
    case takeTour
    // Settings ▸ Data Safety's backup acts — `.surface`: their target is the
    // pane she is looking at, and their per-gesture conditions (is a folder
    // set? is a run already going?) are that pane's own state, not app-scope
    // context (the `.deleteSelectedNotes` precedent). Each its own button
    // with its own enablement (you cannot stop copying to a folder you never
    // picked). Deliberately NOT `.palette` or `.menuBar`: the automatic job
    // is the mechanism and the freshness face is the evidence — a manual
    // button in ⌘K would promote the one road the design demotes (a backup
    // she forgets to press for a month).
    case backUpNow, chooseBackupFolder, forgetBackupFolder
    /// The decrypted
    /// `.sqlite` export — the one deliberate unencrypted escape besides the
    /// `.md` export; behind the passphrase (Castle, or Standard with one
    /// set); a user-chosen destination, never the backups folder, never
    /// scheduled. `.surface` like its three siblings above, for the same
    /// reasons — and never a palette door: an act that writes the whole
    /// library readable is not one to reach by a keystroke.
    case exportPlaintextLibrary
    /// The HAND-OFF act — ONE folder ("Variorum Library — <date>") holding a
    /// sealed snapshot of the open library and its key file's copy, produced
    /// somewhere findable and AirDroppable, revealed in Finder at completion.
    /// `.menuBar` (File's door) + `.surface` (Data Safety's twin) — one act,
    /// two faces. Deliberately NOT `.palette`, on its Data Safety siblings'
    /// grounds: an act that writes a travelling copy of the whole library is
    /// not one to reach by a keystroke.
    case handOffLibrary
    /// Settings ▸ Data Safety's search-index row (VX-79 — R-13o-3's explicit
    /// rebuild door): two acts over the derived local index
    /// (`Operations.verifySearchIndex` / `rebuildSearchIndex`). `.surface` on
    /// the Data Safety precedent above: their target is the pane she is
    /// looking at, and their per-gesture condition (is a check or a rebuild
    /// already running?) is the row's own; each its own button with its own
    /// receipt. Deliberately NOT `.palette` or `.menuBar`, and never run by
    /// anything but her press: both cost ∝ the library (P1 — a deliberate act
    /// only, never a keystroke or a launch), and the index keeps itself in
    /// step on every road, so a manual door is a doubt's answer, not a chore.
    case checkSearchIndex, rebuildSearchIndex
    /// Settings ▸ Diagnostics' two acts (R-13r-5) on a RECEIVED
    /// crash report, `.surface` on the Data Safety precedent above: their
    /// target is the report card she is looking at, and the per-gesture
    /// condition (is this report text Variorum showed verbatim?) is that
    /// card's own. Send Report… is the support door's mail draft with the
    /// report attached — it OPENS A DRAFT, and never sends. Deliberately NOT
    /// `.palette` or `.menuBar`: a report is sent from where it was read,
    /// never by a keystroke from elsewhere — the verbatim-first promise
    /// would otherwise have a door that skips the reading.
    case sendCrashReport, deleteCrashReport
    /// SETTINGS ▸ TAGS' delete (VX-221): ONE act, TWO doors — the row's
    /// visible trash (`.surface`) and the row's context menu (`.contextMenu`)
    /// — both opening ONE confirm naming the consequence and what goes with
    /// the tag (`TagDeletion`), because the tag's only way back is the
    /// delete's one ⌥⌘Z entry, inside the session — no Trash road (the
    /// confirmation-consistency principle; VX-238 holds the missing restore
    /// road). Deliberately NOT `.palette`: a taxonomy delete is decided where
    /// the taxonomy is shown.
    case deleteTag
    /// Settings ▸ Tags' sweep (VX-840) — every tag of the wing nothing wears
    /// or names (`Queries.unusedTags`), listed checked, the checked ones
    /// deleted in ONE confirmed act with ONE ⌥⌘Z entry. `.surface`,
    /// `.deleteTag`'s home; drawn only while the wing has an unused tag (P-2),
    /// its label carrying the count.
    case deleteUnusedTags
    /// Settings ▸ Tags' colour door (VX-1150) — each row's swatch opens the
    /// selector (the twelve defaults, "none", a custom hex and the colour
    /// well); a settled pick writes that ONE tag row through
    /// `Operations.setTagColor` (never its subtree;
    /// no-op guarded; no undo entry — the door puts it back). `.surface`,
    /// `.deleteTag`'s home: the pane is its only renderer. Deliberately NOT
    /// `.palette` or `.contextMenu`: a tag's colour is chosen where the
    /// vocabulary is shown.
    case setTagColor
    /// SETTINGS ▸ MCP's acts (R-13n-4), `.surface` on the Data Safety /
    /// Diagnostics precedent: each acts on the row she is looking at (a
    /// connection request, a client, a grant) or the pane's one command, and
    /// the MCP pane is their ONLY renderer. Approve… / Change… open the grant
    /// sheet, whose confirm is `.mcpGrantAccess`; Revoke on a client is a deny
    /// (P-13nb-U1-5). Deliberately NOT `.palette` or `.menuBar`: who may read
    /// the library is decided where the grants are shown, never by a
    /// keystroke from elsewhere. `mcpChangeClientAccess` is the client row's
    /// ADDING door, "Share a place…" (VX-515 — the id outlived its old
    /// "Change…" label); `mcpShareAnotherPlace` is Shared with AI's own add
    /// door, "Share another place…" (the sheet asking WHO, nothing replaced).
    case mcpApproveClient, mcpDenyClient, mcpChangeClientAccess, mcpRevokeClient
    case mcpRevokeGrant, mcpCopySetupCommand, mcpGrantAccess
    case mcpShareAnotherPlace
    /// THE JUST-IN-TIME ASK's answer, `.surface`
    /// on the MCP family's precedent: rendered ONLY by the ask sheet, which
    /// carries the one ask it answers (once · while connected · always ·
    /// don't allow — the durations the ask may offer).
    case mcpAnswerAsk
    /// THE PRIVATE MARK (R-13nb-4): "Private — never shared with
    /// AI". The note's row lives in the note ▾ menu of both bottom bars
    /// (`.bottomBar`, beside Copy full text); the book's in the Book Settings
    /// sheet's State section (`.surface`). Gatherings and scraps never render
    /// it (the operations refuse them — P-2).
    case markNotePrivate, markBookPrivate
    /// "ALLOW AI HERE" (R-13n-11's connected push gesture): the note ▾
    /// menu's submenu of approved clients, each
    /// sharing THIS note read · once. Rendered beside the Private row in both
    /// bars (`.bottomBar`), NOTE contexts only, and only when a client is
    /// there to offer (P-2).
    case mcpAllowHere
    /// GRANT FROM WHERE YOU ARE (VX-156).
    /// Every one renders ONLY while an approved client exists (VX-272 — the
    /// window's `MCPShareRoad.canShare`; with none, no door, and the
    /// zero-state lives in Settings ▸ MCP). `mcpShareHere` — "Share with AI…"
    /// on a note row's and a book row's menu (`.contextMenu`, the row it is
    /// on); `mcpShareNotes` — the Library bulk bar's "Share N notes with AI…"
    /// (`.surface`, the ⌘-click pick); `mcpShareBook` — Book Settings' grant
    /// row's Share… (`.surface`) — VX-189: a book row's and the settings row's
    /// doors draw on a GATHERING too, the sheet on the gathering's own place
    /// (`MCPGrantPrefill.reading`); `mcpShareThisNote` — ⌥⌘A, the Edit menu
    /// (`.menuBar`); `mcpShowSharing` — the ONE shared icon (VX-271) on a
    /// Bookcase row and in the note's indicator (VX-164), whose click shows
    /// the permission; `mcpChangeGrant` — that popover's Change…, which
    /// REPLACES the grant it names while the place confirmed is that
    /// grant's own (VX-516 — another place confirmed is a new grant);
    /// `mcpChangeClientAccess` stays the client row's ADDING door ("Share a
    /// place…" since VX-515).
    case mcpShareHere, mcpShareNotes, mcpShareBook, mcpShareThisNote
    case mcpShowSharing, mcpChangeGrant
    /// ASKS WAIT QUIETLY + THE KEYBOARD (VX-156, VX-157). `mcpOpenAsk` — the
    /// pending-ask GLYPH's press (on the thing
    /// an ask names) and Settings ▸ MCP ▸ Waiting's Answer…, each opening THAT
    /// ask's sheet (`.surface` — it carries its ask; an ask never
    /// opens itself). `mcpSettings` — ⌥⌘, "MCP Settings…" in the app menu
    /// (`.menuBar`): Settings at MCP, at Waiting when an ask waits.
    /// `switchWing` — ⌘L "Switch Wing…" (`.menuBar`, app-wide — the type-to-
    /// filter switcher with held-⌘ L cycling) and the masthead's wing word
    /// (`.surface` — a click without typing CYCLES to the next wing). Picking
    /// in the switcher's menu is a view choice and stays undeclared; a CHORD
    /// and a cycling door are doors, and P-1 declares doors.
    case mcpOpenAsk, mcpSettings, switchWing
    /// **⌘1–⌘9 go to wing N in her order (`WingOrder` — Home first until she
    /// places it), wherever no note holds the keys** (VX-824) — inside a note those keys stay its
    /// mode row. `.surface`:
    /// its door is the full window's own key monitor (`WingNumberKeyMonitor`,
    /// the VX-560 / VX-563 shape — a menu key equivalent would take ⌘1–⌘7 from
    /// the mode row), so the chord is the declaration's ALTERNATE label and
    /// the helper (⌘/) shows it.
    case goToWing
    /// A SETUP WAITING FOR HER OK (VX-258): a connection that
    /// presented, under the name of a client she approved, a setup key not
    /// copied for that client waits in Settings ▸ MCP ▸ Waiting (admitted with
    /// no reach). `mcpAllowRebind` — Allow: the name, its approval and grants
    /// untouched, moves to the new setup (`allowMCPRebind`);
    /// `mcpDeclineRebind` — Don't allow: the key forgotten
    /// (`declineMCPRebind`). `.surface` on the MCP family's precedent — the
    /// row carries its ask, and the pane is their only renderer.
    case mcpAllowRebind, mcpDeclineRebind
    /// `show_in_app` LANDS AS AN OFFER (VX-676): the standing ask's two doors
    /// on the status seam. `mcpTakeShowAsk` — "Open ›":
    /// HER press opens what a client asked to show her (the toast's and the
    /// line's door; ⌥⌘O is `.showLastAIChange`'s chord, which takes a standing
    /// ask first). `mcpDismissShowAsk` — the line's own small ✕: the ask
    /// ends, nothing opened. `.surface`
    /// on the MCP family's precedent: the status item carries its ask, and the
    /// status seam's two faces (`StatusToast`, `QuietReceiptLine`) render them
    /// only while one stands (`MCPDoor.statusSeamCapabilities`).
    case mcpTakeShowAsk, mcpDismissShowAsk
    /// The sidebar's "From ‹client› · N" section (VX-679), one row per place
    /// a client showed her or changed this session, and the row's TWO doors —
    /// glance vs go, the Library rows' split. `mcpOpenTrailPlace`
    /// — the row's TEXT: go there, exactly where the offer or the receipt would
    /// have landed (`MCPDoor.openTrailEntry` — the existing landing roads, the
    /// place re-read first). `mcpShowTrailDetails` — the row's shared-with-AI
    /// SYMBOL: the request's details (the client, when it came in, the kind of
    /// act, its target), the shared icon's `.mcpShowSharing` precedent.
    /// `.surface` on the MCP family's precedent — each row carries its request,
    /// and `MCPTrailSection` is their only renderer (rendered only while a row
    /// exists — P-2).
    case mcpOpenTrailPlace, mcpShowTrailDetails
    /// Her hand on that section (VX-874). `mcpDismissTrailEntry` — a row's ✕
    /// (`.surface`) and its
    /// right-click Dismiss (`.contextMenu`): the ROW goes, nothing else (a
    /// standing ask keeps its line). `mcpClearTrail` — Clear All on every row's
    /// and every header's right-click (the Open list's Close All Notes grammar):
    /// every row goes. `mcpSetTrailDial` — the headers' right-click twin of
    /// Settings ▸ MCP's three-state control (everything on · notices off ·
    /// fully off). `MCPTrailSection` is their only renderer.
    case mcpDismissTrailEntry, mcpClearTrail, mcpSetTrailDial
    /// LOCK LIBRARY NOW (VX-451) — ONE act, TWO doors: the File menu's item (`.menuBar`, ⌃⌘L — rendered only where the
    /// library can lock: Castle — `AppBootstrap.canLock`) and the Protection pane's Castle-only "On this Mac" section
    /// beside the idle dial (`.surface` — `RoadCrossingsSection`). The chord is the declaration's `shortcutLabel`, its
    /// key wired in `EditorCommands.keyEquivalent(for:)` and its row in the ⌘/ helper. Never `.palette`: locking is
    /// not a find-anything row.
    case lockLibraryNow
}
