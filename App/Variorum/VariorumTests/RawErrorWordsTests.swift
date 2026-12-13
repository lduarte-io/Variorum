//
//  RawErrorWordsTests.swift
//  VariorumTests
//
//  VX-1196 — no raw error on a face. `TagsViewModel.message` and
//  `ReadingsViewModel.message` word every operations refusal (their own arms,
//  then the shared table), but a failure that is NOT an operations refusal —
//  a store read that failed, an error no table names — fell through to
//  "Operation failed: ‹the error's text›", which the tag faces and the book
//  faces put on screen as it was. Now that branch speaks the Mac's own words
//  where they exist, else the shared plain fallback
//  (`OpsRefusalCopy.unexpectedFailure`, both platforms' words), and the raw
//  detail goes to the log. RED ON OLD: each message carried the error's text.
//

import Foundation
import Testing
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
        #expect(words == OpsRefusalCopy.unexpectedFailure, "the shared plain fallback: \(words)")
    }

    @Test func theBookFacesSayThePlainFallback() {
        let words = ReadingsViewModel.message(UnwordedFailure())
        #expect(!words.contains("SQLite") && !words.contains("disk I/O") && !words.contains("SELECT"),
                "no interpolated error text: \(words)")
        #expect(!words.contains("Operation failed"), "the retired raw prefix is gone: \(words)")
        #expect(words == OpsRefusalCopy.unexpectedFailure, "the shared plain fallback: \(words)")
    }
}
