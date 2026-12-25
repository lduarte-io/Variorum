//
//  PublishSheet.swift
//  Variorum (Mac)
//
//  Publish…'s sheet: the note down the left with a tick on each reading and
//  each take, the reader's own page on the right with what is in the file and
//  what is left out under it. The window shows it (`PublishPresenter`).
//

import SwiftUI
import VariorumCore

// MARK: - The sheet

struct PublishSheet: View {
    @Bindable var model: PublishModel

    @State private var pane = PublishPreviewPane()
    @State private var renaming = false

    @Environment(ThemeStore.self) private var themeStore: ThemeStore?
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    private typealias Copy = PublishCopy

    private var tokens: VoiceTokens {
        themeStore?.tokens(for: scheme) ?? .fallback(for: scheme)
    }

    var body: some View {
        VStack(spacing: 0) {
            head
            rule
            HStack(alignment: .top, spacing: 0) {
                choosing
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                Rectangle().fill(tokens.line).frame(width: 1)
                shown
                    .padding(16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            rule
            foot
        }
        .background(tokens.surface)
        // The two ceremony sheets' own measure, with room for a page.
        .frame(
            minWidth: 900, idealWidth: 1000, maxWidth: 1400,
            minHeight: 500, idealHeight: 680, maxHeight: 900)
    }

    private var rule: some View {
        Rectangle().fill(tokens.line).frame(height: 1)
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Copy.title(noteTitle: model.offer.title))
                .font(tokens.heading)
                .foregroundStyle(tokens.ink)
                .lineLimit(1)
            PublishProse(tokens: tokens, words: Copy.lead)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: The choosing

    private var choosing: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                PublishReadings(model: model, tokens: tokens, renaming: $renaming)
                ForEach(model.passages) { passage in
                    PublishPassageView(model: model, passage: passage, tokens: tokens)
                }
                PublishProse(tokens: tokens, words: Copy.remembers, ink: tokens.faint)
            }
            .padding(16)
        }
    }

    // MARK: What a reader gets

    private var shown: some View {
        VStack(alignment: .leading, spacing: 8) {
            PublishHeader(tokens: tokens, words: Copy.previewHeader, aside: Copy.previewAside)
            preview
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(tokens.line, lineWidth: 1))
            if let face = model.face {
                PublishLists(
                    inventory: face.edition.inventory, passages: model.passages, tokens: tokens)
            }
        }
    }

    @ViewBuilder
    private var preview: some View {
        switch model.shown {
        case .face(let face):
            PublishPreview(pane: pane, edition: face.edition)
        case .preparing:
            instead(Copy.preparing, ink: tokens.faint)
        case .stopped(let why):
            instead(why, ink: tokens.alarm)
        }
    }

    private func instead(_ words: String, ink: Color) -> some View {
        PublishProse(tokens: tokens, words: words, ink: ink, lines: 12)
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(tokens.card)
    }

    // MARK: The foot

    private var foot: some View {
        HStack(alignment: .center, spacing: 14) {
            Toggle(isOn: $model.withPage) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(Copy.pageTick)
                        .font(tokens.small)
                        .foregroundStyle(tokens.ink)
                        .lineLimit(1)
                    PublishProse(tokens: tokens, words: "\(Copy.pageIs) \(Copy.pageOffersTheEdition)")
                }
            }
            .toggleStyle(.checkbox)
            Spacer(minLength: 0)
            // While the reading is being renamed ⎋ and ⏎ are the field's.
            Button(tokens.chromeLabel(Copy.cancel)) { dismiss() }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                .keyboardShortcut(renaming ? nil : .cancelAction)
            Button(tokens.chromeLabel(Copy.publish)) {
                model.publish()
                dismiss()
            }
            .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .primary))
            .keyboardShortcut(renaming ? nil : .defaultAction)
            .disabled(!model.canPublish)
        }
        .padding(16)
    }
}

// MARK: - The readings

private struct PublishReadings: View {
    let model: PublishModel
    let tokens: VoiceTokens
    @Binding var renaming: Bool

    @State private var nameBefore = ""
    @FocusState private var namesHere: Bool

