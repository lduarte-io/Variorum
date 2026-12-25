//
//  PublishRenameKeyboardTests.swift
//  VariorumTests
//
//  "rename" on the publish sheet: the field it brings up holds the keyboard,
//  whatever held it before, so typed words are the name's and ⎋ and ⏎ are the
//  field's, never the sheet's.
//
//  The real sheet with the reader's own page in its preview, in a window that is
//  never put on the screen. "rename" is pressed by accessibility, as VoiceOver
//  presses it, with the sheet's accessibility tree built: SwiftUI hands an ask
//  for the keyboard to the preview only while something reads the window. A
//  press by the mouse needs a window on the screen, so none is made here.
//

import AppKit
import SwiftUI
import Testing
import VariorumCore
import WebKit
@testable import Variorum

@MainActor
@Suite("Publish…: rename's field holds the keyboard", .serialized, .leftWindowsLetGo)
struct PublishRenameKeyboardTests {
    enum Holder: CaseIterable { case preview, nothing }

    @Test(arguments: Holder.allCases)
    func theFieldHoldsTheKeyboardWhateverHeldItBefore(_ before: Holder) async throws {
        let sheet = try await RenameSheet()
        defer { sheet.close() }
        try await sheet.rename(held: before)
        #expect(await sheet.comes { sheet.fieldHoldsTheKeyboard }, "the keyboard is \(sheet.holder)'s")
        #expect(!sheet.window.given.contains { $0 === sheet.preview }, "the preview was handed it on the way")

        sheet.typed("Dawn")
        #expect(await sheet.comes { sheet.name == "Dawn" }, "the name reads \(sheet.name)")

        sheet.press(.escape)
        #expect(await sheet.comes { sheet.field == nil }, "\u{238B} ends the renaming")
        #expect(sheet.name == "Original", "and puts back the name from before")
        #expect(sheet.window.unanswered.isEmpty, "a \u{238B} that reaches the window closes its sheet")
    }

    /// Both keep the name, and neither publishes.
    @Test func returnAndTheKeyboardGoingElsewhereKeepTheName() async throws {
        let sheet = try await RenameSheet()
        defer { sheet.close() }
        try await sheet.rename(held: .preview)
        #expect(await sheet.comes { sheet.fieldHoldsTheKeyboard }, "the keyboard is \(sheet.holder)'s")
        #expect(!sheet.aButtonAnswers(.return) && !sheet.aButtonAnswers(.escape), "both keys are the field's alone")
        sheet.typed("Dawn")
        sheet.press(.return)
        #expect(await sheet.comes { sheet.field == nil } && sheet.name == "Dawn", "\u{23CE}: \(sheet.name)")

        try await sheet.rename(held: .nothing)
        #expect(await sheet.comes { sheet.fieldHoldsTheKeyboard }, "the keyboard is \(sheet.holder)'s")
        sheet.typed("Dusk")
        #expect(await sheet.comes { sheet.name == "Dusk" }, "the name reads \(sheet.name)")
        sheet.window.makeFirstResponder(sheet.preview)
        #expect(await sheet.comes { sheet.field == nil } && sheet.name == "Dusk", "elsewhere: \(sheet.name)")
        #expect(sheet.window.firstResponder === sheet.preview, "and the keyboard is left where it went")
        #expect(sheet.model.order == nil && sheet.window.unanswered.isEmpty)
    }
}

// MARK: - The sheet, off the screen

/// Says it is key, as the window under her hands is, and writes down who was
/// given the keyboard and which keys nothing in it answered.
private final class RenameWindow: NSWindow {
    var given: [NSResponder] = []
    var unanswered: [UInt16] = []

    override var isKeyWindow: Bool { true }
    override var canBecomeKey: Bool { true }

    @discardableResult
    override func makeFirstResponder(_ responder: NSResponder?) -> Bool {
        if let responder { given.append(responder) }
        return super.makeFirstResponder(responder)
    }

    override func keyDown(with event: NSEvent) { unanswered.append(event.keyCode) }
}

