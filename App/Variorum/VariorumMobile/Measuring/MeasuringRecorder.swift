//
//  MeasuringRecorder.swift
//  VariorumMobile
//
//  VM-297 — WHAT WRITES DOWN ONE OPENING OF A SEEDED NOTE: what the keyboard asked,
//  what the storage received, what the page then was, and what the editor did of its
//  own. This file is compiled into the measuring build only (`MEASURING_BUILD`, the
//  phone target's Debug configuration on the measuring branch).
//
//  The editor's hooks call it. IT ONLY APPENDS VALUES IN MEMORY: no hook awaits,
//  posts, writes to the storage, sets a selection or touches observed state, so none
//  can reorder what the editor does. A probe does more, and only in a visit that is
//  armed for it: the first one's button changes the page (`changePressed`), the second
//  gives the page the keyboard as the takes sheet closes (`giveTheKeyboardBack`), and
//  the third asks for the library's writer to be held (`askForTheHold`).
//
//  It reads the storage only where the editor's own audit already reads it, and never
//  the selection from inside the storage's own processing, where that read could set
//  TextKit to work in the middle of a change. What the mark on the screen is to say it
//  asks of the record, which tells the mark on the main thread's next turn.
//
//  It starts a display link for the first frame after a change or a cue
//  (`MeasuringFrameTick`), which is gone after one tick, and three waits, which go with
//  the visit at the latest: one after the takes sheet closes, one while a selection its
//  note waits for stands still, and, where the third probe is to hold the writer at the
//  editor's idle clock, one from each setting of that clock (`beginTheHoldsClock`).
//
//  A CHANGE is one editing pass of the storage that changed characters: the
//  replacements heard in it, its first and its final report, and the page after it.
//  What the hooks cost is on each change's own line, with the identity audit's time
//  beside it. (`notes/plans/vm-297-phone-editor-measuring-build.md`, P1, P2 and P9.)
//

#if MEASURING_BUILD

import UIKit
import VariorumCore

@MainActor
final class MeasuringRecorder {
    private weak var model: MobileEditorViewModel?
    private weak var textView: MobileEditorTextView?
    private let storage: NSTextStorage
    private let record: MeasuringRecord
    private let clock: () -> UInt64
    let opened: UInt64

    private let ear: MeasuringEar
    /// The class the storage took; nil when it took none, and the page's true difference is all there is.
    private let listeningClass: AnyClass?
    var isListening: Bool { listeningClass != nil }
    /// Whether the note's probe is armed for this visit, as it was when the visit began: a switch turned later is the next
    /// visit's.
    let arming: MeasuringArming
    /// What the note waits for before the mark says a word; nil for most.
    private let waitsFor: MeasuringCue?

    private var summary = MeasuringVisitEnded()
    private var hasEnded = false
    private var arrivalOfTheLeaving: Int?

    init(
        of model: MobileEditorViewModel, in textView: MobileEditorTextView, note: MeasuringSeededNote, visit: Int,
        record: MeasuringRecord
    ) {
        self.model = model
        self.textView = textView
        self.record = record
        storage = textView.textStorage
        clock = record.clock
        opened = record.clock()
        arming = record.arming(of: note)
        waitsFor = note.cue
        change = note.change
        ear = MeasuringEar(
            page: storage.mutableString, namesAttributes: !record.hearing.marks, now: record.clock)
        let listens = MeasuringListening.listen(on: storage, ear, attributes: record.hearing.attributeWrites)
        listeningClass = listens ? object_getClass(storage) : nil
        summary.number = visit
        summary.row = note.row
        summary.listening = listens
        let language = record.inputLanguage(textView)
        languageIsOwed = language == nil
        append(.visitOpened(MeasuringVisitOpened(
            number: visit, note: note, arming: arming, opened: record.calendar(),
            notListening: listens ? nil : "the class of its storage took no listener",
            marksAreListenedTo: record.hearing.marks,
            inputLanguage: language,
            traitsSet: MeasuringHeader.traitsSet(on: textView),
            page: MeasuringText(storage.mutableString))))
        keyboardEar = MeasuringKeyboardEar(
            on: record.notices, page: textView, keyboard: { [weak self] in self?.keyboardTold($0) },
            editing: { [weak self] in self?.pageEditing(begins: $0) })
    }

    /// A page that went without a leaving (a failed load, a push undone at once) still closes its visit.
    isolated deinit { end(why: "the page went without a leaving") }

    private func append(_ event: MeasuringEvent, at time: UInt64? = nil) {
        record.file.append(MeasuringRecordEntry(at: (time ?? clock()) - opened, event: event))
    }

    // MARK: What the record costs

    private var spent: UInt64 = 0

    /// Runs one hook's work and adds its time to the record's own.
    private func counted<T>(_ work: () -> T) -> T {
        let began = clock()
        defer { spent += clock() - began }
        return work()
    }

    private var ownInAll: UInt64 { spent + ear.spent + (rows?.spent ?? 0) }

    // MARK: 2 — each question the editor is asked

    private struct Asked {
        var question: MeasuringQuestion
        let at: UInt64
        let ownBefore: UInt64
        let replacement: String
    }
    /// Questions being answered now: one, or more if an answer ever led to another question.
    private var asking: [Asked] = []
    private struct Standing {
        let asked: Asked
        let question: MeasuringStandingQuestion
    }
    /// The last question that was allowed, for as long as it stands.
    private var standing: Standing?
    private var appIsAsking = 0

    /// The editor's own code is about to ask its own gate (`MobileMarkdownActs.gateAllows`).
    func theAppAsks() { appIsAsking += 1 }
    func theAppHasAsked() { appIsAsking -= 1 }

    func asks(_ range: NSRange, _ text: String, firstBindingReached: Bool) {
        let at = clock(), ownBefore = ownInAll
        counted {
            noticeWhatNoReportTold(while: "before question \(summary.questions + 1)")
            standing = nil
            summary.questions += 1
            if appIsAsking > 0 { summary.questionsByTheApp += 1 }
            readBinding(firstBindingReached)
            known.selection = textView?.selectedRange
            asking.append(Asked(
                question: MeasuringQuestion(
                    number: summary.questions, range: range, text: MeasuringText(text), byTheApp: appIsAsking > 0,
                    selection: known.selection, marked: readMark(), firstBindingReached: firstBindingReached),
                at: at, ownBefore: ownBefore, replacement: text))
            if appIsAsking == 0 { cueIsOver() }
        }
    }

