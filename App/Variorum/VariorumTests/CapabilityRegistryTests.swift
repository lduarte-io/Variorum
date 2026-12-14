//
//  CapabilityRegistryTests.swift
//  VariorumTests
//
//  Phase 13b, Stage 1b — the REGISTRY WALK (P-1): every declared door is
//  rendered by its surface and every rendered door is declared; no act is
//  unavailable in every context; the R118 parity table holds (every editing
//  capability reaches Takes natively or via move-and-execute — Write is
//  never the privileged surface). This is what keeps the capability matrix
//  green BY CONSTRUCTION instead of by audit.
//

import Foundation
import SwiftUI  // 13c R2-2: the shortcut pin reads KeyEquivalent/EventModifiers
import Testing
@testable import Variorum

@MainActor
@Suite("Capability registry walk (13b 1b, P-1)")
struct CapabilityRegistryTests {
    /// The sampled context space: every mode (editor attached and not),
    /// plus the no-post surfaces, with and without undo.
    private static var sampledContexts: [CapabilityContext] {
        var contexts: [CapabilityContext] = []
        for mode in PostMode.allCases {
            for attached in [false, true] {
                contexts.append(CapabilityContext(
                    mode: mode, writeEditorAttached: attached, undoAvailable: false))
            }
        }
        contexts.append(CapabilityContext(mode: nil))
        contexts.append(CapabilityContext(mode: nil, writeEditorAttached: true))  // book/pool editor
        // QoL batch 3 (L6): the post detail's own editor — the one surface
        // that owns a scroll view, and therefore the only one the find family
        // can act on. Without this context the walk's
        // `noActIsUnavailableInEveryContext` could never see them act.
        contexts.append(CapabilityContext(
            mode: .write, writeEditorAttached: true, writeEditorOwnsScrollView: true))
        // 13c 2B: a takes board mounted OUTSIDE a post detail (the book
        // spread's takes page) — the context in which `mode` says nothing
        // and the board's own attachment is the truth.
        contexts.append(CapabilityContext(mode: nil, takesBoardAttached: true))
        contexts.append(CapabilityContext(mode: nil, undoAvailable: true))
        // 13c 1B (A10): the redo stack is the second app-scope gate.
        contexts.append(CapabilityContext(mode: nil, redoAvailable: true))
        // 13f batch 3 (W3/A27 + W16): the WORKSPACE gates — the third
        // family of app-scope stack gates, beside undo and redo. Without
        // this context the navigation core would be `.unavailable`
        // everywhere the walk looks, exactly as the find family was before
        // its own context joined.
        contexts.append(CapabilityContext(
            mode: nil, openNoteCount: 3, canNavigateBack: true, canNavigateForward: true))
        // 13f batch 4 (W1/A25): the SPLIT's gates, the same family — one
        // needs a note to put beside, the other needs a split to close.
        contexts.append(CapabilityContext(
            mode: nil, openNoteCount: 2, paneCount: 2, canOpenBeside: true))
        // 13f batch 6 (W4): the STAR gate. Its own context rather than a
        // field on one of the three above, because it is not a stack gate:
        // it asks what the focused pane is SHOWING (a note or a book), and
        // the three workspace gates ask how deep a stack is. Without it
        // `.toggleStar` would read `.unavailable` everywhere the walk looks
        // — the same hole the find family and the navigation core each
        // opened before their own contexts joined.
        contexts.append(CapabilityContext(mode: nil, canStarCurrent: true))
        // 13e E11 (the ASCENT): its own context, the `canStarCurrent` family —
        // a fact about what the pane is SHOWING (this note is in a book), not
        // a stack depth. Without it `.openBookAtNote` would read
        // `.unavailable` everywhere the walk looks, the same hole the find
        // family, the navigation core and the star door each opened before
        // their own contexts joined.
        contexts.append(CapabilityContext(mode: nil, canAscendToBook: true))
        // 18o U1 (17e (12)): the WINDOW gate — a fact about the window she is
        // in (the key window is a FULL one), not a stack depth or what a pane
        // shows. Without it `.toggleSidebar` would read `.unavailable`
        // everywhere the walk looks — the hole every gate above opened before
        // its own context joined.
        contexts.append(CapabilityContext(mode: nil, windowKind: .full))
        // 13n-b U4 (justified edit, the ritual): the AI-last-change gate — a
        // session fact (an MCP write landed), not a mode; without it
        // `.showLastAIChange` would read `.unavailable` everywhere.
        contexts.append(CapabilityContext(mode: nil, aiLastChangeAvailable: true))
        // 13n-c Stage B R1 B6 (justified edit, the ritual): the WING gate — a
        // fact about the library (it has a second wing), not a mode; without
        // it `.switchWing` (⌘L, grey with one wing — P-2) would read
        // `.unavailable` everywhere the walk looks.
        contexts.append(CapabilityContext(mode: nil, wingCount: 2))
        // VX-287 / VX-289 (justified edit, the ritual): the CLOSE gates — a
        // FULL window whose focused pane shows a note (Close Note, ⌘⇧W) and a
        // full window with an open row (Close All Notes). Facts about the
        // window and what its pane shows, never a mode; without them both
        // read `.unavailable` everywhere the walk looks (the VX-283 U1 batch
        // measured exactly that, red, before this line).
        contexts.append(CapabilityContext(mode: nil, focusedPaneShowsNote: true, windowKind: .full))
        contexts.append(CapabilityContext(mode: nil, openNoteCount: 1, windowKind: .full))
        // VX-570 (the VX-439 run — A JUSTIFIED EDIT, the VX-283 line's class):
        // ⌥⌘N's gate is what the focused pane SHOWS (a book), never a mode;
        // without this context it reads `.unavailable` everywhere the walk looks.
        contexts.append(CapabilityContext(mode: nil, focusedPaneShowsBook: true))
        // VX-377 (the VX-620 run, batch 4 — A JUSTIFIED EDIT, the VX-570 line's
        // class): ⌘K's Move/Copy to Wing act on what the focused pane SHOWS
        // (a note; a book) AND need another wing — two non-mode facts at
        // once; without these contexts the three read `.unavailable`
        // everywhere the walk looks.
        contexts.append(CapabilityContext(mode: nil, focusedPaneShowsNote: true, wingCount: 2))
        contexts.append(CapabilityContext(mode: nil, focusedPaneShowsBook: true, wingCount: 2))
        // VX-440 batch 1 (A JUSTIFIED EDIT, the VX-570 line's class): "Compare
        // with Latest Version" acts where a note's detail is mounted AND that
        // note has a saved moment — a fact about the NOTE, never a mode alone;
        // without this context it reads `.unavailable` everywhere the walk looks.
        contexts.append(CapabilityContext(mode: .write, noteHasSavedVersion: true))
        // VX-587 (the VX-805 run — A JUSTIFIED EDIT, the VX-440 line's class):
        // "Shift date a day earlier" acts where a note's detail is mounted AND
        // that note has a date — a fact about the NOTE, never a mode alone;
        // without this context it reads `.unavailable` everywhere the walk looks.
        contexts.append(CapabilityContext(mode: .write, noteHasEntryDate: true))
        return contexts
    }

