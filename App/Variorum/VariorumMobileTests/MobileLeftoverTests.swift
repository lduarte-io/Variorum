//
//  MobileLeftoverTests.swift
//  VariorumMobileTests
//
//  VX-1327 on the phone (notes/plans/vx-1323/design.md §8): the phone has no
//  rule editor and no lanes settings, so it gets the name a deleted tag had
//  wherever it already lists a rule's tags (the shelf row, Book Details), and
//  a gathering that can never show a note says why on its page; its existing
//  Delete Gathering door (Book Details, the shelf row) is the way out.
//  Red on old: the row left a deleted term out, and the page said "No notes
//  in this book yet." whatever the cause.
//

import Foundation
import GRDB
import Testing
import VariorumCore
@testable import VariorumMobile

@MainActor
@Suite("VX-1327 — a deleted tag's leftover on the phone")
struct MobileLeftoverTests {
    private func gathering(_ id: String, spec: String?, archived: Bool = false) -> Queries.ShelfBook {
        let epoch = Date(timeIntervalSince1970: 1_782_864_000)
        return Queries.ShelfBook(
            reading: Reading(
                id: id, name: id, kind: .gathering, querySpec: spec,
                archivedAt: archived ? epoch : nil, createdAt: epoch, updatedAt: epoch),
            postCount: 0, sectionCount: 0)
    }

    @Test func theRowNamesADeletedTermByTheNameItHad() throws {
        let walks = gathering("walks", spec: nil)
        let names: [String: [StoredTagName]] = [
            walks.reading.id: [.live(path: "outdoors/garden"), .deleted(path: "outdoors/walk"), .unknown],
        ]
        let tags = MobileShelfFaces.tagNames(for: walks, curatedTags: [:], ruleNames: names)
        #expect(MobileShelfFaces.meta(for: walks, tagNames: tags, isDaily: false)
                == "gathering · #garden #walk (deleted) (deleted tag)")
        #expect(MobileShelfFaces.tagPaths(for: walks, curatedTags: [:], ruleTags: [walks.reading.id: ["books"]])
                == ["books"], "the live-paths form is unchanged")
    }

    @Test func theRowReadsTheStoresDeletedTermThroughTheOneRead() async throws {
        try await withEditorWorld { session, db in
            let ops = session.operations
            let walk = try ops.createTag(name: "walk")
            let garden = try ops.createTag(name: "garden")
            let reading = try ops.createReading(
                name: "outdoors", kind: .gathering,
                querySpec: try RuleGrammar.encode(.or([.tag(garden.id), .tag(walk.id)])))
            try ops.deleteTag(walk.id, removing: .empty)
            let names = try await db.read { try Queries.ruleTagNames($0) }
            #expect(names[reading.id] == [.live(path: "garden"), .deleted(path: "walk")])
        }
    }

    @Test func thePageSaysWhyAGatheringCanNeverShowANote() {
        let dead = Queries.RuleStanding(canNeverMatch: true, collects: false, deadTags: [.deleted(path: "walk")], isLeftover: true)
        #expect(MobileBookViewModel.neverMatchesLine(gathering("walks", spec: nil).reading, standing: dead)
                == "This gathering can never show a note: a tag its rule needs, #walk, was deleted.")
        #expect(MobileBookViewModel.neverMatchesLine(gathering("walks", spec: nil, archived: true).reading,
                                                     standing: dead) == nil, "an archived one says it is archived")
        #expect(MobileBookViewModel.neverMatchesLine(gathering("walks", spec: nil).reading, standing: .none) == nil)
        var book = gathering("a book", spec: nil).reading
        book.kind = .book
        #expect(MobileBookViewModel.neverMatchesLine(book, standing: dead) == nil)
    }
}
