//
//  MeasuringWriter.swift
//  VariorumMobile
//
//  VM-297 — THE LIBRARY'S ONE WRITER, AS THE RECORD TIMES IT: when a save's or a
//  making's transaction began, when it was committed, and how much ran between. This
//  file is compiled into the measuring build only (`MEASURING_BUILD`, the phone
//  target's Debug configuration on the measuring branch).
//
//  The library's pool has one writer connection, and the database library offers one
//  trace function for it. THE TRACE IS THE RECORD'S, not a visit's: set as the first
//  visit opens, taken off as the last one ends, on a serial queue of its own, so an
//  "off" can never run after a later "on".
//
//  NOT A WORD OF A STATEMENT IS KEPT OR PASSED ON. Of each statement the trace looks at
//  the first word, to know a BEGIN, a COMMIT, a ROLLBACK and a statement that writes,
//  and counts it. The connection can be handed a statement that carries a key, so
//  nothing of a text may ever reach the file, the log or a test's output, and the
//  statement's arguments are never asked for.
//
//  WHOSE A TRANSACTION IS. Other writers use the same connection. The runner's closure
//  is synchronous and so holds its thread from its first line to its last, and the
//  database library runs a synchronous write on the thread that asks for it. So a
//  transaction told on the closure's own thread between those two lines is the
//  closure's, and one told on any other thread is another writer's. Where that does not
//  give exactly the transactions the ask is made of, the line says "cannot tell".
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, 6.2 item 11, R-B25.)
//

#if MEASURING_BUILD

import Foundation
import GRDB
import Synchronization
import VariorumCore

// MARK: - What the trace tells

/// What a statement's first word says of it, and all that is taken from it.
nonisolated enum MeasuringStatement: Equatable, Sendable {
    case begin
    case commit
    case rollback
    /// It changes rows.
    case writes
    /// A piece of a trigger's own program: the database hands those over as a comment.
    case ofATrigger
    case other

    init(_ statement: String) {
        let itself = statement.drop(while: \.isWhitespace)
        if itself.hasPrefix("--") {
            self = .ofATrigger
            return
        }
        switch itself.prefix(while: \.isLetter).uppercased() {
        case "BEGIN": self = .begin
        case "COMMIT", "END": self = .commit
        case "ROLLBACK": self = .rollback
        case "INSERT", "UPDATE", "DELETE", "REPLACE": self = .writes
        default: self = .other
        }
    }
}

/// One transaction of the writer's.
nonisolated struct MeasuringTransaction: Equatable, Sendable {
    /// The thread it ran on.
    let thread: UInt64
    let began: UInt64
    var ended: UInt64 = 0
    var isCommitted = false
    var wrote = false
    /// Between its BEGIN and its end, both left out.
    var statements = 0
    var triggers = 0
    /// What the trace's own function took inside it.
    var trace: UInt64 = 0
}

// MARK: - One ask's times

