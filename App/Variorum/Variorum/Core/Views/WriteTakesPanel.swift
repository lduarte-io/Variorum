//
//  WriteTakesPanel.swift
//  Variorum
//
//  Taste-checkpoint fix round (Sitting 9, R87): the Phase 7 FanPanel is
//  RETIRED — this is Write's take machinery, scoped to ONE block, wearing
//  the SAME v2 card grammar as the Takes tab (one takes language in the
//  whole app): editable panes (the live editor migrates), the 3pt
//  "✓ chosen" bar, the growth doors (minting never chooses — R90; the
//  explicit blank-and-choose door beside them), the take lifecycle
//  (archive/lock/delete, refusals speaking), archived takes visible with
//  their way back, and the R84 note on journal-shaped posts.
//
//  It lives in the Mac's shared home because two features render it (Write's
//  `EditorView` and the book Index's `BookIndexView`). It constructs its own
//  `TakesViewModel` at `init`: the model's life is the SHEET's, which is what
//  `@State`'s `init(initialValue:)` is for, and `EditorView` is constructed
//  at sites in several features, none of them `RootView`, so a factory
//  threaded down to this sheet would touch every one of them (P39b).
//

import GRDB
import SwiftUI
import VariorumCore

struct WriteTakesPanel: View {
    let session: AppSession
    let postID: String
    let blockID: String
    @State private var model: TakesViewModel
    @State private var archived: [Variant] = []
    /// VX-135: the panel's routed-command registration (see `handleRouted`).
    @State private var commandToken: UUID?
    /// VX-154: the panel's report to the registry while it is up (the verbs
    /// that act where she writes are grey for as long as it holds).
    @State private var attachToken: UUID?
    /// The window's ⌘K palette while it stands over this panel, the one
    /// presentation whose `afterDismiss` is owed once its sheet has gone, and
    /// the one palette held while a sheet of the panel's own is up. The window
    /// composed it; the panel only renders it (A-982-8).
    @State private var paletteOverPanel: PaletteOverPanel?
    @State private var paletteOwed: PaletteOverPanel?
    @State private var paletteHeld: PaletteOverPanel?
    @Environment(ThemeStore.self) private var themeStore: ThemeStore?
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    private var tokens: VoiceTokens {
        themeStore?.tokens(for: scheme) ?? .fallback(for: scheme)
    }
    /// 17o batch c (her U-7): the editing indicator this surface pushes
    /// into every pane it composes — ONE resolution, in `ThemeStore`.
    private var indicator: EditingIndicatorStyle {
        ThemeStore.editingIndicator(of: themeStore)
    }

    private let column = TakesColumn(id: "write-panel-main", kind: .main)

    /// The registry ids this panel renders INLINE (13b Stage 3, 3D — the
    /// `.surface` door; walk-asserted): the archived list's Unarchive.
    /// **…and, since the post-13l polish round (ledger row 14 / F1), the four
    /// acts every card's ⋯ menu has rendered since Phase 7.** They were
    /// undeclared the whole time, which is exactly why the drift F1 went
    /// looking for was invisible: this panel carried Archive · Label · Lock ·
    /// Delete and the Takes board's cards carried the first two, and no walk
    /// could see it.
    static let surfaceCapabilities: [CapabilityID] = [
        .unarchiveTake, .archiveTake, .labelTake, .lockTake, .deleteTake,
        // VX-594 (R-601-4): the card ⌄ menu's "New branched take".
        .newTake,
        // The header's own "history" door (R-982-6).
        .showBlockHistory,
    ]

    /// VX-154: how the panel closes itself — `EditorView` passes the sheet's
    /// own binding road; nil (a direct host) falls back to `dismiss`.
    private let onClose: (() -> Void)?

    /// Where Export Block writes: nil (every host) is the save panel; a pin
    /// hands a file URL (`NoteExport`'s `destination` seam).
    private let exportDestination: ((String) -> URL?)?

