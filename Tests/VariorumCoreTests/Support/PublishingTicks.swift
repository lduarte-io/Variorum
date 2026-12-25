import Foundation
import Testing
@testable import VariorumCore

/// **The author's ticks in plain words, and a file held against them.**
///
/// Both are worked out from the choices and the note alone, by the memo's rules
/// written a second time here. Neither asks the code under test what it did, and
/// the file is read as a browser reads it (`ReaderPage`), so a published file is
/// never the witness for itself.
struct PublishingTicks {
    struct Take {
        enum Kind { case words, blank, archived }
        /// Counted from 1, over the block's whole fan.
        let place: Int
        let text: String
        let kind: Kind
        let ticked: Bool
        let isTheNotesOwn: Bool
    }

    struct Block {
        let place: Int
        let takes: [Take]
        let callout: BlockPresentation?
        /// A block whose every live take is blank is no passage.
        var isPassage: Bool { takes.contains { $0.kind == .words } }
        var ticked: [Take] { isPassage ? takes.filter(\.ticked) : [] }
    }

    struct Reading {
        let name: String
        let isLens: Bool
        let ticked: Bool
        let opens: Bool
        /// What it has to read, passage by passage. Empty when it is unticked.
        let texts: [String]
    }

    /// Something of the note that no published file holds.
    struct Kept {
        let what: String
        let words: [String]
    }

    let title: String?
    let blocks: [Block]
    let readings: [Reading]
    let kept: [Kept]

    init(_ note: VariorumFile.Note, _ choices: Publishing.Choices) {
        title = note.title
        blocks = note.blocks.enumerated().map { place, block in
            let live = block.takes.filter { !$0.archived }
            let own = live.contains { $0.id == block.chosenTake } ? block.chosenTake : block.defaultTake
            return Block(
                place: place + 1,
                takes: block.takes.enumerated().map { place, take in
                    Take(
                        place: place + 1, text: take.text,
                        kind: take.archived ? .archived : Self.isBlank(take.text) ? .blank : .words,
                        ticked: choices.takes.contains(take.id), isTheNotesOwn: take.id == own)
                },
                callout: block.callout)
        }

        // A reading reads the take its Lens picks where that take is ticked, and
        // everywhere else what the passage opens on: the note's own take where
        // that one is ticked, else the first ticked.
        let passages = zip(note.blocks, blocks).filter(\.1.isPassage)
        func texts(_ picks: [String: String]) -> [String] {
            passages.map { block, ticks in
                let picked = zip(block.takes, ticks.takes).first { $0.0.id == picks[block.id] && $0.1.ticked }
                return picked?.1.text ?? (ticks.ticked.first(where: \.isTheNotesOwn) ?? ticks.ticked.first)?.text ?? ""
            }
        }
        func reading(_ name: String, _ source: Publishing.Source, _ picks: [String: String]) -> Reading {
            let ticked = choices.readings.contains(source)
            return Reading(
                name: name, isLens: source != .note, ticked: ticked, opens: choices.opening == source,
                texts: ticked ? texts(picks) : [])
        }
        readings = [reading(choices.noteReadingName, .note, [:])]
            + note.lenses.map { reading($0.name, .lens($0.id), $0.picks) }

        let gone = note.archivedBlocks.map(\.block) + note.leftBehindBlocks.map(\.block)
        let versions = note.versions.flatMap(\.blocks)
        let everyBlock = note.blocks + gone + versions
        kept = [
            Kept(what: "comments", words: everyBlock.flatMap(\.comments).map(\.text)),
            Kept(what: "floating notes", words: ([note.floatingNotes] + note.versions.map(\.floatingNotes)).compactMap(\.self)),
            Kept(what: "commits, their words and names", words: everyBlock.flatMap(\.takes).flatMap(\.commits).flatMap { [$0.text, $0.name ?? ""] }),
            Kept(what: "takes of blocks set aside", words: note.archivedBlocks.flatMap(\.block.takes).map(\.text)),
            Kept(what: "takes of blocks a merge or a divide left behind", words: note.leftBehindBlocks.flatMap(\.block.takes).map(\.text)),
            Kept(what: "takes of saved Versions", words: versions.flatMap(\.takes).map(\.text)),
            Kept(what: "block names", words: everyBlock.compactMap(\.name)),
            Kept(what: "take labels", words: everyBlock.flatMap(\.takes).compactMap(\.label)),
            Kept(what: "tags", words: note.tagPaths + everyBlock.flatMap(\.tagPaths)),
            Kept(what: "links to the web", words: note.references.flatMap { [$0.address, $0.name ?? ""] }),
        ].map { Kept(what: $0.what, words: Array(Set($0.words.filter { !Self.isBlank($0) })).sorted()) }
    }

    private static func isBlank(_ text: String) -> Bool {
        !text.unicodeScalars.contains { !CharacterSet.whitespacesAndNewlines.contains($0) }
    }

