import Foundation

// What is remembered of a note's last saved publication, so that what was
// unticked then starts unticked the next time. The rule is here and pure; where
// it is kept is the app's.
//
// PROVISIONAL (P-24-B4-3, `notes/plans/vx-24-execution-plan.md` §6l).
extension Publishing {
    /// Which of the library's takes and Lenses each id of a note's value is.
    /// The value's ids are numbered at each read, so nothing can be kept by
    /// them; these are what is kept. It is handed on beside the value and never
    /// written into a file.
    ///
    /// Every take of the value is in it but a blank one the read made up, for a
    /// note with saved Versions and no block left.
    public struct Key: Equatable, Sendable {
        /// File id to library id, over every take of the value.
        public var takes: [String: String]
        /// File id to library id.
        public var lenses: [String: String]

        public init(takes: [String: String] = [:], lenses: [String: String] = [:]) {
            self.takes = takes
            self.lenses = lenses
        }
    }

    /// **The choices of a saved publication, by the library's ids**: what the
    /// sheet offered and which of it was ticked, and the one name the author
    /// gives there. It holds none of the note's words.
    public struct Memory: Codable, Equatable, Sendable {
        /// Each take that was offered, and whether it was ticked.
        var takes: [String: Bool]
        /// Each Lens that was offered, and whether it was ticked.
        var lenses: [String: Bool]
        /// Whether the note's own reading was ticked, and its name.
        var noteReading: Bool
        var noteReadingName: String
        /// The Lens the publication opened on. Nil for the note's own reading.
        var opening: String?
    }

    /// What a sheet opens on.
    public struct Start: Equatable, Sendable {
        public let choices: Choices
        /// The takes offered now that were not offered at the last saved
        /// publication, by the note's ids: written since, or brought back.
        /// Empty where nothing is remembered.
        public let added: Set<String>
    }

    /// **The choices a sheet opens on**: `defaults(for:)`, but that each take
    /// and each Lens that was offered at the last saved publication has the
    /// tick it had then.
    ///
    /// A remembered untick is never undone here. Where they leave a passage
    /// with no take ticked, `publish` says so and the author ticks one. The one
    /// thing that moves by itself is the opening, for a reading that is not
    /// published cannot open: the note's own reading opens in its place, or the
    /// first ticked one where that is unticked too.
    public static func start(for note: VariorumFile.Note, _ key: Key, remembering memory: Memory?) -> Start {
        var choices = defaults(for: note)
        guard let memory else { return Start(choices: choices, added: []) }

        var added: Set<String> = []
        for take in note.blocks.flatMap(offered) {
            guard let id = key.takes[take.id] else { continue }
            switch memory.takes[id] {
            case true?: choices.takes.insert(take.id)
            case false?: choices.takes.remove(take.id)
            case nil: added.insert(take.id)
            }
        }

        func lens(_ source: Source) -> String? { source.lens.flatMap { key.lenses[$0] } }
        let readings = offeredReadings(of: note).filter { source in
            source == .note ? memory.noteReading : lens(source).flatMap { memory.lenses[$0] } ?? true
        }
        choices.readings = Set(readings)
        choices.noteReadingName = memory.noteReadingName
        // The note's own reading stands first among them.
        choices.opening = readings.first {
            memory.opening == nil ? $0 == .note : lens($0) == memory.opening
        } ?? readings.first ?? .note
        return Start(choices: choices, added: added)
    }
}

extension Publishing.Memory {
    /// What to remember of the choices a publication was saved with.
    public init(_ choices: Publishing.Choices, for note: VariorumFile.Note, _ key: Publishing.Key) {
        takes = [:]
        for take in note.blocks.flatMap(Publishing.offered) {
            if let id = key.takes[take.id] { takes[id] = choices.takes.contains(take.id) }
        }
        lenses = [:]
        for lens in note.lenses {
            if let id = key.lenses[lens.id] { lenses[id] = choices.readings.contains(.lens(lens.id)) }
        }
        noteReading = choices.readings.contains(.note)
        noteReadingName = choices.noteReadingName
        opening = choices.opening.lens.flatMap { key.lenses[$0] }
    }
}
