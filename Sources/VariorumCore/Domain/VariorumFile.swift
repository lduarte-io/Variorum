import Foundation

/// **The Variorum file**: a note as one JSON document that another library can
/// open. This is the full-fidelity form; `VariorumDocument` is the light text
/// form a person can type, and the two share nothing.
///
/// PROVISIONAL: every name, field and spelling here may still change
/// (`notes/plans/vx-24/format-memo.md`).
///
/// Three rules hold the format together:
/// - **Ids are the file's own.** `b1`, `t1`, `c1`, `m1`, `l1`, numbered in
///   document order over what is in the file. A library's row ids never
///   appear, so nothing in a file leads back to the library it came from, and
///   opening one file twice gives two independent notes.
/// - **Text is the stored text, verbatim.** A blank take is present with an
///   empty text; a take that is not in the file is absent. The two differ.
/// - **The same note gives the same bytes** (`data(for:)`).
///
/// `decode` checks the whole file and answers a whole note or a `Failure`
/// naming what it found, never part of a note.
public enum VariorumFile {
    /// The `variorum` number this build writes, and the only one it reads.
    public static let version = 1

    /// The `kind` field. Only a working copy is written or read so far.
    public enum Kind: String, Equatable, Sendable {
        case working, published
    }

    /// The writer's two choices about a working copy. Everything else about a
    /// note always travels.
    public struct Contents: Equatable, Sendable {
        /// Block comments, and the note's floating notes.
        public var comments: Bool
        /// Commits, and archived takes.
        public var history: Bool

        public init(comments: Bool = true, history: Bool = true) {
            self.comments = comments
            self.history = history
        }

        public static let everything = Contents()
    }

    // MARK: - The model

    public struct Note: Equatable, Sendable {
        /// Nil when the note was never named.
        public var title: String?
        public var tagPaths: [String]
        /// "yyyy-MM-dd". An untitled, undated note carries the day it is named
        /// for, so the file needs no creation stamp (`DuplicateDay`).
        public var entryDate: String?
        public var profile: Profile?
        public var segmentation: Segmentation?
        public var wordTarget: Int?
        public var sealed: Bool
        public var floatingNotes: String?
        public var blocks: [Block]
        public var lenses: [Lens]

        public init(
            title: String? = nil, tagPaths: [String] = [], entryDate: String? = nil,
            profile: Profile? = nil, segmentation: Segmentation? = nil, wordTarget: Int? = nil,
            sealed: Bool = false, floatingNotes: String? = nil, blocks: [Block] = [], lenses: [Lens] = []
        ) {
            self.title = title
            self.tagPaths = tagPaths
            self.entryDate = entryDate
            self.profile = profile
            self.segmentation = segmentation
            self.wordTarget = wordTarget
            self.sealed = sealed
            self.floatingNotes = floatingNotes
            self.blocks = blocks
            self.lenses = lenses
        }
    }

    public struct Block: Equatable, Sendable {
        public var id: String
        public var name: String?
        public var callout: BlockPresentation?
        public var tagPaths: [String]
        /// The take the note names for this block. Nil when it names none that
        /// is in the file; the block then reads its default.
        public var chosenTake: String?
        public var defaultTake: String
        /// In fan order, archived takes in their places among the others.
        public var takes: [Take]
        public var comments: [Comment]

        public init(
            id: String, name: String? = nil, callout: BlockPresentation? = nil, tagPaths: [String] = [],
            chosenTake: String?, defaultTake: String, takes: [Take], comments: [Comment] = []
        ) {
            self.id = id
            self.name = name
            self.callout = callout
            self.tagPaths = tagPaths
            self.chosenTake = chosenTake
            self.defaultTake = defaultTake
            self.takes = takes
            self.comments = comments
        }

        /// The take the note reads here: the chosen one while it is active,
        /// else the default (the app's read-time rule, AppSpec §7).
        public var shownTake: Take? {
            takes.first { $0.id == chosenTake && !$0.archived } ?? takes.first { $0.id == defaultTake }
        }
    }

