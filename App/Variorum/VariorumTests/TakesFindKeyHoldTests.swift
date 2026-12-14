//
//  TakesFindKeyHoldTests.swift
//  VariorumTests
//
//  The find bar's key hold: from ⌘F until the bar's field holds the
//  keyboard, the keys she types are kept and then typed into the field in
//  order; a chord passes; her click, the bound, the window closing and the
//  app or the window losing the keyboard end it with the kept keys landing in
//  the find's query (P-1170-6). The pure rule's tables run with no window;
//  the door's paths run on a bare window — a text view stands for the take
//  that holds the keyboard at ⌘F, a text field for the bar's field — so each
//  path is driven alone, deterministically. The board's own pins are in
//  `TakesFindBoardTests` (the keys typed after ⌘F).
//

import AppKit
import Carbon
import Foundation
import Testing
@testable import Variorum

@MainActor
@Suite("The find bar's key hold — the keys typed after ⌘F", .serialized, .leftWindowsLetGo)
struct TakesFindKeyHoldTests {
    typealias Rule = TakesFindKeyHoldRule
    typealias Typed = TakesFindKeyHoldRule.Typed

    // MARK: - The rule (no window)

    /// What the hold keeps: every key-down in its window that the field would
    /// type or act on — letters, ⇧ and ⌥ (dead keys), ⌫, ⏎, Esc, arrows —
    /// and nothing with ⌘ or ⌃, which are the menu's and the system's roads.
    /// A mouse-down anywhere ends it; nothing else is touched.
    @Test func theHoldKeepsWhatTheFieldTypesAndPassesEveryChord() {
        func keyDown(_ modifiers: NSEvent.ModifierFlags, inHoldWindow: Bool = true) -> Rule.Verdict {
            Rule.verdict(type: .keyDown, modifiers: modifiers, inHoldWindow: inHoldWindow)
        }
        #expect(keyDown([]) == .keep, "a letter")
        #expect(keyDown(.shift) == .keep, "a capital")
        #expect(keyDown(.option) == .keep, "⌥ — a dead key or a special character")
        #expect(keyDown([.option, .shift]) == .keep)
        #expect(keyDown(.capsLock) == .keep)
        #expect(keyDown([.numericPad, .function]) == .keep, "an arrow")
        #expect(keyDown(.command) == .passThrough, "⌘S, ⌘Z, another ⌘F")
        #expect(keyDown([.command, .shift]) == .passThrough)
        #expect(keyDown([.command, .option]) == .passThrough)
        #expect(keyDown(.control) == .passThrough, "a ⌃ chord")
        #expect(keyDown([.control, .option]) == .passThrough)
        #expect(keyDown([], inHoldWindow: false) == .passThrough, "another window's key is never the hold's")
        #expect(Rule.verdict(type: .keyUp, modifiers: [], inHoldWindow: true) == .passThrough)
        #expect(Rule.verdict(type: .flagsChanged, modifiers: .shift, inHoldWindow: true) == .passThrough)
        for down in [NSEvent.EventType.leftMouseDown, .rightMouseDown, .otherMouseDown] {
            #expect(Rule.verdict(type: down, modifiers: [], inHoldWindow: true) == .endByPointer,
                    "her click ends the hold: \(down.rawValue)")
            #expect(Rule.verdict(type: down, modifiers: [], inHoldWindow: false) == .endByPointer,
                    "in any window: \(down.rawValue)")
        }
        #expect(Rule.verdict(type: .leftMouseUp, modifiers: [], inHoldWindow: true) == .passThrough)
        #expect(Rule.verdict(type: .scrollWheel, modifiers: [], inHoldWindow: true) == .passThrough)

        // ⌘V is the one chord the hold keeps: in the gap its meaning is
        // pasting the search term, and passed through it would paste into the
        // take that holds the keyboard (A-1170-32). Every other chord passes.
        func chord(_ modifiers: NSEvent.ModifierFlags, _ key: String, inHoldWindow: Bool = true) -> Rule.Verdict {
            Rule.verdict(type: .keyDown, modifiers: modifiers, inHoldWindow: inHoldWindow, key: key)
        }
        #expect(chord(.command, "v") == .keep, "⌘V")
        #expect(chord([.command, .capsLock], "V") == .keep, "⌘V with caps lock")
        #expect(chord([], "v") == .keep, "a plain v is a letter")
        #expect(chord([.command, .shift], "v") == .passThrough, "⇧⌘V is another command")
        #expect(chord([.command, .option], "v") == .passThrough, "⌥⌘V is another command")
        #expect(chord(.control, "v") == .passThrough, "⌃V is a ⌃ chord")
        #expect(chord(.command, "v", inHoldWindow: false) == .passThrough, "another window's ⌘V")
        for key in ["s", "z", "f", "g", "x", "c", "a"] {
            #expect(chord(.command, key) == .passThrough, "⌘\(key.uppercased()) passes")
        }
        #expect(chord([.command, .shift], "z") == .passThrough, "⇧⌘Z passes")
    }

    /// A kept ⌘V types the pasteboard's words, exactly as they are, where the
    /// field never takes the keyboard; a pasteboard with no words pastes
    /// nothing; an accent still waiting lands before the paste.
    @Test func aKeptCommandVTypesThePasteboardsWords() throws {
        typealias Stroke = Rule.KeyStroke
        let paste = Stroke(characters: "v", keyCode: 9, modifiers: .command, pasted: "meadow", isPaste: true)
        let v = Stroke(characters: "v", keyCode: 9, modifiers: [])
        let a = Stroke(characters: "a", keyCode: 0, modifiers: [])
        #expect(Rule.typed([paste], layout: nil) == [.text("meadow")])
        #expect(Rule.typed([v, paste, a], layout: nil) == [.text("v"), .text("meadow"), .text("a")], "in its place in the line")
        #expect(Rule.typed([Stroke(characters: "v", keyCode: 9, modifiers: .command, pasted: nil, isPaste: true)],
                           layout: nil) == [],
                "a pasteboard with no words pastes nothing")
        #expect(Rule.typed([Stroke(characters: "v", keyCode: 9, modifiers: .command, pasted: "two\nlines", isPaste: true)],
                           layout: nil)
                == [.text("two\nlines")], "the words as they are, line breaks included")
        #expect(Rule.query("lantern", typing: Rule.typed([paste], layout: nil)) == "meadow",
                "a paste replaces the field's selected words")
        let acute = Stroke(characters: "", keyCode: 14, modifiers: .option)
        #expect(Rule.typed([acute, paste], layout: try usLayout()) == [.text("´"), .text("meadow")],
                "an accent still waiting lands before the paste")
        // The paste is the hold's decision when it kept the key, carried with
        // it: on a layout whose ⌘ changes the key's spelling (Dvorak–QWERTY ⌘,
        // where the key that types "v" types "." with ⌘ down) the key kept as
        // ⌘V carries "." — and still pastes.
        let keptAsPaste = Stroke(characters: ".", keyCode: 47, modifiers: .command, pasted: "meadow", isPaste: true)
        #expect(Rule.typed([keptAsPaste], layout: nil) == [.text("meadow")],
                "a key the hold kept as ⌘V pastes, whatever characters it carries")
    }

    /// **The paste decision rides the kept key.** On a layout whose ⌘ changes
    /// the key's spelling (Dvorak–QWERTY ⌘: the key that types "v" types "."
    /// with ⌘ down), the hold keeps the key as ⌘V by its characters ignoring
    /// modifiers — and where it lands off the field it lands the pasteboard's
    /// words, never the "." its characters carry.
    @Test func aKeyKeptAsCommandVLandsThePasteboardsWordsWhateverItsCharacters() throws {
        let rig = Rig()
        defer { rig.close() }
        rig.hold.pasteboardText = { "meadow" }
        rig.hold.arm()
        let paste = try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: .command,
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: rig.window.windowNumber,
            context: nil, characters: ".", charactersIgnoringModifiers: "v", isARepeat: false, keyCode: 47))
        type([paste])
        #expect(rig.hold.keysKept == 1, "the key was kept as ⌘V (\(rig.hold.keysKept))")
        rig.hold.end()
        #expect(rig.landed == [[.text("meadow")]], "the pasteboard's words landed, not the key's characters — \(rig.landed)")
        #expect(rig.take.string == Rig.takeText, "the take never got the key")
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }

    /// A kept key is text, a delete, or neither — read off the characters the
    /// key produced (and ⌫ / ⌦ off their key codes).
    @Test func aKeptKeyIsTextADeleteOrNeither() {
        #expect(Rule.typed(characters: "v", keyCode: 9) == .text("v"))
        #expect(Rule.typed(characters: "V", keyCode: 9) == .text("V"))
        #expect(Rule.typed(characters: " ", keyCode: 49) == .text(" "))
        #expect(Rule.typed(characters: "™", keyCode: 17) == .text("™"), "⌥2's character is text")
        #expect(Rule.typed(characters: "\u{7F}", keyCode: 51) == .deleteBackward)
        #expect(Rule.typed(characters: "\u{F728}", keyCode: 117) == .deleteForward)
        #expect(Rule.typed(characters: "\r", keyCode: 36) == .other, "⏎ is not text")
        #expect(Rule.typed(characters: "\u{3}", keyCode: 76) == .other, "⌤")
        #expect(Rule.typed(characters: "\u{1B}", keyCode: 53) == .other, "Esc")
        #expect(Rule.typed(characters: "\t", keyCode: 48) == .other, "Tab")
        #expect(Rule.typed(characters: "\u{F702}", keyCode: 123) == .other, "←")
        #expect(Rule.typed(characters: "", keyCode: 14) == .other, "a dead key alone types nothing")
    }

    /// The query the kept keys make where they land without the field: typed
    /// as the field types them the moment it takes the keyboard — its words
    /// all selected, so the first character replaces them.
    @Test func theQueryIsTypedAsTheFieldTypesIt() {
        #expect(Rule.query("", typing: [.text("h"), .text("a")]) == "ha")
        #expect(Rule.query("lantern", typing: [.text("m"), .text("e")]) == "me",
                "the field's words are selected when it takes the keyboard: the first character replaces them")
        #expect(Rule.query("lantern", typing: []) == "lantern", "nothing kept, nothing changed")
        #expect(Rule.query("lantern", typing: [.deleteBackward]) == "", "⌫ takes the selected words")
        #expect(Rule.query("lantern", typing: [.deleteBackward, .text("x")]) == "x")
        #expect(Rule.query("", typing: [.text("a"), .text("b"), .deleteBackward, .text("c")]) == "ac")
        #expect(Rule.query("", typing: [.deleteBackward]) == "")
        #expect(Rule.query("ab", typing: [.text("x"), .deleteForward]) == "x",
                "⌦ at the caret's end deletes nothing")
        #expect(Rule.query("lantern", typing: [.deleteForward, .text("y")]) == "y", "⌦ takes the selected words")
        #expect(Rule.query("", typing: [.text("a"), .text("👍🏽"), .deleteBackward]) == "a",
                "⌫ takes one whole character")
        #expect(Rule.query("lantern", typing: [.other, .text("x")]) == "x",
                "a key that is not text leaves the query and its selection as they are")
    }

    /// The U.S. layout's own key table (the pin types with it whatever layout
    /// this Mac has selected).
    private func usLayout() throws -> Data {
        let filter = [kTISPropertyInputSourceID as String: "com.apple.keylayout.US"] as CFDictionary
        let sources = try #require(
            TISCreateInputSourceList(filter, true)?.takeRetainedValue() as? [TISInputSource])
        let source = try #require(sources.first, "the U.S. layout is installed")
        let raw = try #require(TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData))
        return Unmanaged<CFData>.fromOpaque(raw).takeUnretainedValue() as Data
    }

    /// Off the field a dead key composes with the key after it as the
    /// keyboard layout composes it (⌥e then e is "é") — the accent is never
    /// dropped. A key's own characters are used everywhere else.
    @Test func aDeadKeyComposesWithTheKeyAfterItOffTheField() throws {
        let us = try usLayout()
        typealias Stroke = Rule.KeyStroke
        let acute = Stroke(characters: "", keyCode: 14, modifiers: .option)
        let umlaut = Stroke(characters: "", keyCode: 32, modifiers: .option)
        let e = Stroke(characters: "e", keyCode: 14, modifiers: [])
        let a = Stroke(characters: "a", keyCode: 0, modifiers: [])
        let v = Stroke(characters: "v", keyCode: 9, modifiers: [])
        let n = Stroke(characters: "n", keyCode: 45, modifiers: [])
        let space = Stroke(characters: " ", keyCode: 49, modifiers: [])
        let back = Stroke(characters: "\u{7F}", keyCode: 51, modifiers: [])
        #expect(Rule.typed([acute, e], layout: us) == [.text("é")])
        #expect(Rule.typed([v, acute, e, n], layout: us) == [.text("v"), .text("é"), .text("n")])
        #expect(Rule.typed([umlaut, a], layout: us) == [.text("ä")])
        #expect(Rule.typed([acute, space], layout: us) == [.text("´")], "an accent then a space types the accent")
        #expect(Rule.typed([acute], layout: us) == [.text("´")], "an accent kept last lands as itself")
        #expect(Rule.typed([acute, back], layout: us) == [], "⌫ takes back an accent still waiting")
        #expect(Rule.typed([v, back], layout: us) == [.text("v"), .deleteBackward])
        #expect(Rule.typed([v, acute, e], layout: nil) == [.text("v"), .other, .text("e")],
                "with no layout table the keys land as their own characters")

        // An accent then a key it does not compose with: the layout produces
        // the accent and then the key's own output (⌥e then ⏎ is "´\r" — the
        // probe `notes/plans/vx-1170/probes/r3f-deadkeys-probe.swift.txt`).
        // The accent lands as text; the key does what it does alone.
        let ret = Stroke(characters: "\r", keyCode: 36, modifiers: [])
        let forwardDelete = Stroke(characters: "\u{F728}", keyCode: 117, modifiers: [])
        let x = Stroke(characters: "x", keyCode: 7, modifiers: [])
        #expect(Rule.typed([acute, ret], layout: us) == [.text("´"), .other], "an accent then ⏎: the accent lands, ⏎ does nothing")
        #expect(Rule.typed([acute, forwardDelete], layout: us) == [.text("´"), .deleteForward], "an accent then ⌦")
        #expect(Rule.typed([acute, x], layout: us) == [.text("´"), .text("x")], "an accent then a key it does not compose with")
        // Two dead keys in a row: the second ends the first, which lands, and
        // waits in its turn.
        #expect(Rule.typed([acute, umlaut, a], layout: us) == [.text("´"), .text("ä")], "⌥e ⌥u a")
        #expect(Rule.typed([acute, umlaut], layout: us) == [.text("´"), .text("¨")], "two accents with nothing after: both land")
    }

    // MARK: - The door, on a bare window

    /// A bare window: a text view that holds the keyboard (the take at ⌘F),
    /// a text field (the bar's field), and a hold wired to them.
    @MainActor
    private final class Rig {
        let window: NSWindow
        let take: NSTextView
        let field: NSTextField
        let hold = TakesFindKeyHold()
        var fieldHolds = false
        var landed: [[Typed]] = []
        static let takeText = "Her take, untouched."

        init(center: NotificationCenter = .default) {
            window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 600, height: 400),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let content = NSView(frame: NSRect(x: 0, y: 0, width: 600, height: 400))
            take = NSTextView(frame: NSRect(x: 20, y: 200, width: 400, height: 120))
            take.isEditable = true
            take.string = Self.takeText
            field = NSTextField(frame: NSRect(x: 20, y: 20, width: 300, height: 24))
            field.isEditable = true
            content.addSubview(take)
            content.addSubview(field)
            window.contentView = content
            window.makeKeyAndOrderFront(nil)
            window.makeFirstResponder(take)
            take.setSelectedRange(NSRange(location: 0, length: 0))
            hold.window = window
            hold.center = center
            // Weak: a hold that outlives its rig (a pin failing midway) must
            // read nothing, never crash the host.
            hold.fieldHoldsKeyboard = { [weak self] in self?.fieldHolds ?? false }
            hold.landInQuery = { [weak self] in self?.landed.append($0) }
            hold.layout = { nil }
        }

        func close() {
            window.orderOut(nil)
            window.close()
        }

        /// What the field's editor holds.
        var fieldText: String { (field.currentEditor() as? NSTextView)?.string ?? field.stringValue }
    }

    private static let codes: [Character: UInt16] = [
        "a": 0, "b": 11, "d": 2, "e": 14, "o": 31, "r": 15, "s": 1, "w": 13]

    private func keys(_ text: String, _ window: NSWindow) throws -> [NSEvent] {
        var events: [NSEvent] = []
        for character in text {
            let code = try #require(Self.codes[character], "a key code for \(character)")
            for type in [NSEvent.EventType.keyDown, .keyUp] {
                events.append(try #require(NSEvent.keyEvent(
                    with: type, location: .zero, modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                    context: nil, characters: String(character),
                    charactersIgnoringModifiers: String(character), isARepeat: false, keyCode: code)))
            }
        }
        return events
    }

    /// Posts the events and dispatches every queued one as the app's own loop
    /// does — dequeued, then sent — with nothing between.
    private func type(_ events: [NSEvent]) {
        for event in events { NSApp.postEvent(event, atStart: false) }
        while let event = NSApp.nextEvent(
            matching: [.keyDown, .keyUp, .leftMouseDown, .leftMouseUp],
            until: .distantPast, inMode: .default, dequeue: true
        ) {
            NSApp.sendEvent(event)
        }
    }

    private func pump(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func turns(_ seconds: TimeInterval) async {
        let until = Date().addingTimeInterval(seconds)
        repeat {
            pump(0.01)
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
        } while Date() < until
    }

    private static var boundSeconds: Double {
        let parts = TakesFindKeyHold.bound.components
        return Double(parts.seconds) + Double(parts.attoseconds) / 1e18
    }

    /// Nothing listens until the hold arms, one monitor while it holds
    /// however often it is armed, and none the moment it ends.
    @Test func nothingListensUntilTheHoldArmsAndNothingAfterItEnds() {
        let rig = Rig()
        defer { rig.close() }
        #if DEBUG
        let atRest = TakesFindKeyHold.monitorsInstalled
        #expect(atRest == 0, "at rest no monitor is installed (\(atRest))")
        #endif
        #expect(!rig.hold.isHolding)
        rig.hold.arm()
        #expect(rig.hold.isHolding, "⌘F armed the hold")
        rig.hold.arm()
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 1, "one monitor while it holds, armed twice")
        #endif
        rig.hold.end()
        #expect(!rig.hold.isHolding)
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0, "the monitor is gone the moment the hold ends")
        #endif
    }

    /// **A hold freed while it holds leaves no monitor behind.** Its board
    /// gone (the last reference dropped mid-hold), the hold ends on its way
    /// out: the monitor count is back where it was, in either host.
    @Test func aHoldFreedWhileItHoldsLeavesNoMonitor() async {
        let rig = Rig()
        defer { rig.close() }
        #if DEBUG
        let before = TakesFindKeyHold.monitorsInstalled
        #endif
        var hold: TakesFindKeyHold? = TakesFindKeyHold()
        weak let watched = hold
        hold?.window = rig.window
        hold?.arm()
        let heldBeforeItWent = hold?.isHolding == true
        hold = nil
        await Task.yield()
        #expect(heldBeforeItWent, "premise: the hold held before it went")
        #expect(watched == nil, "premise: nothing else kept the hold alive")
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == before,
                "the hold's monitor went with it (\(TakesFindKeyHold.monitorsInstalled), was \(before))")
        #endif
    }

    /// **The field path.** Keys typed while the take holds the keyboard are
    /// kept — the take never sees them — and once the field holds the
    /// keyboard they are typed into it in order; a key typed between the
    /// field's report and the hand-over joins the end of the line, and keys
    /// after the hand-over go straight to the field.
    @Test func whenTheFieldTakesTheKeyboardTheKeptKeysAreTypedThereInOrder() async throws {
        let rig = Rig()
        defer { rig.close() }
        rig.hold.arm()
        type(try keys("wor", rig.window))
        #expect(rig.take.string == Rig.takeText, "the take never saw a kept key — it reads \(rig.take.string)")
        #expect(rig.hold.keysKept == 3, "the three letters were kept (\(rig.hold.keysKept))")
        rig.window.makeFirstResponder(rig.field)
        rig.fieldHolds = true
        rig.hold.fieldTookTheKeyboard()
        type(try keys("d", rig.window))
        await turns(0.1)
        #expect(rig.fieldText == "word", "the kept keys, in order, then the one typed meanwhile — it reads \(rig.fieldText)")
        #expect(!rig.hold.isHolding, "the hand-over ended the hold")
        #expect(rig.hold.keysHandedToTheField == 4)
        type(try keys("s", rig.window))
        #expect(rig.fieldText == "words", "a key after the hand-over goes straight to the field — it reads \(rig.fieldText)")
        #expect(rig.take.string == Rig.takeText, "the take never saw a key")
        #expect(rig.landed.isEmpty, "nothing landed in the query off the field")
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }

    /// **A kept Tab that takes the keyboard to another text field ends the
    /// hand-over there.** The window has one field editor; a Tab in the find
    /// field moves it to the next field (on the board, her note's title), so
    /// "a field editor holds the keyboard" stays true while THE FIND FIELD no
    /// longer does. The key after the Tab is never typed into that other
    /// field: it lands in the find query.
    @Test func aKeyKeptBehindATabToAnotherFieldLandsInTheQueryNeverInThatField() async throws {
        let rig = Rig()
        defer { rig.close() }
        let other = NSTextField(frame: NSRect(x: 340, y: 20, width: 200, height: 24))
        other.isEditable = true
        let content = try #require(rig.window.contentView)
        content.addSubview(other)
        rig.field.nextKeyView = other
        rig.hold.arm()
        let tab = try [NSEvent.EventType.keyDown, .keyUp].map { kind in
            try #require(NSEvent.keyEvent(
                with: kind, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: rig.window.windowNumber,
                context: nil, characters: "\t", charactersIgnoringModifiers: "\t", isARepeat: false, keyCode: 48))
        }
        type(try keys("a", rig.window) + tab + keys("b", rig.window))
        #expect(rig.hold.keysKept == 3, "premise: a, Tab and b were kept (\(rig.hold.keysKept))")
        rig.window.makeFirstResponder(rig.field)
        rig.fieldHolds = true
        rig.hold.fieldTookTheKeyboard()
        await turns(0.1)
        let editingOwner: AnyObject? = (rig.window.firstResponder as? NSTextView)?.delegate
        #expect(editingOwner === other, "premise: the kept Tab took the keyboard into the other field")
        let otherText = (other.currentEditor() as? NSTextView)?.string ?? other.stringValue
        #expect(rig.field.stringValue == "a", "the find field got the key before the Tab — it reads \(rig.field.stringValue)")
        #expect(otherText.isEmpty, "the other field got nothing — it reads \(otherText)")
        #expect(rig.landed == [[.text("b")]], "the key after the Tab landed in the find query — \(rig.landed)")
        #expect(rig.hold.keysHandedToTheField == 2 && rig.hold.keysLandedInTheQuery == 1,
                "a and Tab to the field, b to the query (\(rig.hold.keysHandedToTheField), \(rig.hold.keysLandedInTheQuery))")
        #expect(rig.take.string == Rig.takeText, "the take never saw a key")
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }

    /// **(e2) The bound.** The field never takes the keyboard: when the bound
    /// runs out the kept keys land in the query, and the hold is gone.
    @Test func theBoundEndsAHoldTheFieldNeverTookAndTheKeysLandInTheQuery() async throws {
        let rig = Rig()
        defer { rig.close() }
        rig.hold.arm()
        type(try keys("rose", rig.window))
        #expect(rig.landed.isEmpty, "nothing lands before the bound")
        await turns(Self.boundSeconds + 0.3)
        #expect(rig.landed == [[.text("r"), .text("o"), .text("s"), .text("e")]],
                "the kept keys landed in the query, in order — \(rig.landed)")
        #expect(!rig.hold.isHolding)
        #expect(rig.take.string == Rig.takeText, "the take never saw a kept key")
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }

    /// **The bound holds on once while the bar's request for its field is
    /// still outstanding.** The bar up, the field without the keyboard, and
    /// the take still holding it as at ⌘F (a main thread stalled before the
    /// update that carries the request out): at the first bound nothing
    /// lands and the hold holds on; at the second the kept keys land in the
    /// query.
    @Test func theBoundHoldsOnOnceWhileTheFieldsRequestIsOutstanding() async throws {
        let rig = Rig()
        defer { rig.close() }
        rig.hold.barIsPresented = { true }
        rig.hold.arm()
        type(try keys("ab", rig.window))
        await turns(Self.boundSeconds + 0.2)
        #expect(rig.hold.boundsRanOut == 1, "premise: the first bound ran out (\(rig.hold.boundsRanOut))")
        #expect(rig.window.firstResponder === rig.take, "premise: the take still holds the keyboard, as at ⌘F")
        #expect(rig.landed.isEmpty, "nothing landed at the first bound — \(rig.landed)")
        #expect(rig.hold.isHolding, "the hold held on past the first bound")
        await turns(Self.boundSeconds + 0.3)
        #expect(rig.landed == [[.text("a"), .text("b")]], "at the second bound the kept keys landed in the query — \(rig.landed)")
        #expect(!rig.hold.isHolding)
        #expect(rig.take.string == Rig.takeText, "the take never saw a kept key")
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }

    /// **A request carried out elsewhere ends the hold at the first bound.**
    /// The bar up and the field without the keyboard, but the keyboard has
    /// moved since ⌘F (the request carried out against another view — the
    /// misroute): nothing is outstanding, so the first bound lands the kept
    /// keys in the query, as it always did.
    @Test func theBoundLandsAtOnceWhenTheKeyboardMovedElsewhere() async throws {
        let rig = Rig()
        defer { rig.close() }
        rig.hold.barIsPresented = { true }
        rig.hold.arm()
        type(try keys("ab", rig.window))
        rig.window.makeFirstResponder(nil)
        #expect(rig.window.firstResponder !== rig.take, "premise: the keyboard left the take")
        await turns(Self.boundSeconds + 0.3)
        #expect(rig.hold.boundsRanOut == 1, "premise: the first bound ran out (\(rig.hold.boundsRanOut))")
        #expect(rig.landed == [[.text("a"), .text("b")]], "the first bound landed the kept keys in the query — \(rig.landed)")
        #expect(!rig.hold.isHolding)
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }

    /// **(e1) Her click.** A mouse-down ends the hold at once; the kept keys
    /// land in the query before the click acts.
    @Test func herClickEndsTheHoldAndTheKeptKeysLandInTheQuery() throws {
        let rig = Rig()
        defer { rig.close() }
        rig.hold.arm()
        type(try keys("ab", rig.window))
        let point = NSPoint(x: 500, y: 100)  // the bare content view, beside both views
        let stamp = ProcessInfo.processInfo.systemUptime
        let down = try #require(NSEvent.mouseEvent(
            with: .leftMouseDown, location: point, modifierFlags: [], timestamp: stamp,
            windowNumber: rig.window.windowNumber, context: nil, eventNumber: 1, clickCount: 1, pressure: 1))
        let up = try #require(NSEvent.mouseEvent(
            with: .leftMouseUp, location: point, modifierFlags: [], timestamp: stamp + 0.05,
            windowNumber: rig.window.windowNumber, context: nil, eventNumber: 2, clickCount: 1, pressure: 0))
        type([down, up])
        #expect(rig.landed == [[.text("a"), .text("b")]], "her click landed the kept keys in the query — \(rig.landed)")
        #expect(!rig.hold.isHolding, "her click ended the hold")
        #expect(rig.take.string == Rig.takeText)
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }

    /// **⌘V in the gap is kept** (A-1170-32): the take that holds the
    /// keyboard never gets the paste; where the field never takes the
    /// keyboard, the pasteboard's words land in the query.
    @Test func aCommandVKeptOffTheFieldLandsThePasteboardsWordsInTheQuery() async throws {
        let rig = Rig()
        defer { rig.close() }
        rig.hold.pasteboardText = { "meadow" }
        rig.hold.arm()
        let stamp = ProcessInfo.processInfo.systemUptime
        let paste = try [NSEvent.EventType.keyDown, .keyUp].map { type in
            try #require(NSEvent.keyEvent(
                with: type, location: .zero, modifierFlags: .command, timestamp: stamp,
                windowNumber: rig.window.windowNumber, context: nil, characters: "v",
                charactersIgnoringModifiers: "v", isARepeat: false, keyCode: 9))
        }
        type(paste)
        #expect(rig.take.string == Rig.takeText, "the paste never reached the take — it reads \(rig.take.string)")
        #expect(rig.hold.keysKept == 1, "⌘V was kept (\(rig.hold.keysKept))")
        await turns(Self.boundSeconds + 0.3)
        #expect(rig.landed == [[.text("meadow")]], "the pasteboard's words landed in the query — \(rig.landed)")
        #expect(!rig.hold.isHolding)
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }

    /// **The window closing** mid-hold: the kept keys land in the query (the
    /// session's find memory outlives the board).
    @Test func theWindowClosingEndsTheHoldIntoTheQuery() throws {
        let rig = Rig()
        rig.hold.arm()
        type(try keys("ab", rig.window))
        rig.close()
        #expect(rig.landed == [[.text("a"), .text("b")]], "the window's closing landed the kept keys — \(rig.landed)")
        #expect(!rig.hold.isHolding)
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }

    /// **The app or the window losing the keyboard** mid-hold: the kept keys
    /// land in the query. The notifications go to a private center, so no
    /// other listener in the host hears a resign that did not happen.
    @Test func theAppOrTheWindowLosingTheKeyboardEndsTheHoldIntoTheQuery() throws {
        let center = NotificationCenter()
        let rig = Rig(center: center)
        defer { rig.close() }
        rig.hold.arm()
        type(try keys("ab", rig.window))
        center.post(name: NSApplication.didResignActiveNotification, object: NSApp)
        #expect(rig.landed == [[.text("a"), .text("b")]], "the app losing the front landed the kept keys — \(rig.landed)")
        #expect(!rig.hold.isHolding)

        rig.hold.arm()
        type(try keys("e", rig.window))
        center.post(name: NSWindow.didResignKeyNotification, object: rig.window)
        #expect(rig.landed.last == [.text("e")], "the window losing the keyboard landed the kept key — \(rig.landed)")
        #expect(!rig.hold.isHolding)
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }

    // MARK: - The board's window reader

    /// **The board's window reader is never a click target.** It stands
    /// behind the whole board (a background the board's size), so a click
    /// inside it must pass through to whatever the board draws there.
    @Test func theWindowReaderIsNeverAClickTarget() {
        let reader = TakesFindKeyHold.WindowReader.ReaderView(frame: NSRect(x: 0, y: 0, width: 300, height: 200))
        #expect(reader.hitTest(NSPoint(x: 150, y: 100)) == nil, "a click inside the reader passes through it")
    }

    /// **The board leaving its window lands the kept keys on the next turn,
    /// not inside the move.** SwiftUI moves the board's reader out of its
    /// window inside the view update that unmounts the board; the kept keys'
    /// landing writes the find's query, so it waits for the next main-queue
    /// turn — and the keys still land.
    @Test func theBoardLeavingItsWindowLandsTheKeptKeysOnTheNextTurn() async throws {
        let rig = Rig()
        defer { rig.close() }
        let reader = TakesFindKeyHold.WindowReader.ReaderView(frame: .zero)
        reader.hold = rig.hold
        // The rig gave the hold its window; the reader must give it again.
        rig.hold.window = nil
        let content = try #require(rig.window.contentView)
        content.addSubview(reader)
        #expect(rig.hold.window === rig.window, "premise: the reader told the hold its window")
        rig.hold.arm()
        type(try keys("ab", rig.window))
        reader.removeFromSuperview()
        let landedInsideTheMove = rig.landed
        await turns(0.1)
        #expect(landedInsideTheMove.isEmpty, "nothing landed inside the move out of the window — \(landedInsideTheMove)")
        #expect(rig.landed == [[.text("a"), .text("b")]], "the kept keys landed on the next turn — \(rig.landed)")
        #expect(!rig.hold.isHolding, "the board leaving ended the hold")
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }

    /// **A board back in its window before that turn keeps the hold.** SwiftUI
    /// can move a view out of its window and back within one layout pass
    /// (TEXTKIT2_NOTES §3, the detached first responder); the board did not
    /// leave, so the hold holds on and nothing lands.
    @Test func aBoardBackInItsWindowBeforeTheTurnKeepsTheHold() async throws {
        let rig = Rig()
        defer { rig.close() }
        let reader = TakesFindKeyHold.WindowReader.ReaderView(frame: .zero)
        reader.hold = rig.hold
        let content = try #require(rig.window.contentView)
        content.addSubview(reader)
        rig.hold.arm()
        type(try keys("ab", rig.window))
        reader.removeFromSuperview()
        content.addSubview(reader)
        await turns(0.1)
        #expect(rig.hold.isHolding, "the board came back before the turn: the hold still holds")
        #expect(rig.landed.isEmpty, "nothing landed — \(rig.landed)")
        rig.hold.end()
        #expect(rig.landed == [[.text("a"), .text("b")]], "every kept key was still there — \(rig.landed)")
        #if DEBUG
        #expect(TakesFindKeyHold.monitorsInstalled == 0)
        #endif
    }
}
