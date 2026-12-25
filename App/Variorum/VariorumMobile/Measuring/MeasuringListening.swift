//
//  MeasuringListening.swift
//  VariorumMobile
//
//  VM-297 — HEARING EACH REPLACEMENT THE EDITOR'S TEXT STORAGE RECEIVES. This
//  file is compiled into the measuring build only (`MEASURING_BUILD`, the phone
//  target's Debug configuration on the measuring branch).
//
//  A storage's delegate and its notifications tell one joint range for a whole
//  editing pass, so two replacements made in one pass read as one. The listener
//  stands at the calls that change characters instead: the storage the text view
//  ALREADY HAS is given a subclass of its own class, made at run time, which hears
//  each such call and then runs the class's own code. The object, its contents,
//  its way of fixing attributes and its delegate stay today's. That it only
//  observes is what `MeasuringListeningTests` holds, against the stock storage.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, P2 and D-25.)
//
//  The recorder puts it on as an editor is attached in a note the build seeded,
//  while Record is on, and takes it off as the note is left. Nothing else in the
//  app installs it. It draws nothing, writes no attribute, moves no selection and
//  tells the editor nothing.
//

#if MEASURING_BUILD

import ObjectiveC
import UIKit

/// One replacement, as the call that made it was asked: the range before it, what stood there, what came in its place.
nonisolated struct MeasuringHeard: Equatable, Sendable {
    let range: NSRange
    let old: MeasuringText
    let new: MeasuringText
    /// The storage's method that was called, by its public name.
    let call: String
    /// The names of the attributes the new text arrived with and was given in the same pass, where they are asked for
    /// (`MeasuringEar.namesAttributes`). Names only.
    var attributes: [String] = []
}

/// Calls that write attributes, counted and joined into one range.
nonisolated struct MeasuringAttributeWrites: Equatable, Sendable {
    private(set) var count = 0
    private(set) var range: NSRange?

    mutating func add(_ written: NSRange) {
        count += 1
        range = range.map { NSUnionRange($0, written) } ?? written
    }
}

/// Where the listener keeps what it heard, and the page as the heard replacements make it: each is made on that copy as
/// it is heard, so no text longer than `MeasuringText` keeps has to be held.
///
/// A call that a class answers by calling another of the calls listened to is noted once, as the outermost asked it.
nonisolated final class MeasuringEar {
    private(set) var heard: [MeasuringHeard] = []
    /// When the first of `heard` was asked.
    private(set) var firstHeardAt: UInt64?
    let page: NSMutableString
    /// The attribute calls heard while a report was being answered: the editor's own writes.
    private(set) var writesInAReport = MeasuringAttributeWrites()
    /// Every other attribute call: UIKit's, the fixing's, and the editor's between two changes.
    private(set) var writesOutside = MeasuringAttributeWrites()
    /// What the hearing itself has cost, in nanoseconds: in all, and for `heard` alone.
    private(set) var spent: UInt64 = 0
    private(set) var spentOnHeard: UInt64 = 0
    /// Whether each replacement keeps the names of its text's attributes.
    let namesAttributes: Bool

    private let now: () -> UInt64
    private var depth = 0
    private var reports = 0

    init(page: NSString = "", namesAttributes: Bool = false, now: @escaping () -> UInt64 = MeasuringClock.now) {
        self.page = NSMutableString(string: page as String)
        self.namesAttributes = namesAttributes
        self.now = now
    }

    /// Notes the call when it is the outermost, and then makes the change. It is noted BEFORE the characters change: a
    /// change made outside an editing session is reported from inside this very call. `characters` is the storage's own
    /// backing string: reading it asks for no attribute, so it cannot set off attribute fixing.
    func hear(
        _ call: String, of range: NSRange?, in characters: NSString, to new: @autoclosure () -> NSString,
        wearing: @autoclosure () -> NSAttributedString? = nil, change: () -> Void
    ) {
        if depth == 0 {
            let began = now()
            let asked = range ?? NSRange(location: 0, length: characters.length)
            // A range past the end is the class's own to refuse: it raises in `change`, as it does unheard.
            let stands = asked.location >= 0 && asked.upperBound <= characters.length
            let text = new()
            var one = MeasuringHeard(
                range: asked, old: stands ? MeasuringText(characters, asked) : MeasuringText(""),
                new: MeasuringText(text), call: call)
            if namesAttributes, let worn = wearing() { one.attributes = Self.names(in: worn) }
            heard.append(one)
            if asked.location >= 0, asked.upperBound <= page.length {
                page.replaceCharacters(in: asked, with: text as String)
            }
            if firstHeardAt == nil { firstHeardAt = began }
            let cost = now() - began
            spent += cost
            spentOnHeard += cost
        }
        depth += 1
        defer { depth -= 1 }
        change()
    }

    /// The same for a call that writes attributes and changes no character. One made from inside a heard call is that
    /// call's own.
    func hearAttributes(_ range: NSRange, naming names: @autoclosure () -> [String], change: () -> Void) {
        if depth == 0 {
            let began = now()
            if reports > 0 { writesInAReport.add(range) } else { writesOutside.add(range) }
            if namesAttributes, reports == 0, let last = heard.indices.last {
                heard[last].attributes = Set(heard[last].attributes).union(names()).sorted()
            }
            spent += now() - began
        }
        depth += 1
        defer { depth -= 1 }
        change()
    }

    /// The names worn in `text`, of its first few runs: a pasted page is not walked whole.
    private static func names(in text: NSAttributedString) -> [String] {
        var names: Set<String> = []
        var runs = 0
        text.enumerateAttributes(in: NSRange(location: 0, length: text.length)) { worn, _, stop in
            names.formUnion(worn.keys.map(\.rawValue))
            runs += 1
            if runs == 8 { stop.pointee = true }
        }
        return names.sorted()
    }

    /// Everything heard since the last taking.
    func take() -> [MeasuringHeard] {
        defer { heard = []; firstHeardAt = nil; spentOnHeard = 0 }
        return heard
    }

    /// Brings the copy level with a page it was found to differ from.
    func adopt(_ standing: NSString) { page.setString(standing as String) }

    // MARK: While a report is being answered

    /// The editor begins to answer the storage's final report. A change made outside an editing session is reported from
    /// inside its own call, so the depth is put aside until the answer is over. Answers what `reportAnswered` wants back.
    func reportBegins() -> Int {
        defer { depth = 0 }
        if reports == 0 { writesInAReport = MeasuringAttributeWrites() }
        reports += 1
        return depth
    }

    func reportAnswered(_ held: Int) {
        reports -= 1
        depth = held
    }
}

