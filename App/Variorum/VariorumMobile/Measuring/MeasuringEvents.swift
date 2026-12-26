//
//  MeasuringEvents.swift
//  VariorumMobile
//
//  VM-297 — WHAT THE RECORD HOLDS, AND THE LINES IT IS WRITTEN AS. This file is
//  compiled into the measuring build only (`MEASURING_BUILD`, the phone target's
//  Debug configuration on the measuring branch).
//
//  A hook appends a value and nothing more; every line is made from such a value
//  by a pure function, off the main thread. Ranges are (start,length) in UTF-16
//  units, the editor's own; block ids are cut to six characters. An error is never
//  put into a line. (`notes/plans/vm-297-phone-editor-measuring-build.md`, P8.)
//

#if MEASURING_BUILD

import Foundation

/// One thing that happened, and when: nanoseconds from its visit's opening, or nil for the lines round the visits.
nonisolated struct MeasuringRecordEntry: Sendable {
    let at: UInt64?
    let event: MeasuringEvent
}

nonisolated enum MeasuringEvent: Sendable {
    /// Lines already made: a header.
    case lines([String])
    case visitOpened(MeasuringVisitOpened)
    case question(MeasuringQuestion)
    case change(MeasuringChange)
    /// Replacements that reached the storage and that no report told of.
    case unreported([MeasuringHeard], while: String)
    /// A change of the page found when no report was being answered.
    case pageMoved(MeasuringPage.Difference, while: String)
    case selection(NSRange, by: String)
    /// The text view first tells its input language, having told none as it was opened.
    case inputLanguage(String)
    case markCall(MeasuringMarkCall)
    /// The marked range was found to be another than the last time it was read, and no call was seen to do it.
    case markMoved(from: NSRange?, to: NSRange?, callsAreListenedTo: Bool)
    case stop(MeasuringStopped)
    /// Something the editor did of its own.
    case act(MeasuringAct)
    /// The half-second clock of the note's save coordinator ran out, with this many takes unsaved.
    case pause(takes: Int)
    case save(MeasuringSaveAsked)
    case saved(MeasuringSaveEnded)
    /// The trace on the library's one writer connection, as this visit finds it.
    case writer(MeasuringWriter.Standing)
    /// A moment the note waits for has come, and the mark is to say its word.
    case cue(MeasuringCueMoment)
    /// By the time the mark was told, it had another word to read.
    case cueNotShown(MeasuringMarkWord, theMarkReads: MeasuringMarkWord)
    /// iOS told of the keyboard; `pageHoldsIt` is nil where the page had gone.
    case keyboard(MeasuringKeyboardNotice, pageHoldsIt: Bool?)
    /// The page's own editing begins, or ends.
    case pageEditing(begins: Bool)
    case sheetClosed(MeasuringSheetClosed)
    case afterTheSheet(MeasuringAfterTheSheet)
    /// The second probe has acted at a closing of the takes sheet.
    case keyboardBack(MeasuringKeyboardBack)
    /// The first probe's button was pressed.
    case smallChange(MeasuringChangeSaid)
    /// The app is leaving the screen, put away, coming back or back.
    case away(MeasuringAppMove)
    /// The note's rows, read fresh from the library.
    case rows(MeasuringRowsRead)
    /// A reading of the rows that fell due while nothing was asked of the library.
    case rowsWait(visit: Int, MeasuringRowsMoment, MeasuringQuiet)
    /// The library's one writer, held by this build itself.
    case hold(MeasuringHoldSaid)
    /// Whether what was to wait behind a visit's hold did.
    case verdict(MeasuringVerdict)
    case leaving(page: MeasuringText)
    case finishing(MeasuringFinishing)
    case visitEnded(MeasuringVisitEnded)
}

nonisolated struct MeasuringVisitOpened: Sendable {
    let number: Int
    let note: MeasuringSeededNote
    let arming: MeasuringArming
    let opened: Date
    /// nil when the storage took the listener; else why the visit records the page's true difference alone.
    let notListening: String?
    let marksAreListenedTo: Bool
    /// The text view's own, as it is opened; nil when it tells none, and then a line of its own says when it first does.
    let inputLanguage: String?
    /// The typing traits the text view does not leave to iOS.
    let traitsSet: [String]
    let page: MeasuringText
}

