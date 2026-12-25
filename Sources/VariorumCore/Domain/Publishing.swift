import Foundation

/// **Publishing a note.** What a reader gets is a pure function of two values:
/// the note as `Queries.noteForPublishing` reads it, and the author's choices
/// about it. It reads no store and writes none.
///
/// The note comes from that read and no other. A working copy's own read gives a
/// block whose every take is archived a live one, and a live take is offered.
///
/// The road a sheet takes: `start(for:_:remembering:)` when it opens and
/// `edition(of:_:)` on every change. That one call is `publish(_:_:)` (its
/// notices are what to say before anything is saved), `VariorumFile.data(for:)`
/// for the bytes, `inventory(of:origin:from:)` over the piece decoded from those
/// bytes for the list of what is in the file and what is left out, and the page
/// that carries them.
///
/// The ids that value gives are what the choices name, and they are numbered at
/// each read. So choices belong to the one value they were made on: a note read
/// again needs its choices made again.
///
/// PROVISIONAL with the format (`notes/plans/vx-24/format-memo.md` §6).
public enum Publishing {
    /// What readers see the note's own reading called until the author gives it
    /// another name.
    public static let noteReadingName = "Original"

    /// Where a published reading comes from: the note as it reads, or a Lens.
    public enum Source: Hashable, Sendable {
        case note
        case lens(String)

        /// The Lens's id, nil for the note's own reading.
        var lens: String? {
            if case .lens(let id) = self { id } else { nil }
        }
    }

    /// What the author has ticked.
    public struct Choices: Equatable, Sendable {
        /// The name the note's own reading goes out under, its ends trimmed as
        /// a Lens's name is.
        public var noteReadingName: String
        public var readings: Set<Source>
        public var takes: Set<String>
        /// The reading the file opens on, one of the ticked ones.
        public var opening: Source

        public init(
            noteReadingName: String = Publishing.noteReadingName, readings: Set<Source>, takes: Set<String>,
            opening: Source = .note
        ) {
            self.noteReadingName = noteReadingName
            self.readings = readings
            self.takes = takes
            self.opening = opening
        }
    }

    /// **Everything unless unticked** (R-24-1): every live take that has words,
    /// every Lens, and the note's own reading, which opens. A blank take starts
    /// unticked, since a reader would meet an empty choice. An archived take is
    /// not offered.
    public static func defaults(for note: VariorumFile.Note) -> Choices {
        Choices(
            readings: Set(offeredReadings(of: note)),
            takes: Set(note.blocks.flatMap(offered).filter(hasWords).map(\.id)))
    }

    // MARK: - The act

    public struct Publication: Equatable, Sendable {
        public let file: VariorumFile.Published
        /// In note order, then reading by reading.
        public let notices: [Notice]
        public let origin: Origin
    }

    /// What of the note each part of a published piece is, in the file's order
    /// and by the note's ids. The ticks decide it and nothing in the file says
    /// it, so it is handed on beside the file and never written into one.
    public struct Origin: Equatable, Sendable {
        public struct Passage: Equatable, Sendable {
            public let block: String
            /// One for each take of the passage, in its order.
            public let takes: [String]
        }

        /// One for each passage.
        public let passages: [Passage]
        /// One for each reading. Two readings may go out under one name; these
        /// tell them apart.
        public let readings: [Source]
    }

    /// Something the published piece does that the ticks alone do not say. None
    /// of them stops the act.
    public enum Notice: Equatable, Sendable {
        /// No live take of the block has words, so the piece has no passage
        /// for it, whatever is ticked there.
        case blankBlock(block: String)
        /// The reading's own take on this block is not in the file, so there it
        /// reads another: `picked` is the take it names or follows in the note,
        /// `reads` the one it reads when published.
        case readsAnotherTake(reading: Source, block: String, picked: String, reads: String)
        /// The reading reads exactly as another ticked one does. It is
        /// published all the same, under its own name.
        case readsTheSame(reading: Source, as: Source)
    }

