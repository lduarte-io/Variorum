//
//  CapabilityRegistry.swift
//  Variorum (Mac)
//
//  THE capability table (P-1) — every routed act declared once. An act's
//  doors, availability and refusal copy are data here, and the surfaces
//  (menu bar, bottom bars, take-card context menu, ⌘K palette) render FROM
//  it. The registry walk test asserts declared ⇔ rendered, that no act is
//  unavailable in every mode, and the R118 parity table (every editing
//  capability reaches Takes natively or via move-and-execute — Write is
//  never privileged).
//

import Foundation

nonisolated enum CapabilityRegistry {
    // MARK: - Availability rules (pure, shared by families)

    /// Structural gestures: act where a Write editor is attached (detail,
    /// inline book editor, pool scraps); fire-and-DO from Takes/Lenses via
    /// the one choreography (R115/R118 — the D3 lecture's replacement);
    /// genuinely inapplicable elsewhere.
    private static let structural: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        if ctx.writeEditorAttached { return .act }
        switch ctx.mode {
        case .write: return .act  // the editor is mounting
        case .takes, .lenses: return .actElsewhere(.write)
        default: return .unavailable
        }
    }

    /// DIVIDE, alone among the structural verbs, acts NATIVELY on the
    /// takes/lenses boards (A9). The block it cuts and the take it seeds from
    /// are both things a board knows, and the ceremony mounts there — so
    /// there is nothing left for the choreography to carry. Extract, Make
    /// Block and Merge keep `structural`: they are span gestures over a whole
    /// document's tiling, which a board does not have.
    private static let divideAvailability: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        if ctx.writeEditorAttached || ctx.takesBoardAttached { return .act }
        switch ctx.mode {
        case .write, .takes, .lenses: return .act
        default: return .unavailable
        }
    }

    /// The take family: native wherever takes are editable (Write's caret
    /// block, the Takes/Lenses boards, any attached editor — pool scraps
    /// included).
    ///
    /// The condition is the board's ATTACHMENT, never `mode == .takes` (a
    /// board mounts outside a post detail too — the book spread's takes
    /// page): the `writeEditorAttached` shape, for the same reason —
    /// enablement must track the surface that actually acts.
    private static let takeFamily: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        if ctx.writeEditorAttached || ctx.takesBoardAttached { return .act }
        switch ctx.mode {
        case .write, .takes, .lenses: return .act
        default: return .unavailable
        }
    }

    /// The TAKES BOARD's own surface acts: the card and slot doors that exist
    /// only where the cards are drawn. `closeAllTakes` and the fan pagers gate
    /// on `mode == .takes`; this adds the attachment half (a board can mount
    /// outside a post detail, and enablement must track the surface that
    /// actually acts).
    private static let takesBoard: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        (ctx.takesBoardAttached || ctx.mode == .takes) ? .act : .unavailable
    }

    /// Step/choose additionally act in Canvas (the ‹ › switcher's keys).
    private static let takeFamilyPlusCanvas: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        if ctx.mode == .canvas { return .act }
        return takeFamily(ctx)
    }

    /// Commit additionally acts in COMPARE (its panes are fully editable and
    /// its board registers the `.commit` handler; ⌘S commits the focused
    /// pane's take) and in CANVAS (its cards edit through the one authority,
    /// and its handler consumes `.commit` the same way).
    private static let takeFamilyPlusEditableBoards: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        if ctx.mode == .compare || ctx.mode == .canvas { return .act }
        return takeFamily(ctx)
    }

    /// The callout frame's reach (A13(a)): the surfaces she named — the take
    /// family plus COMPARE, whose panes carry a live block. CANVAS is
    /// deliberately out (not in her ask; P-2 says a door that can't act in a
    /// context isn't rendered enabled there); adding it is one line plus a
    /// handler. The comments door shares it — the same surfaces, the same
    /// reason (VX-793, PROVISIONAL P-915-B2-2).
    private static let takeFamilyPlusCompare: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        if ctx.mode == .compare { return .act }
        return takeFamily(ctx)
    }

    /// Write-editor-scoped doors (caret acts): ATTACHMENT ONLY. These acts
    /// call the attached editor directly — enablement must never outrun the
    /// actual editor (an editor still mounting in Write mode would be an
    /// enabled-but-silent window, the enabled-into-nil class the registry
    /// exists to kill).
    private static let writeEditor: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        ctx.writeEditorAttached ? .act : .unavailable
    }

    /// The FIND family (L6): the post detail's full-document Write editor,
    /// which is the one surface that owns a scroll view for the bar to live
    /// in. Strictly narrower than `writeEditor` above — see
    /// `CapabilityContext.writeEditorOwnsScrollView` for why the inline
    /// book/spread/pool editors must be excluded by a fact rather than by
    /// hope. Takes/Lenses/read surfaces are outside this family: a find
    /// ACROSS the post has no meaning on a per-take pane. The Takes board's
    /// own find is `findInNote` below; the takes-aware replace
    /// (`.replaceAllInEveryTake`) acts from this family's bar.
    private static let findFamily: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        ctx.writeEditorOwnsScrollView ? .act : .unavailable
    }

    /// **THE FIND ITSELF reaches the Takes board** (R-18l-6). ⌘F, ⌘G and ⇧⌘G
    /// act on the post detail's full-document editor (the family's rule
    /// above) AND on a mounted Takes board, which hosts its own find bar
    /// (`TakesFindBar` — a board of panes has no `NSTextFinder` to host, so
    /// the board's bar is its own, in the shipped bar's grammar). The board's
    /// condition is `takesBoard`'s exactly — the attachment, or the takes mode
    /// that mounts one — so the book spread's takes page finds too. The
    /// REPLACE half and ⌘E stay on `findFamily`: find-only on the board
    /// (R-18l-9 — replace stays Write's).
    private static let findInNote: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        ctx.writeEditorOwnsScrollView || ctx.takesBoardAttached || ctx.mode == .takes
            ? .act : .unavailable
    }

    /// The FORMATTING family (L8): wherever text is edited.
    ///
    /// Broader than the take family on purpose: every post mode but Read
    /// hosts a live editable surface — Write's editor, the
    /// Takes/Lenses/Compare boards' panes, Canvas's cards and the Blocks TOC's
    /// expanded row — and the attached-editor / attached-board arms cover the
    /// book-inline, spread and pool editors that carry no mode at all.
    /// Whatever surface holds the keyboard is a surface ⌘B can act on. Read
    /// is editable only while its `edit` face is attached (`readEditAttached`,
    /// reported by the host like a takes board — R-cor-7); while `read` shows
    /// the family greys honestly rather than rendering enabled over nothing
    /// (the enabled-into-nil class).
    private static let editableText: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        ctx.writeEditorAttached || ctx.takesBoardAttached || ctx.readEditAttached
            || (ctx.mode != nil && ctx.mode != .read)
            ? .act : .unavailable
    }

    /// **NOTE-SCOPED READING** (the tray). Wherever a note is on
    /// screen, "what has this note deleted" is a question with an answer:
    /// every post mode, plus the attached-editor/attached-board arms that
    /// cover the book-inline, spread and pool surfaces carrying no mode
    /// (`editableText`'s reach, for its reason — but this act edits nothing,
    /// so it wears its own name rather than borrowing that one's).
    private static let noteScoped: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        ctx.writeEditorAttached || ctx.takesBoardAttached || ctx.mode != nil
            ? .act : .unavailable
    }

    private static let always: @Sendable (CapabilityContext) -> Capability.Availability = { _ in .act }

    /// **VX-377 — the note's Move/Copy to Wing, reached with no row in hand**
    /// (⌘K): the focused pane shows a note, and another wing exists to go to.
    /// Read by the target-less door only; the row doors draw by their own
    /// rule (`WingNoteDoors` — the note's own wing's destinations).
    private static let noteWingDoor: @Sendable (CapabilityContext) -> Capability.Availability = { ctx in
        ctx.focusedPaneShowsNote && ctx.wingCount > 1 ? .act : .unavailable
    }

    /// **The verbs that act where she writes are GREY while Write's take
    /// panel is up** (VX-154). The panel is a sheet over Write
    /// showing ONE block's takes. Cutting, joining or adding blocks lands on
    /// blocks it never shows; the Takes board carries most of these to Write by
    /// a mode switch, which a sheet over Write cannot make; and the board's
    /// native insert/divide hand the ring to a block the panel does not render.
    /// So while the panel is up these doors are not live (P-2: a door that can
    /// never act in its context isn't rendered) — and the panel consumes any
    /// dispatch that still reaches it in its own window, so none falls to
    /// Write's caret beneath the sheet. The rule wraps each verb's own rule:
    /// with the panel down, nothing changes.
    private static func outsideWritesTakesPanel(
        _ rule: @escaping @Sendable (CapabilityContext) -> Capability.Availability
    ) -> @Sendable (CapabilityContext) -> Capability.Availability {
        { ctx in ctx.writeTakesPanelAttached ? .unavailable : rule(ctx) }
    }

    /// What ⌘F / ⌘G / ⇧⌘G answer where nothing can find. The find acts in
    /// Write AND on the Takes board, so the note names both — a refusal must
    /// be true (P-2). (The replace half keeps its own note: it is Write's
    /// alone.)
    static let findInNoteNote =
        "Find works in a note's Write or Takes mode — open one there (⌘1 or ⌘2)."

    // MARK: - The table

    static let all: [Capability] = [
        // MARK: Structural (block scope)
        Capability(
            id: .divide, verb: "Divide Block at Cursor", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar, .palette],
            shortcutLabel: "⌘⇧D", takesAccess: .native,
            unavailableNote: "Dividing happens inside a note — open one first.",
            availability: outsideWritesTakesPanel(divideAvailability)),
        // **The divide CEREMONY's own door.** The fanned default divides
        // without a ceremony (keep-on-top — AppSpec §9), so the ceremony
        // needs a summonable name and a key of its own; it keeps divide's own
        // availability rule because it mounts on exactly the surfaces divide
        // acts on (Write's editor AND both boards — hence `.native` rather
        // than a carry). The FANNED precondition is the ACT's, not the
        // context's: the registry cannot see a block's arity, so an unfanned
        // target gets the operation-shaped refusal at the door
        // (`FannedDefaultsCopy.divideCeremonyNeedsAFan`) — the
        // `.showOriginBlock` split, P-2. Both summoned doors sit beside their
        // plain twins in the bottom bar's block ▾ group (U-4: a BUTTON, not
        // only a shortcut), and the merge one joins the two bulk bars'
        // `.surface` rows beside Merge Selected Blocks: a door reachable only
        // by remembering a four-key chord is the discoverability class.
        Capability(
            id: .divideWithCeremony, verb: "Divide choosing takes…", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar, .palette],
            shortcutLabel: "⌥⌘⇧D", takesAccess: .native,
            unavailableNote: "Dividing happens inside a note — open one first.",
            availability: outsideWritesTakesPanel(divideAvailability)),
        Capability(
            id: .extract, verb: "Extract Selection", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar, .palette],
            shortcutLabel: "⌘⇧E", takesAccess: .moveAndExecute,
            unavailableNote: "Extracting happens inside a note — open one first.",
            availability: outsideWritesTakesPanel(structural)),
        Capability(
            id: .makeBlock, verb: "Make Block from Selection", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar, .palette],
            shortcutLabel: "⌘⇧K", takesAccess: .moveAndExecute,
            unavailableNote: "Making a block happens inside a note — open one first.",
            availability: outsideWritesTakesPanel(structural)),
        Capability(
            id: .merge, verb: "Merge Blocks", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar, .palette],
            shortcutLabel: "⌘⇧M", takesAccess: .moveAndExecute,
            unavailableNote: "Merging happens inside a note — open one first.",
            availability: outsideWritesTakesPanel(structural)),
        // **The merge CEREMONY's own door**, the same shape. It keeps
        // `merge`'s availability and `moveAndExecute`
        // access: the PAIRING sheet mounts in Write alone, so summoning it
        // from a board carries the pair there exactly as ⌘⇧M always has.
        Capability(
            id: .mergeWithCeremony, verb: "Merge choosing takes…", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar, .surface, .palette],
            shortcutLabel: "⌥⌘⇧M", takesAccess: .moveAndExecute,
            unavailableNote: "Merging happens inside a note — open one first.",
            availability: outsideWritesTakesPanel(structural)),
        Capability(
            id: .deleteInEveryTake, verb: "Delete in Every Take", scope: .block,
            doors: [.menuBar, .contextMenu],
            shortcutLabel: nil, takesAccess: .moveAndExecute,
            unavailableNote: "Delete in Every Take works on a selection inside a note.",
            availability: outsideWritesTakesPanel(structural)),
        // Move to a new take (R-13u4-4): the selected span leaves the take it
        // is in and becomes a take of its own on the same block, with the
        // quiet savepoint of the take it left as her cover.
        //
        // **TWO DOORS, both Write's, and both rendered CONDITIONALLY** (P-2):
        // the selection context menu and the bar's `block ▾` row appear only
        // where the selection lies inside ONE block — a cross-block span is
        // Make Block from Selection's population, not this act's, and a row
        // offering a gesture that could only refuse is what P-2 forbids. The
        // per-selection verdict is `SpanToTakeGesture.plan`'s (the act's own
        // brain, which also decides whether to render); this table's rule is
        // the CONTEXT half, and it is `writeEditor` — attachment only, the
        // `.previousBlock` family's rule, because the act calls the attached
        // full-document editor directly and enablement must never outrun it.
        //
        // **NO CHORD**: the Take family's keys are all spoken for (⌘T · ⌥⌘T ·
        // ⇧⌥⌘T · ⌘⇧T), the span family's are ⌘⇧E and ⌘⇧K, and the free
        // neighbours that remain (⌥⌘E, say) read as a VARIANT OF EXTRACT
        // rather than as this act — the collision the ⌥-means-the-
        // deliberate-variant convention exists to avoid. A chord would also
        // owe a `.menuBar` door and a helper row (the walk asserts both). Two
        // discoverable menu doors, no key.
        //
        // **TakesAccess is nil and the exemption is NAMED** — see the
        // registry walk's `exempt` set: a Takes-side shape for this gesture
        // is a product call nobody has made (QUESTIONS #128).
        Capability(
            id: .moveSelectionToTake, verb: "Move Selection into a New Take", scope: .block,
            doors: [.contextMenu, .bottomBar],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote:
                "Moving a selection into a take happens where you write — open a note first.",
            availability: writeEditor),
        Capability(
            id: .addBlockAtEnd, verb: "New Block at End of Note", scope: .block,
            doors: [.menuBar, .bottomBar, .palette],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Blocks are born inside a note — open one first.",
            availability: outsideWritesTakesPanel(takeFamily)),  // NIT-3: the one named rule, not a copy
        // Add a block at the end — native in BOTH Write and Takes by
        // construction (S4-13). The minted block is EMPTY (its one live
        // variant, empty text — I10 holds; blank takes render as the kept
        // line); the caret/ring lands in it. Sealed posts refuse through the
        // op, spoken.
        Capability(
            id: .insertBlockBelow, verb: "New Block Below", scope: .block,
            doors: [.menuBar, .bottomBar, .palette],
            // ⌘⇧⏎ (A14): ⌘⏎ is Choose Take, and nothing else binds Return
            // with a modifier.
            shortcutLabel: "⌘⇧⏎", takesAccess: .native,
            unavailableNote: "Blocks are born inside a note — open one first.",
            availability: outsideWritesTakesPanel(takeFamily)),  // the one named rule, not a copy
        // DELETE BLOCK (A8) — `deleteBlock`'s door where she writes.
        // Deliberately NOT restricted to empty blocks: the operation is not,
        // and a restriction nobody ruled would be invented product behavior.
        // Undoable (⌥⌘Z) and redoable; the deleted block also lands in the
        // post's tray. It sits on the block's own CONTEXT menu beside
        // **Archive Block** — the two verbs that must be told apart (one
        // starts a 30-day clock, one keeps the block forever) are both where
        // she right-clicks.
        Capability(
            id: .deleteBlock, verb: "Delete Block", scope: .block,
            // `.surface` = Blocks mode's row menu, beside its ARCHIVE twin.
            doors: [.menuBar, .bottomBar, .palette, .contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Blocks live inside a note — open one first.",
            availability: takeFamily),  // the one named rule, not a copy
        // Block ARCHIVE — the third verb: ARCHIVE keeps the block forever in
        // this note's tray with no clock, where DELETE starts the Trash's
        // 30-day countdown and MOVE TO SCRAPS cuts the tie to the note.
        // Summoned doors only — the Block menu, the block's context menu and
        // the bars' `block ▾` menus (a row inside a summoned menu, beside "−
        // Delete this block", so the two verbs that exist to be TOLD APART
        // appear together everywhere) — and deliberately no shortcut and no
        // bar button: it is a deliberate, occasional act, and the bars are
        // daily chrome.
        Capability(
            id: .archiveBlock, verb: "Archive Block", scope: .block,
        // The `.surface` door is Blocks mode's row menu, beside "Delete
        // block".
            doors: [.menuBar, .contextMenu, .bottomBar, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Blocks live inside a note — open one first.",
            availability: takeFamily),

        // MARK: The take family (take scope)
        Capability(
            id: .showTakes, verb: "Show Takes", scope: .take,
            doors: [.menuBar, .contextMenu, .bottomBar, .palette],
            shortcutLabel: "⌘⇧T", takesAccess: .native,
            unavailableNote: "Takes live inside a note — open one first.",
            availability: { ctx in
                if ctx.mode == .lenses { return .actElsewhere(.takes) }  // blooms live in Takes — GO there
                return takeFamily(ctx)
            }),
        // The `.surface` door is the take CARD's ⌄ menu — "New branched take"
        // (VX-594), acting on the card's own take, the `.archiveTake` shape
        // (one act, the card's row names its target; the chord acts on the
        // take the caret is in, which on that card IS this take). Rendered by
        // both card hosts from the one `TakeCardMenu` list (the board's cards
        // and Write's take panel).
        Capability(
            id: .newTake, verb: "New Take (Branch)", scope: .take,
            doors: [.menuBar, .contextMenu, .bottomBar, .palette, .surface],
            shortcutLabel: "⌘T", takesAccess: .native,
            unavailableNote: "Takes grow on a block inside a note — open one first.",
            availability: takeFamily),
        Capability(
            id: .blankTake, verb: "New Blank Take", scope: .take,
            doors: [.menuBar, .contextMenu, .bottomBar, .palette],
            shortcutLabel: "⌥⌘T", takesAccess: .native,
            unavailableNote: "Takes grow on a block inside a note — open one first.",
            availability: takeFamily),
        Capability(
            id: .blankTakeAsChosen, verb: "New Blank Take as Chosen", scope: .take,
            doors: [.menuBar, .bottomBar],
            shortcutLabel: "⇧⌥⌘T", takesAccess: .native,
            unavailableNote: "Takes grow on a block inside a note — open one first.",
            availability: takeFamily),
        Capability(
            id: .chooseTake, verb: "Choose This Take", scope: .take,
            doors: [.menuBar, .contextMenu, .palette],
            shortcutLabel: "⌘⏎", takesAccess: .native,
            unavailableNote: "Choosing happens among a block's takes — open a note first.",
            availability: takeFamilyPlusCanvas),
        Capability(
            id: .previousTake, verb: "Previous Take", scope: .take,
            doors: [.menuBar],
            shortcutLabel: "⌃⌘←", takesAccess: .native,
            unavailableNote: "Stepping through takes happens inside a note.",
            availability: takeFamilyPlusCanvas),
        Capability(
            id: .nextTake, verb: "Next Take", scope: .take,
            doors: [.menuBar],
            shortcutLabel: "⌃⌘→", takesAccess: .native,
            unavailableNote: "Stepping through takes happens inside a note.",
            availability: takeFamilyPlusCanvas),
        Capability(
            id: .archiveTake, verb: "Archive Take", scope: .take,
            // `.surface` = Write's takes-panel card ⋯.
            doors: [.menuBar, .contextMenu, .surface],
            shortcutLabel: "⌘⇧A", takesAccess: .native,
            unavailableNote: "Archiving acts on the take you're in — open a note first.",
            availability: takeFamily),
        Capability(
            id: .saveChoicesAsLens, verb: "Save Choices as Lens…", scope: .post,
            doors: [.menuBar, .palette],
            shortcutLabel: "⌘⇧L", takesAccess: .native,
            unavailableNote: "Lenses save a note's choices — open a note first.",
            availability: takeFamily),
        Capability(
            id: .closeAllTakes, verb: "Close All Takes (Esc)", scope: .take,
            doors: [.menuBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Takes bloom on the Takes board (⌘2) — close-all acts there.",
            // Blooms exist ONLY on the Takes board; elsewhere the door is
            // grey, never enabled over a silent no-op (the enabled-but-void
            // class).
            availability: { ctx in ctx.mode == .takes ? .act : .unavailable }),
        Capability(
            id: .pageFanBack, verb: "Previous Page of Takes", scope: .take,
            doors: [.menuBar],
            shortcutLabel: "⌥⌘←", takesAccess: .native,
            unavailableNote: "Take pages live on the Takes board (⌘2).",
            availability: { ctx in ctx.mode == .takes ? .act : .unavailable }),
        Capability(
            id: .pageFanForward, verb: "Next Page of Takes", scope: .take,
            doors: [.menuBar],
            shortcutLabel: "⌥⌘→", takesAccess: .native,
            unavailableNote: "Take pages live on the Takes board (⌘2).",
            availability: { ctx in ctx.mode == .takes ? .act : .unavailable }),
        // The road BACK from an archive lives in Takes too (R118), as the
        // archived listing's own card door. A `.surface` act: its target is
        // the archived card itself, so no routed context command exists (an
        // archived take can never hold the ring).
        // **THE TAKE-CARD GRAMMAR**: the card ⋯ menus MATCH on every host —
        // Archive · Label · Lock · Delete — and LOCK and DELETE are declared
        // so the walk can see that both hosts render them.
        //
        // Both are `.surface` + `.contextMenu` acts for `.unarchiveTake`'s
        // reason: the target is the CARD she pointed at, never a routed
        // context (a right-click never moves the keyboard). `.deleteTake` is
        // the take grain of the confirmation-consistency principle's second
        // clause: **takes do not confirm** — ⌥⌘Z is right there and the
        // block's History lists what went.
        Capability(
            id: .lockTake, verb: "Lock Take", scope: .take,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A take's lock is on its own card — open a block's takes.",
            availability: takeFamily),
        Capability(
            id: .deleteTake, verb: "Delete Take", scope: .take,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A take is deleted on its own card — open a block's takes.",
            availability: takeFamily),
        Capability(
            id: .unarchiveTake, verb: "Unarchive Take", scope: .take,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Unarchiving acts on an archived take — open its block's takes first.",
            availability: takeFamily),
        // Reorder takes (A19): the doors are the take card's own ◀ ▶ (▲ ▼ in
        // the stack style) — `.surface` acts, because the target is the card
        // she points at (the `.unarchiveTake` class). Board-only by nature:
        // the rule is the board's ATTACHMENT (the book spread mounts the same
        // board with no post detail around it) rather than a mode name.
        // Keyless deliberately: an invented chord would owe a collision sweep
        // nobody asked for (the `.toggleStar` precedent).
        Capability(
            id: .moveTakeEarlier, verb: "Move Take Earlier", scope: .take,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Takes are rearranged on their cards, on the Takes board (⌘2).",
            availability: takesBoard),
        Capability(
            id: .moveTakeLater, verb: "Move Take Later", scope: .take,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Takes are rearranged on their cards, on the Takes board (⌘2).",
            availability: takesBoard),
        // Merge the selected blocks (A18). BLOCK scope — it joins blocks —
        // with two doors: the article cell's context menu and the selection
        // banner. Native on the board: a ⌘-click selection names the blocks
        // directly, so a fanless run merges right here; a fanned PAIR reaches
        // the ruled ceremony by the one visible choreography (P-2), which is
        // performing the act, not redirecting away from it.
        Capability(
            id: .mergeSelectedBlocks, verb: "Merge Selected Blocks", scope: .block,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "⌘-click blocks on the Takes board (⌘2) to pick what merges.",
            availability: takesBoard),
        // Delete the selected blocks (A17). BLOCK scope, two door families
        // like its merge sibling: the surface banner each host raises while a
        // selection exists, and the block's own context menu.
        //
        // Its availability is `takeFamily`, NOT `takesBoard`: Write (where
        // text highlight across blocks is the alternative) and the board both
        // host the selection (R118), and both render the door. No chord: the
        // obvious key is ⌫, which belongs to the caret in the very surface
        // this act lives in, and a delete key that means two things depending
        // on invisible state is the class P-2 retired (QUESTIONS #59(d)).
        Capability(
            id: .deleteSelectedBlocks, verb: "Delete Selected Blocks", scope: .block,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BlockSelectionCopy.nothingPicked,
            availability: takeFamily),
        // Every newline becomes a block (U-6): a multi-paragraph block's top
        // paragraph keeps all the takes and the rest become blocks — the
        // repair for a note written with the newlines chip OFF.
        //
        // THREE declarations rather than one act with a target flag, the
        // `deleteBlock` / `deleteSelectedBlocks` split for its reason: the
        // whole NOTE, the block she stands in, and the blocks she picked are
        // three different things to point at, and one declaration could not
        // carry three unavailable-notes. No shortcut on any of them: this is
        // a deliberate repair, not daily chrome.
        Capability(
            id: .splitEveryNewlineIntoBlocks, verb: "Make Every Newline a Block",
            scope: .post,
            doors: [.bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Open a note first — this repairs the note you're in.",
            availability: noteScoped),
        Capability(
            id: .splitBlockAtNewlines, verb: "Split This Block at Its Newlines",
            scope: .block,
            doors: [.bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Blocks live inside a note — open one first.",
            availability: takeFamily),  // the one named rule, not a copy
        Capability(
            id: .splitSelectedBlocksAtNewlines, verb: "Split at Newlines",
            scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BlockSelectionCopy.nothingPicked,
            availability: takeFamily),  // `deleteSelectedBlocks`' own rule
        // Copy all takes (A21's clipboard half). TAKE scope, native wherever
        // takes are: the target is the block she is in (the caret block in
        // Write, the focused card's block on a board) and the text is the
        // app's OWN export shape — the shown take, then the labeled
        // Alternates section (`Queries.blockTakes`, one rule shared with
        // export, so the confirmation's count and the text agree). Reads
        // only — no row is written, which is why the seal never refuses it.
        // ⌘⇧C: the only other `c` chord bound is ⌥⌘C (callout); ⌘C itself
        // stays the system's Copy.
        Capability(
            id: .copyAllTakes, verb: "Copy All Takes", scope: .take,
            doors: [.menuBar, .contextMenu],
            shortcutLabel: "⌘⇧C", takesAccess: .native,
            unavailableNote: "Takes live inside a note — open one first.",
            availability: takeFamily),
        // The take↔block pair (A20/A21, AR-1). Native wherever takes are:
        // both acts are decided INSIDE the operation (fan arity, blank takes,
        // the seal, I10), so the doors never gate on a projection — they fire
        // and the op's own refusal speaks (P-2). ⌥⌘⏎ / ⇧⌥⌘⏎ read as a family
        // with the Return chords beside them (⌘⏎ Choose Take): ⌘⇧⏎ makes an
        // empty block below, ⌥⌘⏎ makes one out of the take she is in, ⇧⌥⌘⏎
        // makes one out of every take.
        Capability(
            id: .takeToBlockBelow, verb: "Move Take into a Block Below", scope: .take,
            doors: [.menuBar, .contextMenu],
            shortcutLabel: "⌥⌘⏎", takesAccess: .native,
            unavailableNote: "Takes become blocks inside a note — open one first.",
            availability: takeFamily),
        Capability(
            id: .takesToBlocks, verb: "Turn All Takes into Blocks", scope: .take,
            doors: [.menuBar, .contextMenu],
            shortcutLabel: "⇧⌥⌘⏎", takesAccess: .native,
            unavailableNote: "Takes become blocks inside a note — open one first.",
            availability: takeFamily),
        // `setTakeLabel`'s faces — the take card's context menu and the bar's
        // block menu.
        Capability(
            id: .labelTake, verb: "Label Take…", scope: .take,
            // `.surface` = Write's takes-panel card ⋯, as `.archiveTake` above.
            doors: [.contextMenu, .bottomBar, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Labels live on a take inside a note — open one first.",
            availability: takeFamily),
        // `renameLens`'s door on the Lenses column header. Lens machinery's
        // ONE home is
        // the Lenses tab (R65/R86), so the act is deliberately
        // Lenses-scoped — the R118 parity table exempts it by that ruling
        // (Write has no lens door either; no surface is privileged).
        Capability(
            id: .renameLens, verb: "Rename Lens…", scope: .post,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Lenses are renamed from their column header in Lenses (⌘5).",
            availability: { ctx in ctx.mode == .lenses ? .act : .unavailable }),
        // Block TAGGING has doors where scraps live: the canvas card's menu,
        // the Blocks-area rows and the ScrapsPanel rows carry the same door
        // (`BlockTagAssignmentSheet`), declared as ONE `.surface` act (the
        // target is pointed at directly — the archived-card class; each
        // surface declares it in its `surfaceCapabilities` static and the walk
        // asserts). R118 exemption: scraps live OUTSIDE the post-mode row
        // (Blocks area / panel / canvas) — no editing mode is privileged over
        // another, so the parity table exempts it like `renameLens`.
        Capability(
            id: .tagBlock, verb: "Tag Block…", scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Tags go on a block where you see it — scrap rows and canvas cards carry the door.",
            availability: always),
        // Scrap DELETE from the scrap's own context menu (A4): every listing
        // of a thing in this app offers a way to get rid of it, and a scrap's
        // line is already in view — opening the scraps editor to throw it
        // away is the defect this door removes.
        //
        // It is its own act rather than a `.surface` door on `.deleteBlock`
        // for the reason `.tagBlock` is its own act: `.deleteBlock`'s
        // availability is the take family's (it needs an open note), and a
        // scrap row is POINTED AT DIRECTLY — the target is the row she
        // right-clicked, so there is no context in which a rendered door
        // cannot act. Same operation underneath (`deleteBlock`); the scrap
        // lands in the Trash for its 30 days like every other deletion, and
        // the receipt names that road.
        //
        // R118 exemption: the Snippets area sits OUTSIDE the post-mode row
        // entirely, exactly as `.tagBlock`'s doors do.
        //
        // **The #77 fence holds by construction:** this deletes a BLOCK
        // (`deleteBlock`), never the pool container — no door in this app may
        // tombstone the scraps area, and this one has no road to.
        Capability(
            id: .deleteScrap, verb: "Delete Scrap", scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Scraps are deleted where you see them — the Snippets rows carry the door.",
            availability: always),
        // …and its THIRD VERB: archive rides beside delete at every block
        // door, and a scrap is a block — `archiveBlock` keeps it forever with
        // no clock, in the scraps area's own tray's Archived section (reached
        // by the same icon a note's is). Declared like `.deleteScrap` and for
        // its reason (the target is the row she right-clicked, so
        // `availability: always`), and it inherits that act's R118 exemption
        // for the same reason.
        Capability(
            id: .archiveScrap, verb: "Archive Scrap", scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Scraps are set aside where you see them — the Snippets rows carry the door.",
            availability: always),
        // NOTE tagging: the chips' ＋ / ✕ — one act with two renderers, the
        // context bar and the Library's note rows — and its availability is
        // `always` for `.tagBlock`'s own reason: both doors point at a note
        // directly (the one this bar belongs to, the one this row is), so
        // there is no context in which a RENDERED door cannot act.
        Capability(
            id: .tagNote, verb: "Tag Note", scope: .post,
            // ⌘⇧I, a View-menu row and a ⌘K row all open the masthead's ONE
            // inline tag field; the Library's rows keep their ＋ as the act's
            // listing renderer.
            doors: [.menuBar, .palette, .surface],
            shortcutLabel: "\u{2318}\u{21e7}I", takesAccess: nil,
            unavailableNote: "Open a note to tag it — the \u{FF03} in its masthead opens the tag field, "
                + "and in a book the + on a note\u{2019}s card.",
            // VX-1038: the act reaches a BOOK too — with
            // a book in the focused pane it opens the card "+" field on the
            // note she is on (`ShellActions.tagNote`).
            availability: { ctx in
                noteScoped(ctx) == .act || ctx.focusedPaneShowsBook ? .act : .unavailable
            }),
        // The canvas BANK. Both doors
        // are canvas-surface doors on the `.tagBlock` pattern: the target
        // is pointed at directly (the strip you can see, the card you
        // right-clicked), so availability is `always` and the R118 parity
        // table exempts them for the reason it exempts `.tagBlock` — the
        // canvas sits OUTSIDE the post-mode row, and no editing mode is
        // privileged over another.
        Capability(
            id: .toggleCanvasBank, verb: "Bank", scope: .post,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "The bank is the canvas's parking strip — open a canvas to see it.",
            availability: always),
        Capability(
            id: .returnCardToBank, verb: "Return to Bank", scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "A card returns to the bank from the canvas it sits on.",
            availability: always),
        Capability(
            id: .divergeHere, verb: "Diverge here (new take, this thread)", scope: .take,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Diverging acts on a pane in Takes or Lenses.",
            availability: { ctx in
                switch ctx.mode {
                case .takes, .lenses: return .act
                default: return .unavailable
                }
            }),
        Capability(
            id: .diffAgainstChosen, verb: "Diff against chosen", scope: .take,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Diffing compares a take against the chosen one, in Takes or Lenses.",
            availability: { ctx in
                switch ctx.mode {
                case .takes, .lenses: return .act
                default: return .unavailable
                }
            }),
        // The released original, as a door: a divide-W preserves block A
        // whole and RELEASES it, a merge releases both sources, and the
        // successors carry a `derived_from` edge straight at them — this door
        // walks it.
        //
        // Like `.diffAgainstChosen`, the CONTEXT rule is a mode rule and the
        // per-target condition is the surface's: the menu item renders only
        // on a block whose origin is live and unplaced (P-2 — a door that
        // could never act is not rendered, not rendered-and-grey).
        //
        // The block's right-click row speaks the op ("See original from
        // divide…" — `OriginPeekCopy.doorVerb`); the VERB here is the
        // target-less form the palette shows, because a palette row has no
        // block in hand to name the act that released the original.
        Capability(
            id: .showOriginBlock, verb: OriginPeekCopy.genericVerb, scope: .block,
            // No `.surface` door: the Block History pane's came-from region
            // is where this act LANDS, not a door onto it. Both doors are
            // summoned — not daily chrome, just accessible if needed.
            doors: [.contextMenu, .palette],
            shortcutLabel: nil, takesAccess: .native,
            // Released originals live in the note's own tray, and the note
            // names that road.
            unavailableNote: "Released originals wait in \(TrayPath.menuLabel) — "
                + "\(TrayPath.doorPhrase).",
            availability: takeFamily),
        // The deleted take's way back. A `.surface`
        // act on the History face's own row (the `.unarchiveTake` shape): the
        // target is the row she points at. The note names the ROAD rather
        // than the state, because the one place this can be read with nothing
        // to act on is a context with no block in reach.
        Capability(
            id: .restoreTake, verb: "Put Back Take", scope: .take,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A deleted take waits in its block's History — "
                + "open a note and a block's History lists what it has deleted.",
            availability: takeFamily),
        // **THE PER-NOTE TRAY** — the archived and deleted blocks associated
        // with ONE note, without a trip to the Library.
        //
        // THREE `.surface` doors for ONE act: the NAMED door is the post
        // detail masthead's tray icon (beside the scraps and reference icons;
        // it opens in the side bar); the context bar's quiet `⌫ N` badge is
        // the glance signal and opens the same panel (calm at rest); the
        // scraps area's own header carries the third, because it composes the
        // same editor over a pool and its tray is the scraps area's. No
        // `note ▾` item on either bar (R6-2's one grammar).
        Capability(
            id: .showNoteTray, verb: TrayPath.menuLabel, scope: .post,
            // **The `.palette` door**: a book spread's inline note mounts an
            // editor with NO post detail around it, so it has no masthead to
            // carry the icon and no context bar to carry the badge. ⌘K is the
            // standing universal fallback (R15) and costs zero new surface;
            // the icon stays the NAMED door.
            doors: [.surface, .palette],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Open a note and its tray lists what it has deleted.",
            availability: noteScoped),

        // **THE BLOCK HISTORY PANE**: a `.bottomBar` door beside
        // `.commitTake`, and the pairing is the point — history is commit's
        // natural pair: ⌘S writes a moment, this shows the moments. The ⌘K
        // row rides beside it (a palette is summoned, not chrome).
        //
        // **It is BLOCK-scoped**: named for what it is and showing the whole
        // block's time — never under a `note ▾` menu, where it would read as
        // the note's history.
        //
        // Write's take panel draws the same word in its header (the `.surface`
        // door): the bars stand beneath its window-modal sheet (R-982-6).
        Capability(
            id: .showBlockHistory, verb: BlockHistoryPath.name, scope: .block,
            doors: [.bottomBar, .palette, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Put the caret in a block and its History shows "
                + "that block's saved moments, its archived and deleted takes, "
                + "and where it came from.",
            availability: takeFamily),

        // **THE COMMITS FACE's acts** (VX-801 —
        // `notes/plans/fixes/vx-827-lineage.md`): Restore · Bring back as take
        // · Compare · Rename at the foot. Each is a `.surface` act — the target
        // is the moment the reading pane shows, pointed at directly (the
        // `.restoreTake` / `.unarchiveTake` shape) — and each runs an existing
        // operation: `restoreCommit`, `bringBackCommitAsTake`,
        // `renameCommitPoint`; Compare writes nothing. Seals refuse through the
        // operations' own words.
        Capability(
            id: .restoreCommit, verb: BlockHistoryCopy.restoreVerb, scope: .take,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A commit is restored from its block's History — open a "
                + "note and press history in the bottom bar.",
            availability: takeFamily),
        Capability(
            id: .bringBackCommitAsTake, verb: BlockHistoryPath.bringBackAsTakeVerb,
            scope: .take, doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A commit becomes a take from its block's History — open a "
                + "note and press history in the bottom bar.",
            availability: takeFamily),
        Capability(
            id: .compareCommits, verb: CommitsFaceCopy.compareVerb, scope: .take,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Commits are compared from their block's History — open a "
                + "note and press history in the bottom bar.",
            availability: takeFamily),
        Capability(
            id: .renameCommit, verb: BlockHistoryCopy.renameSavepointVerb, scope: .take,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A commit is named from its block's History — open a "
                + "note and press history in the bottom bar.",
            availability: takeFamily),

        // **THE LINEAGE FACE** (VX-801). Block-scoped like History; its two
        // doors are block ▾'s row on BOTH bars (`.bottomBar`, R6-2's one
        // grammar) and the Commits face's crumb door (`.surface`). It always
        // acts: a block with no lineage opens on the honest empty state (the
        // History door's own posture with no commits).
        Capability(
            id: .showBlockLineage, verb: "Block Lineage", scope: .block,
            doors: [.bottomBar, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Put the caret in a block and its Lineage shows the blocks it "
                + "came from and what came of it.",
            availability: takeFamily),
        // The member header's acts — `.surface` acts on the member she
        // selected, pointed at directly. Put back runs the tray's two roads
        // (`PreservedOriginPutBack`, `unarchiveBlock`); Bring back as take runs
        // `bringBackFromLineage` (the fence and the seal refuse in the
        // operation's words, and a relative's moment in the pane's foot is the
        // same act); Compare with now writes nothing; go to its wing is the
        // plain road (QUESTIONS #166(e)). Rendered only where the member can act
        // (`LineageFamily`'s acts — P-2).
        Capability(
            id: .putBackLineageBlock, verb: BlockPastCopy.putBackVerb, scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A block kept as lineage is put back from its block's Lineage.",
            availability: takeFamily),
        Capability(
            id: .bringBackLineageAsTake, verb: BlockHistoryPath.bringBackAsTakeVerb, scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A block's words come back as a take from its block's Lineage.",
            availability: takeFamily),
        Capability(
            id: .compareLineageWithNow, verb: LineageFaceCopy.compareWithNow, scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A block in a lineage is compared from its block's Lineage.",
            availability: takeFamily),
        Capability(
            id: .goToLineageWing, verb: "Go to Its Wing", scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A block in another wing is reached from its block's Lineage.",
            availability: takeFamily),

        // **THE WHOLE-NOTE VERSIONS DOOR**: a saved moment is an archived copy
        // of the note made at a point in time — not automated, an easy door
        // for saving the whole note as it is.
        //
        // **TWO acts, and they are two on purpose.** Saving a moment is an
        // instant, keyable thing (⌘⇧S, the Mac's save-as chord, semantically
        // exact); opening the list of them is a panel. One declaration could
        // not carry both a key and a surface, and the pairing that teaches is
        // ⌘S↔⌘⇧S — this TAKE's moment beside this NOTE's — not save↔list.
        //
        // Both are POST-scoped and available wherever a note is: unlike the
        // block family, neither needs a caret. Where no note is reachable at
        // all they SPEAK the note below (P-2), never sit grey.
        Capability(
            id: .saveNoteVersion, verb: VersionsPath.saveVerb, scope: .post,
            doors: [.menuBar, .bottomBar, .palette],
            shortcutLabel: "\u{2318}\u{21E7}S", takesAccess: .native,
            unavailableNote: "Saving a version acts on the note you have open "
                + "— open one first.",
            availability: noteScoped),
        Capability(
            id: .showNoteVersions, verb: VersionsPath.name, scope: .post,
            doors: [.bottomBar, .palette],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A note's saved moments live with the note — "
                + "open one and its \(VersionsPath.name) lists them.",
            availability: noteScoped),
        // **The note's NEWEST saved moment seated beside it in Compare**
        // (R-440-1). The same three doors
        // as Save a Version (File, both bars' `note ▾`, ⌘K), no chord. It acts
        // only where a note's DETAIL is mounted (Compare is one of its modes)
        // AND that note has a moment — with none it could only refuse, so it is
        // grey in File and absent from `note ▾` and ⌘K (P-2).
        Capability(
            id: .compareWithLatestVersion, verb: VersionsPath.compareWithLatestVerb,
            scope: .post, doors: [.menuBar, .bottomBar, .palette],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: VersionsPath.compareWithLatestUnavailable,
            availability: { ctx in ctx.mode != nil && ctx.noteHasSavedVersion ? .act : .unavailable }),

        // **DUPLICATE A NOTE, TWO ACTS, DECLARED ONCE** (VX-372): with tags —
        // a duplicate with tags counts as tagging — or without. The verbs
        // (P-C-1, PROVISIONAL) are read from the ONE source the undo entry's
        // label reads (`Operations.DuplicateTags.verb`).
        //
        // Doors — the note-scoped neighbours' grammar, every place a note is
        // the target: the File menu beside Save a Version (`.menuBar`), ⌘K
        // (`.palette`), both bars' `note ▾` menus (`.bottomBar` — R6-2's one
        // grammar), and the note-row menus the Library and the Pool share
        // (`.contextMenu`, `SidebarView.contextMenuCapabilities`). WITH TAGS
        // is also the act three inline doors run (`.surface`): the Takes
        // board's `note actions`, the Lenses board's Chosen column, the book
        // chip.
        //
        // The CONTEXT rule (`noteScoped`) governs the menu-bar, palette and bar
        // doors, which carry no target of their own; the ROW and INLINE doors
        // carry theirs (`.deleteNote`'s stated split). No chord (none asked —
        // and a key that mints a whole note is `.deleteNote`'s no-chord reason
        // in the other direction). A version-history note is never a target
        // (no door renders over one) and a scraps group is never one (the bars
        // gate on the note kind; the op's own refusal stands behind them).
        Capability(
            id: .duplicateNoteWithTags, verb: DuplicateCopy.withTagsVerb, scope: .post,
            doors: [.menuBar, .contextMenu, .palette, .bottomBar, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: DuplicateCopy.unavailableNote,
            availability: noteScoped),
        Capability(
            id: .duplicateNoteWithoutTags, verb: DuplicateCopy.withoutTagsVerb, scope: .post,
            doors: [.menuBar, .contextMenu, .palette, .bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: DuplicateCopy.unavailableNote,
            availability: noteScoped),

        // MARK: The deletion acts, and THE RULE THEY ALL INHERIT
        //
        // **THE CONFIRMATION-CONSISTENCY PRINCIPLE** (13j's close-of-day
        // deletion audit; written down here at 13l Act 2 so a future door
        // inherits it instead of re-deciding it):
        //
        //   · **NOTES CONFIRM.** A note is container-scale — it takes its
        //     blocks, their takes, its tags and its book memberships with it —
        //     and deleting one is a deliberate act, never a keystroke's side
        //     effect. `.deleteNote` and `.deleteSelectedNotes` ask, and the
        //     ask NAMES the Trash and its clock so the promise is readable
        //     before the press, not only after it. Books ask for the same
        //     reason (and add `deleteBookKeepsItsNotes`, because the scale
        //     there is the thing people get wrong).
        //   · **BLOCKS AND TAKES DO NOT.** They are in-flow acts inside the
        //     writing gesture — ⌥⌘Z is right there, and the note's own tray
        //     and the block's History list what went. J9 exists precisely to
        //     UNFRICTION paragraph deletion; a confirm on it would put the
        //     friction back where the ruling took it out.
        //   · **THE PURGE DOORS ALWAYS CONFIRM**, every time, with no
        //     don't-ask state anywhere in the code and none to be added:
        //     Delete Now, Empty Trash, `.deleteEmptyBlocks` and a deleted
        //     comment's Delete forever… (`.deleteCommentForever`). They are
        //     the unrecoverable acts in the app, which is the whole
        //     distinction: everything above is a tombstone with a road back,
        //     and these are not.
        //
        // The line the principle draws is RECOVERABILITY × SCALE, not
        // destructiveness — every act named here is destructive.
        //
        // **DELETE NOTE** — ONE act: the `note ▾` menu in both bottom bars
        // (the note she is standing in; R6-2's one grammar) and the note-row
        // context menu the Library and the Pool share.
        //
        // The CONTEXT rule (`noteScoped`) governs the BAR door, which has no
        // target of its own; the ROW doors carry theirs and apply their own
        // per-target condition — the standing `.toggleStar` / `.openInNewWindow`
        // split, stated so the reach is not read as an oversight.
        Capability(
            id: .deleteNote, verb: RecoveryCopy.deleteNoteTitle, scope: .post,
            // `.surface` — the Archived view's inline "Delete Note…" on each
            // row.
            doors: [.bottomBar, .contextMenu, .surface],
            // NO CHORD, deliberately. The obvious candidate is ⌘⌫, and a key
            // that tombstones a whole note one finger-slip from ⌫ is exactly
            // the class P-2 retired (QUESTIONS #59(d)). It confirms either
            // way; that is not a reason to add a key.
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Deleting a note acts on an open one — open one, "
                + "or use a note's row in the Library.",
            availability: noteScoped),
        // …and the BULK door, over the Library's ⌘-click selection. A
        // `.surface` act on the Library's own list, the `.deleteNow` shape
        // exactly: app scope, `always`, and the per-gesture condition — a
        // selection exists — is the SURFACE's, because the selection is that
        // list's `@State` and pushing it into the app-scope router would be
        // wrong the moment a second window opens a second Library.
        Capability(
            id: .deleteSelectedNotes, verb: "Delete Selected Notes", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "\u{2318}-click notes in the Library to pick what goes.",
            availability: always),
        // ARCHIVE NOTE — the THIRD verb on a note row. It is `always` for
        // `.deleteSelectedNotes`' exact reason: the target is the row she
        // right-clicked, carried by the door, not derived from whatever mode
        // a pane happens to be in — so `takesAccess: .native` is honest rather
        // than an exemption (Takes is not behind Write where neither owns the
        // row). Its renderers: the Library's note rows and the Pool's (the
        // pair `.deleteNote` reaches) and the book Index row's ⋯.
        Capability(
            id: .archiveNote, verb: "Archive", scope: .post,
            // VX-901: `.surface` — the book Index row's ⋯, the note-title
            // table's DERIVED face (`BookIndexColumn`).
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Archiving acts on a note's row \u{2014} "
                + "right-click one in the Library. \(RecoveryPath.archivedSurface) keeps it, "
                + "with no countdown.",
            availability: always),
        // **RENAME NOTE…** (VX-425): the note-row
        // menus' rename, through the ONE rename road (`LibraryViewModel.rename`
        // → `renameContainer`) and the ONE ask (`noteRenameAlert`, seeded with
        // the STORED title, never the display/date — R6-3). `always` for
        // `.archiveNote`'s reason: the door carries the row it was opened on.
        // Its renderers: the Library's note rows
        // (`LibraryCatalogView.contextMenuCapabilities`) and the sidebar's —
        // the Open list's rows and Starred's note rows
        // (`SidebarView.noteRowMenuCapabilities`). A sealed note still renames
        // (AppSpec §9: a seal never refuses a retitle).
        Capability(
            id: .renameNote, verb: "Rename\u{2026}", scope: .post,
            // VX-901: `.surface` — the book Index row's ⋯, the note-title
            // table's DERIVED face (`BookIndexColumn`).
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Renaming acts on a note's row \u{2014} right-click one in the sidebar "
                + "or the Library.",
            availability: always),
        // The purge doors (J1): `.surface` acts on the Trash's own rows and
        // header; app scope because a Trash row can be any kind, and the
        // surface itself is app chrome, not a mode. Both back onto ONE op
        // (`requestPurge` — the intent write); the janitor takes the bytes
        // when the horizon allows, and the receipts say exactly that split.
        //
        // **Purge doors live in TRASH SURFACES — the global Trash and the
        // note-level trash section (a take row in the note's leaving section;
        // takes are not in the global Trash) — and never in the writing
        // flow.** `.emptyTrash` is the global door and stays global.
        Capability(
            id: .deleteNow, verb: "Delete Now", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Delete Now lives where things are already "
                + "deleted — \(RecoveryPath.surface), and the Leaving section "
                + "of a note's own tray. Never in the writing itself.",
            availability: { _ in .act }),
        Capability(
            id: .emptyTrash, verb: "Empty Trash", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Empty Trash lives in the Trash — "
                + "\(RecoveryPath.surface) holds it, never a note.",
            availability: { _ in .act }),
        // VX-800: the empty-block sweep — Empty
        // Trash's shape, narrowed to the Trash's block rows R-828-1 calls
        // empty with no history. The Trash renders it only while it would
        // take something (P-2: never a door that cannot act), its label
        // carrying the count, confirmed every time.
        Capability(
            id: .deleteEmptyBlocks, verb: RecoveryCopy.deleteEmptyBlocksVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Deleting empty blocks for good lives in the Trash — "
                + "\(RecoveryPath.surface) holds it, never a note.",
            availability: { _ in .act }),

        // MARK: Commit + undo
        Capability(
            id: .commitTake, verb: "Commit Take", scope: .take,
            doors: [.menuBar, .bottomBar, .palette],
            shortcutLabel: "⌘S", takesAccess: .native,
            unavailableNote: "Nothing to commit here — ⌘S commits a take inside a note.",
            availability: takeFamilyPlusEditableBoards),  // 13b 4D: + compare; 4E: + canvas
        Capability(
            id: .structuralUndo, verb: "Undo Structural Change", scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: "⌥⌘Z", takesAccess: .native,
            unavailableNote: "No structural change to undo.",
            availability: { ctx in ctx.undoAvailable ? .act : .unavailable }),
        // STRUCTURAL REDO (A10), for a structural undo that was an accident.
        // The
        // exact mirror of the undo door, gated on the redo stack: same
        // app scope (structural undo/redo is never a mode's property),
        // same two doors, ⇧⌥⌘Z beside ⌥⌘Z. STRUCTURAL only — ⌘⇧Z stays
        // NSTextView's text redo and the two never interleave.
        Capability(
            id: .structuralRedo, verb: "Redo Structural Change", scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: "⇧⌥⌘Z", takesAccess: .native,
            unavailableNote: "No structural change to redo.",
            availability: { ctx in ctx.redoAvailable ? .act : .unavailable }),
        // THE OFFER DOOR's KEYBOARD ROAD (R-13nb-23). Every AI write receipt
        // carries "Open ›"; this act opens the most recent one's target THIS
        // SESSION — alive after the line fades and under receipt_style off (a
        // chord racing a 6-second fade would be a lying road). App scope,
        // beside its veto (⌥⌘Z) in the Edit menu; grey until an AI write has
        // landed this session. ⌥⌘O's collision sweep is recorded at
        // `EditorCommands.keyEquivalent`. A STANDING ASK to show her
        // something is what it takes first (VX-676), so the fact is "an ask
        // stands, or an AI change has landed" (`MCPDoor.attach` wires it); the
        // verb is kept (PROVISIONAL P-676-7), the note says both.
        Capability(
            id: .showLastAIChange, verb: "Show the AI\u{2019}s Last Change", scope: .app,
            doors: [.menuBar],
            shortcutLabel: "⌥⌘O", takesAccess: nil,
            unavailableNote: "No AI change or ask to show yet \u{2014} nothing a connected client wrote or asked "
                + "to show you has landed this session.",
            availability: { ctx in ctx.aiLastChangeAvailable ? .act : .unavailable }),

        // MARK: Post scope
        Capability(
            id: .sealPost, verb: "Seal / Unseal Note", scope: .post,
            doors: [.bottomBar, .palette],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Sealing acts on an open note — open one first.",
            // The attached-editor arm — a book-inline or pool editor (mode
            // nil, editor attached) seals through its own routed handler; the
            // rule must say so.
            availability: { ctx in
                ctx.writeEditorAttached || ctx.mode != nil ? .act : .unavailable
            }),

        // MARK: Write-editor-scoped menu doors (declared so the menu's
        // rendered set is fully covered by the registry walk)
        Capability(
            id: .previousBlock, verb: "Previous Block", scope: .block,
            doors: [.menuBar],
            shortcutLabel: "⌃⌘↑", takesAccess: nil,
            unavailableNote: "Block-to-block caret jumps live in Write.",
            // Grey while a take panel is up in ANY window: the panel's
            // grey is app-wide, the block verbs' own wrap (P-982-1).
            availability: outsideWritesTakesPanel(writeEditor)),
        Capability(
            id: .nextBlock, verb: "Next Block", scope: .block,
            doors: [.menuBar],
            shortcutLabel: "⌃⌘↓", takesAccess: nil,
            unavailableNote: "Block-to-block caret jumps live in Write.",
            // Grey while a take panel is up in ANY window: the panel's
            // grey is app-wide, the block verbs' own wrap (P-982-1).
            availability: outsideWritesTakesPanel(writeEditor)),
        Capability(
            id: .blockComments, verb: "Comments…", scope: .block,
            doors: [.menuBar, .bottomBar],
            shortcutLabel: "⌘⇧'", takesAccess: .native,
            // VX-793 (P-915-B2-2): the act's ONE refusal — spoken by every
            // board whose door finds no block in reach (the Takes board's
            // `requestComments`, Compare's with no pane holding the ring).
            unavailableNote: "Click into a block first — comments live on the block you're in.",
            // The bars' block menus carry the door in Write/Takes/Lenses, and
            // COMPARE too (VX-793, PROVISIONAL P-915-B2-2), whose cells draw
            // the block's comments in their lane — Comments… and ⌘⇧' open the
            // focused pane's block's panel there, a first comment included.
            // The callout's named rule: the four surfaces whose panes carry a
            // live block.
            availability: takeFamilyPlusCompare),  // NIT-3: the one named rule, not a copy
        // THE COMMENTS PANEL'S OWN DOORS (VX-183). `.surface` acts — each sits
        // on the row whose comment it acts on (the `.restoreTake` /
        // `.deleteNow` shape), so no menu, bar or palette door exists and
        // none may grow without a ruling. The verbs ARE the panel's words
        // (sentence case — the panel renders `verb`, so a word changed here
        // changes there and nowhere else). Available wherever the panel is
        // open: the panel IS
        // the context (`always`, the `.deleteNow` posture); which row shows
        // which door is `CommentsPanelDoors` — per-row state, as data. Every
        // write refuses in the operations' own words (the seal, a race), the
        // panel speaking them (P-2). Keys: ⌘⏎ and ⎋ are the panel's local
        // monitor's (Add/Save and the ⎋ ladder), not menu keys — the
        // composer's hint line says them, so no `shortcutLabel` is declared.
        Capability(
            id: .addComment, verb: "Add", scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A comment is added in its block's comments panel — Comments… (⌘⇧') opens it.",
            availability: always),
        Capability(
            id: .saveComment, verb: "Save", scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A comment is saved where it is edited — its block's comments panel.",
            availability: always),
        Capability(
            id: .revertComment, verb: "Revert", scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Revert puts an edited comment back — in its block's comments panel.",
            availability: always),
        Capability(
            id: .deleteComment, verb: "Delete", scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A comment is deleted from its block's comments panel — it waits under Deleted there.",
            availability: always),
        Capability(
            id: .restoreComment, verb: "Restore", scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "A deleted comment waits under Deleted in its block's comments panel.",
            availability: always),
        // The comment's PURGE door — the evolved rule's letter: purge doors
        // live in trash surfaces, never in the writing flow, and the panel's
        // deleted fold is one (it lists only what is already deleted —
        // R-VX179-3). Confirms every time (the Delete Now posture).
        Capability(
            id: .deleteCommentForever, verb: "Delete forever\u{2026}", scope: .block,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Delete forever lives under Deleted in a block's comments panel — "
                + "only for a comment already deleted, and it asks first.",
            availability: always),
        // The CALLOUT (A13(a) — in Takes/Compare/Lenses, plus a shortcut).
        // The frame is the BLOCK's (takes share it, R16/R27), so every surface
        // that knows which block she is in can set it — no surface is
        // privileged (R118). ⌥⌘C toggles; the submenu's colours/emoji/remove
        // route the same way, and the right-click door carries the rows
        // `CalloutMenu` owns — one transform (`CalloutEditRule`).
        // `takesAccess: .native` — Takes sets the frame right there.
        Capability(
            id: .callout, verb: "Callout", scope: .block,
            doors: [.menuBar, .contextMenu],
            shortcutLabel: "⌥⌘C", takesAccess: .native,
            unavailableNote: "Callout frames go on a block — open a note first.",
            availability: takeFamilyPlusCompare),
        Capability(
            id: .exportCaretBlock, verb: "Export Block as Markdown…", scope: .block,
            doors: [.menuBar],
            shortcutLabel: nil, takesAccess: nil,
            // The note's ONE speaking site is the caret-outside-any-block
            // case (attached editor, open tail) — so it says exactly that.
            unavailableNote: "Put the caret in a block to export it.",
            availability: writeEditor),

        // MARK: In-post find & replace (L6)
        //
        // `takesAccess: nil` and a named place in the registry-walk exemption
        // set, beside `.previousBlock`/`.nextBlock`/`.exportCaretBlock`: these
        // are full-document SURFACE acts, and Takes is not "behind Write"
        // here — the takes-aware act is its own capability
        // (`.replaceAllInEveryTake`, below). The verbs say "in Post" so
        // nothing reads as a rival to ⌘K's "Find Anything…", which searches
        // the whole library. The FIND itself — ⌘F, ⌘G, ⇧⌘G — acts natively
        // on a mounted Takes board too (`findInNote`), so the three leave the
        // exemption and declare `takesAccess: .native`; the replace half and
        // ⌘E stay Write's (R-18l-9 — find-only on the board).
        Capability(
            id: .findInPost, verb: "Find in Note…", scope: .post,
            doors: [.menuBar],
            shortcutLabel: "⌘F", takesAccess: .native,
            unavailableNote: Self.findInNoteNote,
            availability: findInNote),
        Capability(
            id: .findAndReplace, verb: "Find and Replace…", scope: .post,
            doors: [.menuBar],
            shortcutLabel: "⌥⌘F", takesAccess: nil,
            unavailableNote: "Find works in the note editor — open a note in Write (⌘1).",
            availability: findFamily),
        Capability(
            id: .findNext, verb: "Find Next", scope: .post,
            doors: [.menuBar],
            shortcutLabel: "⌘G", takesAccess: .native,
            unavailableNote: Self.findInNoteNote,
            availability: findInNote),
        Capability(
            id: .findPrevious, verb: "Find Previous", scope: .post,
            doors: [.menuBar],
            shortcutLabel: "⇧⌘G", takesAccess: .native,
            unavailableNote: Self.findInNoteNote,
            availability: findInNote),
        Capability(
            id: .useSelectionForFind, verb: "Use Selection for Find", scope: .post,
            doors: [.menuBar],
            shortcutLabel: "⌘E", takesAccess: nil,
            unavailableNote: "Find works in the note editor — open a note in Write (⌘1).",
            availability: findFamily),
        // The takes-aware half. KEYLESS by choice: the Find family's own keys
        // are taken (⌘F/⌥⌘F/⌘G/⇧⌘G/⌘E), and an act that edits takes she
        // cannot see is one to pick deliberately from a menu, not to hit by
        // muscle memory (QUESTIONS #63(f)). It uses the find bar's OWN two
        // strings, so its
        // availability is the family's — where there is no bar there is
        // nothing to replace with.
        Capability(
            id: .replaceAllInEveryTake, verb: "Replace All in Every Take", scope: .post,
            doors: [.menuBar],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Find works in the note editor — open a note in Write (⌘1).",
            availability: findFamily),

        // MARK: Spelling (VX-798)
        //
        // A SwiftUI-lifecycle menu bar carries none of AppKit's Spelling and
        // Grammar items; these two put the macOS-standard pair back, with
        // AppKit's own titles and keys (TextEdit's, Pages', Mail's) — a
        // ONE-TIME check from the keyboard, not only the continuous toggle.
        // App scope, `takesAccess: nil`, availability `always`: the acts are
        // AppKit's (`NSText.showGuessPanel(_:)` / `checkSpelling(_:)`), sent
        // down the RESPONDER CHAIN by `SpellingDoor` — "a text view holds the
        // keyboard" is a fact `CapabilityContext` cannot see and the chain
        // answers exactly (Paste Without Line Breaks' recorded reason). Every
        // live writing surface answers, because each is an `NSTextView`: Write
        // and the inline editors (`EditorTextView`), every pane
        // (`PaneTextView`), the capture boxes (`CaptureNSTextView`), the
        // comment fields, and any text field's field editor. Where nothing in
        // the chain takes the act, the door SPEAKS its note (P-2).
        //
        // ONE-SHOT, never a toggle: neither act writes the per-view flags the
        // A24 level owns (`SpellcheckLevel.apply` — continuous checking paired
        // with completion OFF, the TEXTKIT2 §3 crash pairing), so AppKit's
        // three toggle items are deliberately NOT here.
        //
        // ⌘; and ⌘: bind nothing else: no `;` or `:` chord in the menu table,
        // any `.keyboardShortcut(` site, any key override or local monitor;
        // the system hot keys are ⌃⌥⌘N alone.
        Capability(
            id: .showSpellingPanel, verb: SpellingDoorCopy.showPanelVerb, scope: .app,
            doors: [.menuBar],
            shortcutLabel: "\u{2318}:", takesAccess: nil,
            unavailableNote: SpellingDoorCopy.nothingToCheck,
            availability: always),
        Capability(
            id: .checkSpelling, verb: SpellingDoorCopy.checkDocumentVerb, scope: .app,
            doors: [.menuBar],
            shortcutLabel: "\u{2318};", takesAccess: nil,
            unavailableNote: SpellingDoorCopy.nothingToCheck,
            availability: always),

        // MARK: Formatting (L8; F-1…F-3)
        //
        // Markdown-as-content: these acts insert and remove SYNTAX
        // CHARACTERS in the ordinary text, through the ordinary input path.
        // There is no operation behind them and no schema — under F-1 the
        // markers ARE the text — so their refusals are the editor pipeline's
        // own (a seal, a locked take), spoken where they are found.
        //
        // `takesAccess: .native` and it is literally true: the act runs on
        // whichever surface holds the keyboard, so Takes formats right there
        // and Write is not privileged (R118).
        //
        // ⌘B and ⌘I: no bare-⌘ letter chord binds `b` or `i`, and their
        // shifted neighbours ⌘⇧B (block seams) and ⌘⇧I (the tag act) are the
        // right neighbours to have — the same letter, the plainer gesture.
        // The others ship MENU-FIRST, deliberately: no platform chord for
        // strikethrough/code/headings/lists is standard enough to be obvious,
        // and an invented chord would owe a collision sweep no ruling asked
        // for.
        //
        // **The `.bottomBar` door**: every formatting act carries it,
        // rendered by `FormatBar` in BOTH bottom bars — the acts are
        // `takesAccess: .native`, so a toolbar in Write's bar and not in the
        // boards' would privilege Write exactly where R118 says it must not be.
        Capability(
            id: .formatBold, verb: "Bold", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar],
            shortcutLabel: "⌘B", takesAccess: .native,
            unavailableNote: "Formatting acts on the text you're writing — open a note first.",
            availability: editableText),
        Capability(
            id: .formatItalic, verb: "Italic", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar],
            shortcutLabel: "⌘I", takesAccess: .native,
            unavailableNote: "Formatting acts on the text you're writing — open a note first.",
            availability: editableText),
        Capability(
            id: .formatStrikethrough, verb: "Strikethrough", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Formatting acts on the text you're writing — open a note first.",
            availability: editableText),
        Capability(
            id: .formatCode, verb: "Inline Code", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Formatting acts on the text you're writing — open a note first.",
            availability: editableText),
        // Add Link (L10). MENU-FIRST: the platform's own "add link" chord is
        // ⌘K, which this app binds to Find Anything (R15) — the one chord a
        // reader would guess is the one chord that is taken, and re-pointing ⌘K
        // to serve a text act would break the app's most-used door. No second
        // candidate is standard enough to be obvious (QUESTIONS #50 offers her
        // one).
        Capability(
            id: .formatAddLink, verb: "Add Link", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Formatting acts on the text you're writing — open a note first.",
            availability: editableText),
        // ONE declaration owning a submenu of three sizes — the `.callout`
        // shape. Headings ARE sizes (F-3: arbitrary per-span sizes are not
        // markdown-expressible), so 1/2/3 are shades of one act rather than
        // three acts, and none of them could honestly carry a key.
        Capability(
            id: .formatHeading, verb: "Heading", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Formatting acts on the text you're writing — open a note first.",
            availability: editableText),
        Capability(
            id: .formatBulletList, verb: "Bullet List", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Formatting acts on the text you're writing — open a note first.",
            availability: editableText),
        Capability(
            id: .formatChecklist, verb: "Checklist", scope: .block,
            doors: [.menuBar, .contextMenu, .bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Formatting acts on the text you're writing — open a note first.",
            availability: editableText),
        // **Nesting** — Tab indents a list; ⇧Tab and these two rows outdent.
        // NO `.bottomBar` door, deliberately: Tab and ⇧Tab are the primary
        // door, and the format toolbar is already full.
        //
        // **⌘] / ⌘[ are these two's keys, PROVISIONAL (QUESTIONS #130).**
        // ⌘[/⌘] are **outdent/indent in Apple Notes and in Pages** — Apple's
        // own writing apps, documented in their own shortcut guides — and in
        // Xcode and VS Code; they are **back/forward in Finder and Safari**.
        // There is no HIG rule naming them, so "the platform's back/forward
        // idiom" is true of navigation CHROME and false of the app category
        // this app is in. **Apple Notes resolves the same collision the same
        // way:** ⌘[/⌘] change the list level, and ⌥⌘[/⌥⌘] are its link
        // back/forward — which is exactly where `.navigateBack` /
        // `.navigateForward` live (below).
        //
        // The Tab pair stays the primary door: ⇥ is not a menu key equivalent
        // and must never become one (it would be taken from every control in
        // the app), so it stays in the surfaces' `insertTab`/`insertBacktab`
        // where ⏎'s lives. What these labels add is a key the menu can WEAR —
        // which is what makes the act findable at all.
        Capability(
            id: .formatIndent, verb: "Indent", scope: .block,
            doors: [.menuBar, .contextMenu],
            shortcutLabel: "\u{2318}]", takesAccess: .native,
            unavailableNote: "Formatting acts on the text you're writing — open a note first.",
            availability: editableText),
        Capability(
            id: .formatOutdent, verb: "Outdent", scope: .block,
            doors: [.menuBar, .contextMenu],
            shortcutLabel: "\u{2318}[", takesAccess: .native,
            unavailableNote: "Formatting acts on the text you're writing — open a note first.",
            availability: editableText),

        // MARK: Modes + app scope
        Capability(
            // The span is the BUILD's row (⌘1–⌘6 in Release,
            // where Canvas is gone) — from `PostMode`'s one seam.
            id: .switchMode, verb: "Switch Mode (\(PostMode.keySpan()))", scope: .post,
            doors: [.menuBar],
            shortcutLabel: PostMode.keyLabel(), takesAccess: nil,
            unavailableNote: "Open a note first — the modes live inside a note.",
            availability: { ctx in ctx.mode != nil ? .act : .unavailable }),
        // MARK: The navigation core (W3/A27, W16)
        //
        // The Open strip lives in the SIDEBAR and the keys reach it; back and
        // forward walk the pane's own history.
        //
        // App scope, `takesAccess: nil`: these are WORKSPACE acts, not
        // editing acts — no surface is behind another, exactly as `newPost`
        // and `findAnything` are nobody's mode's property. Their gates are
        // STACK gates (the `structuralUndo`/`structuralRedo` shape), never
        // mode gates: a door that could only be a dead key is grey.
        Capability(
            id: .openNote, verb: "Open Notes (\u{2318}\u{21e7}1\u{2013}9)", scope: .app,
            doors: [.menuBar],
            // One label for the family; the menu wires a key per ordinal
            // (the `switchMode` precedent, and the same walk exemption).
            shortcutLabel: "\u{2318}\u{21e7}1\u{2013}9", takesAccess: nil,
            unavailableNote: "No notes are open yet — open one and it joins the Open list.",
            availability: { ctx in ctx.openNoteCount > 0 ? .act : .unavailable }),
        // Both carry a `.surface` door — the context bar's ← and → — so the
        // bar's own doors are under the walk (`ContextBar.surfaceCapabilities`).
        // The chords are ⌥⌘[ / ⌥⌘], PROVISIONAL (QUESTIONS #130) — the pair
        // **Apple Notes itself uses for back/forward** while its plain brackets
        // change the list level; no other bracket chord in the app carries ⌥.
        //
        // ⌘← / ⌘→ are each act's ALTERNATE key (VX-560), the browser's — NOT
        // a menu key equivalent (that would take line start/end from every
        // text view): `BrowserNavKeyMonitor` acts only while no text holds the
        // keyboard. The menus keep showing ⌥⌘[ / ⌥⌘].
        Capability(
            id: .navigateBack, verb: "Back", scope: .app,
            doors: [.menuBar, .surface],
            shortcutLabel: "\u{2325}\u{2318}[", takesAccess: nil,
            unavailableNote: "Nothing to go back to — this is where you started.",
            availability: { ctx in ctx.canNavigateBack ? .act : .unavailable },
            alternateShortcutLabel: "\u{2318}\u{2190}"),
        Capability(
            id: .navigateForward, verb: "Forward", scope: .app,
            doors: [.menuBar, .surface],
            shortcutLabel: "\u{2325}\u{2318}]", takesAccess: nil,
            unavailableNote: "Nothing to go forward to — you haven't gone back.",
            availability: { ctx in ctx.canNavigateForward ? .act : .unavailable },
            alternateShortcutLabel: "\u{2318}\u{2192}"),
        // **CLOSE NOTE** (VX-287): the focused pane's note leaves the Open
        // list AND the pane moves on — to the next row, else the previous one,
        // else the Library (`WorkspaceModel.closeFocusedNote`; the fallbacks
        // PROVISIONAL). VIEW-ONLY: the note itself is untouched. ⌘W is not
        // ours and stays the system's File ▸ Close (it closes the window).
        // ⌘⇧W binds nothing else in the app; the note-only and quick-note
        // windows bind no W, and the gate below greys the key there (only a
        // FULL window has an Open list).
        //
        // App scope, `takesAccess: nil`: a workspace act like its neighbours.
        Capability(
            id: .closeNote, verb: "Close Note", scope: .app,
            doors: [.menuBar],
            shortcutLabel: "\u{2318}\u{21e7}W", takesAccess: nil,
            unavailableNote: "There's no note in this pane to close — open one and "
                + "\u{2318}\u{21e7}W closes it and moves on to the next.",
            availability: { ctx in
                ctx.windowKind == .full && ctx.focusedPaneShowsNote ? .act : .unavailable
            }),
        // **CLOSE ALL NOTES** (VX-289): every Open row closes; a pane showing a
        // note lands by Close Note's rule — with the list empty, the Library.
        // Two doors: the Open list's right-click
        // (`SidebarView.openListMenuCapabilities`) and the View menu's twin.
        // Keyless. VIEW-ONLY like its sibling. The verb says "Notes" because
        // the bare "Close All" is the system's own File-menu word for closing
        // WINDOWS.
        Capability(
            id: .closeAllNotes, verb: "Close All Notes", scope: .app,
            doors: [.menuBar, .contextMenu],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "No notes are open in this window — the Open list is already empty.",
            availability: { ctx in
                ctx.windowKind == .full && ctx.openNoteCount > 0 ? .act : .unavailable
            }),
        // The SPLIT (W1/A25). The menu door puts the most recently opened
        // OTHER note beside this one; the row doors (`.contextMenu`) put the
        // row she points at. Both refuse the same way when the note is already
        // showing — one rule, one voice: a split never shows one note twice,
        // and Lenses/Compare are the same-note surfaces.
        Capability(
            id: .openBeside, verb: WorkspaceNaming.openBesideVerb, scope: .app,
            // VX-901: `.surface` — the book Index row's ⋯, the note-title
            // table's DERIVED face (`BookIndexColumn`).
            doors: [.menuBar, .contextMenu, .surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "There's no other open note to put beside this one yet — "
                + "open a second note and it can sit alongside.",
            availability: { ctx in ctx.canOpenBeside ? .act : .unavailable }),
        // The sidebar toggle: ⌃⌘S, the platform's own Toggle Sidebar chord
        // (the app's other `s` chords are ⌘S commit and ⌘⇧S save a version).
        Capability(
            id: .toggleSidebar, verb: WorkspaceNaming.toggleSidebarVerb, scope: .app,
            doors: [.menuBar, .surface],
            shortcutLabel: "\u{2303}\u{2318}S", takesAccess: nil,
            unavailableNote: "Only a full window has a sidebar — this one shows a single note.",
            // Only a FULL window has a sidebar — the gate as registry data
            // (P-1), never a per-view if on the menu item. The toolbar door
            // needs no gate: only a full window renders it.
            availability: { ctx in ctx.windowKind == .full ? .act : .unavailable }),
        Capability(
            id: .closeSplit, verb: "Close Split", scope: .app,
            doors: [.menuBar],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "There's no split to close — this window shows one note.",
            availability: { ctx in ctx.paneCount > 1 ? .act : .unavailable }),
        // The note-only window. `always`, and that is the honest declaration
        // rather than a missing gate: the door is rendered ONLY on a note
        // ROW, so its target always exists, and a window can always be
        // opened. The CONTEXT rule is trivial here and the per-TARGET
        // condition is the row's — the `.diffAgainstChosen` /
        // `.showOriginBlock` split (P-2), stated so nobody later reads the
        // `always` as an oversight.
        Capability(
            id: .openInNewWindow, verb: "Open in New Window", scope: .app,
            // VX-901: `.surface` — the book Index row's ⋯, the note-title
            // table's DERIVED face (`BookIndexColumn`).
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "", availability: always),
        // The QUICK NOTE (W5). `always`, and honestly so: a pad can be
        // summoned from anywhere at any time — that is the whole feature. It
        // takes no target and reads no context. The system hot key ⌃⌥⌘N (W26)
        // is another door on the SAME act — the same summon of the same pad
        // (P-1: every act declared exactly once) — wearing its own label
        // because it is its own key on its own mechanism: ⌘⇧N is SwiftUI's,
        // ⌃⌥⌘N is Carbon's.
        Capability(
            id: .quickNote, verb: QuickNoteCopy.verb, scope: .app,
            doors: [.menuBar, .menuBarExtra, .palette, .systemHotKey],
            // ⌘⇧N: no other `n` chord carries shift; the neighbour is ⌘N New
            // Post — ⌘N makes a note, ⌘⇧N pops the pad.
            shortcutLabel: "\u{2318}\u{21e7}N", takesAccess: nil,
            unavailableNote: "", availability: always,
            // ⌃⌥⌘N: no in-app `n` chord carries control or option, and it is
            // free of the system's reserved combinations. Registered with
            // Carbon, it must not SHADOW an in-app chord — pinned by
            // `noSystemChordShadowsAnInAppOneOrAnother`. FB15168205's sandbox
            // regression class is ⌥-only and ⌥⇧ chords; this one carries ⌃
            // and ⌘ and sits outside it.
            systemShortcutLabel: "\u{2303}\u{2325}\u{2318}N"),
        // FILE WITHOUT OPENING (VX-911, PROVISIONAL —
        // `notes/plans/fixes/vx-914-walkthrough-followups.md`): the new-note
        // band's second filing. The note is made through
        // the band's own road (`QuickEntryModel.submit`: the microsyntax, the
        // title chip, the clear-only-what-minted rule) and NOTHING opens: the
        // band clears for the next note and a quiet receipt says where it
        // landed. `.surface` — the band's button, declared with its BUILDER
        // (`QuickEntryBar.surfaceCapabilities`), so the Bookcase's band and the
        // Library's are covered by construction. `always`, honestly so: the
        // door lives only where the band is, and the band is its context.
        //
        // THE KEY: ⌘⏎ —
        // the quick-note pad's own file chord (`QuickNoteView`), so the gesture
        // is one thing on both capture doors. The registry's two Return chords
        // with ⌘ are take acts inside a note — ⌘⏎ Choose This Take and ⌥⌘⏎
        // Move Take into a Block Below — so ⌥⌘⏎ would escape nothing, and ⌘⏎
        // already lives beside Choose Take as a composer-local key (the pad in
        // its own window; the comments panel's Add/Save, its local monitor).
        // So it is NOT a menu key and NOT a window-wide shortcut: the capture
        // box claims ⌘⏎ only while it holds the keyboard and only where its
        // host hands it this act (`CaptureNSTextView.performKeyEquivalent`),
        // and a split window's note pane keeps Choose Take. Declared as the
        // act's ALTERNATE — its only key, reached by its own door rather than a
        // menu key equivalent (VX-563's ⌘↑/⌘↓ shape, VX-824's ⌘1–9) — so the
        // helper (⌘/) shows it.
        Capability(
            id: .fileWithoutOpening, verb: QuickEntryFileCopy.verb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "", availability: always,
            alternateShortcutLabel: "\u{2318}\u{23CE}"),
        // STARS (W4). The gate governs the ⌘K door ONLY: at the shelf
        // or the library there is nothing to star, so a palette row there
        // could only refuse. The ROW doors are not gated by it — a row
        // carries its own target, which is the standing
        // `.diffAgainstChosen` / `.showOriginBlock` split (the CONTEXT rule
        // is the registry's; the per-TARGET condition is the surface's).
        Capability(
            id: .toggleStar, verb: StarCopy.verb, scope: .app,
            // VX-901: `.surface` — the book Index row's ⋯, the note-title
            // table's DERIVED face (`BookIndexColumn`).
            doors: [.contextMenu, .palette, .surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: StarCopy.unavailableNote,
            availability: { ctx in ctx.canStarCurrent ? .act : .unavailable }),
        // The peer column's open door (W16). A `.surface` door on the peer column's own
        // header — the `.unarchiveTake` class: the target is the thing you
        // are pointing at, so no routed context command exists. The CONTEXT
        // rule is Compare's (the board is the only place a peer column
        // exists); the per-column condition — a peer is actually picked —
        // is the surface's, the `.diffAgainstChosen` split (P-2).
        Capability(
            id: .openPeerPost, verb: "Open", scope: .post,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Peer columns live on the Compare board (\u{2318}6).",
            availability: { ctx in ctx.mode == .compare ? .act : .unavailable }),
        // DIVERGE FOR THIS BOOK (W23): one press makes the version and gives
        // it the note's slot in THIS book, the original living on elsewhere
        // (`divergePostForReading`). A `.surface` act on the membership chip's
        // BOOK ROW: the
        // target is the book you point at, which is what makes "this book"
        // unambiguous where a routed menu command would have had to guess.
        // The CONTEXT rule is "a post is open" (the chip lives in its
        // masthead); the per-ROW condition is the surface's — the
        // `.diffAgainstChosen` / `.showOriginBlock` split (P-2).
        // R118 parity is `.native` and it is LITERALLY true rather than an
        // exemption: the chip lives in the post detail's MASTHEAD, which
        // renders above every mode — so Takes reaches this door without a
        // mode switch, exactly as Write does. Write is not privileged here
        // because no mode owns the masthead.
        Capability(
            id: .divergeForBook, verb: DivergeCopy.verb, scope: .post,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Diverging happens inside a note — open one first.",
            availability: { ctx in ctx.mode != nil ? .act : .unavailable }),

        // THE BOOK ASCENT ("open this book, at this note"). Two `.surface`
        // door families for ONE act: the context bar's book icon (one book
        // opens, several list) and the membership chip's book rows. Both point
        // AT a book, which is what makes them `.surface` rather than routed —
        // the `.divergeForBook` reason, and the reason the chip's own rows need
        // no context gate: a row exists only where its book does.
        //
        // The gate is the BAR's case: the icon renders grey with a tooltip on
        // a bookless note (QUESTIONS #55(b)/(g)), and grey is what
        // `.unavailable` draws.
        //
        // `takesAccess: nil` and EXEMPT from the R118 parity table, exactly as
        // `.openPeerPost` is and for the identical reason: this is a
        // NAVIGATION act, not an editing one — no surface is "behind Write"
        // because no surface edits anything here. (Literally so, twice over:
        // the bar sits ABOVE the pane and the chip lives in the masthead, so
        // both doors render over every mode.)
        Capability(
            id: .openBookAtNote, verb: "Open Book at This Note", scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: WorkspaceNaming.ascentUnavailableNote,
            availability: { ctx in ctx.canAscendToBook ? .act : .unavailable }),

        // THE ARRIVALS FACE. Two `.surface` acts on the Arrivals rows
        // (`BookArrivalsList` — their ONE renderer, the review area's rows
        // since VX-821), book scope. `always` for `.archiveNote`'s exact
        // reason: the target is the arrival row the door carries, never
        // derived from whatever mode a pane is in — so `takesAccess: .native`
        // is honest rather than an exemption (Takes is not behind Write where
        // neither owns the row). No key and no palette row: the judgment lives
        // ON the line. The per-row
        // conditions — capacity, a finished book, a row already judged — are
        // the operation's own refusals, spoken on the status seam (P-2).
        Capability(
            id: .seatArrival, verb: ArrivalsCopy.addVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: ArrivalsCopy.unavailableNote,
            availability: always),
        Capability(
            id: .dismissArrival, verb: ArrivalsCopy.dismissVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: ArrivalsCopy.unavailableNote,
            availability: always),
        // THE REVIEW AREA's four bulk doors (VX-821), rendered by
        // `BookArrivalsReview` alone (the header's pair, the bar's pair over
        // the pick). `always` and `.native` for the arrival doors' exact
        // reason (the surface carries its book, never a mode). No key and no
        // palette row: ⏎ / ⌫ are the review's own surface-local keys over the
        // same acts (the pick, else the walked row), recorded here rather than
        // as helper chords. Dismiss all asks once (the guard where undo is
        // absent; no judgment act registers ⌥⌘Z). The per-row refusals are the
        // ops'.
        Capability(
            id: .addAllArrivals, verb: ArrivalsReviewCopy.addAllVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: ArrivalsCopy.unavailableNote,
            availability: always),
        Capability(
            id: .dismissAllArrivals, verb: ArrivalsReviewCopy.dismissAllVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: ArrivalsCopy.unavailableNote,
            availability: always),
        Capability(
            id: .addSelectedArrivals, verb: ArrivalsReviewCopy.addSelectedVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: ArrivalsCopy.unavailableNote,
            availability: always),
        Capability(
            id: .dismissSelectedArrivals, verb: ArrivalsReviewCopy.dismissSelectedVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: ArrivalsCopy.unavailableNote,
            availability: always),

        // THE RULE EDITOR: one door on the shelf row's menu, for gatherings AND
        // books (a book's rule IS its intake). Book scope, `always`,
        // `takesAccess: .native` for the arrival doors' exact reason: the row
        // carries its target, never a mode. No key and no palette row. The Book
        // Settings sheet's Collecting section renders it too, as its "Edit…"
        // door (`.surface`) — the rule editor's door from inside the book. Same
        // act, a second door family.
        Capability(
            id: .editRule, verb: RuleEditorCopy.editVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: RuleEditorCopy.unavailableNote,
            availability: always),
        // THE TWO STRENGTHENING DOORS: both on the shelf row's menu of a
        // GATHERING, `always` for `.editRule`'s reason (the row carries its
        // target). Bind's other road opens the SAME confirm and is not a door
        // of its own in this table: the teaching moment is an OFFER on the
        // status seam, the kind the `.divergeForBook` toast precedent never
        // declared as a door. The per-target condition — a finished gathering
        // refuses a bind — is the op's, and the menu hides the door there
        // (P-2).
        Capability(
            id: .bindIntoBook, verb: BindCopy.bindVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BindCopy.bindUnavailable,
            availability: always),
        Capability(
            id: .makeBookFromGathering, verb: BindCopy.spawnVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BindCopy.spawnUnavailable,
            availability: always),

        // THE BOOK'S STATE DOORS (R-13ic-3). Two door families per act: the
        // shelf
        // row's menu (`.contextMenu`) and the Book Settings sheet's STATE
        // section (`.surface` — the sheet points at its own book). `always`
        // for `.editRule`'s exact reason: the row and the sheet each carry
        // their target, never a mode — so `takesAccess: .native` is honest
        // rather than an exemption. WHICH of each pair renders for a given
        // book is DATA, `BookStateDoorSet.rendered(for:)` (finished ⇒ Reopen,
        // sealed ⇒ Unseal and no Reopen, owned ⇒ Stop Owning, a gathering ⇒
        // the finish pair only — Seal and Own refuse a gathering, P-2). The
        // per-target refusals that remain (owning a finished or sealed book)
        // are the operation's own, spoken in `BookStateCopy.refusal`.
        Capability(
            id: .finishBook, verb: BookStateCopy.finishVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookStateCopy.unavailableNote,
            availability: always),
        Capability(
            id: .reopenBook, verb: BookStateCopy.reopenVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookStateCopy.unavailableNote,
            availability: always),
        Capability(
            id: .sealBook, verb: BookStateCopy.sealVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookStateCopy.unavailableNote,
            availability: always),
        Capability(
            id: .unsealBook, verb: BookStateCopy.unsealVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookStateCopy.unavailableNote,
            availability: always),
        Capability(
            id: .ownBook, verb: BookStateCopy.ownVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookStateCopy.unavailableNote,
            availability: always),
        Capability(
            id: .unownBook, verb: BookStateCopy.unownVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookStateCopy.unavailableNote,
            availability: always),
        // DELETE A BOOK to the Trash (R-13ic-4). Its renderers: the shelf
        // row's menu ("Delete Book") and the rule editor's gathering gate
        // ("Delete this gathering…" — the `.surface` door, its target the
        // sheet's own gathering); the owned book's two-choice confirm and the
        // settings sheet's door extend THIS declaration. `always`, the
        // row/sheet carries its target.
        Capability(
            id: .deleteBook, verb: BookStateCopy.deleteVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookStateCopy.unavailableNote,
            availability: always),
        // BOOK ARCHIVE (R-13ie-1). Archive: the Bookcase row's
        // menu (`.contextMenu`) and the Book Settings sheet's State section
        // (`.surface`). Unarchive: the Archived surface's book rows and the
        // sheet (`.surface` — an archived book is never on the Bookcase).
        // `always` for `.editRule`'s reason (every renderer carries its
        // book); WHICH renders is DATA — `BookArchiveDoorSet` (archived ⇒
        // Unarchive, else Archive; Delete beside either — VX-436).
        // The archive acts' own refusals (already archived / not archived)
        // are the operations', spoken through the shared table.
        Capability(
            id: .archiveBook, verb: BookStateCopy.archiveVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookStateCopy.unavailableNote,
            availability: always),
        Capability(
            id: .unarchiveBook, verb: BookStateCopy.unarchiveVerb, scope: .book,
            // `.contextMenu` — the book row menu beyond
            // the Bookcase (`BookRowMenu`) renders it on an archived book
            // (the Archived surface's rows, an archived starred book).
            doors: [.surface, .contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookStateCopy.unavailableNote,
            availability: always),
        // THE MEMBERSHIP CHOICE. Two `.surface` acts, two renderers each: the
        // ONE choice sheet (`MembershipChoiceSheet` — hosted by the chip's
        // Add, the Pool's add, the shelf row's drop, Manage Notes…) and the
        // Arrivals rows (`BookArrivalsList` — the judgment arms on an
        // owned book's or an owned-elsewhere note's bell). `always` for
        // `.seatArrival`'s reason: the sheet and the row carry their pair,
        // never a mode — so `takesAccess: .native` is honest. The per-pair
        // refusals (a finished target, a finished book Move would leave, a
        // full book) are the operations' own, spoken on the status seam.
        Capability(
            id: .copyIn, verb: MembershipChoiceCopy.copyInVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: MembershipChoiceCopy.unavailableNote,
            availability: always),
        Capability(
            id: .moveIn, verb: MembershipChoiceCopy.moveInVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: MembershipChoiceCopy.unavailableNote,
            availability: always),
        // THE REMOVE/RELEASE DOOR. Two
        // door families: the book's note-row CONTEXT menus (the navigator's
        // and Outline's rows — `BookView`) and the sidebar note box's book
        // context (`SidebarNoteBox`), and the `.surface` rows that carry their
        // book (the chip's rows, the Index row's ⋯ menu, Manage Notes…).
        // `always`: every renderer carries its note AND its book; the per-pair
        // refusals (a finished or sealed book) are the op's, named for the
        // book with its road (`BookStateCopy.refusal`). The verb is the plain
        // book's; an owned book's renderers say `RemoveFromBookCopy.verb`.
        Capability(
            id: .removeFromBook, verb: RemoveFromBookCopy.removeVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: RemoveFromBookCopy.unavailableNote,
            availability: always),
        // PIN TO TOP (VX-803): `.removeFromBook`'s shape — ONE
        // act, its verb the membership's ("Pin to Top" / "Unpin",
        // `PinNoteCopy.verb(pinned:)`). The book's note-row CONTEXT menus (the
        // navigator's and Outline's rows — `BookView`; the Book Panel's note
        // menu — `BookPanelView`) and the Index row's ⋯ menu (`.surface` —
        // `BookIndexColumn`). `always`: every renderer carries its note AND its
        // book (and renders on books only — a gathering holds no membership);
        // a finished or sealed book's refusal is the op's, named with its road.
        Capability(
            id: .pinNoteInBook, verb: PinNoteCopy.pinVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: PinNoteCopy.unavailableNote,
            availability: always),
        // MOVE TO LANE (VX-1037): `.pinNoteInBook`'s
        // shape — the book's note-row CONTEXT menus (the navigator's, Outline's
        // header and card, the List row — `BookNoteTitleMenu`) and the Index
        // row's ⋯ (`.surface`, the derived face). `always`: every renderer
        // carries its note AND its gathering, and draws only on a gathering
        // WITH lanes (P-2 — the table's `hasLanes` fact); every refusal it can
        // meet is the planner's own reason through the one table, and the
        // tag-removing case is her ask (R-1036-32), never a refusal.
        Capability(
            id: .moveNoteToLane, verb: BookLanesCopy.moveVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookLanesCopy.moveUnavailableNote,
            availability: always),
        // MAKING AND CHANGING LANES (VX-1037): the heading's right-click
        // (`.contextMenu` — `BookView.laneMenu`), the settings sheet's Lanes
        // section (`.surface` — `BookSettingsSheet.lanesSection`), and Move Up
        // / Move Down on the lanes lists' row menus (`.contextMenu` — Gathering
        // Settings' rows and New Gathering's, the row drag's twins). `always`:
        // every renderer carries its gathering and its lane, and draws only on
        // a gathering (Move Up / Move Down only where the lane can move — P-2);
        // the op's refusals speak through the one table.
        Capability(
            id: .renameLane, verb: BookLanesCopy.renameVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookLanesCopy.editNote, availability: always),
        Capability(
            id: .editLaneRule, verb: BookLanesCopy.editRuleVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookLanesCopy.editNote, availability: always),
        Capability(
            id: .moveLaneUp, verb: BookLanesCopy.moveUpVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookLanesCopy.editNote, availability: always),
        Capability(
            id: .moveLaneDown, verb: BookLanesCopy.moveDownVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookLanesCopy.editNote, availability: always),
        Capability(
            id: .removeLane, verb: BookLanesCopy.removeVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookLanesCopy.editNote, availability: always),
        Capability(
            id: .addLane, verb: BookLanesCopy.addVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookLanesCopy.editNote, availability: always),
        Capability(
            id: .addLanesForTagFamily, verb: BookLanesCopy.familyVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookLanesCopy.editNote, availability: always),
        // DUPLICATE BOOK…: the shelf row's menu, books only (a gathering has no
        // duplicate op — the menu hides it, P-2). `always` for `.editRule`'s
        // reason (the row carries its target); the per-book shape (owned ⇒
        // with copies only) is the door's word and its sheet's fixed checkbox;
        // a taken name is the name guard's refusal, said in the sheet.
        Capability(
            id: .duplicateBook, verb: DuplicateBookCopy.verb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: DuplicateBookCopy.unavailableNote,
            availability: always),
        // THE BOOK ROW'S FOUR DOORS (VX-829) — Rename…, Manage Notes…,
        // Length & Extent… and Use as Daily Journal. Each
        // is drawn by the ONE book row menu table (`BookRowMenuTable`) on both
        // faces — the Bookcase row and every row beyond it — never the
        // shelf-placement family. `always` for `.editRule`'s reason: every
        // renderer carries its book; WHICH books draw them is DATA in the
        // table (books only; the designation on a journal-trait book), and
        // the per-book refusals (a taken name, a finished book's extents, a
        // designee gone meanwhile) are the operations' own, spoken.
        Capability(
            id: .renameBook, verb: BookRowMenuCopy.renameVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookRowMenuCopy.unavailableNote,
            availability: always),
        Capability(
            id: .manageBookNotes, verb: BookRowMenuCopy.manageNotesVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookRowMenuCopy.unavailableNote,
            availability: always),
        Capability(
            id: .setBookExtent, verb: BookRowMenuCopy.extentVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookRowMenuCopy.unavailableNote,
            availability: always),
        Capability(
            id: .useAsDailyJournal, verb: BookRowMenuCopy.useAsDailyJournalVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookRowMenuCopy.unavailableNote,
            availability: always),
        // THE BOOKCASE. Every act
        // below carries its target on the thing she points at (a shelf name,
        // a section header, a book row), so `always` is honest for
        // `.editRule`'s reason; the per-target conditions are DATA the menus
        // read (Move to Start hides on the first shelf, Send to Top/Bottom
        // render only in "my order" — the placing mode), never a mode of
        // this table. The strip's renderers declare them in
        // `BookcaseStrip.contextMenuCapabilities` / `.surfaceCapabilities`;
        // the book row's in `ShelfView.contextMenuCapabilities`.
        Capability(
            id: .newShelf, verb: BookcaseCopy.newShelfVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookcaseCopy.unavailableNote,
            availability: always),
        Capability(
            id: .renameShelf, verb: BookcaseCopy.renameShelfVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookcaseCopy.unavailableNote,
            availability: always),
        Capability(
            id: .setShelfGlyph, verb: BookcaseCopy.setGlyphVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookcaseCopy.unavailableNote,
            availability: always),
        Capability(
            id: .makeDefaultShelf, verb: BookcaseCopy.makeDefaultVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookcaseCopy.unavailableNote,
            availability: always),
        Capability(
            id: .moveShelfToStart, verb: BookcaseCopy.moveToStartVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookcaseCopy.unavailableNote,
            availability: always),
        Capability(
            id: .moveShelfToEnd, verb: BookcaseCopy.moveToEndVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookcaseCopy.unavailableNote,
            availability: always),
        Capability(
            id: .deleteShelf, verb: BookcaseCopy.deleteShelfVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookcaseCopy.unavailableNote,
            availability: always),
        Capability(
            id: .moveBookToShelf, verb: BookcaseCopy.moveToShelfVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookcaseCopy.unavailableNote,
            availability: always),
        Capability(
            id: .sendBookToTop, verb: BookcaseCopy.sendToTopVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookcaseCopy.placingUnavailableNote,
            availability: always),
        Capability(
            id: .sendBookToBottom, verb: BookcaseCopy.sendToBottomVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookcaseCopy.placingUnavailableNote,
            availability: always),
        // THE BOOK PANEL. Its door is the note masthead's book
        // icon (`.surface`, the inspector cluster beside the tray, scraps and
        // references — the panel's own declaration in `PostDetailView`);
        // `noteScoped` for the tray's reason (a note must be open). The
        // structure doors are the panel's row menus (`BookPanelView`) — the
        // menu twins of its drags — `always` for `.editRule`'s reason (each
        // row carries its note, its chapter and its book); the per-target
        // conditions (a chapter's first note has no Move Up; a book read in a
        // stamp order shows no hand position) are DATA the menu reads
        // (`BookPanelBrain`), and a finished book's refusal is the op's own,
        // spoken with its road (QUESTIONS #25(b)'s precedent).
        Capability(
            id: .showBookPanel, verb: BookPanelCopy.showVerb, scope: .post,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookPanelCopy.unavailableNote,
            availability: noteScoped),
        // `.surface` — the book Index row's ⋯ menu renders it too (that menu's
        // doors are `.surface`, the remove door's precedent); the navigator's
        // and Outline's rows are `.contextMenu`.
        Capability(
            id: .fileNoteInChapter, verb: BookPanelCopy.fileInChapterVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookPanelCopy.structureUnavailableNote,
            availability: always),
        Capability(
            id: .moveNoteUpInBook, verb: BookPanelCopy.moveNoteUpVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookPanelCopy.structureUnavailableNote,
            availability: always),
        Capability(
            id: .moveNoteDownInBook, verb: BookPanelCopy.moveNoteDownVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookPanelCopy.structureUnavailableNote,
            availability: always),
        Capability(
            id: .moveChapterUpInBook, verb: BookPanelCopy.moveChapterUpVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookPanelCopy.structureUnavailableNote,
            availability: always),
        Capability(
            id: .moveChapterDownInBook, verb: BookPanelCopy.moveChapterDownVerb, scope: .book,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookPanelCopy.structureUnavailableNote,
            availability: always),
        // The gathering's honest door (§20): "Remove the #tag" — the chip's
        // gathering rows, one per rule tag the note wears.
        Capability(
            id: .removeRuleTag, verb: RemoveFromBookCopy.removeTagVerb(path: "tag"),
            scope: .post,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: RemoveFromBookCopy.removeTagUnavailableNote,
            availability: always),
        // THE COLLECTING PANE'S DOORS and THE FILTER BAR's save.
        // `.openBookSettings`: two door families — the Bookcase row's menu
        // (`.contextMenu`) and the book masthead's gear (`.surface`, the book's own
        // door; its target is the book on screen). `.setJournalTrait`: the
        // sheet's Collecting row (`.surface`). `.saveFilterAsGathering`: the
        // Index filter bar's word (`.surface`). All `always` for `.editRule`'s
        // reason — each renderer carries its book, never a mode; the per-book
        // refusals (the daily Journal's constitutive trait, a finished book,
        // a malformed gathering rule) are the operations' own, spoken.
        Capability(
            id: .openBookSettings, verb: CollectingCopy.openVerb, scope: .book,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: CollectingCopy.openUnavailableNote,
            availability: always),
        // The book masthead's 🔍 (R-13o-14), its one renderer.
        Capability(
            id: .searchThisBook, verb: "Search This Book\u{2026}", scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "", availability: always),
        // VX-217 — a new note born inside a gathering: the navigator foot and
        // the Outline flow's end (`.surface`). `always` for `.editRule`'s
        // reason — each renderer carries its gathering; where the act can't
        // land the door GREYS and says why (R-VX214-3), and the op refuses
        // with the same words (`GatheringMint.Blocker.reason`).
        Capability(
            id: .newNoteInGathering, verb: GatheringNoteDoorCopy.verb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: GatheringNoteDoorCopy.unavailableNote, availability: always),
        // ⌥⌘N mints a member of the book the KEY window's focused pane shows
        // (VX-570), in any book mode (Index included), through the ONE act
        // that book's own foot door runs —
        // "+ new note" (`newPostInReading`), "+ new entry" on a journal-trait
        // book (`newEntry`), and on a gathering the planner's note
        // (`.newNoteInGathering`'s act, `newPostInGathering`). Its refusals
        // are those doors' own, the operations layer's words on the book's
        // line (a finished book, a full one, a rule a new note can't match).
        // Doors: the File menu beside New Note (`.menuBar`), ⌘K (`.palette`),
        // and the book foot's and Outline flow's "+ new note"/"+ new entry"
        // (`.surface` — `BookView.surfaceCapabilities`).
        // Grey wherever the focused pane shows no book (P-2) — a note in its
        // own pane is not a book context.
        //
        // `takesAccess: nil`, EXEMPT from the R118 parity table for
        // `.openBookAtNote`'s reason, one step over: a BOOK-surface act. Its
        // context is the book view, which carries no post mode, so no note
        // mode can be "behind" another here — Write is as grey as Takes.
        //
        // **⌥⌘N** reads as the ⌥ "deliberate variant" of ⌘N: a new note,
        // placed somewhere chosen. The app's other `n` chords are ⌘N (New
        // Note) and ⌘⇧N (the quick note); the system hot key ⌃⌥⌘N is a
        // different chord (`noSystemChordShadowsAnInAppOneOrAnother` holds the
        // pair apart).
        Capability(
            id: .newNoteInBook, verb: "New Note in This Book", scope: .book,
            doors: [.menuBar, .palette, .surface],
            shortcutLabel: "\u{2325}\u{2318}N", takesAccess: nil,
            unavailableNote: "New Note in This Book makes a note inside the book you have open "
                + "\u{2014} open a book first.",
            availability: { ctx in ctx.focusedPaneShowsBook ? .act : .unavailable }),
        // VX-1039: a chapter's own "+" on the
        // outline page's chapter heading (`.surface` — `BookView`'s
        // `chapterMintDoor`), the book's one mint act at that chapter's end,
        // landed live. `always` for `.newNoteInGathering`'s reason — the
        // renderer carries its book and its chapter, and is drawn only where it
        // can act (a finished book draws no mint door — P-2); what it can still
        // meet (a full book, the chapter deleted meanwhile) is the operations
        // layer's refusal, spoken on the book's line.
        Capability(
            id: .newNoteInChapter, verb: ChapterMintDoorCopy.verb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: ChapterMintDoorCopy.unavailableNote, availability: always),
        // VX-1037 (L-7) — a lane's own "+" (`.surface` — `LaneMintDoor` on the
        // lane's page heading, navigator row and List heading). `always` for
        // `.newNoteInGathering`'s reason: each renderer carries its gathering
        // and its lane, is drawn ALWAYS and greys with the planner's reason
        // where the mint can't land (R-VX214-3); the op refuses in the same
        // words before minting.
        Capability(
            id: .newNoteInLane, verb: BookLanesCopy.mintVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookLanesCopy.mintUnavailableNote, availability: always),
        // VX-1040 (D-1) — the book's order saved (`setReadingSort`): the dial's
        // saving picks (a gathering, a non-manual book), its Save row and the
        // hand-ordered look's masthead door (`.surface` — `BookView`'s
        // `orderControl` / `lookDoors`). `always`: the renderer carries its
        // book, and a FINISHED book draws no save at all (its dial only looks —
        // `BookOrderPick`); the op's refusal speaks on the book's line.
        Capability(
            id: .saveBookOrder, verb: BookOrderDialCopy.saveVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookOrderDialCopy.unavailableNote, availability: always),
        // ⌘↑/⌘↓ step between notes while reading, document start/end while
        // editing (VX-563): the book's key monitor is the ONE door (`.surface`
        // — `BookView` renders it, `BookNoteStepKeyMonitor`); NO menu item and
        // so no `shortcutLabel` (a ⌘↑ menu key would take document start from
        // every text view — VX-560's reason); the keys are
        // `alternateShortcutLabel`s, shown in the helper. The gate is the
        // focused pane showing a
        // book; WHICH modes step (Outline, Read, Book — never Index) and that
        // no text holds the keyboard is the monitor's pure rule
        // (`BookNoteStep.direction`). The note is empty: no dispatch reaches
        // these (the monitor exists only inside a book view) — the
        // directly-wired idiom (`.lockLibraryNow`).
        Capability(
            id: .previousNoteInBook, verb: "Previous Note in This Book", scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "",
            availability: { ctx in ctx.focusedPaneShowsBook ? .act : .unavailable },
            alternateShortcutLabel: "\u{2318}\u{2191}"),
        Capability(
            id: .nextNoteInBook, verb: "Next Note in This Book", scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "",
            availability: { ctx in ctx.focusedPaneShowsBook ? .act : .unavailable },
            alternateShortcutLabel: "\u{2318}\u{2193}"),
        Capability(
            id: .setJournalTrait, verb: CollectingCopy.journalTraitVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: CollectingCopy.openUnavailableNote,
            availability: always),
        Capability(
            id: .saveFilterAsGathering, verb: BookFilterCopy.saveVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: BookFilterCopy.unavailableNote,
            availability: always),
        // The archived line's Unarchive (the target is the row the door
        // carries — `.archiveNote`'s `.native` precedent; the Library's
        // Archived view's row is its second renderer), and a gathering's
        // hide-owned row (book scope — the sheet carries its target).
        Capability(
            id: .unarchiveNote, verb: ArchivedLineCopy.unarchiveVerb, scope: .post,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: ArchivedLineCopy.unavailableNote,
            availability: always),
        Capability(
            id: .setReadingHideOwned, verb: CollectingCopy.hideOwnedVerb, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: CollectingCopy.openUnavailableNote,
            availability: always),
        // WINGS. The switcher's acts carry their target (the
        // current wing — Rename/Delete render only on an ADDITIONAL wing,
        // DATA the menu reads, never a mode of this table), so `always` is
        // honest for `.editRule`'s reason; app scope (a wing is above every
        // book and note). The note doors carry their row (`.archiveNote`'s
        // `.native` precedent) and render only while another wing exists
        // (P-2 — a door that can never act is not drawn).
        Capability(
            id: .newWing, verb: WingCopy.newWingVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: WingCopy.unavailableNote,
            availability: always),
        Capability(
            id: .renameWing, verb: WingCopy.renameWingVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: WingCopy.unavailableNote,
            availability: always),
        Capability(
            id: .deleteWing, verb: WingCopy.deleteWingVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: WingCopy.unavailableNote,
            availability: always),
        // `.palette` (VX-377): ⌘K reaches Move/Copy to Wing on the FOCUSED
        // note. The row doors still carry their own row and draw by their own
        // rule (another wing exists — `WingNoteDoors`); the AVAILABILITY below
        // is the target-less door's gate (the `.toggleStar` / `.newNoteInBook`
        // split): a pane showing a note, and another wing to go to. A pane
        // showing a BOOK is the book move's context, never the note's, so the
        // two identical "Move to Wing" verbs never list together. ⌘K lists
        // these rows only where they act (`WingPaletteDoors.lists` — P-2).
        //
        // `.menuBar` with the chord (VX-632 — ⌥⌘L Move to Wing…, ⇧⌥⌘L Copy to
        // Wing…, the deliberate ⌥ variants of ⌘L Switch Wing), under the SAME
        // gate as the ⌘K row. ⌥⌘L is ONE View-menu item for the two Move acts
        // — the note's on a note pane, the book's on a book pane (`WingChords`
        // — never two identical items); a grey chord SPEAKS (`OneWingChord`).
        Capability(
            id: .moveNoteToWing, verb: WingCopy.moveToWingVerb, scope: .post,
            // `.bottomBar` — the note ▾ menu in both bars (R6-2's grammar);
            // `.surface` — the book Index row's ⋯, the note-title table's
            // DERIVED face (`BookIndexColumn`, VX-901).
            doors: [.contextMenu, .bottomBar, .palette, .menuBar, .surface],
            shortcutLabel: "\u{2325}\u{2318}L", takesAccess: .native,
            unavailableNote: WingCopy.noteUnavailableNote,
            availability: noteWingDoor),
        Capability(
            id: .copyNoteToWing, verb: WingCopy.copyToWingVerb, scope: .post,
            // `.bottomBar` — the note ▾ menu in both bars (R6-2's grammar);
            // `.surface` — the book Index row's ⋯, the note-title table's
            // DERIVED face (`BookIndexColumn`, VX-901).
            doors: [.contextMenu, .bottomBar, .palette, .menuBar, .surface],
            shortcutLabel: "\u{21E7}\u{2325}\u{2318}L", takesAccess: .native,
            unavailableNote: WingCopy.noteUnavailableNote,
            availability: noteWingDoor),
        // The book-move half (R-13id-6). The book door carries its row (the
        // note doors' `.native` precedent) and renders only while another wing
        // exists — the daily Journal included (`WingBookMoveDoor.drawn` —
        // DATA, P-2); the bulk door carries the current wing and renders only
        // on an ADDITIONAL one. `.palette` on the FOCUSED book (or gathering):
        // the target-less door's gate is a pane showing a book and another
        // wing; the per-target half is the row door's own
        // `WingBookMoveDoor.drawn`, which ⌘K's listing reads too. `.menuBar` —
        // the SAME View-menu item as the note's Move ("Move to Wing…", ⌥⌘L),
        // which runs THIS act on a book pane (`WingChords`). No
        // `shortcutLabel` of its own: the key table keeps one owner per chord
        // (its collision pins), so ⌥⌘L is declared and wired once, on the
        // note's act — the item's key — and reaches the book's act through that
        // one item, by focus. `.surface` — the Book Settings sheet's State
        // section draws the act as its wing row (the sheet carries its book),
        // from the row door's own `WingBookMoveDoor.drawn`.
        Capability(
            id: .moveBookToWing, verb: WingCopy.moveToWingVerb, scope: .book,
            doors: [.contextMenu, .palette, .menuBar, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: WingCopy.bookUnavailableNote,
            availability: { ctx in
                ctx.focusedPaneShowsBook && ctx.wingCount > 1 ? .act : .unavailable
            }),
        Capability(
            id: .moveWingContents, verb: WingCopy.moveEverythingVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: WingCopy.unavailableNote,
            availability: always),
        // VX-1088 — Settings ▸ Wings' own acts, `.setTagColor`'s shape: app
        // scope, always available as an act, each acting on the card it sits
        // on (or the pane's one Starred choice), the pane their only
        // renderer. The note is where the acts live, spoken by a door that
        // could not act; the refusal road is the operation's own
        // (`wingNotFound`, `invalidTint`). The reorder's context menu is
        // its keyboard road (Move Up / Move Down).
        Capability(
            id: .reorderWing, verb: WingsPaneCopy.reorderVerb, scope: .app,
            doors: [.surface, .contextMenu],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: WingsPaneCopy.home,
            availability: always),
        Capability(
            id: .setWingColor, verb: WingsPaneCopy.colourVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: WingsPaneCopy.home,
            availability: always),
        Capability(
            id: .setWingInAllWings, verb: WingsPaneCopy.allWingsVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: WingsPaneCopy.home,
            availability: always),
        Capability(
            id: .setWingInAllStarred, verb: WingsPaneCopy.allStarredVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: WingsPaneCopy.home,
            availability: always),
        Capability(
            id: .setStarredScope, verb: WingsPaneCopy.starredScopeVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: WingsPaneCopy.home,
            availability: always),
        // VX-1041 — the All Wings Library's door: drawn only while a second
        // wing exists (the switcher's own rule — `WingSwitcherMenu`), so the
        // note is said only by a door that could not act.
        Capability(
            id: .showAllWings, verb: WingCopy.showAllWingsVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: WingCopy.showAllWingsUnavailable,
            availability: { ctx in ctx.wingCount > 1 ? .act : .unavailable }),

        Capability(
            id: .newPost, verb: "New Note", scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: "⌘N", takesAccess: nil,
            unavailableNote: "", availability: always),
        Capability(
            id: .todaysEntry, verb: "Today's Entry", scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: "⌘J", takesAccess: nil,
            unavailableNote: "", availability: always),
        Capability(
            id: .findAnything, verb: "Find Anything…", scope: .app,
            doors: [.menuBar],
            shortcutLabel: "⌘K", takesAccess: nil,
            unavailableNote: "", availability: always),
        // THE IMPORT DOOR of the Variorum document format (R-13n-8): a file
        // becomes a note in the Pool, a FOLDER becomes a book (its folders its
        // chapters), one press of ⌥⌘Z undoes the lot (R-13n-6). The verb says
        // no "Files" because a folder is the point. Three renderers of ONE act:
        // File ▸ Import…, ⌘K, and the Bookcase's drop (`.surface` —
        // `ShelfView.surfaceCapabilities`), which lights only while a drag
        // carries files (the false-offer rule).
        Capability(
            id: .importFiles, verb: "Import\u{2026}", scope: .app,
            doors: [.menuBar, .palette, .surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "", availability: always),
        // COPY FULL TEXT (R-13n-11): the note in the document format,
        // onto the clipboard. Post-scoped and available wherever a note is
        // (`noteScoped`); with none in reach the palette row speaks the note
        // below (P-2). Reads only — the export pin.
        Capability(
            // The verb never says "for AI" — the act is for anyone; the id
            // keeps its minting name.
            id: .copyForAI, verb: "Copy full text", scope: .post,
            doors: [.bottomBar, .palette],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: "Copy full text copies the note you have open \u{2014} open one first.",
            availability: noteScoped),
        // EXPORT NOTE (VX-125): Copy full text's text written to a `.md` file
        // through the ONE serializer (`NoteExport`). Its doors are Copy full
        // text's grammar plus the File menu beside Export Library…: File ▸
        // Export Note… (`.menuBar`), ⌘K (`.palette`), both `note ▾` menus
        // (`.bottomBar` — R6-2) and the sidebar's note rows. `noteScoped` —
        // Copy full text's own rule.
        //
        // **⌥⌘S** is the ⌥ variant of ⌘S: save this note OUT, as a file. ⇧⌘E
        // is Extract Selection, and ⌥⌘E / ⇧⌥⌘E would read as the ⌥ variants of
        // ⌘E (Use Selection for Find) and ⌘⇧E (Extract). The app's other `s`
        // chords are ⌘S, ⌘⇧S and ⌃⌘S, and
        // `EditorTextView.performKeyEquivalent` matches bare ⌘S only.
        //
        // `.contextMenu` — the sidebar's note rows (the Open list's and
        // Starred's — VX-425), each carrying its own row's note; the context
        // rule below governs the menu, palette and bar doors only (the
        // `.toggleStar` / `.openInNewWindow` split).
        Capability(
            id: .exportNote, verb: "Export Note\u{2026}", scope: .post,
            // VX-901: `.surface` — the book Index row's ⋯, the note-title
            // table's DERIVED face (`BookIndexColumn`).
            doors: [.menuBar, .palette, .bottomBar, .contextMenu, .surface],
            shortcutLabel: "\u{2325}\u{2318}S", takesAccess: .native,
            unavailableNote: "Export Note writes the note you have open to a file \u{2014} open one first.",
            availability: noteScoped),
        // EXPORT WORKING COPY: the whole note as one file (`WorkingCopyExport`),
        // Export Note's neighbour in every group that draws it, under the same
        // availability rule. The door opens the sheet and the file follows its
        // Export…. No key: an invented chord would owe a collision sweep nobody
        // asked for (PROVISIONAL with its words,
        // `notes/plans/vx-24/sitting-2-the-screens.html` §7).
        Capability(
            id: .exportWorkingCopy, verb: WorkingCopyExportCopy.verb, scope: .post,
            doors: [.menuBar, .palette, .bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: WorkingCopyExportCopy.unavailableNote,
            availability: noteScoped),
        // PUBLISH: the note as a file for readers (`PublishAct`), right after
        // Export Working Copy in every group that draws it, under the same
        // availability rule, and with no key for the same reason (PROVISIONAL
        // with its words, `notes/plans/vx-24/sitting-2-the-screens.html` §7).
        Capability(
            id: .publish, verb: PublishCopy.verb, scope: .post,
            doors: [.menuBar, .palette, .bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: PublishCopy.unavailableNote,
            availability: noteScoped),
        // SHIFT DATE A DAY EARLIER (VX-587, R-805-3): a dated note's
        // `entry_date` one day back, the receipt naming the new date
        // (`EntryDateShift`, the ONE act). Doors: both `note ▾` menus
        // (`.bottomBar` — R6-2, drawn on a dated note: the row carries its own
        // note and reads its date), ⌘K (`.palette`, LISTED only while the
        // mounted note has a date), and File ▸ with ⌥⌘J (`.menuBar`). Gate: a
        // detail is mounted and its note has a date (`noteHasEntryDate` — the
        // `.compareWithLatestVersion` shape).
        //
        // **⌥⌘J** is the ⌥ "deliberate variant" of ⌘J (Today's Entry), the
        // ⌥⌘Z / ⌥⌘N / ⌥⌘S idiom: ⌘J opens the day's entry, ⌥⌘J dates the note
        // a day earlier — the late-night backfill pair. No other `j` chord
        // exists in the app. Its menu door is File's note group, grey by this
        // gate (no mounted dated note).
        Capability(
            id: .shiftEntryDateEarlier, verb: EntryDateShiftCopy.verb, scope: .post,
            doors: [.menuBar, .bottomBar, .palette],
            shortcutLabel: "\u{2325}\u{2318}J", takesAccess: .native,
            unavailableNote: EntryDateShiftCopy.unavailableNote,
            availability: { ctx in ctx.mode != nil && ctx.noteHasEntryDate ? .act : .unavailable }),
        Capability(
            id: .exportLibrary, verb: "Export Library…", scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "", availability: always),
        Capability(
            id: .toggleSeams, verb: "Toggle Block Seams", scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: "⌘⇧B", takesAccess: nil,
            unavailableNote: "", availability: always),
        Capability(
            id: .helper, verb: "Shortcuts & Dictionary", scope: .app,
            doors: [.menuBar],
            shortcutLabel: "⌘/", takesAccess: nil,
            unavailableNote: "", availability: always),
        // The field guide's door (R113): replace wholesale after a spoken
        // confirm; idempotent; fire-and-DO (it seeds AND opens the fresh
        // book). The door names the book it restores — the field guide; the
        // tour is the onboarding tutorial (VX-602).
        Capability(
            id: .restoreTutorial, verb: "Restore Field Guide…", scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "", availability: always),
        // The Prince's restore (VX-633) — the same
        // mint-what's-missing road; the verb follows the one name constant
        // (the Jekyll door's spelling), and the front note names it verbatim
        // (`PrinceSeedTests` pins the match).
        Capability(
            id: .restorePrinceBook,
            verb: "Restore \u{201C}\(SampleLibraryPrinceBook.name)\u{201D}",
            scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "", availability: always),
        // Sherlock's restore — mint-what's-missing, never a replace, so no
        // confirm. The door names its BOOK, the Jekyll/Prince doors' idiom —
        // each seeded book restores on its own (R-105-4); the verb follows the
        // one name constant, lowercase (R-13s-38).
        Capability(
            id: .restoreSampleLibrary,
            verb: "Restore \u{201C}\(SampleLibrarySeeder.bookName)\u{201D}",
            scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "", availability: always),
        // The takemania book's restore (R-18l-11) — the same
        // mint-what's-missing road; the verb follows the one name constant
        // (R-13s-38).
        Capability(
            id: .restoreJekyllBook,
            verb: "Restore \u{201C}\(SampleLibraryJekyllBook.name)\u{201D}",
            scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "", availability: always),
        // VX-105 (R-105-8): the readme's restore — the book doors' idiom,
        // the verb following the one title constant (lowercase, her word).
        Capability(
            id: .restoreReadme,
            verb: "Restore \u{201C}\(ReadmeSeeder.title)\u{201D}",
            scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "", availability: always),
        // The classics gathering's restore (R-13s-37) — adopt-or-mint on
        // Welcome; the verb's wording PROVISIONAL (P-U1b-3).
        Capability(
            id: .restoreClassicsGathering,
            verb: "Restore the \u{201C}\(SampleLibraryWelcome.classicsGatheringName)\u{201D} Gathering",
            scope: .app,
            doors: [.menuBar, .palette],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "", availability: always),

        // The tour's one entry (R-13s-2). Its verb IS the
        // Help menu's name for it (`TourOfferCopy.menuTitle`; the offer
        // card's help-road sentence reads THIS row's verb, so the three can
        // never drift). Doors: the offer card's "yes" (`.surface` — the band
        // card) and Help ▸ Take the Tour (`.menuBar`) — both run
        // `RootView.startTour()`, the engine's real entry (step 1, no resume —
        // Q12). No palette
        // row: the palette's acts are `ShellActions`', and the tour's entry
        // deliberately stays the shell's two doors.
        Capability(
            id: .takeTour, verb: TourOfferCopy.menuTitle, scope: .app,
            doors: [.surface, .menuBar],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "", availability: always),

        // MARK: Data safety (Settings ▸ Data Safety)
        // The `.deleteNow` shape exactly: `.surface`, app scope, always
        // available as an ACT, with the per-gesture condition living on the
        // pane. See the declaration comments in `Capability.swift` for why
        // there are three and why none of them wears a palette door.
        Capability(
            id: .backUpNow, verb: "Back Up Now…", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Backing up lives in Settings ▸ Data Safety.",
            availability: always),
        Capability(
            id: .chooseBackupFolder, verb: "Choose Folder…", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "The backup folder is picked in Settings ▸ Data Safety.",
            availability: always),
        Capability(
            id: .forgetBackupFolder, verb: "Stop Copying There", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "There is no second backup folder to stop copying to.",
            availability: always),
        // The decrypted export — the
        // passphrase (Castle, or Standard with one set) and a chosen
        // destination are the pane's own conditions.
        Capability(
            id: .exportPlaintextLibrary, verb: "Choose Where…", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "The unencrypted export lives in Settings ▸ Data Safety.",
            availability: always),
        // The HAND-OFF: the travelling folder pair — File's door and Data
        // Safety's twin render the ONE act; reveal-in-Finder at completion.
        // The verb IS `LibraryOpenCopy.handOffDoor` — both faces render THIS
        // declaration, so the copy constant is the one source of truth; the
        // equality pin in CapabilityRegistryTests enforces it.
        Capability(
            id: .handOffLibrary, verb: LibraryOpenCopy.handOffDoor, scope: .app,
            doors: [.menuBar, .surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "The travelling copy is made while your library is open — "
                + "File ▸ Send Library to Another Mac…, or Settings ▸ Data Safety.",
            availability: always),
        // VX-79: the search index's two doors — the
        // backup acts' shape exactly (`.surface` only, app scope, always
        // available as an ACT; the one-flight condition is the row's own).
        // Their verbs are the row's words' ONE home (`DataSafetyCopy`).
        Capability(
            id: .checkSearchIndex, verb: DataSafetyCopy.searchIndexCheckDoor, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: DataSafetyCopy.searchIndexDoorsLiveThere,
            availability: always),
        Capability(
            id: .rebuildSearchIndex, verb: DataSafetyCopy.searchIndexRebuildDoor, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: DataSafetyCopy.searchIndexDoorsLiveThere,
            availability: always),

        // MARK: Diagnostics (Settings ▸ Diagnostics, R-13r-5)
        // The Data Safety shape: `.surface`, app scope, always available as
        // an ACT, the per-report condition living on the card. See the
        // declaration comment in `Capability.swift` for why neither wears a
        // palette or menu door.
        Capability(
            id: .sendCrashReport, verb: "Send Report\u{2026}", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Crash reports are sent from Settings \u{25B8} Diagnostics, "
                + "where you can read them first.",
            availability: always),
        Capability(
            id: .deleteCrashReport, verb: "Delete Report", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Crash reports are deleted from Settings \u{25B8} Diagnostics.",
            availability: always),
        // VX-221 — Settings ▸ Tags' delete: the row's trash + its context
        // row, ONE confirm (`TagDeletion`). `takesAccess: nil` on the
        // Diagnostics precedent (not an editing act).
        Capability(
            id: .deleteTag, verb: "Delete Tag\u{2026}", scope: .app,
            doors: [.contextMenu, .surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Tags are deleted from Settings \u{25B8} Tags.",
            availability: always),
        // VX-840: the sweep — `.deleteTag`'s home and shape, one door: the
        // pane's foot, drawn only while the wing holds an unused tag (its
        // label the count — P-2). The note
        // is the act's own refusal, spoken when a race left nothing to take.
        Capability(
            id: .deleteUnusedTags, verb: TagManagerCopy.sweepVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: TagManagerCopy.nothingLeftToDelete,
            availability: always),
        // VX-1150: a tag's colour — `.deleteTag`'s home and shape, one door:
        // each row's swatch (its popover the twelve defaults, "none", a
        // custom hex and the colour well). The note is where the act lives,
        // spoken by a door that could not act (P-2's refusal road is the op's
        // own `tagNotFound`).
        Capability(
            id: .setTagColor, verb: TagManagerCopy.colourVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: TagManagerCopy.colourHome,
            availability: always),

        // MARK: The MCP door (Settings ▸ MCP, R-13n-4/5)
        // The Diagnostics shape: `.surface`, app scope, always available as
        // an ACT, each acting on the row it sits on. See the declaration
        // comment in `Capability.swift` for why none wears a palette or menu
        // door. The words are the pane's register (direct and technical —
        // R-13n-5); "Copy setup command" is R-13nb-5's.
        Capability(
            id: .mcpApproveClient, verb: "Approve\u{2026}", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Connection requests are approved in Settings \u{25B8} MCP.",
            availability: always),
        Capability(
            id: .mcpDenyClient, verb: "Deny", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Connection requests are denied in Settings \u{25B8} MCP.",
            availability: always),
        // VX-515 (PROVISIONAL words): the client row's door ADDS a grant (the
        // sheet with its client, nothing replaced), so it is named for that —
        // never the replace verb, "Change…".
        Capability(
            id: .mcpChangeClientAccess, verb: MCPPaneCopy.sharePlaceVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "A client's places are shared in Settings \u{25B8} MCP.",
            availability: always),
        // VX-515: Shared with AI's own add door — THE sheet asking WHO, nothing
        // pre-filled, nothing replaced (her candidate's words, MB-2).
        Capability(
            id: .mcpShareAnotherPlace, verb: MCPPaneCopy.shareAnotherPlaceVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Places are shared in Settings \u{25B8} MCP \u{25B8} Shared with AI.",
            availability: always),
        Capability(
            // Its OWN verb — the act is a deny (the
            // client shut out AND every grant it holds revoked, P-13nb-U1-5),
            // never the grant row's "Revoke"; the ellipsis because it asks
            // first. PROVISIONAL, her copy pass.
            id: .mcpRevokeClient, verb: "Deny\u{2026}", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "A client is denied in Settings \u{25B8} MCP.",
            availability: always),
        Capability(
            id: .mcpRevokeGrant, verb: "Revoke", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Sharing with AI is revoked in Settings \u{25B8} MCP.",
            availability: always),
        // VX-274: ONE act — the pane's setup menu
        // (Claude Code · Codex · Any MCP client, `MCPSetupClient`) chooses
        // WHAT it copies; choosing is view state, never a second act.
        Capability(
            id: .mcpCopySetupCommand, verb: "Copy setup command", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "The setup command is in Settings \u{25B8} MCP.",
            availability: always),
        Capability(
            id: .mcpGrantAccess, verb: "Grant", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "Access is granted from Settings \u{25B8} MCP.",
            availability: always),
        // The ask sheet's answer — its one renderer is the sheet, which
        // carries the ask it answers.
        Capability(
            id: .mcpAnswerAsk, verb: "Answer", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            // The sheet never arrives by itself.
            unavailableNote: "A client's ask is answered on its own sheet \u{2014} open it from the ask's "
                + "icon, or from Settings \u{25B8} MCP \u{25B8} Waiting.",
            availability: always),
        // THE PRIVATE MARK (R-13nb-4). The note's row: post-scoped
        // and available wherever a note is (`noteScoped` — Copy full text's
        // own rule; the bars render it in NOTE contexts only, never on a
        // scraps group). The book's: the settings sheet's State row (books
        // only — a gathering refuses `wrongReadingKind`, so it never renders).
        // The in-note indicator's LOCK popover renders the same toggle — its
        // `.surface` door (VX-164). VX-641:
        // the RENDER gate, applied where the rows render (the share doors'
        // precedent below): the library has EVER had an MCP client, or the note
        // or book is already marked (`MCPLibraryClients.showsPrivateRow` — the
        // pane's one fact); the indicator's popover draws only with an approved
        // client, so the gate holds there by construction.
        Capability(
            id: .markNotePrivate, verb: PrivateMarkCopy.rowWords, scope: .post,
            doors: [.bottomBar, .surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: PrivateMarkCopy.noNoteNote,
            availability: noteScoped),
        Capability(
            id: .markBookPrivate, verb: PrivateMarkCopy.rowWords, scope: .book,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: PrivateMarkCopy.bookSheetNote,
            availability: always),
        // "Allow AI here" (R-13n-11): the Private
        // row's neighbour, the same post scope and note-only availability.
        Capability(
            id: .mcpAllowHere, verb: PrivateMarkCopy.allowHere, scope: .post,
            doors: [.bottomBar],
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: PrivateMarkCopy.allowHereNoNote,
            availability: noteScoped),
        // GRANT FROM WHERE YOU ARE (VX-156 — the case's own comment carries
        // the family). The row and
        // surface doors carry their TARGET (the row, the pick, the book, the
        // place the icon sits on), so their availability is `always`; their
        // render gate is VX-272's (an approved client exists — the window's
        // road), applied where they render (P-2: no door, never a dead one).
        Capability(
            id: .mcpShareHere, verb: MCPShareCopy.shareVerb, scope: .app,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: MCPShareCopy.zeroState,
            availability: always),
        Capability(
            id: .mcpShareNotes, verb: "Share Selected Notes with AI\u{2026}", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "\u{2318}-click notes in the Library to pick what to share.",
            availability: always),
        Capability(
            id: .mcpShareBook, verb: MCPShareCopy.shareButton, scope: .book,
            doors: [.surface],
            // R118: Book Settings is the same sheet from every mode — Takes is
            // never behind Write here (`.markBookPrivate`'s declaration).
            shortcutLabel: nil, takesAccess: .native,
            unavailableNote: MCPShareCopy.zeroState,
            availability: always),
        // ⌥⌘A — the note the mounted detail holds (`CommandRouter
        // .activePostID`, set with `activeMode`): available wherever a post
        // detail is mounted, natively in Takes (R118). THE COLLISION SWEEP is
        // recorded at `EditorCommands.keyEquivalent`.
        Capability(
            id: .mcpShareThisNote, verb: MCPShareCopy.shareThisNote, scope: .post,
            doors: [.menuBar],
            shortcutLabel: "\u{2325}\u{2318}A", takesAccess: .native,
            unavailableNote: MCPShareCopy.shareThisNoteUnavailable,
            availability: { ctx in ctx.mode != nil ? .act : .unavailable }),
        Capability(
            id: .mcpShowSharing, verb: MCPShareCopy.showSharingVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: MCPShareCopy.zeroState,
            availability: always),
        Capability(
            id: .mcpChangeGrant, verb: MCPShareCopy.change, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "A grant is changed from the place it reaches, or in Settings \u{25B8} MCP.",
            availability: always),
        // ASKS WAIT QUIETLY. The glyph and Waiting's
        // row each carry their ask, so `always` is honest; the glyph renders
        // only while that ask waits (P-2 — a calm target draws nothing).
        // Waiting's re-bind row (VX-258). Each row carries its
        // waiting setup, so `always` is honest; the row renders only while
        // the setup waits (P-2). "Don't allow" is the ask sheet's own word
        // (`MCPAskCopy.dontAllow`), one source. PROVISIONAL words (VX-234).
        Capability(
            id: .mcpAllowRebind, verb: "Allow", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "A client's new setup waits for you in Settings \u{25B8} MCP \u{25B8} Waiting.",
            availability: always),
        Capability(
            id: .mcpDeclineRebind, verb: MCPAskCopy.dontAllow, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "A client's new setup waits for you in Settings \u{25B8} MCP \u{25B8} Waiting.",
            availability: always),
        // VX-676 — the STANDING ASK's two doors (a client's show_in_app that
        // landed as an offer): each item carries its ask, so `always` is
        // honest; they render only while an ask stands (P-2 — a calm seam
        // draws nothing). PROVISIONAL words (VX-234).
        Capability(
            id: .mcpTakeShowAsk, verb: MCPShowOfferCopy.takeVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "A client's ask to show you something opens from its line at the bottom of the "
                + "window, or with \u{2325}\u{2318}O.",
            availability: always),
        Capability(
            id: .mcpDismissShowAsk, verb: MCPShowOfferCopy.dismissVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "A client's ask to show you something is dismissed from its line at the bottom "
                + "of the window.",
            availability: always),
        // VX-679 — the sidebar section's
        // two row doors: each row carries its request, so `always` is honest;
        // they render only while a row exists (P-2 — an empty trail draws no
        // section at all). PROVISIONAL words (P-809-14).
        Capability(
            id: .mcpOpenTrailPlace, verb: MCPTrailCopy.openVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: MCPTrailCopy.unavailableNote,
            availability: always),
        Capability(
            id: .mcpShowTrailDetails, verb: MCPTrailCopy.detailsVerb, scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: MCPTrailCopy.unavailableNote,
            availability: always),
        // VX-874 — her hand on
        // the section: each door carries its row or its section, rendered only
        // while a row is drawn (P-2), so `always` is honest. PROVISIONAL words
        // (P-874-4).
        Capability(
            id: .mcpDismissTrailEntry, verb: MCPTrailCopy.dismissVerb, scope: .app,
            doors: [.surface, .contextMenu],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: MCPTrailCopy.unavailableNote,
            availability: always),
        Capability(
            id: .mcpClearTrail, verb: MCPTrailCopy.clearVerb, scope: .app,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: MCPTrailCopy.unavailableNote,
            availability: always),
        Capability(
            id: .mcpSetTrailDial, verb: MCPTrailCopy.dialVerb, scope: .app,
            doors: [.contextMenu],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "What the sidebar lists of a client\u{2019}s activity is set in Settings "
                + "\u{25B8} MCP.",
            availability: always),
        Capability(
            id: .mcpOpenAsk, verb: "Answer\u{2026}", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "A client's ask waits at its icon on the thing it names, and in "
                + "Settings \u{25B8} MCP \u{25B8} Waiting.",
            availability: always),
        // ⌥⌘, — the MCP room's chord (the brief §6, recommended and nodded):
        // Settings' own chord with the ⌥ "deliberate variant" her ceremony
        // chords carry. Always acts (the pane is always there to open). THE
        // COLLISION SWEEP is recorded at `EditorCommands.keyEquivalent`.
        Capability(
            id: .mcpSettings, verb: "MCP Settings\u{2026}", scope: .app,
            doors: [.menuBar],
            shortcutLabel: "\u{2325}\u{2318},", takesAccess: nil,
            unavailableNote: "", availability: always),
        // ⌘L — THE WING SWITCHER (VX-157). App-wide like ⌘K (it opens in the
        // window that can show it); the masthead word's cycling click is its
        // `.surface` door. THE COLLISION SWEEP is recorded at
        // `EditorCommands.keyEquivalent`.
        //
        // With ONE wing the switcher's only outcome is closing it, so the act
        // is unavailable (P-2, PROVISIONAL P-13nc-SB-2) — grey on the View
        // menu — and the note says where another wing comes from (the
        // masthead applies P-2 to that case too: with one wing the word does
        // not cycle).
        //
        // The "in ‹wing›" label (VX-644) — the window toolbar's, beside New
        // Note (`RootView`) — joins the `.surface` renderers: its press is
        // THIS act in its window (`ShellActions.openWingSwitcher` — ⌘L's
        // sheet; with one wing the note spoken, as ⌘L's chord does). The
        // quick-entry bars carry no twin of it (VX-738).
        Capability(
            id: .switchWing, verb: WingCopy.switchWingVerb, scope: .app,
            doors: [.menuBar, .surface],
            shortcutLabel: "\u{2318}L", takesAccess: nil,
            unavailableNote: WingCopy.switchWingUnavailable,
            availability: { ctx in ctx.wingCount > 1 ? .act : .unavailable }),
        // **⌘1–⌘9: WINGS FROM THE KEYBOARD** (VX-824) — contextual: inside a
        // note the keys stay the mode row; everywhere else ⌘N goes to wing N
        // in her order (`WingOrder` — Home first until she places it), landing
        // on its Bookcase
        // (VX-833 — the deliberate road).
        //
        // `.surface`, the alternate label, no menu item — VX-563's shape: the
        // door is the full window's key monitor (`WingNumberKeyMonitor`),
        // because a menu key equivalent would take ⌘1–⌘7 from the mode row. The
        // availability is the mode row's MIRROR (no note detail in the focused
        // pane); the monitor adds the keyboard half of Q-B1
        // (a writing surface holding the keys passes the chord on) — a fact
        // about the first responder no context can carry (VX-560's
        // `textIsFirstResponder` precedent). With one wing ⌘1 is Home's
        // Bookcase (P-828-1); a number no wing answers is the
        // monitor's spoken refusal (P-828-1 (i), `WingCopy.noWingAtNumber`), so
        // the note here is empty — no dispatch ever speaks it (the
        // directly-wired idiom, `.lockLibraryNow`).
        //
        // The app's other digit chords are the mode row's ⌘1–⌘n (the
        // contextual partner, by design) and the Open list's ⌘⇧1–⌘⇧9 (⇧ —
        // never this chord: the classifier demands ⌘ alone); ⌘1–⌘9 are not
        // reserved by the system.
        Capability(
            id: .goToWing, verb: "Go to Wing", scope: .app,
            doors: [.surface],
            shortcutLabel: nil, takesAccess: nil,
            unavailableNote: "",
            availability: { ctx in ctx.mode == nil ? .act : .unavailable },
            alternateShortcutLabel: "\u{2318}1\u{2013}9"),
        // Lock Library Now (VX-451) — the File menu's item and the Protection pane render THIS declaration (the verb is
        // the one constant, so both faces say the same words). The per-gesture condition (only where the library can
        // lock — Castle) is each door's own (`canLock`; the Castle-only section): `always` as an act, the Data Safety
        // precedent. The chord ⌃⌘L is DECLARED here, with its row in the ⌘/ helper. The note is EMPTY: the act is
        // `always` and no router dispatch reaches it — both doors call the lock directly — so a note here could never
        // be spoken; the registry's own idiom for a directly-wired door (`.mcpSettings`, `.newPost`, `.findAnything`).
        Capability(
            id: .lockLibraryNow, verb: ProtectionCopy.lockNowLabel, scope: .app,
            doors: [.menuBar, .surface],
            shortcutLabel: "\u{2303}\u{2318}L", takesAccess: nil,
            unavailableNote: "", availability: always),
    ]

    // MARK: - Lookup

    private static let byID: [CapabilityID: Capability] =
        Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    static func capability(_ id: CapabilityID) -> Capability {
        guard let capability = byID[id] else {
            preconditionFailure("undeclared capability \(id)")  // CaseIterable walk pins totality
        }
        return capability
    }

    static func availability(
        _ id: CapabilityID, in context: CapabilityContext
    ) -> Capability.Availability {
        capability(id).availability(context)
    }

    /// Menu/bar enablement: anything but `.unavailable` (an `.actElsewhere`
    /// door is enabled — invoking performs the choreography).
    static func isEnabled(_ id: CapabilityID, in context: CapabilityContext) -> Bool {
        availability(id, in: context) != .unavailable
    }

    static func doored(_ door: Capability.Door) -> Set<CapabilityID> {
        Set(all.filter { $0.doors.contains(door) }.map(\.id))
    }

    // MARK: - The router's honest fallback speech

    /// What an unhandled dispatch says (no surface consumed the command in
    /// this context). Sourced from the capability's declared note — real
    /// refusals, never invented per-site.
    static func unhandledNote(for command: RoutedCommand, context: CapabilityContext) -> String {
        let id: CapabilityID
        switch command {
        case .takes(let takes):
            switch takes {
            case .toggleFan: id = .showTakes
            case .closeAll: id = .closeAllTakes
            case .branch: id = .newTake
            case .blank: id = .blankTake
            case .blankChoose: id = .blankTakeAsChosen
            case .choose: id = .chooseTake
            case .stepPrev: id = .previousTake
            case .stepNext: id = .nextTake
            case .archive: id = .archiveTake
            case .saveLens: id = .saveChoicesAsLens
            }
        case .structural(let act):
            switch act {
            case .divide: id = .divide
            case .extract: id = .extract
            case .makeBlock: id = .makeBlock
            case .merge: id = .merge
            // The ceremony doors speak their own note.
            case .divideWithCeremony: id = .divideWithCeremony
            case .mergeWithCeremony: id = .mergeWithCeremony
            }
        case .deleteInEveryTake: id = .deleteInEveryTake
        case .commit: id = .commitTake
        case .addBlockAtEnd: id = .addBlockAtEnd
        case .insertBlockBelow: id = .insertBlockBelow
        case .deleteBlock: id = .deleteBlock
        case .archiveBlock: id = .archiveBlock
        case .toggleSeal: id = .sealPost
        case .comments: id = .blockComments
        case .callout: id = .callout
        case .pageFan: id = .pageFanBack
        case .copyAllTakes: id = .copyAllTakes
        case .takeToBlockBelow: id = .takeToBlockBelow
        case .takesToBlocks: id = .takesToBlocks
        case .showOriginBlock: id = .showOriginBlock
        case .showBlockHistory: id = .showBlockHistory
        case .showNoteVersions: id = .showNoteVersions
        case .saveNoteVersion: id = .saveNoteVersion
        case .showNoteTray: id = .showNoteTray
        case .exportBlock: id = .exportCaretBlock
        case .adjacentBlock(let step): id = step < 0 ? .previousBlock : .nextBlock
        case .find(let action):
            switch action {
            case .show: id = .findInPost
            case .showReplace: id = .findAndReplace
            case .next: id = .findNext
            case .previous: id = .findPrevious
            case .useSelection: id = .useSelectionForFind
            case .replaceAllInEveryTake: id = .replaceAllInEveryTake
            }
        }
        return capability(id).unavailableNote
    }
}
