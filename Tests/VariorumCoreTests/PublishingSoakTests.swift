import Foundation
import Testing
@testable import VariorumCore

/// Publishing over many notes and choices no one thought of. Each seed makes a
/// note's value and a set of ticks by dice, publishes, and checks:
///
/// - the file is one the check accepts, and decodes to the value it was made
///   from;
/// - everything ticked is in it and everything unticked is not, by the ticks
///   worked out apart from the code (`PublishingTicks`);
/// - the list of what is in and what is left out says the same;
/// - the piece as a note, published again with everything ticked, gives the same
///   readings.
///
/// Seeds 1–300 by default; `PUBLISHING_SOAK_SEEDS=N` runs that many. Every
/// failure names its seed.
@Suite("Publishing: the soak")
struct PublishingSoakTests {
    private typealias File = VariorumFile

    /// A note's value by dice. Texts are numbered, so no two takes share words
    /// unless the dice copy one.
    private func randomNote(_ rng: inout SeededGenerator) -> File.Note {
        var count = 0
        var texts: [String] = []
        func roll(_ n: Int) -> Int { Int.random(in: 0..<n, using: &rng) }
        func text() -> String {
            count += 1
            switch roll(8) {
            case 0: return ["", " ", "\n\n"][roll(3)]
            case 1 where !texts.isEmpty: return texts[roll(texts.count)]
            case 2: return "Words \(count).\n\nAnd \(count) more, “quoted” / \\ caf\u{E9}."
            default:
                texts.append("Words \(count).")
                return texts[texts.count - 1]
            }
        }
        var note = File.Note(title: roll(4) == 0 ? nil : "Piece")
        for place in 0..<roll(6) {
            var block = File.Block(id: "b\(place)", chosenTake: nil, defaultTake: "", takes: [])
            for index in 0...roll(5) {
                block.takes.append(File.Take(id: "b\(place)t\(index)", text: text(), archived: index > 0 && roll(5) == 0))
            }
            let live = block.takes.filter { !$0.archived }
            block.defaultTake = live[roll(live.count)].id
            block.chosenTake = roll(4) == 0 ? nil : block.takes[roll(block.takes.count)].id
            if roll(5) == 0 { block.callout = BlockPresentation(color: roll(2) == 0 ? nil : "sand", emoji: roll(2) == 0 ? nil : "💡") }
            note.blocks.append(block)
        }
        for index in 0..<roll(4) {
            var picks: [String: String] = [:]
            for block in note.blocks where roll(2) == 0 { picks[block.id] = block.takes[roll(block.takes.count)].id }
            note.lenses.append(File.Lens(id: "l\(index)", name: "Lens \(index)", made: Date(timeIntervalSince1970: 0), picks: picks))
        }
        return note
    }

    /// Ticks by dice, with at least one take in each block.
    private func randomChoices(_ note: File.Note, _ rng: inout SeededGenerator) -> Publishing.Choices {
        func roll(_ n: Int) -> Int { Int.random(in: 0..<n, using: &rng) }
        var choices = Publishing.defaults(for: note)
        for block in note.blocks {
            let live = block.takes.filter { !$0.archived }
            for take in live where roll(3) == 0 {
                if choices.takes.contains(take.id) { choices.takes.remove(take.id) } else { choices.takes.insert(take.id) }
            }
            if !live.contains(where: { choices.takes.contains($0.id) }) { choices.takes.insert(live[roll(live.count)].id) }
        }
        let sources = [Publishing.Source.note] + note.lenses.map { Publishing.Source.lens($0.id) }
        for source in sources where roll(4) == 0 { choices.readings.remove(source) }
        if choices.readings.isEmpty { choices.readings = [sources[roll(sources.count)]] }
        let ticked = sources.filter(choices.readings.contains)
        choices.opening = ticked[roll(ticked.count)]
        return choices
    }

    private func readings(_ file: File.Published) -> [String: [String]] {
        Dictionary(uniqueKeysWithValues: file.readings.map { ($0.name, file.takes(in: $0).map(\.text)) })
    }

