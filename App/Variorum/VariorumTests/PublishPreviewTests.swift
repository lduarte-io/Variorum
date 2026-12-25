//
//  PublishPreviewTests.swift
//  VariorumTests
//
//  The publish sheet's preview: where the reader's page may go in it, what a
//  link in a take does, and the page itself in a web view, with no browser ever
//  asked to open anything.
//

import Foundation
import Testing
import VariorumCore
import WebKit
@testable import Variorum

@MainActor
@Suite("The publish sheet's preview: the reader's page in a web view")
struct PublishPreviewTests {
    private typealias Rule = PublishPreviewRule

    // MARK: - Where it may go

    private func answer(
        _ address: String, _ kind: WKNavigationType = .other, newWindow: Bool = false, mainFrame: Bool = true,
        owed: Bool = false
    ) -> Rule.Answer {
        Rule.answer(
            to: URL(string: address), kind: kind, inNewWindow: newWindow, inMainFrame: mainFrame, pageOwed: owed)
    }

    @Test func theFirstLoadAndAMoveToAReadingPassAndNothingElseDoes() {
        #expect(answer("about:blank", owed: true) == .go)
        #expect(answer("about:blank#reading=r2") == .go && answer("about:blank#reading=r2", .linkActivated) == .go)

        // The page's own address again, when the app has loaded nothing.
        #expect(answer("about:blank") == .stay && answer("about:blank", .linkActivated) == .stay)
        // Back, forward, a reload and a form, wherever they lead.
        for kind in [WKNavigationType.backForward, .reload, .formSubmitted, .formResubmitted] {
            #expect(answer("about:blank", kind, owed: true) == .stay)
            #expect(answer("about:blank#reading=r2", kind) == .stay)
        }
        for address in [
            "https://example.com/", "http://example.com/#reading=r2", "file:///etc/hosts", "about:srcdoc",
            "about:blank#elsewhere", "data:text/html,x", "javascript:void(0)", "variorum://x",
        ] {
            #expect(answer(address) == .stay && answer(address, .linkActivated, owed: true) == .stay, "\(address)")
        }
        #expect(answer("about:blank", mainFrame: false, owed: true) == .stay)
        #expect(Rule.answer(to: nil, kind: .other, inNewWindow: false, inMainFrame: true, pageOwed: true) == .stay)
    }

    @Test func aNewWindowIsTheBrowsersForAWebAddressAndNobodysForAnythingElse() throws {
        for address in ["https://example.com/a?b=1#c", "http://example.com", "HTTPS://EXAMPLE.COM/"] {
            #expect(answer(address, .linkActivated, newWindow: true) == .open(try #require(URL(string: address))))
        }
        for address in [
            "mailto:her@example.com", "file:///etc/hosts", "javascript:void(0)", "about:blank", "about:blank#reading=r2",
            "variorum://x", "data:text/html,x", "/relative",
        ] {
            #expect(answer(address, .linkActivated, newWindow: true, owed: true) == .stay, "\(address)")
        }
    }

    @Test func itsMenuHasNoBackNoForwardAndNoReload() {
        for item in ["GoBack", "GoForward", "Reload", "OpenLink", "DownloadLinkedFile", "Paste"] {
            #expect(!Rule.staysInMenu("WKMenuItemIdentifier\(item)"), "\(item)")
        }
        #expect(!Rule.staysInMenu(nil) && !Rule.staysInMenu("WKMenuItemIdentifierUnheardOf"))
        #expect(Rule.staysInMenu("WKMenuItemIdentifierCopy"))
    }

    // MARK: - The page itself

    /// What the page answers, asked every few hundredths until it is `true`.
    private func comes(_ asked: String, in view: WKWebView) async throws -> Bool {
        for _ in 0..<600 {
            if try await view.evaluateJavaScript(asked) as? Bool == true { return true }
            try await Task.sleep(for: .milliseconds(50))
        }
        return false
    }

    /// The page draws the piece it was handed, from text with no address: it
    /// opens on the opening reading, a press on another reading's name moves to
    /// it and moves the address, a link in a take goes to the opener and leaves
    /// the page where it is, and another edition takes the first one's place.
    @Test(.timeLimit(.minutes(2)))
    func thePageDrawsThePieceAndMovesBetweenItsReadings() async throws {
        var opened: [URL] = []
        let pane = PublishPreviewPane(opener: { opened.append($0) })
        pane.view.frame = CGRect(x: 0, y: 0, width: 480, height: 640)
        let note = PublishValue.note(
            [
                ("Opening", ["A moth rests on the [timetable](https://example.com/times)."]),
                ("Ending", ["Your train is early.", "I am late."]),
            ],
            lenses: [("Night", [1: 1])])
        let edition = try Publishing.edition(of: note, Publishing.defaults(for: note))
        pane.show(edition)

        func reads(_ words: String) -> String { "document.body.innerText.includes(\"\(words)\")" }
        #expect(try await comes(reads("Your train is early."), in: pane.view))
        let first = try await pane.view.evaluateJavaScript("[location.href, document.title].join(' | ')") as? String
        #expect(first?.hasPrefix("about:blank | ") == true && first?.contains("Platform") == true, "\(first ?? "")")
        #expect(try await pane.view.evaluateJavaScript(reads("Download this edition")) as? Bool == false)

        let press = """
            (() => { const link = [...document.querySelectorAll('a')].find(a => a.textContent.trim() === '%@');
                     link?.click(); return link != null; })()
            """
        func pressed(_ words: String) async throws -> Bool {
            try await pane.view.evaluateJavaScript(press.replacingOccurrences(of: "%@", with: words)) as? Bool == true
        }
        #expect(try await pressed("Night"))
        #expect(try await comes(reads("I am late.") + " && !" + reads("Your train is early."), in: pane.view))
        #expect(try await comes("location.href === 'about:blank#reading=r2'", in: pane.view))

        #expect(try await pressed("timetable"))
        for _ in 0..<200 where opened.isEmpty { try await Task.sleep(for: .milliseconds(50)) }
        #expect(opened.map(\.absoluteString) == ["https://example.com/times"])
        #expect(try await pane.view.evaluateJavaScript("location.href") as? String == "about:blank#reading=r2")

        // Two changes, the second before the first has come up.
        var choices = Publishing.defaults(for: note)
        choices.noteReadingName = "Morning"
        pane.show(try Publishing.edition(of: note, choices))
        choices.noteReadingName = "Evening"
        pane.show(try Publishing.edition(of: note, choices))
        #expect(try await comes(reads("Evening") + " && " + reads("Your train is early."), in: pane.view))
        #expect(opened.count == 1)
    }
}
