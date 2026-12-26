//
//  MeasuringVerdict.swift
//  VariorumMobile
//
//  VM-297 — DID IT WAIT BEHIND THE HOLD? The verdict of a visit whose note has the third
//  probe armed. This file is compiled into the measuring build only (`MEASURING_BUILD`,
//  the phone target's Debug configuration on the measuring branch).
//
//  A held visit says something of a busy library only if what it was made for was asked
//  for while the writer was held and began after the writer was let go. The verdict is
//  read from stamps alone, and says "cannot tell" where one is missing. It is judged by
//  the hold's last line and not by its COMMIT: the library has one writer, so whatever
//  begins after that line began after the COMMIT, while the stamp of the COMMIT is made
//  only once the call has come back.
//
//  It is written as soon as the hold is over and what was to wait has landed. The visit
//  can be over by then, so each of these lines names its visit and is timed from that
//  one's opening. (`notes/plans/vm-297-phone-editor-measuring-build.md`, P4.)
//

#if MEASURING_BUILD

import Foundation
import VariorumCore

// MARK: - The rule

/// What is known of a held visit, and what follows from it.
nonisolated struct MeasuringVerdict: Equatable, Sendable {
    /// What is to wait, by what the note was made for.
    enum Waiting: Equatable, Sendable {
        /// The visit's first making, whatever asks for it: the editor's idle clock, a Return or the leaving.
        case making
        /// The visit's first edit across blocks.
        case edit
    }

    /// When the library's writer came to it.
    enum Beginning: Equatable, Sendable {
        case at(UInt64)
        case unknown(WhyUnknown)
    }

    enum WhyUnknown: Equatable, Sendable {
        case theTraceDidNotStand
        case amongOtherTransactions
        case nothingWasWritten
        case theVisitEndedFirst
        case theNotesWereReset

        var words: String {
            switch self {
            case .theTraceDidNotStand: "when it began is not known: the trace on the writer did not stand"
            case .amongOtherTransactions: "when it began cannot be told from the writer's other transactions"
            case .nothingWasWritten: "nothing was written after the release"
            case .theVisitEndedFirst: "the visit ended before it had landed"
            case .theNotesWereReset: "the notes were reset before it had landed"
            }
        }
    }

    enum Answer: String, Equatable, Sendable {
        case yes
        case no
        case cannotTell = "cannot tell"
        case nothingWasAskedFor = "nothing was asked for"
    }

    /// Why the pass says nothing of a busy library, whatever the answer.
    enum Spoiled: Equatable, Sendable {
        case theWriterWasNotHeld
        /// So long after the writer's entering.
        case theKeyboardAsked(UInt64)

        var words: String {
            switch self {
            case .theWriterWasNotHeld: "no writer was held as it was asked for"
            case .theKeyboardAsked(let time):
                "the keyboard asked to change the page \(MeasuringWords.milliseconds(time)) milliseconds after the writer was "
                    + "entered"
            }
        }
    }

    let visit: Int
    let waiting: Waiting
    /// nil where the visit asked for nothing that could wait.
    var asked: UInt64?
    var beginning = Beginning.unknown(.theVisitEndedFirst)
    /// The visit's last hold; nil where none had been asked for.
    var held: MeasuringHeld?
    /// When the keyboard last asked to change the page and was allowed to.
    var keyboardAsked: UInt64?

    private var wasAskedForInside: Bool {
        guard let asked, let entered = held?.entered, let lettingGo = held?.lettingGo else { return false }
        return entered <= asked && asked <= lettingGo
    }

    var answer: Answer {
        guard asked != nil else { return .nothingWasAskedFor }
        guard wasAskedForInside, let lettingGo = held?.lettingGo else { return .no }
        switch beginning {
        case .at(let began): return began > lettingGo ? .yes : .no
        case .unknown: return .cannotTell
        }
    }

    /// Empty where the pass counts, and where nothing was asked for: a note opened to be looked at spoils nothing. The
    /// keyboard spoils a making alone: the edit across blocks is made by a key.
    var spoiled: [Spoiled] {
        guard asked != nil else { return [] }
        var why: [Spoiled] = []
        if !wasAskedForInside { why.append(.theWriterWasNotHeld) }
        if waiting == .making, let keyboardAsked, let entered = held?.entered, keyboardAsked > entered {
            why.append(.theKeyboardAsked(keyboardAsked - entered))
        }
        return why
    }
}

nonisolated extension MeasuringVerdict.Beginning {
    init(of making: MeasuringWriteTimes.Writer) {
        switch making {
        case .told(let own): self = .at(own.entered)
        case .noTraceYet: self = .unknown(.theTraceDidNotStand)
        case .cannotTell: self = .unknown(.amongOtherTransactions)
        }
    }

    /// An edit across blocks is not followed as a making is, so what stands for it is the first transaction that wrote and
    /// began after the release. The trace knows no transaction's owner.
    init(ofTheFirstWriteAfter lettingGo: UInt64?, in seen: [MeasuringTransaction], traceStood: Bool) {
        guard traceStood else {
            self = .unknown(.theTraceDidNotStand)
            return
        }
        let first = lettingGo.flatMap { lettingGo in seen.first { $0.wrote && $0.began > lettingGo } }
        self = first.map { .at($0.began) } ?? .unknown(.nothingWasWritten)
    }
}

// MARK: - Its line

