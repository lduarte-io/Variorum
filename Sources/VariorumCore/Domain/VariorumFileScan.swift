import Foundation

/// **A Variorum file's text, read once before any decoder.** A decoder answers
/// what a file says and passes over how it is written: it keeps one of two
/// fields that go by one name, takes a comma too many, guesses at an encoding.
/// Two readers that pass over different things can read one file two ways, so
/// what a file may be written like is settled here, by the rules this app and
/// the browser reader share (`notes/plans/vx-24/agreed-with-the-reader.md` §8).
///
/// The text is UTF-8 and is JSON as a browser's parser has it. Whatever the
/// file's kind, no object names one key twice (S-1), every string is whole (S-5)
/// and `variorum` is a whole number (S-7). What only a published file is refused
/// for is noted and left to its own check (`publishedFault`): one passage picked
/// twice (S-2) and the null character (S-6).
///
/// Bytes that are no Variorum file are answered as they always were, `notJSON`
/// or `notAVariorumFile`, and they are the text format's to read. A Variorum
/// file in another encoding has a refusal of its own (S-4): to the text format
/// it would be text.
///
/// Its cost is the file's size, and for bytes that are no JSON, where the JSON
/// ends: the Import door hands over any file at all.
struct VariorumFileScan {
    /// The first thing in the file that a published file may not hold.
    let publishedFault: VariorumFile.Failure?

    /// The most levels a file may have, its own object counted: what the decoder
    /// that reads it next can take. The browser reader has no such bound
    /// (PROVISIONAL P-24-S-3, `notes/plans/vx-24-execution-plan.md` §6k).
    static let deepest = 512

    init(_ data: Data) throws(VariorumFile.Failure) {
        publishedFault = try data.withUnsafeBytes(Self.read).get()
    }

    /// The answer to a file's bytes: what a published file is refused for, if
    /// anything, or why no file of any kind is read.
    private static func read(_ bytes: UnsafeRawBufferPointer) -> Result<VariorumFile.Failure?, VariorumFile.Failure> {
        if let text = textOfWideCharacters(bytes) {
            return .failure(Array(text.utf8).withUnsafeBytes(refusalInAnotherEncoding))
        }
        // JSON's own characters are ASCII, so the scan reads past bytes that are
        // not UTF-8, and they are asked about only where the rest is a file's.
        let text = JSONText(bytes)
        if text != nil || JSONText.opensAsAnObject(bytes), !isUTF8(bytes, cutShort: text == nil) {
            return .failure(refusalInAnotherEncoding(bytes))
        }
        guard let text else { return .failure(.notJSON) }
        guard text.namesItsNumber else { return .failure(.notAVariorumFile) }
        if let fault = text.fault { return .failure(fault) }
        if let number = text.number, number.contains(where: { ".eE".contains($0) }) || Int(number) == nil {
            return .failure(.malformed(at: "variorum"))
        }
        return .success(text.publishedFault)
    }

    // MARK: - Another encoding

    /// What is said of a text that is not in UTF-8, by the questions UTF-8 is
    /// asked. A Variorum file is one with its number at the top; one cut short
    /// is told by how it opens, as the Import door tells it.
    private static func refusalInAnotherEncoding(_ text: UnsafeRawBufferPointer) -> VariorumFile.Failure {
        if let read = JSONText(text) { return read.namesItsNumber ? .notUTF8 : .notAVariorumFile }
        return JSONText.opensAsAnObject(text) ? .notUTF8 : .notJSON
    }

    /// Whether the bytes are UTF-8. A file cut short may end inside a letter:
    /// its text is UTF-8 all the same, with its end gone.
    private static func isUTF8(_ bytes: UnsafeRawBufferPointer, cutShort: Bool) -> Bool {
        (0...(cutShort ? 3 : 0)).contains { gone in
            bytes.suffix(gone).allSatisfy { $0 >= 0x80 } && String(validating: bytes.dropLast(gone), as: UTF8.self) != nil
        }
    }

    /// The text of UTF-16 or UTF-32 bytes that open an object, nil for any other
    /// bytes. The encoding is told by its mark, or by which of the first four
    /// bytes are zero: JSON opens on two characters of ASCII. UTF-32's mark is
    /// asked for first, for its little end's begins with UTF-16's.
    private static func textOfWideCharacters(_ bytes: UnsafeRawBufferPointer) -> String? {
        guard bytes.count >= 4 else { return nil }
        let width: Int, bigEndFirst: Bool
        switch (bytes[0], bytes[1], bytes[2], bytes[3]) {
        case (0, 0, 0xFE, 0xFF), (0, 0, 0, 1...): (width, bigEndFirst) = (4, true)
        case (0xFF, 0xFE, 0, 0), (1..., 0, 0, 0): (width, bigEndFirst) = (4, false)
        case (0xFE, 0xFF, _, _), (0, 1..., 0, 1...): (width, bigEndFirst) = (2, true)
        case (0xFF, 0xFE, _, _), (1..., 0, 1..., 0): (width, bigEndFirst) = (2, false)
        default: return nil
        }
        let units = (0..<bytes.count / width).lazy.map { unit in
            (0..<width).reduce(UInt32(0)) { value, place in
                value << 8 | UInt32(bytes[unit * width + (bigEndFirst ? place : width - 1 - place)])
            }
        }
        // A file that is no text at all is told by its first characters.
        let opening = units.first { ![0xFEFF, 0x20, 0x09, 0x0A, 0x0D].contains($0) }
        guard opening == UInt32(UInt8(ascii: "{")) else { return nil }
        if width == 2 { return String(decoding: units.map { UInt16($0) }, as: UTF16.self) }
        return String(String.UnicodeScalarView(units.map { Unicode.Scalar($0) ?? "\u{FFFD}" }))
    }
}

