import Foundation

// What is said when a Variorum file is refused: one sentence for each thing the
// check can find, ending in what did not happen on the road it was refused on.
// Import names the file by the name the person picked it under. Neither road
// quotes anything out of the file: an id, a kind or a field's place is the
// file's own text, and a refused file leaves none of its text anywhere.
//
// PROVISIONAL: the words, and what the two kinds are called
// (`notes/plans/vx-24/sitting-2-the-screens.html` §4 and §5).
extension VariorumFile.Failure {
    /// `notJSON` and `notAVariorumFile` have a sentence for completeness: a
    /// door that also reads the text format hands such a file to that instead.
    public func importRefusal(fileNamed name: String) -> String {
        refusal(of: "“\(name)”", newer: "Update Variorum to open it.", ending: "Nothing was imported.")
    }

    /// Said of bytes that are refused on their way into the reader's page
    /// (`PublishedPage`). They come from no file a person picked, so there is no
    /// name to say.
    public var pageRefusal: String {
        refusal(of: "The file", newer: "No web page was made.", ending: "No web page was made.")
    }

    private func refusal(of file: String, newer: String, ending: String) -> String {
        switch self {
        case .notJSON, .notAVariorumFile:
            "\(file) is not a Variorum file. \(ending)"
        case .unsupportedVersion(let number) where number > VariorumFile.version:
            "\(file) was made by a newer Variorum. \(newer)"
        case .unsupportedKind(VariorumFile.Kind.working.rawValue):
            "\(file) is a working copy, and a published file was asked for. \(ending)"
        case .unsupportedKind(VariorumFile.Kind.published.rawValue):
            "\(file) is a published file, and a working copy was asked for. \(ending)"
        case .unsupportedKind:
            "\(file) is a kind of Variorum file this Variorum does not know. \(ending)"
        default:
            "\(file) is damaged: \(damage). \(ending)"
        }
    }

    /// What is wrong inside a file of a kind and a number this build knows.
    private var damage: String {
        switch self {
        case .notJSON, .notAVariorumFile, .unsupportedKind, .unsupportedVersion, .malformed:
            "something in it is missing, or is not what belongs there"
        case .notUTF8:
            "it was saved in another text encoding"
        case .keyTwice:
            "it says one thing twice"
        case .halfACharacter:
            "half of a character in it is missing"
        case .nullCharacter:
            "a character in it does not belong in text"
        case .duplicateID:
            "two things in it go by one name"
        case .blockWithoutActiveTake:
            "a block has no take to show"
        case .chosenTakeNotInBlock:
            "a block's chosen take is not in the file"
        case .defaultTakeNotInBlock:
            "a block names a take that is not in the file"
        case .parentTakeNotInBlock:
            "a take was made from one that is not in the file"
        case .takeIsItsOwnAncestor:
            "a take is said to be made from itself"
        case .lensPickNotInFile:
            "a Lens picks a take that is not in the file"
        case .linkNotInFile:
            "it links a block that is not in the file"
        case .duplicateLink:
            "it links the same two blocks twice"
        case .versionNotLinked:
            "a saved Version belongs to no block of the note"
        case .workingCopyField:
            "it says it is published, and it holds what only a working copy has"
        case .passageWithoutTake:
            "a passage has no take"
        case .noReading:
            "it has no reading"
        case .openingNotInFile:
            "the reading it opens on is not in the file"
        case .pickNotInFile:
            "a reading picks a take that is not in the file"
        case .readingWithoutPick:
            "a reading does not say which take it reads"
        }
    }
}
