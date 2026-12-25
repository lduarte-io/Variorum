//
//  MeasuringRecorder.swift
//  VariorumMobile
//
//  VM-297 — WHAT WRITES DOWN ONE OPENING OF A SEEDED NOTE: the text side of it, what
//  the keyboard asked, what the storage received, what the page then was. This file
//  is compiled into the measuring build only (`MEASURING_BUILD`, the phone target's
//  Debug configuration on the measuring branch).
//
//  The editor's hooks call it. IT ONLY APPENDS VALUES IN MEMORY: no hook awaits,
//  posts, writes to the storage, sets a selection or touches observed state, so none
//  can reorder what the editor does. It reads the storage only where the editor's own
//  audit already reads it, and never the selection from inside the storage's own
//  processing, where that read could set TextKit to work in the middle of a change.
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
    private let opened: UInt64

    private let ear: MeasuringEar
    /// The class the storage took; nil when it took none, and the page's true difference is all there is.
    private let listeningClass: AnyClass?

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
        ear = MeasuringEar(
            page: storage.mutableString, namesAttributes: !record.hearing.marks, now: record.clock)
        let listens = MeasuringListening.listen(on: storage, ear, attributes: record.hearing.attributeWrites)
        listeningClass = listens ? object_getClass(storage) : nil
        summary.number = visit
        summary.row = note.row
        summary.listening = listens
        append(.visitOpened(MeasuringVisitOpened(
            number: visit, note: note, opened: record.calendar(),
            notListening: listens ? nil : "the class of its storage took no listener",
            marksAreListenedTo: record.hearing.marks,
            traitsSet: MeasuringHeader.traitsSet(on: textView),
            page: MeasuringText(storage.mutableString))))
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

    private var ownInAll: UInt64 { spent + ear.spent }

    // MARK: 2 — each question the editor is asked

    private struct Asked {
        var question: MeasuringQuestion
        let at: UInt64
        let ownBefore: UInt64
        let replacementLength: Int
    }
    /// Questions being answered now: one, or more if an answer ever led to another question.
    private var asking: [Asked] = []
    /// The last question answered, until a change of the page or another question takes its place.
    private var lastAsked: Asked?
    private var appIsAsking = 0

    /// The editor's own code is about to ask its own gate (`MobileMarkdownActs.gateAllows`).
    func theAppAsks() { appIsAsking += 1 }
    func theAppHasAsked() { appIsAsking -= 1 }

    func asks(_ range: NSRange, _ text: String, firstBindingReached: Bool) {
        let at = clock(), ownBefore = ownInAll
        counted {
            noticeWhatNoReportTold(while: "before question \(summary.questions + 1)")
            summary.questions += 1
            if appIsAsking > 0 { summary.questionsByTheApp += 1 }
            readBinding(firstBindingReached)
            known.selection = textView?.selectedRange
            asking.append(Asked(
                question: MeasuringQuestion(
                    number: summary.questions, range: range, text: MeasuringText(text), byTheApp: appIsAsking > 0,
                    selection: known.selection, marked: readMark(), firstBindingReached: firstBindingReached),
                at: at, ownBefore: ownBefore, replacementLength: (text as NSString).length))
        }
    }

    func answered(_ yes: Bool) {
        let now = clock()
        counted {
            guard var asked = asking.popLast() else { return }
            asked.question.answer = yes
            asked.question.took = now - asked.at
            lastAsked = asked
            append(.question(asked.question), at: asked.at)
        }
    }

    // MARK: 3 and 7 — each change: its parts, its two reports, the page after it

    private struct Answering {
        var change: MeasuringChange
        let asked: Asked?
        let at: UInt64
        let ownBefore: UInt64
        let held: Int
        var auditBegan: UInt64?
    }
    private var theFirst: MeasuringReport?
    private var firstReportAt: UInt64?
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
            let report = MeasuringReport(
                range: range, delta: delta, marked: readMark(), firstBindingReached: firstBindingReached)
            let first = theFirst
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
            let asked = lastAsked
            lastAsked = nil
            let answer = Self.answer(of: asked, for: joint.old, joint.newLength)
            var isAsked = false
            if case .byQuestion = answer { isAsked = true }
            let crossing = MeasuringCrossing.judge(
                MeasuringCrossing.Change(
                    old: joint.old, newLength: joint.newLength, parts: max(1, parts.count), selection: known.selection,
                    asked: isAsked),
                over: model?.index ?? BlockRangeIndex(entries: [], tailLength: nil))
            var window: (before: String, after: String)?
            if case .crossed = crossing {
                window = MeasuringPage.window(
                    of: storage.mutableString, around: NSRange(location: joint.old.location, length: joint.newLength))
            }

            var change = MeasuringChange(
                parts: parts, firstReport: first, finalReport: report, asked: answer, page: holdAgainstThePage(),
                crossing: crossing, window: window)
            change.wholeIsFromTheQuestion = isAsked
            let its = isAsked ? asked : nil
            answering.append(Answering(
                change: change, asked: asked, at: its?.at ?? min(heardAt ?? reportedAt, reportedAt),
                ownBefore: its?.ownBefore ?? ownBeforeIt, held: ear.reportBegins()))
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
            if one.change.byTheApp, lastAsked == nil { lastAsked = one.asked }
            append(.change(one.change), at: one.at)
            noticeWhatNoReportTold(while: "inside the answer to it")
        }
    }

    private func count(_ change: inout MeasuringChange) {
        if change.byTheApp {
            summary.appWrites += 1
            change.number = summary.appWrites
        } else {
            summary.crossings.add(change.crossing)
            change.number = summary.crossings.changes
            summary.whole.add(change.whole)
            summary.own.add(change.own)
            if let audit = change.audit { summary.audit.add(audit) }
        }
        switch change.page {
        case .matches: summary.compared += 1
        case .missed: summary.compared += 1; summary.missed += 1
        case .found: break
        }
    }

    /// What the last question had to do with this change. It was about it when it was allowed, the change lies in the
    /// stretch it named, and the net change is the one it named.
    private static func answer(of asked: Asked?, for old: NSRange, _ newLength: Int) -> MeasuringChange.Asked {
        guard let asked, asked.question.answer else { return .no }
        let range = asked.question.range
        let isAboutIt = old.location >= range.location && old.upperBound <= range.upperBound
            && newLength - old.length == asked.replacementLength - range.length
        return isAboutIt ? .byQuestion(asked.question.number) : .aboutAnother(asked.question.number)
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
        }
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
        counted { append(.leaving(page: MeasuringText(storage.mutableString))) }
        record.file.flush(waiting: false)
    }

    /// The leaving's work is done. True when the visit is over; a page shown again meanwhile goes on being recorded.
    func left() -> Bool {
        guard arrivalOfTheLeaving == model?.arrivalCount else { return false }
        end(why: "left")
        return true
    }

    /// Takes the listener off and writes the visit's closing lines. Once.
    func end(why: String) {
        guard !hasEnded else { return }
        hasEnded = true
        counted {
            noticeWhatNoReportTold(while: "as the visit ended", comparing: true)
            if listeningClass != nil { MeasuringListening.stopListening(on: storage) }
        }
        summary.why = why
        summary.ended = record.calendar()
        summary.writesOutside = listeningClass != nil && record.hearing.attributeWrites ? ear.writesOutside.count : nil
        summary.ownInAll = ownInAll
        summary.refusedRequests = MeasuringFence.refusedRequests
        summary.fenceChecked = MeasuringFence.launchCheckPassed
        append(.visitEnded(summary))
        record.ended(self)
        record.file.flush(waiting: false)
    }
}

#endif
