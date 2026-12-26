//
//  MeasuringSittings.swift
//  VariorumMobile
//
//  VM-297 — THE SITTING OF THE LIBRARY THAT IS OPEN, for a screen to find, and what the
//  library's own starter work did, in words for the record. This file is compiled into the
//  measuring build only (`MEASURING_BUILD`, the phone target's Debug configuration on the
//  measuring branch).
//

#if MEASURING_BUILD

import Observation
import VariorumCore

@MainActor
@Observable
final class MeasuringSittings {
    /// The app's own. The app's entry tells it of each library that opens; in a test runner's host nothing does.
    static let app = MeasuringSittings()

    /// nil until a library is open and its launch has been read.
    private(set) var current: MeasuringSitting?

    func opened(_ session: AppSession, furniture: MobileFirstWriteFurniture) {
        opened(session) { MeasuringStarterWork.words(for: await furniture.run()) }
    }

    /// One sitting for one session, since a sitting holds its own making and no other's. A library that is locked and
    /// opened again has another session: what a making of the earlier one had made is named by the table, and it goes no
    /// further.
    func opened(_ session: AppSession, starterWork: @escaping @MainActor () async -> String) {
        guard current?.isOf(session) != true else { return }
        current?.stopMaking()
        current = MeasuringSitting(session: session, starterWork: starterWork)
    }
}

/// The outcomes are told by their kind alone. Some carry a book's id, and some an error's own words, which can hold
/// anything; neither goes into the record.
@MainActor
enum MeasuringStarterWork {
    static func words(for outcome: MobileFirstWriteFurniture.Outcome) -> String {
        switch outcome {
        case .alreadyRan: "it had run already in this launch"
        case .accountOwned: "nothing, the library is an account's"
        case .ran(let journal, let sample): "the starter Journal \(words(journal)) · the sample library \(words(sample))"
        }
    }

    private static func words(_ journal: MobileStarterJournal.Outcome?) -> String {
        switch journal {
        case nil: "skipped, what the launch had to read was not read"
        case .alreadySeeded: "made on this device before"
        case .storeNotNew: "not made, the library is not a new one"
        case .accountOwned: "not made, the library is an account's"
        case .seeded: "made"
        case .refused: "refused"
        }
    }

    private static func words(_ sample: SampleLibrarySeeder.Outcome) -> String {
        switch sample {
        case .alreadySeeded: "made on this device before"
        case .alreadyPresent: "there already"
        case .deletedByTheReader: "not made, it was deleted here"
        case .awaitingFirstSync: "not made, a first sync is waited for"
        case .seeded(_, let stories): "made, \(stories) stories"
        case .existingStore: "not made, the library is not a new one"
        case .freshnessUntaken: "not made, what the launch had to read was not read"
        case .refused: "refused"
        }
    }
}

#endif
