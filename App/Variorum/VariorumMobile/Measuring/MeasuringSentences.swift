//
//  MeasuringSentences.swift
//  VariorumMobile
//
//  VM-297 — WHAT THE SITTING'S TWO ACTS SAY TO A PERSON: the start of recording where it
//  refuses, and Reset as it ends. This file is compiled into the measuring build only
//  (`MEASURING_BUILD`, the phone target's Debug configuration on the measuring branch).
//
//  A DRAFT: the wording is the sitting's owner's, who has not read it. A refusal of the
//  library's own is said in the app's words for it (`OpsRefusalCopy`).
//

#if MEASURING_BUILD

nonisolated enum MeasuringSentences {
    // MARK: The start of recording, refused

    static let notMade = "The notes are not made yet. Make them first, then start recording."
    static let beingMade = "The notes are still being made. Recording can start when they are ready."
    static let notFinished = "The notes were not finished. Make them again, then start recording."
    static let beingReset = "A reset is still running. Make the notes again when it is done, then start recording."
    static let notWhole =
        "The notes are no longer whole: the book, or a note that belongs in it, is gone. Reset makes room for new ones."

    // MARK: Reset

    static func reset(_ notesStood: Bool, keptAs record: String?) -> String {
        guard notesStood || record != nil else { return "There was nothing to reset. Recording is off." }
        let notes = notesStood ? "The notes are in the Trash and recording is off." : "Recording is off."
        guard let record else { return "\(notes) There was no record to keep." }
        return "\(notes) The record so far is kept as \(record)."
    }

    /// `why`: the app's own sentence for what refused.
    static func resetStopped(_ why: String) -> String { "\(why) The reset is not finished. Reset again to go on with it." }
}

#endif