    private typealias Copy = PublishCopy

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            PublishHeader(tokens: tokens, words: Copy.readingsHeader, aside: Copy.readingsAside)
            ForEach(Array(model.readings.enumerated()), id: \.element) { place, reading in
                row(reading, place: place)
                if let notice = model.face?.readingNotices[reading] {
                    PublishNotice(tokens: tokens, words: notice)
                }
            }
        }
    }

    private func row(_ reading: Publishing.Source, place: Int) -> some View {
        let offersRename = reading == .note && !renaming
        return HStack(alignment: .firstTextBaseline, spacing: 6) {
            PublishTick(
                isOn: model.isTicked(reading), held: model.opens(reading) ? Copy.openingHeld : nil,
                name: shownName(reading, place: place), set: { model.set(reading, ticked: $0) })
            if reading == .note, renaming {
                nameField
            } else {
                Text(shownName(reading, place: place))
                    .font(tokens.small.weight(.semibold))
                    .foregroundStyle(model.isTicked(reading) ? tokens.ink : tokens.faint)
                    .lineLimit(1)
                    .layoutPriority(1)
            }
            Text("\u{00B7} \(reading == .note ? Copy.noteReading : Copy.lensReading)\(offersRename ? " \u{00B7}" : "")")
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
            if offersRename {
                Button(tokens.chromeLabel(Copy.rename)) {
                    nameBefore = model.name(of: .note)
                    renaming = true
                }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
            }
            Spacer(minLength: 0)
            opensHere(reading)
        }
    }

    /// The name as it stands, ⏎ and a click away keeping it and ⎋ putting back
    /// the one from before.
    private var nameField: some View {
        TextField(
            Copy.renameField,
            text: Binding(get: { model.name(of: .note) }, set: { model.renameNoteReading($0) }))
            .labelsHidden()
            .textFieldStyle(.plain)
            .font(tokens.small)
            .foregroundStyle(tokens.ink)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(tokens.card, in: RoundedRectangle(cornerRadius: 4))
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(tokens.line, lineWidth: 1))
            .frame(maxWidth: 160)
            .focused($namesHere)
            // A turn after the update that brings the field up. While an
            // assistive client reads the window, SwiftUI answers an ask made in
            // that update with the first view that takes the keyboard, which is
            // the preview (`notes/plans/vx-24-execution-plan.md` §6m).
            .task {
                await Task.yield()
                namesHere = true
            }
            .onSubmit { renaming = false }
            .onExitCommand {
                model.renameNoteReading(nameBefore)
                renaming = false
            }
            .onChange(of: namesHere) { _, here in
                if !here { renaming = false }
            }
    }

    private func opensHere(_ reading: Publishing.Source) -> some View {
        let opens = model.opens(reading)
        return Button { model.open(on: reading) } label: {
            HStack(spacing: 4) {
                Image(systemName: opens ? "largecircle.fill.circle" : "circle")
                    .foregroundStyle(opens ? tokens.accent : tokens.faint)
                Text(tokens.chromeLabel(Copy.opensHere))
                    .foregroundStyle(opens ? tokens.ink : tokens.faint)
                    .lineLimit(1)
            }
            .font(tokens.small)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!model.isTicked(reading))
        .accessibilityAddTraits(opens ? .isSelected : [])
        .help(model.isTicked(reading) ? "" : Copy.onlyATickedReadingOpens)
    }

    /// A name with nothing to see in it leaves an empty row, so the row says
    /// which reading it is instead.
    private func shownName(_ reading: Publishing.Source, place: Int) -> String {
        let name = model.name(of: reading)
        guard StoredText.isBlank(name) else { return name }
        return reading == .note ? Copy.namelessNoteReading : Copy.lens(place: place)
    }
}

// MARK: - A passage and its takes

private struct PublishPassageView: View {
    let model: PublishModel
    let passage: PublishPassage
    let tokens: VoiceTokens

    private typealias Copy = PublishCopy

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            PublishHeader(
                tokens: tokens, words: passage.heading, aside: count, isHers: passage.isNamed)
            ForEach(passage.takes, id: \.id) { take in
                PublishTakeCard(model: model, passage: passage, take: take, tokens: tokens)
            }
            // By place: two Lenses of one name can be said the same thing.
            ForEach(Array((model.face?.notices[passage.id] ?? []).enumerated()), id: \.offset) { _, notice in
                PublishNotice(tokens: tokens, words: notice)
            }
        }
    }

    private var count: String {
        if passage.isArchived { return Copy.everyTakeIsArchived }
        if !passage.hasWords { return Copy.noWords }
        return passage.takes.count == 1 && !model.hasTicks(passage)
            ? Copy.oneTakeAlwaysIn : Copy.takes(passage.takes.count)
    }
}

private struct PublishTakeCard: View {
    let model: PublishModel
    let passage: PublishPassage
    let take: VariorumFile.Take
    let tokens: VoiceTokens

    private typealias Copy = PublishCopy

    var body: some View {
        let isTicked = model.isTicked(take), goesOut = isTicked && passage.hasWords
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if model.hasTicks(passage) {
                PublishTick(
                    isOn: isTicked, held: model.isHeld(take, in: passage) ? Copy.lastTickHeld : nil,
                    name: PublishFace.opening(of: take.text) ?? Copy.blankTake,
                    set: { model.set(take, in: passage, ticked: $0) })
            }
            VStack(alignment: .leading, spacing: 4) {
                if StoredText.isBlank(take.text) {
                    Text(isTicked ? Copy.blankTake : Copy.blankTakeStartsUnticked)
                        .font(tokens.small)
                        .foregroundStyle(tokens.muted)
                        .lineLimit(2)
                } else {
                    PublishWords(tokens: tokens, words: take.text, ink: goesOut ? tokens.ink : tokens.muted)
                }
                if let label = take.label {
                    Text(Copy.label(label))
                        .font(tokens.small)
                        .foregroundStyle(tokens.faint)
                        .lineLimit(1)
                }
                if model.isAdded(take) {
                    Text(Copy.addedSince)
                        .font(tokens.small)
                        .foregroundStyle(tokens.accent)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            if let mark = model.face?.marks[take.id] { chip(mark) }
        }
        .padding(.vertical, 7)
        .padding(.horizontal, 9)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(goesOut ? tokens.takeTint : tokens.card)
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(tokens.takeLine, lineWidth: 1))
    }

