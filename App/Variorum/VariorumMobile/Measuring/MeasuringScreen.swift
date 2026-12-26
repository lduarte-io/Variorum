//
//  MeasuringScreen.swift
//  VariorumMobile
//
//  VM-297 — THE MEASURING SCREEN: the sitting's notes made, the recording started, handed
//  over and reset, and the four switches. This file is compiled into the measuring build
//  only (`MEASURING_BUILD`, the phone target's Debug configuration on the measuring branch).
//
//  One sheet of the timing readout's shape (`MobileTimingView`), opened from Settings ▸
//  Diagnostics, in the phone's own rows, switches and groups. Its words are in
//  `MeasuringSentences`, all but the sheet header's own Done.
//
//  WHAT IT SHOWS is of two kinds. How far the notes are is the sitting's own `progress`,
//  watched as it moves. Everything else is an ANSWER, held by the screen's model from the
//  act that gave it: `progress` cannot tell a making's failure from a Reset's, and the
//  record, the fence and the files tell nobody when they change.
//
//  No row is ever greyed out: pressed at the wrong time it says why, under itself.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, D-62's pieces 5 and 6, R-B63.)
//

#if MEASURING_BUILD

import Observation
import SwiftUI
import UIKit

// MARK: - The answers

/// What the screen's acts last answered, and the switches as they stood at the last reading. It decides nothing: the acts
/// are the sitting's and the record's.
@MainActor
@Observable
final class MeasuringScreenModel {
    /// The files to hand over, as the last asking answered.
    private enum Export {
        case notAsked
        case files([MeasuringRecord.ExportedFile])
        case refused
    }

    /// Asked at every reading, so that a library locked and opened again has its own sitting here. nil where none is open.
    private let findTheSitting: @MainActor () -> MeasuringSitting?
    private let record: MeasuringRecord
    private let readTheFence: @MainActor () -> (blocked: Int, isChecked: Bool)

    /// Each a sentence for its row, nil where the row has nothing to say. What an act makes untrue in another row is taken
    /// down with it.
    private var makingFailed: String?
    private var startRefused: String?
    private var resetSaid: String?
    private var export = Export.notAsked
    private var bookIsGiven = false

    private(set) var recordingIsOn = false
    private(set) var aidsOn: Set<MeasuringProbe> = []
    /// The fence's count, line by line.
    private(set) var requestsBlocked: [String] = []

    /// The question before a Reset stands.
    var asksToStartOver = false
    /// The system's share sheet stands, over `files`.
    var handsOver = false

    init(
        sitting: @escaping @MainActor () -> MeasuringSitting? = { MeasuringSittings.app.current },
        record: MeasuringRecord = .current,
        fence: @escaping @MainActor () -> (blocked: Int, isChecked: Bool) = {
            (blocked: MeasuringFence.refusedRequests, isChecked: MeasuringFence.launchCheckPassed)
        }
    ) {
        findTheSitting = sitting
        self.record = record
        readTheFence = fence
        look()
    }

    /// As the screen opens. The files are asked for here, as a making ends, after a Reset and at the press on Export, and
    /// never by a view: the asking writes the export and reads the whole recording.
    func opened() {
        askForTheFiles()
        look()
    }

    /// The record is not observable, so its switches are read again after every act and every press.
    private func look() {
        recordingIsOn = record.isOn
        aidsOn = Set(MeasuringProbe.allCases.filter { record.switchIsOn($0) })
        let fence = readTheFence()
        requestsBlocked = MeasuringSentences.requestsBlocked(fence.blocked, isChecked: fence.isChecked)
    }

    // MARK: The notes

    var underMakeTheNotes: [String] {
        guard let sitting = findTheSitting() else { return [MeasuringSentences.notOpen] }
        return MeasuringSentences.underMakeTheNotes(
            sitting.progress, notes: record.table.notes.count, failure: makingFailed)
    }

    func makeTheNotes() async {
        guard let sitting = findTheSitting() else { return }
        takeDownWhatAMakingChanges()
        let answer = await sitting.make()
        // Again, for what was said while it ran.
        takeDownWhatAMakingChanges()
        if case .failed(let why) = answer { makingFailed = MeasuringSentences.makingFailed(why) }
        // A making writes into the recording, and where it was refused the reason too.
        askForTheFiles()
        look()
    }

    private func takeDownWhatAMakingChanges() {
        makingFailed = nil
        startRefused = nil
        resetSaid = nil
    }

    // MARK: Starting to record

    var underStartRecording: [String] { [startRefused ?? MeasuringSentences.whatStartingDoes] }

