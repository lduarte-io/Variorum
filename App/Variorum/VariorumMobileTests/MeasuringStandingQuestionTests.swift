//
//  MeasuringStandingQuestionTests.swift
//  VariorumMobileTests
//
//  VM-297 — what a change had to do with the question before it: the rules, as tables.
//  How the recorder asks them, and the words on a change's line, are
//  `MeasuringRecorderTests`' (`notes/plans/vm-297-phone-editor-measuring-build.md`,
//  D-116, D-117, D-121 and D-122).
//

import Foundation
import Testing
@testable import VariorumMobile

@Suite("VM-297 — what a change had to do with the question before it: the rules")
struct MeasuringStandingQuestionTests {
    private typealias Asked = MeasuringChange.Asked

    struct Question: Sendable {
        let range: NSRange
        var text = ""
        var marked: NSRange?
    }

    /// One pass, and what is to be told of it. `stands` is the question's stretch after it; nil once nothing stands.
    struct Step: Sendable {
        let old: NSRange
        var new = ""
        /// The marked range before the pass and after it.
        var marked: (before: NSRange?, after: NSRange?) = (nil, nil)
        let asked: MeasuringChange.Asked
        var isFromTheQuestion = false
        var stands: NSRange?
    }

    struct Row: Sendable, CustomTestStringConvertible {
        let name: String
        var question: Question?
        let steps: [Step]
        var testDescription: String { name }
    }

    private static func at(_ location: Int, _ length: Int = 0) -> NSRange { NSRange(location: location, length: length) }

    /// The question of every row that has one is question 7.
    private static let number = 7

    /// One question in one pass, and in more than one, as iOS carries them out.
    static let carriedOut: [Row] = [
        Row(
            name: "a key at the caret",
            question: Question(range: at(5), text: "x"),
            steps: [
                Step(old: at(5), new: "x", asked: .byQuestion(7), isFromTheQuestion: true),
            ]),
        Row(
            name: "a key over grey letters, which go first",
            question: Question(range: at(27), text: "x", marked: at(27, 3)),
            steps: [
                Step(old: at(27, 3), marked: (at(27, 3), nil), asked: .markedTextOut(stillStanding: 7), stands: at(27)),
                Step(old: at(27), new: "x", asked: .byQuestion(7)),
            ]),
        Row(
            name: "a letter over marked text, in one pass",
            question: Question(range: at(38), text: "t", marked: at(36, 2)),
            steps: [
                Step(old: at(36, 2), new: "t", marked: (at(36, 2), nil), asked: .beyondQuestion(7, characters: 2)),
            ]),
        Row(
            name: "marked text that the question names itself",
            question: Question(range: at(27, 3), marked: at(27, 3)),
            steps: [
                Step(old: at(27, 3), marked: (at(27, 3), nil), asked: .byQuestion(7), isFromTheQuestion: true),
            ]),
        Row(
            name: "marked text with the letter the question named in it",
            question: Question(range: at(17, 1), marked: at(15, 3)),
            steps: [
                Step(old: at(15, 3), marked: (at(15, 3), nil), asked: .beyondQuestion(7, characters: 2)),
            ]),
        Row(
            name: "marked text above the stretch, which moves with it",
            question: Question(range: at(30, 2), marked: at(20, 3)),
            steps: [
                Step(old: at(20, 3), marked: (at(20, 3), nil), asked: .markedTextOut(stillStanding: 7), stands: at(27, 2)),
                Step(old: at(27, 2), asked: .byQuestion(7)),
            ]),
        Row(
            name: "two words, the last one first",
            question: Question(range: at(33, 11)),
            steps: [
                Step(old: at(38, 6), asked: .partOfQuestion(7), stands: at(33, 5)),
                Step(old: at(33, 5), asked: .partOfQuestion(7)),
            ]),
        Row(
            name: "two words and the space before them",
            question: Question(range: at(45, 7)),
            steps: [
                Step(old: at(49, 3), asked: .partOfQuestion(7), stands: at(45, 4)),
                Step(old: at(44, 5), asked: .beyondQuestion(7, characters: 1)),
            ]),
        Row(
            name: "a word and the character behind it",
            question: Question(range: at(33, 5)),
            steps: [
                Step(old: at(33, 6), asked: .beyondQuestion(7, characters: 1)),
            ]),
        Row(
            name: "Backspace over grey letters",
            question: Question(range: at(27), marked: at(27, 3)),
            steps: [
                Step(old: at(27, 3), marked: (at(27, 3), nil), asked: .markedTextOut(stillStanding: 7), stands: at(27)),
                Step(old: at(26, 1), asked: .beyondQuestion(7, characters: 1)),
            ]),
        Row(
            name: "grey letters and the letter before them, in one pass",
            question: Question(range: at(27), marked: at(27, 3)),
            steps: [
                Step(old: at(26, 4), marked: (at(27, 3), nil), asked: .beyondQuestion(7, characters: 4)),
            ]),
        Row(
            name: "a letter beyond it first, which is no part of it",
            question: Question(range: at(27), text: "x"),
            steps: [
                Step(old: at(26, 1), asked: .aboutAnother(7), stands: at(26)),
                Step(old: at(26), new: "x", asked: .byQuestion(7)),
            ]),
        Row(
            name: "a word replaced by another: out, then in",
            question: Question(range: at(5, 3), text: "the"),
            steps: [
                Step(old: at(5, 3), asked: .partOfQuestion(7), stands: at(5)),
                Step(old: at(5), new: "the", asked: .partOfQuestion(7)),
            ]),
        Row(
            name: "a word replaced by another: in, then out",
            question: Question(range: at(5, 3), text: "the"),
            steps: [
                Step(old: at(5), new: "the", asked: .partOfQuestion(7), stands: at(5, 6)),
                Step(old: at(8, 3), asked: .partOfQuestion(7)),
            ]),
        // THE RULE'S OWN EDGE: a pass that leaves the stretch as long as the text is taken for the whole of it, so where a
        // word gives way to one as long, letter by letter, the second letter finds no question.
        Row(
            name: "a word as long as the old one, letter by letter",
            question: Question(range: at(5, 3), text: "the"),
            steps: [
                Step(old: at(6, 1), new: "h", asked: .byQuestion(7), isFromTheQuestion: true),
                Step(old: at(7, 1), new: "e", asked: .no),
            ]),
        // ANOTHER EDGE OF THE RULES: a pass that changed nothing, inside the stretch, is told by the two kinds that ask only
        // where a pass lies. It is a part; and where the text is as long as the stretch it is taken for the whole of the
        // question, so the change that carries it out finds none.
        Row(
            name: "a pass that changed nothing, before a longer word gives way",
            question: Question(range: at(5, 3), text: "x"),
            steps: [
                Step(old: at(6), asked: .partOfQuestion(7), stands: at(5, 3)),
                Step(old: at(5, 3), new: "x", asked: .byQuestion(7)),
            ]),
        Row(
            name: "a pass that changed nothing, before a word as long as the old one",
            question: Question(range: at(5, 3), text: "the"),
            steps: [
                Step(old: at(6), asked: .byQuestion(7), isFromTheQuestion: true),
                Step(old: at(5, 3), new: "the", asked: .no),
            ]),
        // AND ANOTHER: what stands beside a question that only takes out is told as beyond it. So grey letters
        // that came in after such a question, and go again while it stands, are told so too.
        Row(
            name: "grey letters that come and go while a question that only takes out stands",
            question: Question(range: at(27)),
            steps: [
                Step(old: at(27), new: "row", marked: (nil, at(27, 3)), asked: .markedTextIn, stands: at(27)),
                Step(old: at(27, 3), marked: (at(27, 3), nil), asked: .beyondQuestion(7, characters: 3)),
            ]),
    ]

