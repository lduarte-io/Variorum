//
//  MeasuringHold.swift
//  VariorumMobile
//
//  VM-297 — THE LIBRARY'S ONE WRITER, HELD FOR A TIME: the third probe. This file is
//  compiled into the measuring build only (`MEASURING_BUILD`, the phone target's Debug
//  configuration on the measuring branch).
//
//  A library that is taking in what another device wrote keeps its one writer for as long
//  as that takes. This stands in for it: the writer is entered by the road every write
//  takes, reads nothing, writes nothing, and sleeps until its time is up. Readers are
//  answered meanwhile, and nothing on the main thread waits for it. It is no sync, and
//  each of its lines says so.
//
//  It lets go early as the app leaves the screen, so that the library is never held
//  through a suspension, at a Reset, as Record goes off, and where the selection it was
//  asked for changes before its cue.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, P4.)
//

#if MEASURING_BUILD

import Foundation
import Synchronization
import VariorumCore

/// How long the writer is held, and what is waited for before it is asked for, in milliseconds.
nonisolated struct MeasuringHoldTimes: Equatable, Sendable {
    /// From the last edit of the open tail to the asking. The editor's own clock runs out half a second after it, so the
    /// writer is held by the time the block's making is asked for.
    var afterTheLastEdit = 1_500
    /// How long a selection has stood still by the asking: three tenths of a second before its cue.
    var ofAStillSelection = 1_000
    /// From the writer's entering.
    var length = 4_000
    /// The same, for a note that is left and opened again before the writer is let go.
    var longerLength = 8_000

    /// For a note made for the third probe, by what its mark waits for. The one that waits for the idle clock and for no
    /// release after it is the one that is left and opened again: its page has gone by then.
    func length(in cue: MeasuringCue) -> Int { cue == .idleClock ? longerLength : length }
}

/// One hold, as far as it has come, its stamps on the record's clock.
nonisolated struct MeasuringHeld: Equatable, Sendable {
    enum LetGo: Equatable, Sendable {
        case itsTimeWasUp
        case theAppLeavesTheScreen
        case theNotesAreReset
        case recordWentOff
        case theSelectionChanged

        var words: String {
            switch self {
            case .itsTimeWasUp: "let go: its time was up"
            case .theAppLeavesTheScreen: "let go early: the app was leaving the screen"
            case .theNotesAreReset: "let go early: the notes were being reset"
            case .recordWentOff: "let go early: Record went off"
            case .theSelectionChanged: "let go early: the selection changed before its cue"
            }
        }
    }

    let visit: Int
    /// When its visit opened: its lines are timed from there, though the visit can be over.
    let opened: UInt64
    let milliseconds: Int
    let asked: UInt64
    /// The first line of what the writer was entered for; nil until its turn has come, and for good where none came.
    var entered: UInt64?
    /// Its last line. No other write begins before it, and the next one can begin before `returned` is stamped.
    var lettingGo: UInt64?
    var why: LetGo?
    /// The call has come back.
    var returned: UInt64?
    var isCommitted = false

    var committed: UInt64? { isCommitted ? returned : nil }
}

// MARK: - The hold

/// One at a time. The record owns it, a visit asks for it through the record, and it can outlive the visit.
@MainActor
final class MeasuringHold {
    let times: MeasuringHoldTimes
    private let clock: @Sendable () -> UInt64
    private var underWay: MeasuringHoldUnderWay?
    private var call: Task<Void, Never>?
    /// By visit, the last one it asked for: a selection that changes asks anew.
    private var over: [Int: MeasuringHeld] = [:]

    init(times: MeasuringHoldTimes, clock: @escaping @Sendable () -> UInt64) {
        self.times = times
        self.clock = clock
    }

    /// The one under way, from its asking until the main thread has heard that the call came back.
    var standing: MeasuringHeld? { underWay?.held }

    /// The last hold this visit asked for, under way or over; nil where it asked for none.
    func of(visit: Int) -> MeasuringHeld? {
        if let standing, standing.visit == visit { return standing }
        return over[visit]
    }

    /// Asks for the writer and goes on at once; nil where a hold stands. `isOver` is told on the main thread, once the
    /// writer is free again or where it could not be entered; nothing is tried a second time.
    func ask(
        for visit: Int, opened: UInt64, on database: AppDatabase, milliseconds: Int,
        isOver: @escaping @MainActor (MeasuringHeld) -> Void
    ) -> MeasuringHeld? {
        guard underWay == nil else { return nil }
        let hold = MeasuringHoldUnderWay(
            MeasuringHeld(visit: visit, opened: opened, milliseconds: milliseconds, asked: clock()), clock: clock)
        underWay = hold
        call = Task.detached(priority: .userInitiated) {
            var isCommitted = true
            do { try await database.write { _ in hold.keepTheWriter() } } catch { isCommitted = false }
            await self.cameBack(hold.returned(isCommitted: isCommitted), isOver)
        }
        return hold.held
    }