    public struct Take: Equatable, Sendable {
        public var id: String
        public var text: String
        public var label: String?
        public var locked: Bool
        public var archived: Bool
        /// The take of the same block this one was branched from.
        public var parent: String?
        /// Oldest first.
        public var commits: [Commit]

        public init(
            id: String, text: String, label: String? = nil, locked: Bool = false, archived: Bool = false,
            parent: String? = nil, commits: [Commit] = []
        ) {
            self.id = id
            self.text = text
            self.label = label
            self.locked = locked
            self.archived = archived
            self.parent = parent
            self.commits = commits
        }
    }

    public struct Commit: Equatable, Sendable {
        public var id: String
        public var text: String
        public var kind: CommitKind
        public var name: String?
        public var made: Date

        public init(id: String, text: String, kind: CommitKind, name: String? = nil, made: Date) {
            self.id = id
            self.text = text
            self.kind = kind
            self.name = name
            self.made = made
        }
    }

    public struct Comment: Equatable, Sendable {
        public var id: String
        public var text: String
        public var written: Date
        /// Nil when it was never edited.
        public var edited: Date?

        public init(id: String, text: String, written: Date, edited: Date? = nil) {
            self.id = id
            self.text = text
            self.written = written
            self.edited = edited
        }
    }

    public struct Lens: Equatable, Sendable {
        public var id: String
        public var name: String
        public var made: Date
        /// Block id to take id, sparse: a block that is absent follows the
        /// note's own choice.
        public var picks: [String: String]

        public init(id: String, name: String, made: Date, picks: [String: String] = [:]) {
            self.id = id
            self.name = name
            self.made = made
            self.picks = picks
        }
    }

    // MARK: - Refusals

    /// Why a file is refused, naming what was found.
    public enum Failure: Error, Equatable, Sendable {
        /// The bytes are not JSON.
        case notJSON
        /// JSON with no `variorum` number.
        case notAVariorumFile
        case unsupportedVersion(Int)
        case unsupportedKind(String)
        /// A field that is missing, of the wrong type, or holding a value the
        /// app has no place for: `blocks[2].takes[0].text`.
        case malformed(at: String)
        case duplicateID(String)
        /// Every live block has a live take (I10).
        case blockWithoutActiveTake(block: String)
        case chosenTakeNotInBlock(block: String, take: String)
        case defaultTakeNotInBlock(block: String, take: String)
        case parentTakeNotInBlock(take: String, parent: String)
        /// The take descends from itself.
        case takeIsItsOwnAncestor(take: String)
        case lensPickNotInFile(lens: String, block: String, take: String)
    }

    // MARK: - Bytes

    /// A working copy's bytes. It checks the note first, so no file is ever
    /// written that `workingCopy(from:)` refuses.
    public static func data(for note: Note) throws -> Data {
        try note.validate()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(WorkingCopy(note: note))
    }

    /// The note in a working copy's bytes, checked whole.
    public static func workingCopy(from data: Data) throws(Failure) -> Note {
        let note: Note
        do {
            note = try JSONDecoder().decode(WorkingCopy.self, from: data).note
        } catch let failure as Failure {
            throw failure
        } catch let error as DecodingError {
            throw Failure(error)
        } catch {
            throw .notJSON
        }
        try note.validate()
        return note
    }

    /// A name as the file and the store both keep it: verbatim, and nil when
    /// nothing but spaces is left.
    static func name(_ raw: String?) -> String? {
        guard let raw, !StoredText.isBlank(raw) else { return nil }
        return StoredText.stripped(raw)
    }
}

// MARK: - The check