// MARK: - The listener

nonisolated enum MeasuringListening {
    /// Makes `storage` say to `ear` each change of characters asked of it, and with `attributes` each writing of
    /// attributes too. False when its class has no listening subclass to give it; the storage is then as it was.
    static func listen(on storage: NSTextStorage, _ ear: MeasuringEar, attributes: Bool = false) -> Bool {
        guard let own = object_getClass(storage), !isListening(own),
              let listening = listeningClass(over: own, attributes: attributes)
        else { return false }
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

    // MARK: Whether it can be put on at all

    struct Trial: Sendable {
        /// The class of the storage a text stack makes for itself on this system.
        let storageClass: String
        let hears: Bool
    }

    /// One try in a process, on a text stack of the build's own, which no note is ever in: the storage takes the
    /// listener, one letter is put in and heard, and the storage has its own class back.
    @MainActor static let trial: Trial = {
        let content = NSTextContentStorage()
        let layout = NSTextLayoutManager()
        layout.textContainer = NSTextContainer(size: CGSize(width: 100, height: 100))
        content.addTextLayoutManager(layout)
        guard let storage = content.textStorage else { return Trial(storageClass: "none", hears: false) }
        let name = object_getClass(storage).map(NSStringFromClass) ?? "none"
        let ear = MeasuringEar()
        guard listen(on: storage, ear, attributes: true) else { return Trial(storageClass: name, hears: false) }
        storage.replaceCharacters(in: NSRange(location: 0, length: 0), with: "a")
        let heard = ear.take()
        stopListening(on: storage)
        let whole = object_getClass(storage).map(NSStringFromClass) == name
        return Trial(storageClass: name, hears: whole && heard.count == 1 && heard.first?.new == MeasuringText("a"))
    }()

    // MARK: The subclass

    private static let prefix = "MeasuringListening_"
    /// An address and nothing more: never read, never written.
    nonisolated(unsafe) private static let earKey = UnsafeRawPointer(
        UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1))

    /// The subclass of `own` that listens, made once in a process for each class and each kind of listening. It adds no
    /// instance variable, so an object of `own` can take it as it stands.
    private static func listeningClass(over own: AnyClass, attributes: Bool) -> AnyClass? {
        let name = prefix + (attributes ? "all_" : "characters_") + NSStringFromClass(own)
        if let made = objc_lookUpClass(name) { return made }
        guard let fresh = objc_allocateClassPair(own, name, 0) else { return nil }
        for hearing in characterHearings + (attributes ? attributeHearings : []) {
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
        _ call: String, _ storage: NSTextStorage, _ range: NSRange?, _ new: @autoclosure () -> NSString,
        wearing: @autoclosure () -> NSAttributedString? = nil, _ change: () -> Void
    ) {
        guard let ear = ear(of: storage) else { return change() }
        ear.hear(call, of: range, in: storage.mutableString, to: new(), wearing: wearing(), change: change)
    }

    private static func hearAttributes(
        _ storage: NSTextStorage, _ range: NSRange, naming names: @autoclosure () -> [String], _ change: () -> Void
    ) {
        guard let ear = ear(of: storage) else { return change() }
        ear.hearAttributes(range, naming: names(), change: change)
    }

    /// One call to listen to: its name, and the body that hears it and then runs the class's own code.
    private struct Hearing {
        let name: String
        let body: (_ stock: IMP, _ selector: Selector) -> IMP
    }

    /// Every public call of a mutable attributed string that can change characters. The first two are the ones a storage
    /// is built on; the other four may or may not go through them in the class at hand, and are noted once either way.
    private static var characterHearings: [Hearing] { [
        Hearing(name: "replaceCharactersInRange:withString:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSRange, NSString) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSRange, NSString) -> Void = { storage, range, text in
                hear("replace, a string", storage, range, text) { own(storage, selector, range, text) }
            }
            return imp_implementationWithBlock(body)
        },
        Hearing(name: "replaceCharactersInRange:withAttributedString:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSRange, NSAttributedString) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSRange, NSAttributedString) -> Void = { storage, range, text in
                hear("replace, an attributed string", storage, range, text.string as NSString, wearing: text) {
                    own(storage, selector, range, text)
                }
            }
            return imp_implementationWithBlock(body)
        },
        Hearing(name: "insertAttributedString:atIndex:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSAttributedString, Int) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSAttributedString, Int) -> Void = { storage, text, index in
                let place = NSRange(location: index, length: 0)
                hear("insert", storage, place, text.string as NSString, wearing: text) {
                    own(storage, selector, text, index)
                }
            }
            return imp_implementationWithBlock(body)
        },
        Hearing(name: "appendAttributedString:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSAttributedString) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSAttributedString) -> Void = { storage, text in
                let place = NSRange(location: storage.length, length: 0)
                hear("append", storage, place, text.string as NSString, wearing: text) {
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
                hear("set the whole text", storage, nil, text.string as NSString, wearing: text) {
                    own(storage, selector, text)
                }
            }
            return imp_implementationWithBlock(body)
        },
    ] }

    /// The four public calls that write attributes and no character. The editor's own writes inside the final report
    /// make no report of their own, so nothing but these tells of them.
    private static var attributeHearings: [Hearing] { [
        Hearing(name: "setAttributes:range:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSDictionary?, NSRange) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSDictionary?, NSRange) -> Void = { storage, worn, range in
                hearAttributes(storage, range, naming: names(in: worn)) { own(storage, selector, worn, range) }
            }
            return imp_implementationWithBlock(body)
        },
        Hearing(name: "addAttribute:value:range:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSString, AnyObject, NSRange) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSString, AnyObject, NSRange) -> Void = {
                storage, name, value, range in
                hearAttributes(storage, range, naming: [name as String]) { own(storage, selector, name, value, range) }
            }
            return imp_implementationWithBlock(body)
        },
        Hearing(name: "addAttributes:range:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSDictionary, NSRange) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSDictionary, NSRange) -> Void = { storage, worn, range in
                hearAttributes(storage, range, naming: names(in: worn)) { own(storage, selector, worn, range) }
            }
            return imp_implementationWithBlock(body)
        },
        Hearing(name: "removeAttribute:range:") { stock, selector in
            typealias Call = @convention(c) (NSTextStorage, Selector, NSString, NSRange) -> Void
            let own = unsafeBitCast(stock, to: Call.self)
            let body: @convention(block) (NSTextStorage, NSString, NSRange) -> Void = { storage, name, range in
                hearAttributes(storage, range, naming: []) { own(storage, selector, name, range) }
            }
            return imp_implementationWithBlock(body)
        },
    ] }

    private static func names(in worn: NSDictionary?) -> [String] {
        (worn?.allKeys ?? []).compactMap { $0 as? String }
    }
}

#endif
