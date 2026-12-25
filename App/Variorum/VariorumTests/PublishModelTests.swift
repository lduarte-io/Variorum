//
//  PublishModelTests.swift
//  VariorumTests
//
//  The publish sheet's model: it opens on core's choices, two of its ticks
//  hold, a card says which readings read its take, what an untick changes is
//  said under its passage, and where nothing can be published Publish… is off
//  and the sheet says why.
//

import Foundation
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("The publish sheet: its ticks and what it says of them")
struct PublishModelTests {
    private typealias Copy = PublishCopy

    private func untick(_ block: Int, _ take: Int, in model: PublishModel) async {
        model.set(model.passages[block].takes[take], in: model.passages[block], ticked: false)
        await model.settled()
    }

    // MARK: - How it opens

    @Test func itOpensOnEverythingThatHasWords() async {
        let model = await PublishValue.model(PublishValue.poem)
        #expect(model.choices == Publishing.defaults(for: PublishValue.poem) && !model.withPage && model.order == nil)
        #expect(model.passages.map(\.heading) == ["Opening", "Middle", "Ending"])
        #expect(model.readings.map(model.name) == ["Original", "Night"] && model.opens(.note))
        let blank = model.passages[2].takes[3]
        #expect(blank.text.isEmpty && !model.isTicked(blank))
        #expect(model.canPublish && !model.passages.flatMap(\.takes).contains(where: model.isAdded))
    }

    @Test func itOpensOnWhatIsRememberedAndPointsOutWhatWasAdded() async throws {
        let before = PublishValue.note([("Opening", ["A.", "B."])], lenses: [("Night", [0: 1])])
        var choices = Publishing.defaults(for: before)
        choices.takes.remove("b0t1")
        choices.noteReadingName = "Morning"
        let memory = Publishing.Memory(choices, for: before, PublishValue.key(before))
        let model = await PublishValue.model(
            PublishValue.note([("Opening", ["A.", "B.", "C."])], lenses: [("Night", [0: 1])]), remembering: memory)
        #expect(model.passages[0].takes.map(model.isTicked) == [true, false, true])
        #expect(model.passages[0].takes.map(model.isAdded) == [false, false, true])
        #expect(model.name(of: .note) == "Morning")
    }

    // MARK: - The two holds

    @Test func aPassagesLastTickStays() async {
        let model = await PublishValue.model(PublishValue.poem)
        let opening = model.passages[0]
        #expect(!model.isHeld(opening.takes[0], in: opening))
        await untick(0, 1, in: model)
        #expect(model.isHeld(opening.takes[0], in: opening))
        await untick(0, 0, in: model)
        #expect(model.isTicked(opening.takes[0]) && model.canPublish, "the press changes nothing")
        // Another take of it lets the first go.
        model.set(opening.takes[1], in: opening, ticked: true)
        #expect(!model.isHeld(opening.takes[0], in: opening))
    }

    @Test func theReadingThatOpensStaysTickedUntilAnotherOpens() async {
        let model = await PublishValue.model(PublishValue.poem), night = model.readings[1]
        model.set(.note, ticked: false)
        #expect(model.isTicked(.note) && model.opens(.note))
        model.open(on: night)
        model.set(.note, ticked: false)
        await model.settled()
        #expect(!model.isTicked(.note) && model.opens(night) && model.canPublish)
        model.open(on: .note)
        #expect(model.opens(night), "a reading that does not go out cannot open")
        #expect(model.face?.edition.piece.readings.map(\.name) == ["Night"])
    }