    @Test func everyCapabilityIsDeclaredExactlyOnceWithAVerbAndADoor() {
        #expect(CapabilityRegistry.all.count == CapabilityID.allCases.count,
                "every id has exactly one declaration")
        #expect(Set(CapabilityRegistry.all.map(\.id)).count == CapabilityID.allCases.count)
        for capability in CapabilityRegistry.all {
            #expect(!capability.verb.isEmpty, "\(capability.id) has a verb")
            #expect(!capability.doors.isEmpty, "\(capability.id) has at least one door")
        }
    }

    @Test func noActIsUnavailableInEveryContext() {
        for capability in CapabilityRegistry.all {
            let reachable = Self.sampledContexts.contains {
                capability.availability($0) != .unavailable
            }
            #expect(reachable, "\(capability.id) can act SOMEWHERE")
        }
    }

    // MARK: - R118: the Takes parity table

    @Test func everyEditingCapabilityDeclaresItsTakesAccess() {
        // Editing capabilities = block/take/post scopes. App-scope acts and
        // the Write-caret navigation/identity doors are exempt by
        // declaration (takesAccess nil), and that exemption is EXPLICIT.
        // `.renameLens` (13b 3D): lens machinery's ONE home is the Lenses
        // tab (R65/R86) — the act is Lenses-scoped by ruling, so Takes
        // parity doesn't apply (Write has no lens door either; no surface
        // is privileged over another).
        // `.tagBlock` (13b 4D — N32(c)): scraps live OUTSIDE the post-mode
        // row (Blocks area / ScrapsPanel / canvas cards) — no editing mode
        // is privileged over another, the renameLens class.
        // 13c R2-2 (A13(a)): `.callout` LEFT this list — the frame is the
        // BLOCK's and takes share it (R16/R27), so it declares
        // `takesAccess: .native` like every other block-scoped editing act.
        // QoL batch 3 (L6) — a NAMED parity exception, ruled at the batch's
        // proposal gate. The find family joins the `.previousBlock` family:
        // these are FULL-DOCUMENT surface acts, and Takes is not "behind
        // Write" here because the takes-aware find/replace does not exist on
        // ANY surface — it is her L6 rider's recorded future scope (owner
        // 13e). The moment it is built, these declarations gain a real
        // `takesAccess` and leave this list.
        //
        // **13e E9 — that last sentence, corrected on the record.** The
        // takes-aware REPLACE is now built (`.replaceAllInEveryTake`), and
        // the family still belongs here, for a reason stated rather than
        // inherited: what stays Write-only is the FIND BAR — a
        // full-document surface affordance that only the scroll-view-owning
        // editor has, by the QoL round's own ruling ("a find ACROSS the post
        // has no meaning on a per-take pane"). The new act is driven BY that
        // bar's two strings and its own matches, so it cannot be reached
        // from a surface that has no bar; Takes is not behind Write because
        // no surface anywhere hosts a per-take find. Giving it
        // `moveAndExecute` would be worse than the exemption: moving to
        // Write and firing Replace All against whatever the bar's fields
        // happen to hold — an EMPTY replacement field deletes every match —
        // is precisely the door P-2 forbids. Logged for her at #63(g).
        // 13f batch 3 (W16): `.openPeerPost` joins the `.switchMode` half of
        // this list — a NAVIGATION act, not an editing one. It opens a post;
        // no surface is behind another because no surface edits anything
        // here. (Its two siblings, `.openNote` and the back/forward pair,
        // are app-scoped and never reach this loop at all.)
        // **18l-c U7 — the expiry clause above, MET for the find half** (her
        // R-18l-6, a RULED change named in the unit's record): the Takes board
        // hosts its own find, so ⌘F · ⌘G · ⇧⌘G declare `takesAccess:
        // .native` and LEAVE this list — `takesIsNeverBehindWrite` now holds
        // them to acting in Takes. Find and Replace, Use Selection for Find
        // and Replace All in Every Take STAY (her R-18l-9: find-only v1 —
        // replace is Write's).
        let exempt: Set<CapabilityID> = [
            .previousBlock, .nextBlock, .exportCaretBlock, .switchMode,
            .renameLens, .tagBlock,
            .findAndReplace, .useSelectionForFind,
            .replaceAllInEveryTake,
            .openPeerPost,
            // 13e E11: `.openBookAtNote` joins `.openPeerPost` — the same
            // kind and the same reason, stated rather than assumed. It is a
            // NAVIGATION act (it opens a book at a note); nothing is edited,
            // so no surface can be "behind Write". And literally so, twice
            // over: its two doors are the context BAR, which sits above the
            // pane, and the membership CHIP in the masthead — both render
            // over every mode, so Takes reaches them without a mode switch,
            // exactly as `.divergeForBook` does.
            .openBookAtNote,
            // 13e E7: the canvas BANK's two doors join `.tagBlock` for its
            // exact reason, stated rather than inherited — the canvas is a
            // surface OUTSIDE the post-mode row (it opens on a post or on
            // the scraps), its doors are pointed at directly (the strip,
            // the card you right-clicked), and neither act edits text:
            // opening a strip is a view act, and returning a card to it
            // moves an ARRANGEMENT row (`canvas_layout`), which the seal
            // posture itself calls viewing rather than authoring. Takes is
            // not "behind" anything here because there is no takes-side
            // canvas for it to be behind.
            .toggleCanvasBank, .returnCardToBank,
            // The post-13l polish round (ledger row 4(b)): `.deleteScrap`
            // joins `.tagBlock` for that act's exact reason, stated rather
            // than inherited — the Snippets area is a surface OUTSIDE the
            // post-mode row, its door is pointed at directly (the scrap row
            // you right-clicked), and no editing mode owns it. Takes cannot
            // be "behind Write" where Write has no scrap rows either. The
            // in-editor block delete is a DIFFERENT act (`.deleteBlock`),
            // which is `takeFamily` and fully parity-covered.
            .deleteScrap,
            // …and its ARCHIVE twin (the post-13l polish round, ledger row 14
            // / F1 — her *"archive rides beside delete at every block door"*).
            // Same surface, same reason, same exemption.
            .archiveScrap,
            // 13e E8: `.tagNote` joins `.tagBlock` for the reason stated
            // there, one scope up — tagging is not TEXT EDITING, and its
            // two renderers sit outside the post-mode row entirely: the
            // context BAR (above the pane, over every mode — Takes reaches
            // the cards without a mode switch, exactly as it reaches the
            // book ascent) and the LIBRARY's note rows, which no editing
            // mode owns. Takes cannot be "behind Write" where Write has no
            // door of its own.
            .tagNote,
            // 13u4 UNIT C2 (her item 9, ruled R-13u4-4) — a NAMED exemption,
            // on the find family's own grounds and with the same expiry
            // clause. What this act needs is a SELECTION IN THE FULL-DOCUMENT
            // SURFACE: its whole question is "does this span lie inside one
            // block", which only the document's tiling can answer. A Takes
            // pane holds exactly ONE take, so the same words name a different
            // gesture there — with a different target discipline and its own
            // refusals — and R-13u4-4 ruled the semantics of the door she
            // asked for, not a board-side shape. Giving it `moveAndExecute`
            // would be worse than the exemption, and for `.replaceAllInEveryTake`'s
            // exact reason: no board door exists to carry a selection, so the
            // declaration would promise a reachability nothing delivers.
            // Takes is not "behind Write" here because no surface anywhere
            // hosts a per-take version of this act. The moment one is ruled
            // (QUESTIONS #128) this declaration gains a real `takesAccess`
            // and leaves this list.
            .moveSelectionToTake,
            // VX-570 (the VX-439 run — A JUSTIFIED EDIT): `.newNoteInBook`
            // joins `.openBookAtNote` for that act's reason, one step over — a
            // BOOK-surface act whose context is the book view, which carries
            // no post mode. No note mode can be "behind" another here: Write
            // and Takes are equally grey, and the book's own foot renders it.
            .newNoteInBook,
            // VX-563 (A JUSTIFIED EDIT): ⌘↑ / ⌘↓'s two acts join
            // `.newNoteInBook` and `.openBookAtNote` for their reason — a
            // book-surface NAVIGATION act (it lands a note in the book's
            // reading modes; nothing is edited), whose door is the book view's
            // own key monitor: no note mode is "behind" another here.
            .previousNoteInBook, .nextNoteInBook,
        ]
        for capability in CapabilityRegistry.all
        where capability.scope != .app && !exempt.contains(capability.id) {
            #expect(capability.takesAccess != nil,
                    "\(capability.id) declares how Takes reaches it (R118)")
        }
    }

    @Test func takesIsNeverBehindWrite() {
        // The parity letter: for every capability with a declared Takes
        // access, the TAKES context can act — natively for `.native`,
        // via the one choreography for `.moveAndExecute`. And nothing
        // available in Write is unavailable in Takes.
        // Mode parity, with the non-mode gates satisfied (undo's stack
        // gate applies identically everywhere — it is not a mode rule).
        // VX-377 (the VX-620 run, batch 4 — A JUSTIFIED EDIT): so are the
        // PANE facts and the wing count — Move/Copy to Wing's ⌘K door asks
        // what the focused pane shows and whether another wing exists, never
        // which mode it is in; both contexts satisfy them, so those acts are
        // judged on mode alone (a note open in Takes shows a note exactly as
        // in Write). No other `takesAccess` act reads these three facts.
        // VX-440 batch 1 (SF-1 — A JUSTIFIED EDIT, the VX-377 line's class):
        // so is the NOTE fact `noteHasSavedVersion` — "Compare with Latest
        // Version" asks whether the mounted note has a saved moment, never
        // which mode it is in (it acts from every mode: its road switches to
        // Compare itself); both contexts satisfy it, so it too is judged on
        // mode alone. Without it the act read `.unavailable` in BOTH contexts
        // and this walk failed its `.native` letter. No other act reads it.
        // VX-587 (the VX-805 run — A JUSTIFIED EDIT, this SF-1 line's class
        // exactly): so is the NOTE fact `noteHasEntryDate` — "Shift date a day
        // earlier" asks whether the mounted note has a date, never which mode
        // it is in (it acts natively from every mode: the date is the note's,
        // not a surface's); both contexts satisfy it, so it too is judged on
        // mode alone. Without it the act read `.unavailable` in BOTH contexts
        // and this walk failed its `.native` letter (the stage run, 2026-11-05
        // — the walk had never evaluated the act). No other act reads it.
        let takes = CapabilityContext(
            mode: .takes, undoAvailable: true, redoAvailable: true,
            focusedPaneShowsNote: true, focusedPaneShowsBook: true, wingCount: 2,
            noteHasSavedVersion: true, noteHasEntryDate: true)
        let write = CapabilityContext(
            mode: .write, writeEditorAttached: true,
            undoAvailable: true, redoAvailable: true,
            focusedPaneShowsNote: true, focusedPaneShowsBook: true, wingCount: 2,
            noteHasSavedVersion: true, noteHasEntryDate: true)
        for capability in CapabilityRegistry.all {
            guard let access = capability.takesAccess else { continue }
            let inTakes = capability.availability(takes)
            switch access {
            case .native:
                #expect(inTakes == .act, "\(capability.id) acts natively in Takes")
            case .moveAndExecute:
                #expect(inTakes == .actElsewhere(.write),
                        "\(capability.id) fire-and-DOes from Takes")
            }
            if capability.availability(write) != .unavailable {
                #expect(inTakes != .unavailable,
                        "\(capability.id): Write is never privileged over Takes (R118)")
            }
        }
    }

    // MARK: - Declared ⇔ rendered (the door tables)

    @Test func theMenuBarRendersExactlyTheDeclaredMenuDoors() {
        #expect(Set(EditorCommands.menuRendered) == CapabilityRegistry.doored(.menuBar))
    }

    /// 13x F2 (ladder R2-2): the hand-off verb has ONE source of truth —
    /// the registry's `.handOffLibrary` declares its verb FROM
    /// `LibraryOpenCopy.handOffDoor` (the 13s table's constant), and both
    /// faces render the registry's declaration, so a re-voicing of the
    /// constant reaches the File menu and Data Safety alike. Before the
    /// fix the registry held a duplicated literal and the constant was
    /// dead copy — the exact drift both comments claimed impossible.
    /// This pin is the enforcement the claim never had: it goes red the
    /// moment the two decouple.
    @Test func theHandOffVerbReadsTheOneCopyConstant() {
        #expect(CapabilityRegistry.capability(.handOffLibrary).verb
                == LibraryOpenCopy.handOffDoor)
    }

    /// **VX-105 (R-105-8, her words: "just tell the readme session to add a
    /// 'restore readme' door. why not just do that and match everything
    /// else")** — Help ▸ Restore “readme” is declared exactly like the seeded
    /// book doors: app scope, the Help menu and ⌘K, no key, always available,
    /// its verb following the one title constant (lowercase); the menu and the
    /// palette render it (the two walks above hold the sets). RED ON OLD: no
    /// `.restoreReadme` capability existed.
    @Test func theReadmeRestoreDoorIsDeclaredLikeTheSeededBookDoors() throws {
        let readme = CapabilityRegistry.capability(.restoreReadme)
        let jekyll = CapabilityRegistry.capability(.restoreJekyllBook)
        #expect(readme.verb == "Restore \u{201C}readme\u{201D}")
        #expect(readme.verb == "Restore \u{201C}\(ReadmeSeeder.title)\u{201D}", "the one title constant")
        #expect(readme.scope == jekyll.scope && Set(readme.doors) == Set(jekyll.doors),
                "the book doors' declaration: \(readme.doors)")
        #expect(readme.shortcutLabel == nil)
        #expect(EditorCommands.menuRendered.contains(.restoreReadme), "on the Help menu")
        #expect(ShellActions.paletteActs.contains(.restoreReadme), "typeable in \u{2318}K")
        #expect(CapabilityRegistry.all.filter { $0.id == .restoreReadme }.count == 1, "declared once")
    }

    @Test func thePaletteRendersExactlyTheDeclaredPaletteDoors() {
        // findAnything IS the palette; it needs no row inside itself.
        #expect(Set(ShellActions.paletteActs) == CapabilityRegistry.doored(.palette))
    }

    @Test func theBottomBarsRenderExactlyTheDeclaredBarDoors() {
        let rendered = Set(TakesBottomBar.renderedCapabilities)
            .union(CommitBar.renderedCapabilities)
        #expect(rendered == CapabilityRegistry.doored(.bottomBar))
    }

    /// **PER BAR, not the union** (ledger row 45; the 18f ladder's R3-3).
    /// The walk above asserts the UNION of the two bars, so `CommitBar`
    /// alone satisfied `.bottomBar` on both ceremonies while the boards'
    /// `block \u{25BE}` group rendered neither — U-4's *"a button, not just
    /// a shortcut"* was half-delivered and no test could see it. The guard
    /// is exhaustive over the act enum rather than a hand-listed set, so a
    /// future structural act cannot repeat the omission: **every**
    /// `StructuralAct` has a row in the board's group.
    @Test func theBoardsStructuralGroupRendersEveryStructuralAct() {
        #expect(Set(TakesBottomBar.structuralBar.map(\.act))
                == Set(StructuralAct.allCases))
        #expect(Set(TakesBottomBar.renderedCapabilities)
                .isSuperset(of: [.divideWithCeremony, .mergeWithCeremony]),
                "declared where they are rendered")
    }

    /// 13f batch 6 (W5): the MENU-BAR EXTRA's door table — the status item
    /// that reaches her from any app (her round-14.1 ruling). Same
    /// declared ⇔ rendered assertion as the four routed tables, so a row
    /// added to the extra later cannot go undeclared.
    @Test func theMenuBarExtraRendersExactlyTheDeclaredExtraDoors() {
        #expect(Set(QuickNoteMenuBarContent.menuBarExtraCapabilities)
                == CapabilityRegistry.doored(.menuBarExtra))
    }

    @Test func theContextMenusRenderExactlyTheDeclaredContextDoors() {
        let rendered = Set(EditorViewModel.contextMenuCapabilities)
            .union(TakesCellView.contextMenuCapabilities)
            .union(LensesBoardView.columnMenuCapabilities)  // 13b 3D: renameLens
            .union(SidebarView.contextMenuCapabilities)  // 13f batch 4: the note rows
            // 13f batch 6 (W4): the shelf's BOOK rows render the star door
            // from their own declaration — the fourth renderer of one act.
            .union(ShelfView.contextMenuCapabilities)
            // 13g batch 3 (L8): the Format submenu, built ONCE and inserted
            // by both text-surface kinds — so the declaration lives with the
            // builder rather than in each surface.
            .union(MarkdownActs.contextMenuCapabilities)
            // 13i-c U4 (the remove/release door, §20): the book's note-row
            // menus and the sidebar note box's book context.
            .union(BookView.contextMenuCapabilities)
            .union(SidebarNoteBox.contextMenuCapabilities)
            // 13i-d U1 (A JUSTIFIED EDIT, the E2/E8 class — a new renderer is
            // a new line): the Bookcase's SHELF menu (Rename · Set Glyph ·
            // Make Default · Move to Start/End · Delete), one builder the
            // strip's names, the ⋯ panel's rows and All's headers render.
            .union(BookcaseStrip.contextMenuCapabilities)
            // 13i-d U2 (A JUSTIFIED EDIT, the same class — a new renderer is
            // a new line): the BOOK PANEL's row menus — the five structure
            // doors (each a drag's menu twin) and the remove/release door.
            .union(BookPanelView.contextMenuCapabilities)
            // 17y B3 item (l) (A JUSTIFIED EDIT, the same class — a new
            // renderer is a new line): the BOOK ROW MENU beyond the Bookcase
            // (the Library's book rows, the Starred section's, the Archived
            // books group's) — its acts, one of them (Unarchive) newly doored.
            .union(BookRowMenu.contextMenuCapabilities)
            // 13n-c Stage B R1 B5 (A JUSTIFIED EDIT, the same class — a new
            // renderer is a new line): the Library's NOTE-row menu's own door
            // (Share with AI…, beyond the shared note-row grammar).
            .union(LibraryCatalogView.contextMenuCapabilities)
            // VX-221 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): Settings ▸ Tags' row menu renders the tag delete's
            // context door (`.deleteTag`, declared at last — its visible twin
            // is the surface walk's line).
            .union(TagManagerPane.contextMenuCapabilities)
            // VX-289 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): the Open list's own right-click act, Close All Notes,
            // beyond the shared note-row grammar its rows also render.
            .union(SidebarView.openListMenuCapabilities)
            // VX-425 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): the sidebar's NOTE rows' own acts (Rename…, Export
            // Note…), beyond the shared note-row grammar they also render.
            .union(SidebarView.noteRowMenuCapabilities)
            // VX-874 (the VX-878 run, batch 3 — A JUSTIFIED EDIT, the same
            // class — a new renderer is a new line): the sidebar AI section's
            // rows (Dismiss · Clear All) and headers (Clear All · the dial's
            // twin) — their only renderer.
            .union(MCPTrailSection.contextMenuCapabilities)
            // VX-1274 / VX-1275 (A JUSTIFIED EDIT, the same class — a new
            // renderer is a new line): the lanes lists' row menus — Gathering
            // Settings ▸ Lanes and New Gathering — render Move Up / Move Down,
            // the row drag's twins (the lane heading menu's acts).
            .union(BookSettingsSheet.contextMenuCapabilities)
            .union(MintGatheringSheet.contextMenuCapabilities)
            // VX-1088 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): Settings ▸ Wings' card menu, the reorder's keyboard
            // road (Move Up · Move Down).
            .union(WingsPane.contextMenuCapabilities)
        #expect(rendered == CapabilityRegistry.doored(.contextMenu))
    }

    /// 13n-c Stage B R1 B5: the Library's note-row menu RENDERS every door it
    /// declares — read from `postRowMenu`'s own body (a context menu cannot be
    /// mounted headlessly), so deleting the door turns this red even while
    /// another renderer keeps the union green.
    @Test func theLibraryNoteRowMenuRendersItsDeclaredDoors() throws {
        let source = try String(
            contentsOf: URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent().deletingLastPathComponent()
                .appendingPathComponent("Variorum/Features/Library/LibraryCatalogView.swift"),
            encoding: .utf8)
        let start = try #require(source.range(of: "private func postRowMenu("))
        let body = String(source[start.upperBound...].prefix(6_000))
        let end = body.range(of: "\n    }\n")?.lowerBound ?? body.endIndex
        let menu = body[..<end]
        #expect(!LibraryCatalogView.contextMenuCapabilities.isEmpty)
        for id in LibraryCatalogView.contextMenuCapabilities {
            #expect(menu.contains("CapabilityRegistry.capability(.\(id)).verb"),
                    "postRowMenu renders \(id)'s door")
        }
        #expect(CapabilityRegistry.capability(.mcpShareHere).doors.contains(.contextMenu))
    }

    /// 13b Stage 3 (3D): the `.surface` door — acts rendered INLINE on a
    /// board/panel (the archived listing's Unarchive) declare themselves in
    /// per-surface statics, walk-asserted like the routed door tables.
    @Test func theSurfacesRenderExactlyTheDeclaredSurfaceActs() {
        let rendered = Set(TakesBoardView.surfaceCapabilities)
            // VX-372 (A JUSTIFIED EDIT, the E2/E8 class — a new renderer is a
            // new line): the Lenses board's Chosen-column duplicate door.
            .union(LensesBoardView.surfaceCapabilities)
            .union(WriteTakesPanel.surfaceCapabilities)
            // 13b 4D (N32(c)): the scrap tag door's three surfaces.
            .union(BlocksAreaView.surfaceCapabilities)
            .union(ScrapsPanel.surfaceCapabilities)
            .union(CanvasView.surfaceCapabilities)
            // 13f batch 3 (W16): Compare's peer-column open door.
            .union(CompareBoardView.surfaceCapabilities)
            // 13f batch 5 (W23): the membership chip's per-book diverge door.
            .union(MembershipChip.surfaceCapabilities)
            // 13k K11/K12: the context bar's own icon row — ← and → (the
            // ⌘[ / ⌘] acts, wearing their faces).
            .union(ContextBar.surfaceCapabilities)
            // Act 10 item 5 (A JUSTIFIED EDIT, the E2/E8 convention): the
            // tag cards, their ＋ and the ＃ fold moved to the masthead's
            // right edge — the acts moved WITH their renderer, so the
            // cluster is a new line here and the union stays exact.
            .union(MastheadTagCluster.surfaceCapabilities)
            // The Act 10 correction round, batch A (A JUSTIFIED EDIT, the
            // E2/E8 convention): the shell's sidebar toggle is OURS now —
            // `ShellSplit` replaced the system split view, whose toolbar
            // button was undeclared chrome — so the shell renders one
            // `.surface` door and joins the walk as a new line here.
            .union(RootView.surfaceCapabilities)
            // VX-644 added the quick-entry bar's "in ‹wing›" label as a
            // `.switchWing` renderer here; VX-738 (A JUSTIFIED EDIT, the same
            // class — a renderer gone is a line gone) took the label off the
            // bar, so its line left. The toolbar's label is `RootView`'s line.
            // 13e E2 (A17): Write's block-selection banner — the SECOND
            // renderer of the one delete-selected act (the board's banner is
            // the first). A JUSTIFIED EDIT to this pin: E2 adds a surface
            // that renders a `.surface` door, and the union names every
            // renderer by construction, so a new renderer is a new line
            // here. Without it the walk fails, which is the pin working.
            .union(EditorView.surfaceCapabilities)
            // 13e E8 (A JUSTIFIED EDIT, called out like E2's above): note
            // TAGGING is declared now, and it has TWO renderers — the
            // context bar's cards (shipped 13g R6-1, never declared) and
            // the Library's note rows, which E8 gave the same grammar. The
            // union names every renderer by construction, so the Library
            // joining the walk is a new line here.
            .union(LibraryCatalogView.surfaceCapabilities)
            .union(PoolPostsView.surfaceCapabilities)
            // 13j batch 3 (A JUSTIFIED EDIT, called out like E2's and E8's
            // above): the block's PAST region inside the History face renders
            // two `.surface` acts — the lineage row (J3, her round-5
            // amendment) and the deleted take's Put back (the round-5
            // ruling). The declaration lives with the BUILDER rather than in
            // each of the two history hosts (the `MarkdownActs` precedent),
            // so both faces are covered by construction. The union names
            // every renderer, so a new builder is a new line here.
            // The post-13l polish round, batch 4 (the same JUSTIFIED-EDIT
            // class): `BlockPastSection` is GONE — its two hosts were the two
            // history faces her G2 ruling absorbed — and the acts it rendered
            // are the Block History pane's rows now. `.showOriginBlock` is no
            // longer among them: the pane is where that act LANDS, not a door
            // onto it, so it left the `.surface` door set entirely.
            // (VX-827 U3b — A JUSTIFIED EDIT, a renderer gone is a line gone:
            // the PANE retired whole; its two acts are rendered by the Commits
            // face's line below.)
            // 13j batch 6b (A JUSTIFIED EDIT, the E2/E8/batch-3 class): the
            // TRASH surface renders the two purge doors — Delete Now per
            // row and Empty Trash — and it is their ONLY legal renderer,
            // forever (her round-3 rider: "never accidental full delete
            // from within a note"). The union names every renderer by
            // construction, so a purge door leaking into any note context
            // is a new line here — which is exactly the review this walk
            // exists to force.
            .union(RecoveryView.surfaceCapabilities)
            // 13l Act 4 (A JUSTIFIED EDIT, the E2/E8/batch-3/6b class):
            // Settings ▸ Data Safety renders three acts — Back Up Now, Choose
            // Folder and Stop Copying There. It is the FIRST Settings pane to
            // declare anything, and that is worth naming rather than blending
            // in: the Appearance and Tags panes have never declared their
            // acts, so this is a new precedent, not a completion. It was
            // taken here because these three touch her DATA (one copies the
            // library, two decide where copies go), which is exactly what a
            // registry of acts is for; the tag manager's create/rename/delete
            // is the same class and is recorded as an unclosed gap rather
            // than swept in silently by this act.
            .union(DataSafetyPane.surfaceCapabilities)
            // VX-309 U1c — VX-451: Lock Library Now's pane twin (the new road's Castle section).
            .union(RoadCrossingsSection.surfaceCapabilities)
            // The post-13l polish round, batch 3 (A JUSTIFIED EDIT, the
            // E2/E8/batch-3/6b class — and the most consequential one of
            // them, because it changes WHERE A PURGE DOOR MAY LIVE):
            //
            // · `PostDetailView` renders the tray's NAMED door, the masthead
            //   icon her C1 ruling moved it to (the `note ▾` item that used
            //   to carry it was a `.bottomBar` door and is gone);
            // · `PoolDetailView` renders the same act for the scraps area,
            //   whose tray is its own;
            // · `TrayPanel` renders `.restoreTake` on its take rows and —
            //   the line to read twice — **`.deleteNow`**, which 13j
            //   declared in-Trash-only forever. Her G5 fourth-sitting ruling
            //   supersedes that IN PART: takes left the global Trash (D1), so
            //   the capability would have had no door at all, and she placed
            //   one on the note's leaving section *"to keep the
            //   capability"*. The rule in its place: purge doors live in
            //   TRASH SURFACES — the global Trash and the note-level trash
            //   section — never in the writing flow. That is exactly the
            //   review this walk exists to force, and it is why the two
            //   surfaces are named here one line apart.
            .union(PostDetailView.surfaceCapabilities)
            .union(PoolDetailView.surfaceCapabilities)
            .union(TrayPanel.surfaceCapabilities)
            // The post-13l polish round, batch 4 (ledger row 14 / F1 — the
            // same JUSTIFIED-EDIT class): Blocks mode's ROW MENU joins the
            // walk. It has offered "Delete block" since 13c and declared
            // nothing; the pass that gave it the Archive twin her rule asks
            // for declared the pair, which is what a registry of acts is for.
            // (Re-anchored at pre-13u Act 10 wave 2c: the TOC page grew into
            // the workbench + Index — both declare, both walked.)
            .union(BlocksWorkbenchView.surfaceCapabilities)
            .union(IndexModeView.surfaceCapabilities)
            // 13i-b U2 (A JUSTIFIED EDIT, the E2/E8/batch-3/6b class): the
            // ARRIVALS LINE atop a book's Index and Book surfaces renders the
            // two judgment doors — Add (`seatArrival`) and Dismiss
            // (`dismissArrival`) — on each waiting row. Its ONLY renderer, so
            // the declaration lives with the builder and the union names it
            // here; a judgment door leaking onto any other surface is a new
            // line, which is the review this walk exists to force. (17y B3
            // (h), A JUSTIFIED EDIT: the renderer is the masthead door's
            // popover rows, `BookArrivalsList` — the same acts, renamed.)
            .union(BookArrivalsList.surfaceCapabilities)
            // VX-821 (the VX-808 run, Unit B3 — A JUSTIFIED EDIT, the same
            // class: a new renderer is a new line): the Arrivals REVIEW AREA
            // (R-808-5) renders its four bulk doors — Add all · Dismiss all ·
            // Add N · Dismiss N — and is their only renderer.
            .union(BookArrivalsReview.surfaceCapabilities)
            // 13i-c U3 (A JUSTIFIED EDIT, the E2/E8/batch-3/6b class): the
            // BOOK SETTINGS sheet renders the six STATE doors (Finish/Reopen ·
            // Seal…/Unseal · Own Its Notes…/Stop Owning — which of each pair,
            // `BookStateDoorSet`) and the rule editor's "Edit…" door in its
            // Collecting section. A new renderer is a new line here.
            .union(BookSettingsSheet.surfaceCapabilities)
            // 13i-c U3 (the same class): the RULE EDITOR renders the Trash
            // door R-13ic-4's gathering gate offers ("Delete this
            // gathering…" — `.deleteBook`'s `.surface` door).
            .union(RuleEditorSheet.surfaceCapabilities)
            // 13i-c U4 (the same class): THE MEMBERSHIP CHOICE sheet renders
            // the two ownership ceremonies (Copy In · Move In) for every hand-
            // add road (§4 rows 14–18); the Arrivals line is their other
            // renderer (its own line above, grown at U4).
            .union(MembershipChoiceSheet.surfaceCapabilities)
            // 13i-c U4 (the same class): the remove/release door's `.surface`
            // rows beyond the chip — the Index row's ⋯ menu and Manage Notes….
            // VX-901 (the VX-914 run, batch 3 — A JUSTIFIED EDIT, the same
            // class: a new renderer is a new line): the Index row's ⋯ is the
            // note-title table's DERIVED face, so this line now carries its
            // every act (`BookNoteTitleMenuTable.capabilities(.indexRow)`) —
            // eight of them newly doored `.surface` (openBeside ·
            // openInNewWindow · toggleStar · renameNote · moveNoteToWing ·
            // copyNoteToWing · exportNote · archiveNote).
            .union(BookIndexColumn.surfaceCapabilities)
            .union(ManageReadingPostsSheet.surfaceCapabilities)
            // 13i-c U4: the owned-by badge is the book ascent's third renderer.
            .union(OwnershipBadgeView.surfaceCapabilities)
            // 13i-d U1 (the same class): the strip's "+ shelf" word.
            .union(BookcaseStrip.surfaceCapabilities)
            // 13i-d U2 (the same class): the BOOK PANEL's inline doors — a
            // row's click (the ascent) and a gathering's "remove #tag". Its
            // own door, the masthead book icon, is `PostDetailView`'s line.
            .union(BookPanelView.surfaceCapabilities)
            // 13i-d U3 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): the BOOK MASTHEAD's gear, the book's own door into
            // its settings sheet (`.openBookSettings`), declared at last; and
            // the Index FILTER BAR's save word (`.saveFilterAsGathering`).
            .union(BookView.surfaceCapabilities)
            .union(BookFilterBar.surfaceCapabilities)
            // 13i-d U4 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): a book's ARCHIVED LINE (her #169(a)(1)) renders
            // Unarchive (`.unarchiveNote`, NEW — its one declared renderer)
            // and the shared remove door on each archived member's row.
            .union(BookArchivedLine.surfaceCapabilities)
            // 13i-d U5 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): the Bookcase masthead's WING SWITCHER (§21 Direction
            // C) renders New Wing… / Rename Wing… / Delete Wing….
            .union(WingSwitcherMenu.surfaceCapabilities)
            // 13i-d U6 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): the Library's ARCHIVED view renders `.unarchiveNote`
            // on each row (F-U4-4 — its inline door, declared at last).
            .union(ArchivedView.surfaceCapabilities)
            // 13r U3-B (A JUSTIFIED EDIT, the Data Safety class — a new
            // renderer is a new line): Settings ▸ Diagnostics renders Send
            // Report… and Delete Report on each received crash report, and is
            // their ONLY renderer — a report is sent from where it was read.
            .union(DiagnosticsPane.surfaceCapabilities)
            // 13s-b U1a (A JUSTIFIED EDIT, the same class — a new renderer is
            // a new line): the Bookcase's first-open TOUR OFFER renders the
            // tour's inline door, its "yes" (`.takeTour`). VX-292 U4 (A
            // JUSTIFIED EDIT — the same renderer, renamed): the quiet line
            // became the band's CARD; it renders the same one act.
            .union(TourOfferCard.surfaceCapabilities)
            // 13n-a (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): the BOOKCASE's file drop renders the import door
            // (`.importFiles` — a folder becomes a book).
            .union(ShelfView.surfaceCapabilities)
            // VX-911 (the VX-914 run, batch 4 — A JUSTIFIED EDIT, the same
            // class: a new renderer is a new line): the new-note band renders
            // File Without Opening (its button; ⌘⏎ is the box's own key). The
            // declaration lives with the BUILDER (`QuickEntryBar`), so the
            // Bookcase's band and the Library's are covered by construction.
            .union(QuickEntryBar.surfaceCapabilities)
            // 13n-b U1 (A JUSTIFIED EDIT, the same class — a new renderer is
            // a new line): Settings ▸ MCP renders the door's seven acts and
            // is their ONLY renderer (the grant sheet's confirm included).
            .union(MCPPane.surfaceCapabilities)
            // 13n-b U2 (A JUSTIFIED EDIT, the same class — a new renderer is
            // a new line): the just-in-time ASK SHEET renders its answer and
            // is its only renderer (AF-6).
            .union(MCPAskSheet.surfaceCapabilities)
            // VX-676 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): the STATUS SEAM renders the standing ask's two doors
            // (Open › on the toast and the line; the line's ✕), carried on the
            // item the door builds — the door's list names them.
            .union(MCPDoor.statusSeamCapabilities)
            // 13n-c U3 (A JUSTIFIED EDIT, the same class — a new renderer is
            // a new line): the in-note MCP indicator (VX-164) renders the ONE
            // shared icon (`.mcpShowSharing` + its popover's Change… / Revoke)
            // and the lock's Private toggle (`.markNotePrivate`'s `.surface`
            // door); the Bookcase rows render the same icon (`ShelfView`'s
            // line above carries it).
            .union(MCPNoteIndicator.surfaceCapabilities)
            // 13n-c U4 (A JUSTIFIED EDIT, the same class — a new renderer is
            // a new line): ⌘L's switcher sheet renders `.switchWing` (its
            // rows) and the wing asks' pending glyph (`.mcpOpenAsk`); the
            // glyph's other hosts (Library, Pool, Book Panel, Bookcase, the
            // switcher menu, the indicator, Waiting) carry it in the lines
            // above.
            .union(WingSwitcherSheet.surfaceCapabilities)
            // VX-268 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line; VX-281 U2): the Library's Timeline rows render the ONE
            // shared icon and its popover's doors. (The Library's List/Cards
            // rows, the Pool's, the Book Panel's and ⌘L's rows declare it on
            // the lines above — the union already held the acts through the
            // Bookcase and the indicator.)
            .union(TimelineView.surfaceCapabilities)
            // VX-221 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): Settings ▸ Tags renders the tag delete's visible row
            // door (Data Safety's comment above recorded the tag manager's
            // acts as an unclosed gap; delete closes as work touches it,
            // create/rename stay open).
            // (VX-217's gathering note door rides `BookView`'s line above.)
            .union(TagManagerPane.surfaceCapabilities)
            // VX-183 (the VX-282 run, U5 — A JUSTIFIED EDIT, the same class —
            // a new renderer is a new line): the COMMENTS PANEL renders its six
            // doors inline (Add · Save · Revert · Delete · Restore · Delete
            // forever…), undeclared since 13u3 A2 (VX-179 U1's O-2). Its ONLY
            // renderer — and the fold's purge door lives here by the evolved
            // rule (a trash surface), never in the writing flow.
            .union(CommentsPanel.surfaceCapabilities)
            // VX-679 (the VX-809 run, batch 5 — A JUSTIFIED EDIT, the same
            // class — a new renderer is a new line): the sidebar's AI section
            // renders its rows' two doors (the text's go-there, the symbol's
            // details) and is their ONLY renderer.
            .union(MCPTrailSection.surfaceCapabilities)
            // VX-801 (VX-827 U3a — A JUSTIFIED EDIT, the same class — a new
            // renderer is a new line): the COMMITS FACE renders the moment's
            // four acts (Restore · Bring back as a take · Compare · Name /
            // Rename — declared at last, `.restoreCommit` … `.renameCommit`;
            // the Block History panel rendered the three writers undeclared)
            // and, beside them, Put back on its deleted takes and Unarchive
            // on an archived take's now — the panel's two acts (the panel's
            // own line retired with it at U3b).
            .union(CommitsFaceView.surfaceCapabilities)
            // VX-801 (VX-827 U3b — A JUSTIFIED EDIT, the same class — a new
            // renderer is a new line): the LINEAGE FACE renders its member
            // header's four acts (Put back · Bring back as a take · Compare
            // with now · go to its wing — `.putBackLineageBlock` …
            // `.goToLineageWing`, their ONLY renderer) over the same pane+rail
            // composition the Commits face draws (`CommitsFaceBody`, whose
            // relative-moment Bring back is `.bringBackLineageAsTake`); the
            // Commits face's crumb renders "lineage ›" (`.showBlockLineage`'s
            // `.surface` door).
            .union(LineageFaceView.surfaceCapabilities)
            // VX-874 (the VX-878 run, batch 3 — A JUSTIFIED EDIT, the same
            // class): the section's row ✕ — the dismiss's visible door.
            .union(MCPTrailSection.rowManageCapabilities)
            // VX-1088 (A JUSTIFIED EDIT, the same class — a new renderer is a
            // new line): Settings ▸ Wings renders the pane's five acts (a
            // wing's place, its colour, its two switches, the Starred choice)
            // — their only renderer — and the switcher's four on each card.
            .union(WingsPane.surfaceCapabilities)
        #expect(rendered == CapabilityRegistry.doored(.surface))
    }

    @Test func everyShortcutLabelHasExactlyOneKeyWiring() {
        // The two ORDINAL FAMILIES declare one label and wire a key per
        // index in the menu (⌘1–⌘6 per mode; 13f batch 3's ⌘⇧1–9 per open
        // note). Their per-index wiring is pinned by
        // `theOpenNoteKeysCoverExactlyTheShownRows` and the mode row itself.
        let ordinalFamilies: Set<CapabilityID> = [.switchMode, .openNote]
        for capability in CapabilityRegistry.all {
            guard capability.doors.contains(.menuBar), capability.shortcutLabel != nil,
                  !ordinalFamilies.contains(capability.id)
            else { continue }
            #expect(EditorCommands.keyEquivalent(for: capability.id) != nil,
                    "\(capability.id) declares \(capability.shortcutLabel!) and the menu wires it")
        }
    }

    // MARK: - THE DISCOVERABILITY GUARD (13g L1 — WT-1)

    /// **Every shortcut the registry declares is findable in the helper.**
    ///
    /// The finding this pins closed (her 13f walkthrough, verbatim: *"i
    /// don't even konw how to get to any of the things that built last
    /// phase"*): Phase 13f declared its whole workspace in the registry —
    /// P-1 held, every door existed and worked — and extended NEITHER
    /// discoverability surface. ⌘⇧1–9, ⌘[ / ⌘], ⌘⇧I and ⌘⇧N were real keys
    /// with no entry anywhere she could read, and so were ⇧⌥⌘Z, ⌥⌘C and the
    /// take-page keys from earlier phases. The registry walk could not see
    /// it, because the helper's list is hand-written prose and nothing tied
    /// the two together.
    ///
    /// This is that tie. It is RED on the pre-13g helper by construction —
    /// exactly ten declared labels were missing from it — and it makes the
    /// legibility mandate (R73/R91/R93) a property of the build rather than
    /// a thing each phase has to remember.
    ///
    /// One-directional on purpose: the helper may hold rows the registry has
    /// no capability for (⌘Z is NSTextView's, ⎋ closes blooms, ⌘, is the
    /// system's Settings item), and those are exactly the keys she most
    /// needs written down.
    @Test func everyDeclaredShortcutIsFindableInTheHelper() {
        let shown = HelperView.shortcutKeysShown
        for capability in CapabilityRegistry.all {
            guard let label = capability.shortcutLabel else { continue }
            #expect(shown.contains(label),
                    "\(capability.id) declares \(label) — the helper (⌘/) must show it")
        }
    }

    /// The rows without a chord are doors too, and the helper's own framing
    /// line ("every shortcut here is also a menu item") only tells half the
    /// truth unless the keyless doors are reachable from here as well. These
    /// four are the 13f workspace's keyless doors — the ones she looked for
    /// and could not find.
    @Test func theKeylessWorkspaceDoorsAreNamedInTheHelper() {
        let rows = HelperView.groups.flatMap(\.items)
        for door in [
            WorkspaceNaming.openBesideVerb, "Close Split", "New Window", StarCopy.verb,
        ] {
            #expect(rows.contains { $0.keys.contains(door) || $0.does.contains(door) },
                    "the helper names the \(door) door")
        }
    }

    // MARK: - The routed fallback speech is honest copy

    @Test func everyRoutedCommandHasAnUnhandledNote() {
        let commands: [RoutedCommand] = [
            .takes(.toggleFan), .takes(.closeAll), .takes(.branch), .takes(.blank),
            .takes(.blankChoose), .takes(.choose), .takes(.stepPrev), .takes(.stepNext),
            .takes(.archive), .takes(.saveLens),
            .structural(.divide), .structural(.extract), .structural(.makeBlock),
            .structural(.merge),
            .deleteInEveryTake, .commit, .addBlockAtEnd, .insertBlockBelow,
            .deleteBlock,  // 13c 1B (A8)
            .toggleSeal, .comments,
            .callout(.toggle),  // 13c R2-2 (A13(a))
            .pageFan(1),
            .copyAllTakes,  // 13e E6 (A21's clipboard half)
            .takeToBlockBelow, .takesToBlocks,  // 13e batch 3 (A20/A21)
            .showOriginBlock,  // 13j J3 — the ⌘K row's routed body
        ]
        for command in commands {
            let note = CapabilityRegistry.unhandledNote(
                for: command, context: CapabilityContext())
            #expect(!note.isEmpty, "\(command) speaks when nothing handles it")
        }
    }

    // MARK: - The named D3/N5 cells, as availability facts

    @Test func structuralActsFireAndDoFromTakesAndLenses() {
        // 13d Batch 3 (A9): DIVIDE left this list — it acts NATIVELY on
        // both boards now, so asserting the carry here would assert a
        // retired flow. A RULED CHANGE (her #41), not a bug fix; the
        // native cell is pinned in `TakesDivideTests`. The other four are
        // untouched — scope was divide only.
        for id in [CapabilityID.extract, .makeBlock, .merge, .deleteInEveryTake] {
            #expect(CapabilityRegistry.availability(id, in: CapabilityContext(mode: .takes))
                    == .actElsewhere(.write), "\(id) acts from Takes (D3)")
            #expect(CapabilityRegistry.availability(id, in: CapabilityContext(mode: .lenses))
                    == .actElsewhere(.write), "\(id) acts from Lenses")
            #expect(CapabilityRegistry.availability(id, in: CapabilityContext(mode: nil))
                    == .unavailable, "\(id) is honestly grey with no post open")
        }
        // Divide's own cell, stated here too so this table stays the one
        // place a reader learns what each structural verb does in Takes.
        #expect(CapabilityRegistry.availability(.divide, in: CapabilityContext(mode: .takes))
                == .act, "divide acts natively in Takes (A9)")
        #expect(CapabilityRegistry.availability(.divide, in: CapabilityContext(mode: .lenses))
                == .act, "…and in Lenses — the shared-model precedent")
        #expect(CapabilityRegistry.availability(.divide, in: CapabilityContext(mode: nil))
                == .unavailable, "divide is honestly grey with no post open")
    }

    @Test func commitActsWhereverAdvertisedAndNowhereElse() {
        #expect(CapabilityRegistry.isEnabled(.commitTake, in: CapabilityContext(mode: .takes)))
        #expect(CapabilityRegistry.isEnabled(.commitTake, in: CapabilityContext(mode: .lenses)))
        #expect(CapabilityRegistry.isEnabled(
            .commitTake, in: CapabilityContext(mode: .write, writeEditorAttached: true)))
        // N5's silent half is structurally impossible: where nothing can
        // commit, the door is DISABLED (it used to be enabled-into-nil).
        #expect(!CapabilityRegistry.isEnabled(.commitTake, in: CapabilityContext(mode: nil)))
        // 13b 4D (JUSTIFIED EDIT — the 4C handoff, judgment call 4's
        // recorded upgrade): compare is an EDITABLE surface since 4C and
        // its board registers the `.commit` handler now, so the door is
        // enabled there — the old `!isEnabled(compare)` line pinned the
        // pre-4C read-only shape. This flipped expectation is the change's
        // red-on-old proof (old registry: takeFamily ⇒ unavailable).
        #expect(CapabilityRegistry.isEnabled(.commitTake, in: CapabilityContext(mode: .compare)),
                "⌘S commits the focused compare pane (the N5 letter, extended)")
        // 13b 4E (the Phase-1 ruling's (c)(2) — the 4D precedent, third
        // surface): canvas cards edit through the one authority since 4E
        // and the canvas handler consumes `.commit` now. Red-on-old by
        // construction: the pre-4E registry resolved canvas through
        // takeFamily ⇒ unavailable — this line fails on that code.
        #expect(CapabilityRegistry.isEnabled(.commitTake, in: CapabilityContext(mode: .canvas)),
                "⌘S commits the live canvas pane's take (the N5 class, third surface)")
    }

    @Test func addBlockAtEndIsNativeInTakes() {
        #expect(CapabilityRegistry.availability(
            .addBlockAtEnd, in: CapabilityContext(mode: .takes)) == .act,
            "D3's third leg: the add-block door is native where takes live")
    }

    /// 13b 4D (N28/S4-13): insert-below is NATIVE in BOTH editors by
    /// construction — her editor-parity ruling ("write should also gain
    /// 'insert new block below'"), as a registry fact.
    @Test func insertBlockBelowIsNativeInBothEditors() {
        #expect(CapabilityRegistry.availability(
            .insertBlockBelow, in: CapabilityContext(mode: .takes)) == .act)
        #expect(CapabilityRegistry.availability(
            .insertBlockBelow,
            in: CapabilityContext(mode: .write, writeEditorAttached: true)) == .act)
        #expect(CapabilityRegistry.availability(
            .insertBlockBelow, in: CapabilityContext(mode: .lenses)) == .act)
        #expect(!CapabilityRegistry.isEnabled(
            .insertBlockBelow, in: CapabilityContext(mode: nil)),
            "honestly grey with no post open")
    }

    // MARK: - Stage 1 ladder, round-1 registry-fact pins

    /// Round-1 MINOR-3: the Write-editor-scoped acts call the attached
    /// editor DIRECTLY, so enablement is attachment-level — "Write mode,
    /// editor still mounting" was an enabled-but-silent window (the
    /// enabled-into-nil class).
    @Test func writeEditorScopedActsAreEnabledOnlyWithARealEditor() {
        let mountingWrite = CapabilityContext(mode: .write, writeEditorAttached: false)
        let attached = CapabilityContext(mode: .write, writeEditorAttached: true)
        let inlineAttached = CapabilityContext(mode: nil, writeEditorAttached: true)
        // 13c R2-2 (A13(a)) — JUSTIFIED EDIT, called out so a reviewer
        // checks it rather than assuming: `.callout` LEFT this list. It was
        // here because the door reached into `session.editorRouter.active`;
        // it now ROUTES like `.comments`, so attachment is no longer its
        // truth and the take family is. The pin below replaces the claim.
        for id in [CapabilityID.previousBlock, .nextBlock, .exportCaretBlock] {
            #expect(!CapabilityRegistry.isEnabled(id, in: mountingWrite),
                    "\(id): never enabled before the editor it chains into exists")
            #expect(CapabilityRegistry.isEnabled(id, in: attached))
            #expect(CapabilityRegistry.isEnabled(id, in: inlineAttached),
                    "\(id): a book-inline/pool editor counts — attachment is the truth")
        }
    }

    /// Round-1 MINOR-1 (the related half): sealing works wherever a post
    /// is open OR an editor is attached — the book-inline/pool contexts
    /// (mode nil, editor attached) seal through their routed handler.
    @Test func sealPostIsAvailableWhereverItActuallyWorks() {
        #expect(CapabilityRegistry.isEnabled(
            .sealPost, in: CapabilityContext(mode: nil, writeEditorAttached: true)),
            "an attached book-inline/pool editor can seal")
        #expect(CapabilityRegistry.isEnabled(.sealPost, in: CapabilityContext(mode: .compare)))
        #expect(!CapabilityRegistry.isEnabled(.sealPost, in: CapabilityContext(mode: nil)),
                "no post, no editor — honestly grey")
    }

    // MARK: - Stage 1 ladder, round-2: A13(a) as registry facts (R2-2)

    /// Her A13(a), verbatim: *"Callouts (a) in Takes/Compare/Lenses + a
    /// shortcut"* — ruled into the friction batch by K2 and, at round 2,
    /// found never built. Both halves are registry facts now.
    ///
    /// **Red on the old registry by construction:** `.callout` declared
    /// `availability: writeEditor`, so every line below that asks for
    /// Takes/Lenses/Compare resolved `.unavailable`, and `shortcutLabel`
    /// was `nil` with no key mapping.
    @Test func theCalloutDoorReachesEverySurfaceSheNamed() {
        for mode in [PostMode.takes, .lenses, .compare] {
            #expect(CapabilityRegistry.availability(
                .callout, in: CapabilityContext(mode: mode)) == .act,
                "the frame is the BLOCK's — \(mode) sets it right there (A13(a))")
        }
        #expect(CapabilityRegistry.availability(
            .callout, in: CapabilityContext(mode: .write, writeEditorAttached: true)) == .act)
        #expect(CapabilityRegistry.capability(.callout).takesAccess == .native,
                "native, not move-and-execute — nothing needs to relocate to frame a block")
        // …and honestly grey where nothing can act. CANVAS is deliberately
        // out (not in her ask; one rule line + one handler if she wants it).
        #expect(!CapabilityRegistry.isEnabled(.callout, in: CapabilityContext(mode: nil)))
        #expect(!CapabilityRegistry.isEnabled(.callout, in: CapabilityContext(mode: .canvas)))
    }

    /// **VX-793 (PROVISIONAL P-915-B2-2) — the comments door reaches Compare.**
    /// Red on the old registry by construction: `.blockComments` declared
    /// `takeFamily`, which answers `.unavailable` for `mode == .compare`, so
    /// Comments… and ⌘⇧' were grey there for every block. Now the callout's
    /// named rule — the four surfaces whose panes carry a live block — and the
    /// act's one refusal for a door that finds no block in reach.
    @Test func theCommentsDoorReachesCompareAndNowhereNew() {
        for mode in [PostMode.takes, .lenses, .compare] {
            #expect(CapabilityRegistry.availability(
                .blockComments, in: CapabilityContext(mode: mode)) == .act,
                "\(mode): Comments… opens the target block's panel")
        }
        #expect(CapabilityRegistry.availability(
            .blockComments, in: CapabilityContext(mode: .write, writeEditorAttached: true)) == .act)
        for mode in [PostMode.read, .blocks, .canvas] {
            #expect(!CapabilityRegistry.isEnabled(.blockComments, in: CapabilityContext(mode: mode)),
                    "\(mode): unchanged — honestly grey")
        }
        #expect(!CapabilityRegistry.isEnabled(.blockComments, in: CapabilityContext(mode: nil)))
        #expect(CapabilityRegistry.capability(.blockComments).unavailableNote
                == "Click into a block first — comments live on the block you're in.",
                "the one refusal every board's door speaks with no block in reach")
    }

    @Test func theCalloutDoorHasItsShortcut() {
        #expect(CapabilityRegistry.capability(.callout).shortcutLabel == "⌥⌘C",
                "A13(a)'s second half")
        let key = EditorCommands.keyEquivalent(for: .callout)
        #expect(key?.0 == "c")
        #expect(key?.1 == [.command, .option])
    }

    /// Round-1 NIT-2: blooms exist only on the Takes board — Write and
    /// Lenses consumed `.closeAll` with a silent `break` while the menu
    /// item rendered enabled.
    @Test func closeAllTakesIsScopedToTheTakesBoard() {
        #expect(CapabilityRegistry.isEnabled(
            .closeAllTakes, in: CapabilityContext(mode: .takes)))
        #expect(!CapabilityRegistry.isEnabled(
            .closeAllTakes, in: CapabilityContext(mode: .write, writeEditorAttached: true)))
        #expect(!CapabilityRegistry.isEnabled(
            .closeAllTakes, in: CapabilityContext(mode: .lenses)))
    }

    // MARK: - 18o U1 — 17e (12): the sidebar toggle's grey is a REGISTRY fact

    /// The View-menu item greyed while a note-only (or quick-note) window was
    /// key — `.disabled(… windows.activeWindowKind != .full)`, a per-view
    /// if-statement — while the registry declared `.toggleSidebar` ALWAYS
    /// available: a gate the walk could not see (P-1: gating is data). With
    /// no key window known (the default context), there is no sidebar to
    /// toggle, exactly as the menu has always said. **RED ON OLD** (`always`).
    @Test func theSidebarToggleIsGreyWhereNoFullWindowIsKey() {
        #expect(CapabilityRegistry.availability(.toggleSidebar, in: CapabilityContext())
                == .unavailable,
                "no key window known ⇒ no sidebar to toggle — the registry says so itself")
    }

    /// …and the menu reads that fact FROM the registry rather than re-deriving
    /// it: its item is gated by `enabled(.toggleSidebar)`, and no menu item
    /// gates on the window registry's kind directly any more. **RED ON OLD.**
    @Test func theSidebarMenuItemReadsItsGreyFromTheRegistry() {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumTests
            .deletingLastPathComponent()  // App/Variorum
            .appendingPathComponent("Variorum/EditorCommands.swift")
        let file = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        #expect(!file.isEmpty, "the pin found the file it is about")
        let gatedFromTheRegistry = file.contains(
            "Button(verb(.toggleSidebar)) { windows.activeRouter?.sidebarShown.toggle() }\n"
            + "                .keyboardShortcut(\"s\", modifiers: [.command, .control])\n"
            + "                .disabled(!enabled(.toggleSidebar))")
        #expect(gatedFromTheRegistry, "the item's grey is the registry's answer")
        let gatesOnWindowKind = file.contains("activeWindowKind")
        #expect(!gatesOnWindowKind, "no menu item re-derives a window-kind gate")
    }

    /// The rule, whole (added with the fix — it names the new context field,
    /// so it cannot compile on the old tree; the two pins above are the
    /// red-on-old pair): only a FULL key window has a sidebar to toggle.
    @Test func theSidebarToggleActsOnlyInAFullWindow() {
        let kinds: [(WindowRegistry.Kind?, Capability.Availability)] = [
            (.full, .act), (.noteOnly, .unavailable), (.quickNote, .unavailable),
            (nil, .unavailable),
        ]
        for (kind, expected) in kinds {
            #expect(CapabilityRegistry.availability(
                .toggleSidebar, in: CapabilityContext(windowKind: kind)) == expected,
                    "\(String(describing: kind)) → \(expected)")
        }
        // The window gate is the sidebar's alone: a full window says nothing
        // about acts gated on a mode, an editor or a stack.
        #expect(!CapabilityRegistry.isEnabled(
            .closeAllTakes, in: CapabilityContext(windowKind: .full)))
    }

    /// The router carries the key window's kind into the context the menu
    /// reads — the plumbing the shell's `wireWorkspace` closure feeds.
    @Test func theRoutersContextCarriesTheKeyWindowsKind() {
        let router = CommandRouter()
        #expect(router.currentContext().windowKind == nil, "unwired: no window known")
        #expect(!router.isEnabled(.toggleSidebar))
        router.windowKind = { .full }
        #expect(router.currentContext().windowKind == .full)
        #expect(router.isEnabled(.toggleSidebar))
        router.windowKind = { .noteOnly }
        #expect(!router.isEnabled(.toggleSidebar), "a note-only window is key — grey")
    }
}
