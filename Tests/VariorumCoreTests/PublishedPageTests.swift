import Foundation
import Testing
@testable import VariorumCore

/// The reader's page the Mac carries, and a published file put into it
/// (`Domain/PublishedPage.swift`): the page is the one that was handed over,
/// what stands in the slot is the file's exact bytes, no other byte moves, and
/// nothing is made of a file or a page that is not what it has to be.
@Suite("The published file: the page it rides in")
struct PublishedPageTests {
    private func carried() throws -> Data {
        try #require(PublishedPage.carried, "the page is not in this build, or is not the one handed over")
    }

    // MARK: - The page as handed over

    @Test func thePageIsTheOneThatWasHandedOver() throws {
        let page = try carried()
        // Written here a second time, from the handover's own table.
        #expect(page.count == 34_290)
        #expect(page.sha256 == "03729a5da26dd7775069ced94b13dca7e03faef16353a7cf17a0bf946b649f24")
        let text = String(decoding: page, as: UTF8.self)
        #expect(Data(text.utf8) == page)
        func count(_ words: String) -> Int { text.components(separatedBy: words).count - 1 }
        #expect(count(#"<script type="application/octet-stream" id="variorum-edition">"#) == 1)
        #expect(count(#"<script type="application/octet-stream" id="variorum-edition"></script>"#) == 1)
        #expect(count(#"<meta name="variorum-reader" content="0.1.3">"#) == 1 && count("variorum-reader") == 1)
        #expect(PublishedPage.version == "0.1.3")

        // It brings along nothing of a piece, of the machine it was built on,
        // or of any place it could ask for something.
        typealias P = PublishingExample
        for words in [P.a, P.b, P.c, P.d, P.e, "The porter has gone home.", "Platform", "/Users/", "http://", "https://"] {
            #expect(count(words) == 0, "\(words)")
        }
    }

    @Test func aPageWithAnotherByteIsNotThePage() throws {
        var page = try carried()
        #expect(PublishedPage.isThePage(page))
        page[page.count / 2] ^= 1
        #expect(!PublishedPage.isThePage(page))
        #expect(!PublishedPage.isThePage(page.dropLast()) && !PublishedPage.isThePage(Data()))
    }

    // MARK: - A file in it

    /// A published file of one passage with these words.
    private func file(_ text: String) throws -> Data {
        try VariorumFile.data(for: VariorumFile.Published(
            title: "Une pièce", opening: "r1", passages: [.init(id: "p1", takes: [.init(id: "p1a", text: text)])],
            readings: [.init(id: "r1", name: "Original", picks: [:])]))
    }

    private func expectCarries(_ data: Data, _ location: SourceLocation = #_sourceLocation) throws {
        let page = try carried()
        let made = try PublishedPage.carrying(data, in: page)
        let slot = try FilledPage(made)
        #expect(slot.held == data, sourceLocation: location)
        #expect(slot.emptied == page, "a byte outside the slot moved", sourceLocation: location)
        // The standard alphabet with its padding, on one line.
        #expect(slot.spelled.wholeMatch(of: /[A-Za-z0-9+\/]*={0,2}/) != nil, sourceLocation: location)
        #expect(slot.spelled.count == (data.count + 2) / 3 * 4, sourceLocation: location)
        #expect(made.count == page.count + slot.spelled.count, sourceLocation: location)
    }