    func answered(_ yes: Bool) {
        let now = clock()
        counted {
            guard var asked = asking.popLast() else { return }
            asked.question.answer = yes
            asked.question.took = now - asked.at
            let one = asked.question
            standing = yes ? Standing(asked: asked, question: MeasuringStandingQuestion(
                number: one.number, range: one.range, text: asked.replacement, marked: one.marked)) : nil
            if yes, !asked.question.byTheApp { keyboardAsked = asked.at }
            append(.question(asked.question), at: asked.at)
        }
    }

    // MARK: 3 and 7 — each change: its parts, its two reports, the page after it

    private struct Answering {
        var change: MeasuringChange
        /// The question that stood before it, and how many had been asked by then.
        let standingBefore: Standing?
        let questionsBefore: Int
        let at: UInt64
        let ownBefore: UInt64
        let held: Int
        /// What it replaced: the stretch in the page as it stood, and the length of what stands there now.
        let joint: (old: NSRange, newLength: Int)
        let pageBefore: Int
        /// How often the editor had set out to repair the page before this change.
        let repairsBefore: Int
        var verdict: BlockRangeIndex.Verdict?
        var auditBegan: UInt64?
    }
    private var theFirst: MeasuringReport?
    private var firstReportAt: UInt64?
    /// The marked range as it was last read before that report, which finds it unmarked already.
    private var markedBeforeIt: NSRange?
    private var ownAtTheFirstReport: UInt64 = 0
    /// The changes whose final report is being answered: one, or more if an answer ever changed the page again.
    private var answering: [Answering] = []

    /// Whether a question or a report of this note's is being answered now.
    var isAnswering: Bool { !asking.isEmpty || !answering.isEmpty }

    func firstReport(
        _ mask: NSTextStorage.EditActions, _ range: NSRange, _ delta: Int, firstBindingReached: Bool
    ) {
        let at = clock(), ownBefore = ownInAll
        counted {
            readBinding(firstBindingReached)
            guard mask.contains(.editedCharacters) else { return }
            markedBeforeIt = known.marked
            theFirst = MeasuringReport(
                range: range, delta: delta, marked: readMark(), firstBindingReached: firstBindingReached)
            firstReportAt = at
            ownAtTheFirstReport = ownBefore
        }
    }

    /// Before the editor is told. The block map still describes the page as it stood before this change.
    func finalReport(
        _ mask: NSTextStorage.EditActions, _ range: NSRange, _ delta: Int, firstBindingReached: Bool
    ) {
        let now = clock()
        counted {
            readBinding(firstBindingReached)
            guard mask.contains(.editedCharacters) else {
                summary.attributePasses += 1
                return
            }
            let first = theFirst
            let markedBefore = first == nil ? known.marked : markedBeforeIt
            let report = MeasuringReport(
                range: range, delta: delta, marked: readMark(), firstBindingReached: firstBindingReached)
            let reportedAt = firstReportAt ?? now
            theFirst = nil
            firstReportAt = nil
            let heardAt = ear.firstHeardAt
            // The record's own time up to the moment the first of the parts was heard.
            let ownBeforeIt = (first == nil ? ownInAll : ownAtTheFirstReport) - ear.spentOnHeard
            let parts = ear.take()

            // What was replaced in the page as it stood, and what stands there now: from the parts when they were heard,
            // else from the report made before attribute fixing could widen it.
            let told = first ?? report
            let joint = MeasuringCrossing.joint(of: parts.map { ($0.range, $0.new.length) })
                ?? (NSRange(location: told.range.location, length: max(0, told.range.length - told.delta)),
                    told.range.length)
            let before = standing
            let pass = MeasuringStandingQuestion.Pass(
                old: joint.old, newLength: joint.newLength, markedBefore: markedBefore, markedAfter: report.marked)
            let answer = MeasuringStandingQuestion.answer(for: pass, under: before?.question) { text(at: pass.new) }
            standing = before.flatMap { one in answer.stands.map { Standing(asked: one.asked, question: $0) } }
            let crossing = MeasuringCrossing.judge(
                MeasuringCrossing.Change(
                    old: joint.old, newLength: joint.newLength, parts: max(1, parts.count), selection: known.selection,
                    asked: answer.asked.isAsked),
                over: model?.index ?? BlockRangeIndex(entries: [], tailLength: nil))
            var window: (before: String, after: String)?
            if case .crossed = crossing {
                window = MeasuringPage.window(
                    of: storage.mutableString, around: NSRange(location: joint.old.location, length: joint.newLength))
            }

            var change = MeasuringChange(
                parts: parts, firstReport: first, finalReport: report, asked: answer.asked, page: holdAgainstThePage(),
                crossing: crossing, window: window)
            change.wholeIsFromTheQuestion = answer.isFromTheQuestion
            let its = answer.isFromTheQuestion ? before?.asked : nil
            answering.append(Answering(
                change: change, standingBefore: before, questionsBefore: summary.questions,
                at: its?.at ?? min(heardAt ?? reportedAt, reportedAt),
                ownBefore: its?.ownBefore ?? ownBeforeIt, held: ear.reportBegins(), joint: joint,
                pageBefore: storage.length - delta, repairsBefore: model?.desyncRecoveryCount ?? 0))
        }
    }

    /// The editor's edit processing is off: this change is its own writing.
    func theAppWrote() {
        guard let last = answering.indices.last else { return }
        answering[last].change.byTheApp = true
    }

    func routed(_ verdict: BlockRangeIndex.Verdict, boundToTheQuestion: Bool, fromTheFirstReport: Bool) {
        counted {
            guard let last = answering.indices.last else { return }
            let by = boundToTheQuestion ? "by the question's own answer"
                : fromTheFirstReport ? "by the first report" : "by the final report alone"
            answering[last].change.routed = "\(name(of: verdict)), \(by)"
            answering[last].verdict = verdict
        }
    }

    func auditBegins() {
        guard let last = answering.indices.last else { return }
        answering[last].auditBegan = clock()
    }

    func auditEnded() {
        guard let last = answering.indices.last, let began = answering[last].auditBegan else { return }
        answering[last].change.audit = clock() - began
    }

