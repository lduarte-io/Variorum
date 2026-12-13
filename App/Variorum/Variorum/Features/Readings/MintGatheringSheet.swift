//
//  MintGatheringSheet.swift
//  Variorum
//
//  THE MINT DOOR REQUIRES A RULE (R-13ic-4). The Bookcase's "Create
//  Gathering…" door (the New Book sheet) opens THIS sheet: the name and the
//  rule, drafted inline with the rule editor's own tree (`RuleTreeEditor` —
//  one face for one grammar), and Create disabled until the rule has a term.
//  It mints through the shelf's creation road
//  (`ReadingsViewModel.create(querySpec:)` — the duplicate-name guard inside
//  its runner closure), and the operation's `gatheringRequiresRule` guard
//  stands behind the disabled button.
//

import SwiftUI
import VariorumCore

struct MintGatheringSheet: View {
    /// The editor in MINT mode (`RuleEditorModel(session:mintingIn:)`) — the
    /// sheet's item, carrying the draft AND the name.
    let model: RuleEditorModel
    let readings: ReadingsViewModel

    @State private var refusal: String?
    @State private var minting = false
    @Environment(ThemeStore.self) private var themeStore: ThemeStore?
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    private var tokens: VoiceTokens {
        themeStore?.tokens(for: scheme) ?? .fallback(for: scheme)
    }