nonisolated extension MeasuringVerdict {
    var words: String {
        var cells = ["visit \(visit)", "a held writer, not sync", "behind the hold: \(answer.rawValue)"]
        if let asked { cells += stamps(asked) }
        if !spoiled.isEmpty {
            cells.append("this pass does not count: " + spoiled.map(\.words).joined(separator: ", and "))
        }
        return cells.joined(separator: " · ")
    }

    private func stamps(_ asked: UInt64) -> [String] {
        let it = waiting == .making ? "the visit's first making" : "the visit's first edit across blocks"
        guard let held else { return ["\(it) was asked for, and no hold had been"] }
        guard let entered = held.entered, let lettingGo = held.lettingGo else {
            return ["\(it) was asked for, and the library gave no writer to hold"]
        }
        if asked < entered {
            return ["\(it) was asked for \(MeasuringWords.milliseconds(entered - asked)) milliseconds before the writer was entered"]
        }
        if asked > lettingGo {
            return ["\(it) was asked for \(MeasuringWords.milliseconds(asked - lettingGo)) milliseconds after the writer was let go"]
        }
        return [
            "\(it) was asked for \(MeasuringWords.milliseconds(asked - entered)) milliseconds after the writer was entered and "
                + "\(MeasuringWords.milliseconds(lettingGo - asked)) before it was let go",
            itsBeginning(against: lettingGo),
        ]
    }

    private func itsBeginning(against lettingGo: UInt64) -> String {
        switch beginning {
        case .unknown(let why): return why.words
        case .at(let began) where began <= lettingGo:
            return "it began \(MeasuringWords.milliseconds(lettingGo - began)) milliseconds before the release"
        case .at(let began):
            let time = MeasuringWords.milliseconds(began - lettingGo)
            return waiting == .making
                ? "it began \(time) milliseconds after the release"
                : "the first write after the release began \(time) milliseconds after it, and the trace does not say whose it is"
        }
    }
}

// MARK: - One held visit

/// What becomes of the one thing that is to wait in it. The record keeps it until its verdict is written, and what was
/// asked for keeps it until it lands: both can be after the visit is over.
@MainActor
final class MeasuringHeldVisit {
    private enum Landing {
        case making(MeasuringWriteTimes.Writer)
        case edit([MeasuringTransaction], traceStood: Bool)
        case unheard
    }

    let number: Int
    /// The note's id in the library.
    let post: String
    let isSpare: Bool
    /// Its verdict is timed from there.
    let opened: UInt64
    private let waiting: MeasuringVerdict.Waiting
    private let writer: MeasuringWriter
    /// Told each time that the verdict may have become due.
    private let tell: @MainActor (MeasuringHeldVisit) -> Void
    private var landing: Landing?
    private var isOver = false
    /// What the writer does from the first hold's asking on, in a note that waits for an edit.
    private var following: MeasuringRun?
    private var traceStood = false

    var keyboardAsked: UInt64?
    private(set) var asked: UInt64?

    init(
        _ number: Int, of note: MeasuringSeededNote, post: String, opened: UInt64, on writer: MeasuringWriter,
        tell: @escaping @MainActor (MeasuringHeldVisit) -> Void
    ) {
        self.number = number
        self.post = post
        isSpare = note.isSpare
        self.opened = opened
        self.writer = writer
        self.tell = tell
        waiting = note.cue == .stillSelection ? .edit : .making
    }

    /// Whether the next making is the one the verdict is about.
    var awaitsAMaking: Bool { waiting == .making && asked == nil }

    func makingIsAskedFor(at time: UInt64) {
        guard awaitsAMaking else { return }
        asked = time
    }

    func makingHasLanded(_ writer: MeasuringWriteTimes.Writer) { land(.making(writer)) }

    /// From before the first hold is asked for: while one stands the trace is neither set nor taken off, so that from here
    /// to the edit's end none of the writer's transactions is missed.
    func followTheWriter() {
        guard waiting == .edit, following == nil else { return }
        let run = MeasuringRun(on: writer)
        traceStood = writer.follow(run)
        following = run
    }

    func editIsAskedFor(at time: UInt64) {
        guard waiting == .edit, asked == nil else { return }
        asked = time
    }

    /// The structural door's work is over, its write with it.
    func editHasLanded() {
        guard waiting == .edit, asked != nil else { return }
        land(.edit(following.map(writer.stopFollowing) ?? [], traceStood: traceStood))
        following = nil
    }

    /// A making that was asked for is still heard to land. Of an edit nothing is heard any more: the page told of it.
    func visitIsOver() {
        isOver = true
        if let following { _ = writer.stopFollowing(following) }
        following = nil
        if waiting == .edit, asked != nil, landing == nil { landing = .unheard }
        tell(self)
    }

    private func land(_ landing: Landing) {
        guard self.landing == nil else { return }
        self.landing = landing
        tell(self)
    }

    /// Whether its verdict can be written now. `itsHoldStands`: what has landed is held against the hold's last line, so
    /// the hold has to be over; where nothing was asked for the visit's end is enough.
    func isDue(itsHoldStands: Bool) -> Bool { asked == nil ? isOver : landing != nil && !itsHoldStands }

    /// Against its last hold. What has not landed by now is not waited for: that is a Reset's verdict.
    func verdict(against held: MeasuringHeld?) -> MeasuringVerdict {
        let beginning: MeasuringVerdict.Beginning = switch landing {
        case .making(let writer): .init(of: writer)
        case .edit(let seen, let traceStood):
            .init(ofTheFirstWriteAfter: held?.lettingGo, in: seen, traceStood: traceStood)
        case .unheard: .unknown(.theVisitEndedFirst)
        case nil: .unknown(.theNotesWereReset)
        }
        return MeasuringVerdict(
            visit: number, waiting: waiting, asked: asked, beginning: beginning, held: held, keyboardAsked: keyboardAsked)
    }
}

#endif
