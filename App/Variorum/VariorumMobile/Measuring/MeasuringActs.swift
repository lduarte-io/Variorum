//
//  MeasuringActs.swift
//  VariorumMobile
//
//  VM-297 — WHAT THE EDITOR DID BY ITSELF, AS THE RECORD TELLS IT: the tail's idle
//  clock and the blocks made of it, an edit's road across blocks, a structural
//  flight, what became of the library's own version of the note, the sentence shown,
//  and Takes' answer. This file is compiled into the measuring build only
//  (`MEASURING_BUILD`, the phone target's Debug configuration on the measuring
//  branch).
//
//  Three acts have lines of their own elsewhere and none here: the desync recovery
//  and the identity audit (`STOP`), a change the editor made with its edit processing
//  off (`app write`), and where an edit was routed (on its `change` line).
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, 6.2 items 6 and 9.)
//

#if MEASURING_BUILD

import Foundation
import VariorumCore

/// One act of the editor's own.
nonisolated enum MeasuringAct: Sendable {
    /// The clock that makes blocks of the open tail after a quiet moment.
    case idleSet(milliseconds: Double, tail: Int)
    /// It ran out. Never written for a leaving, which makes the tail's blocks without it.
    case idleFired(marked: NSRange?)
    case idlePutBack(PutBack)
    /// Paragraphs of the tail go to the library to be made blocks; the first few of their texts.
    case sent(CrystallizationPlanner.Kind, paragraphs: Int, texts: [MeasuringText])
    case makingAnswered(refusal: String?, MeasuringWriteTimes)
    /// The library has made them, and the editor has not yet taken them in.
    case made([MeasuringMade])
    /// An edit over a block's edge, refused by the gate, and the road that takes it up. `edges`: the takes it is about to
    /// write, where the road is an edit across blocks.
    case route(question: Int, EditorEditRoute.Route, edges: [MeasuringEdge])
    case flightBegins
    case flightLands(pageHoldsTheLibrary: Bool)
    /// The library's version of the note reached the editor, and what the editor does with it.
    case projection(EditorProjectionPolicy.Decision, delivered: Bool, blocks: Int)
    case said(MeasuringSaid)
    case takes(MeasuringTakes)
    case map(MeasuringMap, after: String)
    case frame(MeasuringFrame)

    enum PutBack: Sendable { case structuralFlight, markedText }

    /// How many of a list of texts or ids a line holds.
    static let textsTold = 3
    static let idsTold = 8

    /// An id as every line of the record writes it.
    static func short(_ id: String) -> String { String(id.suffix(6)) }

    static func told(_ ids: [String]) -> String {
        let more = ids.count > idsTold ? " and \(ids.count - idsTold) more" : ""
        return ids.isEmpty ? "none" : ids.prefix(idsTold).map(short).joined(separator: " ") + more
    }
}

/// A sentence the note's editor handed to the phone's one status line.
nonisolated struct MeasuringSaid: Sendable {
    enum Kind: Sendable { case refusal, direction, ordinary, removal }

    let kind: Kind
    /// Empty for a removal that shows its Undo alone.
    let text: MeasuringText
    let isShown: Bool
}

/// What one ask of Takes came to.
nonisolated struct MeasuringTakes: Sendable {
    enum Slot: Sendable {
        /// The block is in the editor's index and not among its slots: the door returns without a word.
        case missing
        /// The block's text has not reached this device.
        case notArrived
        case there
    }

    /// The status line's item once the door has answered, against the one that stood there as it was asked. The words are
    /// given where this note said them, and `since` is when, in nanoseconds from the visit's opening.
    enum StatusLine: Sendable {
        case empty
        case new(String?)
        case standing(String?, since: UInt64?)
    }

    /// The caret it was asked at; nil when it was asked on a block by name (a badge, the edit menu).
    var caret: Int?
    /// The block it came to; nil when no block stands at the caret.
    var block: String?
    var slot = Slot.missing
    var isOpen = false
    /// The takes the opened sheet lists, by id.
    var cards: [String] = []
    var statusLine = StatusLine.empty
}

// MARK: - The lines