/// The five stamps of one ask of the library, and what lay between two of them.
nonisolated struct MeasuringWriteTimes: Equatable, Sendable {
    /// Its own transactions, together: as a rule one, and for a making one for each block.
    struct Own: Equatable, Sendable {
        let entered: UInt64
        let ended: UInt64
        let isCommitted: Bool
        let transactions: Int
        let statements: Int
        let triggers: Int
        let trace: UInt64
        /// Other writers' writes that ended after the runner had entered and before this ask's own first began.
        let othersBefore: Int
    }

    enum Writer: Equatable, Sendable {
        case told(Own)
        /// The trace did not stand yet as the runner entered.
        case noTraceYet
        case cannotTell
    }

    let asked: UInt64
    /// nil when the runner never came to it.
    let runnerEntered: UInt64?
    let writer: Writer
    let replied: UInt64

    /// Which of the transactions seen between the runner's entering and its leaving are the ask's own.
    ///
    /// On the runner's own thread the ask's come first and in order. What follows them there and writes nothing is the
    /// pages' re-reading of what was just committed, which the database library runs inside the same turn. An ask that
    /// landed has exactly the transactions it is made of. One that was refused ends with the first that was rolled back.
    static func writer(
        seen: [MeasuringTransaction], onThread thread: UInt64, from entered: UInt64, to left: UInt64,
        madeOf count: Int, isRefused: Bool, traceStood: Bool
    ) -> Writer {
        let here = seen.filter { $0.thread == thread && $0.began >= entered && $0.ended <= left }
        let own = here.enumerated().filter { $0.offset == 0 || $0.element.wrote || !$0.element.isCommitted }.map(\.element)
        let isWhole = isRefused
            ? own.count <= count && own.last?.isCommitted == false && own.dropLast().allSatisfy(\.isCommitted)
            : own.count == count && own.allSatisfy(\.isCommitted)
        guard isWhole, let first = own.first, let last = own.last else { return traceStood ? .cannotTell : .noTraceYet }
        return .told(Own(
            entered: first.began, ended: last.ended, isCommitted: last.isCommitted, transactions: own.count,
            statements: own.reduce(0) { $0 + $1.statements }, triggers: own.reduce(0) { $0 + $1.triggers },
            trace: own.reduce(0) { $0 + $1.trace },
            othersBefore: seen.count(where: {
                $0.wrote && $0.thread != thread && $0.ended <= first.began && $0.ended >= entered
            })))
    }

    var words: String {
        func after(_ time: UInt64) -> String { MeasuringWords.milliseconds(time < asked ? 0 : time - asked) }
        var stamps = [runnerEntered.map { "runner entered \(after($0))" } ?? "the runner never came to it"]
        var between: [String] = []
        switch writer {
        case .told(let own):
            stamps.append("entered \(after(own.entered))")
            stamps.append("\(own.isCommitted ? "committed" : "ROLLED BACK") \(after(own.ended))")
            let count = own.transactions == 1 ? "" : " in \(own.transactions) transactions"
            between.append("between the two \(own.statements) statements and \(own.triggers) pieces of triggers\(count), "
                + "the trace's own \(MeasuringWords.milliseconds(own.trace))")
            if own.othersBefore > 0 {
                between.append("the writer first ended \(own.othersBefore) other \(own.othersBefore == 1 ? "write" : "writes")")
            }
        case .noTraceYet: stamps.append("entered and committed: no trace yet")
        case .cannotTell: stamps.append("entered and committed: cannot tell")
        }
        stamps.append("replied \(after(replied))")
        let cells = ["milliseconds after the asking: \(stamps.joined(separator: ", "))"] + between
            + ["an instrumented Debug build, signed out"]
        return cells.joined(separator: " · ")
    }
}

/// One ask as the runner's closure carries it: stamped at the closure's first line and at its last, on its own thread.
nonisolated final class MeasuringRun: Sendable {
    private struct Turn {
        let thread: UInt64
        let entered: UInt64
        let traceStood: Bool
        var left: UInt64?
        var seen: [MeasuringTransaction] = []
    }

    let asked: UInt64
    private let writer: MeasuringWriter
    private let turn = Mutex<Turn?>(nil)

    init(on writer: MeasuringWriter) {
        self.writer = writer
        asked = writer.clock()
    }

    func enter() {
        let entered = writer.clock()
        let stood = writer.follow(self)
        turn.withLock { $0 = Turn(thread: MeasuringWriter.thisThread(), entered: entered, traceStood: stood) }
    }

    func leave() {
        let seen = writer.stopFollowing(self)
        let left = writer.clock()
        turn.withLock { turn in
            turn?.left = left
            turn?.seen = seen
        }
    }

    func times(replied: UInt64, madeOf count: Int, isRefused: Bool) -> MeasuringWriteTimes {
        let turn = self.turn.withLock { $0 }
        var said = MeasuringWriteTimes.Writer.cannotTell
        if let turn {
            said = MeasuringWriteTimes.writer(
                seen: turn.seen, onThread: turn.thread, from: turn.entered, to: turn.left ?? replied, madeOf: count,
                isRefused: isRefused, traceStood: turn.traceStood)
        }
        return MeasuringWriteTimes(asked: asked, runnerEntered: turn?.entered, writer: said, replied: replied)
    }
}

// MARK: - The trace

