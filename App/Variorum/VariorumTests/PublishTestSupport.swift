//
//  PublishTestSupport.swift
//  VariorumTests
//
//  What the publish sheet's suites share: a session on a library in memory, the
//  drawn poem in it, a note as a plain value, and a defaults suite that is the
//  test's own.
//

import Dependencies
import Foundation
import VariorumCore
@testable import Variorum

@MainActor
func withPublishSession<T>(_ body: @MainActor (AppSession) async throws -> T) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 24))
    } operation: { @MainActor in
        try await body(AppSession(database: db))
    }
}

/// Runs `body` with a memory store no other suite and no run can reach.
@MainActor
func withPublishMemory<T>(_ body: @MainActor (PublishMemoryStore) async throws -> T) async throws -> T {
    let name = "io.lduarte.Variorum.publish-tests.\(UUID().uuidString)"
    guard let defaults = UserDefaults(suiteName: name) else { fatalError("no suite of its own") }
    defer { defaults.removePersistentDomain(forName: name) }
    return try await body(PublishMemoryStore(defaults: defaults))
}

/// The drawn poem in a library (`notes/plans/vx-24/sitting-2-the-screens.html`
/// §3), by the library's ids.
struct PublishedPoem {
    let post: String
    let opening: String, middle: String, ending: String
    /// The two openings.
    let moth: String, flutters: String
    /// The three endings with words and the blank one.
    let early: String, late: String, nobody: String, blank: String
    let night: String

    static let middleWords = "The porter has gone home.\n\nOne blue lamp remains."

    @MainActor
    static func write(in session: AppSession) async throws -> PublishedPoem {
        try await session.runner.run { ops in
            let post = try ops.createPost(title: "Platform").id
            func block(_ name: String, _ text: String) throws -> (block: String, take: String) {
                let made = try ops.newBlock(in: post, text: text, registeringUndo: false)
                try ops.setBlockName(made.block.id, name: name)
                return (made.block.id, made.variant.id)
            }
            func take(_ block: String, _ text: String) throws -> String {
                let made = try ops.newBlankVariant(block)
                if !text.isEmpty { try ops.autosave(made.id, text: text, charDelta: text.count) }
                return made.id
            }
            let opening = try block("Opening", "A moth rests on the timetable.")
            let flutters = try take(opening.block, "The timetable flutters.")
            let middle = try block("Middle", middleWords)
            let ending = try block("Ending", "Your train is early.")
            let late = try take(ending.block, "I am late.")
            try ops.setTakeLabel(late, label: "night")
            let nobody = try take(ending.block, "Nobody meets the last train.")
            let blank = try take(ending.block, "")
            _ = try ops.addBlockComment(to: ending.block, text: "Too neat?")
            let night = try ops.createLens(post: post, name: "Night")
            try ops.setLensChoice(lens: night.id, block: ending.block, variant: late)
            return PublishedPoem(
                post: post, opening: opening.block, middle: middle.block, ending: ending.block,
                moth: opening.take, flutters: flutters, early: ending.take, late: late, nobody: nobody,
                blank: blank, night: night.id)
        }
    }
}

/// A note as a plain value, each block's first take its own, and the offer a
/// sheet opens on. Library ids are the note's own with "library-" before them.
enum PublishValue {
    static func note(
        title: String? = "Platform", _ blocks: [(name: String?, takes: [String])],
        lenses: [(name: String, picks: [Int: Int])] = []
    ) -> VariorumFile.Note {
        VariorumFile.Note(
            title: title,
            blocks: blocks.enumerated().map { place, block in
                VariorumFile.Block(
                    id: "b\(place)", name: block.name, chosenTake: "b\(place)t0", defaultTake: "b\(place)t0",
                    takes: block.takes.enumerated().map { VariorumFile.Take(id: "b\(place)t\($0)", text: $1) })
            },
            lenses: lenses.enumerated().map { place, lens in
                VariorumFile.Lens(
                    id: "l\(place)", name: lens.name, made: Date(timeIntervalSince1970: 0),
                    picks: Dictionary(uniqueKeysWithValues: lens.picks.map { ("b\($0)", "b\($0)t\($1)") }))
            })
    }

    /// The drawn poem as a value: opening, middle, ending, and Night.
    static let poem = note(
        [
            ("Opening", ["A moth rests on the timetable.", "The timetable flutters."]),
            ("Middle", [PublishedPoem.middleWords]),
            ("Ending", ["Your train is early.", "I am late.", "Nobody meets the last train.", ""]),
        ],
        lenses: [("Night", [2: 1])])

    static func key(_ note: VariorumFile.Note) -> Publishing.Key {
        let takes = note.blocks.flatMap(\.takes).map(\.id), lenses = note.lenses.map(\.id)
        return Publishing.Key(
            takes: Dictionary(uniqueKeysWithValues: takes.map { ($0, "library-\($0)") }),
            lenses: Dictionary(uniqueKeysWithValues: lenses.map { ($0, "library-\($0)") }))
    }

    static func offer(_ note: VariorumFile.Note, remembering memory: Publishing.Memory? = nil) -> PublishAct.Offer {
        let key = key(note)
        return PublishAct.Offer(
            postID: "p", title: note.title ?? "Untitled", note: note, key: key,
            start: Publishing.start(for: note, key, remembering: memory))
    }

    @MainActor
    static func model(_ note: VariorumFile.Note, remembering memory: Publishing.Memory? = nil) async -> PublishModel {
        let model = PublishModel(offer(note, remembering: memory), pause: .zero)
        await model.settled()
        return model
    }
}

/// What a saved web page holds in its slot, read by none of the code under test.
func publishedPageHolds(_ page: Data) -> Data? {
    let parts = String(decoding: page, as: UTF8.self)
        .components(separatedBy: #"<script type="application/octet-stream" id="variorum-edition">"#)
    guard parts.count == 2, let closes = parts[1].range(of: "</script>") else { return nil }
    return Data(base64Encoded: String(parts[1][..<closes.lowerBound]))
}