extension VariorumFile.Note {
    /// Everything a file must hold before any of it is used: one meaning per
    /// id, a live take in every block, every relationship naming something in
    /// the file, and no value an operation would refuse.
    public func validate() throws(VariorumFile.Failure) {
        if let entryDate, !JournalDay.isValid(entryDate) { throw .malformed(at: "date") }
        if let wordTarget, wordTarget <= 0 { throw .malformed(at: "wordTarget") }

        var ids: Set<String> = []
        func claim(_ id: String) throws(VariorumFile.Failure) {
            guard ids.insert(id).inserted else { throw .duplicateID(id) }
        }
        for (index, block) in blocks.enumerated() {
            try claim(block.id)
            for take in block.takes {
                try claim(take.id)
                for commit in take.commits { try claim(commit.id) }
            }
            for (place, comment) in block.comments.enumerated() {
                try claim(comment.id)
                if StoredText.isBlank(comment.text) {
                    throw .malformed(at: "blocks[\(index)].comments[\(place)].text")
                }
            }
            if let callout = block.callout, StoredText.isBlank(callout.kind) {
                throw .malformed(at: "blocks[\(index)].callout.kind")
            }
            try block.validateTakes()
        }

        let takesByBlock = Dictionary(uniqueKeysWithValues: blocks.map { ($0.id, Set($0.takes.map(\.id))) })
        for (index, lens) in lenses.enumerated() {
            try claim(lens.id)
            if StoredText.isBlank(lens.name) { throw .malformed(at: "lenses[\(index)].name") }
            for (block, take) in lens.picks.sorted(by: { $0.key < $1.key })
            where takesByBlock[block]?.contains(take) != true {
                throw .lensPickNotInFile(lens: lens.id, block: block, take: take)
            }
        }
    }
}

extension VariorumFile.Block {
    fileprivate func validateTakes() throws(VariorumFile.Failure) {
        guard takes.contains(where: { !$0.archived }) else { throw .blockWithoutActiveTake(block: id) }
        let own = Set(takes.map(\.id))
        if let chosenTake, !own.contains(chosenTake) {
            throw .chosenTakeNotInBlock(block: id, take: chosenTake)
        }
        guard own.contains(defaultTake) else { throw .defaultTakeNotInBlock(block: id, take: defaultTake) }

        var parents: [String: String] = [:]
        for take in takes {
            guard let parent = take.parent else { continue }
            guard own.contains(parent) else { throw .parentTakeNotInBlock(take: take.id, parent: parent) }
            parents[take.id] = parent
        }
        // Each take is walked once: a walk stops at a take an earlier one
        // already followed to its root.
        var rooted: Set<String> = []
        for take in takes {
            var walk: Set<String> = []
            var next: String? = take.id
            while let step = next, !rooted.contains(step) {
                guard walk.insert(step).inserted else { throw .takeIsItsOwnAncestor(take: step) }
                next = parents[step]
            }
            rooted.formUnion(walk)
        }
    }
}

// MARK: - The JSON

/// The header and the note's own fields, side by side in one object.
private struct WorkingCopy: Codable {
    var note: VariorumFile.Note

    init(note: VariorumFile.Note) { self.note = note }

    private enum HeaderKeys: String, CodingKey { case variorum, kind }

    init(from decoder: any Decoder) throws {
        let header = try decoder.container(keyedBy: HeaderKeys.self)
        guard header.contains(.variorum) else { throw VariorumFile.Failure.notAVariorumFile }
        let version = try header.decode(Int.self, forKey: .variorum)
        guard version == VariorumFile.version else { throw VariorumFile.Failure.unsupportedVersion(version) }
        let kind = try header.decode(String.self, forKey: .kind)
        guard kind == VariorumFile.Kind.working.rawValue else { throw VariorumFile.Failure.unsupportedKind(kind) }
        note = try VariorumFile.Note(from: decoder)
    }

    func encode(to encoder: any Encoder) throws {
        var header = encoder.container(keyedBy: HeaderKeys.self)
        try header.encode(VariorumFile.version, forKey: .variorum)
        try header.encode(VariorumFile.Kind.working.rawValue, forKey: .kind)
        try note.encode(to: encoder)
    }
}

// A field that says nothing (no name, not locked, no comments) is left out of
// the file, so what is written is what is there. A field a reader does not know
// is passed over.

