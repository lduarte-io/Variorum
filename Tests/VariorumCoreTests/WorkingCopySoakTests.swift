import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The working copy's soak. Each seed writes a note by a long random run of the
/// app's own operations (typing, takes, Lenses, comments, commits, divides and
/// merges in each of their forms, archiving and Put back, saved Versions with
/// Restore, links to the web, tags, locks, deletes), then sends it through a
/// file at intervals and checks, under each of the writer's four choices:
///
/// - the copy exports to the bytes it was made from;
/// - it reads as the source reads, as written and through every Lens;
/// - its tray, its Versions pane and its blocks' histories say what the
///   source's say;
/// - its text export is the source's;
/// - it shares no row with the source, whose rows do not move;
/// - undoing the import takes the note and its Versions and nothing else,
///   leaving the blocks that had left the note as deleting it by hand leaves
///   them, and redo returns the same rows.
///
/// At the end every block set aside is put back in both, and they still read
/// alike.
///
/// A typed refusal is a step that did nothing. Seeds 1–6 by default;
/// `WORKING_COPY_SOAK_SEEDS=200` runs that many. Every failure names its seed,
/// and `WORKING_COPY_SOAK_SEED=58` runs that one.
@Suite("A working copy: the soak")
struct WorkingCopySoakTests {
    static let seeds: [UInt64] = {
        let environment = ProcessInfo.processInfo.environment
        if let one = environment["WORKING_COPY_SOAK_SEED"].flatMap(UInt64.init) { return [one] }
        let asked = environment["WORKING_COPY_SOAK_SEEDS"].flatMap(UInt64.init) ?? 6
        return Array(1...max(asked, 6))
    }()

    @Test func randomNotesComeBackFromTheirFilesWhole() throws {
        var reached: Set<String> = []
        for seed in Self.seeds {
            try withLibrary(seed: seed, standingClock: seed.isMultiple(of: 2)) { ops, db, stack in
                var soak = try Soak(ops: ops, db: db, stack: stack, seed: seed)
                for step in 1...240 {
                    do { try soak.step() } catch is OperationError {}
                    if step.isMultiple(of: 80) { try soak.check(step) }
                }
                try ops.lockPost(soak.post)
                try soak.check(241)
                try ops.unlockPost(soak.post)
                try soak.putEverythingBack()
                reached.formUnion(soak.reached)
            }
        }
        // The dice met what the soak is for.
        guard Self.seeds.count > 1 else { return }
        let missed = Set([
            "archived take", "locked take", "blank take", "label", "chosen is not the default", "no stored choice",
            "parent later in the fan", "pick of an archived take", "empty lens", "commits of one date",
            "comments of one date", "edited comment", "block tag", "callout", "sealed", "several paragraphs",
            "archived block", "pick on an archived block", "two set aside in one gap", "left-behind block",
            "two left in one instant", "left behind by what was left behind", "leaving with a deleted block",
            "divide", "merge", "extract", "manual", "version", "version of a blank or emptied beginning",
            "made from a version", "reference",
        ]).subtracting(reached)
        #expect(missed.isEmpty, "not reached: \(missed.sorted())")
    }
}

private struct Soak {
    let ops: Operations
    let db: AppDatabase
    let stack: UndoStack
    let seed: UInt64
    var rng: SeededGenerator
    let post: String
    var lenses: [String] = []
    /// Where a step takes one away instead of adding another.
    static let mostBlocks = 14, mostVersions = 3
    let tags: [String]
    var reached: Set<String> = []

    init(ops: Operations, db: AppDatabase, stack: UndoStack, seed: UInt64) throws {
        self.ops = ops
        self.db = db
        self.stack = stack
        self.seed = seed
        rng = SeededGenerator(seed: seed &* 0x9E37_79B9)
        let root = try ops.createTag(name: "poems")
        tags = [
            root.id, try ops.createTag(parent: root.id, name: "night").id, try ops.createTag(name: "image").id,
        ]
        post = try ops.createPost(title: seed.isMultiple(of: 3) ? nil : "Note \(seed)").id
        try ops.newBlock(in: post, text: "It begins.")
    }

    private mutating func roll(_ n: Int) -> Int { Int.random(in: 0..<n, using: &rng) }

