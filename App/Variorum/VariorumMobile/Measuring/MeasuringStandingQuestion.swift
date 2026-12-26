//
//  MeasuringStandingQuestion.swift
//  VariorumMobile
//
//  VM-297 — WHAT A CHANGE HAD TO DO WITH THE QUESTION BEFORE IT. This file is compiled
//  into the measuring build only (`MEASURING_BUILD`, the phone target's Debug
//  configuration on the measuring branch).
//
//  iOS may carry one question out in more than one editing pass: grey letters go before
//  the key that was asked about comes in, and two words asked for at once go one by one.
//  So a question that was allowed stands until a pass that carries some of it out leaves
//  the stretch it named as long as its text, another question is asked, or the visit
//  ends. Its stretch is moved through each pass.
//
//  Pure: a pass and the question that stands, in; what the one had to do with the
//  other, and the question as it stands after it, out.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, D-116, D-117 and D-121.)
//

#if MEASURING_BUILD

import Foundation

nonisolated struct MeasuringStandingQuestion: Equatable, Sendable {
    /// One editing pass of the page.
    struct Pass: Equatable, Sendable {
        /// What it replaced, in the page before it.
        let old: NSRange
        /// The length of what stands there after it.
        let newLength: Int
        /// The marked range as it was last read before the pass's first report: at that report iOS has unmarked it already.
        var markedBefore: NSRange?
        /// The marked range at the pass's final report.
        var markedAfter: NSRange?

        var new: NSRange { NSRange(location: old.location, length: newLength) }
    }

    struct Answer: Equatable, Sendable {
        let asked: MeasuringChange.Asked
        /// Whether its time runs from the question: only for the first pass after one, and only where it is all that was
        /// asked. A later pass timed so would stand in the record before the change that came before it.
        var isFromTheQuestion = false
        /// The question as it stands after the pass; nil when none does.
        var stands: MeasuringStandingQuestion?
    }

    let number: Int
    /// The text that was to take the stretch's place.
    let text: String
    /// The marked range as the question was asked.
    let marked: NSRange?
    /// The stretch it named, in the page as it now is.
    private(set) var stretch: NSRange
    /// No pass has come since it was asked.
    private(set) var isFresh = true
    /// A pass has taken out or put in a part of what was asked.
    private(set) var isBegun = false

    init(number: Int, range: NSRange, text: String, marked: NSRange?) {
        self.number = number
        self.text = text
        self.marked = marked
        stretch = range
    }

    private var textLength: Int { (text as NSString).length }

    /// `cameIn` is the text the pass put in, and is asked for only where a question stands and has to be held against it.
    static func answer(for pass: Pass, under standing: Self?, cameIn: () -> String) -> Answer {
        standing?.answer(for: pass, cameIn: cameIn) ?? Answer(asked: whatTheMarkSays(of: pass) ?? .no)
    }

    private func answer(for pass: Pass, cameIn: () -> String) -> Answer {
        let old = pass.old
        let liesInIt = old.location >= stretch.location && old.upperBound <= stretch.upperBound
        if liesInIt, pass.newLength - old.length == textLength - stretch.length {
            return isBegun
                ? Answer(asked: .partOfQuestion(number), stands: carriedOut(by: pass))
                : Answer(asked: .byQuestion(number), isFromTheQuestion: isFresh, stands: carriedOut(by: pass))
        }
        // An empty text stands in any other.
        let standsInItsText = pass.newLength == 0
            || (text as NSString).range(of: cameIn(), options: .literal).location != NSNotFound
        if liesInIt, standsInItsText { return Answer(asked: .partOfQuestion(number), stands: carriedOut(by: pass)) }
        let taken = overlap(with: old)
        // Marked text with a letter in it that was asked about takes that letter along, and is told below.
        if isFresh, pass.newLength == 0, taken == 0, let marked, old == marked {
            return Answer(asked: .markedTextOut(stillStanding: number), stands: moved(by: pass))
        }
        // Where a text was asked for, a pass that takes none of the stretch's letters and puts nothing in carries nothing out:
        // what it takes went unasked. A question that only takes out may be led by the space beside its words or, over grey
        // letters, end in the letter before them.
        let carriesSomeOut = taken > 0 || pass.newLength > 0 || text.isEmpty
        if old.upperBound >= stretch.location, old.location <= stretch.upperBound, standsInItsText, carriesSomeOut {
            return Answer(asked: .beyondQuestion(number, characters: old.length - taken), stands: carriedOut(by: pass))
        }
        return Answer(asked: Self.whatTheMarkSays(of: pass) ?? .aboutAnother(number), stands: moved(by: pass))
    }

    /// Grey letters come and go as changes of their own, which no question names: the marked range tells them.
    private static func whatTheMarkSays(of pass: Pass) -> MeasuringChange.Asked? {
        if pass.newLength > 0, pass.markedAfter == pass.new { return .markedTextIn }
        if pass.newLength == 0, pass.old.length > 0, pass.markedBefore == pass.old { return .markedTextOut(stillStanding: nil) }
        return nil
    }

    private func overlap(with old: NSRange) -> Int {
        max(0, min(old.upperBound, stretch.upperBound) - max(old.location, stretch.location))
    }

    /// The question after a pass that carried something of it out; nil when nothing of it is left to do.
    private func carriedOut(by pass: Pass) -> Self? {
        var next = self
        next.isFresh = false
        next.isBegun = isBegun || overlap(with: pass.old) > 0 || pass.newLength > 0
        next.stretch = joined(with: pass)
        return next.stretch.length == textLength ? nil : next
    }

    /// The question after a pass that was not about it.
    private func moved(by pass: Pass) -> Self {
        var next = self
        next.isFresh = false
        let old = pass.old
        if old.location >= stretch.upperBound {
            // Behind it, or exactly at an empty one, where grey letters stand behind the caret: it stays. What is put in
            // exactly at the start of one that holds letters moves them.
        } else if old.upperBound <= stretch.location {
            next.stretch.location += pass.newLength - old.length
        } else {
            next.stretch = joined(with: pass)
        }
        return next
    }

    /// What is left of the stretch, with what the pass put in: it begins where the first of the two begins.
    private func joined(with pass: Pass) -> NSRange {
        NSRange(
            location: min(stretch.location, pass.old.location),
            length: stretch.length - overlap(with: pass.old) + pass.newLength)
    }
}

#endif
