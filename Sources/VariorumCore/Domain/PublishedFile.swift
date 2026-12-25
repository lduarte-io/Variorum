import Foundation

// The published kind of a Variorum file: its value, its check, its JSON, and
// what it becomes when Variorum imports it. What goes into one is the author's
// (`Domain/Publishing.swift`).
//
// The browser reader and this check refuse the same files. The lines both are
// built to are `notes/plans/vx-24/agreed-with-the-reader.md` §2 and §3, so a
// change to what is refused here is a change to that file first.
extension VariorumFile {
    /// **A published file**: the takes the author left in and the readings she
    /// named, and nothing else of the note.
    ///
    /// Nothing in it falls back to anything. Every reading names its take for
    /// every passage that has more than one, so no later change to the note can
    /// move a published reading.
    public struct Published: Equatable, Sendable {
        /// Nil when the note was never named. A blank one (`isBlank`) reads as
        /// none and is never written.
        public var title: String?
        /// The reading the file opens on, by its id.
        public var opening: String
        /// In note order.
        public var passages: [Passage]
        /// Never empty.
        public var readings: [Reading]

        public init(title: String? = nil, opening: String, passages: [Passage], readings: [Reading]) {
            self.title = title
            self.opening = opening
            self.passages = passages
            self.readings = readings
        }

        /// One place in the piece, with everything a reader can choose for it.
        public struct Passage: Equatable, Sendable {
            public var id: String
            public var callout: BlockPresentation?
            /// Never empty. A take no reading picks is here like any other.
            public var takes: [Take]

            public init(id: String, callout: BlockPresentation? = nil, takes: [Take]) {
                self.id = id
                self.callout = callout
                self.takes = takes
            }
        }

        public struct Take: Equatable, Sendable {
            public var id: String
            /// The stored text, verbatim. An empty one was published on
            /// purpose: the passage is left out where it is chosen.
            public var text: String

            public init(id: String, text: String) {
                self.id = id
                self.text = text
            }
        }

        /// A named way through the piece.
        public struct Reading: Equatable, Sendable {
            public var id: String
            public var name: String
            /// Passage id to take id. A passage with one take needs none.
            public var picks: [String: String]

            public init(id: String, name: String, picks: [String: String]) {
                self.id = id
                self.name = name
                self.picks = picks
            }
        }

        /// **Blank in a published file**: nothing in it a reader would see. It
        /// is every character with Unicode's White_Space property and six more,
        /// wherever they stand, and it is no trim: a name with a letter in it
        /// is kept as it is written.
        ///
        /// It is the format's own rule for a title, a reading's name and a
        /// callout's kind, the same one the browser reader has
        /// (`notes/plans/vx-24/agreed-with-the-reader.md` §8, S-3). Whether a
        /// take holds words is the app's to say (`StoredText.isBlank`).
        static func isBlank(_ text: String) -> Bool {
            text.unicodeScalars.allSatisfy { scalar in
                switch scalar {
                case "\u{0}", "\u{200B}", "\u{200C}", "\u{200D}", "\u{2060}", "\u{FEFF}": true
                default: scalar.properties.isWhitespace
                }
            }
        }

        /// A title as a published file has it: as it is, and nil for a blank one.
        static func title(_ raw: String?) -> String? { raw.flatMap { isBlank($0) ? nil : $0 } }

        /// What a reading reads: one take for each passage, in order. In a
        /// checked file it is whole.
        public func takes(in reading: Reading) -> [Take] {
            passages.compactMap { passage in
                passage.takes.count == 1
                    ? passage.takes[0] : passage.takes.first { $0.id == reading.picks[passage.id] }
            }
        }
    }

    /// A published file's bytes. It checks the value first, so no file is ever
    /// written that `published(from:)` refuses.
    public static func data(for file: Published) throws -> Data {
        try file.validate()
        return try encoded(PublishedFile(file: file))
    }

    /// The published piece in a file's bytes, checked whole.
    public static func published(from data: Data) throws(Failure) -> Published {
        try published(in: data, try VariorumFileScan(data))
    }

    /// The piece in a file whose text is scanned. The decoder keeps one of two
    /// picks for one passage and passes over a field it does not know, so what
    /// the scan found there is asked before the piece is.
    static func published(in data: Data, _ scan: VariorumFileScan) throws(Failure) -> Published {
        let file = try decoded(PublishedFile.self, from: data).file
        if let fault = scan.publishedFault { throw fault }
        try file.validate()
        return file
    }