    /// Why nothing can be published from these choices.
    public enum Refusal: Error, Equatable, Sendable {
        /// Blocks whose every take is archived and which the note still shows
        /// words in. An archived take is not offered, and a passage the note
        /// shows is not left out unsaid, so the author brings a take of each
        /// back first (PROVISIONAL P-24-F-1). It comes before every refusal a
        /// tick can answer, for no tick answers this one.
        case everyTakeArchived(blocks: [String])
        /// Blocks that have words and no take ticked. Every block keeps one
        /// (PROVISIONAL P-24-2).
        case noTakeTicked(blocks: [String])
        case noReadingTicked
        /// The reading to open on is not ticked.
        case openingNotTicked
        /// The note's own reading is ticked and has no name a reader would see.
        case noteReadingWithoutName
        /// Ticked Lenses whose names have nothing in them a reader would see
        /// (`VariorumFile.Published.isBlank`), in note order. The app lets a
        /// Lens be named so, and a published file does not.
        case readingWithoutName(readings: [Source])
        /// No block of the note has any words.
        case nothingToPublish
        /// A tick on something the note does not offer: an archived take, a
        /// take or a Lens that is not there. The choices were made on another
        /// reading of the note.
        case notOffered(String)
    }

    /// The published piece the choices ask for, and what to say about it.
    ///
    /// Two rules fill the gaps an untick leaves. A passage opens on the note's
    /// own take, or on the first ticked one in fan order where that take is not
    /// published. A Lens whose take is not published reads what the passage
    /// opens on.
    public static func publish(
        _ note: VariorumFile.Note, _ choices: Choices
    ) throws(Refusal) -> Publication {
        try check(choices, against: note)
        var notices: [Notice] = []

        var passages: [Passage] = []
        var archived: [String] = [], bare: [String] = []
        for block in note.blocks {
            let live = offered(block)
            guard live.contains(where: hasWords) else {
                if live.isEmpty, let shown = block.shownTake, hasWords(shown) {
                    archived.append(block.id)
                } else {
                    notices.append(.blankBlock(block: block.id))
                }
                continue
            }
            let ticked = live.filter { choices.takes.contains($0.id) }
            guard let first = ticked.first else {
                bare.append(block.id)
                continue
            }
            let own = block.shownTake?.id
            passages.append(Passage(
                block: block, takes: ticked, own: own, opens: ticked.first { $0.id == own } ?? first))
        }
        guard archived.isEmpty else { throw .everyTakeArchived(blocks: archived) }
        guard bare.isEmpty else { throw .noTakeTicked(blocks: bare) }
        guard !passages.isEmpty else { throw .nothingToPublish }

        // Ids are counted over what is published, so nothing in the numbering
        // says that something was left out.
        let sources = offeredReadings(of: note).filter(choices.readings.contains)
        let noteReadingName = StoredText.stripped(choices.noteReadingName)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        var read: [(source: Source, takes: [String])] = []
        var readings: [VariorumFile.Published.Reading] = []
        for (index, source) in sources.enumerated() {
            let lens = note.lenses.first { $0.id == source.lens }
            var takes: [String] = []
            var picks: [String: String] = [:]
            for (place, passage) in passages.enumerated() {
                let picked = lens?.picks[passage.block.id] ?? passage.own
                let taken = passage.takes.firstIndex { $0.id == picked } ?? passage.openingIndex
                let reads = passage.takes[taken].id
                if let picked, picked != reads {
                    notices.append(.readsAnotherTake(
                        reading: source, block: passage.block.id, picked: picked, reads: reads))
                }
                takes.append(reads)
                if passage.takes.count > 1 { picks[passageID(place)] = takeID(place, taken) }
            }
            if let same = read.first(where: { $0.takes == takes }) {
                notices.append(.readsTheSame(reading: source, as: same.source))
            }
            read.append((source, takes))
            readings.append(VariorumFile.Published.Reading(
                id: readingID(index), name: lens?.name ?? noteReadingName, picks: picks))
        }

        return Publication(
            file: VariorumFile.Published(
                title: VariorumFile.Published.title(VariorumFile.name(note.title)),
                // `check` has it that the opening is one of the ticked readings.
                opening: readingID(sources.firstIndex(of: choices.opening) ?? 0),
                passages: passages.enumerated().map { place, passage in
                    VariorumFile.Published.Passage(
                        id: passageID(place), callout: frame(of: passage.block),
                        takes: passage.takes.enumerated().map {
                            VariorumFile.Published.Take(id: takeID(place, $0), text: $1.text)
                        })
                },
                readings: readings),
            notices: notices,
            origin: Origin(
                passages: passages.map { Origin.Passage(block: $0.block.id, takes: $0.takes.map(\.id)) },
                readings: sources))
    }