// MARK: - The text

/// Bytes read as JSON, with what is noted on the way. Nil where they are not
/// JSON. No value is kept: a decoder reads the file once it is known to be sound.
///
/// The levels it stands in are a list and not calls inside calls, so no depth of
/// nesting can overflow the stack.
private struct JSONText {
    /// The file is an object with a `variorum` field.
    private(set) var namesItsNumber = false
    /// That field's number as it is spelled, nil where it is no number.
    private(set) var number: String?
    /// The first key an object names twice, or half of a character.
    private(set) var fault: VariorumFile.Failure?
    /// The first passage picked twice, or null character.
    private(set) var publishedFault: VariorumFile.Failure?

    private let bytes: UnsafeRawBufferPointer
    private var place = 0
    private var levels: [Level] = []

    private struct NotJSON: Error {}

    /// An object or a list that is open where the scan stands.
    private struct Level {
        let isObject: Bool
        /// How many members it has so far, the one being read among them.
        var count = 0
        /// The member being read, in an object.
        var key = ""
        /// The keys so far as bytes, so that two are one only when they are
        /// written the same, whatever escapes they are written with.
        var keys: Set<[UInt8]> = []
        /// In a reading's `picks`, the passages named so far. Two strings are one
        /// when their letters are, however each is composed, as ids are.
        var picked: Set<String>?
    }

    init?(_ bytes: UnsafeRawBufferPointer) {
        self.bytes = bytes
        do { try read() } catch { return nil }
    }

    /// `{` and then `"`, spaces and a byte-order mark passed over: how a
    /// Variorum file opens, cut short or whole.
    static func opensAsAnObject(_ bytes: UnsafeRawBufferPointer) -> Bool {
        var opening = bytes.dropFirst(bytes.starts(with: byteOrderMark) ? byteOrderMark.count : 0).lazy
            .filter { !isSpace($0) }.makeIterator()
        return opening.next() == UInt8(ascii: "{") && opening.next() == UInt8(ascii: "\"")
    }

    private static let byteOrderMark: [UInt8] = [0xEF, 0xBB, 0xBF]

    private static func isSpace(_ byte: UInt8) -> Bool { byte == 0x20 || byte == 0x0A || byte == 0x0D || byte == 0x09 }

    // MARK: Structure

    private mutating func read() throws(NotJSON) {
        if bytes.starts(with: Self.byteOrderMark) { place = Self.byteOrderMark.count }
        passSpaces()
        try value()
        while !levels.isEmpty {
            let level = levels.count - 1
            passSpaces()
            if take(levels[level].isObject ? "}" : "]") {
                levels.removeLast()
                continue
            }
            if levels[level].count > 0 {
                try expect(",")
                passSpaces()
            }
            levels[level].count += 1
            if levels[level].isObject {
                try key()
                passSpaces()
                try expect(":")
                passSpaces()
            }
            try value()
        }
        passSpaces()
        guard place == bytes.count else { throw NotJSON() }
    }

    /// One value, or the opening of one that holds others.
    private mutating func value() throws(NotJSON) {
        guard place < bytes.count else { throw NotJSON() }
        switch bytes[place] {
        case UInt8(ascii: "{"): try open(object: true)
        case UInt8(ascii: "["): try open(object: false)
        case UInt8(ascii: "\""): note(try string())
        case UInt8(ascii: "t"): try word("true")
        case UInt8(ascii: "f"): try word("false")
        case UInt8(ascii: "n"): try word("null")
        default:
            let start = place
            try readNumber()
            if levels.count == 1, levels[0].isObject, levels[0].key == "variorum" {
                number = String(decoding: bytes[start..<place], as: UTF8.self)
            }
        }
    }

    private mutating func open(object: Bool) throws(NotJSON) {
        guard levels.count < VariorumFileScan.deepest else { throw NotJSON() }
        place += 1
        var level = Level(isObject: object)
        if object, levels.count == 3, levels[0].key == "readings", !levels[1].isObject, levels[2].key == "picks" {
            level.picked = []
        }
        levels.append(level)
    }