    /// **The belt**: the fields only a working copy has. A file that says it is
    /// published and carries one is refused, so comments or history cannot be
    /// read out of a file that was meant for readers. It is held against field
    /// names at the four places one can stand (the file, a passage, a take, a
    /// reading) and never against ids: a passage may be called `default`.
    ///
    /// Each name is the one a working copy's JSON spells, which is not always
    /// the model's (`tags`, never `tagPaths`): a name no file carries refuses
    /// nothing. `label`, `name` and `date` are left off on purpose
    /// (`notes/plans/vx-24/agreed-with-the-reader.md` §3).
    static let workingCopyFields: Set<String> = [
        "blocks", "archivedBlocks", "leftBehindBlocks", "lineage", "lenses", "versions", "references",
        "comments", "commits", "floatingNotes", "tags", "profile", "segmentation", "wordTarget",
        "sealed", "locked", "archived", "parent", "chosen", "default",
    ]
}

// MARK: - The check

extension VariorumFile.Published {
    /// Everything a published file must hold: one meaning per id, a take in
    /// every passage, at least one reading, a name on each that a reader can
    /// see, every pick naming a take of its own passage, a pick wherever there
    /// is a choice, and an opening that is one of the readings. No string of it
    /// holds U+0000.
    public func validate() throws(VariorumFile.Failure) {
        try refuseNullCharacters()
        var ids: Set<String> = []
        func claim(_ id: String) throws(VariorumFile.Failure) {
            guard ids.insert(id).inserted else { throw .duplicateID(id) }
        }
        for (index, passage) in passages.enumerated() {
            try claim(passage.id)
            for take in passage.takes { try claim(take.id) }
            if passage.takes.isEmpty { throw .passageWithoutTake(passage: passage.id) }
            if let callout = passage.callout, Self.isBlank(callout.kind) {
                throw .malformed(at: "passages[\(index)].callout.kind")
            }
        }
        if readings.isEmpty { throw .noReading }
        for (index, reading) in readings.enumerated() {
            try claim(reading.id)
            if Self.isBlank(reading.name) { throw .malformed(at: "readings[\(index)].name") }
        }

        // Every pointer, now that every id is known.
        let takesByPassage = Dictionary(
            uniqueKeysWithValues: passages.map { ($0.id, Set($0.takes.map(\.id))) })
        for reading in readings {
            for (passage, take) in reading.picks.sorted(by: { $0.key < $1.key })
            where takesByPassage[passage]?.contains(take) != true {
                throw .pickNotInFile(reading: reading.id, passage: passage, take: take)
            }
            for passage in passages where passage.takes.count > 1 && reading.picks[passage.id] == nil {
                throw .readingWithoutPick(reading: reading.id, passage: passage.id)
            }
        }
        guard readings.contains(where: { $0.id == opening }) else { throw .openingNotInFile(opening) }
    }

    private func refuseNullCharacters() throws(VariorumFile.Failure) {
        func check(_ texts: String?..., at place: String) throws(VariorumFile.Failure) {
            for case let text? in texts where StoredText.containsNull(text) { throw .nullCharacter(at: place) }
        }
        try check(title, at: "title")
        try check(opening, at: "opening")
        for (index, passage) in passages.enumerated() {
            let at = "passages[\(index)]"
            try check(passage.id, at: "\(at).id")
            try check(passage.callout?.kind, at: "\(at).callout.kind")
            try check(passage.callout?.color, at: "\(at).callout.color")
            try check(passage.callout?.emoji, at: "\(at).callout.emoji")
            for (place, take) in passage.takes.enumerated() {
                try check(take.id, at: "\(at).takes[\(place)].id")
                try check(take.text, at: "\(at).takes[\(place)].text")
            }
        }
        for (index, reading) in readings.enumerated() {
            try check(reading.id, at: "readings[\(index)].id")
            try check(reading.name, at: "readings[\(index)].name")
            for (passage, take) in reading.picks { try check(passage, take, at: "readings[\(index)].picks") }
        }
    }
}

// MARK: - What it becomes in a library

extension VariorumFile.Published {
    /// **The published piece as an ordinary note**, in the value the working
    /// copy's import lands: its passages as blocks, its takes as takes, the
    /// opening reading as what the note reads, and every other reading as a
    /// Lens that picks only where it differs from the opening one.
    ///
    /// A published file holds no dates, so each Lens is `made` when the caller
    /// says. Nothing else is supplied: no tag, no comment, no history.
    public func workingCopy(made: Date) throws(VariorumFile.Failure) -> VariorumFile.Note {
        try validate()
        guard let first = readings.first(where: { $0.id == opening }) else { throw .openingNotInFile(opening) }
        let shown = takes(in: first)
        return VariorumFile.Note(
            title: Self.title(title),
            blocks: zip(passages, shown).map { passage, shown in
                VariorumFile.Block(
                    id: passage.id, callout: passage.callout, chosenTake: shown.id, defaultTake: shown.id,
                    takes: passage.takes.map { VariorumFile.Take(id: $0.id, text: $0.text) })
            },
            lenses: readings.filter { $0.id != opening }.map { reading in
                var picks: [String: String] = [:]
                for ((passage, shown), take) in zip(zip(passages, shown), takes(in: reading)) where take.id != shown.id {
                    picks[passage.id] = take.id
                }
                return VariorumFile.Lens(
                    // The store keeps a Lens's name trimmed (`Operations.createLens`).
                    id: reading.id, name: reading.name.trimmingCharacters(in: .whitespacesAndNewlines),
                    made: made, picks: picks)
            })
    }
}

