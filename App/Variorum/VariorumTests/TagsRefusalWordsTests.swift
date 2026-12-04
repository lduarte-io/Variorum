//
//  TagsRefusalWordsTests.swift
//  VariorumTests (Mac)
//
//  The tag faces' refusal words (`TagsViewModel.message`) — every tag face
//  reads them (Settings ▸ Tags' line, the masthead cluster, the Library and
//  the Pool's tag acts). An operations-layer refusal the faces have no words
//  of their own for is said in the shared refusal table's words where the
//  table has them, never as a raw enum case; one the table does not word
//  keeps the Mac's shipped last resort (`VM62MacRefusalWordsPinTests`).
//
//  ORACLE: the operation's own refusal, reached through the face's road —
//  a custom colour outside 24 bits, which `Operations.setTagColor` refuses as
//  `invalidTint` before anything is written. The line the model shows is the
//  table's sentence for that very error, and it names no case.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withRefusalWorld<T>(
    _ body: @MainActor (AppSession, AppDatabase) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

@MainActor
@Suite("The tag faces say a worded operation refusal in the table's words, never a raw case", .serialized)
struct TagsRefusalWordsTests {
    @Test func aColourTheOperationRefusesIsSaidInTheTablesWords() async throws {
        try await withRefusalWorld { session, db in
            let tag = try session.operations.createTag(name: "monday")
            let outOfRange = TagColorChoice.custom(0x1_000_000)

            var thrown: Error?
            do { try session.operations.setTagColor(tag.id, outOfRange) } catch { thrown = error }
            let refusal = try #require(thrown)
            guard case OperationError.invalidTint? = refusal as? OperationError else {
                Issue.record("the operation refuses an out-of-range colour as invalidTint: \(refusal)")
                return
            }

            let model = TagsViewModel(session: session)
            await model.setTagColor(tag.id, outOfRange)
            let said = try #require(model.lastError, "the refusal is spoken on the pane's line")
            #expect(!said.contains("invalidTint"), "never the raw case: \(said)")
            #expect(said == OpsRefusalCopy.message(for: refusal), "the shared table's sentence: \(said)")
            #expect(try await db.read { try String.fetchOne($0, sql: "SELECT color FROM tag") } == nil,
                    "nothing was written")
        }
    }

    /// The tag faces' own sentences stand as they were.
    @Test func theTagFacesOwnWordsAreUnchanged() {
        #expect(TagsViewModel.message(OperationError.invalidTagName(name: "a/b"))
                == "Tag names can't be empty or contain \u{201C}/\u{201D}.")
        #expect(TagsViewModel.message(OperationError.duplicateTagPath(path: "work"))
                == "A tag named \u{201C}work\u{201D} already exists.")
        #expect(TagsViewModel.message(OperationError.tagNotFound(id: "x")) == "That tag no longer exists.")
    }
}
