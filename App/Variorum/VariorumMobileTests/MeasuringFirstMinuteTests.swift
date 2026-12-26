//
//  MeasuringFirstMinuteTests.swift
//  VariorumMobileTests
//
//  VM-297 — A NEW LIBRARY'S FIRST MINUTE, IN ONE PROCESS: the measuring build's start
//  over an empty place makes a library and stands at its words card; the card's own act
//  ends it; the library opens; its sitting is there with nothing made; the notes are
//  made, the long one at its real length; recording starts; and the first note is opened
//  with a recorder.
//
//  The start is `MeasuringStart`'s composition: `AppBootstrap(testStoreURL:protectionRoad:)`
//  over a `ProtectionSystem` with the measuring build's Apple keys and the vault that
//  reaches nothing, nobody signed in. FOUR THINGS STAND IN for the app's own:
//
//  1. THE KEYCHAIN. The custody item, the memory item and the sync keys are planted
//     leaves, so nothing is written into a keychain.
//  2. THE OPENER. The app's (`MeasuringLibraryOpener`) installs the library as the whole
//     process's own, and every suite after this one would have it. The one here opens the
//     same way and installs nothing; the library is bound for this test's task instead, and
//     no owner identity is set.
//  3. THE SCENE'S TASK, which the app's window runs once the library is open. It is typed
//     again here without its services: no `AppServices`, no sign-in, no sync, and nothing
//     for a lock. What is kept of it is the first-write furniture, over marks of the test's
//     own and a gate that answers "no account", its `prime()`, and the sitting, opened on a
//     `MeasuringSittings` of the test's own. The session is not told to announce a first
//     write to the furniture: the sitting runs that work itself, as its first step.
//  4. THE FINGER on the card's button. The act that the button calls is called.
//
//  The note is opened as this build's other suites open one (`Opening`): the app's view
//  model and its page in a window, without the screen around them.
//
//  NOTHING OF THE CARD MAY REACH A LOG. It holds the library's twelve recovery words, and
//  a failed expectation prints the values inside it, down to what they hold. So no
//  expectation, issue, print or thrown error here is given the bootstrap, its state, the
//  card or the session: each is given a name, a count or a plain value taken out before.
//

import Dependencies
import Foundation
import GRDB
import Synchronization
import Testing
import VariorumCore
@testable import VariorumMobile

/// The app's root as a name, with nothing of the state carried along.
@MainActor
private func rootName(of bootstrap: AppBootstrap) -> String {
    switch bootstrap.state {
    case .opening: "opening"
    case .newLibraryWords: "the words card"
    case .ready: "an open library"
    case .roadLobby: "the lobby"
    case .roadInterlude: "the interlude"
    case .libraryMissing: "library missing"
    case .failed: "open failed"
    case .hostingTests: "a test runner's host"
    }
}

/// What the card's button does, where a card stands.
@MainActor
private func endTheCard(of bootstrap: AppBootstrap) {
    if case .newLibraryWords(let card) = bootstrap.state { card.iveWrittenThemDown() }
}

@MainActor
private func openSession(of bootstrap: AppBootstrap) -> AppSession? {
    if case .ready(let session) = bootstrap.state { session } else { nil }
}

/// The store's open with the road's key, and every library it opened. It installs nothing.
nonisolated private final class FirstMinuteOpener: Sendable {
    private let storeURL: URL
    private let all = Mutex<[AppDatabase]>([])

    /// The first one first, each as the store's open gave it, before the bootstrap wrapped it.
    var opened: [AppDatabase] { all.withLock { $0 } }

    init(storeURL: URL) { self.storeURL = storeURL }

    func open(_ key: StoreKey) -> Result<AppDatabase, AppDatabase.StoreOpenError> {
        do {
            let database = try AppDatabase.openStore(at: storeURL, custody: .inMemory(initial: key))
            all.withLock { $0.append(database) }
            return .success(database)
        } catch let error as AppDatabase.StoreOpenError {
            return .failure(error)
        } catch {
            return .failure(AppDatabase.StoreOpenError(
                storePath: storeURL.path, reason: "The library could not be opened."))
        }
    }
}

/// The marks of the two starter works, in the test and not in the device's defaults.
@MainActor
private final class FirstMinuteMarks {
    private var journal = false
    private var sample = false

    var forTheFurniture: MobileFirstWriteFurniture.Marks {
        .init(
            loadJournal: { [self] in journal }, saveJournal: { [self] in journal = $0 },
            loadSample: { [self] in sample }, saveSample: { [self] in sample = $0 })
    }
}

/// The ids of the notes standing in a book, in its order.
private func idsOfTheNotes(in book: String, _ library: AppDatabase) async throws -> [String] {
    try await library.read { db in
        try String.fetchAll(
            db,
            sql: """
                SELECT rp.post_id FROM reading_post rp
                JOIN reading r ON r.id = rp.reading_id AND r.deleted_at IS NULL
                JOIN container c ON c.id = rp.post_id AND c.deleted_at IS NULL
                WHERE rp.reading_id = ? AND rp.deleted_at IS NULL AND rp.status = 'member'
                ORDER BY rp.position, rp.id
                """,
            arguments: [book])
    }
}

/// How many words a note's shown takes hold.
private func countOfWords(in note: String, _ library: AppDatabase) async throws -> Int {
    let texts = try await library.read { db in
        try String.fetchAll(
            db,
            sql: """
                SELECT v.working_text FROM container_block cb
                JOIN variant v ON v.id = cb.chosen_variant_id AND v.deleted_at IS NULL
                WHERE cb.container_id = ? AND cb.deleted_at IS NULL
                """,
            arguments: [note])
    }
    return texts.reduce(0) { $0 + $1.split(whereSeparator: \.isWhitespace).count }
}