    private mutating func text() -> String {
        let pieces = [
            "", "One line.", "Two words", "First paragraph.\n\nSecond paragraph.", "wrapped\nline", "caf\u{E9}",
            "cafe\u{301} again", "spaced after\n\n\n", "  indented", "“quoted” / slashed \\ {#brace}", "👩‍👩‍👧",
            "--- next block ---", "A longer sentence to cut. And another one, after it.",
        ]
        return pieces[roll(pieces.count)]
    }

    private func slots() throws -> [Queries.RenderedBlock] {
        try db.read { try Queries.renderPost($0, containerID: post) }
    }

    mutating func step() throws {
        let slots = try slots()
        guard !slots.isEmpty, slots.count < Self.mostBlocks else {
            if let last = slots.last { try ops.deleteBlock(last.blockID) } else { try ops.newBlock(in: post, text: text()) }
            return
        }
        let slot = slots[roll(slots.count)], block = slot.blockID
        let fan = try db.read { try Queries.blockFan($0, blockID: block) }
        guard let take = fan.isEmpty ? nil : fan[roll(fan.count)] else { return }
        /// A cut inside a take, or at either end of it, which parks it there.
        func cut(_ text: String) -> Int { [0, text.utf16.count / 2, text.utf16.count][roll(3)] }
        switch roll(44) {
        case 0, 1: try ops.newBlock(in: post, text: text(), at: Bool.random(using: &rng) ? .start : .after(block))
        case 2, 3, 4: try ops.autosave(take.id, text: text(), charDelta: 4)
        case 5, 6: try ops.branchVariant(block, from: take.id)
        case 7: try ops.newBlankVariant(block)
        case 8, 9: try ops.chooseVariant(block, variantID: take.id)
        case 10: try ops.archiveVariant(take.id)
        case 11: try ops.unarchiveVariant(take.id)
        case 12: try ops.deleteVariant(take.id)
        case 13: try ops.setTakeLabel(take.id, label: Bool.random(using: &rng) ? "night" : nil)
        case 14: if take.locked { try ops.unlockVariant(take.id) } else { try ops.lockVariant(take.id) }
        case 15: try ops.reorderTake(take.id, to: Bool.random(using: &rng) ? .start : .end)
        case 16, 17:
            try ops.commit(take.id, message: Bool.random(using: &rng) ? "kept" : nil)
            try ops.commit(take.id, kind: .auto)
        case 18:
            let comment = try ops.addBlockComment(to: block, text: "note \(roll(1000))")
            try ops.addBlockComment(to: block, text: "note \(roll(1000))")
            if Bool.random(using: &rng) { try ops.editBlockComment(comment.id, text: "changed") }
            if roll(4) == 0 { try ops.deleteBlockComment(comment.id) }
        case 19: try ops.setBlockName(block, name: Bool.random(using: &rng) ? "a name" : nil)
        case 20:
            try ops.setBlockPresentation(
                block, Bool.random(using: &rng) ? BlockPresentation(color: "sand", emoji: nil) : nil)
        case 21: _ = try ops.applyTag(tags[roll(3)], toBlock: block)
        case 22: _ = try ops.applyTag(tags[roll(3)], toPost: post)
        case 23: try ops.divide(block, cut: 11)
        case 24:
            guard let at = slots.firstIndex(of: slot), at + 1 < slots.count else { return }
            try ops.merge(block, slots[at + 1].blockID)
        case 25: try ops.reorder(block, to: .start)
        case 26: lenses.append(try ops.createLens(post: post, name: "Lens \(lenses.count)").id)
        case 27, 28:
            guard !lenses.isEmpty else { return }
            try ops.setLensChoice(lens: lenses[roll(lenses.count)], block: block, variant: take.id)
            if roll(3) == 0 { try ops.archiveVariant(take.id) }
        case 29, 30:
            let kept = try db.read { try Queries.archivedBlocks($0, postID: post) }
            if !kept.isEmpty { try ops.unarchiveBlock(kept[roll(kept.count)].blockID) }
        case 31: try ops.archiveBlock(block)
        case 32:
            let behind = try db.read { try Queries.preservedOriginals($0, postID: post) }
            guard !behind.isEmpty else { return }
            let original = behind[roll(behind.count)].blockID
            if roll(3) > 0 { try ops.placeBlock(original, in: post, at: .after(block)) } else { try ops.deleteBlock(original) }
        case 33:
            try ops.divideW(block, cuts: Dictionary(uniqueKeysWithValues: fan.filter { $0.status == .active }
                .map { ($0.id, cut($0.workingText)) }))
        case 34: try ops.divideDuplicating(block, displayedVariantID: take.id, cut: take.workingText.utf16.count / 2)
        case 35: try ops.extract(block, span: 0..<((slot.text ?? "").utf16.count / 2))
        case 36:
            guard let at = slots.firstIndex(of: slot), at + 1 < slots.count else { return }
            let both = try db.read { db in
                try [block, slots[at + 1].blockID].flatMap { try Queries.blockFan(db, blockID: $0) }
            }
            try ops.mergeCeremony(
                block, slots[at + 1].blockID, pairings: [], carries: both.filter { $0.status == .active }.map(\.id))
        case 37, 38:
            let saved = try versions()
            if saved.count < Self.mostVersions { try ops.saveNoteVersion(post) } else { try ops.deleteContainer(saved[roll(saved.count)]) }
        case 39:
            let saved = try versions()
            if !saved.isEmpty, saved.count < Self.mostVersions { try ops.restoreNoteVersion(post, from: saved[roll(saved.count)]) }
        case 40:
            let links = try db.read { try Queries.references($0, containerID: post) }
            switch roll(4) {
            case 0 where !links.isEmpty: try ops.removeReference(links[roll(links.count)].id)
            case 1 where !links.isEmpty: try ops.reorderReference(links[roll(links.count)].id, to: .start)
            case 2: try ops.addReference(to: post, kind: .file, name: "a file.pdf", fileBookmark: Data([1]))
            default: try ops.addReference(to: post, kind: .url, name: roll(2) == 0 ? nil : "page", url: "https://example.com/\(roll(99))")
            }
        case 41:
            let deleted = try db.read { try Queries.trayBlocks($0, postID: post, now: Date(timeIntervalSince1970: 0)) }
            if !deleted.isEmpty { try ops.restoreBlock(deleted[roll(deleted.count)].blockID) }
        case 42:
            // Joined, and the join deleted: what it joined leaves with it.
            guard let at = slots.firstIndex(of: slot), at + 1 < slots.count else { return }
            try ops.deleteBlock(try ops.merge(block, slots[at + 1].blockID).block.id)
        default:
            switch roll(5) {
            case 0: try ops.deleteBlock(block)
            case 1: try ops.archiveBlock(block)
            case 2: try ops.takesToBlocks(block)
            case 3: try ops.setPostWordTarget(post, wordTarget: roll(2) == 0 ? nil : 100 + roll(9))
            default: try ops.updateFloatingNotes(post, notes: text())
            }
        }
    }

