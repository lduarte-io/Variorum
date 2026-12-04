//
//  MCPWireRefusalSweepTests.swift
//  VariorumTests
//
//  VX-362 (b) — **NO WIRE ANSWER SHOWS A RAW SWIFT CASE** (the VX-336 run
//  record `notes/plans/fixes/vx-336-mcp-wire-tools-ai-docs.md`, the U9 UNIT
//  RECORD's SWEEP TABLE and THE ORCHESTRATOR'S RULINGS ON U9's FORKS).
//
//  Seen live in U8's real-client round: `apply_tag` on a worn tag answered
//  `Refused: alreadyTagged(tagID: "…", targetID: "…")` — the shared table's
//  fallthrough (`OpsRefusalCopy.message(for:roads:)`). The sweep traced every
//  `OperationError` case a wire tool can reach (an over-approximate call graph
//  rooted at every core call the MCP target makes, then the candidates by
//  hand): 65 worded, 2 worded by their tool on their only road, 17 + 13 proven
//  unreachable, 1 closed by `apply_tag`'s posture (F-2), and 10 reachable with
//  no words — worded in this unit (D3: the shared table for a refusal her
//  doors can meet, `MCPWireRefusalCopy` for one only a client can type).
//
//  This pin walks the class, not the instance: it reads `OperationError.swift`
//  by `#filePath`, holds ONE sample per case (the two sets must be EQUAL — a
//  new case fails here until it is swept), and runs every case not proven
//  unreachable through the door's EXACT chain — `MCPWireRefusalCopy.spoken`
//  with the Mac door's hook (`MCPDoor`: `OpsRefusalCopy.message(for:)`). No
//  answer may start "Refused:", carry the case's name followed by "(", or be
//  the error's bare description.
//
//  Red on the old tree: the ten unworded cases (two issues each — the
//  "Refused:" prefix and the case's name).
//

import Foundation
import Testing
import VariorumCore
@testable import Variorum
@testable import VariorumMCP