    /// Where no reading is left ticked, the first one ticked opens, though the
    /// note's own stands first in the list.
    @Test func theFirstReadingTickedOpens() async throws {
        let was = PublishValue.note([("Opening", ["A."])], lenses: [("Night", [:]), ("Dawn", [:])])
        var choices = Publishing.defaults(for: was)
        choices.readings = [.lens("l1")]
        choices.opening = .lens("l1")
        // The one Lens that went out is gone, and Night was unticked then.
        let memory = Publishing.Memory(choices, for: was, PublishValue.key(was))
        let model = await PublishValue.model(
            PublishValue.note([("Opening", ["A."])], lenses: [("Night", [:])]), remembering: memory)
        #expect(model.shown == .stopped("No reading is ticked. Tick the one a reader should get.") && !model.canPublish)
        model.set(.lens("l0"), ticked: true)
        await model.settled()
        #expect(model.opens(.lens("l0")) && !model.isTicked(.note) && model.canPublish)
        #expect(model.face?.edition.piece.readings.map(\.name) == ["Night"])
    }

    // MARK: - A passage of one take

    @Test func aPassagesOneTakeIsAlwaysInAndHasNoTick() async {
        let model = await PublishValue.model(PublishValue.poem)
        #expect(!model.hasTicks(model.passages[1]) && model.hasTicks(model.passages[0]))
        #expect(model.face?.marks["b1t0"] == .readBy(["Original", "Night"]), "every reading reads it, though none picks it")
    }

    /// The untick was made when the passage had two takes. The one that is left
    /// can be ticked again, or nothing could be published.
    @Test func anUntickRememberedOnAPassagesOneTakeCanBePutBack() async {
        let before = PublishValue.note([("Opening", ["A.", "B."])])
        var choices = Publishing.defaults(for: before)
        choices.takes.remove("b0t0")
        let memory = Publishing.Memory(choices, for: before, PublishValue.key(before))
        let model = await PublishValue.model(PublishValue.note([("Opening", ["A."])]), remembering: memory)
        #expect(model.shown == .stopped("No take is ticked in Opening. Every passage needs one.") && !model.canPublish)
        #expect(model.hasTicks(model.passages[0]))
        model.set(model.passages[0].takes[0], in: model.passages[0], ticked: true)
        await model.settled()
        #expect(model.canPublish && !model.hasTicks(model.passages[0]))
    }

    /// A passage with no words is no passage, so it has nothing to tick.
    @Test func aPassageWithNoWordsHasNoTickAndIsSaidToBeLeftOut() async {
        var note = PublishValue.note([(nil, ["A."]), (nil, ["", " "]), (nil, [""])])
        // The note shows an archived take's words in the last one.
        note.blocks[2].takes.append(VariorumFile.Take(id: "aside", text: "Kept aside.", archived: true))
        note.blocks[2].defaultTake = "aside"
        note.blocks[2].chosenTake = nil
        let model = await PublishValue.model(note)
        #expect(model.passages.map(\.heading) == ["Passage 1", "Passage 2", "Passage 3"])
        #expect(!model.hasTicks(model.passages[1]) && model.passages[2].takes.count == 1)
        #expect(model.face?.notices["b1"] == [Copy.blankPassage])
        #expect(model.face?.notices["b2"] == [Copy.blankPassageShowsArchived])
        #expect(model.canPublish)
    }

    // MARK: - The marks and the notices

