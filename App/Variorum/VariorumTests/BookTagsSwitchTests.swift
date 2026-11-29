//
//  BookTagsSwitchTests.swift
//  VariorumTests
//
//  **VX-1038 (T-5 / R-1036-39) — the per-book tags switch's face**: the
//  positions in the ruling's order, hidden first — three on a gathering, two on
//  a book (VX-1103, "non-rule tags" offered on gatherings only); each named on
//  the chip and in the menu; the chip's act chooses exactly the picked position. Pure (a
//  value and a closure), so it runs headless too. The memory per book is
//  `BookCardTagsTests`; the positions' pills are `NotePlacingTagsTests` (core).
//

import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1038 — the per-book tags switch's face")
struct BookTagsSwitchTests {
    /// VX-1103 (her ruling): the middle position is "non-rule tags" — the
    /// chip's short form "tags: non-rule" (PROVISIONAL P-1101-B1-1).
    @Test func theChipNamesThePositionInForce() {
        #expect(BookTagsSwitchCopy.chip(.hidden) == "tags: hidden")
        #expect(BookTagsSwitchCopy.chip(.otherTags) == "tags: non-rule")
        #expect(BookTagsSwitchCopy.chip(.allTags) == "tags: all")
    }

    /// VX-1103: a gathering's menu offers the three positions in order, a
    /// book's two — the core rule's offer, worded.
    @Test func theMenuOffersWhatTheReadingsKindOffersInOrder() {
        #expect(BookTagsShown.offered(on: .gathering).map(BookTagsSwitchCopy.row)
                == ["Hidden", "Non-rule tags", "All tags"])
        #expect(BookTagsShown.offered(on: .book).map(BookTagsSwitchCopy.row) == ["Hidden", "All tags"])
    }

    @Test func everyWordIsSentenceCaseAndNamesNoPlatformDoor() {
        let words = BookTagsShown.allCases.flatMap { [BookTagsSwitchCopy.chip($0), BookTagsSwitchCopy.row($0)] }
            + [BookTagsSwitchCopy.help(on: .gathering), BookTagsSwitchCopy.help(on: .book)]
        for word in words {
            #expect(word.uppercased() != word, "no shouty caps: \(word)")
            #expect(!word.contains("TAGS") && !word.contains("ALL"), "\(word)")
            #expect(!word.lowercased().contains("other"), "VX-1103: the rejected word is gone: \(word)")
        }
        for kind in [ReadingKind.gathering, .book] {
            #expect(BookTagsSwitchCopy.help(on: kind).contains("this Mac"), "\(kind): the memory's reach said plainly")
        }
    }

    /// VX-1103: the help line is true for the kind it is drawn on — a
    /// gathering's names the middle position; a book's never mentions a
    /// position it does not offer.
    @Test func theHelpLineSaysWhatIsTrueForItsKind() {
        #expect(BookTagsSwitchCopy.help(on: .gathering).contains("non-rule tags"))
        #expect(BookTagsSwitchCopy.help(on: .gathering).contains("this gathering"))
        #expect(!BookTagsSwitchCopy.help(on: .book).contains("non-rule"))
        #expect(!BookTagsSwitchCopy.help(on: .book).contains("gathering"))
    }

    @Test func theFaceIsAValueAndAClosure() {
        var chosen: [BookTagsShown] = []
        let face = BookTagsSwitch(
            tokens: .fallback(for: .light), position: .otherTags, kind: .gathering,
            choose: { chosen.append($0) })
        #expect(face.position == .otherTags)
        #expect(face.kind == .gathering)
        face.choose(.allTags)
        #expect(chosen == [.allTags])
    }

    @Test func theBookViewDeclaresTheTaggingActItsHeadersRender() {
        #expect(BookView.surfaceCapabilities.contains(.tagNote),
                "the card headers' + and pills' × are the note-tagging act's book renderer (P-1)")
    }
}