    /// A block that goes out, with its ticked takes in fan order.
    private struct Passage {
        let block: VariorumFile.Block
        let takes: [VariorumFile.Take]
        /// The take the note reads here, published or not.
        let own: String?
        /// The take the passage opens on.
        let opens: VariorumFile.Take

        var openingIndex: Int { takes.firstIndex { $0.id == opens.id } ?? 0 }
    }

    private static func check(_ choices: Choices, against note: VariorumFile.Note) throws(Refusal) {
        let takes = Set(note.blocks.flatMap(offered).map(\.id))
        if let stray = choices.takes.subtracting(takes).min() { throw .notOffered(stray) }
        let named = Set(choices.readings.union([choices.opening]).compactMap(\.lens))
        if let stray = named.subtracting(note.lenses.map(\.id)).min() { throw .notOffered(stray) }
        guard !choices.readings.isEmpty else { throw .noReadingTicked }
        guard choices.readings.contains(choices.opening) else { throw .openingNotTicked }
        if choices.readings.contains(.note), VariorumFile.Published.isBlank(choices.noteReadingName) {
            throw .noteReadingWithoutName
        }
        let nameless = note.lenses.filter {
            choices.readings.contains(.lens($0.id)) && VariorumFile.Published.isBlank($0.name)
        }
        guard nameless.isEmpty else { throw .readingWithoutName(readings: nameless.map { .lens($0.id) }) }
    }

    /// The frame that goes out with a block. One whose kind has nothing in it to
    /// see is no frame a published file may hold, and none the app draws, so it
    /// is left out (PROVISIONAL P-24-S-1, `notes/plans/vx-24-execution-plan.md` §6k).
    private static func frame(of block: VariorumFile.Block) -> BlockPresentation? {
        block.callout.flatMap { VariorumFile.Published.isBlank($0.kind) ? nil : $0 }
    }

    /// The readings a note offers: its own, then its Lenses in order.
    static func offeredReadings(of note: VariorumFile.Note) -> [Source] {
        [.note] + note.lenses.map { .lens($0.id) }
    }

    /// The takes a block offers a reader: the live ones, in fan order.
    static func offered(_ block: VariorumFile.Block) -> [VariorumFile.Take] {
        block.takes.filter { !$0.archived }
    }

    private static func hasWords(_ take: VariorumFile.Take) -> Bool { !StoredText.isBlank(take.text) }

    private static func passageID(_ place: Int) -> String { "p\(place + 1)" }
    private static func readingID(_ place: Int) -> String { "r\(place + 1)" }

    /// The passage's id with its takes counted in letters: `p1a` … `p1z`,
    /// `p1aa`. No take's id is ever a passage's.
    private static func takeID(_ passage: Int, _ take: Int) -> String {
        var letters = "", rest = take + 1
        while rest > 0 {
            letters = String(UnicodeScalar(UInt8(97 + (rest - 1) % 26))) + letters
            rest = (rest - 1) / 26
        }
        return passageID(passage) + letters
    }
}

// MARK: - What is in it and what is left out

extension Publishing {
    /// What a published piece holds of the note it was made from, and what of
    /// the note is not in it.
    public struct Inventory: Equatable, Sendable {
        public struct Passage: Equatable, Sendable {
            /// The passage's id in the file, and its block's in the working copy.
            public let passage: String
            public let block: String
            /// The callout frame that goes out with the passage, each part as
            /// the file has it. Nil where the file has none.
            public let callout: BlockPresentation?
            /// The block's live takes that are in the file and those that are
            /// not, by the working copy's ids, in fan order.
            public let takesIn: [String]
            public let takesOut: [String]
        }