    @Test func aCardSaysWhichReadingsReadItsTake() async {
        let model = await PublishValue.model(PublishValue.poem)
        #expect(model.face?.marks == [
            "b0t0": .readBy(["Original", "Night"]), "b0t1": .noReading, "b1t0": .readBy(["Original", "Night"]),
            "b2t0": .readBy(["Original"]), "b2t1": .readBy(["Night"]), "b2t2": .noReading,
        ])
        #expect(model.face?.notices.isEmpty == true && model.face?.readingNotices.isEmpty == true)
    }

    /// The drawn gap: Night's own ending is unticked, so it reads another, and
    /// then reads as Original does.
    @Test func anUntickThatLeavesAGapIsSaidUnderItsPassage() async {
        let model = await PublishValue.model(PublishValue.poem)
        await untick(2, 1, in: model)
        #expect(model.face?.marks["b2t1"] == .pickedBy(["Night"]))
        #expect(model.face?.marks["b2t0"] == .readBy(["Original", "Night"]))
        #expect(model.face?.notices == ["b2": [
            "Night picks a take you have unticked. Published, Night will read \u{201C}Your train is early.\u{201D} there. "
                + "It then reads the same as Original, and is still published under its own name.",
        ]])
        #expect(model.canPublish, "it is said, and stops nothing")
    }

    /// A Lens that picks nothing of its own reads as the note does, with no gap
    /// to say it under. Two of one name are told apart by their takes.
    @Test func aReadingThatReadsAsAnotherSaysSoInItsOwnRow() async {
        let model = await PublishValue.model(PublishValue.note(
            [("Opening", ["A.", "B."])], lenses: [("Night", [0: 1]), ("Night", [:])]))
        #expect(model.face?.readingNotices == [
            .lens("l1"): "Night reads the same as Original, and is still published under its own name.",
        ])
        #expect(model.face?.notices.isEmpty == true)
    }

    // MARK: - What it publishes

    @Test func aChangeIsShownOnceItHasSettled() async throws {
        let model = PublishModel(PublishValue.offer(PublishValue.poem), pause: .zero)
        #expect(!model.canPublish, "nothing is shown yet")
        model.publish()
        #expect(model.order == nil)
        await model.settled()
        let first = model.face?.edition
        model.set(model.passages[2].takes[2], in: model.passages[2], ticked: false)
        #expect(!model.canPublish, "what is shown is not what is ticked")
        model.publish()
        #expect(model.order == nil)
        // A second change before the first is worked out: the last one stands.
        model.set(model.passages[0].takes[1], in: model.passages[0], ticked: false)
        await model.settled()
        #expect(model.canPublish && model.face?.edition != first)
        #expect(model.face?.edition.piece.passages.map(\.takes.count) == [1, 1, 2])
        model.withPage = true
        model.publish()
        let shown = try #require(model.face?.edition)
        #expect(model.order == PublishAct.Order(edition: shown, choices: model.choices, withPage: true))
    }

    /// One call for everything shown: a compiled app has the reader's page, and
    /// it holds the file's own bytes.
    @Test func thePageReachesTheApp() async throws {
        let model = await PublishValue.model(PublishValue.poem)
        let edition = try #require(model.face?.edition, "\(model.shown)")
        #expect(publishedPageHolds(edition.page) == edition.data && Data(edition.pageText.utf8) == edition.page)
    }

    @Test func nothingToPublishTurnsPublishOffAndSaysWhy() async throws {
        // A name of nothing for the note's own reading, then a name again.
        let model = await PublishValue.model(PublishValue.poem)
        model.renameNoteReading(" ")
        await model.settled()
        #expect(model.shown == .stopped("The note\u{2019}s own reading needs a name readers can see. Rename it, or untick it."))
        #expect(!model.canPublish && model.face == nil)
        model.publish()
        #expect(model.order == nil)
        model.renameNoteReading("Morning")
        await model.settled()
        #expect(model.canPublish && model.face?.marks["b2t0"] == .readBy(["Morning"]))

        // A passage whose every take is archived, though the note shows it.
        var archived = PublishValue.poem
        archived.blocks[1].takes[0].archived = true
        let stopped = await PublishValue.model(archived)
        #expect(stopped.shown == .stopped(
            "Every take of \u{201C}The porter has gone home.\u{201D} is archived. Bring a take back, then publish."))
        #expect(stopped.passages[1].isArchived && !stopped.canPublish)

        // A Lens whose name has nothing in it is pointed at by its place.
        let nameless = await PublishValue.model(PublishValue.note(
            [(nil, ["A."])], lenses: [("Night", [:]), ("\u{200B}", [:])]))
        #expect(nameless.shown == .stopped(
            "Lens 2 in the list of readings has no name readers can see. Name it in Lenses, or untick it."))

        #expect(await PublishValue.model(PublishValue.note([(nil, [""])])).shown
            == .stopped("This note has no words to publish yet."))
        #expect(await PublishValue.model(PublishValue.note([])).shown == .stopped("This note has no words to publish yet."))
    }
}