// MARK: - The JSON

/// The header and the piece's own fields, side by side in one object.
private struct PublishedFile: Codable {
    var file: VariorumFile.Published

    init(file: VariorumFile.Published) { self.file = file }

    init(from decoder: any Decoder) throws {
        _ = try VariorumFile.Header(from: decoder, only: .published)
        file = try VariorumFile.Published(from: decoder)
    }

    func encode(to encoder: any Encoder) throws {
        try VariorumFile.Header(kind: .published).encode(to: encoder)
        try file.encode(to: encoder)
    }
}

// A field neither side knows is passed over; one of a working copy's is
// refused. A known field that is there is of its type: `null` is not a string
// that is absent.

extension VariorumFile.Published: Codable {
    private enum CodingKeys: String, CodingKey { case title, opening, passages, readings }

    public init(from decoder: any Decoder) throws {
        try decoder.refuseWorkingCopyFields()
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            title: Self.title(try fields.ifThere(String.self, .title)),
            opening: try fields.decode(String.self, forKey: .opening),
            passages: try fields.decode([Passage].self, forKey: .passages),
            readings: try fields.decode([Reading].self, forKey: .readings))
    }

    public func encode(to encoder: any Encoder) throws {
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.encodeIfPresent(Self.title(title), forKey: .title)
        try fields.encode(opening, forKey: .opening)
        try fields.encode(passages, forKey: .passages)
        try fields.encode(readings, forKey: .readings)
    }
}

extension VariorumFile.Published.Passage: Codable {
    private enum CodingKeys: String, CodingKey { case id, callout, takes }
    private enum CalloutKeys: String, CodingKey { case kind, color, emoji }

    public init(from decoder: any Decoder) throws {
        try decoder.refuseWorkingCopyFields()
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        let id = try fields.decode(String.self, forKey: .id)
        var callout: BlockPresentation?
        if fields.contains(.callout) {
            let frame = try fields.nestedContainer(keyedBy: CalloutKeys.self, forKey: .callout)
            callout = BlockPresentation(
                kind: try frame.decode(String.self, forKey: .kind), color: try frame.ifThere(String.self, .color),
                emoji: try frame.ifThere(String.self, .emoji))
        }
        self.init(
            id: id, callout: callout,
            takes: try fields.decode([VariorumFile.Published.Take].self, forKey: .takes))
    }

    public func encode(to encoder: any Encoder) throws {
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.encode(id, forKey: .id)
        if let callout {
            var frame = fields.nestedContainer(keyedBy: CalloutKeys.self, forKey: .callout)
            try frame.encode(callout.kind, forKey: .kind)
            try frame.encodeIfPresent(callout.color, forKey: .color)
            try frame.encodeIfPresent(callout.emoji, forKey: .emoji)
        }
        try fields.encode(takes, forKey: .takes)
    }
}

extension VariorumFile.Published.Take: Codable {
    private enum CodingKeys: String, CodingKey { case id, text }

    public init(from decoder: any Decoder) throws {
        try decoder.refuseWorkingCopyFields()
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try fields.decode(String.self, forKey: .id), text: try fields.decode(String.self, forKey: .text))
    }
}

extension VariorumFile.Published.Reading: Codable {
    private enum CodingKeys: String, CodingKey { case id, name, picks }

    public init(from decoder: any Decoder) throws {
        try decoder.refuseWorkingCopyFields()
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try fields.decode(String.self, forKey: .id), name: try fields.decode(String.self, forKey: .name),
            picks: try fields.decode([String: String].self, forKey: .picks))
    }
}

/// Whatever a file calls a field.
private struct FieldName: CodingKey {
    let stringValue: String
    var intValue: Int? { nil }

    init(_ name: String) { stringValue = name }
    init?(stringValue: String) { self.init(stringValue) }
    init?(intValue: Int) { nil }
}

extension Decoder {
    /// The belt, at the object this decoder stands on.
    fileprivate func refuseWorkingCopyFields() throws {
        let names = try container(keyedBy: FieldName.self).allKeys.map(\.stringValue)
        if let field = names.filter(VariorumFile.workingCopyFields.contains).min() {
            throw VariorumFile.Failure.workingCopyField(
                at: VariorumFile.Failure.place(codingPath + [FieldName(field)]))
        }
    }
}

extension KeyedDecodingContainer {
    /// A field that may be absent and, when it is there, is of its type.
    fileprivate func ifThere<Value: Decodable>(_ type: Value.Type, _ key: Key) throws -> Value? {
        contains(key) ? try decode(type, forKey: key) : nil
    }
}
