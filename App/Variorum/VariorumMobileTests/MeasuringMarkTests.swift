//
//  MeasuringMarkTests.swift
//  VariorumMobileTests
//
//  VM-297 — what the record tells the mark on the screen, and when
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, D-62).
//
//  Each test reads the words a record of its own tells. The mark itself stands in the app
//  alone: a test runner's host puts none up.
//

import Foundation
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

@MainActor
private final class Told {
    var words: [MeasuringMarkWord] = []
}

@MainActor
@Suite("VM-297 — what the mark on the screen reads", .serialized)
struct MeasuringMarkTests {
    /// Once at each change, and once at a launch, which may find Record on.
    @Test func theSwitchAndALaunch() async throws {
        try await withAMeasuringWorld { world in
            let told = Told()
            let record = try world.relaunched { told.words.append($0) }
            #expect(told.words == [.build])
            record.isOn = true
            record.isOn = true
            record.turn(.smallChange, on: true)
            #expect(told.words == [.build, .recording])

            let next = Told()
            let launched = try world.relaunched { next.words.append($0) }
            #expect(next.words == [.recording])
            launched.isOn = false
            #expect(next.words == [.recording, .build])
        }
    }

    @Test func theStartOfRecordingAndAReset() async throws {
        try await withAMeasuringWorld { world in
            let told = Told()
            let record = try world.relaunched { told.words.append($0) }
            let sitting = MeasuringSitting(
                session: world.session, record: record, list: .sitting(longWords: 1_000), starterWork: { "nothing to do" })
            #expect(await sitting.make() == .ready)
            #expect(told.words == [.build], "a making turns nothing on")
            let book = try #require(record.table.book)
            #expect(await sitting.startRecording() == .recording(book: book))
            #expect(told.words == [.build, .recording])
            #expect(await sitting.reset() == .done(notesStood: true, keptAs: "record-1.txt"))
            #expect(told.words == [.build, .recording, .build])
        }
    }

    /// One opening of the note and its leaving. `isDeaf`: a listener stands on the page's storage already, put there by the
    /// listening code's own door, so the recorder's own is refused.
    private func visit(
        _ postID: String, isDeaf: Bool = false, by record: MeasuringRecord, in world: MeasuringWorld,
        during: @MainActor () async throws -> Void
    ) async throws {
        try await MeasuringRecord.$inATest.withValue(record) {
            let model = MobileEditorViewModel(
                session: world.session, postID: postID, sleep: { _ in throw CancellationError() })
            model.tailIdleSleep = { _ in throw CancellationError() }
            let surface = MobileWriteSurfaceView()
            surface.frame = CGRect(x: 0, y: 0, width: 393, height: 700)
            let storage = surface.textView.textStorage
            if isDeaf {
                let isOn = MeasuringListening.listen(on: storage, MeasuringEar(page: storage.mutableString))
                try #require(isOn)
            }
            model.attach(textView: surface.textView)
            await model.loadOnce()
            let recorder = try #require(model.measuring)
            #expect(recorder.isListening == !isDeaf)
            try await during()
            await model.teardown()
            MeasuringListening.stopListening(on: storage)
            withExtendedLifetime(surface) {}
            await record.writer.ordersHaveRun()
        }
    }

    /// From the end of a visit that could not listen until one that does begins, and only while Record is on.
    @Test func aVisitThatCouldNotListen() async throws {
        try await withAMeasuringWorld { world in
            let told = Told()
            let record = try world.relaunched { told.words.append($0) }
            let postID = try await makePost(world.session, blocks: ["Alpha beta."])
            record.seeds.add(.forATest, postID: postID)
            record.isOn = true
            told.words = []

            try await visit(postID, by: record, in: world) {}
            #expect(told.words.isEmpty, "it reads what it read")
            try await visit(postID, isDeaf: true, by: record, in: world) {
                #expect(told.words.isEmpty, "not before the visit's end")
            }
            #expect(told.words == [.notListening])
            #expect(try record.file.contents().contains("NOT LISTENING"))
            try await visit(postID, isDeaf: true, by: record, in: world) {}
            #expect(told.words == [.notListening])

            record.isOn = false
            #expect(told.words == [.notListening, .build])
            record.isOn = true
            #expect(told.words == [.notListening, .build, .notListening])
            try await visit(postID, by: record, in: world) {
                #expect(told.words == [.notListening, .build, .notListening, .recording])
            }
            #expect(told.words.count == 4)
        }
    }

    /// A leaving can end after the next note is open. If that one listens, the mark says so already.
    @Test func aVisitThatCouldNotListenEndsAfterTheNextBegan() async throws {
        try await withAMeasuringWorld { world in
            let told = Told()
            let record = try world.relaunched { told.words.append($0) }
            let first = try await makePost(world.session, blocks: ["Alpha beta."])
            let second = try await makePost(world.session, blocks: ["Gamma delta."])
            for postID in [first, second] { record.seeds.add(.forATest, postID: postID) }
            record.isOn = true
            told.words = []
            try await visit(first, isDeaf: true, by: record, in: world) {
                try await visit(second, by: record, in: world) {}
            }
            #expect(told.words.isEmpty)
        }
    }

    /// A cue's word stands over "Recording" and over no other, and a visit takes its own cue down alone.
    @Test func aCueStandsBehindNotListeningAndIsItsVisitsOwn() async throws {
        try await withAMeasuringWorld { world in
            let told = Told(), read = Told()
            let record = try world.relaunched { told.words.append($0) }
            let postID = try await makePost(world.session, blocks: ["Alpha beta."])
            record.seeds.add(.forATest, postID: postID)
            record.isOn = true
            told.words = []

            try await visit(postID, isDeaf: true, by: record, in: world) {}
            record.show(.now, for: 2) { read.words.append($0) }
            await settleEditor(until: { !read.words.isEmpty })
            #expect(read.words == [.notListening])
            #expect(told.words == [.notListening])
            record.takeDownTheCue(of: 2)

            try await visit(postID, by: record, in: world) {}
            #expect(told.words == [.notListening, .recording])
            record.show(.now, for: 3) { read.words.append($0) }
            await settleEditor(until: { read.words.count == 2 })
            #expect(read.words.last == .now)
            record.takeDownTheCue(of: 2)
            try await Task.sleep(for: .milliseconds(40))
            #expect(told.words == [.notListening, .recording, .now], "another visit's end leaves it")
            record.takeDownTheCue(of: 3)
            await settleEditor(until: { told.words.count == 4 })
            #expect(told.words == [.notListening, .recording, .now, .recording])
        }
    }

    /// Being told is no trouble where no mark stands: the word waits for one.
    @Test func inATestRunnersHostNoMarkStands() {
        #expect(MeasuringMark.standing == nil)
        MeasuringMark.read(.recording)
        #expect(MeasuringMark.word == .recording)
        #expect(MeasuringMark.standing == nil)
        MeasuringMark.read(.build)
        #expect(MeasuringMark.word == .build)
    }
}