    /// A pass that is about something else leaves the question standing, and its stretch follows the page.
    static let aboutAnother: [Row] = [
        Row(
            name: "a deletion above it",
            question: Question(range: at(33, 11)),
            steps: [
                Step(old: at(5, 4), asked: .aboutAnother(7), stands: at(29, 11)),
                Step(old: at(29, 11), asked: .byQuestion(7)),
            ]),
        Row(
            name: "a word put in below it",
            question: Question(range: at(33, 11)),
            steps: [
                Step(old: at(50, 2), new: "now", asked: .aboutAnother(7), stands: at(33, 11)),
            ]),
        Row(
            name: "other text inside it",
            question: Question(range: at(33, 11)),
            steps: [
                Step(old: at(40, 1), new: "QQ", asked: .aboutAnother(7), stands: at(33, 12)),
            ]),
        Row(
            name: "other text over its beginning",
            question: Question(range: at(33, 11)),
            steps: [
                Step(old: at(30, 5), new: "QQ", asked: .aboutAnother(7), stands: at(30, 11)),
            ]),
        Row(
            name: "other text over its end",
            question: Question(range: at(33, 11)),
            steps: [
                Step(old: at(42, 5), new: "Q", asked: .aboutAnother(7), stands: at(33, 10)),
            ]),
        Row(
            name: "other text over the whole of it",
            question: Question(range: at(33, 11)),
            steps: [
                Step(old: at(30, 20), new: "Q", asked: .aboutAnother(7), stands: at(30, 1)),
            ]),
        Row(
            name: "other text that leaves it as long as the question's own",
            question: Question(range: at(33, 5), text: "ab"),
            steps: [
                Step(old: at(30, 8), new: "QQ", asked: .aboutAnother(7), stands: at(30, 2)),
                Step(old: at(30, 2), new: "ab", asked: .byQuestion(7)),
            ]),
        Row(
            name: "other text exactly at its beginning",
            question: Question(range: at(27), text: "x"),
            steps: [
                Step(old: at(27), new: "row", asked: .aboutAnother(7), stands: at(27)),
                Step(old: at(27), new: "x", asked: .byQuestion(7)),
            ]),
        Row(
            name: "grey letters exactly at its beginning",
            question: Question(range: at(27), text: "x"),
            steps: [
                Step(old: at(27), new: "row", marked: (nil, at(27, 3)), asked: .markedTextIn, stands: at(27)),
                Step(old: at(27), new: "x", asked: .byQuestion(7)),
            ]),
        Row(
            name: "other text exactly at the beginning of words that are to go",
            question: Question(range: at(33, 11)),
            steps: [
                Step(old: at(33), new: "QQ", asked: .aboutAnother(7), stands: at(35, 11)),
                Step(old: at(35, 11), asked: .byQuestion(7)),
            ]),
        Row(
            name: "the letter behind a word that gives way to one as long",
            question: Question(range: at(5, 3), text: "the"),
            steps: [
                Step(old: at(8, 1), asked: .aboutAnother(7), stands: at(5, 3)),
                Step(old: at(5, 3), new: "the", asked: .byQuestion(7)),
            ]),
        Row(
            name: "the letter before a word that gives way to one as long",
            question: Question(range: at(22, 3), text: "the"),
            steps: [
                Step(old: at(21, 1), asked: .aboutAnother(7), stands: at(21, 3)),
                Step(old: at(21, 3), new: "the", asked: .byQuestion(7)),
            ]),
        Row(
            name: "marked text that goes after a part of it went",
            question: Question(range: at(50, 6), marked: at(10, 3)),
            steps: [
                Step(old: at(53, 3), asked: .partOfQuestion(7), stands: at(50, 3)),
                Step(old: at(10, 3), marked: (at(10, 3), nil), asked: .markedTextOut(stillStanding: nil), stands: at(47, 3)),
            ]),
    ]

