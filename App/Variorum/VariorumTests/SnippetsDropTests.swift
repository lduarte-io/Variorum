//
//  SnippetsDropTests.swift
//  VariorumTests
//
//  **A drop on Snippets lights where it is held, and is said where the page
//  says its other acts** (VX-1358).
//
//  The mechanism. The listing's target and the dashed zone's heard no hover,
//  and the import's outcome was handed to nobody: a file or words landed, or
//  did not, with nothing lit and nothing said. With no group at all the drop
//  answered no and said nothing either.
//
//  THE ORACLES. The real page, its two targets driven through AppKit's steps
//  (`SwiftUIDropDrive`) and read as drawn (`DropPicture`); the words are the
//  page's own model's, which its one message line draws.
//
//  RED ON OLD: every test here but `aSnippetsOwnDragLightsNothing`, the guard.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private struct SnippetsPage {
    let session: AppSession
    let area: SnippetsAreaModel
    let window: NSWindow
    let hosting: NSView

    func frame(_ target: NSView) -> CGRect { hosting.convert(target.bounds, from: target) }

    /// The listing and, under it, the dashed zone.
    func targets() throws -> (listing: NSView, zone: NSView) {
        let found = SwiftUIDropDrive.targets(in: hosting).sorted { frame($0).minY < frame($1).minY }
        try #require(found.count == 2, "the listing and the dashed zone (\(found.count))")
        return (found[0], found[1])
    }

    func info(_ board: NSPasteboard, over target: NSView) -> DrivenDraggingInfo {
        let box = frame(target)
        return DrivenDraggingInfo(board, in: window, at: hosting.convert(CGPoint(x: box.midX, y: box.midY), to: nil))
    }

    func texts() async throws -> [String] {
        try await session.database.read { try String.fetchAll($0, sql: "SELECT working_text FROM variant") }
    }
}