@MainActor
private struct RenameSheet {
    enum Key: UInt16 {
        case `return` = 36, escape = 53
        var characters: String { self == .return ? "\r" : "\u{1B}" }
    }

    let model: PublishModel
    let window: RenameWindow
    let preview: WKWebView
    private let mounted: NSView

    init() async throws {
        let size = NSRect(x: 0, y: 0, width: 1000, height: 680)
        model = await PublishValue.model(PublishValue.poem)
        window = RenameWindow(contentRect: size, styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        mounted = NSHostingView(rootView: PublishSheet(model: model))
        mounted.frame = size
        window.contentView = mounted
        mounted.layoutSubtreeIfNeeded()
        preview = try #require(Self.views(WKWebView.self, in: mounted).first)
        Self.readByAccessibility(true)
        let page = preview
        #expect(await comes { !page.isLoading && page.title?.isEmpty == false }, "the premise: the page is up")
    }

    func close() {
        Self.readByAccessibility(false)
        window.contentView = nil
    }

    var name: String { model.name(of: .note) }
    var field: NSTextField? { Self.views(NSTextField.self, in: mounted).first }
    var fieldHoldsTheKeyboard: Bool {
        field?.currentEditor().map { $0 === window.firstResponder } ?? false
    }
    var holder: String { window.firstResponder.map { String(describing: type(of: $0)) } ?? "nobody" }

    /// "rename", pressed with the keyboard where `before` says.
    func rename(held before: PublishRenameKeyboardTests.Holder) async throws {
        window.makeFirstResponder(before == .preview ? preview : nil)
        try #require(window.firstResponder === (before == .preview ? preview : window), "the premise: \(holder)")
        window.given = []
        let found = Self.element("rename", under: mounted)
        let button = try #require(found, "the premise: the sheet is read")
        #expect(button.accessibilityPerformPress?() == true)
        #expect(await comes { field != nil }, "the field comes up")
    }

    func typed(_ words: String) {
        for letter in words { down(String(letter), 0).map(window.sendEvent) }
    }

    func press(_ key: Key) { down(key.characters, key.rawValue).map(window.sendEvent) }

    /// Whether Cancel or Publish… takes the key, as a button with that key does
    /// before whoever holds the keyboard hears of it.
    func aButtonAnswers(_ key: Key) -> Bool {
        down(key.characters, key.rawValue).map(window.performKeyEquivalent) ?? false
    }

    private func down(_ characters: String, _ code: UInt16) -> NSEvent? {
        NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber, context: nil, characters: characters,
            charactersIgnoringModifiers: characters, isARepeat: false, keyCode: code)
    }

    /// Whether it comes to be so, the sheet laid out as a window on the screen
    /// would have it.
    func comes(_ asked: @MainActor () -> Bool) async -> Bool {
        for _ in 0..<300 where !asked() {
            mounted.layoutSubtreeIfNeeded()
            try? await Task.sleep(for: .milliseconds(10))
        }
        return asked()
    }

    private static func views<Kind: NSView>(_ kind: Kind.Type, in view: NSView) -> [Kind] {
        ((view as? Kind).map { [$0] } ?? []) + view.subviews.flatMap { views(kind, in: $0) }
    }

    /// The element an assistive client finds by its name.
    private static func element(_ label: String, under element: AnyObject) -> AnyObject? {
        if (element.accessibilityLabel?() ?? nil) == label { return element }
        for child in (element.accessibilityChildren?() ?? nil) ?? [] {
            if let found = Self.element(label, under: child as AnyObject) { return found }
        }
        return nil
    }

    /// What an assistive client tells an app as it starts to read it. SwiftUI
    /// builds a window's accessibility tree only then, and a window made after it
    /// is put back has none.
    private static func readByAccessibility(_ isRead: Bool) {
        _ = NSApplication.shared.perform(
            NSSelectorFromString("accessibilitySetValue:forAttribute:"), with: NSNumber(value: isRead),
            with: "AXEnhancedUserInterface")
    }
}
