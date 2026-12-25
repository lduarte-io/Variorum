import Foundation
import Testing
@testable import VariorumCore

/// The one call the publish sheet makes (`Domain/PublishedEdition.swift`): the
/// preview's bytes held against the author's ticks, which readings read each
/// take, and the three kinds of answer when there is nothing to publish.
@Suite("Publishing: what the sheet shows and saves")
struct PublishedEditionTests {
    private typealias File = VariorumFile

    // MARK: - The preview, held against the ticks

    /// Everything `edition` gives, by the ticks and by the parts it is made of.
    private func expectShowsWhatWasTicked(_ example: PublishingExample) throws -> [PublishingTicks.Finding] {
        let ticks = PublishingTicks(example.note, example.choices)
        let edition = try Publishing.edition(of: example.note, example.choices)
        // The preview is given the page as text; the bytes a reader's page
        // would open are the ones in its slot.
        let shown = try FilledPage(Data(edition.pageText.utf8))
        let findings = try ticks.held(against: shown.held, around: PublishingExample.aroundTheNote)
        for finding in findings { #expect(finding.holds, "\(example.name): \(finding.says)") }
        #expect(ticks.readings.filter(\.ticked).map { .init(name: $0.name, texts: $0.texts) } == example.reads)

        // One value: what is shown, what the page carries and what is saved.
        let saved = try example.data()
        #expect(shown.held == edition.data && edition.data == saved)
        #expect(try FilledPage(edition.page).held == edition.data && shown.emptied == PublishedPage.carried)
        #expect(edition.piece == (try File.published(from: edition.data)))
        let publication = try example.publication()
        #expect(edition.notices == publication.notices && edition.origin == publication.origin)
        #expect(edition.inventory
            == Publishing.inventory(of: edition.piece, origin: publication.origin, from: example.note))
        return findings
    }

    @Test(arguments: 1...4)
    func thePreviewOfAnExampleHoldsWhatItsTicksSay(number: Int) throws {
        try withLibrary(seed: 140) { ops, db, _ in
            let example = try PublishingExample(number, ops, db)
            let findings = try expectShowsWhatWasTicked(example)
            #expect(findings.count > 15)
            print("the preview | \(example.name) | the bytes in the page: \(try example.data().sha256) | "
                + "\(findings.count) items, \(findings.count(where: \.holds)) hold")
            guard number == 2 else { return }
            let edited = try PublishingExample.secondEdited(example, ops, db)
            let again = try expectShowsWhatWasTicked(edited)
            print("the preview | \(edited.name) | the bytes in the page: \(try edited.data().sha256) | "
                + "\(again.count) items, \(again.count(where: \.holds)) hold")
        }
    }

    // MARK: - Which readings read a take

    /// A note of one-line takes, each block's first its own.
    private func note(_ blocks: [[String]], lenses: [(name: String, picks: [Int: Int])] = []) -> File.Note {
        File.Note(
            title: "Rules",
            blocks: blocks.enumerated().map { place, texts in
                File.Block(
                    id: "b\(place)", chosenTake: "b\(place)t0", defaultTake: "b\(place)t0",
                    takes: texts.enumerated().map { File.Take(id: "b\(place)t\($0)", text: $1) })
            },
            lenses: lenses.enumerated().map { index, lens in
                File.Lens(
                    id: "l\(index)", name: lens.name, made: Date(timeIntervalSince1970: 0),
                    picks: Dictionary(uniqueKeysWithValues: lens.picks.map { ("b\($0)", "b\($0)t\($1)") }))
            })
    }