    private func chip(_ mark: PublishFace.Mark) -> some View {
        let (words, ink): (String, Color) = switch mark {
        case .readBy(let readings): (Copy.readBy(readings), tokens.accent)
        case .noReading: (Copy.noReading, tokens.muted)
        case .pickedBy(let readings): (Copy.pickedBy(readings), tokens.alarm)
        }
        return Text(words)
            .font(tokens.small)
            .foregroundStyle(ink)
            .lineLimit(3)
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: 150, alignment: .trailing)
    }
}

/// A take's words as they are stored: no Markdown is drawn, the first lines are
/// shown, and a press shows the rest.
private struct PublishWords: View {
    let tokens: VoiceTokens
    let words: String
    let ink: Color

    @State private var showsWhole = false
    @State private var capped: CGFloat = 0
    @State private var oneMore: CGFloat = 0

    private static let lines = 5
    /// More than the shown lines can hold at any width the sheet has, so a take
    /// of any length costs the card the same.
    private static let shownCharacters = 1200

    private var start: String { String(words.prefix(Self.shownCharacters)) }
    private var isCut: Bool { oneMore > capped + 1 || start.count == Self.shownCharacters }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if showsWhole {
                text(words).lineLimit(nil)
            } else {
                text(start)
                    .lineLimit(Self.lines)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { capped = $0 }
                    .background(alignment: .topLeading) {
                        text(start)
                            .lineLimit(Self.lines + 1)
                            .fixedSize(horizontal: false, vertical: true)
                            .hidden()
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { oneMore = $0 }
                    }
            }
            if showsWhole || isCut {
                Button(tokens.chromeLabel(showsWhole ? PublishCopy.showLess : PublishCopy.showWhole)) {
                    showsWhole.toggle()
                }
                .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                .padding(.leading, -VoicedButtonStyle.labelInset)
            }
        }
    }

    private func text(_ words: String) -> some View {
        Text(verbatim: words)
            .font(tokens.body)
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - In the file, and left out

private struct PublishLists: View {
    let inventory: Publishing.Inventory
    let passages: [PublishPassage]
    let tokens: VoiceTokens

    private typealias Copy = PublishCopy

    private var frames: [(id: String, words: String)] {
        let headings = Dictionary(passages.map { ($0.id, $0.heading) }, uniquingKeysWith: { first, _ in first })
        return inventory.passages.compactMap { passage in
            passage.callout.map { (passage.block, Copy.callout($0, on: headings[passage.block] ?? "")) }
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 4) {
                PublishHeader(tokens: tokens, words: Copy.inHeader)
                PublishProse(tokens: tokens, words: Copy.inTheFile(inventory))
                ForEach(frames, id: \.id) { frame in
                    PublishProse(tokens: tokens, words: frame.words)
                }
                PublishHeader(tokens: tokens, words: Copy.outHeader)
                    .padding(.top, 6)
                PublishProse(tokens: tokens, words: Copy.leftOut(inventory.leftOut))
            }
        }
        .frame(height: 124)
    }
}

// MARK: - The pieces

/// A heading and what is said beside it. The author's own words keep their
/// case in either voice.
private struct PublishHeader: View {
    let tokens: VoiceTokens
    let words: String
    var aside: String?
    var isHers = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(isHers ? words : tokens.chromeLabel(words))
                .foregroundStyle(tokens.ink)
                .lineLimit(1)
                .layoutPriority(1)
            if let aside {
                Text("\u{00B7} \(aside)")
                    .foregroundStyle(tokens.faint)
                    .lineLimit(1)
            }
        }
        .font(tokens.small)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

private struct PublishProse: View {
    let tokens: VoiceTokens
    let words: String
    var ink: Color?
    var lines = 5

    var body: some View {
        Text(words)
            .font(tokens.small)
            .foregroundStyle(ink ?? tokens.muted)
            .lineLimit(lines)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// What an untick did, under the passage or the reading it did it to.
private struct PublishNotice: View {
    let tokens: VoiceTokens
    let words: String

    var body: some View {
        PublishProse(tokens: tokens, words: words, ink: tokens.commentInk, lines: 6)
            .padding(.vertical, 6)
            .padding(.horizontal, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tokens.commentTint, in: RoundedRectangle(cornerRadius: 6))
    }
}

/// A tick. `held` is why it cannot be taken off now: the box is then greyed and
/// says so on hover, and to VoiceOver.
private struct PublishTick: View {
    let isOn: Bool
    let held: String?
    let name: String
    let set: @MainActor (Bool) -> Void

    var body: some View {
        Toggle(isOn: Binding(get: { isOn }, set: set)) { Text(name).lineLimit(1) }
            .toggleStyle(.checkbox)
            .labelsHidden()
            .disabled(held != nil)
            .accessibilityHint(held ?? "")
            .help(held ?? "")
    }
}
