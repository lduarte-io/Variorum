//
//  PublishDoorTests.swift
//  VariorumTests
//
//  Publish…, its door (P-1, P-2): declared once and drawn where it is declared,
//  asked of the window it was pressed in, and answered in words where its sheet
//  has nowhere to open. Every word it says is held against its drawing
//  (`notes/plans/vx-24/sitting-2-the-screens.html` §3).
//

import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("Publish…: its door, its window and its words")
struct PublishDoorTests {
    private static let app = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent()

    // MARK: - The door

    @Test func theDoorIsDeclaredOnceAndDrawnRightAfterExportWorkingCopy() {
        let door = CapabilityRegistry.capability(.publish)
        let note = CapabilityRegistry.capability(.exportNote)
        #expect(door.verb == "Publish\u{2026}")
        #expect(door.scope == .post && door.shortcutLabel == nil)
        #expect(door.doors == [.menuBar, .palette, .bottomBar])
        for listed in [
            CapabilityRegistry.all.map(\.id), EditorCommands.menuRendered, ShellActions.paletteActs,
            CommitBar.renderedCapabilities, TakesBottomBar.renderedCapabilities,
        ] {
            #expect(listed.firstIndex(of: .exportWorkingCopy).map { listed[$0 + 1] } == .publish)
        }
        for context in [
            CapabilityContext(mode: .write), CapabilityContext(mode: .takes), CapabilityContext(mode: .read),
            CapabilityContext(mode: nil, writeEditorAttached: true), CapabilityContext(mode: nil),
        ] {
            #expect(door.availability(context) == note.availability(context))
        }
        #expect(door.availability(CapabilityContext(mode: nil)) == .unavailable)
    }

    /// File's and ⌘K's act with no note in reach says so, and asks nothing of
    /// the window.
    @Test func withNoNoteInReachTheDoorSpeaks() async throws {
        try await withPublishSession { session in
            let window = ShellRouter()
            ShellActions(session: session, shell: window).publish()
            #expect(window.publishRequest == nil)
            #expect(session.status.spoken?.text == PublishCopy.unavailableNote)
            #expect(session.status.spoken?.kind == .refusal)
        }
    }

    /// A door asks its own window's router, and every press is a new request.
    @Test func aDoorAsksItsOwnWindow() throws {
        let one = ShellRouter(), other = ShellRouter()
        PublishDoor(router: one).open("p")
        let first = try #require(one.publishRequest)
        #expect(first.postID == "p" && other.publishRequest == nil && one.workingCopyRequest == nil)
        PublishDoor(router: one).open("p")
        #expect(one.publishRequest != first)
        #expect(PublishDoor(router: one) == PublishDoor(router: one))
        #expect(PublishDoor(router: one) != PublishDoor(router: other))
    }

    @Test func bothKindsOfWindowPresentTheSheet() throws {
        for window in ["RootView.swift", "Workspace/NoteWindowView.swift"] {
            let source = try String(
                contentsOf: Self.app.appendingPathComponent("Variorum/" + window), encoding: .utf8)
            #expect(source.components(separatedBy: ".publishing(").count == 2, "\(window) presents it once")
        }
    }

    // MARK: - Who shows the sheet

    /// One press, answered: the model for the window's own sheet, or nil.
    private func adopt(
        _ post: String, _ session: AppSession, window: UUID, sheetIsUp: Bool = false, handed: @escaping () -> Void = {}
    ) async throws -> PublishModel? {
        try await withPublishMemory { memory in
            await PublishPresentation.adopt(
                postID: post, session: session, window: window, memory: memory, sheetIsUp: { sheetIsUp },
                compose: { _ in
                    handed()
                    return PaletteOverPanel(view: AnyView(EmptyView()), afterDismiss: {})
                })
        }
    }

    @Test func theWindowShowsItAndASecondOneIsRefusedInWords() async throws {
        try await withPublishSession { session in
            let poem = try await PublishedPoem.write(in: session), window = UUID()
            let model = try #require(try await adopt(poem.post, session, window: window))
            #expect(model.offer.postID == poem.post && session.status.spoken == nil)
            #expect(try await adopt(poem.post, session, window: window, sheetIsUp: true) == nil)
            #expect(session.status.spoken?.text == PublishCopy.alreadyOpen && session.status.spoken?.kind == .refusal)
        }
    }

