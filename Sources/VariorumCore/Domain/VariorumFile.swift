import Foundation

/// **The Variorum file**: a note as one JSON document, of one of two kinds. A
/// working copy is the whole note, for another library to open and go on with
/// (this file). A published file is what a reader gets (`Published`).
/// `VariorumDocument` is the light text form a person can type; it shares
/// nothing with either.
///
/// PROVISIONAL: every name, field and spelling here may still change
/// (`notes/plans/vx-24/format-memo.md`).
///
/// Three rules hold the format together:
/// - **Ids are the file's own.** `b1`, `t1`, `c1`, `m1`, `l1`, `v1`, numbered
///   in document order over what is in the file. A library's row ids never
///   appear, so nothing in a file leads back to the library it came from, and
///   opening one file twice gives two independent notes.
/// - **Text is the stored text, verbatim.** A blank take is present with an
///   empty text; a take that is not in the file is absent. The two differ.
/// - **The same note gives the same bytes** (`data(for:)`).
///
/// Reading a file checks all of it, and answers the whole of what it holds or
/// a `Failure` naming what was found, never a part.
public enum VariorumFile {
    /// The `variorum` number this build writes, and the only one it reads.
    public static let version = 1

    /// The `kind` field.
    public enum Kind: String, Codable, Equatable, Sendable {
        case working, published
    }

    /// The writer's two choices about a working copy. Everything else about a
    /// note always travels.
    public struct Contents: Equatable, Sendable {
        /// Block comments, and the note's floating notes.
        public var comments: Bool
        /// Commits, archived takes and archived blocks, the blocks a merge or
        /// a divide left behind, the lineage links, and the saved Versions.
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
        /// What the note reads, in order. A block that is out of the note is
        /// never here, so whatever walks this list walks the note.
        public var blocks: [Block]
        /// The blocks set aside, in the order they stood.
        public var archivedBlocks: [FormerBlock]
        /// The blocks a merge or a divide left behind, in the order they stood.
        public var leftBehindBlocks: [FormerBlock]
        /// Every link between two blocks in the file, a Version's blocks
        /// included, oldest first.
        public var lineage: [Link]
        public var lenses: [Lens]
        public var references: [Reference]
        /// Oldest first.
        public var versions: [Version]

        public init(
            title: String? = nil, tagPaths: [String] = [], entryDate: String? = nil,
            profile: Profile? = nil, segmentation: Segmentation? = nil, wordTarget: Int? = nil,
            sealed: Bool = false, floatingNotes: String? = nil, blocks: [Block] = [],
            archivedBlocks: [FormerBlock] = [], leftBehindBlocks: [FormerBlock] = [], lineage: [Link] = [],
            lenses: [Lens] = [], references: [Reference] = [], versions: [Version] = []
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
            self.archivedBlocks = archivedBlocks
            self.leftBehindBlocks = leftBehindBlocks
            self.lineage = lineage
            self.lenses = lenses
            self.references = references
            self.versions = versions
        }

        /// Every block that is this note's own: the ones it reads, then the
        /// ones that left it. A Version's blocks are the Version's.
        public var ownBlocks: [Block] {
            blocks + archivedBlocks.map(\.block) + leftBehindBlocks.map(\.block)
        }
    }

    /// A block that is out of the note and still its own: archived, or left
    /// behind by a merge or a divide.
    public struct FormerBlock: Equatable, Sendable {
        public var block: Block
        /// When it left the note.
        public var left: Date
        /// Where it stood: how many of the note's `blocks` came before it. Put
        /// back returns an archived block there.
        public var place: Int

        public init(block: Block, left: Date, place: Int) {
            self.block = block
            self.left = left
            self.place = place
        }
    }

    /// One link between two blocks.
    public struct Link: Equatable, Sendable {
        public enum Kind: String, Codable, Sendable {
            /// `block` was made from `from`.
            case derived
            /// `block` and `from` are the same passage in two Versions. It has
            /// no direction; the later one in the file is `block`.
            case version
        }

        public var block: String
        public var from: String
        public var kind: Kind
        /// The act that made it, in the store's own word: `divide`, `merge`,
        /// `extract`, `manual`. Nil when none is on record.
        public var act: String?
        /// When it was made. A commit older than a block's newest divide is
        /// from before the split, and the app says so (`Queries.splitDates`).
        public var made: Date

        public init(block: String, from: String, kind: Kind, act: String? = nil, made: Date) {
            self.block = block
            self.from = from
            self.kind = kind
            self.act = act
            self.made = made
        }
    }