    /// With no question standing, the marked range is all that can say what a change was.
    static let nothingStands: [Row] = [
        Row(name: "a letter", steps: [Step(old: at(5), new: "x", asked: .no)]),
        Row(name: "grey letters put in", steps: [
            Step(old: at(20), new: "rrow", marked: (nil, at(20, 4)), asked: .markedTextIn),
        ]),
        Row(name: "marked text replaced by marked text", steps: [
            Step(old: at(5, 2), new: "ten", marked: (at(5, 2), at(5, 3)), asked: .markedTextIn),
        ]),
        Row(name: "a word with marked text in it", steps: [
            Step(old: at(20), new: "row ", marked: (nil, at(20, 3)), asked: .no),
        ]),
        Row(name: "a letter while marked text stands elsewhere", steps: [
            Step(old: at(5), new: "x", marked: (at(20, 3), at(21, 3)), asked: .no),
        ]),
        Row(name: "grey letters taken out", steps: [
            Step(old: at(20, 4), marked: (at(20, 4), nil), asked: .markedTextOut(stillStanding: nil)),
        ]),
        Row(name: "the same letters taken out, once they are accepted", steps: [Step(old: at(20, 4), asked: .no)]),
        Row(name: "grey letters and the letter before them taken out", steps: [
            Step(old: at(19, 5), marked: (at(20, 4), nil), asked: .no),
        ]),
        Row(name: "grey letters replaced by a letter", steps: [
            Step(old: at(20, 4), new: "x", marked: (at(20, 4), nil), asked: .no),
        ]),
        Row(name: "a pass that changed nothing", steps: [Step(old: at(0), asked: .no)]),
    ]

    @Test(arguments: carriedOut + aboutAnother + nothingStands) func theTable(_ row: Row) {
        var standing = row.question.map {
            MeasuringStandingQuestion(number: Self.number, range: $0.range, text: $0.text, marked: $0.marked)
        }
        for (n, step) in row.steps.enumerated() {
            let pass = MeasuringStandingQuestion.Pass(
                old: step.old, newLength: (step.new as NSString).length, markedBefore: step.marked.before,
                markedAfter: step.marked.after)
            let answer = MeasuringStandingQuestion.answer(for: pass, under: standing) { step.new }
            #expect(answer.asked == step.asked, "pass \(n + 1)")
            #expect(answer.isFromTheQuestion == step.isFromTheQuestion, "pass \(n + 1)")
            #expect(answer.stands?.stretch == step.stands, "pass \(n + 1)")
            standing = answer.stands
        }
    }

    /// A crossing was asked about where the question named the whole of it.
    @Test func onlyAQuestionsOwnChangeAndItsPartsAreAskedFor() {
        let all: [(asked: Asked, isAsked: Bool, words: String)] = [
            (.byQuestion(7), true, "asked by question 7"),
            (.partOfQuestion(7), true, "part of what question 7 asked"),
            (.beyondQuestion(7, characters: 1), false, "reaches 1 character beyond what question 7 asked"),
            (.beyondQuestion(7, characters: 2), false, "reaches 2 characters beyond what question 7 asked"),
            (.markedTextOut(stillStanding: 7), false, "NOT ASKED FOR: the marked text taken out, question 7 still stands"),
            (.markedTextOut(stillStanding: nil), false, "NOT ASKED FOR: marked text taken out"),
            (.markedTextIn, false, "NOT ASKED FOR: marked text put in"),
            (.aboutAnother(7), false, "NOT ASKED FOR: question 7 was about another change"),
            (.no, false, "NOT ASKED FOR"),
        ]
        for one in all {
            #expect(one.asked.isAsked == one.isAsked, "\(one.words)")
            #expect(one.asked.words == one.words)
        }
    }
}
