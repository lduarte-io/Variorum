//
//  CompareOutlineMintColumnTests.swift
//  VariorumTests
//
//  **VX-740 — one "make outline note" press, ONE Compare column** (VX-770
//  batch 4; the mechanism traced at the vx-736 ladder, round 1, and re-located
//  at HEAD in the run record's BATCH 4 RECORD; the fix is the orchestrator's
//  P-770-1, PROVISIONAL: the auto-fill's seat stands, the resume yields).
//
//  THE RACE: `makeOutlinePost` suspends on the mint. The board's store
//  observation hears the commit and can deliver the fresh projection — whose
//  `versionPeers` now names the outline — BEFORE the act resumes; `adopt`'s
//  auto-fill seats it in the empty first slot. The resumed act then found no
//  empty slot and APPENDED a second slot holding the same note.
//
//  THE STAGING (deterministic, no product seam): the session's undo stack
//  announces the mint's registration on the runner's thread — after the
//  mint's write has committed, before `run` returns. The pin's observer hops
//  to main synchronously there (main is idle: the test is awaiting) and adopts
//  a fresh read of the board's projection — the observation's delivery, landed
//  where the app's race lands it. Then the REAL `makeOutlinePost` resumes.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withOutlineWorld(
    _ body: @MainActor (AppSession, AppDatabase) async throws -> Void
) async throws {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 740))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

/// A two-block draft with NO version peer — Compare opens it on the offer
/// band, nothing auto-filled (the board her J5 walk pressed the door on).
@MainActor
private func makeDraft(_ session: AppSession) async throws -> String {
    try await session.runner.run { ops in
        let draft = try ops.createPost(title: "the draft")
        _ = try ops.newBlock(in: draft.id, text: "The opening paragraph. It goes on a while.", at: .end)
        _ = try ops.newBlock(in: draft.id, text: "The second paragraph. Shorter.", at: .end)
        return draft.id
    }
}

@MainActor
private func freshProjection(
    _ db: AppDatabase, anchor: String, peers: [String]
) throws -> CompareProjection {
    try db.read { try CompareViewModel.read($0, anchor: anchor, peers: peers) }
}

/// What the store observation would deliver at the mint's commit: one fresh
/// read of the board's projection for the peers it holds AT THAT MOMENT,
/// adopted on main — staged once, inside the mint's own registration (after
/// its write commits, before `run` returns).
private final class MidMintDelivery: Sendable {
    /// Set once the staged delivery ran.
    let ran = LockIsolated(false)
    /// The slots right after the staged adoption: (slot id, note id).
    let slotsAfterDelivery = LockIsolated<[(String, String?)]>([])
    let failure = LockIsolated<String?>(nil)

    @MainActor
    func arm(on session: AppSession, model: CompareViewModel, db: AppDatabase, anchor: String) {
        session.undoStack.setChangeObserver { [self] in
            guard !ran.value else { return }
            ran.setValue(true)
            DispatchQueue.main.sync {
                MainActor.assumeIsolated {
                    do {
                        let peers = model.peerSlots.compactMap(\.postID)
                        model.adopt(try freshProjection(db, anchor: anchor, peers: peers))
                        let slots: [(String, String?)] = model.peerSlots.map { ($0.id, $0.postID) }
                        slotsAfterDelivery.setValue(slots)
                    } catch {
                        failure.setValue("\(error)")
                    }
                }
            }
        }
    }
}

@MainActor
@Suite("VX-740 — one outline mint opens one Compare column (P-770-1)", .serialized)
struct CompareOutlineMintColumnTests {
    /// **RED ON OLD — her J5 sighting.** The observation's delivery lands
    /// between the mint and the resume; the auto-fill seats the fresh outline;
    /// the old resume appended a second column holding the same note. P-770-1:
    /// ONE column, the note where the auto-fill seated it.
    @Test func anOutlineTheAutoFillSeatsWhileTheMintIsInFlightOpensOneColumn() async throws {
        try await withOutlineWorld { session, db in
            let draft = try await makeDraft(session)
            let model = CompareViewModel(session: session, anchorPostID: draft)
            model.adopt(try freshProjection(db, anchor: draft, peers: []))
            #expect(model.noPeerIsOpen, "fixture: no version peer, so the board opens on the offer band")

            let delivery = MidMintDelivery()
            delivery.arm(on: session, model: model, db: db, anchor: draft)
            defer { session.undoStack.setChangeObserver(nil) }
            await model.makeOutlinePost()

            #expect(delivery.failure.value == nil, "the staged delivery read: \(delivery.failure.value ?? "")")
            let outline = try #require(
                try freshProjection(db, anchor: draft, peers: []).versionPeers.first,
                "the mint landed: the outline is the draft's version peer")
            // The premise: the staging reproduced the race's state — the
            // delivery ran mid-act and the AUTO-FILL seated the outline.
            #expect(delivery.ran.value, "premise: the delivery ran between the mint and the resume")
            let seatedByAutoFill = delivery.slotsAfterDelivery.value
            #expect(seatedByAutoFill.map(\.1) == [outline],
                    "premise: the auto-fill seated the fresh outline before the act resumed (\(seatedByAutoFill))")

