import Dependencies
import Foundation

// The import half of a published file (`Domain/PublishedFile.swift`).
extension Operations {
    /// A published piece → one ordinary bookless note in `wingId`, holding what
    /// was published and nothing more.
    ///
    /// It is the working copy's import of the note the piece becomes
    /// (`VariorumFile.Published.workingCopy`), so it has that import's one
    /// transaction and its one "Import" undo entry, which takes part in a
    /// gesture's compound like any other. The value is checked again before
    /// anything is written.
    @discardableResult
    public func importPublished(
        _ file: VariorumFile.Published, wingId: String = ""
    ) throws -> WorkingCopyImport {
        try importWorkingCopy(try file.workingCopy(made: date.now), wingId: wingId)
    }
}
