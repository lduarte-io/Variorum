import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The working copy's soak. Each seed writes a note by a long random run of the
/// app's own operations (typing, takes, Lenses, comments, commits, divides,
/// merges, tags, locks, deletes), then sends it through a file at intervals and
/// checks, under each of the writer's four choices:
///
/// - the copy exports to the bytes it was made from;
/// - it reads as the source reads, as written and through every Lens;
/// - its text export is the source's;
/// - it shares no row with the source, whose rows do not move;
/// - undoing the import takes the copy and nothing else.
///
/// A typed refusal is a step that did nothing. Seeds 1–6 by default;
/// `WORKING_COPY_SOAK_SEEDS=200` runs that many. Every failure names its seed.
@Suite("A working copy: the soak")
struct WorkingCopySoakTests {
    static let seeds: [UInt64] = {
        let asked = ProcessInfo.processInfo.environment["WORKING_COPY_SOAK_SEEDS"].flatMap(UInt64.init) ?? 6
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
                reached.formUnion(soak.reached)
            }
        }
        // The dice met what the soak is for.
        #expect(reached.isSuperset(of: [
            "archived take", "locked take", "blank take", "label", "chosen is not the default", "no stored choice",
            "parent later in the fan", "pick of an archived take", "empty lens", "commits of one date",
            "comments of one date", "edited comment", "block tag", "callout", "sealed", "several paragraphs",
        ]), "not reached: \(reached.sorted())")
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
        guard !slots.isEmpty, slots.count < 14 else {
            if let last = slots.last { try ops.deleteBlock(last.blockID) } else { try ops.newBlock(in: post, text: text()) }
            return
        }
        let slot = slots[roll(slots.count)], block = slot.blockID
        let fan = try db.read { try Queries.blockFan($0, blockID: block) }
        guard let take = fan.isEmpty ? nil : fan[roll(fan.count)] else { return }
        switch roll(30) {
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

    // MARK: - The checks

    mutating func check(_ step: Int) throws {
        let source = try db.rows(ofNote: post)
        let sourceText = try db.read { try Queries.variorumDocumentText($0, postID: post) }
        for (comments, history) in [(true, true), (false, true), (true, false), (false, false)] {
            let at = "seed \(seed), step \(step), comments \(comments), history \(history)"
            let contents = VariorumFile.Contents(comments: comments, history: history)
            let data = try db.workingCopy(post, contents)
            let note = try VariorumFile.workingCopy(from: data)
            tally(note)
            let copy = try ops.importWorkingCopy(note)

            #expect(try db.workingCopy(copy.post.id, contents) == data, "\(at): the bytes")
            #expect(try readings(copy.post.id) == readings(post), "\(at): the readings")
            #expect(
                try db.read { try Queries.variorumDocumentText($0, postID: copy.post.id) } == sourceText,
                "\(at): the text export")
            #expect(try db.rows(ofNote: copy.post.id).ids.isDisjoint(with: source.ids), "\(at): a shared row")
            #expect(try db.rows(ofNote: post) == source, "\(at): the source moved")

            #expect(try stack.undo(with: ops) == "Import")
            #expect(try db.deletedAt("container", copy.post.id) != nil, "\(at): the undo")
            #expect(try db.rows(ofNote: post) == source, "\(at): the undo reached the source")
        }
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
        for block in note.blocks {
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