        public let title: String?
        public let passages: [Passage]
        /// The readings' names, in the file's order.
        public let readings: [String]
        /// The blocks that are no passage, no live take of them having words.
        public let blankBlocks: [String]
        public let leftOut: LeftOut
    }

    /// What of the note is not in the file, by count. Each is counted over the
    /// blocks the note reads. What an earlier block or a saved Version holds is
    /// left out with it and counted as that block or that Version.
    public struct LeftOut: Equatable, Sendable {
        /// Takes with words that were unticked.
        public let takes: Int
        /// Blank takes of a passage.
        public let blankTakes: Int
        /// The note's own reading and its Lenses, less the ones in the file.
        public let readings: Int
        public let comments: Int
        public let commits: Int
        public let archivedTakes: Int
        public let archivedBlocks: Int
        public let leftBehindBlocks: Int
        public let versions: Int
        /// The note's tags and its blocks', each once.
        public let tags: Int
        public let blockNames: Int
        public let takeLabels: Int
        public let references: Int
        public let hasFloatingNotes: Bool
    }

    /// The list, made from the piece as it stands in the file (decode the bytes
    /// first), the origin the publishing act handed on, and the note that was
    /// published.
    ///
    /// The origin alone says which take of the note a published one is. No take
    /// is looked for by its words: of two that read the same, the one that was
    /// ticked is the one named. The file is then held against the note by it,
    /// so whatever is listed as in the file was found there, word for word.
    ///
    /// Nil where the three do not agree: the file has other passages, takes or
    /// readings than the origin says, or a take with other words; or the note
    /// is not the one published, having words where the origin names nothing,
    /// or not having what it names. The origin's ids are the note's at one read,
    /// as the choices' are, so the note has to be the value `publish` was given:
    /// one read again can agree by chance.
    public static func inventory(
        of file: VariorumFile.Published, origin: Origin, from note: VariorumFile.Note
    ) -> Inventory? {
        guard file.passages.count == origin.passages.count, file.readings.count == origin.readings.count,
              origin.readings == offeredReadings(of: note).filter(origin.readings.contains)
        else { return nil }
        var passages: [Inventory.Passage] = []
        var blankBlocks: [String] = []
        var left: [VariorumFile.Take] = []
        var rest = Array(zip(file.passages, origin.passages))[...]
        for block in note.blocks {
            let live = offered(block)
            guard let (passage, source) = rest.first, source.block == block.id else {
                if live.contains(where: hasWords) { return nil }
                blankBlocks.append(block.id)
                continue
            }
            rest.removeFirst()
            let named = Set(source.takes)
            let takesIn = live.filter { named.contains($0.id) }, takesOut = live.filter { !named.contains($0.id) }
            guard takesIn.map(\.id) == source.takes, passage.takes.count == takesIn.count,
                  zip(passage.takes, takesIn).allSatisfy({ $0.text.utf8.elementsEqual($1.text.utf8) })
            else { return nil }
            left += takesOut
            passages.append(Inventory.Passage(
                passage: passage.id, block: block.id, callout: passage.callout, takesIn: takesIn.map(\.id),
                takesOut: takesOut.map(\.id)))
        }
        guard rest.isEmpty else { return nil }

        let everyTake = note.blocks.flatMap(\.takes)
        return Inventory(
            title: file.title, passages: passages, readings: file.readings.map(\.name), blankBlocks: blankBlocks,
            leftOut: LeftOut(
                takes: left.count(where: hasWords), blankTakes: left.count { !hasWords($0) },
                readings: note.lenses.count + 1 - file.readings.count,
                comments: note.blocks.reduce(0) { $0 + $1.comments.count },
                commits: everyTake.reduce(0) { $0 + $1.commits.count },
                archivedTakes: everyTake.count(where: \.archived),
                archivedBlocks: note.archivedBlocks.count, leftBehindBlocks: note.leftBehindBlocks.count,
                versions: note.versions.count,
                tags: Set(note.tagPaths + note.blocks.flatMap(\.tagPaths)).count,
                blockNames: note.blocks.count { $0.name != nil },
                takeLabels: everyTake.count { $0.label != nil },
                references: note.references.count, hasFloatingNotes: note.floatingNotes != nil))
    }
}
