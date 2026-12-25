//
//  MeasuringListening.swift
//  VariorumMobile
//
//  VM-297 — TWO WAYS TO HEAR EACH REPLACEMENT THE EDITOR'S TEXT STORAGE RECEIVES.
//  This file is compiled into the measuring build only (`MEASURING_BUILD`, the
//  phone target's Debug configuration on the measuring branch). NOTHING IN THE
//  APP INSTALLS EITHER: one hosted suite (`MeasuringListeningTests`) puts both,
//  and the stock storage, through the same edits, and the record build keeps the
//  one that is an observer. (`notes/plans/vm-297-phone-editor-measuring-build.md`,
//  P2 and session B1a.)
//
//  A storage's delegate and its notifications tell one joint range for a whole
//  editing pass, so two replacements made in one pass read as one. Both listeners
//  here stand at the calls that change characters instead:
//  · `MeasuringListening.listen(on:_:)` gives the storage the text view ALREADY
//    HAS a subclass of its own class, made at run time, which hears each such
//    call and then runs the class's own code;
//  · `MeasuringTextStorage` is a storage of our own, handed to the content storage
//    before the view is made.
//
//  Neither draws, writes an attribute, moves a selection or tells the editor
//  anything.
//

#if MEASURING_BUILD

import ObjectiveC
import UIKit

/// One replacement, as the call that made it was asked: the range before it, what stood there, what came in its place.
nonisolated struct MeasuringHeard: Equatable, Sendable {
    let range: NSRange
    let old: String
    let new: String
    /// The storage's method that was called, by its public name.
    let call: String
}

/// Where a listener keeps what it heard. A call that a class answers by calling another of the calls listened to is
/// noted once, as the outermost asked it.
nonisolated final class MeasuringEar {
    private(set) var heard: [MeasuringHeard] = []
    private var depth = 0

    /// Notes the call when it is the outermost, BEFORE the characters change, and then makes the change. `characters` is
    /// the storage's own backing string: reading it asks for no attribute, so it cannot set off attribute fixing.
    func hear(
        _ call: String, of range: NSRange?, in characters: NSString, to new: @autoclosure () -> String,
        change: () -> Void
    ) {
        if depth == 0 {
            let asked = range ?? NSRange(location: 0, length: characters.length)
            // A range past the end is the class's own to refuse: it raises in `change`, as it does unheard.
            let stands = asked.location >= 0 && asked.upperBound <= characters.length
            heard.append(MeasuringHeard(
                range: asked, old: stands ? characters.substring(with: asked) : "", new: new(), call: call))
        }
        depth += 1
        defer { depth -= 1 }
        change()
    }

    /// Everything heard since the last taking.
    func take() -> [MeasuringHeard] {
        defer { heard = [] }
        return heard
    }
}

// MARK: - Way 1: the storage that is already there