    /// The book, for the screen to open; nil where the row says why instead. One screen is given it once, so that two quick
    /// presses open the book once. While the fence has not met this launch's own check the sitting is not asked: nothing is
    /// recorded from here in a launch whose block may not work.
    func startRecording() async -> String? {
        guard readTheFence().isChecked else {
            startRefused = MeasuringSentences.notConfirmed
            look()
            return nil
        }
        guard let sitting = findTheSitting() else {
            startRefused = MeasuringSentences.notOpen
            return nil
        }
        let answer = await sitting.startRecording()
        look()
        switch answer {
        case .recording(let book):
            startRefused = nil
            guard !bookIsGiven else { return nil }
            bookIsGiven = true
            return book
        case .refused(let why):
            startRefused = why
            return nil
        }
    }

    // MARK: The switches

    func turnRecording(on isOn: Bool) {
        record.isOn = isOn
        // It says that recording is off.
        resetSaid = nil
        look()
    }

    func turn(_ aid: MeasuringProbe, on isOn: Bool) {
        record.turn(aid, on: isOn)
        look()
    }

    // MARK: The export

    var files: [URL] {
        if case .files(let found) = export { found.map(\.url) } else { [] }
    }

    /// Of everything that would be handed over, added up; nil where there is nothing to hand over.
    var size: String? {
        guard case .files(let found) = export, !found.isEmpty else { return nil }
        return MeasuringSentences.size(bytes: found.reduce(0) { $0 + $1.bytes })
    }

    var underExport: [String] {
        switch export {
        case .notAsked: []
        case .files(let found):
            if found.isEmpty {
                [MeasuringSentences.noRecording]
            } else {
                record.isAllFromBeforeAReset(found) ? [MeasuringSentences.beforeTheReset] : []
            }
        case .refused: [MeasuringSentences.notExported]
        }
    }

    /// Asks again, and hands over what that answers. With nothing to hand over the row says so.
    func exportTheRecording() {
        askForTheFiles()
        handsOver = !files.isEmpty
        look()
    }

    private func askForTheFiles() {
        do {
            export = .files(try record.exportFiles())
        } catch {
            MeasuringLog.say("export: refused · \(MeasuringLog.reason(of: error))")
            export = .refused
        }
    }

    // MARK: Reset

    /// While it runs, how far it is; afterwards how it ended.
    var underReset: [String] {
        if let progress = findTheSitting()?.progress, case .resetting = progress {
            return [MeasuringSentences.progress(progress, notes: 0)]
        }
        return resetSaid.map { [$0] } ?? []
    }

    /// The press on the row: it asks, and resets nothing.
    func askToStartOver() { asksToStartOver = true }

    /// The question's own yes.
    func startOver() async {
        guard let sitting = findTheSitting() else {
            resetSaid = MeasuringSentences.notOpen
            return
        }
        resetSaid = nil
        let answer = await sitting.reset()
        makingFailed = nil
        startRefused = nil
        resetSaid = answer.sentence
        askForTheFiles()
        look()
    }
}

// MARK: - The screen

@MainActor
struct MeasuringScreen: View {
    let tokens: VoiceTokens
    /// Closes Settings and opens the book of this id.
    let onOpenBook: (String) -> Void
    @State private var model: MeasuringScreenModel
    @Environment(\.dismiss) private var dismiss

