//
//  PublishActTests.swift
//  VariorumTests
//
//  Publish…, what it saves: the file is the bytes the sheet showed, and with the
//  web page ticked the page carries the same bytes; a name already in the
//  folder is asked about once; a cancel says nothing; a failed write says why;
//  and only a saved edition is remembered. Every panel and every write goes
//  through the act's own seam (`PublishAct.Desk`).
//

import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("Publish… saves what its sheet showed")
struct PublishActTests {
    /// Every answer the act asks for, and what it asked.
    @MainActor
    private final class Clerk {
        var save: URL?
        var folder: URL?
        var replaces = true
        private(set) var offered: [String] = []
        private(set) var foldersAsked = 0
        private(set) var replacing: [[String]] = []
        /// Writes to a name in here fail as the system's own would.
        var refusing: Set<String> = []

        var desk: PublishAct.Desk {
            let refusing = refusing
            return PublishAct.Desk(
                saveFile: { self.offered.append($0); return self.save },
                chooseFolder: { self.foldersAsked += 1; return self.folder },
                replace: { names, _ in self.replacing.append(names); return self.replaces },
                write: { data, url in
                    if refusing.contains(url.lastPathComponent) { throw CocoaError(.fileWriteOutOfSpace) }
                    try data.write(to: url, options: .atomic)
                })
        }
    }

    private func scratch() throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("publish-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    private func names(in folder: URL) throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: folder.path).sorted()
    }

    /// The poem's sheet, opened and settled.
    private func open(
        _ poem: PublishedPoem, _ session: AppSession, _ memory: PublishMemoryStore
    ) async throws -> PublishModel {
        let offer = try #require(await PublishAct.offer(postID: poem.post, session: session, memory: memory))
        let model = PublishModel(offer, pause: .zero)
        await model.settled()
        return model
    }

    /// The sheet's take of these words.
    private func set(_ words: String, ticked: Bool, in model: PublishModel) async throws {
        for passage in model.passages {
            guard let take = passage.takes.first(where: { $0.text == words }) else { continue }
            model.set(take, in: passage, ticked: ticked)
            await model.settled()
            return
        }
        Issue.record("no take reads “\(words)”")
    }

    // MARK: - The files

