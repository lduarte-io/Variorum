//
//  MeasuringStopTests.swift
//  VariorumMobileTests
//
//  VM-297 — the measuring build's handler for the editor's Debug stop
//  (`MeasuringStop`), against the REAL places that fire it: a change that crosses
//  a block separator without asking runs the model's own desync recovery, and a
//  page whose identity disagrees with its index runs the shared audit. Whether the
//  binding made at the app's start reaches such a place is not shown here: that is
//  the simulator's check in the app itself
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, session B1a).
//

import Foundation
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

@MainActor
@Suite("VM-297 — the editor's Debug stop, written down and passed", .serialized)
struct MeasuringStopTests {
    private func passing<T>(_ body: () async throws -> T) async rethrows -> T {
        try await EditorAssertionSeam.$handler.withValue({ message, file, line in
            MeasuringStop.note(message, file: file, line: line)
        }) {
            try await body()
        }
    }

    /// The desync recovery is told by its sentence, which has no name of its own in the model: this pin holds the two
    /// together. And the editor goes on behind it, as an optimized build does: the page is healed from the library.
    @Test func aRealDesyncIsCountedAsOneAndTheEditorGoesOn() async throws {
        try await passing { try await withEditorWorld { session, _ in
            let postID = try await makePost(session, blocks: ["Alpha beta.", "Gamma delta."])
            let (model, surface) = await makeSurfaceEditor(session, postID: postID)
            let storage = surface.textView.textStorage
            let page = storage.string
            let before = MeasuringStop.counts

            // From inside the first block, over the separator, into the second.
            systemPathEdit(storage, range: NSRange(location: 9, length: 5), replacement: "Z")

            #expect(model.desyncRecoveryCount == 1, "the model's own recovery ran")
            #expect(MeasuringStop.counts.desyncRecoveries == before.desyncRecoveries + 1)
            #expect(MeasuringStop.counts.all == before.all + 1, "and it was counted as nothing else")
            await settleEditor(until: { storage.string == page })
            #expect(storage.string == page, "the page was healed from the library")
        } }
    }

    @Test func aRealAuditFailureIsCountedAsOne() async throws {
        await passing {
            let before = MeasuringStop.counts
            var failures = 0
            // An index of three characters over a page of four.
            IdentityProjectionAudit.audit(
                index: BlockRangeIndex(entries: [], tailLength: 3),
                storage: NSTextStorage(string: "four"),
                countingFailure: { failures += 1 })
            #expect(failures == 1, "the shared audit said no")
            #expect(MeasuringStop.counts.identityAudits == before.identityAudits + 1)
            #expect(MeasuringStop.counts.all == before.all + 1, "and it was counted as nothing else")
        }
    }

    /// Read where the app's binding would be read: on the main thread, with no task running.
    @Test func inATestRunnersHostNothingIsBound() async {
        let reaches = await withCheckedContinuation { answer in
            DispatchQueue.main.async {
                answer.resume(returning: MainActor.assumeIsolated { MeasuringStop.reachesHere })
            }
        }
        #expect(!reaches, "the hosted suites keep the seam's own default")
    }

    // MARK: The second layer, there and not there

    /// Counts the stops that reach a handler of a test's own.
    @MainActor private final class Reached { var count = 0 }

    /// Runs `act` on the main thread from a task that has no binding of the first layer's: made detached, as iOS might
    /// make one of its own. `layerOn` gives the second layer the handler it has in the app and lacks in a test runner's
    /// host. A handler of the test's own stands round it all, so that a stop the second layer does not take is counted in
    /// `own` and never meets the seam's default, which ends the host.
    private func fromATaskTheFirstDoesNotReach<T: Sendable>(
        layerOn: Bool, own: Reached, _ act: @escaping @Sendable @MainActor () -> T
    ) async -> T {
        let counting: @Sendable @MainActor (String, StaticString, UInt) -> Void = { _, _, _ in own.count += 1 }
        return await Task.detached {
            await MainActor.run {
                EditorAssertionSeam.$handler.withValue(counting) {
                    MeasuringStop.$standsInForTheApp.withValue(layerOn) { act() }
                }
            }
        }.value
    }

    /// Whose the one stop was: with the layer off it goes past to the test's own handler and the build counts nothing;
    /// with it on the build counts it and the test's handler never hears of it.
    private func expectOneStop(layerOn: Bool, own: Reached, since before: MeasuringStop.Counts) {
        if layerOn {
            #expect(MeasuringStop.counts.desyncRecoveries == before.desyncRecoveries + 1, "passed by the second layer")
            #expect(MeasuringStop.counts.all == before.all + 1, "and it was counted as nothing else")
            #expect(own.count == 0, "it went no further")
        } else {
            #expect(own.count == 1, "with the second layer off the stop goes past it")
            #expect(MeasuringStop.counts == before, "and the build counts nothing")
        }
    }

    /// A stop fired inside the storage's final report is passed there by the second layer, and the heal the editor starts
    /// from inside it runs. Twice, the layer off and then on, each on a fresh note.
    @Test func theSecondLayerPassesAStopInsideACallbackFromATaskTheFirstDoesNotReach() async throws {
        try await withEditorWorld { session, _ in
            for layerOn in [false, true] {
                let postID = try await makePost(session, blocks: ["Alpha beta.", "Gamma delta."])
                let (model, surface) = await makeSurfaceEditor(session, postID: postID)
                let page = surface.textView.textStorage.string
                let before = MeasuringStop.counts
                let own = Reached()
                let reached = await fromATaskTheFirstDoesNotReach(layerOn: layerOn, own: own) {
                    systemPathEdit(
                        surface.textView.textStorage, range: NSRange(location: 9, length: 5), replacement: "Z")
                    return MeasuringStop.reachesHere
                }
                #expect(!reached, "the first binding does not reach this task")
                #expect(model.desyncRecoveryCount == 1, "the stop's place was come to")
                expectOneStop(layerOn: layerOn, own: own, since: before)
                await settleEditor(until: { surface.textView.textStorage.string == page })
                #expect(surface.textView.textStorage.string == page, "the heal ran")
            }
        }
    }

    /// The same for the gate's question: its own index check fires inside the callback. The model is kept, because it
    /// keeps the gate: the text view holds its delegate weakly.
    @Test func theSecondLayerPassesAStopInsideTheGatesQuestion() async throws {
        try await withEditorWorld { session, _ in
            for layerOn in [false, true] {
                let postID = try await makePost(session, blocks: ["Alpha beta."])
                let (model, surface) = await makeSurfaceEditor(session, postID: postID)
                let before = MeasuringStop.counts
                let own = Reached()
                let answer = await fromATaskTheFirstDoesNotReach(layerOn: layerOn, own: own) {
                    surface.textView.delegate?.textView?(
                        surface.textView, shouldChangeTextIn: NSRange(location: 900, length: 1), replacementText: "")
                }
                #expect(answer == false, "a question past the page's end is refused")
                #expect(model.desyncRecoveryCount == 1, "the stop's place was come to")
                expectOneStop(layerOn: layerOn, own: own, since: before)
                // The page never moved, so the heal is told by its render.
                await settleEditor(until: { model.fullRenderCount == 2 })
                #expect(model.fullRenderCount == 2, "the heal ran")
            }
        }
    }
}