    init(
        tokens: VoiceTokens, model: MeasuringScreenModel = MeasuringScreenModel(),
        onOpenBook: @escaping (String) -> Void
    ) {
        self.tokens = tokens
        self.onOpenBook = onOpenBook
        _model = State(initialValue: model)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PhoneSheetHeader(
                tokens.path(MeasuringSentences.path), tokens: tokens, titleInk: tokens.phone.muted
            ) { dismiss() }
            .padding(.horizontal, PhoneMetrics.gutter)
            .padding(.top, PhoneMetrics.Space.s8)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    sittingGroup
                    switchesGroup
                    recordingGroup
                }
                .padding(.bottom, PhoneMetrics.Space.s48)
            }
        }
        .background(tokens.room.ignoresSafeArea())
        .task { model.opened() }
        .alert(MeasuringSentences.resetQuestion, isPresented: $model.asksToStartOver) {
            Button(MeasuringSentences.startOver, role: .destructive) {
                Task { await model.startOver() }
            }
            Button(MeasuringSentences.cancel, role: .cancel) {}
        } message: {
            Text(MeasuringSentences.resetKeepsTheRecording)
        }
        .sheet(isPresented: $model.handsOver) {
            MeasuringShareSheet(files: model.files) { model.handsOver = false }
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: The groups

    private var sittingGroup: some View {
        MobileSettingsGroup(MeasuringSentences.sittingGroup, tokens: tokens) {
            row(MeasuringSentences.makeTheNotes, under: model.underMakeTheNotes) {
                Task { await model.makeTheNotes() }
            }
            row(MeasuringSentences.startRecording, under: model.underStartRecording) {
                Task {
                    if let book = await model.startRecording() { onOpenBook(book) }
                }
            }
        }
    }

    private var switchesGroup: some View {
        MobileSettingsGroup(MeasuringSentences.switchesGroup, tokens: tokens) {
            switchRow(
                MeasuringSentences.recordingSwitch,
                isOn: Binding(get: { model.recordingIsOn }, set: { model.turnRecording(on: $0) }))
            ForEach(MeasuringProbe.allCases, id: \.self) { aid in
                switchRow(
                    MeasuringSentences.aid(aid),
                    isOn: Binding(get: { model.aidsOn.contains(aid) }, set: { model.turn(aid, on: $0) }))
            }
            facts([MeasuringSentences.aboutTheAids])
        }
    }

    private var recordingGroup: some View {
        MobileSettingsGroup(MeasuringSentences.recordingGroup, tokens: tokens) {
            VStack(alignment: .leading, spacing: 0) {
                exportRow
                lines(model.underExport)
            }
            facts(model.requestsBlocked)
            row(MeasuringSentences.resetEverything, tone: .alarm, under: model.underReset) {
                model.askToStartOver()
            }
        }
    }

    // MARK: The rows

    /// A row that acts, and what stands under it, with no hairline between the two.
    private func row(
        _ title: String, tone: PhoneActTone = .ink, under sentences: [String], act: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PhoneMenuRow(
                tokens.chromeLabel(title), tone: tone, tokens: tokens, inset: PhoneMetrics.gutter, action: act
            )
            .accessibilityLabel(title)
            lines(sentences)
        }
    }

    /// The phone's menu row with the size at its end, which `PhoneMenuRow` has no place for.
    private var exportRow: some View {
        Button {
            model.exportTheRecording()
        } label: {
            HStack(spacing: PhoneMetrics.Space.s12) {
                Text(tokens.chromeLabel(MeasuringSentences.exportTheRecording))
                    .phoneType(.control, tokens)
                    .foregroundStyle(tokens.ink)
                Spacer(minLength: 0)
                if let size = model.size {
                    Text(size)
                        .phoneType(.meta, tokens)
                        .foregroundStyle(tokens.phone.muted)
                }
            }
            .padding(.vertical, PhoneMetrics.Space.s4)
            .padding(.horizontal, PhoneMetrics.gutter)
        }
        .buttonStyle(PhoneMenuRowStyle())
        .accessibilityLabel(MeasuringSentences.exportTheRecording)
        .accessibilityValue(model.size ?? "")
    }

    /// The switch row of Settings ▸ Diagnostics.
    private func switchRow(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(tokens.chromeLabel(title))
                .phoneType(.control, tokens)
                .foregroundStyle(tokens.ink)
        }
        .tint(tokens.accent)
        .frame(minHeight: PhoneMetrics.RowHeight.menu)
        .padding(.horizontal, PhoneMetrics.gutter)
        .accessibilityLabel(title)
    }

    /// Sentences that stand as a row of their own.
    private func facts(_ sentences: [String]) -> some View {
        lines(sentences).padding(.top, PhoneMetrics.Space.s12)
    }

    @ViewBuilder
    private func lines(_ sentences: [String]) -> some View {
        if !sentences.isEmpty {
            VStack(alignment: .leading, spacing: PhoneMetrics.Space.s4) {
                ForEach(sentences, id: \.self) { sentence in
                    Text(tokens.chromeLabel(sentence))
                        .phoneType(.meta, tokens)
                        .foregroundStyle(tokens.phone.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityLabel(sentence)
                }
            }
            .padding(.horizontal, PhoneMetrics.gutter)
            .padding(.bottom, PhoneMetrics.Space.s12)
        }
    }
}

// MARK: - The system's share sheet

/// The files of one asking, handed to the system.
private struct MeasuringShareSheet: UIViewControllerRepresentable {
    let files: [URL]
    /// The sheet was closed, or what was chosen in it is done.
    let onEnd: () -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: files, applicationActivities: nil)
        controller.completionWithItemsHandler = { _, _, _, _ in onEnd() }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

#endif