            let columns = model.peerSlots.compactMap(\.postID)
            #expect(columns == [outline],
                    "one press, one column — the outline opens once (columns: \(columns))")
            #expect(model.peerSlots.count == 1, "no second slot was appended (\(model.peerSlots.count) slots)")
            #expect(model.peerSlots.first?.id == seatedByAutoFill.first?.0,
                    "the auto-fill's seat stands — the same slot, not a re-seat (P-770-1)")
        }
    }

    /// GUARD (green on both trees): the ordinary order — nothing delivers
    /// mid-act — seats the outline in the empty first slot, once.
    @Test func theOrdinaryOrderSeatsTheOutlineInTheEmptySlot() async throws {
        try await withOutlineWorld { session, db in
            let draft = try await makeDraft(session)
            let model = CompareViewModel(session: session, anchorPostID: draft)
            model.adopt(try freshProjection(db, anchor: draft, peers: []))
            await model.makeOutlinePost()
            let outline = try #require(try freshProjection(db, anchor: draft, peers: []).versionPeers.first)
            #expect(model.peerSlots.compactMap(\.postID) == [outline])
            #expect(model.peerSlots.count == 1)
        }
    }

    /// GUARD (green on both trees): a board already showing ANOTHER note, the
    /// same mid-act delivery staged — the auto-fill has already fired, so it
    /// seats nothing, and the resume opens the outline in a column of its own.
    /// The dedupe yields only to the SAME note, never to an occupied slot.
    @Test func anOutlineMintedBesideAnOpenNoteStillOpensItsOwnColumn() async throws {
        try await withOutlineWorld { session, db in
            let draft = try await makeDraft(session)
            let twin = try await session.runner.run { ops in
                try ops.duplicateAsVersion(draft).post.id
            }
            let model = CompareViewModel(session: session, anchorPostID: draft)
            model.adopt(try freshProjection(db, anchor: draft, peers: []))
            #expect(model.peerSlots.compactMap(\.postID) == [twin],
                    "fixture: the auto-fill seated the draft's version peer")

            let delivery = MidMintDelivery()
            delivery.arm(on: session, model: model, db: db, anchor: draft)
            defer { session.undoStack.setChangeObserver(nil) }
            await model.makeOutlinePost()

            #expect(delivery.ran.value, "premise: the delivery ran between the mint and the resume")
            let peers = try freshProjection(db, anchor: draft, peers: []).versionPeers
            let outline = try #require(peers.first { $0 != twin }, "the mint landed")
            #expect(model.peerSlots.compactMap(\.postID) == [twin, outline],
                    "the twin's column stays; the outline opens beside it")
        }
    }
}

// MARK: - VX-789 — one press in flight, one outline