    @Test func whateverIsTickedIsInTheFileAndNothingElseIs() throws {
        let seeds = ProcessInfo.processInfo.environment["PUBLISHING_SOAK_SEEDS"].flatMap(UInt64.init) ?? 300
        var met: Set<String> = []
        for seed in 1...max(seeds, 1) {
            var rng = SeededGenerator(seed: seed &* 0x9E37_79B9)
            let note = randomNote(&rng)
            let choices = randomChoices(note, &rng)
            guard note.blocks.contains(where: { block in block.takes.contains { !$0.archived && !StoredText.isBlank($0.text) } }) else {
                #expect(throws: Publishing.Refusal.nothingToPublish, "seed \(seed)") { try Publishing.publish(note, choices) }
                met.insert("nothing to publish")
                continue
            }
            let publication = try Publishing.publish(note, choices), file = publication.file
            let data = try File.data(for: file)
            #expect(try File.published(from: data) == file, "seed \(seed): the file")

            let ticks = PublishingTicks(note, choices)
            for finding in try ticks.held(against: data, around: []) {
                #expect(finding.holds, "seed \(seed): \(finding.says)")
            }
            for notice in publication.notices {
                switch notice {
                case .blankBlock: met.insert("blank block")
                case .readsAnotherTake(_, _, let picked, let reads):
                    met.insert("reads another take")
                    #expect(!choices.takes.contains(picked) && choices.takes.contains(reads), "seed \(seed)")
                case .readsTheSame: met.insert("reads the same")
                }
            }

            let list = try #require(Publishing.inventory(
                of: try File.published(from: data), origin: publication.origin, from: note), "seed \(seed): the list")
            let texts = Dictionary(uniqueKeysWithValues: note.blocks.flatMap(\.takes).map { ($0.id, $0.text) })
            #expect(list.passages.map { $0.takesIn.map { texts[$0] } } == file.passages.map { $0.takes.map(\.text) }, "seed \(seed)")
            #expect(list.passages.map(\.callout) == file.passages.map(\.callout), "seed \(seed): the frames")
            let live = note.blocks.filter { !list.blankBlocks.contains($0.id) }.flatMap(\.takes).filter { !$0.archived }
            // By id, so a copy of a take's words is never named in its place.
            #expect(Set(list.passages.flatMap(\.takesIn)) == Set(live.map(\.id)).intersection(choices.takes), "seed \(seed): in")
            #expect(Set(list.passages.flatMap(\.takesOut)) == Set(live.map(\.id)).subtracting(choices.takes), "seed \(seed): out")
            #expect(
                list.leftOut.takes + list.leftOut.blankTakes == live.count { !choices.takes.contains($0.id) }, "seed \(seed): left out")
            #expect(list.leftOut.readings == note.lenses.count + 1 - choices.readings.count, "seed \(seed): readings left out")

            // As a note, and published again.
            let again = try file.workingCopy(made: Date(timeIntervalSince1970: 0))
            #expect(throws: Never.self, "seed \(seed)") { try again.validate() }
            guard !again.blocks.contains(where: { $0.takes.allSatisfy { StoredText.isBlank($0.text) } }) else {
                // Published as a blank passage on purpose; as a note it is a
                // block with no words, which is no passage.
                met.insert("a passage of nothing but blank takes")
                continue
            }
            var everything = Publishing.defaults(for: again)
            everything.noteReadingName = try #require(file.readings.first { $0.id == file.opening }).name
            everything.takes = Set(again.blocks.flatMap(\.takes).map(\.id))
            let second = try Publishing.publish(again, everything).file
            #expect(readings(second) == readings(file), "seed \(seed): published again")
            #expect(second.passages.map { $0.takes.map(\.text) } == file.passages.map { $0.takes.map(\.text) }, "seed \(seed)")
        }
        guard seeds >= 300 else { return }
        #expect(met == [
            "nothing to publish", "blank block", "reads another take", "reads the same", "a passage of nothing but blank takes",
        ])
    }
}