nonisolated struct MeasuringQuestion: Sendable {
    let number: Int
    let range: NSRange
    let text: MeasuringText
    let byTheApp: Bool
    let selection: NSRange?
    let marked: NSRange?
    let firstBindingReached: Bool
    var answer = false
    var took: UInt64 = 0
}

/// One of the storage's two reports of an editing pass.
nonisolated struct MeasuringReport: Equatable, Sendable {
    let range: NSRange
    let delta: Int
    let marked: NSRange?
    let firstBindingReached: Bool
}

nonisolated struct MeasuringChange: Sendable {
    /// What it had to do with the question before it (`MeasuringStandingQuestion`).
    enum Asked: Equatable, Sendable {
        /// It is all that question asked.
        case byQuestion(Int)
        /// One of the passes that carried that question out.
        case partOfQuestion(Int)
        /// It takes out more than that question named, by so many characters.
        case beyondQuestion(Int, characters: Int)
        /// The marked text went, and nothing came in; the number is that of a question still to be carried out.
        case markedTextOut(stillStanding: Int?)
        /// Its new text is the marked text.
        case markedTextIn
        /// A question was allowed before it, but about another change.
        case aboutAnother(Int)
        case no

        /// Whether the editor was asked about all of it.
        var isAsked: Bool {
            switch self {
            case .byQuestion, .partOfQuestion: true
            case .beyondQuestion, .markedTextOut, .markedTextIn, .aboutAnother, .no: false
            }
        }

        var words: String {
            switch self {
            case .byQuestion(let number): "asked by question \(number)"
            case .partOfQuestion(let number): "part of what question \(number) asked"
            case .beyondQuestion(let number, let characters):
                "reaches \(MeasuringWords.characters(characters)) beyond what question \(number) asked"
            case .markedTextOut(let number?): "NOT ASKED FOR: the marked text taken out, question \(number) still stands"
            case .markedTextOut(nil): "NOT ASKED FOR: marked text taken out"
            case .markedTextIn: "NOT ASKED FOR: marked text put in"
            case .aboutAnother(let number): "NOT ASKED FOR: question \(number) was about another change"
            case .no: "NOT ASKED FOR"
            }
        }
    }

    enum Page: Equatable, Sendable {
        /// The heard replacements, made on a copy, give the page.
        case matches
        /// They do not: a change passed the listener by.
        case missed(MeasuringPage.Difference)
        /// Nothing listens in this visit: the page's true difference stands for the parts.
        case found(MeasuringPage.Difference?)
    }

    /// Its place among the changes, or among the app's own writes: the two are counted apart.
    var number = 0
    /// Written by the editor's own code with its edit processing off: a render, a take shown, a tail rewritten.
    var byTheApp = false
    let parts: [MeasuringHeard]
    let firstReport: MeasuringReport?
    let finalReport: MeasuringReport
    let asked: Asked
    let page: Page
    let crossing: MeasuringCrossing.Verdict
    /// The characters either side of a crossing change.
    let window: (before: String, after: String)?
    /// Where the editor routed it; nil when it did not come to that.
    var routed: String?
    /// The editor's own attribute writes while it answered; nil when they are not listened to.
    var writes: MeasuringAttributeWrites?
    /// Whether the storage was still the listening object everywhere; nil when nothing listens.
    var stillOurs: Bool?
    var fellBack = false
    /// From the question for it, or from the first thing heard of it, to the end of the editor's answer.
    var whole: UInt64 = 0
    var wholeIsFromTheQuestion = false
    /// The identity audit's own time; nil when it did not run.
    var audit: UInt64?
    /// What the record itself took of `whole`.
    var own: UInt64 = 0
}

nonisolated struct MeasuringMarkCall: Sendable {
    let call: String
    /// nil when the call ends the marked text.
    let text: MeasuringText?
    let selected: NSRange?
    let before: NSRange?
    let after: NSRange?
}

nonisolated struct MeasuringStopped: Sendable {
    enum Kind: Equatable, Sendable {
        case desyncRecovery
        case identityAudit
        case other(String)
        /// The editor left TextKit 2: nothing after it is a reading of today's editor.
        case fallback
    }

    let kind: Kind
    let place: String
    /// What of the visit's was under way.
    let during: String
    /// This visit's stops, this one counted.
    let counts: MeasuringStop.Counts
    /// How many recorded notes were open: with more than one, and none of them answering, it is written in each.
    let openVisits: Int
}

