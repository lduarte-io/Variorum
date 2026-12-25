import Foundation

// The one call the publish sheet makes: a note and the choices about it in,
// everything the sheet shows and saves out.
//
// PROVISIONAL with the format (`notes/plans/vx-24/format-memo.md` §6).
extension Publishing {
    /// **What these choices publish.** `data` is the file: what is saved, and
    /// what `page` carries. Everything else here is made from those bytes
    /// decoded or held against them, so what is shown is what goes out.
    public struct Edition: Equatable, Sendable {
        public let data: Data
        /// The piece as `data` holds it.
        public let piece: VariorumFile.Published
        /// In note order, then reading by reading.
        public let notices: [Notice]
        /// Which block, take and reading of the note each part of `piece` is.
        public let origin: Origin
        public let inventory: Inventory
        /// The names of the readings that read each take, by the note's take
        /// id, in the file's order. A take in the file that is not here is one
        /// no reading picks. A passage's only take is read by every reading,
        /// though no reading names it.
        public let readers: [String: [String]]
        /// The reader's page with `data` in it: the preview, and the web page
        /// where the author asks for one.
        public let page: Data
        /// `page` for a web view, which is given it as text.
        public var pageText: String { String(decoding: page, as: UTF8.self) }
    }

    /// Why there is nothing to show and nothing to save.
    public enum Stop: Error, Equatable, Sendable {
        /// The choices, or the note, are the author's to change first.
        case refused(Refusal)
        /// A string of the piece holds U+0000, which no published file may:
        /// `passages[0].takes[1].text`. Nothing read from the store does.
        case nullCharacter(at: String)
        /// What was made does not agree with itself. Nothing the author did
        /// brings it about, and no tick answers it.
        case fault(Fault)
    }

    public enum Fault: Equatable, Sendable {
        /// The piece could not be written as a file.
        case fileNotWritten
        /// The file that was written is refused by the check every published
        /// file goes through. `pageRefusal` says why.
        case fileRefused(VariorumFile.Failure)
        /// The list of what is in the file does not agree with the ticks.
        case listDoesNotAgree
        /// The reader's page is missing from this build, or is not one a file
        /// can be put in.
        case noPage
    }

    /// The file, the list of what is in it and left out of it, and the page.
    /// It is one act: a page is only ever made of the bytes built here.
    public static func edition(of note: VariorumFile.Note, _ choices: Choices) throws(Stop) -> Edition {
        try edition(of: note, choices, in: PublishedPage.carried)
    }

    static func edition(
        of note: VariorumFile.Note, _ choices: Choices, in page: Data?
    ) throws(Stop) -> Edition {
        let publication: Publication
        do {
            publication = try publish(note, choices)
        } catch {
            throw .refused(error)
        }
        let data = try bytes(of: publication.file)
        let piece: VariorumFile.Published
        do {
            piece = try VariorumFile.published(from: data)
        } catch {
            throw .fault(.fileRefused(error))
        }
        guard let inventory = inventory(of: piece, origin: publication.origin, from: note) else {
            throw .fault(.listDoesNotAgree)
        }
        guard let page else { throw .fault(.noPage) }
        do {
            return Edition(
                data: data, piece: piece, notices: publication.notices, origin: publication.origin,
                inventory: inventory, readers: readers(of: piece, publication.origin),
                page: try PublishedPage.carrying(data, in: page))
        } catch PublishedPage.Failure.refused(let failure) {
            throw .fault(.fileRefused(failure))
        } catch {
            throw .fault(.noPage)
        }
    }

    private static func bytes(of file: VariorumFile.Published) throws(Stop) -> Data {
        do {
            return try VariorumFile.data(for: file)
        } catch VariorumFile.Failure.nullCharacter(let place) {
            throw .nullCharacter(at: place)
        } catch let failure as VariorumFile.Failure {
            throw .fault(.fileRefused(failure))
        } catch {
            throw .fault(.fileNotWritten)
        }
    }

    /// Worked out from what each reading reads, passage by passage, and never
    /// from its picks: a passage with one take has none.
    private static func readers(of piece: VariorumFile.Published, _ origin: Origin) -> [String: [String]] {
        var readers: [String: [String]] = [:]
        for reading in piece.readings {
            for ((passage, source), read) in zip(zip(piece.passages, origin.passages), piece.takes(in: reading)) {
                guard let place = passage.takes.firstIndex(where: { $0.id == read.id }) else { continue }
                readers[source.takes[place], default: []].append(reading.name)
            }
        }
        return readers
    }
}