    /// `model` is a pin's road in (it reads the request state the panel's
    /// acts set); the app passes nil and the panel builds its own, exactly as
    /// before — the construction P39b moved here stays here.
    init(
        session: AppSession, postID: String, blockID: String,
        onClose: (() -> Void)? = nil, model: TakesViewModel? = nil,
        exportDestination: ((String) -> URL?)? = nil
    ) {
        self.session = session
        self.postID = postID
        self.blockID = blockID
        self.onClose = onClose
        self.exportDestination = exportDestination
        let panelModel = model ?? TakesViewModel(session: session, postID: postID)
        // VX-154: this model serves ONE block — its ring never stands
        // outside it, and its archive receipt names this panel's list.
        panelModel.writePanelBlockID = blockID
        _model = State(initialValue: panelModel)
    }

    private var slot: Queries.RenderedBlock? {
        model.projection.slots.first { $0.blockID == blockID }
    }

    /// **VX-586 — the panel's title says WHERE the block sits, never its
    /// id** (her words: *"change it from the block ID showing in takes mode
    /// to block 1/10"*). It read "Takes — block D9B30289", the raw id 13g's
    /// R5-4 retired from both bars (*"stop showing the actual ID of the
    /// block … show 'block 1/1'"*); it now speaks the bars' ONE wording
    /// brain, `BlockLineLabel`, so the three faces cannot drift. The ordinal
    /// is the block's place in the note's current order (the panel's model
    /// projects the whole note); a block the projection does not hold — not
    /// landed yet, or gone from the note — reads "block —", the brain's own
    /// honest blank, never a wrong number. O(blocks) per render, the bar's
    /// own cost.
    static func title(blockID: String, slots: [Queries.RenderedBlock]) -> String {
        let index = slots.firstIndex { $0.blockID == blockID }
        return "Takes — " + BlockLineLabel.caret(
            ordinal: index.map { $0 + 1 }, of: slots.count)
    }