    /// Write's take panel shows the sheet over itself. With the ⌘K palette, or
    /// another sheet, already standing there the press is refused in words, and
    /// another window's panel changes nothing.
    @Test func overTheTakePanelItIsHandedOnOrRefusedInWords() async throws {
        try await withPublishSession { session in
            let poem = try await PublishedPoem.write(in: session), window = UUID(), commands = session.commandRouter
            commands.activeWindowID = { window }
            var presented = 0, handed = 0
            let panel = commands.attachWriteTakesPanel(presentPalette: { _ in presented += 1 })

            #expect(try await adopt(poem.post, session, window: UUID()) != nil, "another window has no panel")
            #expect(try await adopt(poem.post, session, window: window, handed: { handed += 1 }) == nil)
            #expect(presented == 1 && session.status.spoken == nil)
            #expect(commands.paletteOverWriteTakesPanel(inWindow: window), "the premise: it stands there now")

            handed = 0
            #expect(try await adopt(poem.post, session, window: window, handed: { handed += 1 }) == nil)
            #expect(presented == 1 && handed == 0)
            #expect(session.status.spoken?.text == PublishCopy.somethingOverTheTakes)
            #expect(session.status.spoken?.kind == .refusal)

            commands.writeTakesPanelPaletteDismissed(panel)
            #expect(try await adopt(poem.post, session, window: window) == nil)
            #expect(presented == 2, "once that has gone the sheet comes")
        }
    }

    // MARK: - The page's one road

    /// The reader's page is only ever made of a file built in the same act, so
    /// nothing of the app may reach the step that fills it: core keeps the step
    /// to itself, and no app source goes round that or fills a page by hand.
    @Test func noAppSourceCanPutAFileFromDiskInThePage() throws {
        var scanned = 0
        for root in ["Variorum", "Shared", "VariorumMobile"] {
            let folder = Self.app.appendingPathComponent(root)
            let files = try #require(FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil))
            for case let file as URL in files where file.pathExtension == "swift" {
                scanned += 1
                let source = try String(contentsOf: file, encoding: .utf8)
                for closed in [
                    "@testable import VariorumCore", "id=\"variorum-edition\"", "variorum-reader.html",
                    "\"variorum-reader\"", "PublishedPage",
                ] {
                    #expect(!source.contains(closed), "\(file.lastPathComponent): \(closed)")
                }
            }
        }
        #expect(scanned > 300, "the walk reaches the app (\(scanned) files)")
    }

    // MARK: - The words