@MainActor
@Suite("VX-1358 — a drop on Snippets lights where it is held and says what it did", .serialized, .leftWindowsLetGo)
struct SnippetsDropTests {
    private func withPage(
        groups: [String] = ["scraps"], _ body: @MainActor (SnippetsPage) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1358))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            for group in groups { _ = try session.operations.createPool(title: group) }
            let area = SnippetsAreaModel(session: session)
            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 760, height: 640),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.orderOut(nil)
                window.close()
            }
            let hosting = NSHostingView(rootView:
                BlocksAreaView(session: session, model: PoolViewModel(session: session), area: area) { _ in }
                    .environment(ThemeStore(session: session)))
            window.contentView = hosting
            window.orderFront(nil)
            _ = await SwiftUIDropDrive.wait(upTo: 4) { area.pools.count == groups.count }
            await SwiftUIDropDrive.turn(0.6)
            try await body(SnippetsPage(session: session, area: area, window: window, hosting: hosting))
        }
    }

    private static func words(_ text: String) -> NSPasteboard {
        SwiftUIDropDrive.board("snippets-words") { $0.setString(text, forType: .string) }
    }

    /// **RED ON OLD** (neither target heard the hover). Held over the listing,
    /// the listing is outlined; held over the dashed zone, the zone's own edge
    /// is. Each goes when the drag leaves.
    @Test(arguments: ["words", "a file"])
    func theTargetUnderTheDragLights(_ held: String) async throws {
        try await withPage { page in
            let board = held == "words" ? Self.words("A loose line.") : SwiftUIDropDrive.board("snippets-file") {
                $0.writeObjects([URL(fileURLWithPath: "/tmp/a-scrap.md") as NSURL])
            }
            defer { board.releaseGlobally() }
            let targets = try page.targets()
            for (name, target, other) in [("the listing", targets.listing, targets.zone), ("the zone", targets.zone, targets.listing)] {
                let (box, dark) = (page.frame(target), page.frame(other))
                let before = try DropPicture(page.hosting)
                let info = page.info(board, over: target)
                #expect(await SwiftUIDropDrive.hold(info, over: target) == .copy)
                let after = try DropPicture(page.hosting)
                let light = after.changes(since: before, in: box.insetBy(dx: -2, dy: -2), contrast: 1.5)
                let edge = try #require(light.box, "\(name) lights while \(held) is held over it")
                #expect(edge.width > box.width * 0.9 && edge.height > box.height * 0.7, "around all of it: \(edge) in \(box)")
                #expect(after.changes(since: before, in: dark.insetBy(dx: 2, dy: 2), contrast: 1.01).isEmpty,
                        "and only it")
                await SwiftUIDropDrive.leave(info, target)
                #expect(try DropPicture(page.hosting)
                    .changes(since: before, in: box.insetBy(dx: -2, dy: -2), contrast: 1.01).isEmpty, "dark again")
            }
            #expect(try await page.texts().isEmpty, "nothing was dropped")
        }
    }

    /// The guard: a snippet's own drag is refused by both and lights neither.
    @Test func aSnippetsOwnDragLightsNothing() async throws {
        try await withPage { page in
            let board = SwiftUIDropDrive.board("snippets-own") {
                $0.setData(Data("b".utf8), forType: EditorTextView.poolBlockType)
            }
            defer { board.releaseGlobally() }
            let targets = try page.targets()
            for target in [targets.listing, targets.zone] {
                let before = try DropPicture(page.hosting)
                let info = page.info(board, over: target)
                #expect(await SwiftUIDropDrive.hold(info, over: target) == [])
                #expect(try DropPicture(page.hosting)
                    .changes(since: before, in: page.frame(target), contrast: 1.01).isEmpty)
                await SwiftUIDropDrive.leave(info, target)
            }
        }
    }

    /// **RED ON OLD** (the page said nothing). Words dropped with no group
    /// picked land in the first, and the page's line names it.
    @Test func whatLandedIsSaidOnThePagesOwnLine() async throws {
        try await withPage { page in
            let board = Self.words("A loose line.")
            defer { board.releaseGlobally() }
            let zone = try page.targets().zone
            let info = page.info(board, over: zone)
            _ = await SwiftUIDropDrive.hold(info, over: zone)
            #expect(await SwiftUIDropDrive.drop(info, on: zone))
            _ = await SwiftUIDropDrive.wait(upTo: 3) { page.area.receipt != nil }
            #expect(page.area.receipt == "Added to scraps." && page.area.lastError == nil,
                    "\(String(describing: page.area.receipt)), \(String(describing: page.area.lastError))")
            #expect(try await page.texts() == ["A loose line."])
            #expect(page.session.status.spoken == nil, "once, here: the seam is not told too")
        }
    }

    /// **RED ON OLD** (silence). A file that is not plain text is skipped by
    /// name, as an error of the page's, and leaves no snippet.
    @Test func whatDidNotLandIsSaidToo() async throws {
        try await withPage { page in
            let board = SwiftUIDropDrive.board("snippets-picture") {
                $0.writeObjects([URL(fileURLWithPath: "/tmp/Photo.png") as NSURL])
            }
            defer { board.releaseGlobally() }
            let listing = try page.targets().listing
            let info = page.info(board, over: listing)
            _ = await SwiftUIDropDrive.hold(info, over: listing)
            #expect(await SwiftUIDropDrive.drop(info, on: listing))
            _ = await SwiftUIDropDrive.wait(upTo: 3) { page.area.lastError != nil }
            #expect(page.area.lastError == "Skipped: Photo.png (not plain text)." && page.area.receipt == nil)
            #expect(try await page.texts().isEmpty)
        }
    }

    /// **RED ON OLD** (the drop answered no in silence). With no group there is
    /// nowhere to add it: nothing lights, and the drop says so.
    @Test func withNoGroupTheDropIsDarkAndSaysWhy() async throws {
        try await withPage(groups: []) { page in
            let board = Self.words("A loose line.")
            defer { board.releaseGlobally() }
            let zone = try page.targets().zone
            let before = try DropPicture(page.hosting)
            let info = page.info(board, over: zone)
            _ = await SwiftUIDropDrive.hold(info, over: zone)
            #expect(try DropPicture(page.hosting)
                .changes(since: before, in: page.frame(zone), contrast: 1.01).isEmpty, "a drop there adds nothing")
            _ = await SwiftUIDropDrive.drop(info, on: zone)
            await SwiftUIDropDrive.turn(0.3)
            #expect(page.area.lastError?.isEmpty == false, "and it says so")
            #expect(try await page.texts().isEmpty)
        }
    }
}
