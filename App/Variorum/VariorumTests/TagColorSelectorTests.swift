//
//  TagColorSelectorTests.swift
//  VariorumTests (Mac)
//
//  VX-1149 and VX-1150 — Settings ▸ Tags' colour door. The run record:
//  `notes/plans/vx-1151-execution-plan.md`, BATCH 3 RECORD.
//
//  VX-1149 — THE MECHANISM (traced at the code, and on the VX-1085 walk's own
//  captures): a tag with no chosen colour WEARS a colour everywhere a pill
//  draws it — its hashed identity hue (`TagChipColor`) — but the row's swatch
//  drew an EMPTY dashed ring for it, and the popover's selected "none" the
//  same ring. So in a library where nothing was chosen, every row read the
//  same while every pill read differently: the door never showed the colour
//  the tag wears. RED ON OLD: on the seam commit `TagColorDoor.rowFace`
//  answers `.empty` for an uncoloured tag and the row draws no hue.
//
//  VX-1150 — the selector's brain (`TagColorSelector`): one store write per
//  settled pick, none from the colour panel's continuous changes, none after
//  the popover closed, none for a malformed hex (which speaks its line). A
//  Feature: the old tree had no draft, no hex road and no well.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1149 — Settings ▸ Tags' row swatch shows the colour the tag wears", .serialized)
struct VX1149RowSwatchTests {
    private static let dates = Date(timeIntervalSince1970: 1_782_864_000)

    private static func tag(_ path: String, color: String? = nil) -> VariorumCore.Tag {
        Tag(id: "t-\(path)", name: TagChipLabel.leaf(of: path), path: path, color: color,
            createdAt: dates, updatedAt: dates)
    }

    /// The row's face: a chosen colour draws its ink; a tag with none — or
    /// with a value no build can read — draws its OWN hue, never an empty ring.
    @Test func theRowFaceIsTheChosenColourElseTheTagsOwnHue() {
        #expect(TagColorDoor.rowFace(Self.tag("week")) == .own(path: "week"),
                "RED ON OLD: an uncoloured tag's row drew an empty ring")
        #expect(TagColorDoor.rowFace(Self.tag("week", color: "teal")) == .own(path: "week"))
        #expect(TagColorDoor.rowFace(Self.tag("week", color: "sea")) == .chosen(.token(.sea)))
        #expect(TagColorDoor.rowFace(Self.tag("week", color: "#3E8C77")) == .chosen(.custom(0x3E8C77)))
    }

    /// **Drawn, off-screen, both appearances**: two uncoloured tags of
    /// different paths wear different hues on every pill, so their rows must
    /// draw differently — on the old face both drew the same empty ring. Two
    /// tags wearing the same chosen colour draw the same row (the control).
    @Test(arguments: [false, true])
    func theRowDoorDrawsTheColourTheTagWears(dark: Bool) throws {
        func drawn(_ tag: VariorumCore.Tag) throws -> Data {
            let door = TagColorDoor(tag: tag) { _ in }.padding(4)
            let image = try #require(ChipInk.render(door, dark: dark))
            return try #require(image.dataProvider?.data as Data?)
        }
        #expect(try drawn(Self.tag("week")) != drawn(Self.tag("garden")),
                "RED ON OLD: every uncoloured row drew the same empty ring")
        #expect(try drawn(Self.tag("week", color: "sea")) == drawn(Self.tag("garden", color: "sea")))
        #expect(try drawn(Self.tag("week", color: "sea")) != drawn(Self.tag("week")),
                "a chosen colour and the tag's own hue never draw alike")
    }
}

@MainActor
@Suite("VX-1150 — the colour selector's brain: one write per settled pick")
struct TagColorSelectorTests {
    /// A selector over `stored`, recording every write it makes.
    private func make(_ stored: TagColorChoice?) -> (TagColorSelector, () -> [TagColorChoice?]) {
        var writes: [TagColorChoice?] = []
        let selector = TagColorSelector(stored: stored) { writes.append($0) }
        return (selector, { writes })
    }

    /// **The panel's continuous changes are a draft, not writes**: N well
    /// changes move the draft, the field and the live selection; the store
    /// hears exactly ONE write — the last colour — when the popover closes.
    @Test func manyWellChangesThenTheCloseAreOneWrite() {
        let (selector, writes) = make(.token(.sea))
        for step in 0..<40 {
            selector.wellChanged(0x102030 + UInt32(step))
        }
        #expect(writes().isEmpty, "the panel's changes write nothing")
        #expect(selector.draft == .custom(0x102030 + 39))
        #expect(selector.hexText == "#102057")
        #expect(selector.customSelected, "the live draft reads as selected")
        selector.dismiss()
        #expect(writes() == [.custom(0x102057)])
        selector.dismiss()
        #expect(writes().count == 1, "a second close writes nothing")
    }