    /// A member's key, noted where the object has it already.
    private mutating func key() throws(NotJSON) {
        guard place < bytes.count, bytes[place] == UInt8(ascii: "\"") else { throw NotJSON() }
        let text = try string(keeping: true)
        let level = levels.count - 1, key = String(decoding: text.kept, as: UTF8.self)
        levels[level].key = key
        if level == 0, key == "variorum" { namesItsNumber = true }
        note(text)
        if !levels[level].keys.insert(text.kept).inserted { fault = fault ?? .keyTwice(at: here) }
        if levels[level].picked?.insert(key).inserted == false { publishedFault = publishedFault ?? .keyTwice(at: here) }
    }

    /// Where the scan stands, in the words the check names a place by.
    private var here: String {
        VariorumFile.Failure.place(levels.map { $0.isObject ? Step.key($0.key) : .index($0.count - 1) })
    }

    private enum Step: CodingKey {
        case key(String)
        case index(Int)

        var stringValue: String {
            switch self {
            case .key(let key): key
            case .index(let index): String(index)
            }
        }

        var intValue: Int? { if case .index(let index) = self { index } else { nil } }

        init(stringValue: String) { self = .key(stringValue) }
        init(intValue: Int) { self = .index(intValue) }
    }

    private mutating func note(_ text: Text) {
        if text.isHalved { fault = fault ?? .halfACharacter(at: here) }
        if text.holdsNull { publishedFault = publishedFault ?? .nullCharacter(at: here) }
    }

    // MARK: Values

    private struct Text {
        /// The text's own bytes with its escapes read, where they were asked for.
        var kept: [UInt8] = []
        /// It holds one half of a character without the other.
        var isHalved = false
        var holdsNull = false
    }

    private mutating func string(keeping: Bool = false) throws(NotJSON) -> Text {
        var text = Text()
        place += 1
        while place < bytes.count {
            let byte = bytes[place]
            place += 1
            switch byte {
            case UInt8(ascii: "\""):
                return text
            case UInt8(ascii: "\\"):
                let scalar = try escaped()
                if scalar == nil { text.isHalved = true }
                if scalar == "\0" { text.holdsNull = true }
                if keeping { text.kept.append(contentsOf: Array(String(scalar ?? "\u{FFFD}").utf8)) }
            case 0..<0x20:
                throw NotJSON()
            default:
                if keeping { text.kept.append(byte) }
            }
        }
        throw NotJSON()
    }

    /// The character an escape stands for, its `\` read. A character past
    /// U+FFFF is written as two, a first half and then a second, and nil is one
    /// half without the other.
    private mutating func escaped() throws(NotJSON) -> Unicode.Scalar? {
        guard place < bytes.count else { throw NotJSON() }
        let letter = bytes[place]
        place += 1
        switch letter {
        case UInt8(ascii: "\""), UInt8(ascii: "\\"), UInt8(ascii: "/"): return Unicode.Scalar(letter)
        case UInt8(ascii: "b"): return "\u{8}"
        case UInt8(ascii: "f"): return "\u{C}"
        case UInt8(ascii: "n"): return "\n"
        case UInt8(ascii: "r"): return "\r"
        case UInt8(ascii: "t"): return "\t"
        case UInt8(ascii: "u"): break
        default: throw NotJSON()
        }
        let unit = try fourDigits()
        guard UTF16.isLeadSurrogate(unit) else { return Unicode.Scalar(unit) }
        // What follows a first half alone is read as what it is.
        let after = place
        if take("\\"), take("u") {
            let second = try fourDigits()
            if UTF16.isTrailSurrogate(second) {
                return Unicode.Scalar(0x10000 + (UInt32(unit) - 0xD800) << 10 + (UInt32(second) - 0xDC00))
            }
        }
        place = after
        return nil
    }

    private mutating func fourDigits() throws(NotJSON) -> UInt16 {
        var unit: UInt16 = 0
        for _ in 0..<4 {
            guard place < bytes.count, let digit = Character(Unicode.Scalar(bytes[place])).hexDigitValue, bytes[place] < 0x80
            else { throw NotJSON() }
            unit = unit << 4 | UInt16(digit)
            place += 1
        }
        return unit
    }

    private mutating func readNumber() throws(NotJSON) {
        _ = take("-")
        if !take("0") { try digits() }
        if take(".") { try digits() }
        if take("e") || take("E") {
            _ = take("+") || take("-")
            try digits()
        }
    }

    private mutating func digits() throws(NotJSON) {
        let start = place
        while place < bytes.count, (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(bytes[place]) { place += 1 }
        guard place > start else { throw NotJSON() }
    }

    private mutating func word(_ word: String) throws(NotJSON) {
        guard bytes[place...].starts(with: word.utf8) else { throw NotJSON() }
        place += word.utf8.count
    }

    // MARK: Steps

    private mutating func passSpaces() {
        while place < bytes.count, Self.isSpace(bytes[place]) { place += 1 }
    }

    private mutating func take(_ character: Unicode.Scalar) -> Bool {
        guard place < bytes.count, bytes[place] == UInt8(ascii: character) else { return false }
        place += 1
        return true
    }

    private mutating func expect(_ character: Unicode.Scalar) throws(NotJSON) {
        guard take(character) else { throw NotJSON() }
    }
}