    /// The editor has answered the final report: the change is whole.
    func finalReportAnswered() {
        let now = clock()
        guard var one = answering.popLast() else { return }
        one.change.whole = now - one.at
        // The hooks' own work up to here; what is left of this one is in the visit's total.
        one.change.own = ownInAll - one.ownBefore
        counted {
            ear.reportAnswered(one.held)
            if listeningClass != nil, record.hearing.attributeWrites { one.change.writes = ear.writesInAReport }
            if let listeningClass {
                let content = textView?.textLayoutManager?.textContentManager as? NSTextContentStorage
                let ours = textView?.textStorage === storage && content?.textStorage === storage
                    && object_getClass(storage) === listeningClass
                one.change.stillOurs = ours
                summary.asked += 1
                if ours { summary.stillOurs += 1 }
            }
            one.change.fellBack = textView?.canaryFired ?? false
            count(&one.change)
            // A write of the editor's own between a question and the change it allowed takes nothing from the question.
            if one.change.byTheApp, summary.questions == one.questionsBefore { standing = one.standingBefore }
            append(.change(one.change), at: one.at)
            noticeWhatNoReportTold(while: "inside the answer to it")
            if one.change.byTheApp {
                owed.editorWrote()
            } else {
                writeMap(touched: touched(by: one.verdict), "after change \(one.change.number)")
                lookForAFrame(owed.changeEnded(one.change.number, toRead: expected(after: one)))
            }
        }
    }

    private func count(_ change: inout MeasuringChange) {
        if change.byTheApp {
            summary.appWrites += 1
            change.number = summary.appWrites
        } else {
            summary.crossings.add(change.crossing)
            change.number = summary.crossings.changes
            if change.wholeIsFromTheQuestion {
                summary.fromTheQuestion.add(change.whole)
            } else {
                summary.fromTheFirstCall.add(change.whole)
            }
            summary.own.add(change.own)
            if let audit = change.audit { summary.audit.add(audit) }
        }
        switch change.page {
        case .matches: summary.compared += 1
        case .missed: summary.compared += 1; summary.missed += 1
        case .found: break
        }
    }

    /// The page's text there; empty where the page does not reach so far, as after a change the listener did not hear whole.
    private func text(at range: NSRange) -> String {
        range.upperBound <= storage.length ? storage.mutableString.substring(with: range) : ""
    }

    private func name(of verdict: BlockRangeIndex.Verdict) -> String {
        switch verdict {
        case .block(let at):
            let id = (model?.index.entries).flatMap { $0.indices.contains(at) ? $0[at].blockID : nil } ?? "?"
            return "block \(at + 1) \(id.suffix(6))"
        case .tail: return "the open tail"
        case .openTail: return "opens the tail"
        case .closeTail: return "closes the tail"
        case .refuse(let refusal):
            switch refusal {
            case .crossesBlockBoundary: return "REFUSED, it crosses a block"
            case .readOnlySlot: return "REFUSED, a block that has not arrived"
            case .lockedVariant: return "REFUSED, a locked take"
            case .indexDesync: return "REFUSED, off the block map"
            }
        }
    }

    // MARK: The page

    /// Holds the copy the heard replacements made against the page itself, and brings it level.
    private func holdAgainstThePage() -> MeasuringChange.Page {
        let difference = MeasuringPage.difference(from: ear.page, to: storage.mutableString)
        if difference != nil { ear.adopt(storage.mutableString) }
        guard listeningClass != nil else { return .found(difference) }
        return difference.map { .missed($0) } ?? .matches
    }

    /// Replacements no report told of, and a page that moved without either. Asked where nothing is under way. The page
    /// is compared only where something was heard, or as the visit ends.
    private func noticeWhatNoReportTold(while place: String, comparing: Bool = false) {
        let parts = ear.take()
        if !parts.isEmpty { append(.unreported(parts, while: place)) }
        guard comparing || !parts.isEmpty else { return }
        switch holdAgainstThePage() {
        case .matches: break
        case .missed(let difference), .found(let difference?):
            append(.pageMoved(difference, while: place))
            summary.missed += listeningClass == nil ? 0 : 1
            summary.compared += listeningClass == nil ? 0 : 1
        case .found(nil): break
        }
    }

    // MARK: 4 — marked text

    /// What was last known of the page: read at the questions, the reports and the changes of the selection.
    private struct Known {
        var selection: NSRange?
        var marked: NSRange?
    }
    private var known = Known()
    private var markCalls: [(call: String, text: MeasuringText?, selected: NSRange?, before: NSRange?, at: UInt64)] = []

    /// The marked range now. A move since the last reading that no call was seen to make is written as unknown, never
    /// left out.
    private func readMark() -> NSRange? {
        let marked = markedRange()
        if marked != known.marked {
            if markCalls.isEmpty {
                append(.markMoved(from: known.marked, to: marked, callsAreListenedTo: record.hearing.marks))
                summary.marksUnknown += 1
            }
            known.marked = marked
        }
        return marked
    }

    private func markedRange() -> NSRange? {
        guard let textView, let range = textView.markedTextRange else { return nil }
        let start = textView.offset(from: textView.beginningOfDocument, to: range.start)
        return NSRange(location: start, length: textView.offset(from: range.start, to: range.end))
    }

    /// One of the text view's three calls about marked text is about to be made (`text` nil: the call that ends it).
    func markCallBegins(_ call: String, _ text: String?, selected: NSRange?) {
        guard record.hearing.marks else { return }
        let at = clock()
        counted {
            let before = readMark()
            markCalls.append((call, text.map { MeasuringText($0) }, selected, before, at))
        }
    }

    func markCallEnded() {
        guard record.hearing.marks else { return }
        counted {
            guard let one = markCalls.last else { return }
            let after = readMark()
            markCalls.removeLast()
            append(.markCall(MeasuringMarkCall(
                call: one.call, text: one.text, selected: one.selected, before: one.before, after: after)), at: one.at)
        }
    }

    // MARK: 5 — the selection

    /// UIKit told the editor of a selection or of a finished edit, and the editor has done its own work.
    func selectionTold(_ by: String) {
        counted {
            guard let selection = textView?.selectedRange else { return }
            known.selection = selection
            _ = readMark()
            append(.selection(selection, by: by))
            tellTheLanguage()
            watch(selection)
        }
    }

    /// The text view told no input language as it was opened, and has told none since.
    private var languageIsOwed = false

    /// The opening is read before the text view holds the keyboard. Where it told no language then, it is asked again at
    /// each selection until it first tells one, and after that never.
    private func tellTheLanguage() {
        guard languageIsOwed, let textView, let language = record.inputLanguage(textView) else { return }
        languageIsOwed = false
        append(.inputLanguage(language))
    }

    // MARK: The mark's cue

    /// The words this visit has asked for: each is asked for once, whether or not it could be shown.
    private var cuesAsked: Set<MeasuringMarkWord> = []