nonisolated enum MeasuringListening {
    /// Makes `storage` say to `ear` each change of characters asked of it. False when its class has no listening subclass
    /// to give it; the storage is then as it was.
    static func listen(on storage: NSTextStorage, _ ear: MeasuringEar) -> Bool {
        guard let own = object_getClass(storage), let listening = listeningClass(over: own) else { return false }
        objc_setAssociatedObject(storage, earKey, ear, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        object_setClass(storage, listening)
        return object_getClass(storage) === listening
    }

    /// Gives `storage` its own class back. Nothing else of it was changed.
    static func stopListening(on storage: NSTextStorage) {
        guard let listening = object_getClass(storage), isListening(listening),
              let own = class_getSuperclass(listening)
        else { return }
        object_setClass(storage, own)
        objc_setAssociatedObject(storage, earKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    /// Whether `kind` is one of the subclasses made here.
    static func isListening(_ kind: AnyClass) -> Bool {
        NSStringFromClass(kind).hasPrefix(prefix)
    }

    // MARK: The subclass

    private static let prefix = "MeasuringListening_"
    /// An address and nothing more: never read, never written.
    nonisolated(unsafe) private static let earKey = UnsafeRawPointer(
        UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1))

    /// The subclass of `own` that listens, made once in a process for each class. It adds no instance variable, so an
    /// object of `own` can take it as it stands.
    private static func listeningClass(over own: AnyClass) -> AnyClass? {
        if isListening(own) { return own }
        let name = prefix + NSStringFromClass(own)
        if let made = objc_lookUpClass(name) { return made }
        guard let fresh = objc_allocateClassPair(own, name, 0) else { return nil }
        for hearing in hearings {
            let selector = Selector((hearing.name))
            guard let method = class_getInstanceMethod(own, selector),
                  let stock = class_getMethodImplementation(own, selector)
            else { continue }
            class_addMethod(fresh, selector, hearing.body(stock, selector), method_getTypeEncoding(method))
        }
        objc_registerClassPair(fresh)
        return fresh
    }

    private static func ear(of storage: NSTextStorage) -> MeasuringEar? {
        objc_getAssociatedObject(storage, earKey) as? MeasuringEar
    }

    private static func hear(
        _ call: String, _ storage: NSTextStorage, _ range: NSRange?, _ new: @autoclosure () -> String,
        _ change: () -> Void
    ) {
        guard let ear = ear(of: storage) else { return change() }
        ear.hear(call, of: range, in: storage.mutableString, to: new(), change: change)
    }

    /// One call to listen to: its name, and the body that hears it and then runs the class's own code.
    private struct Hearing {
        let name: String
        let body: (_ stock: IMP, _ selector: Selector) -> IMP
    }

    /// Every public call of a mutable attributed string that can change characters. The first two are the ones a storage
    /// is built on; the other four may or may not go through them in the class at hand, and are noted once either way.
    private static var hearings: [Hearing] { [
        Hearing(name: "replaceCharactersInRange:withString:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSRange, NSString) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSRange, NSString) -> Void = { storage, range, text in
                hear("replace, a string", storage, range, text as String) { own(storage, selector, range, text) }
            }
            return imp_implementationWithBlock(body)
        },
        Hearing(name: "replaceCharactersInRange:withAttributedString:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSRange, NSAttributedString) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSRange, NSAttributedString) -> Void = { storage, range, text in
                hear("replace, an attributed string", storage, range, text.string) { own(storage, selector, range, text) }
            }
            return imp_implementationWithBlock(body)
        },
        Hearing(name: "insertAttributedString:atIndex:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSAttributedString, Int) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSAttributedString, Int) -> Void = { storage, text, index in
                hear("insert", storage, NSRange(location: index, length: 0), text.string) {
                    own(storage, selector, text, index)
                }
            }
            return imp_implementationWithBlock(body)
        },
        Hearing(name: "appendAttributedString:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSAttributedString) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSAttributedString) -> Void = { storage, text in
                hear("append", storage, NSRange(location: storage.length, length: 0), text.string) {
                    own(storage, selector, text)
                }
            }
            return imp_implementationWithBlock(body)
        },
        Hearing(name: "deleteCharactersInRange:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSRange) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSRange) -> Void = { storage, range in
                hear("delete", storage, range, "") { own(storage, selector, range) }
            }
            return imp_implementationWithBlock(body)
        },
        Hearing(name: "setAttributedString:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSAttributedString) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSAttributedString) -> Void = { storage, text in
                hear("set the whole text", storage, nil, text.string) { own(storage, selector, text) }
            }
            return imp_implementationWithBlock(body)
        },
    ] }
}

// MARK: - Way 2: a storage of our own

/// A text storage over a plain attributed string. Each public call that changes it is ONE editing pass of its own unless
/// the caller has opened one, as the stock class's are: the attributed replacement is written out here because the
/// inherited one is two changes, the characters and then their attributes.
nonisolated final class MeasuringTextStorage: NSTextStorage {
    private let text = NSMutableAttributedString()
    let ear = MeasuringEar()

    // MARK: Reading

    override var string: String { text.string }
    override var length: Int { text.length }

    override func attributes(
        at location: Int, effectiveRange range: NSRangePointer?
    ) -> [NSAttributedString.Key: Any] {
        text.attributes(at: location, effectiveRange: range)
    }

    // MARK: Changes of characters

    override func replaceCharacters(in range: NSRange, with str: String) {
        ear.hear("replace, a string", of: range, in: text.mutableString, to: str) {
            pass(.editedCharacters, range, (str as NSString).length - range.length) {
                text.replaceCharacters(in: range, with: str)
            }
        }
    }

    override func replaceCharacters(in range: NSRange, with attrString: NSAttributedString) {
        ear.hear("replace, an attributed string", of: range, in: text.mutableString, to: attrString.string) {
            pass([.editedCharacters, .editedAttributes], range, attrString.length - range.length) {
                text.replaceCharacters(in: range, with: attrString)
            }
        }
    }

    // MARK: Changes of attributes

    override func setAttributes(_ attrs: [NSAttributedString.Key: Any]?, range: NSRange) {
        pass(.editedAttributes, range, 0) { text.setAttributes(attrs, range: range) }
    }

    override func addAttribute(_ name: NSAttributedString.Key, value: Any, range: NSRange) {
        pass(.editedAttributes, range, 0) { text.addAttribute(name, value: value, range: range) }
    }

    override func addAttributes(_ attrs: [NSAttributedString.Key: Any], range: NSRange) {
        pass(.editedAttributes, range, 0) { text.addAttributes(attrs, range: range) }
    }

    override func removeAttribute(_ name: NSAttributedString.Key, range: NSRange) {
        pass(.editedAttributes, range, 0) { text.removeAttribute(name, range: range) }
    }

    private func pass(_ what: NSTextStorage.EditActions, _ range: NSRange, _ delta: Int, _ change: () -> Void) {
        beginEditing()
        change()
        edited(what, range: range, changeInLength: delta)
        endEditing()
    }
}

#endif