nonisolated extension MeasuringAct {
    var line: (name: String, words: String) {
        switch self {
        case .idleSet(let quiet, let tail):
            return ("idle", "the clock is set: \(String(format: "%.0f", quiet)) ms, for a tail of \(tail)")
        case .idleFired(let marked):
            return ("idle", "THE CLOCK FIRED · marked \(MeasuringWords.told(marked))")
        case .idlePutBack(.structuralFlight):
            return ("idle", "put back: a structural act is under way")
        case .idlePutBack(.markedText):
            return ("idle", "put back: marked text stands")
        case .sent(let kind, let paragraphs, let texts):
            let more = paragraphs > texts.count ? " and \(paragraphs - texts.count) more" : ""
            let what = "\(paragraphs) \(paragraphs == 1 ? "paragraph" : "paragraphs")"
            return ("making", "sent, \(what), \(Self.told(kind)): \(texts.map(\.quoted).joined(separator: ", "))\(more)")
        case .makingAnswered(let refusal, let times):
            return ("making", "\(refusal.map { "REFUSED: \($0.debugDescription)" } ?? "landed") · \(times.words)")
        case .made(let blocks):
            let first = blocks.prefix(Self.textsTold).map { "\($0.block) with its take \($0.take), \($0.text.words)" }
            let more = blocks.count > first.count ? ", and \(Self.told(blocks.dropFirst(first.count).map(\.block)))" : ""
            return ("made", "the library has made \(first.joined(separator: ", then "))\(more)")
        case .route(let question, let route, let edges):
            return ("route", (["question \(question): \(Self.told(route))"] + edges.map(\.words)).joined(separator: " · "))
        case .flightBegins:
            return ("flight", "a structural act begins")
        case .flightLands(let holds):
            let page = holds
                ? "the page holds the library's version" : "THE PAGE DOES NOT YET HOLD THE LIBRARY'S VERSION, and edits stay refused"
            return ("flight", "the structural act has landed · \(page)")
        case .projection(let decision, let delivered, let blocks):
            let whence = delivered ? "a notice of the library's" : "a reading the editor asked for"
            return ("projection", "\(whence), \(blocks) blocks · \(Self.told(decision))")
        case .said(let one):
            return ("said", Self.told(one))
        case .takes(let one):
            return ("takes", Self.told(one))
        case .map(let map, let moment):
            return ("map", "\(map.words) · \(moment)")
        case .frame(let one):
            return ("frame", one.words)
        }
    }

    private static func told(_ kind: CrystallizationPlanner.Kind) -> String {
        switch kind {
        case .typing: "typed past"
        case .bulk: "put in at once"
        case .idle: "the whole tail, as after a quiet moment or as the note is left"
        case .oneBlock: "the whole tail as one block"
        }
    }

    private static func told(_ route: EditorEditRoute.Route) -> String {
        switch route {
        case .deleteWholeBlocks(let ids):
            return "whole blocks go to the library to be deleted: \(told(ids))"
        case .editInBlock(let edit):
            return "it is asked again inside block \(short(edit.blockID)) alone, at \(MeasuringWords.told(edit.range))"
        case .editAcrossBlocks(let plan):
            let kept = [plan.leading?.blockID, plan.trailing?.blockID].compactMap { $0 }
            return "an edit across blocks goes to the library: it edits \(told(kept)), deletes \(told(plan.deletedBlockIDs))"
                + (plan.joinsEnds ? ", and may join its two ends" : "")
        case .refuseAwaitingSync:
            return "refused: a block that has not arrived"
        case .refuse:
            return "refused, and the sentence says why"
        case .refuseFindReplace, .carveEmptyBlock, .mergeTextedSeam:
            return "A ROAD THE PHONE DOES NOT DECLARE"
        }
    }

    /// Whether the editor draws the page again for it.
    static func draws(_ decision: EditorProjectionPolicy.Decision) -> Bool {
        switch decision {
        case .initialRender, .forcedFullRender, .differential, .fullRender: true
        case .deferUntilClean, .adoptEcho, .refetchFresh: false
        }
    }

    static func told(_ decision: EditorProjectionPolicy.Decision) -> String {
        switch decision {
        case .initialRender: "the page is drawn for the first time"
        case .deferUntilClean: "put off, with typing unsaved or a block being made"
        case .forcedFullRender: "the page is drawn whole, because the editor asked for that (a repair, or a page that had moved)"
        case .adoptEcho: "nothing to change on the page"
        case .differential: "the blocks that differ are drawn"
        case .fullRender: "the page is drawn whole"
        case .refetchFresh: "only a sign that something moved, so it is read again"
        }
    }

    private static func told(_ one: MeasuringSaid) -> String {
        switch one.kind {
        case .refusal: "a refusal: \(one.text.quoted)"
        case .direction: "a direction: \(one.text.quoted)"
        case .ordinary: "an ordinary act: \(one.text.quoted)\(one.isShown ? "" : " · not shown, as the phone shows none of these")"
        case .removal: one.text.length == 0 ? "an Undo with no words" : "a removal: \(one.text.quoted)"
        }
    }

    private static func told(_ one: MeasuringTakes) -> String {
        var cells = [one.caret.map { "asked at \($0)" } ?? "asked on a block by name"]
        if let block = one.block {
            switch one.slot {
            case .missing: cells += ["block \(block), which HAS NO SLOT YET", "no sheet, and not a word"]
            case .notArrived: cells += ["block \(block), which has not arrived", "no sheet"]
            case .there where one.isOpen:
                cells += ["block \(block), its slot there", "THE SHEET OPENED", "cards \(one.cards.joined(separator: ", "))"]
            case .there: cells += ["block \(block), its slot there", "NO SHEET"]
            }
        } else {
            cells += ["no block there", "no sheet"]
        }
        func words(_ text: String?) -> String { text?.debugDescription ?? "another door's words" }
        switch one.statusLine {
        case .empty: cells.append("the status line is empty")
        case .new(let text): cells.append("the status line has A NEW ITEM: \(words(text))")
        case .standing(let text, let since):
            let said = since.map { ", said at \(String(format: "%.1f", Double($0) / 1_000_000))" } ?? ""
            cells.append("on the status line THE SAME ITEM STILL STANDS: \(words(text))\(said)")
        }
        return cells.joined(separator: " · ")
    }
}

#endif
