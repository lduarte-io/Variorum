//
//  RawErrorWordsTests.swift
//  VariorumTests
//
//  VX-1196 — no raw error on a face. `TagsViewModel.message` and
//  `ReadingsViewModel.message` word every operations refusal (their own arms,
//  then the shared table), but a failure that is NOT an operations refusal —
//  a store read that failed, an error no table names — fell through to
//  "Operation failed: ‹the error's text›", which the tag faces and the book
//  faces put on screen as it was. Now that branch speaks the Mac's words for
//  it where they exist, else the Mac's plain sentence "That couldn't be
//  done." (`OpsRefusalCopy.macPlainFailure` — the Mac's own; the phone's road
//  stays off the Mac, `VM62MacRefusalWordsPinTests`), and the detail goes to
//  the log. RED ON OLD: each message carried the error's text.
//

import Foundation
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1196 — a failure that is no refusal never shows its raw text")
struct RawErrorWordsTests {
    /// A failure no table words, its text the kind a store read carries.
    struct UnwordedFailure: Error, CustomStringConvertible {
        var description: String { "SQLite error 10: disk I/O error - while executing `SELECT * FROM tag`" }
    }

    @Test func theTagFacesSayThePlainFallback() {
        let words = TagsViewModel.message(UnwordedFailure())
        #expect(!words.contains("SQLite") && !words.contains("disk I/O") && !words.contains("SELECT"),
                "no interpolated error text: \(words)")
        #expect(!words.contains("Operation failed"), "the retired raw prefix is gone: \(words)")
        #expect(words == "That couldn't be done.", "the Mac's plain sentence: \(words)")
        #expect(words == OpsRefusalCopy.macPlainFailure, "…from the Mac's own copy home")
    }

    /// RED ON OLD (the book faces' last arm spoke "The operation was refused:
    /// ‹the case›" — walked live as a Bookcase drop's raw toast). An
    /// operations refusal the book faces word no sentence for speaks the
    /// shared table's words on the Mac's roads, never the case's name.
    @Test func theBookFacesWordEveryOtherRefusalByTheTable() {
        let words = ReadingsViewModel.message(OperationError.containerNotFound(id: "n-1"))
        #expect(!words.contains("containerNotFound") && !words.contains("n-1"),
                "no case name and no id on a face: \(words)")
        #expect(!words.lowercased().contains("refused:"), "no raw refusal prefix: \(words)")
        #expect(words == OpsRefusalCopy.message(for: OperationError.containerNotFound(id: "n-1")),
                "the Mac's words for it, from the shared table: \(words)")
    }

    @Test func theBookFacesSayThePlainFallback() {
        let words = ReadingsViewModel.message(UnwordedFailure())
        #expect(!words.contains("SQLite") && !words.contains("disk I/O") && !words.contains("SELECT"),
                "no interpolated error text: \(words)")
        #expect(!words.contains("Operation failed"), "the retired raw prefix is gone: \(words)")
        #expect(words == "That couldn't be done.", "the Mac's plain sentence: \(words)")
        #expect(words == OpsRefusalCopy.macPlainFailure, "…from the Mac's own copy home")
    }
}