    /// A moment that a note can wait for has come. The one door to the mark's two words; which notes wait for which moment
    /// is the table's to say, so whoever hears one tells of it in every note.
    func cue(_ moment: MeasuringCueMoment) {
        counted {
            guard !hasEnded, !isBeingLeft, waitsFor?.waits(for: moment) == true, cuesAsked.insert(moment.word).inserted
            else { return }
            append(.cue(moment))
            record.show(moment.word, for: number) { [weak self] in self?.markWasTold(moment.word, reads: $0) }
        }
    }

    private func markWasTold(_ word: MeasuringMarkWord, reads: MeasuringMarkWord) {
        counted {
            guard !hasEnded else { return }
            guard reads == word else {
                append(.cueNotShown(word, theMarkReads: reads))
                return
            }
            lookForAFrame(owed.cueShown(word))
        }
    }

    /// The last selection told, in a note that waits for one to stand still, and what waits for this one's time.
    private var watched: NSRange?
    private var wait: Task<Void, Never>?

    /// Told every selection. The time begins again at any change; the same selection told again changes nothing.
    private func watch(_ selection: NSRange) {
        guard waitsFor == .stillSelection, selection != watched else { return }
        watched = selection
        callOffTheWait()
        letTheHoldFollowTheSelection()
        guard !cuesAsked.contains(.now), let index = model?.index,
              MeasuringStillSelection.isMade(by: selection, in: index)
        else { return }
        let sleep = record.sleep
        // Where the writer is to be held, its hold is asked for on the way: one time in two parts, so that whatever calls
        // off the one calls off the other.
        let untilTheHold = owesTheHold ? record.hold.times.ofAStillSelection : 0
        wait = Task { [weak self] in
            do {
                if untilTheHold > 0 {
                    try await sleep(.milliseconds(untilTheHold))
                    guard !Task.isCancelled else { return }
                    self?.askForTheHold()
                }
                try await sleep(.milliseconds(MeasuringStillSelection.milliseconds - untilTheHold))
            } catch { return }
            // A sleep that is over cannot be called off any more, and the selection can change before this line is reached.
            guard !Task.isCancelled else { return }
            self?.cue(.selectionStoodStill(selection))
        }
    }

    private func callOffTheWait() {
        wait?.cancel()
        wait = nil
    }

    /// At a key, at Takes and as the note is left. A caret's move leaves the word. A time that still runs is called off
    /// too: what the cue was to ask for has been done without it, and a word now would ask for it again.
    private func cueIsOver() {
        callOffTheWait()
        record.takeDownTheCue(of: number)
    }

    // MARK: The held writer

    /// The library this visit's rows are read from, and whose writer is held.
    private var database: AppDatabase?
    /// Once in a visit; a selection that changes before its cue takes it back (`letTheHoldFollowTheSelection`).
    private var hasAskedForTheHold = false
    /// The time since the last edit of the open tail.
    private var holdsClock: Task<Void, Never>?
    /// Another visit's hold stood as this one opened, and its release is still to be told.
    private var isInsideAHold = false
    /// When the keyboard last asked to change the page and the editor allowed it, on the record's clock. The verdict reads
    /// from it whether that was after the writer was held. A change nobody asked about is not a key: iOS puts its grey
    /// letters into the page, and takes them out again, by itself.
    private(set) var keyboardAsked: UInt64? { didSet { heldVisit?.keyboardAsked = keyboardAsked } }
    /// What the verdict is read from; nil but where the note was made for the hold and its switch was on as the visit began.
    var heldVisit: MeasuringHeldVisit?

    /// Only where the note was made for it and its switch was on as the visit began.
    private var owesTheHold: Bool { arming == .armed(.heldWriter) && !hasAskedForTheHold }

    /// In a note that waits for the idle clock, begun again each time the editor sets that clock. A key elsewhere on the
    /// page leaves it running, as it leaves the editor's.
    private func beginTheHoldsClock() {
        guard owesTheHold, waitsFor == .idleClock || waitsFor == .idleClockThenRelease else { return }
        callOffTheHoldsClock()
        let sleep = record.sleep, time = record.hold.times.afterTheLastEdit
        holdsClock = Task { [weak self] in
            do { try await sleep(.milliseconds(time)) } catch { return }
            guard !Task.isCancelled, let self else { return }
            // Where the tail has been emptied since, the editor's own clock was put out and nothing would wait behind a
            // hold. The next edit of the tail begins this one again.
            guard model?.tailText.allSatisfy(\.isWhitespace) == false else { return }
            askForTheHold()
        }
    }

    /// At Takes, as the note is left and as the visit ends.
    private func callOffTheHoldsClock() {
        holdsClock?.cancel()
        holdsClock = nil
    }

    private func askForTheHold() {
        counted {
            guard owesTheHold, let database, let waitsFor else { return }
            hasAskedForTheHold = true
            heldVisit?.followTheWriter()
            record.holdTheWriter(
                of: database, for: number, opened: opened, milliseconds: record.hold.times.length(in: waitsFor))
        }
    }

    /// A selection that changes before its cue has come is another one, for which the writer is asked anew once it stands
    /// still: held for the one before, it would be let go too early. The cue ends this, and so does the edit itself, which
    /// waits behind that very hold from its asking on.
    private func letTheHoldFollowTheSelection() {
        guard hasAskedForTheHold, !cuesAsked.contains(.now), heldVisit?.asked == nil else { return }
        hasAskedForTheHold = false
        if record.hold.standing?.visit == number { record.hold.letGo(because: .theSelectionChanged) }
    }

    func opensInside(_ held: MeasuringHeld) {
        counted {
            isInsideAHold = true
            append(.hold(.anotherStands(visit: number, held, for: clock() - held.asked)))
        }
    }

    /// The release by this visit's own clock, so that its first frame can be held against it. Where the writer was let go
    /// as this note opened and the main thread hears of it only now, the line stands at the opening.
    func anotherHoldIsOver(_ held: MeasuringHeld) {
        counted {
            guard isInsideAHold, !hasEnded else { return }
            isInsideAHold = false
            append(.hold(.anotherIsOver(visit: number, held)), at: max(held.lettingGo ?? opened, opened))
        }
    }

    // MARK: 6 — the editor's own acts

    /// The recorder of the note a crystallizer works for. The shared crystallizer keeps no recorder and asks its host for
    /// none: the host is the phone's editor, and the editor has it.
    static func of(_ host: some TailCrystallizerHost) -> MeasuringRecorder? {
        (host as? MobileEditorViewModel)?.measuring
    }