/// **VX-789 — two quick presses of "make outline note" make ONE note.** The
/// door mints off the main actor (`OperationsRunner` is an actor), so a second
/// press made while the first mint is in flight used to run to its own mint:
/// two notes, and a second column while the board had room. The guard lives
/// where the mint is decided (`CompareViewModel.makeOutlinePost`), holds only
/// while a mint is in flight, and a press it swallows does nothing and says
/// nothing — it is the act already under way (P-2), not a refusal.
///
/// RED ON OLD by the behavioural revert (the guard's line removed): both
/// orders mint two outlines and open two columns. The third test is the
/// guard's scope, green on both sides: once the first mint has landed, a
/// press is a fresh act and mints again.
@MainActor
@Suite("VX-789 — one press in flight, one outline note", .serialized)
struct CompareOutlineMintOncePerFlightTests {
    /// Two presses made in one turn — the second runs while the first is
    /// suspended on the runner, before it can resume (main's executor runs
    /// them in order, and the first's continuation is enqueued only after its
    /// body has run on the runner).
    @Test func twoPressesBeforeTheFirstMintLandsMakeOneOutlineAndOneColumn() async throws {
        try await withOutlineWorld { session, db in
            let draft = try await makeDraft(session)
            let model = CompareViewModel(session: session, anchorPostID: draft)
            model.adopt(try freshProjection(db, anchor: draft, peers: []))
            #expect(model.noPeerIsOpen, "fixture: no version peer, so the board opens on the offer band")

            let secondPressSawNothingLanded = LockIsolated(false)
            // Both main-actor tasks: main's executor runs them in the order made.
            let first = Task { @MainActor in await model.makeOutlinePost() }
            let second = Task { @MainActor in
                let nothingLanded = model.peerSlots.allSatisfy { $0.postID == nil }
                secondPressSawNothingLanded.setValue(nothingLanded)
                await model.makeOutlinePost()
            }
            await first.value
            await second.value

            #expect(secondPressSawNothingLanded.value,
                    "premise: the second press ran before the first mint landed")
            let outlines = try freshProjection(db, anchor: draft, peers: []).versionPeers
            #expect(outlines.count == 1, "two presses in flight, one outline note (minted: \(outlines.count))")
            #expect(model.peerSlots.compactMap(\.postID).count == 1,
                    "…and one column holding it (columns: \(model.peerSlots.compactMap(\.postID)))")
            #expect(model.statusMessage == nil, "the swallowed press said nothing")
        }
    }

    /// The tightest order: the second press made AFTER the first mint has
    /// committed and BEFORE it resumes — staged inside the mint's own undo
    /// registration (VX-740's `MidMintDelivery` road), so the press is
    /// enqueued on main ahead of the first act's resume.
    @Test func aPressMadeAfterTheFirstMintCommitsAndBeforeItResumesMakesNoSecondOutline() async throws {
        try await withOutlineWorld { session, db in
            let draft = try await makeDraft(session)
            let model = CompareViewModel(session: session, anchorPostID: draft)
            model.adopt(try freshProjection(db, anchor: draft, peers: []))

            let pressed = LockIsolated(false)
            let secondPress = LockIsolated<Task<Void, Never>?>(nil)
            session.undoStack.setChangeObserver {
                guard !pressed.value else { return }
                pressed.setValue(true)
                // The observer runs inside the test's dependency scope; the
                // hop to main does not carry it, so the press is made with it
                // escaped and handed back.
                withEscapedDependencies { dependencies in
                    DispatchQueue.main.sync {
                        MainActor.assumeIsolated {
                            dependencies.yield {
                                // A main-actor task, enqueued ahead of the first act's resume.
                                secondPress.setValue(Task { @MainActor in await model.makeOutlinePost() })
                            }
                        }
                    }
                }
            }
            defer { session.undoStack.setChangeObserver(nil) }
            await model.makeOutlinePost()
            let staged = try #require(secondPress.value, "premise: the second press was made mid-mint")
            await staged.value

            let outlines = try freshProjection(db, anchor: draft, peers: []).versionPeers
            #expect(outlines.count == 1,
                    "a press made between the mint's commit and its resume mints nothing (minted: \(outlines.count))")
            #expect(model.peerSlots.compactMap(\.postID).count == 1,
                    "…and opens no second column (columns: \(model.peerSlots.compactMap(\.postID)))")
            #expect(model.statusMessage == nil, "the swallowed press said nothing")
        }
    }

    /// GUARD (green on both sides): the guard holds only while a mint is in
    /// flight — once the first has landed, the next press is its own act.
    @Test func aPressAfterTheFirstMintLandedMintsAgain() async throws {
        try await withOutlineWorld { session, db in
            let draft = try await makeDraft(session)
            let model = CompareViewModel(session: session, anchorPostID: draft)
            model.adopt(try freshProjection(db, anchor: draft, peers: []))
            await model.makeOutlinePost()
            await model.makeOutlinePost()
            let outlines = try freshProjection(db, anchor: draft, peers: []).versionPeers
            #expect(outlines.count == 2, "a press after the first landed is a fresh act (minted: \(outlines.count))")
            #expect(model.peerSlots.compactMap(\.postID).count == 2, "…and opens its own column")
        }
    }
}
