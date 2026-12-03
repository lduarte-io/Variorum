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

    /// **Drawn, off-screen, both appearances**: the row's door for an
    /// uncoloured tag paints the tag's own hue (the pill's `TagChipColor`), and
    /// for a coloured one paints the chosen ink. Counted as pixels within a
    /// small tolerance of the expected colour.
    @Test(arguments: [false, true])
    func theRowDoorPaintsTheColourTheTagWears(dark: Bool) throws {
        func pixels(near target: UInt32, in tag: VariorumCore.Tag) throws -> Int {
            let door = TagColorDoor(tag: tag) { _ in }.padding(4)
            let image = try #require(ChipInk.render(door, dark: dark))
            return Self.count(near: target, in: image)
        }
        let own = TagColorMeasure.rgb(TagChipColor.color(forPath: "week", dark: dark)).value
        #expect(try pixels(near: own, in: Self.tag("week")) > 40,
                "RED ON OLD: the row drew no trace of the hue the tag wears")
        let sea = TagColorInk.value(.token(.sea), dark: dark)
        #expect(try pixels(near: sea, in: Self.tag("week", color: "sea")) > 40)
    }

    /// Pixels within ±10 per channel of `target` (antialiasing and the
    /// renderer's colour management leave the fill's core within that).
    static func count(near target: UInt32, in image: CGImage) -> Int {
        let rep = NSBitmapImageRep(cgImage: image)
        var hits = 0
        for y in 0..<rep.pixelsHigh {
            for x in 0..<rep.pixelsWide {
                guard let colour = rep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB),
                      colour.alphaComponent > 0.9 else { continue }
                let channels = [colour.redComponent, colour.greenComponent, colour.blueComponent]
                let near = zip(channels, [UInt32(16), 8, 0]).allSatisfy { component, shift in
                    abs(Int((component * 255).rounded()) - Int((target >> shift) & 0xFF)) <= 10
                }
                if near { hits += 1 }
            }
        }
        return hits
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
