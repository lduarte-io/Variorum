//
//  PublishModel.swift
//  Variorum (Mac)
//
//  What the publish sheet holds: the one value it opened on, the choices as
//  they stand, and what they publish. Every rule of publishing is core's
//  (`Publishing.edition(of:_:)`), asked again after each change; the two holds
//  here are the sheet's own, so that no press of it leads to a dead end.
//

import Foundation
import Observation
import VariorumCore

/// One passage as the sheet lists it: a block of the note with its live takes.
nonisolated struct PublishPassage: Identifiable, Equatable, Sendable {
    /// The block's id in the note's value.
    let id: String
    /// The block's own name, or its place in the note.
    let heading: String
    let isNamed: Bool
    /// In fan order. An archived take is not offered and is not here.
    let takes: [VariorumFile.Take]
    /// Whether any of them has words. A block with none is no passage, and a
    /// tick on it would change nothing.
    let hasWords: Bool

    init(_ block: VariorumFile.Block, place: Int) {
        id = block.id
        heading = block.name ?? PublishCopy.passage(place: place)
        isNamed = block.name != nil
        takes = block.takes.filter { !$0.archived }
        hasWords = takes.contains { !StoredText.isBlank($0.text) }
    }

    /// Whether every take is archived, so there is nothing here to tick.
    var isArchived: Bool { takes.isEmpty }
}