/// What stands in the open tail as what was typed is about to be landed, before the editor looks at it.
nonisolated struct MeasuringFinishing: Equatable, Sendable {
    let marked: NSRange?
    let tail: Int
    /// Anything the editor would make into blocks.
    let holdsSomethingToMake: Bool

    var words: String {
        let what = tail == 0 ? "the open tail is empty"
            : "the open tail holds \(MeasuringWords.characters(tail)), \(holdsSomethingToMake ? "something" : "nothing") to make"
        return "what was typed is about to be landed · \(what) · marked \(MeasuringWords.told(marked))"
    }
}

/// What was left in the open tail as a visit ended: in no block, and so in no save.
nonisolated enum MeasuringLeftover: Equatable, Sendable {
    case none
    case stands(MeasuringText)
    /// The editor had gone, and its tail with it.
    case notRead

    var words: String {
        switch self {
        case .none: "text in no block as the visit ended: none"
        case .stands(let text):
            "TEXT IN NO BLOCK AND IN NO SAVE as the visit ended: \(MeasuringWords.characters(text.length)), \(text.quoted)"
        case .notRead: "text in no block as the visit ended: could not be read, the editor had gone"
        }
    }
}

/// What a visit's closing lines say.
nonisolated struct MeasuringVisitEnded: Sendable {
    var number = 0
    var row = ""
    var why = ""
    var ended = Date(timeIntervalSince1970: 0)
    var crossings = MeasuringCrossing.Count()
    var appWrites = 0
    var listening = false
    /// How often the storage was found to be still the listening object, of how often it was asked.
    var stillOurs = 0
    var asked = 0
    /// Changes the listener did not hear whole, of the changes it was held against the page for.
    var missed = 0
    var compared = 0
    var questions = 0
    var questionsByTheApp = 0
    /// Questions and reports, and those of them the binding made at the app's start did not reach.
    var bindingReads = 0
    var bindingMisses = 0
    var attributePasses = 0
    var writesOutside: Int?
    var marksUnknown = 0
    var stops = MeasuringStop.Counts()
    /// The whole time of the changes timed from their question, and of those timed from the first call heard of them.
    var fromTheQuestion = MeasuringSpread()
    var fromTheFirstCall = MeasuringSpread()
    var audit = MeasuringSpread()
    var own = MeasuringSpread()
    var ownInAll: UInt64 = 0
    var refusedRequests = 0
    var fenceChecked = false
    var leftover = MeasuringLeftover.notRead
}

/// The median and the largest of some times.
nonisolated struct MeasuringSpread: Sendable {
    private var times: [UInt64] = []

    mutating func add(_ time: UInt64) { times.append(time) }
    var count: Int { times.count }
    var median: UInt64 { times.isEmpty ? 0 : times.sorted()[times.count / 2] }
    var largest: UInt64 { times.max() ?? 0 }
}

// MARK: - The lines