    @Test func theSlotHoldsTheFilesExactBytesAndNoOtherByteMoves() throws {
        for number in 1...4 {
            try expectCarries(try withLibrary(seed: 160) { ops, db, _ in try PublishingExample(number, ops, db).data() })
        }
        // Each length a last group of base64 can have, and words that would
        // close the slot or open another if they stood in the page as they are.
        for text in ["a", "ab", "abc", "</script>", String(decoding: PublishedPage.slotOpens, as: UTF8.self), "Été 💡\n\n\u{2028}", ""] {
            try expectCarries(try file(text))
        }
        // The bytes as they are, not as the Mac would write the piece again: a
        // mark at the start, other spacing, a field no one knows.
        let odd = Data("\u{FEFF}".utf8) + Data(#"{ "kind":"published","variorum":1, "later":[1], "opening":"r","passages":[], "readings":[{"id":"r","name":"A","picks":{}}] }"#.utf8)
        #expect(try VariorumFile.data(for: VariorumFile.published(from: odd)) != odd)
        try expectCarries(odd)
    }

    // MARK: - Nothing is made

    @Test(arguments: RefusedFile.all + [.working])
    func aMarkedFileIsRefusedAndNoPageIsMade(file: RefusedFile) throws {
        let page = try carried()
        #expect(throws: PublishedPage.Failure.refused(file.failure)) { try PublishedPage.carrying(file.data, in: page) }
        let says = file.failure.pageRefusal
        #expect(says.hasSuffix("No web page was made.") && !says.contains("imported"))
        #expect(!says.contains(file.mark) && !says.contains(file.kind + "”"), "\(says)")
    }

    @Test func aRefusalSaysWhatWasFoundAndNeverSpeaksOfImporting() {
        typealias Failure = VariorumFile.Failure
        for (failure, says) in [
            (Failure.unsupportedKind("working"), "The file is a working copy, and a published file was asked for. No web page was made."),
            (.unsupportedKind("almanac"), "The file is a kind of Variorum file this Variorum does not know. No web page was made."),
            (.unsupportedVersion(7), "The file was made by a newer Variorum. No web page was made."),
            (.notAVariorumFile, "The file is not a Variorum file. No web page was made."),
            (.passageWithoutTake(passage: "p1"), "The file is damaged: a passage has no take. No web page was made."),
        ] { #expect(failure.pageRefusal == says) }
    }

    @Test func aPageWithoutExactlyOneEmptySlotMakesNothing() throws {
        let page = try carried(), data = try file("One.")
        let text = String(decoding: page, as: UTF8.self)
        let opens = #"<script type="application/octet-stream" id="variorum-edition">"#
        func changed(_ slot: String, _ other: String) -> Data {
            Data(text.replacingOccurrences(of: slot, with: other).utf8)
        }
        for (what, other) in [
            ("no tag", changed(opens, "<script>")),
            ("another spelling of it", changed(opens, #"<script id="variorum-edition" type="application/octet-stream">"#)),
            ("the slot twice", changed(opens + "</script>", opens + "</script>" + opens + "</script>")),
            ("the tag again at the end", page + Data(opens.utf8)),
            ("a space in the slot", changed(opens, opens + " ")),
            ("the slot never closed", Data(text.components(separatedBy: opens)[0].utf8) + Data(opens.utf8)),
            ("a file in it already", try PublishedPage.carrying(data, in: page)),
            ("nothing", Data()),
        ] {
            #expect(throws: PublishedPage.Failure.noSlot, "\(what)") { try PublishedPage.carrying(data, in: other) }
        }
    }
}

extension PublishedPageTests {
    /// No road hands the page a file from disk: the type is the module's own,
    /// so nothing in the app can name it, and in the module one act does, with
    /// the bytes it has just built.
    @Test func onlyThePublishingActPutsAFileInThePage() throws {
        let sources = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appending(path: "Sources")
        let walker = try #require(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        var callers: [String] = [], opened: [String] = []
        for case let url as URL in walker where url.pathExtension == "swift" {
            let code = try String(contentsOf: url, encoding: .utf8).split(separator: "\n")
                .filter { !$0.drop(while: \.isWhitespace).hasPrefix("//") }
            if code.contains(where: { $0.contains("PublishedPage.") }) { callers.append(url.lastPathComponent) }
            if url.lastPathComponent == "PublishedPage.swift" { opened = code.filter { $0.contains("public ") }.map(String.init) }
        }
        #expect(callers == ["PublishedEdition.swift"])
        #expect(opened.isEmpty, "the page is opened to the app: \(opened)")
    }
}

/// A page with a file in it, taken apart by the lines agreed with the reader's
/// side and by none of the code under test.
struct FilledPage {
    /// What stands in the slot, as it is spelled there, and decoded.
    let spelled: String
    let held: Data
    /// The page with that taken out again.
    let emptied: Data

    init(_ page: Data) throws {
        let parts = String(decoding: page, as: UTF8.self)
            .components(separatedBy: #"<script type="application/octet-stream" id="variorum-edition">"#)
        try #require(parts.count == 2, "the slot is not there once")
        let closes = try #require(parts[1].range(of: "</script>"))
        spelled = String(parts[1][..<closes.lowerBound])
        held = try #require(Data(base64Encoded: spelled), "the slot is no base64")
        emptied = Data((parts[0] + #"<script type="application/octet-stream" id="variorum-edition">"# + parts[1][closes.lowerBound...]).utf8)
    }
}