    private func versions() throws -> [String] {
        try db.read { try Queries.noteVersionIDs($0, of: post) }
    }

    // MARK: - The checks

    /// The kinds an import mints that can be deleted.
    private static let kinds = [
        "container", "block", "variant", "edge", "lens", "lens_choice", "block_comment", "block_tag", "reference",
    ]

    /// How many live rows the library holds of each.
    private func living() throws -> [Int] {
        try Self.kinds.map { try db.fetchInt("SELECT COUNT(*) FROM \($0) WHERE deleted_at IS NULL") ?? 0 }
    }

    mutating func check(_ step: Int) throws {
        let family = [post] + (try versions())
        let source = try db.rows(ofFamily: family)
        let past = try history(post)
        let leaving = try db.read { try Queries.originFamilyClocks($0, postID: post, now: Date(timeIntervalSince1970: 0)) }
        if !leaving.isEmpty { reached.insert("leaving with a deleted block") }
        let sourceText = try db.read { try Queries.variorumDocumentText($0, postID: post) }
        for (comments, history) in [(true, true), (false, true), (true, false), (false, false)] {
            let at = "seed \(seed), step \(step), comments \(comments), history \(history)"
            let contents = VariorumFile.Contents(comments: comments, history: history)
            let data = try db.workingCopy(post, contents)
            let note = try VariorumFile.workingCopy(from: data)
            tally(note)
            let living = try living()
            let copy = try ops.importWorkingCopy(note)
            let ids = [copy.post.id] + copy.versionIDs
            let landed = try db.rows(ofFamily: ids)

            #expect(try db.workingCopy(copy.post.id, contents) == data, "\(at): the bytes")
            #expect(try readings(copy.post.id) == readings(post), "\(at): the readings")
            #expect(
                try db.read { try Queries.variorumDocumentText($0, postID: copy.post.id) } == sourceText,
                "\(at): the text export")
            if history {
                let here = try self.history(copy.post.id)
                let differing = Set(past.keys).union(here.keys).filter { past[$0] != here[$0] }.sorted()
                #expect(
                    differing.isEmpty,
                    "\(at): the history\n\(differing.map { "\($0): \(past[$0] ?? []) became \(here[$0] ?? [])" }.joined(separator: "\n"))")
            }
            #expect(landed.ids.isDisjoint(with: source.ids), "\(at): a shared row")
            #expect(try db.rows(ofFamily: family) == source, "\(at): the source moved")