    @Test func theFileIsTheBytesTheSheetShowed() async throws {
        try await withPublishMemory { memory in
            try await withPublishSession { session in
                let poem = try await PublishedPoem.write(in: session)
                let model = try await open(poem, session, memory)
                try await set("Nobody meets the last train.", ticked: false, in: model)
                try await session.database.write { try $0.execute(sql: "DELETE FROM sync_outbox") }
                model.publish()
                let order = try #require(model.order)
                #expect(order.edition == model.face?.edition && order.choices == model.choices && !order.withPage)

                // The note goes on after the sheet opened. What is saved does not.
                try await session.runner.run { try $0.autosave(poem.moth, text: "A later opening.", charDelta: 9) }
                try await session.database.write { try $0.execute(sql: "DELETE FROM sync_outbox") }

                let clerk = Clerk(), folder = try scratch()
                clerk.save = folder.appendingPathComponent("Sent.edition.json")
                await PublishAct.publish(order, of: model.offer, session: session, memory: memory, desk: clerk.desk)
                #expect(clerk.offered == ["Platform.edition.json"] && clerk.foldersAsked == 0 && clerk.replacing.isEmpty)
                #expect(try names(in: folder) == ["Sent.edition.json"])
                let saved = try Data(contentsOf: folder.appendingPathComponent("Sent.edition.json"))
                #expect(saved == order.edition.data)
                let piece = try VariorumFile.published(from: saved)
                #expect(piece.passages.map { $0.takes.map(\.text) } == [
                    ["A moth rests on the timetable.", "The timetable flutters."], [PublishedPoem.middleWords],
                    ["Your train is early.", "I am late."],
                ])
                #expect(piece.readings.map(\.name) == ["Original", "Night"])
                #expect(session.status.spoken?.text == "Published \u{201C}Sent.edition.json\u{201D}.")
                #expect(session.status.spoken?.kind == .receipt)
                let queued = try await session.database.read {
                    try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM sync_outbox")
                }
                #expect(queued == 0, "publishing writes no row")
            }
        }
    }

    @Test func withThePageTickedBothAreSavedAndThePageHoldsTheSameBytes() async throws {
        try await withPublishMemory { memory in
            try await withPublishSession { session in
                let model = try await open(try await PublishedPoem.write(in: session), session, memory)
                model.withPage = true
                model.publish()
                let order = try #require(model.order)
                let clerk = Clerk(), folder = try scratch()
                clerk.folder = folder
                await PublishAct.publish(order, of: model.offer, session: session, memory: memory, desk: clerk.desk)
                #expect(clerk.offered.isEmpty && clerk.foldersAsked == 1 && clerk.replacing.isEmpty)
                #expect(try names(in: folder) == ["Platform.edition.json", "Platform.html"])
                let edition = try Data(contentsOf: folder.appendingPathComponent("Platform.edition.json"))
                let page = try Data(contentsOf: folder.appendingPathComponent("Platform.html"))
                #expect(edition == order.edition.data)
                #expect(publishedPageHolds(page) == edition)
                #expect(session.status.spoken?.text
                    == "Published \u{201C}Platform.edition.json\u{201D} and \u{201C}Platform.html\u{201D}.")
                #expect(session.status.spoken?.kind == .receipt)
            }
        }
    }

    /// One ask names everything that is there, and Cancel leaves it all as it
    /// was.
    @Test func whatIsAlreadyThereIsAskedAboutOnce() async throws {
        try await withPublishMemory { memory in
            try await withPublishSession { session in
                let model = try await open(try await PublishedPoem.write(in: session), session, memory)
                model.withPage = true
                model.publish()
                let order = try #require(model.order)
                let clerk = Clerk(), folder = try scratch(), old = Data("mine".utf8)
                let edition = folder.appendingPathComponent("Platform.edition.json")
                let page = folder.appendingPathComponent("Platform.html")
                clerk.folder = folder
                clerk.replaces = false
                try old.write(to: page)
                await PublishAct.publish(order, of: model.offer, session: session, memory: memory, desk: clerk.desk)
                #expect(clerk.replacing == [["Platform.html"]])
                #expect(try names(in: folder) == ["Platform.html"] && Data(contentsOf: page) == old)
                #expect(session.status.spoken == nil && memory.memory(for: model.offer.postID) == nil)

                try old.write(to: edition)
                clerk.replaces = true
                await PublishAct.publish(order, of: model.offer, session: session, memory: memory, desk: clerk.desk)
                #expect(clerk.replacing == [["Platform.html"], ["Platform.edition.json", "Platform.html"]])
                #expect(try Data(contentsOf: edition) == order.edition.data && Data(contentsOf: page) == order.edition.page)
            }
        }
    }

    @Test(arguments: [false, true])
    func aCancelSavesNothingSaysNothingAndRemembersNothing(withPage: Bool) async throws {
        try await withPublishMemory { memory in
            try await withPublishSession { session in
                let model = try await open(try await PublishedPoem.write(in: session), session, memory)
                model.withPage = withPage
                model.publish()
                let clerk = Clerk()
                await PublishAct.publish(
                    try #require(model.order), of: model.offer, session: session, memory: memory, desk: clerk.desk)
                #expect(clerk.offered.count + clerk.foldersAsked == 1)
                #expect(session.status.spoken == nil && memory.memory(for: model.offer.postID) == nil)
            }
        }
    }

    // MARK: - A write that fails

    @Test(arguments: [false, true])
    func anEditionThatWillNotWriteSaysWhyAndIsNotRemembered(withPage: Bool) async throws {
        try await withPublishMemory { memory in
            try await withPublishSession { session in
                let model = try await open(try await PublishedPoem.write(in: session), session, memory)
                model.withPage = withPage
                model.publish()
                let clerk = Clerk(), folder = try scratch()
                clerk.save = folder.appendingPathComponent("Platform.edition.json")
                clerk.folder = folder
                clerk.refusing = ["Platform.edition.json"]
                await PublishAct.publish(
                    try #require(model.order), of: model.offer, session: session, memory: memory, desk: clerk.desk)
                #expect(session.status.spoken?.kind == .refusal)
                #expect(session.status.spoken?.text == NoteExport.couldNotWrite(
                    fileName: "Platform.edition.json", reason: CocoaError(.fileWriteOutOfSpace).localizedDescription))
                #expect(try names(in: folder).isEmpty, "no page without its edition")
                #expect(memory.memory(for: model.offer.postID) == nil)
            }
        }
    }

    /// The edition is saved and the page is not: both are said, and what went
    /// out is remembered.
    @Test func aPageThatWillNotWriteSaysBothFacts() async throws {
        try await withPublishMemory { memory in
            try await withPublishSession { session in
                let model = try await open(try await PublishedPoem.write(in: session), session, memory)
                model.withPage = true
                model.publish()
                let clerk = Clerk(), folder = try scratch()
                clerk.folder = folder
                clerk.refusing = ["Platform.html"]
                await PublishAct.publish(
                    try #require(model.order), of: model.offer, session: session, memory: memory, desk: clerk.desk)
                #expect(try names(in: folder) == ["Platform.edition.json"])
                let said = try #require(session.status.spoken)
                #expect(said.kind == .refusal)
                #expect(said.text.hasPrefix("Published \u{201C}Platform.edition.json\u{201D}, without its web page."))
                #expect(said.text.contains("Couldn\u{2019}t write \u{201C}Platform.html\u{201D}"))
                #expect(said.text.contains(CocoaError(.fileWriteOutOfSpace).localizedDescription))
                #expect(memory.memory(for: model.offer.postID) != nil)
            }
        }
    }

    // MARK: - What is remembered

    /// The next sheet opens the way the last saved one was left, by the
    /// library's own takes, and points out a take written since.
    @Test func theNextSheetOpensAsTheSavedOneWasLeft() async throws {
        try await withPublishMemory { memory in
            try await withPublishSession { session in
                let poem = try await PublishedPoem.write(in: session)
                let model = try await open(poem, session, memory)
                #expect(model.choices == Publishing.defaults(for: model.offer.note), "nothing is remembered yet")
                try await set("Nobody meets the last train.", ticked: false, in: model)
                model.renameNoteReading("Morning")
                model.open(on: model.readings[1])
                await model.settled()
                model.publish()
                #expect(memory.memory(for: poem.post) == nil, "nothing is remembered before it is saved")
                let clerk = Clerk(), folder = try scratch()
                clerk.save = folder.appendingPathComponent("Platform.edition.json")
                await PublishAct.publish(
                    try #require(model.order), of: model.offer, session: session, memory: memory, desk: clerk.desk)
                #expect(memory.memory(for: poem.post)
                    == Publishing.Memory(model.choices, for: model.offer.note, model.offer.key))

                // The numbering moves: a block is written before the others.
                try await session.runner.run { ops in
                    _ = try ops.newBlock(in: poem.post, text: "Mind the gap.", at: .start, registeringUndo: false)
                    try ops.autosave(try ops.newBlankVariant(poem.opening).id, text: "A third opening.", charDelta: 16)
                }
                let again = try await open(poem, session, memory)
                let unticked = again.passages.flatMap(\.takes).filter { !again.isTicked($0) }.map(\.text)
                #expect(unticked == ["Nobody meets the last train.", ""])
                #expect(again.passages.flatMap(\.takes).filter(again.isAdded).map(\.text) == ["Mind the gap.", "A third opening."])
                #expect(again.name(of: .note) == "Morning" && again.opens(again.readings[1]) && !again.withPage)
                #expect(try await otherNoteRemembersNothing(session, memory))
            }
        }
    }

    private func otherNoteRemembersNothing(_ session: AppSession, _ memory: PublishMemoryStore) async throws -> Bool {
        let other = try await PublishedPoem.write(in: session)
        return memory.memory(for: other.post) == nil
    }

    @Test func whatDoesNotReadIsNothingRemembered() async throws {
        try await withPublishMemory { memory in
            memory.defaults.set(Data("{".utf8), forKey: PublishMemoryStore.key("p"))
            #expect(memory.memory(for: "p") == nil)
        }
    }

    // MARK: - What the sheet opens on

    /// Words still waiting to be written are on the sheet.
    @Test func typingStillPendingIsOnTheSheet() async throws {
        try await withPublishMemory { memory in
            try await withPublishSession { session in
                let poem = try await PublishedPoem.write(in: session)
                // A wait far longer than the test, so nothing but the act lands it.
                let typing = session.autosave(forPost: poem.post, debounce: .seconds(600))
                typing.record(variantID: poem.moth, text: "A moth, still being typed.", charDelta: 3)
                #expect(typing.isUnlanded(poem.moth), "the premise: it is not in the library yet")
                let offer = try #require(await PublishAct.offer(postID: poem.post, session: session, memory: memory))
                #expect(offer.title == "Platform" && offer.note.blocks[0].takes[0].text == "A moth, still being typed.")
                #expect(session.status.spoken == nil)
            }
        }
    }

    @Test func aNoteThatIsGoneIsRefused() async throws {
        try await withPublishMemory { memory in
            try await withPublishSession { session in
                let poem = try await PublishedPoem.write(in: session)
                try await session.runner.run { try $0.deleteContainer(poem.post) }
                #expect(await PublishAct.offer(postID: poem.post, session: session, memory: memory) == nil)
                #expect(session.status.spoken?.kind == .refusal)
            }
        }
    }
}