    /// A take's words on one line, its line breaks said.
    static func quoted(_ text: String) -> String {
        "“" + text.replacingOccurrences(of: "\n\n", with: " (blank line) ")
            .replacingOccurrences(of: "\n", with: " (new line) ") + "”"
    }

    /// A passage's callout frame in words, each part as it is written. The
    /// ticks and the check both say it with this line.
    private static func calloutLine(_ passage: Int, _ frame: BlockPresentation) -> String {
        func part(_ name: String, _ value: String?) -> String { value.map { "\(name) “\($0)”" } ?? "no \(name)" }
        return "passage \(passage)'s callout: "
            + [part("kind", frame.kind), part("colour", frame.color), part("emoji", frame.emoji)].joined(separator: ", ")
    }

    /// "1 take", "2 takes".
    private static func counted(_ count: Int, _ thing: String) -> String { "\(count) \(thing)\(count == 1 ? "" : "s")" }

    // MARK: - The ticks, written

    func markdown(name: String) -> String {
        var lines = [
            "# \(name): the author's ticks", "",
            "Written from the note and the author's choices before anything was encoded, and never read back from the file. "
                + "Blocks are counted in the order the note reads them, takes in the order each block keeps them.",
            "", "Title: \(title.map(Self.quoted) ?? "none, the note was never named")", "", "## Takes",
        ]
        for block in blocks {
            lines += ["", "Block \(block.place)" + (block.isPassage ? "" : ", every live take blank: it is no passage"), ""]
            for take in block.takes {
                let words =
                    switch take.kind {
                    case .words: Self.quoted(take.text)
                    case .blank: "a blank take"
                    case .archived where Self.isBlank(take.text): "an archived blank take, not offered"
                    case .archived: "an archived take, not offered: \(Self.quoted(take.text))"
                    }
                lines.append("- \(take.ticked ? "ticked" : "unticked"): take \(take.place), \(words)"
                    + (take.isTheNotesOwn ? " (the note reads this one)" : ""))
            }
        }
        lines += ["", "## Readings", ""]
        for reading in readings {
            lines.append("- \(reading.ticked ? "ticked" : "unticked"): \(Self.quoted(reading.name)), "
                + (reading.isLens ? "a Lens" : "the note as it reads") + (reading.opens ? "; the file opens on it" : ""))
        }
        let out = blocks.filter(\.isPassage)
        lines += [
            "", "## In the file, as these ticks say", "",
            "- the title" + (title == nil ? ": none" : ""),
            "- " + [
                Self.counted(out.count, "passage"), Self.counted(out.reduce(0) { $0 + $1.ticked.count }, "take"),
                Self.counted(readings.count(where: \.ticked), "reading"),
            ].joined(separator: ", "),
        ]
        for (place, block) in out.enumerated() {
            if let frame = block.callout { lines.append("- " + Self.calloutLine(place + 1, frame)) }
        }
        for reading in readings where reading.ticked {
            lines.append("- \(Self.quoted(reading.name)) reads: " + reading.texts.map(Self.quoted).joined(separator: " · "))
        }
        lines += ["", "## Not in the file, as these ticks say", ""]
        for block in blocks {
            for take in block.takes where !take.ticked || !block.isPassage {
                lines.append("- block \(block.place), take \(take.place): "
                    + (Self.isBlank(take.text) ? "a blank take" : Self.quoted(take.text)))
            }
        }
        for reading in readings where !reading.ticked { lines.append("- the reading \(Self.quoted(reading.name))") }
        for kept in kept { lines.append("- \(kept.what): " + (kept.words.isEmpty ? "the note has none" : "\(kept.words.count)")) }
        lines.append("- every other note, the book, every date, every id of the library's")
        return lines.joined(separator: "\n") + "\n"
    }

    // MARK: - A file held against them

    struct Finding {
        let says: String
        let holds: Bool
    }