nonisolated enum MeasuringWords {
    static func lines(for entry: MeasuringRecordEntry) -> [String] {
        switch entry.event {
        case .lines(let lines): return lines
        case .visitOpened(let one): return opened(one)
        case .question(let one): return [timed(entry, "asked \(one.number)", question(one))]
        case .change(let one):
            return [timed(entry, one.byTheApp ? "app write \(one.number)" : "change \(one.number)", change(one))]
        case .unreported(let parts, let place):
            return [timed(entry, "unreported", "\(told(parts)) · no report told of it, \(place)")]
        case .pageMoved(let difference, let place):
            return [timed(entry, "page moved", "\(told(difference)) · found \(place), and no report told of it")]
        case .selection(let range, let by): return [timed(entry, "selection", "\(told(range)) · \(by)")]
        case .inputLanguage(let language):
            return [timed(entry, "language", "input language \(language) · the text view had told none until now")]
        case .markCall(let one): return [timed(entry, "marked", markCall(one))]
        case .markMoved(let from, let to, let listened):
            let who = listened
                ? "no call was seen to do it: UNKNOWN" : "UNKNOWN by which call: calls about marked text are not listened to"
            return [timed(entry, "marked", "\(told(from)) -> \(told(to)) · \(who)")]
        case .stop(let one): return [timed(entry, "STOP", stop(one))]
        case .act(let one):
            let (name, words) = one.line
            return [timed(entry, name, words)]
        case .pause(let takes):
            return [timed(entry, "pause", "the half-second clock ran out, with \(takes) \(takes == 1 ? "take" : "takes") unsaved")]
        case .save(let one): return [timed(entry, "save \(one.number)", one.words)]
        case .saved(let one): return [timed(entry, "saved \(one.number)", one.words)]
        case .writer(let standing): return [timed(entry, "writer", told(standing))]
        case .cue(let moment): return [timed(entry, "cue", moment.words)]
        case .cueNotShown(let word, let reads):
            return [timed(entry, "cue", "\(MeasuringSentences.mark(word).debugDescription) NOT SHOWN: the mark reads "
                + MeasuringSentences.mark(reads).debugDescription)]
        case .keyboard(let notice, let holds):
            return [timed(entry, "keyboard", "\(notice.words) · \(pageHolds(holds))")]
        case .pageEditing(let begins):
            return [timed(entry, "editing", "the page's own editing \(begins ? "begins" : "ends")")]
        case .sheetClosed(let one): return [timed(entry, "sheet", one.words)]
        case .afterTheSheet(let one): return [timed(entry, "sheet", one.words)]
        case .keyboardBack(let one): return [timed(entry, "probe", one.words)]
        case .smallChange(let said): return [timed(entry, "probe", said.words)]
        case .away(let move): return [timed(entry, "away", move.words)]
        case .rows(let one):
            let lines = one.lines
            return [timed(entry, "rows", lines[0])] + lines.dropFirst()
        case .rowsWait(let visit, let moment, let quiet):
            return [timed(entry, "rows", "\(moment.words(visit: visit)) · \(quiet.words)")]
        case .hold(let said): return [timed(entry, "hold", said.words)]
        case .verdict(let one): return [timed(entry, "verdict", one.words)]
        case .leaving(let page): return [timed(entry, "leaving", "page as left \(page.quoted)")]
        case .finishing(let one): return [timed(entry, "finish", one.words)]
        case .visitEnded(let one): return ended(one)
        }
    }

    private static func timed(_ entry: MeasuringRecordEntry, _ what: String, _ rest: String) -> String {
        let name = what.padding(toLength: max(12, what.count + 1), withPad: " ", startingAt: 0)
        return String(format: "%9.1f ", Double(entry.at ?? 0) / 1_000_000) + name + rest
    }

    // MARK: Small words

    static func told(_ range: NSRange) -> String { "(\(range.location),\(range.length))" }
    static func told(_ range: NSRange?) -> String { range.map { told($0) } ?? "none" }

    static func characters(_ count: Int) -> String { "\(count) \(count == 1 ? "character" : "characters")" }

    static func milliseconds(_ time: UInt64) -> String { String(format: "%.2f", Double(time) / 1_000_000) }

    static func moment(_ date: Date) -> String {
        let words = DateFormatter()
        words.locale = Locale(identifier: "en_US_POSIX")
        words.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        return words.string(from: date)
    }

    static func told(_ one: MeasuringHeard) -> String {
        let worn = one.attributes.isEmpty ? "" : " wearing \(one.attributes.joined(separator: ", "))"
        return "\(told(one.range)) \(one.old.quoted) -> \(one.new.quoted) [\(one.call)]\(worn)"
    }

    static func told(_ parts: [MeasuringHeard]) -> String { parts.map { told($0) }.joined(separator: "; then ") }

    static func told(_ difference: MeasuringPage.Difference) -> String {
        "\(told(difference.range)) \(difference.old.quoted) -> \(difference.new.quoted)"
    }

    private static func signed(_ delta: Int) -> String { delta < 0 ? "\(delta)" : "+\(delta)" }

    private static func binding(_ reached: [Bool]) -> String {
        reached.allSatisfy { $0 } ? "first binding here"
            : reached.contains(true) ? "FIRST BINDING HERE AT ONE REPORT ONLY" : "FIRST BINDING NOT HERE"
    }

    // MARK: A question and a change

    private static func question(_ one: MeasuringQuestion) -> String {
        let cells = [
            "\(told(one.range)) \(one.text.quoted) by \(one.byTheApp ? "the app itself" : "the keyboard")",
            "selection \(told(one.selection))",
            "marked \(told(one.marked))",
            one.answer ? "yes" : "NO",
            binding([one.firstBindingReached]),
            "took \(milliseconds(one.took))",
        ]
        return cells.joined(separator: " · ")
    }

    private static func change(_ one: MeasuringChange) -> String {
        var cells: [String] = []
        switch one.page {
        case .matches, .missed:
            cells.append("\(one.parts.count) \(one.parts.count == 1 ? "part" : "parts"): \(told(one.parts))")
        case .found(let difference):
            let itself = difference.map { told($0) } ?? "none"
            cells.append("not listened to, true difference \(itself)")
        }
        let first = one.firstReport.map { "\(told($0.range)) \(signed($0.delta))" } ?? "NOT GIVEN"
        cells.append("first \(first)")
        cells.append("final \(told(one.finalReport.range)) \(signed(one.finalReport.delta))")
        if !one.byTheApp {
            cells.append(one.asked.words)
            cells.append(crossing(one))
            cells.append("routed: \(one.routed ?? "nowhere")")
        }
        if case .matches = one.page { cells.append("page matches") }
        if case .missed(let difference) = one.page { cells.append("MISSED: true difference \(told(difference))") }
        let marks = [one.firstReport?.marked, one.finalReport.marked]
        cells.append(marks[0] == marks[1]
            ? "marked \(told(one.finalReport.marked))" : "marked \(told(marks[0])) then \(told(marks[1]))")
        if let writes = one.writes {
            let over = writes.range.map { " over \(told($0))" } ?? ""
            cells.append("editor's attribute writes \(writes.count)\(over)")
        }
        if let ours = one.stillOurs { cells.append(ours ? "storage still ours" : "STORAGE NO LONGER OURS") }
        if one.fellBack { cells.append("TEXTKIT 1: NOT A READING OF TODAY'S EDITOR") }
        cells.append(binding([one.firstReport?.firstBindingReached, one.finalReport.firstBindingReached].compactMap { $0 }))
        let start = one.wholeIsFromTheQuestion ? "the question" : "the first call"
        let audit = one.audit.map { milliseconds($0) } ?? "not run"
        cells.append("took \(milliseconds(one.whole)) from \(start), of it audit \(audit), record \(milliseconds(one.own))")
        return cells.joined(separator: " · ")
    }

    private static func crossing(_ one: MeasuringChange) -> String {
        switch one.crossing {
        case .inside: return "inside one block"
        case .closedAnEmptyTail: return "closed the empty tail"
        case .offTheMap: return "OFF THE BLOCK MAP"
        case .crossed(let asked, let shape):
            let window = one.window.map { " between \($0.before.debugDescription) and \($0.after.debugDescription)" } ?? ""
            return "CROSSED A BLOCK \(asked ? "after asking" : "WITHOUT ASKING"), \(told(shape))\(window)"
        }
    }

    private static func told(_ shape: MeasuringCrossing.Shape) -> String {
        switch shape {
        case .hers: return "like hers"
        case .notHers: return "not like hers"
        case .cannotTell(.noSelectionKnown): return "cannot tell: no selection known"
        case .cannotTell(.severalParts(let one)):
            switch one {
            case .hers: return "cannot tell: more than one part (as one change it would be like hers)"
            case .notHers: return "cannot tell: more than one part (as one change it would not be like hers)"
            case .noSelectionKnown: return "cannot tell: more than one part, and no selection known"
            }
        }
    }

    private static func markCall(_ one: MeasuringMarkCall) -> String {
        let what = one.text.map { text in "\(text.quoted) selected \(told(one.selected))" } ?? "ended"
        return "\(what) [\(one.call)] · \(told(one.before)) -> \(told(one.after))"
    }

    private static func stop(_ one: MeasuringStopped) -> String {
        let which: String
        switch one.kind {
        case .desyncRecovery: which = "the desync recovery"
        case .identityAudit: which = "the identity audit"
        case .other(let sentence): which = sentence.debugDescription
        case .fallback:
            return "THE EDITOR LEFT TEXTKIT 2 · from here on this visit is not a reading of today's editor · \(one.during)"
        }
        let among = one.openVisits > 1 ? " · \(one.openVisits) recorded notes are open" : ""
        return "passed: \(which) · at \(one.place) · \(one.during) · this visit so far: \(told(one.counts))\(among)"
    }

    private static func told(_ standing: MeasuringWriter.Standing) -> String {
        switch standing {
        case .fromHere: "the trace on the library's writer stands from here on, and a save before this line has no trace yet"
        case .already: "the trace on the library's writer stood before this visit opened"
        case .notSet: "NO TRACE: the library gave no writer to set it on, and no save of this visit has the writer's times"
        }
    }

    static func told(_ counts: MeasuringStop.Counts) -> String {
        "desync recovery \(counts.desyncRecoveries), identity audit \(counts.identityAudits), other \(counts.others)"
    }

    // MARK: A visit's first and last lines

    private static func opened(_ one: MeasuringVisitOpened) -> [String] {
        var title = "== visit \(one.number) · row \(one.note.row) · marker \(one.note.marker)"
        title += " · \(one.arming.words) · opened \(moment(one.opened)) =="
        let listening = one.notListening.map { "NOT LISTENING, so the page's true difference alone is recorded: \($0)" }
        let cells = [
            listening ?? "listening on the view's own storage",
            "calls about marked text \(one.marksAreListenedTo ? "listened to" : "not listened to")",
            "input language \(one.inputLanguage ?? "not told")",
            "typing traits \(one.traitsSet.isEmpty ? "all iOS's own" : one.traitsSet.joined(separator: ", "))",
            "page \(one.page.quoted)",
        ]
        let first = MeasuringRecordEntry(at: 0, event: .lines([]))
        return [title, timed(first, "open", cells.joined(separator: " · "))]
    }

    /// The sentence `MeasuringRecord.totals` adds up over a whole file.
    static func bindingSentence(_ misses: Int, of reads: Int) -> String {
        "the first binding did not reach \(misses) of \(reads) questions and reports"
    }

    private static func ended(_ one: MeasuringVisitEnded) -> [String] {
        func spread(_ times: MeasuringSpread) -> String {
            times.count == 0 ? "none" : "\(milliseconds(times.median)) and \(milliseconds(times.largest))"
        }
        func line(_ cells: String...) -> String { "  " + cells.joined(separator: " · ") }
        let crossed = one.crossings
        let shapes = "like hers \(crossed.hers), not like hers \(crossed.notHers), cannot tell \(crossed.cannotTell)"
        let listener = one.listening
            ? "still ours \(one.stillOurs) of \(one.asked) · missed \(one.missed) of \(one.compared)" : "not listening"
        let outside = one.writesOutside.map { "\($0)" } ?? "not counted"

        var lines: [String] = []
        lines.append("== end of visit \(one.number) · row \(one.row) · \(one.why) · \(moment(one.ended)) ==")
        lines.append(line(
            "changes \(crossed.changes)",
            "crossed a block without asking \(crossed.crossed) (\(shapes); of more than one part \(crossed.inSeveralParts))",
            "crossed after asking \(crossed.crossedAfterAsking)",
            "off the block map \(crossed.offTheMap)",
            "the app's own writes \(one.appWrites)"))
        lines.append(line(
            listener,
            "attribute-only passes \(one.attributePasses)",
            "attribute calls outside the reports \(outside)",
            "marked text moved by an unknown call \(one.marksUnknown)"))
        lines.append(line(
            "questions \(one.questions), of them by the app itself \(one.questionsByTheApp)",
            bindingSentence(one.bindingMisses, of: one.bindingReads)))
        lines.append(line(
            "stops passed: \(told(one.stops))",
            "left TextKit 2: \(one.stops.fallbacks == 0 ? "no" : "YES")"))
        lines.append(line(
            "milliseconds, median and largest: whole from the question \(spread(one.fromTheQuestion)), "
                + "from the first call \(spread(one.fromTheFirstCall))",
            "identity audit \(spread(one.audit))",
            "record \(spread(one.own)); the record in all \(milliseconds(one.ownInAll))"))
        lines.append(line(
            "requests refused \(one.refusedRequests)",
            "this launch's own check of the fence \(one.fenceChecked ? "passed" : "NOT PASSED")"))
        lines.append(line(one.leftover.words))
        return lines
    }
}

#endif