    /// The whole note as it was at a moment, saved. It holds what the app
    /// gives a saved Version and no more: no tags, no day, no Lenses. It is
    /// sealed by nature, so the file does not say so.
    public struct Version: Equatable, Sendable {
        public var id: String
        public var saved: Date
        public var title: String?
        public var profile: Profile?
        public var segmentation: Segmentation?
        public var floatingNotes: String?
        public var blocks: [Block]

        public init(
            id: String, saved: Date, title: String? = nil, profile: Profile? = nil,
            segmentation: Segmentation? = nil, floatingNotes: String? = nil, blocks: [Block]
        ) {
            self.id = id
            self.saved = saved
            self.title = title
            self.profile = profile
            self.segmentation = segmentation
            self.floatingNotes = floatingNotes
            self.blocks = blocks
        }
    }

    /// A web page the note refers to. A reference to a file on the writer's
    /// Mac names nothing anywhere else and is never in a file.
    public struct Reference: Equatable, Sendable {
        public var name: String?
        public var address: String

        public init(name: String? = nil, address: String) {
            self.name = name
            self.address = address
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
        /// A Variorum file in another encoding than UTF-8.
        case notUTF8
        /// An object names one key twice, or a reading picks twice for one
        /// passage: `readings[0].picks.p1`.
        case keyTwice(at: String)
        /// A string holds one half of a character without the other.
        case halfACharacter(at: String)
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
        /// A link with an end that is not in the file.
        case linkNotInFile(block: String, from: String)
        case duplicateLink(block: String, from: String)
        /// No `version` link ties the Version to a block of the note. That
        /// link is what makes it a Version of this note (I8).
        case versionNotLinked(version: String)

        // A published file's own.

        /// A string holds U+0000, which the store cannot (`StoredText`).
        case nullCharacter(at: String)
        /// A field only a working copy has, in a file that says it is
        /// published: `passages[0].chosen`.
        case workingCopyField(at: String)
        case passageWithoutTake(passage: String)
        case noReading
        /// The reading the file opens on is not one of its readings.
        case openingNotInFile(String)
        /// A pick of a passage or a take that is not in the file, or of
        /// another passage's take.
        case pickNotInFile(reading: String, passage: String, take: String)
        /// The passage has several takes and the reading names none of them.
        case readingWithoutPick(reading: String, passage: String)
    }

    // MARK: - Bytes

    /// A working copy's bytes. It checks the note first, so no file is ever
    /// written that `workingCopy(from:)` refuses.
    public static func data(for note: Note) throws -> Data {
        try note.validate()
        return try encoded(WorkingCopy(note: note))
    }

    // Every road into a file goes through one scan of its text and then one
    // check of what it holds (`VariorumFileScan`).

    /// The note in a working copy's bytes, checked whole.
    public static func workingCopy(from data: Data) throws(Failure) -> Note {
        _ = try VariorumFileScan(data)
        return try workingCopy(inScanned: data)
    }

    private static func workingCopy(inScanned data: Data) throws(Failure) -> Note {
        let note = try decoded(WorkingCopy.self, from: data).note
        try note.validate()
        return note
    }

    /// What a file holds, of whichever kind it is.
    public enum Opened: Equatable, Sendable {
        case working(Note)
        case published(Published)
    }

    /// Reads a file by what its bytes say it is, checked whole. A file's name
    /// is never asked.
    public static func open(_ data: Data) throws(Failure) -> Opened {
        let scan = try VariorumFileScan(data)
        return switch try decoded(Header.self, from: data).kind {
        case .working: .working(try workingCopy(inScanned: data))
        case .published: .published(try published(in: data, scan))
        }
    }

    /// The one spelling both kinds are written in: the same value gives the
    /// same bytes.
    static func encoded(_ file: some Encodable) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(file)
    }

    static func decoded<File: Decodable>(_ type: File.Type, from data: Data) throws(Failure) -> File {
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch let failure as Failure {
            throw failure
        } catch let error as DecodingError {
            throw Failure(error)
        } catch {
            throw .notJSON
        }
    }

    /// The two fields every kind of file opens with.
    struct Header: Codable {
        let kind: Kind

        private enum CodingKeys: String, CodingKey { case variorum, kind }

        init(kind: Kind) { self.kind = kind }

        /// The number is asked first: what a later number's file holds, its
        /// kind included, is not this build's to judge.
        init(from decoder: any Decoder) throws {
            let fields = try decoder.container(keyedBy: CodingKeys.self)
            guard fields.contains(.variorum) else { throw Failure.notAVariorumFile }
            let version = try fields.decode(Int.self, forKey: .variorum)
            guard version == VariorumFile.version else { throw Failure.unsupportedVersion(version) }
            let raw = try fields.decode(String.self, forKey: .kind)
            guard let kind = Kind(rawValue: raw) else { throw Failure.unsupportedKind(raw) }
            self.kind = kind
        }