    @Test func theDrawnLinesAreWhatTheSheetSays() throws {
        typealias Copy = PublishCopy
        #expect(Copy.title(noteTitle: "Platform") == "Publish \u{201C}Platform\u{201D}")
        #expect(Copy.lead == "Saves a file for readers. Nothing is uploaded. "
            + "Readers can change any passage to any take you leave ticked.")
        #expect(Copy.readingsAside == "a reader can always return to one" && Copy.noteReading == "the note as it reads now")
        #expect(Copy.lensReading == "your Lens" && Copy.opensHere == "opens here" && Copy.rename == "rename")
        #expect(Copy.takes(2) == "2 takes" && Copy.oneTakeAlwaysIn == "1 take, always in")
        #expect(Copy.readBy(["Original", "Night"]) == "Original \u{00B7} Night" && Copy.noReading == "no reading picks it")
        #expect(Copy.blankTakeStartsUnticked == "a blank take \u{00B7} starts unticked")
        #expect(Copy.label("night") == "label: night" && Copy.pickedBy(["Night"]) == "Night picked this")
        #expect(Copy.remembers == "The next time you publish this note, the sheet opens the way you left it, "
            + "and points out any take added since.")
        #expect(Copy.previewHeader == "What a reader gets"
            && Copy.previewAside == "the reader\u{2019}s own page, showing this file")
        #expect(Copy.pageTick == "Also save a web page with the reader built in")
        #expect(Copy.pageIs == "Anyone can open it by double-clicking, with no internet. Nothing is uploaded.")
        #expect(Copy.published(["Platform.edition.json"]) == "Published \u{201C}Platform.edition.json\u{201D}.")

        let edition = try Publishing.edition(of: PublishValue.poem, Publishing.defaults(for: PublishValue.poem))
        #expect(Copy.inTheFile(edition.inventory) == "The title \u{00B7} 3 passages \u{00B7} 6 takes \u{00B7} 2 readings")
        #expect(Copy.leftOut(edition.inventory.leftOut)
            == "1 blank take \u{00B7} 3 block names \u{00B7} the book and every other note",
            "a count of nothing is left off")
    }

    /// Everything a note can hold that stays behind, by its number; and each
    /// callout frame that goes out, as the file has it.
    @Test func whatIsLeftOutIsCountedAndAFrameIsNamed() throws {
        typealias Copy = PublishCopy
        var note = PublishValue.poem
        note.tagPaths = ["poems", "night"]
        note.floatingNotes = "Read it aloud."
        note.references = [VariorumFile.Reference(address: "https://example.com")]
        note.blocks[1].callout = BlockPresentation(color: "blue", emoji: "\u{1F56F}")
        note.blocks[2].comments = [
            VariorumFile.Comment(id: "m1", text: "Too neat?", written: Date(timeIntervalSince1970: 0)),
        ]
        note.blocks[2].takes[1].label = "night"
        note.blocks[2].takes[0].commits = [
            VariorumFile.Commit(id: "c1", text: "Early.", kind: .manual, made: Date(timeIntervalSince1970: 0)),
        ]
        note.blocks[2].takes.append(VariorumFile.Take(id: "aside", text: "Kept aside.", archived: true))
        var choices = Publishing.defaults(for: note)
        choices.takes.remove("b2t2")
        choices.readings.remove(.lens("l0"))
        let inventory = try Publishing.edition(of: note, choices).inventory
        #expect(Copy.leftOut(inventory.leftOut) == [
            "1 take you unticked", "1 blank take", "1 reading", "1 comment", "the note\u{2019}s floating notes",
            "1 commit", "1 archived take", "2 tags", "3 block names", "1 take label", "1 link to a web page",
            "the book and every other note",
        ].joined(separator: " \u{00B7} "))
        let frame = try #require(inventory.passages[1].callout)
        #expect(Copy.callout(frame, on: "Middle") == "A callout frame on Middle: callout, blue, \u{1F56F}")
        #expect(!Copy.leftOut(inventory.leftOut).contains("Too neat"))
    }

    /// Several names in a sentence, and a page this build does not have.
    @Test func whatStopsPublishingIsSaidPlainly() {
        typealias Copy = PublishCopy
        func says(_ stop: Publishing.Stop) -> String {
            Copy.stop(stop, lenses: [.lens("l0"), .lens("l1")], passage: { "Passage \($0)" }, words: { "The \($0)." })
        }
        #expect(says(.refused(.noTakeTicked(blocks: ["1", "2"]))) == "No take is ticked in Passage 1 and Passage 2. "
            + "Every passage needs one.")
        #expect(says(.refused(.everyTakeArchived(blocks: ["1", "2", "3", "4", "5"])))
            == "Every take of \u{201C}The 1.\u{201D}, \u{201C}The 2.\u{201D}, \u{201C}The 3.\u{201D} and 2 more is archived. "
                + "Bring a take of each back, then publish.")
        #expect(says(.refused(.readingWithoutName(readings: [.lens("l0"), .lens("l1")])))
            == "Lens 1 and Lens 2 in the list of readings have no name readers can see. Name them in Lenses, or untick them.")
        // Each of the rest has a sentence of its own that ends, and quotes no id.
        let rest: [Publishing.Stop] = [
            .refused(.noReadingTicked), .refused(.openingNotTicked), .refused(.noteReadingWithoutName),
            .refused(.nothingToPublish), .refused(.notOffered("t9")), .nullCharacter(at: "passages[0].takes[1].text"),
            .fault(.noPage), .fault(.fileNotWritten), .fault(.fileRefused(.noReading)),
        ]
        let sentences = rest.map(says)
        #expect(Set(sentences).count == rest.count)
        for sentence in sentences {
            #expect(sentence.hasSuffix(".") && !sentence.contains("t9") && !sentence.contains("passages["), "\(sentence)")
        }
        #expect(Copy.alreadyThere(["A.html"], folder: "Desk") == "\u{201C}A.html\u{201D} is already in \u{201C}Desk\u{201D}.")
    }
}