    /// Every item the ticks put in and every item they leave out, each looked
    /// for in the decoded file.
    func held(against data: Data, around: [String]) throws -> [Finding] {
        let page = try ReaderPage(data)
        let bytes = String(decoding: data, as: UTF8.self)
        var strings: [String] = [], fields: Set<String> = [], ids: [String] = []
        func walk(_ value: Any, _ field: String) {
            if let object = value as? [String: Any] {
                for (key, inside) in object {
                    if field == "picks" { ids.append(key) } else { fields.insert(key) }
                    walk(inside, field == "picks" ? "id" : key)
                }
            } else if let list = value as? [Any] {
                for inside in list { walk(inside, field) }
            } else if let text = value as? String {
                strings.append(text)
                if field == "id" || field == "opening" { ids.append(text) }
            }
        }
        walk(try JSONSerialization.jsonObject(with: data), "")

        let out = blocks.filter(\.isPassage)
        let published = out.flatMap(\.ticked).map(\.text)
        /// Looked for in every string of the decoded file, and in its bytes as
        /// they are and as JSON spells them. Words that are also one of the
        /// file's own field names stand in the bytes as that.
        func absent(_ words: String) -> Bool {
            guard !strings.contains(where: { $0.contains(words) }) else { return false }
            guard !fields.contains(words) else { return true }
            let spelled = (try? JSONEncoder().encode(words)).map { String(decoding: $0.dropFirst().dropLast(), as: UTF8.self) }
            return !bytes.contains(words) && !bytes.contains(spelled ?? words)
        }

        var findings: [Finding] = []
        func find(_ says: String, _ holds: Bool) { findings.append(Finding(says: says, holds: holds)) }

        // In.
        find(title.map { "the title \(Self.quoted($0)): found" } ?? "no title: the file has none", page.title == title)
        find("\(Self.counted(out.count, "passage")), one for each block that has words: found", page.passages.count == out.count)
        for (place, block) in out.enumerated() where place < page.passages.count {
            let passage = page.passages[place]
            for (index, take) in block.ticked.enumerated() {
                find(
                    "block \(block.place), take \(take.place), ticked, \(take.kind == .blank ? "the blank take" : Self.quoted(take.text)): "
                        + "found as take \(index + 1) of passage \(place + 1), word for word",
                    index < passage.takes.count && passage.takes[index].text.utf8.elementsEqual(take.text.utf8))
            }
            find(
                "passage \(place + 1) has \(Self.counted(block.ticked.count, "take")) and no more", passage.takes.count == block.ticked.count)
            if let frame = block.callout {
                // The frame as a browser decodes it: every part of the line,
                // and no other.
                let parts = ["kind": frame.kind, "color": frame.color, "emoji": frame.emoji].compactMapValues(\.self)
                find("\(Self.calloutLine(place + 1, frame)): found", passage.callout == parts)
            } else if passage.callout != nil {
                find("passage \(place + 1) has no callout", false)
            }
        }
        let ticked = readings.filter(\.ticked)
        find("\(Self.counted(ticked.count, "reading")): found", page.readings.map(\.name) == ticked.map(\.name))
        for reading in ticked {
            var reader = page
            let isThere = page.readings.contains { $0.name == reading.name }
            if isThere { try reader.go(to: reading.name) }
            find(
                "the reading \(Self.quoted(reading.name)), ticked: found, and it reads "
                    + reading.texts.map(Self.quoted).joined(separator: " · "),
                isThere && reader.reads == reading.texts)
            if reading.opens {
                find("the file opens on \(Self.quoted(reading.name)): it does", page.reads == reading.texts && page.named.contains(reading.name))
            }
        }

        // Out.
        for block in blocks {
            guard block.isPassage else {
                find("block \(block.place), every live take blank: it is no passage", true)
                continue
            }
            for take in block.takes where !take.ticked {
                let which = "block \(block.place), take \(take.place), \(take.kind == .archived ? "archived" : "unticked")"
                if Self.isBlank(take.text) {
                    // It has no words to search for, so its passage's takes are counted.
                    let place = out.firstIndex { $0.place == block.place } ?? 0
                    let expected = block.ticked.count { $0.kind == .blank }
                    find(
                        "\(which), a blank take: passage \(place + 1) holds no blank take of it",
                        place < page.passages.count && page.passages[place].takes.count { Self.isBlank($0.text) } == expected)
                } else if published.contains(where: { $0.contains(take.text) }) {
                    find("\(which), \(Self.quoted(take.text)): its words are also in a take that is ticked, and stand in the file as that take's", true)
                } else {
                    find("\(which), \(Self.quoted(take.text)): searched for, absent", absent(take.text))
                }
            }
        }
        for reading in readings where !reading.ticked {
            find(
                "the reading \(Self.quoted(reading.name)), unticked: no reading has that name",
                !page.readings.contains { $0.name == reading.name })
        }
        for kept in kept where !kept.words.isEmpty {
            let own = kept.words.filter { words in !published.contains { $0.contains(words) } && title?.contains(words) != true }
            let shared = kept.words.count - own.count
            find(
                "\(kept.what): \(kept.words.count), \(own.count) searched for, absent"
                    + (shared == 0 ? "" : "; \(shared) with the words of a ticked take or the title, which stand in the file as that"),
                own.allSatisfy(absent))
        }
        find("what is around the note, and what was deleted from it, \(around.count) names and texts: searched for, absent", around.allSatisfy(absent))
        find(
            "the file has no field but its own: " + fields.sorted().joined(separator: ", "),
            fields.isSubset(of: [
                "variorum", "kind", "title", "opening", "passages", "readings", "id", "takes", "text", "name", "picks",
                "callout", "color", "emoji",
            ]))
        find(
            "every id in it is one of its own, such as p1, p1a, r1",
            ids.allSatisfy { $0.wholeMatch(of: /p[0-9]+[a-z]*|r[0-9]+/) != nil })
        find(
            "nothing in it is shaped like a library's id or a date",
            bytes.firstMatch(of: /[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}|[0-9]{4}-[0-9]{2}-[0-9]{2}/) == nil)
        return findings
    }
}