        /// The header of a file that has to be of `kind`.
        init(from decoder: any Decoder, only kind: Kind) throws {
            try self.init(from: decoder)
            guard self.kind == kind else { throw Failure.unsupportedKind(self.kind.rawValue) }
        }

        func encode(to encoder: any Encoder) throws {
            var fields = encoder.container(keyedBy: CodingKeys.self)
            try fields.encode(VariorumFile.version, forKey: .variorum)
            try fields.encode(kind, forKey: .kind)
        }
    }

    /// A name as the file and the store both keep it: verbatim, and nil when
    /// nothing but spaces is left.
    static func name(_ raw: String?) -> String? {
        guard let raw, !StoredText.isBlank(raw) else { return nil }
        return StoredText.stripped(raw)
    }

    /// A callout frame as the file and the store both keep it: no U+0000 in any
    /// of its strings. A frame is stored as JSON, where the character is spelled
    /// as its escape, so a text column does not lose it as it does a text's.
    static func frame(_ raw: BlockPresentation?) -> BlockPresentation? {
        raw.map {
            BlockPresentation(
                kind: StoredText.stripped($0.kind), color: StoredText.stripped($0.color),
                emoji: StoredText.stripped($0.emoji))
        }
    }

    /// An address the reference panel can load, by its own door's rule: a URL
    /// that names a host. Nil for anything else.
    static func address(_ raw: String?) -> String? {
        guard let raw = name(raw), let host = URL(string: raw)?.host(), !host.isEmpty else { return nil }
        return raw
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
        func check(_ block: VariorumFile.Block, at place: String) throws(VariorumFile.Failure) {
            try claim(block.id)
            for take in block.takes {
                try claim(take.id)
                for commit in take.commits { try claim(commit.id) }
            }
            for (index, comment) in block.comments.enumerated() {
                try claim(comment.id)
                if StoredText.isBlank(comment.text) { throw .malformed(at: "\(place).comments[\(index)].text") }
            }
            if let callout = block.callout, StoredText.isBlank(callout.kind) {
                throw .malformed(at: "\(place).callout.kind")
            }
            try block.validateTakes()
        }

        for (index, block) in blocks.enumerated() { try check(block, at: "blocks[\(index)]") }
        for (list, formers) in [("archivedBlocks", archivedBlocks), ("leftBehindBlocks", leftBehindBlocks)] {
            for (index, former) in formers.enumerated() {
                try check(former.block, at: "\(list)[\(index)]")
                guard (0...blocks.count).contains(former.place) else {
                    throw .malformed(at: "\(list)[\(index)].place")
                }
            }
        }
        let own = ownBlocks
        for (index, lens) in lenses.enumerated() {
            try claim(lens.id)
            if StoredText.isBlank(lens.name) { throw .malformed(at: "lenses[\(index)].name") }
        }
        for (index, reference) in references.enumerated()
        where VariorumFile.address(reference.address) == nil {
            throw .malformed(at: "references[\(index)].address")
        }
        for (index, version) in versions.enumerated() {
            try claim(version.id)
            for (place, block) in version.blocks.enumerated() {
                try check(block, at: "versions[\(index)].blocks[\(place)]")
            }
        }

        // Every pointer, now that every id is known.
        let takesByBlock = Dictionary(uniqueKeysWithValues: own.map { ($0.id, Set($0.takes.map(\.id))) })
        for lens in lenses {
            for (block, take) in lens.picks.sorted(by: { $0.key < $1.key })
            where takesByBlock[block]?.contains(take) != true {
                throw .lensPickNotInFile(lens: lens.id, block: block, take: take)
            }
        }
        try validateLinks()
    }