    func idleClockSet(for quiet: Duration, tail: String) {
        counted {
            let (seconds, attoseconds) = quiet.components
            append(.act(.idleSet(
                milliseconds: Double(seconds) * 1000 + Double(attoseconds) / 1e15, tail: tail.utf16.count)))
            beginTheHoldsClock()
        }
    }

    /// The clock has run out, whatever becomes of it: the same moment whether the tail is then made into blocks at once,
    /// waits, or is put off.
    func idleClockFired() {
        counted { append(.act(.idleFired(marked: readMark()))) }
        cue(.idleClockRanOut)
    }

    func idleMakingPutBack(_ why: MeasuringAct.PutBack) {
        counted { append(.act(.idlePutBack(why))) }
    }

    func paragraphsSent(_ plan: CrystallizationPlanner.Plan) {
        counted {
            append(.act(.sent(
                plan.kind, paragraphs: plan.mints.count,
                texts: plan.mints.prefix(MeasuringAct.textsTold).map { MeasuringText($0) })))
        }
    }

    /// The making's turn of the runner is about to be asked for: one transaction for each block.
    func makingAsked(paragraphs: Int) -> MeasuringLibraryAsk {
        // The one the verdict is about is heard to its end whatever becomes of the visit: the editor makes what was asked
        // for even where its page has gone.
        let judged = heldVisit.flatMap { $0.awaitsAMaking ? $0 : nil }
        let ask = MeasuringLibraryAsk(on: record.writer, transactions: paragraphs) { [weak self] refusal, times in
            self?.makingAnswered(refusal, times)
            judged?.makingHasLanded(times.writer)
        }
        judged?.makingIsAskedFor(at: ask.asked)
        return ask
    }

    private func makingAnswered(_ refusal: String?, _ times: MeasuringWriteTimes) {
        counted { append(.act(.makingAnswered(refusal: refusal, times))) }
    }

    func paragraphsMade(_ minted: [CrystallizationReconciler.MintedBlock]) {
        counted {
            hasLanded = true
            rows?.touch(minted.map(\.blockID))
            let isLong = isOnALongNote
            append(.act(.made(minted.map { made in
                MeasuringMade(
                    block: MeasuringAct.short(made.blockID), take: MeasuringAct.short(made.variantID),
                    text: MeasuringTold(made.text, against: "", onALongNote: isLong))
            })))
        }
    }

    /// The last `count` blocks of the index are the ones just made, and the page is theirs.
    func madeBlocksStandInTheIndex(_ count: Int) {
        counted {
            guard let entries = model?.index.entries else { return }
            let places = max(0, entries.count - count)..<entries.count
            madeWithoutASlot = places
            writeMap(touched: places, "after a making")
            lookForAFrame(owed.blocksMade(entries[places].map(\.blockID)))
        }
    }

    /// The gate has refused an edit over a block's edge, inside its question, and this is what takes it up.
    func crossBlockEditTaken(_ route: EditorEditRoute.Route) {
        let taken = clock()
        counted {
            let question = asking.last?.question.number ?? summary.questions
            append(.act(.route(question: question, route, edges: edges(of: route))))
            switch route {
            case .deleteWholeBlocks(let blocks):
                rows?.touch(blocks)
                owed.actStarted(byQuestion: question)
                heldVisit?.editIsAskedFor(at: taken)
            case .editAcrossBlocks(let plan):
                rows?.touch(plan.deletedBlockIDs + [plan.leading?.blockID, plan.trailing?.blockID].compactMap { $0 })
                owed.actStarted(byQuestion: question)
                heldVisit?.editIsAskedFor(at: taken)
            // The edit made inside one block is asked and reported as a change of its own.
            case .editInBlock, .refuseAwaitingSync, .refuse, .refuseFindReplace, .carveEmptyBlock, .mergeTextedSeam: break
            }
        }
    }

    /// The takes an edit across blocks is about to write. What the library then makes of its two ends, one joined block
    /// or both kept, is decided inside its own transaction and is not known here.
    private func edges(of route: EditorEditRoute.Route) -> [MeasuringEdge] {
        guard case .editAcrossBlocks(let plan) = route else { return [] }
        let isLong = isOnALongNote
        return [plan.leading, plan.trailing].compactMap { $0 }.map { edge in
            MeasuringEdge(
                block: MeasuringAct.short(edge.blockID), take: MeasuringAct.short(edge.variantID),
                expected: MeasuringTold(edge.oldText, onALongNote: isLong),
                text: MeasuringTold(edge.newText, against: edge.oldText, onALongNote: isLong), cost: edge.charDelta)
        }
    }

    private var flightPhase = StructuralFlightFence.Phase.open

    /// The editor is told of an edge of a structural door's latch: called before it answers, and again after.
    func flightEdgeBegins(at phase: StructuralFlightFence.Phase) { flightPhase = phase }

    func flightEdgeEnded(at phase: StructuralFlightFence.Phase) {
        guard phase != flightPhase else { return }
        counted {
            switch phase {
            case .flying:
                append(.act(.flightBegins))
            case .settling:
                append(.act(.flightLands(pageHoldsTheLibrary: false)))
            case .open:
                append(.act(.flightLands(pageHoldsTheLibrary: true)))
                owed.actLanded()
                read(.act)
            }
        }
        // The door has answered by its first edge down, whether or not the page holds what it wrote.
        if flightPhase == .flying { heldVisit?.editHasLanded() }
    }

    /// The library's version of the note has come, and the editor has decided what to do with it.
    func projectionDecided(_ decision: EditorProjectionPolicy.Decision, delivered: Bool, blocks: Int) {
        counted {
            append(.act(.projection(decision, delivered: delivered, blocks: blocks)))
            drawing = MeasuringAct.draws(decision) ? MeasuringAct.told(decision) : nil
        }
    }

    /// The editor has done with it what it decided: the index, the slots and the page are as it leaves them.
    func projectionTakenIn() {
        counted {
            writeMap(touched: madeWithoutASlot, "after the library's version was taken in")
            if let drawing { lookForAFrame(owed.drawn(drawing)) }
            drawing = nil
        }
        readTheOpening(editorHasRead: true)
    }
    private var drawing: String?