extension VariorumFile.Note: Codable {
    private enum CodingKeys: String, CodingKey {
        case title, tags, date, profile, segmentation, wordTarget, sealed, floatingNotes, blocks, lenses
    }

    public init(from decoder: any Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            title: try fields.decodeIfPresent(String.self, forKey: .title),
            tagPaths: try fields.list(.tags),
            entryDate: try fields.decodeIfPresent(String.self, forKey: .date),
            profile: try fields.decodeIfPresent(Profile.self, forKey: .profile),
            segmentation: try fields.decodeIfPresent(Segmentation.self, forKey: .segmentation),
            wordTarget: try fields.decodeIfPresent(Int.self, forKey: .wordTarget),
            sealed: try fields.flag(.sealed),
            floatingNotes: try fields.decodeIfPresent(String.self, forKey: .floatingNotes),
            blocks: try fields.decode([VariorumFile.Block].self, forKey: .blocks),
            lenses: try fields.list(.lenses))
    }

    public func encode(to encoder: any Encoder) throws {
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.encodeIfPresent(title, forKey: .title)
        try fields.write(tagPaths, .tags)
        try fields.encodeIfPresent(entryDate, forKey: .date)
        try fields.encodeIfPresent(profile, forKey: .profile)
        try fields.encodeIfPresent(segmentation, forKey: .segmentation)
        try fields.encodeIfPresent(wordTarget, forKey: .wordTarget)
        try fields.write(sealed, .sealed)
        try fields.encodeIfPresent(floatingNotes, forKey: .floatingNotes)
        try fields.encode(blocks, forKey: .blocks)
        try fields.write(lenses, .lenses)
    }
}

extension VariorumFile.Block: Codable {
    private enum CodingKeys: String, CodingKey {
        case id, name, callout, tags, takes, comments
        case chosenTake = "chosen"
        case defaultTake = "default"
    }

    public init(from decoder: any Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try fields.decode(String.self, forKey: .id),
            name: try fields.decodeIfPresent(String.self, forKey: .name),
            callout: try fields.decodeIfPresent(BlockPresentation.self, forKey: .callout),
            tagPaths: try fields.list(.tags),
            chosenTake: try fields.decodeIfPresent(String.self, forKey: .chosenTake),
            defaultTake: try fields.decode(String.self, forKey: .defaultTake),
            takes: try fields.decode([VariorumFile.Take].self, forKey: .takes),
            comments: try fields.list(.comments))
    }

    public func encode(to encoder: any Encoder) throws {
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.encode(id, forKey: .id)
        try fields.encodeIfPresent(name, forKey: .name)
        try fields.encodeIfPresent(callout, forKey: .callout)
        try fields.write(tagPaths, .tags)
        try fields.encodeIfPresent(chosenTake, forKey: .chosenTake)
        try fields.encode(defaultTake, forKey: .defaultTake)
        try fields.encode(takes, forKey: .takes)
        try fields.write(comments, .comments)
    }
}

extension VariorumFile.Take: Codable {
    private enum CodingKeys: String, CodingKey {
        case id, text, label, locked, archived, parent, commits
    }

    public init(from decoder: any Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try fields.decode(String.self, forKey: .id),
            text: try fields.decode(String.self, forKey: .text),
            label: try fields.decodeIfPresent(String.self, forKey: .label),
            locked: try fields.flag(.locked),
            archived: try fields.flag(.archived),
            parent: try fields.decodeIfPresent(String.self, forKey: .parent),
            commits: try fields.list(.commits))
    }

    public func encode(to encoder: any Encoder) throws {
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.encode(id, forKey: .id)
        try fields.encode(text, forKey: .text)
        try fields.encodeIfPresent(label, forKey: .label)
        try fields.write(locked, .locked)
        try fields.write(archived, .archived)
        try fields.encodeIfPresent(parent, forKey: .parent)
        try fields.write(commits, .commits)
    }
}

extension VariorumFile.Commit: Codable {
    private enum CodingKeys: String, CodingKey { case id, text, kind, name, made }