    /// Both ends of a link are in the file, no link is there twice, and every
    /// Version hangs on a block of the note.
    private func validateLinks() throws(VariorumFile.Failure) {
        /// Block id → the Version it is in, nil for the note's own.
        var home: [String: String?] = [:]
        for block in ownBlocks { home[block.id] = .some(nil) }
        for version in versions { for block in version.blocks { home[block.id] = version.id } }

        var seen: Set<[String]> = []
        var tied: Set<String> = []
        for (index, link) in lineage.enumerated() {
            guard let blockHome = home[link.block], let fromHome = home[link.from] else {
                throw .linkNotInFile(block: link.block, from: link.from)
            }
            guard link.block != link.from else { throw .malformed(at: "lineage[\(index)].from") }
            let ends = [link.block, link.from]
            guard seen.insert([link.kind.rawValue] + (link.kind == .version ? ends.sorted() : ends)).inserted else {
                throw .duplicateLink(block: link.block, from: link.from)
            }
            guard link.kind == .version else { continue }
            if fromHome == nil, let blockHome { tied.insert(blockHome) }
            if blockHome == nil, let fromHome { tied.insert(fromHome) }
        }
        for version in versions where !tied.contains(version.id) {
            throw .versionNotLinked(version: version.id)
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

    init(from decoder: any Decoder) throws {
        _ = try VariorumFile.Header(from: decoder, only: .working)
        note = try VariorumFile.Note(from: decoder)
    }

    func encode(to encoder: any Encoder) throws {
        try VariorumFile.Header(kind: .working).encode(to: encoder)
        try note.encode(to: encoder)
    }
}

// A field that says nothing (no name, not locked, no comments) is left out of
// the file, so what is written is what is there. A field a reader does not know
// is passed over.

extension VariorumFile.Note: Codable {
    private enum CodingKeys: String, CodingKey {
        case title, tags, date, profile, segmentation, wordTarget, sealed, floatingNotes
        case blocks, archivedBlocks, leftBehindBlocks, lineage, lenses, references, versions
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
            archivedBlocks: try fields.list(.archivedBlocks),
            leftBehindBlocks: try fields.list(.leftBehindBlocks),
            lineage: try fields.list(.lineage),
            lenses: try fields.list(.lenses),
            references: try fields.list(.references),
            versions: try fields.list(.versions))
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
        try fields.write(archivedBlocks, .archivedBlocks)
        try fields.write(leftBehindBlocks, .leftBehindBlocks)
        try fields.write(lineage, .lineage)
        try fields.write(lenses, .lenses)
        try fields.write(references, .references)
        try fields.write(versions, .versions)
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

/// A block's own fields, with when it left and where it stood beside them.
extension VariorumFile.FormerBlock: Codable {
    private enum CodingKeys: String, CodingKey { case left, place }

    public init(from decoder: any Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            block: try VariorumFile.Block(from: decoder),
            left: try fields.stamp(.left),
            place: try fields.decode(Int.self, forKey: .place))
    }

    public func encode(to encoder: any Encoder) throws {
        try block.encode(to: encoder)
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.write(left, .left)
        try fields.encode(place, forKey: .place)
    }
}

extension VariorumFile.Link: Codable {
    private enum CodingKeys: String, CodingKey { case block, from, kind, act, made }

    public init(from decoder: any Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            block: try fields.decode(String.self, forKey: .block),
            from: try fields.decode(String.self, forKey: .from),
            kind: try fields.decode(Kind.self, forKey: .kind),
            act: try fields.decodeIfPresent(String.self, forKey: .act),
            made: try fields.stamp(.made))
    }

    public func encode(to encoder: any Encoder) throws {
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.encode(block, forKey: .block)
        try fields.encode(from, forKey: .from)
        try fields.encode(kind, forKey: .kind)
        try fields.encodeIfPresent(act, forKey: .act)
        try fields.write(made, .made)
    }
}

extension VariorumFile.Version: Codable {
    private enum CodingKeys: String, CodingKey {
        case id, saved, title, profile, segmentation, floatingNotes, blocks
    }

    public init(from decoder: any Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try fields.decode(String.self, forKey: .id),
            saved: try fields.stamp(.saved),
            title: try fields.decodeIfPresent(String.self, forKey: .title),
            profile: try fields.decodeIfPresent(Profile.self, forKey: .profile),
            segmentation: try fields.decodeIfPresent(Segmentation.self, forKey: .segmentation),
            floatingNotes: try fields.decodeIfPresent(String.self, forKey: .floatingNotes),
            blocks: try fields.decode([VariorumFile.Block].self, forKey: .blocks))
    }

    public func encode(to encoder: any Encoder) throws {
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.encode(id, forKey: .id)
        try fields.write(saved, .saved)
        try fields.encodeIfPresent(title, forKey: .title)
        try fields.encodeIfPresent(profile, forKey: .profile)
        try fields.encodeIfPresent(segmentation, forKey: .segmentation)
        try fields.encodeIfPresent(floatingNotes, forKey: .floatingNotes)
        try fields.encode(blocks, forKey: .blocks)
    }
}

extension VariorumFile.Reference: Codable {}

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
    init(_ error: DecodingError) {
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
        self = .malformed(at: Self.place(path))
    }

    /// Where in a file: `blocks[2].takes[0].text`.
    static func place(_ path: [any CodingKey]) -> String {
        path.reduce(into: "") { place, key in
            if let index = key.intValue {
                place += "[\(index)]"
            } else {
                place += place.isEmpty ? key.stringValue : ".\(key.stringValue)"
            }
        }
    }
}