    @Test func eachTakeNamesTheReadingsThatReadIt() throws {
        let note = note(
            [["A.", "B."], ["The middle."], ["C.", "D.", "E.", ""], ["", " "]],
            lenses: [("Night", [0: 1, 2: 1]), ("Night", [2: 0])])
        let edition = try Publishing.edition(of: note, Publishing.defaults(for: note))
        #expect(edition.readers == [
            "b0t0": ["Original", "Night"], "b0t1": ["Night"], "b1t0": ["Original", "Night", "Night"],
            "b2t0": ["Original", "Night"], "b2t1": ["Night"],
        ])
        // The third ending goes out and no reading reads it. The only middle
        // goes out and every reading reads it, though none picks it.
        #expect(edition.inventory.passages[2].takesIn.contains("b2t2") && edition.readers["b2t2"] == nil)
        #expect(edition.piece.readings.allSatisfy { $0.picks["p2"] == nil })

        // An untick moves the reading that read the take, and the mark with it.
        var choices = Publishing.defaults(for: note)
        choices.takes.subtract(["b2t1", "b0t0"])
        choices.readings.remove(.lens("l1"))
        choices.noteReadingName = " Morning "
        let less = try Publishing.edition(of: note, choices)
        #expect(less.readers == ["b0t1": ["Morning", "Night"], "b1t0": ["Morning", "Night"], "b2t0": ["Morning", "Night"]])
        #expect(less.notices.contains(.readsAnotherTake(reading: .lens("l0"), block: "b2", picked: "b2t1", reads: "b2t0")))
    }

    // MARK: - Nothing to publish

    private func stop(_ note: File.Note, _ choices: Publishing.Choices, in page: Data? = PublishedPage.carried) -> Publishing.Stop? {
        do throws(Publishing.Stop) {
            _ = try Publishing.edition(of: note, choices, in: page)
            return nil
        } catch {
            return error
        }
    }

    @Test func aRefusalIsTheAuthorsToAnswer() throws {
        let note = note([["A.", "B."], ["C."]], lenses: [("Night", [0: 1]), ("\u{2060}", [:])])
        var fine = Publishing.defaults(for: note)
        fine.readings.remove(.lens("l1"))
        #expect(stop(note, fine) == nil)
        func refused(_ change: (inout Publishing.Choices) -> Void) -> Publishing.Stop? {
            var choices = fine
            change(&choices)
            return stop(note, choices)
        }
        #expect(refused { $0.takes = ["b1t0"] } == .refused(.noTakeTicked(blocks: ["b0"])))
        #expect(refused { $0.readings = [] } == .refused(.noReadingTicked))
        #expect(refused { $0.readings.remove(.note) } == .refused(.openingNotTicked))
        #expect(refused { $0.noteReadingName = " " } == .refused(.noteReadingWithoutName))
        #expect(refused { $0.readings.insert(.lens("l1")) } == .refused(.readingWithoutName(readings: [.lens("l1")])))
        #expect(refused { $0.takes.insert("b9t9") } == .refused(.notOffered("b9t9")))
        #expect(stop(self.note([[""]]), Publishing.defaults(for: self.note([[""]]))) == .refused(.nothingToPublish))
        var gone = self.note([["A."], ["B."]])
        gone.blocks[1].takes[0].archived = true
        #expect(stop(gone, Publishing.defaults(for: gone)) == .refused(.everyTakeArchived(blocks: ["b1"])))
    }

    @Test func aNullCharacterIsNamedByItsPlaceAndIsNoRefusalAndNoFault() {
        let note = note([["A."], ["B.", "C\0."]])
        #expect(stop(note, Publishing.defaults(for: note)) == .nullCharacter(at: "passages[1].takes[1].text"))
    }

    @Test func whatDoesNotAgreeWithItselfIsAFault() throws {
        let sound = note([["A.", "B."]])
        let choices = Publishing.defaults(for: sound)
        // A build without the page, and a page no file can be put in.
        #expect(stop(sound, choices, in: nil) == .fault(.noPage))
        #expect(stop(sound, choices, in: Data("<!doctype html>".utf8)) == .fault(.noPage))
        // Two blocks under one id, which no read gives: the ticks name the one
        // with words, and the list finds the other in its place.
        var doubled = note([[""], ["B."]])
        doubled.blocks[1].id = doubled.blocks[0].id
        #expect(stop(doubled, Publishing.defaults(for: doubled)) == .fault(.listDoesNotAgree))
    }
}
