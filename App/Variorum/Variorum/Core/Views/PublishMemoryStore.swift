//
//  PublishMemoryStore.swift
//  Variorum (Mac)
//
//  Where a note's last saved publication is remembered: on this Mac, by note,
//  in the defaults handed in. What is remembered and what a sheet makes of it
//  are core's (`Publishing.Memory`, `Publishing.start(for:_:remembering:)`).
//
//  PROVISIONAL (P-24-B4-3, `notes/plans/vx-24-execution-plan.md` §6l). Nothing
//  clears a deleted note's entry.
//

import Foundation
import VariorumCore

nonisolated struct PublishMemoryStore {
    let defaults: UserDefaults

    /// The app's: beside every other per-note memory of this Mac.
    @MainActor static var live: PublishMemoryStore { PublishMemoryStore(defaults: NoteMemoryDefaults.store) }

    static func key(_ postID: String) -> String { "publishing.\(postID)" }

    /// Nil where nothing is remembered, or what is there does not read.
    func memory(for postID: String) -> Publishing.Memory? {
        defaults.data(forKey: Self.key(postID)).flatMap { try? JSONDecoder().decode(Publishing.Memory.self, from: $0) }
    }

    func remember(_ memory: Publishing.Memory, for postID: String) {
        guard let data = try? JSONEncoder().encode(memory) else { return }
        defaults.set(data, forKey: Self.key(postID))
    }
}