@Suite("VX-362 — no wire answer shows a raw Swift case (the sweep, every OperationError)")
struct MCPWireRefusalSweepTests {
    /// The repo root, from this file's own path (App/Variorum/VariorumTests/…).
    private static var repoRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumTests
            .deletingLastPathComponent()  // App/Variorum
            .deletingLastPathComponent()  // App
            .deletingLastPathComponent()  // the repo
    }

    /// The enum's cases as its source declares them (one `case` per line —
    /// the file's own style; the sweep tool reads it the same way).
    private static func declaredCases() throws -> [String] {
        let url = repoRoot.appendingPathComponent("Sources/VariorumCore/Operations/OperationError.swift")
        let source = try String(contentsOf: url, encoding: .utf8)
        return source.components(separatedBy: "\n").compactMap { line in
            guard line.hasPrefix("    case ") else { return nil }
            let name = line.dropFirst("    case ".count).prefix { $0.isLetter || $0.isNumber }
            return name.isEmpty ? nil : String(name)
        }
    }

    /// A case's name — its description up to the payload.
    private static func name(_ error: OperationError) -> String {
        String(String(describing: error).prefix { $0 != "(" })
    }

    /// ONE sample per case, in the source's order.
    static let samples: [OperationError] = [
        .containerNotFound(id: "c"), .containerNotDeleted(id: "c"), .blockNotFound(id: "b"),
        .variantNotFound(id: "v"), .commitNotFound(id: "m"), .readingNotFound(id: "r"),
        .readingNotDeleted(id: "r"), .tagNotFound(id: "t"), .referenceNotFound(id: "f"),
        .wrongContainerKind(id: "c", expected: .post), .wrongReadingKind(id: "r", expected: .book),
        .invalidEntryDate("2019-02-30"),
        .lockedPost(id: "p"), .lockedVariant(id: "v"), .lockedReading(id: "r"),
        .dailyJournalTraitIsConstitutive(id: "r"),
        .lastActiveVariant(id: "v"), .variantIsChosen(id: "v"), .archivedVariant(id: "v"),
        .variantNotDeleted(id: "v"), .blockCarriesUnshownText(id: "b"),
        .blockAlreadyPlaced(id: "b"), .blockNotPlaced(id: "b"), .blockNotDeleted(id: "b"),
        .blockAlreadyArchived(id: "b"), .blockNotArchived(id: "b"),
        .postNotInReading(postID: "p", readingID: "r"), .alreadyInReading(postID: "p", readingID: "r"),
        .readingAtCapacity(id: "r"), .arrivalNotFound(id: "a"), .readingHasNoAutoTag(id: "r"),
        .gatheringRequiresRule(id: "r"),
        .noteMemberedElsewhere(postID: "p", readingID: "r", elsewhere: ["s"]),
        .noteOwnedElsewhere(postID: "p", readingID: "r", owner: "o"),
        .readingSealed(id: "r"), .noteInSealedBook(postID: "p", readingID: "r"), .readingNotSealed(id: "r"),
        .ownedBookDuplicatesDeep(id: "r"),
        .readingAlreadyArchived(id: "r"), .readingNotArchived(id: "r"), .dailyJournalCannotBeDeleted(id: "r"),
        .spanNotExtractable(blockID: "b"), .invalidCut(variantID: "v", cut: 3), .fannedBlock(id: "b"),
        .noMarkedVariants(blockID: "b"), .divideSideWouldBeEmpty(blockID: "b"),
        .blocksNotAdjacent(first: "b", second: "c"), .mergedBlockWouldHaveNoTake(first: "b", second: "c"),
        .takePairedTwice(variantID: "v"), .blockNotInPool(id: "b"), .emptyTakeCannotBecomeABlock(variantID: "v"),
        .noConvertibleTakes(blockID: "b"), .noRenderableVariant(blockID: "b"),
        .duplicateTagPath(path: "a/b"), .invalidTagName(name: "a b"), .alreadyTagged(tagID: "t", targetID: "p"),
        .tagNotApplied(tagID: "t", targetID: "p"),
        .noOwnerIdentity,
        .cannotVersionLinkBlockToItself(id: "b"), .versionLinkExists(a: "b", b: "c"),
        .versionLinkNotFound(a: "b", b: "c"), .postHasNoBlocks(id: "p"), .postsAlreadyVersionLinked(a: "p", b: "q"),
        // VX-827 U3b (A JUSTIFIED EDIT — a new case is a new sample): the
        // lineage bring-back's fence.
        .notInLineage(sourceBlockID: "b", targetBlockID: "c"),
        .notVersionHistory(version: "v", note: "p"),
        .bufferChangedSinceGesture(variantID: "v"),
        .lensNotFound(id: "l"), .invalidLensName(name: ""), .lensChoiceNotFound(lensID: "l", blockID: "b"),
        .blockNotInContainer(blockID: "b", containerID: "c"), .canvasPositionNotFound(blockID: "b", containerID: "c"),
        .emptyImport,
        .invalidPresentationKind,
        .commentNotFound(id: "m"), .invalidCommentText, .commentNotDeleted(id: "m"),
        .invalidExtent(value: 0),
        .invalidTint(value: "zz"),
        .sectionNotFound(id: "s"), .invalidSectionName(name: ""), .sectionNotInReading(sectionID: "s", readingID: "r"),
        .sectionNotDeleted(id: "s"),
        .shelfNotFound(id: "s"), .invalidShelfName(name: ""), .invalidShelfGlyph(value: "ab"), .wingNotFound(id: "w"),
        .invalidWingName(name: ""), .duplicateWingName(name: "work"),
        .wingNotEmpty(id: "w", contents: .init(notes: 1, books: 1, gatherings: 0, tags: 0)),
        .postAlreadyInWing(postID: "p", wingID: "w"), .crossWingMembership(postID: "p", readingID: "r"),
        .wingMoveChangedSince(postID: "p"), .dailyJournalMovesOnlyByHand(id: "r"),
        .readingAlreadyInWing(readingID: "r", wingID: "w"), .wingMoveIntoItself(wingID: "w"),
        .placementAnchorNotOnShelf(readingID: "r", anchorID: "a"),
        .duplicateBookName(name: "letters"),
        .purgeTargetNotDeleted(table: "container", id: "p"), .unsupportedPurgeTarget(table: "tag"),
        .deliberateSavepointNeverPruned(id: "m"),
        .smartFilterUnsatisfiable(readingID: "r", reason: "a date bound"),
        // VX-1079 (the VX-1085 run, batch 6 — A JUSTIFIED EDIT: batch 3's two new
        // cases are new samples): the lane move's refusals.
        .laneMoveRefused(postID: "p", readingID: "r", blocker: .noSuchLane),
        .laneMoveRemovesTags(postID: "p", readingID: "r", tagIDs: ["t"]),
        .mcpInvalidClientName(name: ""), .mcpClientNotFound(id: "c"), .mcpGrantNotFound(id: "g"),
        .mcpClientNotApproved(id: "c"), .mcpGrantScopeNotFound(kind: "note", id: "p"),
        .mcpGrantScopeFenced(kind: "book", id: "r"), .mcpRebindRequestNotFound(id: "k"),
    ]

    /// **The cases no wire answer can carry as a refusal**, each with its proof
    /// (the SWEEP TABLE's U-graph, U-hand, X and C rows, verbatim in short).
    static let unspokenOnTheWire: [String: String] = [
        // U-graph (16 since VX-1047): no function a wire tool reaches throws it (the sweep's
        // call graph, `notes/plans/fixes/vx-336-u9-sweep/callgraph-35f9cd70.json`,
        // kept in the VX-336 branch's history at `e454a8ef` and removed from main
        // at the run's closeout).
        "arrivalNotFound": "graph: unreachable",
        "blockAlreadyArchived": "graph: unreachable",
        "blockNotArchived": "graph: unreachable",
        "blockNotInPool": "graph: unreachable",
        "canvasPositionNotFound": "graph: unreachable",
        "invalidPresentationKind": "graph: unreachable",
        "lensChoiceNotFound": "graph: unreachable",
        "mcpClientNotApproved": "graph: unreachable",
        "mcpGrantScopeFenced": "graph: unreachable",
        "mcpGrantScopeNotFound": "graph: unreachable",
        "mcpRebindRequestNotFound": "graph: unreachable",
        "noOwnerIdentity": "graph: unreachable",
        // VX-827 U3b (A JUSTIFIED EDIT): the lineage bring-back's fence — its
        // one thrower, `bringBackFromLineage`, has NO wire caller (grep:
        // `Sources/VariorumMCP` names neither the op nor the case).
        "notInLineage": "graph: unreachable",
        "notVersionHistory": "graph: unreachable",
        "readingHasNoAutoTag": "graph: unreachable",
        "referenceNotFound": "graph: unreachable",
        // U-hand (17): reachable by name, proven unreachable by hand.
        "spanNotExtractable": "extract_block refuses every span extract would, in words, by the op's own predicate "
            + "(BoundarySnapping) on the measured text, and its measured guard refuses a moved text first",
        // (VX-1050 — the VX-1085 run, batch 6, A JUSTIFIED EDIT: duplicateTagPath
        // left this set — rename_tag reaches it — for C below.)
        "noMarkedVariants": "divideBlock's arrangements always carry a take: KeepOnTopDivide the shown take's cut, "
            + "and divide_block's parse refuses an empty cuts",
        "divideSideWouldBeEmpty": "divide_block's parse refuses cuts that send every take whole to one side; past "
            + "it every cut entry splits its take, so both blocks are born with one",
        "invalidCut": "divide_block says both facts it stands for in the wire's words (P-1166-6, P-1166-7) and "
            + "checks them first in cuts; extract_block and move_span_to_take refuse every edge inside a character first",
        "fannedBlock": "divide_block calls the plain divide only when its measured fan holds one take, and the measured "
            + "guard runs first in divide's transaction, refusing unless the live active fan is still exactly that "
            + "fan (I10 keeps it from being empty); splitBlockAtNewlines, divide's other road to it, has no wire caller",
        // merge_blocks is mergeCeremony's only wire caller, and its parse says
        // both facts first.
        "mergedBlockWouldHaveNoTake": "merge_blocks's parse refuses a hand pairing that names no take, and the "
            + "carry-all always passes its one pairing",
        "takePairedTwice": "merge_blocks's parse refuses a take named twice across pairings and carries, and the "
            + "carry-all's ids are distinct (two blocks' fans, the pairing's two takes never carried)",
        "cannotVersionLinkBlockToItself": "link_versions refuses sameNote first; duplicate_note links FRESH copies",
        "lensNotFound": "delete_lens / adopt_lens decide on a live lens, again first in the transaction",
        "invalidLensName": "save_lens' name is requiredText at the parse (the op's trim)",
        "emptyImport": "insert_blocks and the import's book form refuse emptiness at the parse",
        "commentNotFound": "the comment acts decide on a live comment's note, again first in the transaction",
        "containerNotDeleted": "restore_note answers a live note before her body runs (notInTrash, past the edit "
            + "decision), and its dead road turns every failure before the decision into the one shape "
            + "(restoreFromTrash); elsewhere restoreContainerRows runs only inside her undo's inverses",
        "wrongContainerKind": "kind is never rewritten, and every wire id was decided as a live post",
        "mcpInvalidClientName": "admission's catch answers the handshake's own sentence, never a tool answer",
        "mcpClientNotFound": "admission's catch answers the handshake's own sentence, never a tool answer",
        "mcpGrantNotFound": "a once grant is consumed in the transaction that found it live; land's spend is try?",
        // X (1): closed by the act's posture (F-2, PROVISIONAL P-VX362-1).
        "alreadyTagged": "apply_tag (its only wire road) answers changed: false",
        // C (5): worded by the tool on its only wire road.
        "tagNotApplied": "remove_tag words it (notWornWords) on its one road",
        "versionLinkExists": "link_versions words it (alreadyLinked); duplicate_note links fresh blocks",
        // VX-1050 / VX-1079 (A JUSTIFIED EDIT): rename_tag names the taken path
        // (takenTagWords; adoptPath still never meets it); move_note_to_lane
        // names the tags by path with allow_removing (removesTagsWords, R-1085-6
        // — the core re-throws it as MCPLaneMoveRemovesTags before any write).
        "duplicateTagPath": "rename_tag words it (takenTagWords) on its one road",
        "laneMoveRemovesTags": "move_note_to_lane words it (removesTagsWords) on its one road",
        // (A JUSTIFIED EDIT: restore_chapter reaches sectionNotDeleted past its
        // book's edit decision, and words it — it left the by-hand set.)
        "sectionNotDeleted": "restore_chapter words it (chapterNotDeletedWords) on its one road",
    ]

    @Test func theSamplesNameEveryCaseExactlyOnce() throws {
        let declared = try Self.declaredCases()
        #expect(declared.count > 100, "the walk read the real enum (\(declared.count) cases)")
        let sampled = Self.samples.map(Self.name)
        #expect(sampled.count == Set(sampled).count, "a case sampled twice")
        let unsampled = Set(declared).subtracting(sampled).sorted()
        let undeclared = Set(sampled).subtracting(declared).sorted()
        #expect(Set(sampled) == Set(declared),
                "unsampled: \(unsampled) · not declared: \(undeclared) — sweep the new case first")
    }

    @Test func theUnspokenCasesAreRealCasesWithTheirProofs() throws {
        let declared = Set(try Self.declaredCases())
        #expect(Set(Self.unspokenOnTheWire.keys).isSubset(of: declared),
                "\(Set(Self.unspokenOnTheWire.keys).subtracting(declared).sorted())")
        // VX-549 (A JUSTIFIED EDIT): `smartFilterUnsatisfiable` left the graph's
        // unreachable set — a new note written into a gathering meets it, and
        // the wire words it (her door's own sentence, `MCPWireRefusalCopy`).
        // VX-827 U3b (A JUSTIFIED EDIT): 17 graph since `notInLineage`.
        // VX-1085 batch 6 (A JUSTIFIED EDIT): duplicateTagPath moved from by-hand
        // to by-its-tool, and laneMoveRemovesTags joined by-its-tool.
        // The structural acts (A JUSTIFIED EDIT): spanNotExtractable moved from
        // graph to by-hand; divideSideWouldBeEmpty, invalidCut, fannedBlock,
        // mergedBlockWouldHaveNoTake and takePairedTwice from walked to by-hand.
        #expect(Self.unspokenOnTheWire.count == 39, "16 graph + 17 by hand + 1 posture + 5 by their tool")
        #expect(Self.unspokenOnTheWire.values.allSatisfy { !$0.isEmpty })
    }

    /// The door's exact chain (`MCPWriteTools.land` / `itemized` with the Mac
    /// door's hook) for every case a wire tool can carry.
    @Test func everyCaseTheWireCanCarrySpeaksWordsNeverARawCase() {
        var walked = 0
        for error in Self.samples where Self.unspokenOnTheWire[Self.name(error)] == nil {
            walked += 1
            let name = Self.name(error)
            let spoken = MCPWireRefusalCopy.spoken(error) { OpsRefusalCopy.message(for: $0) }
            #expect(!spoken.hasPrefix("Refused:"), "\(name): \(spoken)")
            #expect(!spoken.contains(name + "("), "\(name): \(spoken)")
            #expect(spoken != String(describing: error), "\(name): \(spoken)")
        }
        // VX-643 (A JUSTIFIED EDIT — the traced delta, VX-648 batch 3): the
        // declared cases went 108 → 107 across the run, the ONE change
        // `starLimitReached` (one of the 65 worded, walked) retired with the
        // star cap; nothing joined (batch 2's new wire refusals — VX-606's
        // undeclared-argument words, VX-639's gathering sentence — are not
        // `OperationError` cases), and `unspokenOnTheWire` is unchanged.
        // VX-1085 batch 6 (A JUSTIFIED EDIT): laneMoveRefused is walked (the
        // planner's own reason, worded in the wire's chain and her table alike).
        // The structural acts (A JUSTIFIED EDIT): five walked cases are proven
        // unreachable on the wire (the by-hand set above).
        #expect(walked == 71,
                "65 worded + the 10 this unit words + VX-549's gathering refusal − VX-643's star cap + VX-1079's lane refusal − the structural acts' five")
    }
}