    /// The note's editor has spoken on the phone's one status line. `standing` is what the line then shows.
    func said(_ message: String?, as line: MobileLine.Class, standing: StatusCenter.Item?) {
        counted {
            let words = (message ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let kind: MeasuringSaid.Kind
            switch line {
            case .refusal: kind = .refusal
            case .direction: kind = .direction
            case .ordinary: kind = .ordinary
            case .removal: kind = .removal
            }
            // A nil sentence takes an earlier one back; only a removal's Undo is shown without words.
            guard !words.isEmpty || kind == .removal else { return }
            let isShown = standing?.text == words
            if isShown, let standing { spoken = (id: standing.id, words: words, at: clock()) }
            append(.act(.said(MeasuringSaid(kind: kind, text: MeasuringText(words), isShown: isShown))))
        }
    }
    /// The status line's last item that this note put there.
    private var spoken: (id: UUID, words: String, at: UInt64)?

    // MARK: 9 — the block index, the slots, and Takes' answer

    /// The last line written of them. Never the index itself (`MeasuringMap`).
    private var lastMap: MeasuringMap?
    /// The places in the index of blocks made and not yet seen among the slots.
    private var madeWithoutASlot: Range<Int>?

    private func writeMap(touched: Range<Int>?, _ moment: String) {
        guard let model else { return }
        let map = MeasuringMap(index: model.index, slots: model.slots, touched: touched)
        if madeWithoutASlot != nil, map.count == map.slotCount, map.allHaveSlots { madeWithoutASlot = nil }
        guard map.isNews(after: lastMap) else { return }
        lastMap = map
        append(.act(.map(map, after: moment)))
    }

    /// The places a change concerns. An edit of the open tail can hand its first line breaks to the block before it.
    private func touched(by verdict: BlockRangeIndex.Verdict?) -> Range<Int>? {
        switch verdict {
        case .block(let at): return at..<(at + 1)
        case .tail, .openTail, .closeTail:
            let count = model?.index.entries.count ?? 0
            return max(0, count - 1)..<count
        case .refuse, nil: return nil
        }
    }

    private struct TakesTap {
        var takes: MeasuringTakes
        var block: String?
        let at: UInt64
        let itemBefore: UUID?
        /// The page's selection as it was asked, before the opening sheet takes the keyboard from the page.
        let selection: NSRange?
        /// The door at the caret goes on through the door of a block, and the two are one ask.
        var depth = 1
    }
    private var tap: TakesTap?

    /// Takes is asked for: at the caret, or on a block by name. `standing` is what the status line shows as it is asked.
    func takesAsked(atCaret caret: Int? = nil, on block: String? = nil, standing: StatusCenter.Item?) {
        counted {
            cueIsOver()
            callOffTheHoldsClock()
            if tap == nil {
                tap = TakesTap(
                    takes: MeasuringTakes(caret: caret), at: clock(), itemBefore: standing?.id,
                    selection: textView?.selectedRange)
            } else {
                tap?.depth += 1
            }
            guard let block else { return }
            tap?.block = block
            tap?.takes.block = MeasuringAct.short(block)
            if let slot = model?.slot(for: block) { tap?.takes.slot = slot.isGap ? .notArrived : .there }
        }
    }

    func takesAnswered(standing: StatusCenter.Item?) {
        counted {
            tap?.depth -= 1
            guard var one = tap, one.depth == 0 else { return }
            tap = nil
            if let block = one.block, let browser = model?.takesBrowser, browser.openBlockID == block {
                one.takes.isOpen = true
                caretAsTheSheetOpened = one.selection
                one.takes.cards = browser.cards().map { card in
                    MeasuringAct.short(card.variantID) + (card.isChosen ? " (chosen)" : "")
                }
            }
            if let standing {
                let mine = spoken.flatMap { $0.id == standing.id ? $0 : nil }
                one.takes.statusLine = standing.id == one.itemBefore
                    ? .standing(mine?.words, since: mine.map { $0.at - opened }) : .new(mine?.words)
            }
            append(.act(.takes(one.takes)), at: one.at)
        }
    }

    // MARK: The takes sheet as it closes, and the keyboard

    /// Of the sheet that stands open.
    private var caretAsTheSheetOpened: NSRange?
    private var closingRoad: MeasuringSheetClosed.Road?
    private var closings = 0
    /// For each closing whose two seconds are not over, what waits for them.
    private var waiting: [Int: Task<Void, Never>] = [:]
    private var keyboardEar: MeasuringKeyboardEar?
    private var lastNotice: MeasuringKeyboardNotice?

    private var pageHoldsTheKeyboard: Bool? { textView?.isFirstResponder }

    private func keyboardTold(_ notice: MeasuringKeyboardNotice) {
        counted {
            lastNotice = notice
            append(.keyboard(notice, pageHoldsIt: pageHoldsTheKeyboard))
        }
    }

    private func pageEditing(begins: Bool) { counted { append(.pageEditing(begins: begins)) } }

    /// The sheet's controller sets out to close it, before anything of it is taken down.
    func takesCloses(_ road: MeasuringSheetClosed.Road) { closingRoad = road }

    /// The sheet is off the screen: the page can be edited again, and the card's editor has given the keyboard up. The page
    /// is not yet read again from the library, which a closing by hand goes on to do.
    func takesClosed() {
        let opened = caretAsTheSheetOpened
        counted {
            closings += 1
            append(.sheetClosed(MeasuringSheetClosed(
                number: closings, road: closingRoad, caretAsItOpened: caretAsTheSheetOpened, caret: textView?.selectedRange,
                pageHoldsTheKeyboard: pageHoldsTheKeyboard)))
            closingRoad = nil
            caretAsTheSheetOpened = nil
            let closing = closings, sleep = record.sleep
            waiting[closing] = Task { [weak self] in
                do { try await sleep(MeasuringAfterTheSheet.wait) } catch { return }
                self?.lookAfterTheSheet(closing, visitEndedFirst: false)
            }
        }
        giveTheKeyboardBack(closings, opened)
    }

    /// The caret that the second probe left at each closing where it acted.
    private var givenBack: [Int: NSRange] = [:]

    /// THE SECOND PROBE, in a visit armed for it and in no other: the page takes the keyboard by its own call, which brings
    /// its bar back with it, and the caret is set only where it is not as the sheet found it. The library is read again
    /// after this and may draw the page anew, so the line two seconds later has the caret once more. The call stands outside
    /// `counted`: the work it sets off is UIKit's and the editor's, and each hook on the way counts itself.
    private func giveTheKeyboardBack(_ closing: Int, _ opened: NSRange?) {
        guard arming == .armed(.keyboardBack), !hasEnded, !isBeingLeft, let textView else { return }
        let took = textView.becomeFirstResponder()
        let found = textView.selectedRange
        if let opened, opened != found, opened.upperBound <= storage.length { textView.selectedRange = opened }
        let caret = textView.selectedRange
        givenBack[closing] = caret
        append(.keyboardBack(MeasuringKeyboardBack(pageTookIt: took, opened: opened, found: found, caret: caret)))
    }

    /// Once for each closing: as its two seconds run out, or as the visit ends inside them.
    private func lookAfterTheSheet(_ closing: Int, visitEndedFirst: Bool) {
        guard let its = waiting.removeValue(forKey: closing) else { return }
        its.cancel()
        counted {
            append(.afterTheSheet(MeasuringAfterTheSheet(
                closing: closing, visitEndedFirst: visitEndedFirst, keyboard: lastNotice,
                pageHoldsTheKeyboard: pageHoldsTheKeyboard, givenBack: givenBack[closing],
                caret: textView?.selectedRange)))
        }
    }

    // MARK: The first probe: one small change

    private let change: MeasuringSmallChange?
    private var changeIsMade = false

    /// Whether the button stands on this note's page.
    var hasTheButton: Bool { arming == .armed(.smallChange) && !hasEnded }

    /// The button was pressed. The text view's own replace call asks the editor nothing, and the change is the page's, no
    /// write of the editor's own: the record tells it as it tells any other. That call takes the caret to the end of what it
    /// put in. After a change above the caret the next letters would land there, so the caret is put back, once and in this
    /// same turn; after the change at the caret it is left alone, since setting a caret can make the keyboard read its
    /// surroundings again. It is set after the line that has UIKit's own place, so that what each of the two moves sets off
    /// stands on its own side of that line. Both calls stand outside `counted`: the work they set off is the editor's, and
    /// each hook on the way counts itself.
    func changePressed() {
        guard hasTheButton, let textView else { return }
        let caret = textView.selectedRange
        switch whatToChange(caret, in: textView) {
        case .nothing(let why):
            append(.smallChange(.nothing(why: why, caret: caret)))
        case .edit(let which, let range, let old, let new):
            guard let start = textView.position(from: textView.beginningOfDocument, offset: range.location),
                  let end = textView.position(from: start, offset: range.length),
                  let place = textView.textRange(from: start, to: end)
            else { return append(.smallChange(.nothing(why: "the text view gave no such place", caret: caret))) }
            changeIsMade = true
            append(.smallChange(.isToBeMade(which, range, old: old, new: new, caret: caret)))
            textView.replace(place, withText: new)
            let found = textView.selectedRange
            append(.smallChange(.isMade(which, caret: found, pageHoldsTheKeyboard: textView.isFirstResponder)))
            guard let held = which.selection(caret, onceChanged: range, reads: new) else { return }
            if found != held, held.upperBound <= storage.length { textView.selectedRange = held }
            append(.smallChange(.caretIsPutBack(to: held, found: found, caret: textView.selectedRange)))
        }
    }

    /// A press that changed nothing does not use up the visit's one change.
    private func whatToChange(_ caret: NSRange, in textView: UITextView) -> MeasuringSmallChange.Found {
        guard !changeIsMade else { return .nothing(why: "the visit's one change is made already") }
        guard let change else { return .nothing(why: "the table names no change for this note") }
        guard textView.isEditable else { return .nothing(why: "the page cannot be edited") }
        let index = model?.index
        return change.find(
            in: storage.mutableString, firstBlock: index?.entries.isEmpty == false ? index?.range(ofEntryAt: 0) : nil,
            caret: caret)
    }

    // MARK: 10 — each save

    var number: Int { summary.number }

    /// Whether this visit's editor records into this very coordinator.
    func records(into coordinator: AutosaveCoordinator) -> Bool { model?.autosave === coordinator }

    /// The note is told by the changed blocks and by counts, never whole.
    private var isOnALongNote: Bool { (model?.index.entries.count ?? 0) > MeasuringMap.longestWhole }

    /// The coordinator's batch the pause last asked for.
    private(set) var pauseBatch: Int?

    /// The leaving has begun and the page was not shown again since.
    var isBeingLeft: Bool {
        guard let arrivalOfTheLeaving else { return false }
        return arrivalOfTheLeaving == model?.arrivalCount
    }

    func pauseRanOut(batch: Int, takes: Int) {
        counted {
            pauseBatch = batch
            append(.pause(takes: takes))
        }
    }

    func saveAsked(
        _ number: Int, take: String, _ entry: AutosaveCoordinator.Pending, reason: MeasuringSaveReason, sharedBy: [Int]
    ) {
        counted {
            listenForTheSettling()
            let isLong = isOnALongNote
            let itsBlock = block(ofTake: take)
            if let itsBlock { rows?.touch([itsBlock]) }
            append(.save(MeasuringSaveAsked(
                number: number, take: MeasuringAct.short(take), block: itsBlock.map(MeasuringAct.short),
                expected: entry.expectedText.map { MeasuringTold($0, onALongNote: isLong) },
                text: MeasuringTold(entry.text, against: entry.expectedText, onALongNote: isLong), cost: entry.charDelta,
                reason: reason, sharedBy: sharedBy)))
        }
    }

    func saveEnded(_ number: Int, take: String, refusal: String?, _ times: MeasuringWriteTimes) {
        counted {
            if refusal == nil { hasLanded = true }
            append(.saved(MeasuringSaveEnded(
                number: number, take: MeasuringAct.short(take), refusal: refusal, times: times)))
        }
    }

    // MARK: 11 — the library's writer

    /// Told off the main thread, on the trace's own queue. The line keeps that moment, and is written on the main actor
    /// like every other, so that nothing comes between a stop and its place at the file's end.
    nonisolated func writerTold(_ standing: MeasuringWriter.Standing) {
        let at = record.clock()
        Task { @MainActor [weak self] in
            guard let self, !hasEnded else { return }
            append(.writer(standing), at: at)
        }
    }

    /// The block a take is of: the page's own, or, for a take typed in the takes sheet, its fan's.
    private func block(ofTake take: String) -> String? {
        guard let model else { return nil }
        return model.index.entries.first { $0.variantID == take }?.blockID
            ?? model.takes.fans.first { fan in fan.value.contains { $0.id == take } }?.key
    }

    // MARK: 13 — the note's rows

    private(set) var rows: MeasuringRowsReader?
    /// A save or a making has landed since the last reading that every landing leads to.
    private var hasLanded = false
    private var settled: (coordinator: AutosaveCoordinator, token: UUID)?
    /// The opening's reading is still to be asked for.
    private var owesTheOpening = false

    /// The visit's readings are set up: the opening's, then one each time the note's coordinator has nothing left under
    /// way. Nothing is asked of the library yet. The pool hands out its readers one asker at a time and in the order they
    /// asked, so a reading asked for here, as the page is attached, would stand before the editor's own first one, and
    /// the opening that is recorded would be the slower for being recorded.
    func readTheRows(of database: AppDatabase) {
        self.database = database
        guard let model else { return }
        let rows = MeasuringRowsReader(
            visit: summary.number, opened: opened, note: model.postID, database: database, record: record)
        self.rows = rows
        owesTheOpening = true
        listenForTheSettling()
    }

    /// Once in a visit: when the editor has taken its own first version of the note in, or, where none came, as the visit
    /// ends.
    private func readTheOpening(editorHasRead: Bool) {
        guard owesTheOpening else { return }
        owesTheOpening = false
        rows?.read(.opening(editorHasRead: editorHasRead))
    }

    /// Any later reading. One that falls due while the opening's is still owed is not asked for: a save of the note's
    /// earlier opening can land then, and the opening's own reading, which comes after it, has it.
    private func read(_ moment: MeasuringRowsMoment) {
        guard !owesTheOpening else { return }
        rows?.read(moment)
    }

    /// One listener, on the coordinator the editor now records into: a page shown again after its leaving may have been
    /// given another.
    private func listenForTheSettling() {
        guard let coordinator = model?.autosave, coordinator !== settled?.coordinator else { return }
        if let settled { settled.coordinator.stopObserving(settled.token) }
        settled = (coordinator, coordinator.observe(onSettled: { [weak self] in self?.savesSettled() }))
    }

    private func savesSettled() {
        // The app's own time ends soon after its last save: what the save has written here goes to the disk now.
        defer { record.writeIfAway() }
        guard hasLanded, let settled else { return }
        hasLanded = false
        read(.saved(unsaved: settled.coordinator.pending.count))
    }

    // MARK: The app put away

    /// Whether this note's page stands in that scene. A page in no window has none of its own and takes any.
    func isShown(in scene: UIScene) -> Bool {
        guard let its = textView?.window?.windowScene else { return true }
        return its === scene
    }

    func appMoved(_ move: MeasuringAppMove) { append(.away(move)) }

    // MARK: 12 — the first correct frame

    private var owed = MeasuringOwed()
    /// The one tick under way: what ends before it comes is told of together.
    private var frameTick: MeasuringFrameTick?

    private func lookForAFrame(_ isWanted: Bool) {
        guard isWanted, !hasEnded, frameTick == nil else { return }
        frameTick = MeasuringFrameTick(for: self)
    }

    func frameHandedOver() {
        frameTick = nil
        counted {
            if let frame = owed.tick(over: storage.mutableString) { append(.act(.frame(frame))) }
        }
    }

    /// What the page is to read after a change: what its question asked for where the change is timed from that question,
    /// and what it left for every other. nil where the editor has set out to repair the page.
    private func expected(after one: Answering) -> MeasuringExpected? {
        guard (model?.desyncRecoveryCount ?? 0) == one.repairsBefore else { return nil }
        if one.change.wholeIsFromTheQuestion, let asked = one.standingBefore?.asked {
            return MeasuringExpected(asked: asked.question.range, asked.replacement, pageBefore: one.pageBefore)
        }
        return MeasuringExpected(
            leftIn: storage.mutableString, at: NSRange(location: one.joint.old.location, length: one.joint.newLength))
    }

    // MARK: The binding, and the stops

    private func readBinding(_ reached: Bool) {
        summary.bindingReads += 1
        if !reached { summary.bindingMisses += 1 }
    }

    var hasFallenBack: Bool { textView?.canaryFired ?? false }

    func stopped(_ kind: MeasuringStopped.Kind, at place: String, openVisits: Int) {
        summary.stops.add(kind)
        let during: String
        if !answering.isEmpty {
            during = "inside the report of a change"
        } else if let asked = asking.last {
            during = "inside question \(asked.question.number)"
        } else {
            during = "outside any question or report"
        }
        append(.stop(MeasuringStopped(
            kind: kind, place: place, during: during, counts: summary.stops, openVisits: openVisits)))
    }

    // MARK: The leaving

    /// The note is being left: what its open tail holds is still to be made and saved.
    func leaving() {
        arrivalOfTheLeaving = model?.arrivalCount
        cueIsOver()
        callOffTheHoldsClock()
        counted { append(.leaving(page: MeasuringText(storage.mutableString))) }
        record.file.flush(waiting: false)
    }

    /// The editor's one road for landing what is typed: a leaving, the app put away and a flush all take it. Before it
    /// looks at the open tail.
    func finishing(holdsSomethingToMake: Bool) {
        counted {
            append(.finishing(MeasuringFinishing(
                marked: readMark(), tail: model?.tailText.utf16.count ?? 0, holdsSomethingToMake: holdsSomethingToMake)))
        }
    }

    /// The leaving's work is done. True when the visit is over; a page shown again meanwhile goes on being recorded.
    func left() -> Bool {
        guard arrivalOfTheLeaving == model?.arrivalCount else { return false }
        if let model, let rows { MeasuringRecord.leavingEnds(of: model, rows) }
        end(why: "left")
        return true
    }

    /// Takes the listener off and writes the visit's closing lines. Once.
    func end(why: String) {
        guard !hasEnded else { return }
        hasEnded = true
        frameTick?.cancel()
        frameTick = nil
        if let settled { settled.coordinator.stopObserving(settled.token) }
        settled = nil
        keyboardEar?.stop()
        keyboardEar = nil
        for closing in waiting.keys.sorted() { lookAfterTheSheet(closing, visitEndedFirst: true) }
        cueIsOver()
        callOffTheHoldsClock()
        counted {
            if let unseen = owed.unseen { append(.act(.frame(unseen))) }
            noticeWhatNoReportTold(while: "as the visit ended", comparing: true)
            if listeningClass != nil { MeasuringListening.stopListening(on: storage) }
        }
        readTheOpening(editorHasRead: false)
        if let model { summary.leftover = model.tailText.isEmpty ? .none : .stands(MeasuringText(model.tailText)) }
        summary.why = why
        summary.ended = record.calendar()
        summary.writesOutside = listeningClass != nil && record.hearing.attributeWrites ? ear.writesOutside.count : nil
        summary.ownInAll = ownInAll
        summary.refusedRequests = MeasuringFence.refusedRequests
        summary.fenceChecked = MeasuringFence.launchCheckPassed
        heldVisit?.visitIsOver()
        append(.visitEnded(summary))
        record.ended(self)
        record.file.flush(waiting: record.isAway)
    }
}

#endif