    /// The Create gate (R-13ic-4): a term must exist.
    private var canCreate: Bool { model.mintSpec != nil && !minting }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(RuleEditorCopy.mintTitle)
                .font(tokens.heading)
                .foregroundStyle(tokens.ink)
                .lineLimit(1)
            TextField("Name", text: Bindable(model).mintName)
            Text(tokens.chromeLabel(RuleEditorCopy.gatheringLead))
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
            RuleTreeEditor(model: model, tokens: tokens, emptyNotice: RuleEditorCopy.mintEmpty)
            // The quick path: two or more tags picked offer one lane per
            // tag; on switches the rule to "any of these" (R-1151-14). While
            // it is on, the lanes themselves are listed — one row each, in
            // the order the mint will make them, reordered by the app's drag
            // or the rows' Move Up / Move Down (VX-1275, PROVISIONAL
            // P-1232-B3-1); while it is off nothing is listed.
            if model.quickPathTagIDs != nil {
                VStack(alignment: .leading, spacing: 4) {
                    Text(tokens.chromeLabel(BookLanesCopy.section))
                        .font(tokens.small)
                        .foregroundStyle(tokens.faint)
                        .lineLimit(1)
                    VoicedChip(
                        tokens: tokens, text: BookLanesCopy.quickPathChip(on: model.lanePerTagOn),
                        on: model.lanePerTagOn,
                        action: pressQuickPath, lines: 1)
                        .lineLimit(1)
                        .fixedSize()
                    if model.lanePerTagOn, let lanes = model.quickPathLanes {
                        ReorderLineList(
                            tokens: tokens, count: lanes.count,
                            chipTitle: { index in
                                lanes.indices.contains(index) ? laneName(lanes[index]) : ""
                            },
                            move: { from, before in model.moveQuickPathLane(from: from, before: before) },
                            rowGap: 6, maxHeight: Self.lanesMaxHeight, probe: Self.lanesProbe
                        ) { index in
                            if lanes.indices.contains(index) { laneRow(lanes[index]) }
                        } menu: { index in
                            laneMenu(lanes, index)
                        }
                    }
                }
            }
            if let refusal {
                Text(refusal)
                    .font(tokens.small)
                    .alarmVoice()
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                Spacer()
                Button(tokens.chromeLabel("Cancel")) { dismiss() }
                    .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                    .keyboardShortcut(.cancelAction)
                Button(tokens.chromeLabel(RuleEditorCopy.mintCreate)) {
                    Task {
                        minting = true
                        defer { minting = false }
                        if await model.mint(through: readings) != nil {
                            dismiss()
                        } else {
                            // Refuse and KEEP: the sheet stays with her draft.
                            refusal = readings.lastError
                        }
                    }
                }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .primary))
                .keyboardShortcut(.defaultAction)
                .disabled(!canCreate)
            }
        }
        .padding(16)
        .frame(minWidth: 480, alignment: .leading)
        .background(tokens.surface)
        .task { await model.load() }
        #if DEBUG
        .onAppear { record() }
        .onChange(of: model.mintSpec) { _, _ in record() }
        .onChange(of: model.mintLanePerTag) { _, _ in record() }
        .onChange(of: refusal) { _, _ in record() }
        #endif
    }

    /// The lanes list's name in the DEBUG reorder oracle (`ReorderLineProbe`).
    static let lanesProbe = "new-gathering-lanes"
    /// The height the lanes list grows to before it scrolls — about nine
    /// lanes (PROVISIONAL P-1232-B3-1).
    static let lanesMaxHeight: CGFloat = 240
    /// The lanes list's row menu renders the lane menu's Move Up / Move Down
    /// on a lane not made yet — the drag's twins (VX-1275).
    static let contextMenuCapabilities: [CapabilityID] = [.moveLaneUp, .moveLaneDown]

    /// A lane as the gathering will name it: a one-tag lane reads as its tag
    /// (`GatheringLanes.displayName`'s first rung).
    private func laneName(_ tagID: String) -> String {
        model.tags.first { $0.id == tagID }?.name ?? ""
    }

    /// One lane's row: the grip and the lane's name in its tag's colour —
    /// whole, wrapping onto a second line and cut with "…" past it, inside
    /// its own row; the whole path on hover.
    private func laneRow(_ tagID: String) -> some View {
        let tag = model.tags.first { $0.id == tagID }
        return HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text("\u{283F}")
                .font(tokens.small)
                .foregroundStyle(tokens.faint)
                .help(BookLanesCopy.dragHelp)
            // Her words (a tag's name) — never `chromeLabel`'d.
            TagNameText(text: laneName(tagID), tag: tag.map(TagRef.row), fallback: tokens.ink)
                .font(tokens.small)
                .lineLimit(2)
                .truncationMode(.tail)
                .fixedSize(horizontal: false, vertical: true)
                .help(tag.map { "#" + $0.path } ?? "")
        }
    }

    /// A lane row's right-click: Move Up / Move Down, each drawn only where
    /// the lane can move (P-2).
    @ViewBuilder
    private func laneMenu(_ lanes: [String], _ index: Int) -> some View {
        if ReorderGaps.moved(lanes, at: index, up: true) != nil {
            Button(CapabilityRegistry.capability(.moveLaneUp).verb) {
                model.moveQuickPathLane(at: index, up: true)
            }
        }
        if ReorderGaps.moved(lanes, at: index, up: false) != nil {
            Button(CapabilityRegistry.capability(.moveLaneDown).verb) {
                model.moveQuickPathLane(at: index, up: false)
            }
        }
    }

    /// The quick path chip's press.
    private func pressQuickPath() {
        model.turnLanePerTag(!model.lanePerTagOn)
    }

    #if DEBUG
    private func record() {
        MintGatheringProbe.pressQuickPath = model.quickPathTagIDs == nil ? nil : { pressQuickPath() }
        MintGatheringProbe.drawn = .init(
            title: RuleEditorCopy.mintTitle, createEnabled: canCreate,
            emptyNotice: model.rows.isEmpty ? RuleEditorCopy.mintEmpty : nil,
            refusal: refusal,
            quickPath: model.quickPathTagIDs.map { _ in
                BookLanesCopy.quickPathChip(on: model.lanePerTagOn)
            })
    }
    #endif
}

#if DEBUG
/// **WHAT THE MOUNTED MINT SHEET DREW** (the `RuleEditorProbe` pattern).
@MainActor
enum MintGatheringProbe {
    struct Drawn: Equatable {
        var title: String
        var createEnabled: Bool
        var emptyNotice: String?
        var refusal: String?
        /// The lanes quick path's chip as drawn ("a lane for each tag: off"
        /// / "…: on"), nil when it is not offered (VX-1139).
        var quickPath: String? = nil
    }

    static var drawn: Drawn?
    /// The drawn chip's own press (nil while it is not offered).
    static var pressQuickPath: (() -> Void)?
}
#endif