    /// Told to one that stands, whatever is left of its time: it hears it within one of its steps.
    func letGo(because why: MeasuringHeld.LetGo) { underWay?.letGo(because: why) }

    /// The last one asked for is over, and has been told of.
    func hasComeBack() async { await call?.value }

    private func cameBack(_ held: MeasuringHeld, _ isOver: @MainActor (MeasuringHeld) -> Void) {
        underWay = nil
        over[held.visit] = held
        isOver(held)
    }
}

/// What the writer's thread and the main one both reach.
nonisolated private final class MeasuringHoldUnderWay: Sendable {
    private struct State {
        var held: MeasuringHeld
        var told: MeasuringHeld.LetGo?
    }

    private let state: Mutex<State>
    private let clock: @Sendable () -> UInt64
    private let length: UInt64

    init(_ held: MeasuringHeld, clock: @escaping @Sendable () -> UInt64) {
        length = UInt64(held.milliseconds) * 1_000_000
        state = Mutex(State(held: held))
        self.clock = clock
    }

    var held: MeasuringHeld { state.withLock { $0.held } }

    /// The whole of what the writer is entered for, on its own thread and inside its transaction.
    func keepTheWriter() {
        let entered = clock()
        state.withLock { $0.held.entered = entered }
        while clock() < entered + length, state.withLock({ $0.told == nil }) { Thread.sleep(forTimeInterval: 0.02) }
        state.withLock { state in
            state.held.why = state.told ?? .itsTimeWasUp
            state.held.lettingGo = clock()
        }
    }

    func letGo(because why: MeasuringHeld.LetGo) { state.withLock { $0.told = $0.told ?? why } }

    func returned(isCommitted: Bool) -> MeasuringHeld {
        let returned = clock()
        return state.withLock { state in
            state.held.returned = returned
            state.held.isCommitted = isCommitted
            return state.held
        }
    }
}

// MARK: - The lines

/// What the record says of a hold, each time naming the visit whose clock the line is on.
nonisolated enum MeasuringHoldSaid: Equatable, Sendable {
    enum WhyNot: Equatable, Sendable {
        case oneStands(visit: Int)
        case theAppIsOffTheScreen
        case recordIsOff

        var words: String {
            switch self {
            case .oneStands(let visit): "the one of visit \(visit) stands"
            case .theAppIsOffTheScreen: "the app is off the screen, or about to leave it"
            case .recordIsOff: "Record is off"
            }
        }
    }

    case asked(MeasuringHeld)
    case notAsked(visit: Int, WhyNot)
    case isOver(MeasuringHeld)
    /// In a visit that opens while another's hold stands.
    case anotherStands(visit: Int, MeasuringHeld, for: UInt64)
    /// In that same visit, at the release.
    case anotherIsOver(visit: Int, MeasuringHeld)

    var words: String {
        let number = switch self {
        case .asked(let held), .isOver(let held): held.visit
        case .notAsked(let visit, _), .anotherStands(let visit, _, _), .anotherIsOver(let visit, _): visit
        }
        return "visit \(number) · a held writer, not sync · \(rest)"
    }

    private var rest: String {
        switch self {
        case .asked(let held):
            return "asked for, to be held for " + String(format: "%.1f seconds", Double(held.milliseconds) / 1000)
                + " from its entering"
        case .notAsked(_, let why): return "NOT ASKED FOR: \(why.words)"
        case .isOver(let held): return held.words
        case .anotherStands(_, let held, let time):
            return "the one of visit \(held.visit) stands as this note opens, asked for "
                + "\(MeasuringWords.milliseconds(time)) milliseconds before"
        case .anotherIsOver(_, let held):
            guard let lettingGo = held.lettingGo, let committed = held.committed else {
                return "the one of visit \(held.visit) is over, and no writer was let go: see its own line"
            }
            return "the one of visit \(held.visit) lets go at this line's time, committed "
                + "\(MeasuringWords.milliseconds(committed - lettingGo)) milliseconds after it"
        }
    }
}

nonisolated extension MeasuringHeld {
    /// Once it is over: why it was let go, and its three later stamps, counted from the asking.
    var words: String {
        func after(_ time: UInt64?) -> String { MeasuringWords.milliseconds(max(time ?? asked, asked) - asked) }
        guard let entered else {
            return "NOT ENTERED: the library gave no writer · answered \(after(returned)) milliseconds after the asking"
        }
        return [
            why?.words ?? "NOT LET GO",
            "milliseconds after the asking: entered \(after(entered)), letting go \(after(lettingGo)), "
                + (isCommitted ? "committed \(after(returned))" : "NOT COMMITTED, answered \(after(returned))"),
        ].joined(separator: " · ")
    }
}

#endif