    public init(from decoder: any Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try fields.decode(String.self, forKey: .id),
            text: try fields.decode(String.self, forKey: .text),
            kind: try fields.decode(CommitKind.self, forKey: .kind),
            name: try fields.decodeIfPresent(String.self, forKey: .name),
            made: try fields.stamp(.made))
    }

    public func encode(to encoder: any Encoder) throws {
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.encode(id, forKey: .id)
        try fields.encode(text, forKey: .text)
        try fields.encode(kind, forKey: .kind)
        try fields.encodeIfPresent(name, forKey: .name)
        try fields.write(made, .made)
    }
}

extension VariorumFile.Comment: Codable {
    private enum CodingKeys: String, CodingKey { case id, text, written, edited }

    public init(from decoder: any Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try fields.decode(String.self, forKey: .id),
            text: try fields.decode(String.self, forKey: .text),
            written: try fields.stamp(.written),
            edited: try fields.decodeIfPresent(String.self, forKey: .edited).map { _ in try fields.stamp(.edited) })
    }

    public func encode(to encoder: any Encoder) throws {
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.encode(id, forKey: .id)
        try fields.encode(text, forKey: .text)
        try fields.write(written, .written)
        if let edited { try fields.write(edited, .edited) }
    }
}

extension VariorumFile.Lens: Codable {
    private enum CodingKeys: String, CodingKey { case id, name, made, picks }

    public init(from decoder: any Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try fields.decode(String.self, forKey: .id),
            name: try fields.decode(String.self, forKey: .name),
            made: try fields.stamp(.made),
            picks: try fields.decodeIfPresent([String: String].self, forKey: .picks) ?? [:])
    }

    public func encode(to encoder: any Encoder) throws {
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.encode(id, forKey: .id)
        try fields.encode(name, forKey: .name)
        try fields.write(made, .made)
        if !picks.isEmpty { try fields.encode(picks, forKey: .picks) }
    }
}

extension KeyedDecodingContainer {
    fileprivate func flag(_ key: Key) throws -> Bool {
        try decodeIfPresent(Bool.self, forKey: key) ?? false
    }

    fileprivate func list<Element: Decodable>(_ key: Key) throws -> [Element] {
        try decodeIfPresent([Element].self, forKey: key) ?? []
    }

    /// A date in the store's own spelling, so it reads back to the millisecond.
    fileprivate func stamp(_ key: Key) throws -> Date {
        let text = try decode(String.self, forKey: key)
        guard let date = DateFormatter.variorumISO8601.date(from: text) else {
            throw DecodingError.dataCorruptedError(
                forKey: key, in: self, debugDescription: "not a date: \(text)")
        }
        return date
    }
}

extension KeyedEncodingContainer {
    fileprivate mutating func write(_ flag: Bool, _ key: Key) throws {
        if flag { try encode(true, forKey: key) }
    }

    fileprivate mutating func write<Element: Encodable>(_ list: [Element], _ key: Key) throws {
        if !list.isEmpty { try encode(list, forKey: key) }
    }

    fileprivate mutating func write(_ date: Date, _ key: Key) throws {
        try encode(DateFormatter.variorumISO8601.string(from: date), forKey: key)
    }
}

extension VariorumFile.Failure {
    /// Foundation's answer in the format's words: the place, never the type.
    fileprivate init(_ error: DecodingError) {
        let path: [any CodingKey] =
            switch error {
            case .keyNotFound(let key, let context): context.codingPath + [key]
            case .typeMismatch(_, let context), .valueNotFound(_, let context), .dataCorrupted(let context):
                context.codingPath
            @unknown default: []
            }
        guard !path.isEmpty else {
            // No place to name: bytes that are not JSON, or JSON that is not
            // an object and so has no `variorum` field.
            if case .dataCorrupted = error { self = .notJSON } else { self = .notAVariorumFile }
            return
        }
        self = .malformed(at: path.reduce(into: "") { place, key in
            if let index = key.intValue {
                place += "[\(index)]"
            } else {
                place += place.isEmpty ? key.stringValue : ".\(key.stringValue)"
            }
        })
    }
}