nonisolated final class MeasuringWriter: Sendable {
    /// What a visit's file says of it.
    enum Standing: Equatable, Sendable {
        case fromHere
        case already
        /// The library handed out no writer: it is closed.
        case notSet
    }

    private struct Trace {
        /// The library whose writer wears it; nil when none does.
        var worn: AppDatabase?
        var underWay: MeasuringTransaction?
        /// The asks whose closures are running now, with what has ended since each began.
        var following: [ObjectIdentifier: [MeasuringTransaction]] = [:]
    }

    private struct Orders {
        var areHeld = false
        var held: [@Sendable () -> Void] = []
    }

    let clock: @Sendable () -> UInt64
    private let trace = Mutex(Trace())
    private let orders = Mutex(Orders())
    /// The one queue on which the trace is set and taken off. An order waits for the writer's turn and then holds the
    /// library's one writer for as long as setting or removing the trace takes, so one can stand before a save. Its class is
    /// the one the database library gives its own queues: a lower one would hold the writer for longer than the work takes.
    private let queue = DispatchQueue(label: "io.lduarte.VariorumMeasuring.writer", qos: .userInitiated)

    init(clock: @escaping @Sendable () -> UInt64) { self.clock = clock }

    static func thisThread() -> UInt64 {
        var id: UInt64 = 0
        pthread_threadid_np(nil, &id)
        return id
    }

    // MARK: On and off

    /// `tell` is called once the trace stands, off the main thread.
    func visitOpened(on database: AppDatabase, tell: @escaping @Sendable (Standing) -> Void) {
        order { [self] in
            guard trace.withLock({ $0.worn == nil }) else {
                tell(.already)
                return
            }
            do {
                try database.writeWithoutTransaction { connection in
                    connection.trace(options: [.statement, .profile]) { [weak self, unowned connection] event in
                        self?.heard(event, on: connection)
                    }
                    trace.withLock { $0.worn = database }
                }
                tell(.fromHere)
            } catch {
                tell(.notSet)
            }
        }
    }

    func lastVisitEnded() {
        order { [self] in
            guard let database = trace.withLock({ $0.worn }) else { return }
            // A library closed meanwhile has taken the connection, and the trace with it.
            try? database.writeWithoutTransaction { $0.trace(options: []) }
            trace.withLock { trace in
                trace.worn = nil
                trace.underWay = nil
            }
        }
    }

    /// While the record asks the library for nothing (`MeasuringRecord.quiet`) an order waits, and its place in the line
    /// with it. The trace itself goes on hearing.
    func holdOrders() { orders.withLock { $0.areHeld = true } }

    func releaseOrders() {
        let held = orders.withLock { orders in
            defer { orders = Orders() }
            return orders.held
        }
        for order in held { queue.async(execute: order) }
    }

    private func order(_ work: @escaping @Sendable () -> Void) {
        let isHeld = orders.withLock { orders in
            if orders.areHeld { orders.held.append(work) }
            return orders.areHeld
        }
        if !isHeld { queue.async(execute: work) }
    }

    /// TESTS ONLY: every order given so far has run.
    func ordersHaveRun() async {
        await withCheckedContinuation { continuation in queue.async { continuation.resume() } }
    }

    /// TESTS ONLY.
    var isWorn: Bool { trace.withLock { $0.worn != nil } }

    // MARK: What it hears

    /// Begins to keep what ends from here on, for one ask. Answers whether the trace stands.
    func follow(_ run: MeasuringRun) -> Bool {
        trace.withLock { trace in
            trace.following[ObjectIdentifier(run)] = []
            return trace.worn != nil
        }
    }

    func stopFollowing(_ run: MeasuringRun) -> [MeasuringTransaction] {
        trace.withLock { $0.following.removeValue(forKey: ObjectIdentifier(run)) ?? [] }
    }

    /// On the writer's own turn, for each statement as it begins and as it has run.
    private func heard(_ event: Database.TraceEvent, on connection: Database) {
        let at = clock()
        switch event {
        case .statement(let statement):
            // The only reading of a statement: its first word becomes a case, and the text is let go.
            let kind = MeasuringStatement(statement.sql)
            let thread = Self.thisThread()
            trace.withLock { trace in
                switch kind {
                case .begin: trace.underWay = MeasuringTransaction(thread: thread, began: at)
                case .commit: trace.underWay?.isCommitted = true
                case .rollback: trace.underWay?.isCommitted = false
                case .writes:
                    trace.underWay?.wrote = true
                    trace.underWay?.statements += 1
                case .ofATrigger: trace.underWay?.triggers += 1
                case .other: trace.underWay?.statements += 1
                }
                trace.underWay?.trace += clock() - at
            }
        case .profile:
            // Whether that statement ended the transaction is asked of the connection: a COMMIT that failed and a ROLLBACK
            // to a savepoint leave it open, and the first word would not say so.
            let isOpen = connection.isInsideTransaction
            trace.withLock { trace in
                guard !isOpen, var ended = trace.underWay else {
                    trace.underWay?.trace += clock() - at
                    return
                }
                trace.underWay = nil
                ended.ended = at
                ended.trace += clock() - at
                for run in Array(trace.following.keys) { trace.following[run]?.append(ended) }
            }
        }
    }
}

#endif
