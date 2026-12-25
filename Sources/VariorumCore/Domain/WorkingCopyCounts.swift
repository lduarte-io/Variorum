import Foundation

// What a working copy holds, in numbers. The export sheet says them before the
// file is saved and the import's receipt takes its comment count from here, so
// a note says one number going out and coming in. Pure: a function of the value
// and of nothing else.
extension VariorumFile.Note {
    /// The numbers of a whole copy (`VariorumFile.Contents.everything`).
    ///
    /// Commits, archived takes and comments are those of the blocks the note
    /// reads. An earlier block or a saved Version is counted once, as itself,
    /// with all it carries (PROVISIONAL, `notes/plans/vx-24-execution-plan.md`
    /// §6g).
    public struct Counts: Equatable, Sendable {
        public var lenses: Int
        public var comments: Int
        /// The note has floating notes.
        public var hasFloatingNotes: Bool
        /// An earlier block or a saved Version carries a comment or floating
        /// notes: they go with both ticks on, and no count above names them.
        public var hasCommentsInHistory: Bool
        public var commits: Int
        public var archivedTakes: Int
        /// The blocks set aside, and the ones a merge or a divide left behind.
        public var earlierBlocks: Int
        public var versions: Int
        /// Two blocks in the file are linked: one was made from the other, or a
        /// Version hangs on it. A note whose block was cut in place has a link
        /// and may have no other history.
        public var hasLinks: Bool

        public init(
            lenses: Int = 0, comments: Int = 0, hasFloatingNotes: Bool = false, hasCommentsInHistory: Bool = false,
            commits: Int = 0, archivedTakes: Int = 0, earlierBlocks: Int = 0, versions: Int = 0,
            hasLinks: Bool = false
        ) {
            self.lenses = lenses
            self.comments = comments
            self.hasFloatingNotes = hasFloatingNotes
            self.hasCommentsInHistory = hasCommentsInHistory
            self.commits = commits
            self.archivedTakes = archivedTakes
            self.earlierBlocks = earlierBlocks
            self.versions = versions
            self.hasLinks = hasLinks
        }

        /// Whether the file with comments differs from the one without, the
        /// history choice standing as given.
        public func commentsAddSomething(withHistory history: Bool) -> Bool {
            comments > 0 || hasFloatingNotes || (history && hasCommentsInHistory)
        }

        /// Whether the file with history differs from the one without. The
        /// comments choice makes no difference to that.
        public var historyAddsSomething: Bool {
            commits > 0 || archivedTakes > 0 || earlierBlocks > 0 || versions > 0 || hasLinks
        }
    }

    public var counts: Counts {
        let takes = blocks.flatMap(\.takes)
        let earlier = archivedBlocks + leftBehindBlocks
        return Counts(
            lenses: lenses.count,
            comments: blocks.reduce(0) { $0 + $1.comments.count },
            hasFloatingNotes: floatingNotes != nil,
            hasCommentsInHistory: earlier.contains { !$0.block.comments.isEmpty }
                || versions.contains { version in
                    version.floatingNotes != nil || version.blocks.contains { !$0.comments.isEmpty }
                },
            commits: takes.reduce(0) { $0 + $1.commits.count },
            archivedTakes: takes.count(where: { $0.archived }),
            earlierBlocks: earlier.count,
            versions: versions.count,
            hasLinks: !lineage.isEmpty)
    }

    /// Nothing was ever put in this note: no title, tag, word, comment, Lens or
    /// link to a web page, and no history.
    public var holdsNothing: Bool {
        let counts = counts
        return title == nil && tagPaths.isEmpty && references.isEmpty && counts.lenses == 0
            && blocks.allSatisfy { $0.takes.allSatisfy { StoredText.isBlank($0.text) } }
            && !counts.commentsAddSomething(withHistory: true) && !counts.historyAddsSomething
    }
}