    /// **Nothing writes after the popover closed** — the colour panel is a
    /// floating window that can outlive it.
    @Test func aChangeArrivingAfterTheCloseWritesNothing() {
        let (selector, writes) = make(nil)
        selector.dismiss()
        selector.wellChanged(0xABCDEF)
        selector.hexEdited("#123456")
        selector.submitHex()
        selector.pick(.token(.moss))
        selector.pickCustom()
        selector.dismiss()
        #expect(writes().isEmpty)
        #expect(selector.draft == nil)
    }

    /// A settled pick closes the selector: the close that follows it, and a
    /// late panel change, add nothing.
    @Test func aSwatchPressIsOneWriteAndTheCloseAfterItIsNone() {
        let (selector, writes) = make(.token(.sea))
        selector.wellChanged(0x445566)
        selector.pick(.token(.cobalt))
        selector.wellChanged(0x778899)
        selector.dismiss()
        #expect(writes() == [.token(.cobalt)], "the pick settles; the draft it replaced writes nothing")
        #expect(!selector.isOpen)
    }

    /// Picking what the tag already wears writes nothing (the no-op guard,
    /// spelled at the seam); none is a pick like any other.
    @Test func picksThatChangeNothingWriteNothingAndNoneClears() {
        let (same, sameWrites) = make(.token(.sea))
        same.pick(.token(.sea))
        #expect(sameWrites().isEmpty)
        let (cleared, clearedWrites) = make(.token(.sea))
        cleared.pick(nil)
        #expect(clearedWrites() == [nil])
        let (untouched, untouchedWrites) = make(.custom(0x3E8C77))
        untouched.dismiss()
        #expect(untouchedWrites().isEmpty, "closing with no draft writes nothing")
    }

    /// **⏎ in the hex field**: a colour settles (one write, either spelling);
    /// a malformed hex speaks one line, writes nothing, and keeps the popover
    /// so she can correct it — and its draft is none, so closing writes
    /// nothing either.
    @Test func theHexFieldSettlesAColourAndRefusesAMalformedOne() {
        let (selector, writes) = make(.token(.sea))
        selector.hexEdited("3e8c7")
        #expect(selector.draft == nil, "five digits draft nothing")
        selector.submitHex()
        #expect(writes().isEmpty)
        #expect(selector.line == TagManagerCopy.hexRefusal("3e8c7"))
        #expect(selector.isOpen)
        selector.hexEdited("3e8c77")
        #expect(selector.line == nil, "typing on retires the line")
        #expect(selector.draft == .custom(0x3E8C77), "a colour drafts as she types (the live preview)")
        selector.submitHex()
        #expect(writes() == [.custom(0x3E8C77)])
        #expect(!selector.isOpen)

        let (closing, closingWrites) = make(nil)
        closing.hexEdited("not a colour")
        closing.dismiss()
        #expect(closingWrites().isEmpty, "a malformed field never writes on the close")
    }

    /// **⏎ on an EMPTY field** says how to make a colour — the custom
    /// swatch's line — never that "“” isn't a colour"; it writes nothing and
    /// keeps the popover. Spaces alone are empty too.
    @Test func returnOnAnEmptyFieldSaysHowToMakeAColour() {
        let (selector, writes) = make(.token(.sea))
        selector.submitHex()
        #expect(selector.line == TagManagerCopy.customNeedsAColour, "RED ON OLD: it said “” isn't a colour")
        #expect(writes().isEmpty && selector.isOpen)
        selector.hexEdited("   ")
        selector.submitHex()
        #expect(selector.line == TagManagerCopy.customNeedsAColour)
        selector.hexEdited("#zz")
        selector.submitHex()
        #expect(selector.line == TagManagerCopy.hexRefusal("#zz"), "a malformed hex still speaks its refusal")
    }