    private var fan: [Variant] {
        model.projection.fans[blockID] ?? []
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(Self.title(blockID: blockID, slots: model.projection.slots))
                    .font(.headline)
                    // VX-154: ⌘S's optional name, asked IN the panel (the
                    // Takes bar's ask, its own presentation here — Write's
                    // would hang off its bar beneath this sheet).
                    .savepointNameAsk(
                        Binding(get: { model.savepointAsk }, set: { model.savepointAsk = $0 }),
                        tokens: tokens, arrowEdge: .bottom
                    ) { pending, name in
                        // VX-347: the take ⌘S ASKED about, whichever way the field was left.
                        Task { await model.fileSavepoint(pending, named: name) }
                    }
                Spacer()
                // The panel's own history door (R-982-6): the bars' history
                // word stands beneath this window-modal sheet, where no click
                // reaches it. Over the panel, for the panel's block; a block
                // that has left the note shows the gone face and no door (P-2).
                if slot != nil {
                    Button(tokens.chromeLabel(BlockHistoryPath.doorLabel)) {
                        model.requestBlockHistory(blockID: blockID)
                    }
                    .buttonStyle(VoicedButtonStyle(tokens: tokens))
                    .help(BlockHistoryPath.doorHelp)
                }
                Button("Open Takes mode") {
                    // 13b 1b: composed routing (P-4) — and the ring lands
                    // bloomed on this block over there. A refused switch
                    // clears the parking (the round-1 MAJOR's half-a
                    // pattern); `requestMode` speaks the refusal itself.
                    session.commandRouter.pendingTakesLanding =
                        .bloom(postID: postID, blockID: blockID)
                    if !session.commandRouter.requestMode(.takes, postID: postID) {
                        session.commandRouter.pendingTakesLanding = nil
                    }
                    dismiss()
                }
                .help("The full board — every block's takes at once (⌘2)")
                // 13s-b U2: step 6's second half ("then Open Takes mode").
                .tourAnchor(.panelOpenTakesMode, cornerRadius: 6)
                Button("Close") { dismiss() }
            }
            if model.isJournalShaped {
                // R84's journal-entry note, its S5 half only — the Fragments
                // clause left with the bridge (2026-09-04; PROVISIONAL
                // wording, QUESTIONS #89).
                Text("Sync conflicts can add takes here; nothing is lost — "
                    + "choose what the entry shows.")
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // The post-13l polish round, batch 5 (routed flag 2): a receipt is
            // not a refusal. This slot painted `tokens.accent` whatever it
            // said — and in the TERMINAL voice `accent` and `chosen` are the
            // same hex, so every board receipt AND every board refusal wore
            // the colour the "✓ chosen" mark wears. The class is the model's
            // now, decided where the message is produced.
            if let status = model.status {
                Text(status.text)
                    .font(.caption)
                    .foregroundStyle(status.isRefusal ? tokens.alarm : tokens.muted)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if model.projection.sealed {
                Text("Sealed note — takes are viewable; choosing and new takes are frozen.")
                    .font(.caption)
                    .foregroundStyle(tokens.muted)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    if let slot {
                        ForEach(fan, id: \.id) { take in
                            card(take: take, slot: slot)
                        }
                        growthDoors(slot: slot)
                        if !archived.isEmpty {
                            // VX-321: the ONE literal the receipts that
                            // send her here name (`TakeStructureCopy`).
                            Text(TakeStructureCopy.archivedTakesHeader)
                                .font(tokens.small)
                                .foregroundStyle(tokens.muted)
                                .padding(.top, 6)
                            ForEach(archived, id: \.id) { take in
                                archivedCard(take: take)
                            }
                        }
                    } else {
                        Text("This block is no longer in the note.")
                            .foregroundStyle(tokens.muted)
                    }
                }
            }
            // 13s-b U2 (A3): the tour's card, while it runs at steps 5–6 —
            // drawn HERE, above the sheet's scrim, never under it on the
            // window. Nothing at all outside a tour.
            TourPanelSlot()
        }
        .padding(12)
        .frame(minWidth: 560, minHeight: 360)
        .background(tokens.surface)
        .task {
            await model.start()
        }
        .task { await loadArchived() }
        .onChange(of: model.projection) { _, _ in
            Task { await loadArchived() }
        }
        // VX-135 (her report: "command enter in a take from write's take
        // menu doesn't work to select the take as the chosen one"): while the
        // panel is up it answers ⌘⏎ itself. Write's own handler stands
        // beneath this sheet, and its `.choose` arm OPENS the caret block's
        // panel — already open — so the take whose pane is live here was never
        // chosen. Registered on appear, the panel is the LIFO top. VX-150: the
        // other take keys are claimed too (`handleRouted`). VX-154: so is
        // every other command about a block or a take — on THIS block — and
        // the panel tells the registry it is up, so the verbs that act where
        // she writes are grey while it is; only the note's own commands
        // still reach Write.
        .onAppear {
            commandToken = session.commandRouter.registerHandler { handleRouted($0) }
            attachToken = session.commandRouter.attachWriteTakesPanel(presentPalette: { takePalette($0) })
        }
        // ⌘K over the panel (R-982-3): the window's palette, handed over to
        // stand here rather than wait behind this sheet. A row picked in it is
        // held by the window and runs here, once the palette's sheet has gone
        // — the one point where a surface the act presents cannot collide
        // with a sheet still leaving (A-982-8).
        .sheet(item: $paletteOverPanel, onDismiss: paletteDismissed) { palette in
            palette.view
        }
        // The panel's own sheets. A ⌘K palette offered while one is up is
        // held, and each sheet's dismissal presents it (`presentHeldPalette`).
        .sheet(item: Binding(
            get: { model.takeLabelRequest },
            set: { model.takeLabelRequest = $0 }),
            onDismiss: presentHeldPalette
        ) { request in
            TakeLabelSheet(currentLabel: request.currentLabel) { label in
                Task { await model.setTakeLabel(request.variantID, label: label) }
            }
        }
        // VX-154: the presentations the panel's routed arms raise — the Takes
        // bar's own (`TakesBottomBar`'s sheets, the same model requests), so
        // a door pressed here acts HERE (P-2) instead of queueing a sheet
        // behind this one on the caret block. History & Lineage opens here,
        // over the panel, never in the note's full pane beneath this sheet
        // (`TakesViewModel.presentBlockHistory`, R-982-4).
        .sheet(item: Binding(
            get: { model.commentsRequest },
            set: { model.commentsRequest = $0 }),
            onDismiss: presentHeldPalette
        ) { target in
            CommentsPanel(session: session, blockID: target.blockID)
        }
        // VX-801 (VX-827 U3a): the history fallback is the Commits face; the
        // origin door keeps the panel through its own slot (gate G2).
        .sheet(item: Binding(
            get: { model.blockHistoryRequest },
            set: { model.blockHistoryRequest = $0 }),
            onDismiss: presentHeldPalette
        ) { request in
            BlockHistorySurface(
                session: session, request: request,
                onBack: { model.blockHistoryRequest = nil })
                .frame(
                    minWidth: CommitsFaceSheet.minWidth, idealWidth: CommitsFaceSheet.idealWidth,
                    minHeight: CommitsFaceSheet.minHeight, idealHeight: CommitsFaceSheet.idealHeight)
        }
        .sheet(item: Binding(
            get: { model.trayRequest },
            set: { model.trayRequest = $0 }),
            onDismiss: presentHeldPalette
        ) { request in
            TrayPanel(
                session: session, postID: request.postID,
                revealBlockID: request.revealBlockID)
        }
        .onDisappear {
            // A palette still held for one of the panel's own sheets goes with
            // the panel; detaching clears the router's fact with it.
            paletteHeld = nil
            if let commandToken {
                session.commandRouter.unregisterHandler(commandToken)
            }
            if let attachToken {
                session.commandRouter.detachWriteTakesPanel(attachToken)
            }
            model.teardown()
        }
    }

    /// The panel's routed-command handler. VX-135: ⌘⏎ chooses the take the
    /// ring is in — `TakesViewModel.chooseFocusedTake`, the Takes board's own
    /// arm, so the operations layer sets the pointer and, with no take
    /// clicked into, its real refusal speaks in the panel (P-2).
    ///
    /// VX-150: the REST of the take keys are the panel's too, on THIS block.
    /// Falling through, they reached Write's caret arms beneath the sheet —
    /// stepping re-opened (or, from a ⑂ badge, swapped in) the caret block's
    /// panel, the mints grew the caret block from the take Write shows there,
    /// and ⌘⇧A archived that shown take rather than the one the ring is in.
    /// Each arm is the Takes board's own body, passed this panel's column so
    /// the ring lands on a card the panel renders. ⎋ and ⌘⇧L are not take
    /// acts on a block and still reach Write.
    ///
    /// **VX-154 — every OTHER command about a block or a take is the panel's
    /// too.** Falling through, each reached Write's caret arm beneath the
    /// sheet: ⌘S asked for the caret's take, comments/callout/copy/history/
    /// origin/delete/archive addressed the caret block, the take↔block pair
    /// moved the caret's shown take, the structural verbs cut and joined at
    /// Write's caret, and ⌘⇧T swapped the sheet to the caret block's panel.
    /// The rule (the run record's § U3): the board's own arm with THIS block
    /// named; a take-needing act takes the ring's take — with no ring, ⌘S
    /// takes what the block shows (P-VX150-1's rule) while ⌥⌘⏎ refuses
    /// (⌘⇧A's); the verbs that cut, join or add blocks where she writes are
    /// grey while the panel is up and refuse here; ⌘⇧T closes the panel. The
    /// note's own commands (seal, versions, ⌘⇧S, the tray, find, ⌘⇧L) still
    /// reach Write — the same note either way.
    private func handleRouted(_ command: RoutedCommand) -> Bool {
        switch command {
        case .takes(let takes):
            return handleTakesKey(takes)
        // Every arm below: a block that has left the note acts on nothing —
        // the panel's one gone rule (VX-150's ladder), its own face's line.
        case .commit:
            guard let slot else { return refuseBlockGone() }
            commitRingTakeElseShown(slot: slot)
        case .comments:
            guard slot != nil else { return refuseBlockGone() }
            model.requestComments(blockID: blockID)
        case .callout(let edit):
            guard slot != nil else { return refuseBlockGone() }
            Task { await model.applyCallout(edit, blockID: blockID) }
        case .copyAllTakes:
            guard slot != nil else { return refuseBlockGone() }
            Task { await model.copyAllTakes(blockID: blockID) }
        case .takeToBlockBelow:
            guard slot != nil else { return refuseBlockGone() }
            // The ring's take, named — never what's shown (PROVISIONAL
            // P-U3-3: an act that takes a take OUT of the fan needs the
            // ring, ⌘⇧A's precedent; the board's own sentence).
            guard let ring = ringTakeID else {
                model.refuse(TakesStructureController.clickIntoATakeToMoveIt)
                return true
            }
            Task { await model.moveTakeIntoBlockBelow(blockID: blockID, variantID: ring) }
        case .takesToBlocks:
            guard slot != nil else { return refuseBlockGone() }
            Task { await model.turnTakesIntoBlocks(blockID: blockID) }
        case .showBlockHistory:
            guard slot != nil else { return refuseBlockGone() }
            model.requestBlockHistory(blockID: blockID)
        case .showOriginBlock:
            guard slot != nil else { return refuseBlockGone() }
            model.revealFocusedBlockOrigin(blockID: blockID)
        case .deleteBlock:
            guard slot != nil else { return refuseBlockGone() }
            Task { await model.deleteFocusedBlock(blockID: blockID) }
        case .archiveBlock:
            guard slot != nil else { return refuseBlockGone() }
            Task { await model.archiveFocusedBlock(blockID: blockID) }
        // File ▸ Export Block: this block, never Write's caret block beneath
        // the sheet — but only in the panel's own window: pressed in a window
        // she is in instead, the door is that window's, so the panel lets it
        // pass (A-982-11).
        case .exportBlock:
            guard standsInActiveWindow else { return false }
            guard slot != nil else { return refuseBlockGone() }
            Task {
                await ShellActions.exportBlock(
                    session: session, postID: postID, blockID: blockID,
                    destination: exportDestination)
            }
        // The block jumps move her caret where she writes: grey while the
        // panel is up in her window (the registry's `outsideWritesTakesPanel`),
        // so a jump reaching here past the grey is consumed with the panel's
        // line, never handed to Write's caret beneath the sheet. A jump from
        // another window is that window's, as Export Block's is.
        case .adjacentBlock:
            guard standsInActiveWindow else { return false }
            model.refuse(Self.actsInTheNoteNote)
        // The verbs that cut, join or add blocks where she writes: GREY while
        // the panel is up (the registry's `outsideWritesTakesPanel`), so a
        // dispatch only reaches here by a road that bypasses the menu — and it
        // is consumed with the panel's line, never handed to Write's caret.
        case .structural, .deleteInEveryTake, .insertBlockBelow, .addBlockAtEnd:
            model.refuse(Self.actsInTheNoteNote)
        // The NOTE's own commands — the same note the panel shows — and
        // `.pageFan`, which the registry greys in Write (the board's alone).
        case .toggleSeal, .saveNoteVersion, .showNoteVersions, .showNoteTray, .find, .pageFan:
            return false
        }
        return true
    }

    /// Whether the panel's own window is the one she is in — the window that
    /// was active when it attached (`CommandRouter.writeTakesPanelIsInActiveWindow`).
    private var standsInActiveWindow: Bool {
        attachToken.map { session.commandRouter.writeTakesPanelIsInActiveWindow($0) } ?? false
    }

    /// The take the panel's ring is in — nil when no card is live (the ring
    /// never stands outside this block: `TakesViewModel.writePanelBlockID`).
    private var ringTakeID: String? {
        model.focusedPane.flatMap { $0.blockID == blockID ? $0.variantID : nil }
    }

    /// ⌘S (VX-154): the take the ring is in; with no ring, the take the block
    /// SHOWS (PROVISIONAL P-U3-1 — P-VX150-1's ratified rule for ⌘T, and what
    /// Write's caret arm committed when the panel was the caret block's). The
    /// ring moves onto that take FIRST, so the take being committed is the one
    /// wearing the ring and the filing — which commits the take the ASK names
    /// (VX-347), whichever way the field is left — agrees with it. The ask is the Takes board's
    /// (`askSavepointName`: its seal refusal, its field), presented here.
    private func commitRingTakeElseShown(slot: Queries.RenderedBlock) {
        if ringTakeID == nil, let shown = slot.variantID {
            model.focus(.init(columnID: column.id, blockID: blockID, variantID: shown))
        }
        model.askSavepointName()
    }

    /// The panel's line for a verb that acts in the note itself, should one
    /// reach it while it is grey (PROVISIONAL copy — her copy pass, P-U3-6).
    static let actsInTheNoteNote = "That works in the note itself — close the takes panel first."

    /// How the panel closes itself (VX-154's ⌘⇧T): the host's road, else
    /// `dismiss`.
    private func closePanel() {
        if let onClose {
            onClose()
        } else {
            dismiss()
        }
    }

    /// The take keys (VX-135 · VX-150 · VX-154's ⌘⇧T).
    private func handleTakesKey(_ takes: TakesCommand) -> Bool {
        switch takes {
        // Ladder r1 (the escalated finding): NO take key acts on a block
        // that has left the note — one rule, one sentence, the mints' guard
        // on every arm. The ring SURVIVES the block leaving
        // (`authority.livePane` clears only on blur or a new focus; nothing
        // clears it when the pane unmounts) and `archiveVariant` needs no
        // placement (`ensurePlacementUnlocked` passes with none), so before
        // this guard ⌘⇧A really archived a take of the RELEASED original
        // while the panel's whole face said the block was gone — and the
        // ring keys' model refusals said "Click into a take first" over a
        // face with nothing to click into.
        case .choose:
            guard slot != nil else { return refuseBlockGone() }
            Task { await model.chooseFocusedTake() }
        case .stepPrev:
            guard slot != nil else { return refuseBlockGone() }
            Task { await model.stepTakes(by: -1) }
        case .stepNext:
            guard slot != nil else { return refuseBlockGone() }
            Task { await model.stepTakes(by: 1) }
        case .archive:
            guard slot != nil else { return refuseBlockGone() }
            Task { await model.archiveFocusedTake() }
        // ⌘T · ⌥⌘T · ⇧⌥⌘T — the growth doors' acts on this block, the ring
        // following onto the new card. A block that has left the note shows
        // no doors, so its keys say why rather than grow it.
        case .branch:
            guard let slot else { return refuseBlockGone() }
            // The take the ring is in, else what the block shows (PROVISIONAL
            // — the Takes bar's "+ take" rule; the dashed door below, which
            // names ⌘T, copies what's shown).
            let ring = model.focusedPane.flatMap { $0.blockID == blockID ? $0.variantID : nil }
            guard let from = ring ?? slot.variantID else {
                model.refuse("This block has no renderable take to branch from.")
                return true
            }
            Task {
                await model.branchTakeRevealed(
                    blockID: blockID, from: from, preferredColumnID: column.id)
            }
        case .blank:
            guard slot != nil else { return refuseBlockGone() }
            Task { await model.newBlankTakeRevealed(blockID: blockID, preferredColumnID: column.id) }
        case .blankChoose:
            guard slot != nil else { return refuseBlockGone() }
            Task { await model.newBlankTakeAsChosen(blockID: blockID, preferredColumnID: column.id) }
        // VX-154 (PROVISIONAL P-U3-4): ⌘⇧T — "open/close takes at the block
        // you're in" — CLOSES the panel, the toggle's close half (the board's
        // ⌘⇧T closes a bloom the same way). Falling through it reached
        // Write's `openCaretFan`, which swapped this sheet for the CARET
        // block's panel when the panel came from another block's ⑂ badge.
        case .toggleFan:
            closePanel()
        case .closeAll, .saveLens:
            return false
        }
        return true
    }

    /// The panel's own "no longer in the note" line, as a key's refusal (the
    /// key was the panel's — consumed, never handed down to Write's caret).
    private func refuseBlockGone() -> Bool {
        model.refuse("This block is no longer in the note.")
        return true
    }

    // MARK: - ⌘K over the panel (`notes/plans/fixes/vx-982-editor-take-panel-fixes.md`)

    /// Whether the panel is presenting a sheet of its own — a second sheet
    /// asked of it then would collide with that one.
    private var presentsItsOwnSheet: Bool {
        model.takeLabelRequest != nil || model.commentsRequest != nil
            || model.blockHistoryRequest != nil || model.trayRequest != nil
    }

    /// The router's offer of the window's palette, always taken, so the
    /// window opens nothing: presented over the panel now, or — while a sheet
    /// of the panel's own is up — held, the one offer pending, until that
    /// sheet has gone (PROVISIONAL P-982-4). The router counts a held palette
    /// as up, so ⌘K meanwhile does nothing.
    private func takePalette(_ palette: PaletteOverPanel) -> Bool {
        if presentsItsOwnSheet {
            paletteHeld = palette
        } else {
            present(palette)
        }
        return true
    }

    private func present(_ palette: PaletteOverPanel) {
        paletteOwed = palette
        paletteOverPanel = palette
    }

    /// One of the panel's own sheets has gone: the palette held for it is
    /// presented over the panel. On the next main-actor turn, so a panel
    /// leaving together with that sheet has dropped the palette first
    /// (`onDisappear`) and nothing is asked of a panel on its way out.
    private func presentHeldPalette() {
        Task { @MainActor in
            guard let held = paletteHeld, !presentsItsOwnSheet else { return }
            paletteHeld = nil
            present(held)
        }
    }

    /// The palette's sheet has gone (⎋, a pick, any road): the router hears
    /// first, then the window's held act runs.
    private func paletteDismissed() {
        let owed = paletteOwed
        paletteOwed = nil
        if let attachToken {
            session.commandRouter.writeTakesPanelPaletteDismissed(attachToken)
        }
        owed?.afterDismiss()
    }

    // MARK: - Cards (the one grammar)

    private func card(take: Variant, slot: Queries.RenderedBlock) -> some View {
        let isChosen = take.id == slot.variantID
        let key = TakesViewModel.PaneKey(
            columnID: column.id, blockID: blockID, variantID: take.id)
        return TakeCardFrame(isChosen: isChosen, tokens: tokens) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    if let label = take.label {
                        Text(label).font(tokens.small).foregroundStyle(tokens.muted)
                    }
                    if isChosen {
                        Text("✓ chosen").font(tokens.small).foregroundStyle(tokens.chosen)
                    }
                    if take.locked {
                        Text("locked").font(tokens.small).foregroundStyle(tokens.muted)
                    }
                    Spacer()
                    Button("✓") {
                        Task { await model.choose(blockID: blockID, variantID: take.id) }
                    }
                    .controlSize(.mini)
                    .disabled(isChosen)
                    .help("Choose this take — the note shows it (everywhere); ⌘⏎")
                    // 13u3 UNIT H: the four rows this panel has carried since
                    // Phase 7 are a COMPONENT now (`TakeCardMenu`), so the
                    // Takes board's live cards render the same list rather
                    // than a second copy of it — her F1 rule made structural.
                    // The chrome is this panel's own (the component's,
                    // since the 13u3 extraction — VX-155 resized its menu);
                    // the one word that moved is the label row, which said
                    // "Label…" here and "Label take…" on the card context
                    // menu, i.e. the two "matching" menus did not agree on it.
                    // VX-594 (R-601-4): the acts are wired ONCE on the model
                    // (`TakesViewModel.cardActs`) for this panel and the
                    // board's cards — the four rows above plus "New branched
                    // take", whose reveal lands the ring on THIS panel's new
                    // card (its own column).
                    TakeCardMenu(acts: model.cardActs(for: take, columnID: column.id))
                }
                PaneSurfaceView(
                    text: model.liveText(take),
                    isLive: model.isPaneLive(key),
                    tokens: tokens,
                    indicator: indicator,
                    role: "panel", variantID: take.id,
                    onFocusRequest: { model.focus(key) },
                    onEdit: { model.paneEdited(variantID: take.id, newText: $0) })
            }
        }
    }

    private func archivedCard(take: Variant) -> some View {
        TakeCardFrame(isChosen: false, tokens: tokens) {
            HStack(spacing: 8) {
                Text(take.workingText.isEmpty
                     ? "(empty take)" : String(take.workingText.prefix(120)))
                    .font(tokens.small)
                    .lineLimit(2)
                    .foregroundStyle(tokens.muted)
                Spacer()
                Button("Unarchive") { Task { await model.unarchiveTake(take.id) } }
                    .controlSize(.mini)
                Button(TakeCardMenuCopy.deleteTake, role: .destructive) {
                    Task { await model.deleteTake(take.id) }
                }
                .controlSize(.mini)
            }
        }
    }

    /// The growth doors — minting never chooses (R90); the new card gets
    /// the ring instantly; the explicit as-chosen door sits beside them.
    private func growthDoors(slot: Queries.RenderedBlock) -> some View {
        HStack(spacing: 8) {
            Button("＋ new take (branch)") {
                guard let from = slot.variantID else { return }
                Task {
                    if let take = await model.branchTake(blockID: blockID, from: from) {
                        model.focus(.init(columnID: column.id, blockID: blockID, variantID: take.id))
                    }
                }
            }
            .disabled(slot.variantID == nil)
            .help("A new take that starts as a copy of what's shown (⌘T)")
            // 13s-b U2: step 5's door, once the panel is up.
            .tourAnchor(.panelNewTake, cornerRadius: 5)
            Text("·").foregroundStyle(tokens.faint)
            Button("＋ blank take") {
                Task {
                    if let take = await model.newBlankTake(blockID: blockID) {
                        model.focus(.init(columnID: column.id, blockID: blockID, variantID: take.id))
                    }
                }
            }
            .help("A genuinely different take, from scratch — NOT chosen until you ✓ it (⌥⌘T)")
            Text("·").foregroundStyle(tokens.faint)
            Button("＋ blank & choose") {
                // MINOR-D2: the panel names its OWN column — with no pane
                // focused the reveal used to fall to "takes-main", a
                // column this panel never renders, and the ring vanished.
                Task {
                    await model.newBlankTakeAsChosen(
                        blockID: blockID, preferredColumnID: column.id)
                }
            }
            .help("The power gesture: a blank take that becomes the note's text right now (⇧⌥⌘T)")
        }
        .buttonStyle(.plain)
        .font(tokens.small)
        .foregroundStyle(tokens.muted)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(tokens.faint, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
        // P-8 (R-13u4-5's sweep, 13u4 UNIT S3): a `fixedSize` chrome label
        // states its own line policy, so its IDEAL width can never be a
        // wrapped one (the b6dae25 class's window-sizing hazard).
        // On the row, not each button: the three doors and their two ·
        // separators are ONE dashed line and wrap together or not at all.
        .lineLimit(1)
        .fixedSize()
    }

    private func loadArchived() async {
        archived = (try? await session.database.read { [blockID] db in
            try Variant
                .filter(Column("block_id") == blockID
                        && Column("deleted_at") == nil
                        && Column("status") == VariantStatus.archived.rawValue)
                .order(Column("fan_position"), Column("id"))
                .fetchAll(db)
        }) ?? []
    }
}