/// What the choices publish, and what of it is said beside the passages.
/// Everything in it is read off one edition.
nonisolated struct PublishFace: Equatable, Sendable {
    /// What a card says of its take.
    enum Mark: Equatable, Sendable {
        case readBy([String])
        /// In the file, and read by no reading. Likeliest to be a draft.
        case noReading
        /// Not in the file, though these readings pick it.
        case pickedBy([String])
    }

    let edition: Publishing.Edition
    /// By the note's take ids.
    let marks: [String: Mark]
    /// By the note's block ids.
    let notices: [String: [String]]
    /// A reading that reads as another does, where no passage says so.
    let readingNotices: [Publishing.Source: String]

    init(_ edition: Publishing.Edition, of note: VariorumFile.Note) {
        self.edition = edition
        let names = Dictionary(
            zip(edition.origin.readings, edition.piece.readings.map(\.name)), uniquingKeysWith: { first, _ in first })
        func name(_ reading: Publishing.Source) -> String { names[reading] ?? "" }

        var marks: [String: Mark] = [:]
        for take in edition.inventory.passages.flatMap(\.takesIn) {
            marks[take] = edition.readers[take].map(Mark.readBy) ?? .noReading
        }
        var picked: [String: [String]] = [:]
        var notices: [String: [String]] = [:]
        // The sentence that last said each reading reads another take.
        var gaps: [Publishing.Source: (block: String, place: Int)] = [:]
        var readingNotices: [Publishing.Source: String] = [:]
        let blocks = Dictionary(note.blocks.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for notice in edition.notices {
            switch notice {
            case .blankBlock(let block):
                let showsWords = blocks[block]?.shownTake.map { !StoredText.isBlank($0.text) } ?? false
                notices[block, default: []].append(
                    showsWords ? PublishCopy.blankPassageShowsArchived : PublishCopy.blankPassage)
            case .readsAnotherTake(let reading, let block, let take, let reads):
                picked[take, default: []].append(name(reading))
                let takes = blocks[block]?.takes ?? []
                notices[block, default: []].append(PublishCopy.readsAnother(
                    name(reading), pickedIsArchived: takes.first { $0.id == take }?.archived ?? false,
                    reads: takes.first { $0.id == reads }.flatMap { Self.opening(of: $0.text) }))
                gaps[reading] = (block, notices[block, default: []].count - 1)
            case .readsTheSame:
                break
            }
        }
        for case .readsTheSame(let reading, let other) in edition.notices {
            if let gap = gaps[reading] {
                notices[gap.block]?[gap.place] += " " + PublishCopy.thenReadsTheSame(as: name(other))
            } else {
                readingNotices[reading] = PublishCopy.readsTheSame(name(reading), as: name(other))
            }
        }
        for (take, readings) in picked { marks[take] = .pickedBy(readings) }
        self.marks = marks
        self.notices = notices
        self.readingNotices = readingNotices
    }

    /// A take's first words, for a sentence that quotes it. Nil for a blank one.
    static func opening(of text: String) -> String? {
        StoredText.isBlank(text) ? nil : NoteCardFace.firstWords([text], cap: 60)?.lead
    }
}

@MainActor
@Observable
final class PublishModel: Identifiable {
    nonisolated enum Shown: Equatable, Sendable {
        case preparing
        case face(PublishFace)
        /// Nothing can be published, and why.
        case stopped(String)
    }

    let offer: PublishAct.Offer
    let passages: [PublishPassage]
    /// The readings the note offers, in its order.
    let readings: [Publishing.Source]
    private(set) var choices: Publishing.Choices
    private(set) var shown: Shown = .preparing
    /// Whether `shown` is what `choices` publish. False while a change settles.
    private(set) var isSettled = false
    /// Off at every open.
    var withPage = false
    /// Set by Publish…, and read once the sheet has gone. Nil is a cancel.
    private(set) var order: PublishAct.Order?

    @ObservationIgnored private let pause: Duration
    @ObservationIgnored private var settling: Task<Void, Never>?

    /// `pause` is how long a change waits for the next one before the page is
    /// made again.
    init(_ offer: PublishAct.Offer, pause: Duration = .milliseconds(250)) {
        self.offer = offer
        self.pause = pause
        passages = offer.note.blocks.enumerated().map { PublishPassage($1, place: $0 + 1) }
        readings = [.note] + offer.note.lenses.map { .lens($0.id) }
        choices = offer.start.choices
        settle(after: .zero)
    }

    var face: PublishFace? {
        if case .face(let face) = shown { face } else { nil }
    }

    // MARK: - The readings

    /// What a reading is called: the name typed here for the note's own, a
    /// Lens's name for a Lens.
    func name(of reading: Publishing.Source) -> String {
        switch reading {
        case .note: choices.noteReadingName
        case .lens(let id): offer.note.lenses.first { $0.id == id }?.name ?? ""
        }
    }

    func isTicked(_ reading: Publishing.Source) -> Bool { choices.readings.contains(reading) }
    func opens(_ reading: Publishing.Source) -> Bool { choices.opening == reading && isTicked(reading) }

    /// The reading that opens keeps its tick until another opens.
    func set(_ reading: Publishing.Source, ticked: Bool) {
        guard ticked != isTicked(reading), ticked || !opens(reading) else { return }
        if ticked {
            // A file opens on a ticked reading, and there may be none yet.
            if !isTicked(choices.opening) { choices.opening = reading }
            choices.readings.insert(reading)
        } else {
            choices.readings.remove(reading)
        }
        settle(after: pause)
    }

    func open(on reading: Publishing.Source) {
        guard isTicked(reading), choices.opening != reading else { return }
        choices.opening = reading
        settle(after: pause)
    }

    func renameNoteReading(_ name: String) {
        guard name != choices.noteReadingName else { return }
        choices.noteReadingName = name
        settle(after: pause)
    }

    // MARK: - The passages

    func isTicked(_ take: VariorumFile.Take) -> Bool { choices.takes.contains(take.id) }

    /// The takes of `passage` that are ticked.
    func ticked(in passage: PublishPassage) -> Int { passage.takes.count(where: isTicked) }

    /// A passage's one take has no tick: it is always in. One that is not
    /// ticked, as an untick remembered from when it had others leaves it, has
    /// one to put back.
    func hasTicks(_ passage: PublishPassage) -> Bool {
        passage.hasWords && (passage.takes.count > 1 || ticked(in: passage) == 0)
    }

    /// Whether this is the passage's last tick, which stays.
    func isHeld(_ take: VariorumFile.Take, in passage: PublishPassage) -> Bool {
        isTicked(take) && ticked(in: passage) == 1
    }

    func set(_ take: VariorumFile.Take, in passage: PublishPassage, ticked: Bool) {
        guard ticked != isTicked(take), !isHeld(take, in: passage) else { return }
        if ticked { choices.takes.insert(take.id) } else { choices.takes.remove(take.id) }
        settle(after: pause)
    }

    /// A take written, or brought back, since the last saved publication.
    func isAdded(_ take: VariorumFile.Take) -> Bool { offer.start.added.contains(take.id) }

    // MARK: - What it publishes

    var canPublish: Bool { isSettled && face != nil }

    func publish() {
        guard isSettled, let face else { return }
        order = PublishAct.Order(edition: face.edition, choices: choices, withPage: withPage)
    }

    /// Waits until what is shown is what the choices publish.
    func settled() async {
        while let settling, !isSettled { await settling.value }
    }

    /// Works the choices out again, off the main thread: the cost grows with
    /// the piece. A change made meanwhile takes this one's place.
    private func settle(after pause: Duration) {
        settling?.cancel()
        isSettled = false
        let note = offer.note, choices = choices
        settling = Task { [weak self] in
            if pause > .zero { try? await Task.sleep(for: pause) }
            guard !Task.isCancelled else { return }
            let shown = await Task.detached(priority: .userInitiated) { Self.shown(note, choices) }.value
            guard !Task.isCancelled else { return }
            self?.shown = shown
            self?.isSettled = true
        }
    }

    private nonisolated static func shown(_ note: VariorumFile.Note, _ choices: Publishing.Choices) -> Shown {
        do throws(Publishing.Stop) {
            return .face(PublishFace(try Publishing.edition(of: note, choices), of: note))
        } catch {
            let blocks = Dictionary(
                note.blocks.enumerated().map { ($1.id, (block: $1, place: $0 + 1)) },
                uniquingKeysWith: { first, _ in first })
            return .stopped(PublishCopy.stop(
                error, lenses: note.lenses.map { .lens($0.id) },
                passage: { id in blocks[id].map { PublishPassage($0.block, place: $0.place).heading } ?? "" },
                words: { blocks[$0]?.block.shownTake.flatMap { PublishFace.opening(of: $0.text) } }))
        }
    }
}