    /// The custom swatch: it settles the draft; with a custom colour already
    /// stored and nothing drafted it is that colour (no write); with nothing
    /// at all it says how to make one, and a malformed field speaks its refusal.
    @Test func theCustomSwatchSettlesTheDraftOrSaysHowToMakeOne() {
        let (empty, emptyWrites) = make(.token(.sea))
        empty.pickCustom()
        #expect(empty.line == TagManagerCopy.customNeedsAColour)
        #expect(empty.isOpen && emptyWrites().isEmpty)
        empty.hexEdited("#zz")
        empty.pickCustom()
        #expect(empty.line == TagManagerCopy.hexRefusal("#zz"))
        #expect(emptyWrites().isEmpty)

        let (drafted, draftedWrites) = make(.token(.sea))
        drafted.wellChanged(0x5A5A5A)
        drafted.pickCustom()
        #expect(draftedWrites() == [.custom(0x5A5A5A)])

        let (kept, keptWrites) = make(.custom(0x3E8C77))
        #expect(kept.hexText == "#3E8C77", "the field shows her literal value")
        #expect(kept.customSelected)
        kept.pickCustom()
        #expect(keptWrites().isEmpty && !kept.isOpen)
    }

    /// **Opening the colour panel is not a pick**: the panel handing back
    /// the colour the well already shows drafts nothing, so the close writes
    /// nothing — a default never turns custom by being looked at.
    @Test func thePanelEchoingTheWellDraftsNothing() {
        var writes: [TagColorChoice?] = []
        let selector = TagColorSelector(stored: .token(.sea), wellStart: 0x2C6354) { writes.append($0) }
        #expect(selector.wellValue == 0x2C6354)
        selector.wellChanged(0x2C6354)
        #expect(selector.draft == nil && !selector.customSelected)
        selector.dismiss()
        #expect(writes.isEmpty)

        let custom = TagColorSelector(stored: .custom(0x3E8C77), wellStart: 0x2C6354) { writes.append($0) }
        #expect(custom.wellValue == 0x3E8C77, "a custom colour is what the well shows")
        custom.wellChanged(0x3E8C77)
        custom.dismiss()
        #expect(writes.isEmpty)
    }

    /// **The colour panel editing the well holds the popover open** — a
    /// popover closes on a click outside it, and the panel is outside it, so
    /// without the hold her first click in the panel closed the popover and
    /// every adjustment after it was lost. The panel's changes still draft;
    /// the hold ends with the well's activity, and nothing holds once closed.
    @Test func theWellBeingEditedHoldsThePopoverOpen() {
        let (selector, writes) = make(.token(.sea))
        #expect(!selector.holdsOpen, "a popover at rest closes on a click away")
        selector.wellActivity(true)
        #expect(selector.holdsOpen, "the panel edits the well: the popover holds")
        selector.wellChanged(0x3E8C77)
        selector.wellChanged(0x3E8C78)
        #expect(selector.draft == .custom(0x3E8C78) && writes().isEmpty, "the panel's changes draft, never write")
        selector.wellActivity(false)
        #expect(!selector.holdsOpen, "the panel let go of the well: a click away closes again")
        selector.wellActivity(true)
        selector.dismiss()
        #expect(!selector.holdsOpen && writes() == [.custom(0x3E8C78)], "closed: the draft settled once, nothing holds")
        selector.wellActivity(true)
        #expect(!selector.holdsOpen, "a closed popover never holds")
    }

    /// **⎋ abandons the draft; a click away keeps it** (PROVISIONAL
    /// P-1151-R1-2). ⎋ closes the popover and writes nothing — a drafted
    /// colour from the well or the field is dropped — and the selector is
    /// inert after it.
    @Test func escapeAbandonsTheDraftAndAClickAwayKeepsIt() {
        let (well, wellWrites) = make(.token(.sea))
        well.wellActivity(true)
        well.wellChanged(0x123456)
        well.cancel()
        #expect(wellWrites().isEmpty, "⎋ abandons the panel's draft")
        #expect(!well.isOpen && !well.holdsOpen && well.draft == nil)
        well.wellChanged(0x654321)
        well.dismiss()
        #expect(wellWrites().isEmpty, "inert after ⎋: a late panel change and a close write nothing")

        let (field, fieldWrites) = make(nil)
        field.hexEdited("#3E8C77")
        field.cancel()
        #expect(fieldWrites().isEmpty, "⎋ abandons a typed colour too")

        let (away, awayWrites) = make(nil)
        away.hexEdited("#3E8C77")
        away.dismiss()
        #expect(awayWrites() == [.custom(0x3E8C77)], "a click away keeps the draft — one write")
    }

    /// The row moving under an open popover (another window's pick) moves
    /// what reads as stored; the close then compares against it.
    @Test func theStoredColourFollowsTheRowWhileOpen() {
        let (selector, writes) = make(nil)
        selector.storedChanged(.token(.iris))
        #expect(selector.selected == .token(.iris))
        selector.pick(.token(.iris))
        #expect(writes().isEmpty)
    }
}