            // An undo comes after the instant any block left the note, even
            // where the clock stands.
            let sent = ops.date.now
            while ops.date.now == sent {}
            #expect(try stack.undo(with: ops) == "Import")
            #expect(try db.deletedAt("container", copy.post.id) != nil, "\(at): the undo")
            let left = Set(copy.archivedBlockIDs + copy.leftBehindBlockIDs)
            let staying = landed.live(hangingOnlyOn: left)
            let undone = zip(living, Self.kinds).map { $0 + (staying[$1]?.count ?? 0) }
            #expect(try self.living() == undone, "\(at): the undo left something else, or took too much")
            #expect(
                try db.rows(ofFamily: ids).live(hangingOnlyOn: left).ids == staying.ids,
                "\(at): what had left the note")
            if comments, history {
                #expect(try stack.redo(with: ops) == "Import")
                #expect(
                    try db.rows(ofFamily: ids).dropping(["updated_at"]) == landed.dropping(["updated_at"]),
                    "\(at): the redo")
                #expect(try stack.undo(with: ops) == "Import")
                #expect(try self.living() == undone, "\(at): the second undo")
            }
            #expect(try db.rows(ofFamily: family) == source, "\(at): the undo reached the source")
        }
    }

    /// What the app says of a note's past, in words and dates alone: its tray,
    /// its Versions pane, and for each block it reads the days it was split and
    /// where it came from.
    private func history(_ id: String) throws -> [String: [String]] {
        try db.read { db in
            let leaving = try Queries.originFamilyClocks(db, postID: id, now: Date(timeIntervalSince1970: 0))
            var past = [
                "set aside": try Queries.archivedBlocks(db, postID: id).map { "\($0.deletedAt) \($0.text ?? "")" }.sorted(),
                "left behind": try Queries.preservedOriginals(db, postID: id).filter { leaving[$0.blockID] == nil }
                    .map { "\($0.releasedAt ?? "") \($0.text ?? "")" }.sorted(),
                "versions": try Queries.noteVersions(db, of: id)
                    .map { "\($0.savedAt.timeIntervalSince1970) \($0.blockCount) \($0.preview ?? "")" }.sorted(),
            ]
            for (place, slot) in try Queries.renderPost(db, containerID: id).enumerated() {
                // A half that is deleted, or leaving with a deleted block, is
                // not in a file, so its split is no split there. The store can
                // keep the link of a deleted half live: putting its other end
                // back revives every link that died with that end.
                var splits = try Queries.splitDates(db, blockID: slot.blockID)
                for edge in try Edge.filter(Column("target_block_id") == slot.blockID && Column("deleted_at") == nil)
                    .fetchAll(db) {
                    let isLive = try Block.fetchOne(db, key: edge.sourceBlockId)?.deletedAt == nil
                    guard !isLive || leaving[edge.sourceBlockId] != nil else { continue }
                    splits.firstIndex(of: edge.createdAt).map { _ = splits.remove(at: $0) }
                }
                let origins = try Queries.unplacedOrigins(db, ofBlock: slot.blockID).map { origin in
                    let text = try String.fetchOne(db, sql: """
                        SELECT v.working_text FROM block b JOIN variant v ON v.id = b.default_variant_id WHERE b.id = ?
                        """, arguments: [origin.blockID])
                    return "\(origin.originOp ?? "") \(origin.at) \(text ?? "")"
                }
                past["block \(place)"] = splits.sorted().map { "split \($0.timeIntervalSince1970)" } + origins.sorted()
            }
            return past
        }
    }

    /// Every block set aside returns to its place, here and in a copy.
    func putEverythingBack() throws {
        let copy = try ops.importWorkingCopy(try VariorumFile.workingCopy(from: try db.workingCopy(post)))
        for block in copy.archivedBlockIDs { try ops.unarchiveBlock(block) }
        for block in try db.read({ try Queries.archivedBlocks($0, postID: post) }) { try ops.unarchiveBlock(block.blockID) }
        #expect(try readings(copy.post.id) == readings(post), "seed \(seed): put back")
    }

    /// The note as written, then through each Lens in order.
    private func readings(_ id: String) throws -> [[String?]] {
        try db.read { db in
            try ([nil] + Queries.lenses(db, post: id).map(\.id)).map {
                try Queries.renderPost(db, containerID: id, throughLens: $0).map(\.text)
            }
        }
    }

    private mutating func tally(_ note: VariorumFile.Note) {
        func met(_ name: String, _ condition: Bool) { if condition { reached.insert(name) } }
        met("sealed", note.sealed)
        met("archived block", !note.archivedBlocks.isEmpty)
        met("two set aside in one gap", Set(note.archivedBlocks.map(\.place)).count < note.archivedBlocks.count)
        met("pick on an archived block", note.archivedBlocks.contains { aside in
            note.lenses.contains { $0.picks[aside.block.id] != nil }
        })
        met("left-behind block", !note.leftBehindBlocks.isEmpty)
        met("two left in one instant", Set(note.leftBehindBlocks.map(\.left)).count < note.leftBehindBlocks.count)
        let behind = Set(note.leftBehindBlocks.map(\.block.id))
        met("left behind by what was left behind", note.lineage.contains {
            $0.kind == .derived && behind.contains($0.block) && behind.contains($0.from)
        })
        for link in note.lineage { met(link.act ?? "", true) }
        met("version", !note.versions.isEmpty)
        let first = note.blocks.first?.id
        met("version of a blank or emptied beginning", note.lineage.contains { $0.kind == .version && $0.from != first })
        let own = Set(note.ownBlocks.map(\.id))
        met("made from a version", note.lineage.contains {
            $0.kind == .derived && own.contains($0.block) && !own.contains($0.from)
        })
        met("reference", !note.references.isEmpty)
        for block in note.ownBlocks {
            let place = Dictionary(uniqueKeysWithValues: block.takes.enumerated().map { ($1.id, $0) })
            met("archived take", block.takes.contains(where: \.archived))
            met("locked take", block.takes.contains(where: \.locked))
            met("blank take", block.takes.count > 1 && block.takes.contains { $0.text.isEmpty })
            met("label", block.takes.contains { $0.label != nil })
            met("several paragraphs", block.takes.contains { $0.text.contains("\n\n") })
            met("chosen is not the default", block.chosenTake != nil && block.chosenTake != block.defaultTake)
            met("no stored choice", block.chosenTake == nil)
            met("parent later in the fan", block.takes.enumerated().contains { index, take in
                take.parent.flatMap { place[$0] }.map { $0 > index } ?? false
            })
            met("commits of one date", block.takes.contains { Set($0.commits.map(\.made)).count < $0.commits.count })
            met("comments of one date", Set(block.comments.map(\.written)).count < block.comments.count)
            met("edited comment", block.comments.contains { $0.edited != nil })
            met("block tag", !block.tagPaths.isEmpty)
            met("callout", block.callout != nil)
            for lens in note.lenses {
                met("empty lens", lens.picks.isEmpty)
                met("pick of an archived take", lens.picks[block.id].flatMap { place[$0] }
                    .map { block.takes[$0].archived } ?? false)
            }
        }
    }
}