@MainActor
@Suite("VM-297 — a new library's first minute: past its words card to a note that is recorded", .serialized)
struct MeasuringFirstMinuteTests {

    @Test func fromTheWordsCardToARecordedNote() async throws {
        MobileEditorStyle.adopt(Queries.ThemeSettings())
        let own = try MeasuringTestRecord(on: false)
        defer { own.discard() }
        // The slot's folder goes with the slot, so it is held to the end.
        let slot = TempSlot()
        defer { withExtendedLifetime(slot) {} }
        let places = slot.places
        let opener = FirstMinuteOpener(storeURL: places.slot)

        // Ids, times and chance as the app has them.
        try await withDependencies {
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = DateGenerator { Date() }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SystemRandomNumberGenerator())
        } operation: { @MainActor in
            try await MeasuringRecord.$inATest.withValue(own.record) {
                let system = ProtectionSystem(
                    scope: "measuring-first-minute", places: places, custody: PlantedCustodyLeaf(),
                    syncKeys: PlantedSyncKeysLeaf(), apple: MeasuringAppleKeysLeaf(), vault: UnreachableVaultLeaf(),
                    memory: PlantedMemoryLeaf())
                let bootstrap = AppBootstrap(
                    testStoreURL: places.slot,
                    protectionRoad: ProtectionRoadTestHarness(system: system, open: { key in opener.open(key) }))

                // The card, with no library opened yet; then its own act, and the library is open.
                await bootstrap.awaitOpen()
                let atFirst = rootName(of: bootstrap)
                let opensAtTheCard = opener.opened.count
                try #require(atFirst == "the words card")
                #expect(opensAtTheCard == 0)

                endTheCard(of: bootstrap)
                await bootstrap.awaitOpen()
                let afterTheCard = rootName(of: bootstrap)
                try #require(afterTheCard == "an open library")

                guard let session = openSession(of: bootstrap), let library = opener.opened.first else {
                    Issue.record("the root is an open library, and no session or no library is there")
                    return
                }
                let storeVariant = bootstrap.storeVariant
                try await withDependencies {
                    $0.database = session.database
                } operation: { @MainActor in
                    try await theSitting(over: session, storeVariant: storeVariant, in: library, own: own)
                }

                // One library from the card to here: nothing was opened again.
                let atTheEnd = rootName(of: bootstrap)
                let opensInAll = opener.opened.count
                #expect(atTheEnd == "an open library")
                #expect(opensInAll == 1)
            }
        }
    }

    /// The scene's task without its services, and then what a person does: makes the notes, starts to record, opens the
    /// first note and leaves it. `library`: what the opener opened, which the notes are read from.
    private func theSitting(
        over session: AppSession, storeVariant: AppDatabase.StoreVariant, in library: AppDatabase, own: MeasuringTestRecord
    ) async throws {
        let marks = FirstMinuteMarks()
        let furniture = MobileFirstWriteFurniture(
            session: session, storeVariant: storeVariant, gate: .unowned, marks: marks.forTheFurniture)
        await furniture.prime()
        let sittings = MeasuringSittings()
        sittings.opened(session, furniture: furniture)

        guard let sitting = sittings.current else {
            Issue.record("no sitting is there once the library is open")
            return
        }
        let saidAtFirst = sitting.progressSentence
        let stateAtFirst = own.record.table.state
        #expect(saidAtFirst == "The notes are not made yet.")
        #expect(stateAtFirst == .nothing)

        // The notes, by the sitting's own list.
        let making = await sitting.make()
        try #require(making == .ready)
        let table = own.record.table
        let titles = table.notes.map(\.title)
        let planned = MeasuringList.sitting().notes.map(\.title)
        #expect(titles == planned)

        // The furniture's real work ran in a library that was new at the launch's reading: the Journal, and the launch
        // book's dedication and twenty-six chapters.
        let starterWork = own.lines.filter { $0.hasPrefix("== the library's starter work · ") }
        #expect(starterWork.count == 1)
        #expect(
            starterWork.first?.hasSuffix(" · the starter Journal made · the sample library made, 27 stories ==") == true)

        // They stand in the library that the card opened, the long one at its real length.
        let book = try #require(table.book)
        let standing = try await idsOfTheNotes(in: book, library)
        let chosen = table.notes.map(\.id)
        #expect(standing == chosen)
        let long = try #require(table.notes.first { $0.title == "long" })
        let words = try await countOfWords(in: long.id, library)
        #expect(words >= 100_000 && words < 101_000)

        let answer = await sitting.startRecording()
        try #require(answer == .recording(book: book))

        // The first note, opened and left.
        let first = try #require(table.notes.first)
        let opening = try await Opening(session, postID: first.id)
        let isRecorded = opening.model.measuring != nil
        let page = opening.page
        #expect(isRecorded)
        #expect(page.contains(first.marker))
        // The recorder goes as the note is left; its readings of the library are waited for by themselves.
        let rows = opening.model.measuring?.rows
        await opening.leave(asTheScreenDoes: session)
        await rows?.allAnswered()
        await own.record.writer.ordersHaveRun()

        let lines = own.lines
        let visits = lines.filter { $0.hasPrefix("== visit ") }
        let ends = lines.filter { $0.hasPrefix("== end of visit ") }
        #expect(visits.count == 1 && ends.count == 1)
        #expect(visits.first?.hasPrefix("== visit 1 · row warm-up · marker \(first.marker) · ") == true)
        #expect(ends.first?.hasPrefix("== end of visit 1 · row warm-up · ") == true)
        for line in lines { print("first minute: \(line)") }
    }
}
