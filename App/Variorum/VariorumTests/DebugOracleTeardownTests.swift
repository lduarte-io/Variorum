//
//  DebugOracleTeardownTests.swift
//  VariorumTests
//
//  **A DEBUG oracle's teardown takes only its own record** (VX-945). Each
//  pin drives one oracle through its own doors, the way its views drive it:
//  a CLOSED mount registers, a LIVE twin registers under the same key — in
//  another window, as a remount or a second mount of the surface in one
//  scope, or in a later test's world on the same `.incrementing` ids — and
//  then the closed mount's teardown runs LATE, after the twin's record,
//  which is when a closed window's `onDisappear` arrives (measured on the
//  MCP pane).
//  The twin's record must still answer; then the twin's own teardown must
//  take it, so a teardown that does nothing cannot pass.
//
//  Where the twin writes a value EQUAL to the closed mount's, the pin uses
//  equal values on purpose: a clear that compares values instead of owners
//  cannot tell the two records apart.
//
//  No window, no host UI, no `await`: each body runs in one main-actor turn,
//  so no other main-actor work — an earlier test's leftovers included — runs
//  between its steps. Where a slot is process-wide
//  and unkeyed, the "afterwards" check says THIS test's record is gone
//  rather than "nothing stands" — a surface an earlier test left standing
//  may rightly answer.
//

import CoreGraphics
import Dependencies
import Foundation
import Testing
import VariorumCore
@testable import Variorum

#if DEBUG
@MainActor
@Suite("A DEBUG oracle's teardown takes only its own record", .serialized)
struct DebugOracleTeardownTests {
    private func rect(_ x: CGFloat) -> CGRect { CGRect(x: x, y: 0, width: 10, height: 10) }

    @Test func theTakesFindBarAndMarkersAnswerForTheLiveBoard() {
        let closed = UUID(), live = UUID()
        let block = UUID().uuidString
        let closedBar = TakesFindFaces.Bar(count: "closed 1 of 2", chosenOnly: false, chip: "closed")
        let liveBar = TakesFindFaces.Bar(count: "live 2 of 9", chosenOnly: true, chip: "live")
        TakesFindFaces.recordBar(closedBar, owner: closed)
        TakesFindFaces.recordMarker("1 in another take", blockID: block, owner: closed)
        TakesFindFaces.recordMarkerFrame(rect(1), blockID: block, owner: closed)
        TakesFindFaces.recordBar(liveBar, owner: live)
        TakesFindFaces.recordMarker("1 in another take", blockID: block, owner: live)
        TakesFindFaces.recordMarkerFrame(rect(2), blockID: block, owner: live)

        TakesFindFaces.releaseBar(owner: closed)
        TakesFindFaces.withdrawMarker(block, owner: closed)
        #expect(TakesFindFaces.bar == liveBar, "the live board's bar answers")
        #expect(TakesFindFaces.markers[block] == "1 in another take", "the live board's marker answers")
        #expect(TakesFindFaces.markerFrames[block] == rect(2), "…where the live board drew it")

        TakesFindFaces.releaseBar(owner: live)
        TakesFindFaces.withdrawMarker(block, owner: live)
        #expect(TakesFindFaces.bar != liveBar, "the live board's own teardown takes its bar")
        #expect(TakesFindFaces.markers[block] == nil)
        #expect(TakesFindFaces.markerFrames[block] == nil)
    }

    @Test func theRuleEditorsRecordsAnswerForTheLiveEditor() throws {
        let reading = UUID().uuidString
        let closedSheet = UUID(), closedRow = UUID(), closedAdder = UUID()
        let liveSheet = UUID(), liveRow = UUID(), liveAdder = UUID()
        let row = RuleEditorProbe.DrawnRow(depth: 0, negations: 0, words: "travel", doors: ["not"])
        let liveRowDrawn = RuleEditorProbe.DrawnRow(
            depth: 1, negations: 1, words: "travel", doors: ["not", "remove"])
        RuleEditorProbe.recordSettings(
            reading, collecting: false, saveEnabled: false, notice: "closed", owner: closedSheet)
        RuleEditorProbe.recordRow(reading, "row", row, owner: closedRow)
        RuleEditorProbe.recordAdder(reading, target: nil, offered: ["Starred"], owner: closedAdder)
        RuleEditorProbe.recordSettings(
            reading, collecting: true, saveEnabled: true, notice: "live", owner: liveSheet)
        RuleEditorProbe.recordRow(reading, "row", liveRowDrawn, owner: liveRow)
        RuleEditorProbe.recordAdder(reading, target: nil, offered: ["Starred"], owner: liveAdder)

        RuleEditorProbe.release(owner: closedSheet)
        RuleEditorProbe.withdrawRow(reading, "row", owner: closedRow)
        RuleEditorProbe.withdrawAdder(reading, target: nil, owner: closedAdder)
        let drawn = try #require(RuleEditorProbe.drawn[reading], "the live editor's records answer")
        #expect(drawn.notice == "live" && drawn.saveEnabled && drawn.collecting,
                "the live sheet's settings: \(drawn)")
        #expect(drawn.rows["row"] == liveRowDrawn, "the live tree's row")
        #expect(drawn.adders[RuleEditorProbe.key(nil)] == ["Starred"], "the live tree's add door")

        RuleEditorProbe.release(owner: liveSheet)
        RuleEditorProbe.withdrawRow(reading, "row", owner: liveRow)
        RuleEditorProbe.withdrawAdder(reading, target: nil, owner: liveAdder)
        #expect(RuleEditorProbe.drawn[reading] == nil, "the live editor's own teardown takes them")
    }

    @Test func thePoolsFactsAndCardsAnswerForTheLivePage() {
        let closedPage = UUID(), closedCard = UUID()
        let livePage = UUID(), liveCard = UUID()
        let note = UUID().uuidString
        PoolTuckProbe.recordFace(
            masthead: "· closed", toggle: nil, empty: "closed", tuckedSection: false,
            looseSection: false, owner: closedPage)
        PoolTuckProbe.recordRow(note, tucked: true, owner: closedCard)
        PoolTuckProbe.recordFace(
            masthead: "· live", toggle: "show", empty: nil, tuckedSection: true,
            looseSection: true, owner: livePage)
        PoolTuckProbe.recordRow(note, tucked: true, owner: liveCard)

        PoolTuckProbe.releaseFace(owner: closedPage)
        PoolTuckProbe.withdrawRow(note, tucked: true, owner: closedCard)
        let drawn = PoolTuckProbe.drawn
        #expect(drawn.masthead == "· live" && drawn.toggle == "show" && drawn.empty == nil,
                "the live page's facts answer: \(drawn)")
        #expect(drawn.tuckedSection && drawn.looseSection)
        #expect(drawn.tuckedRows.contains(note), "the live page's card stands")

        PoolTuckProbe.releaseFace(owner: livePage)
        PoolTuckProbe.withdrawRow(note, tucked: true, owner: liveCard)
        #expect(PoolTuckProbe.drawn.masthead != "· live", "the live page's own teardown takes its facts")
        #expect(!PoolTuckProbe.drawn.tuckedRows.contains(note))
    }

    @Test func theWorkbenchesPanelAnswersForTheLiveWorkbench() {
        let scope = "scope-\(UUID().uuidString)"
        let reader = BlocksWorkbenchOracle.reader(scope)
        let closed = UUID(), live = UUID()
        BlocksWorkbenchOracle.recordPanel(true, in: scope, owner: closed)
        BlocksWorkbenchOracle.recordPanel(true, in: scope, owner: live)

        BlocksWorkbenchOracle.withdrawPanel(in: scope, owner: closed)
        #expect(reader.panelMounted, "the live workbench's panel stands")

        BlocksWorkbenchOracle.withdrawPanel(in: scope, owner: live)
        #expect(!reader.panelMounted, "the live workbench's own teardown takes it")
        reader.reset()
    }

    @Test func theListsRealizedRowsAnswerForTheLiveList() {
        let note = UUID().uuidString
        let closed = UUID(), live = UUID()
        BookListProbe.recordAppeared(note, owner: closed)
        BookListProbe.recordAppeared(note, owner: live)

        BookListProbe.withdrawAppeared(note, owner: closed)
        #expect(BookListProbe.appeared.contains(note), "the live List's row stands realized")

        BookListProbe.withdrawAppeared(note, owner: live)
        #expect(!BookListProbe.appeared.contains(note), "the live List's own teardown takes it")
    }

    /// The live review's geometry can stand in `pendingGeometry` before its
    /// own `onAppear` takes `drawn` from the closed one.
    @Test func theArrivalsReviewKeepsTheLiveReviewsPendingGeometry() throws {
        let reading = UUID().uuidString
        let closed = UUID(), live = UUID()
        ArrivalsReviewProbe.recordWidth(reading, owner: closed, 300)
        ArrivalsReviewProbe.record(
            reading, owner: closed, header: "closed", doors: [], picked: [], walked: nil, empty: true)
        ArrivalsReviewProbe.recordWidth(reading, owner: live, 321)
        ArrivalsReviewProbe.recordFrame(reading, owner: live, "done", rect(4))

        ArrivalsReviewProbe.forget(reading, owner: closed)
        ArrivalsReviewProbe.record(
            reading, owner: live, header: "live", doors: ["done"], picked: [], walked: nil, empty: false)
        let drawn = try #require(ArrivalsReviewProbe.drawn[reading])
        #expect(drawn.header == "live")
        #expect(drawn.width == 321, "the live review's width, measured before its record")
        #expect(drawn.frames["done"] == rect(4), "…and its door's frame")

        ArrivalsReviewProbe.forget(reading, owner: live)
        #expect(ArrivalsReviewProbe.drawn[reading] == nil, "the live review's own teardown takes it")
    }

    @Test func aPrivateMarkAnswersForTheLiveMarkEvenWhenItsTwinDrewTheSameOne() {
        let subject = UUID().uuidString
        let closed = UUID(), live = UUID()
        let mark = PrivateMarkFace.Mark.ownBook
        let face = PrivateMarkProbe.Face(dimmed: false, help: "Private")
        PrivateMarkProbe.record(mark, for: subject, owner: closed)
        PrivateMarkProbe.record(face, for: subject, owner: closed)
        PrivateMarkProbe.record(mark, for: subject, owner: live)
        PrivateMarkProbe.record(face, for: subject, owner: live)

        PrivateMarkProbe.withdraw(subject, owner: closed)
        #expect(PrivateMarkProbe.drawn[subject] == mark, "the live mark stands")
        #expect(PrivateMarkProbe.faces[subject] == face, "…and its face")

        PrivateMarkProbe.withdraw(subject, owner: live)
        #expect(PrivateMarkProbe.drawn[subject] == nil, "the live mark's own teardown takes it")
        #expect(PrivateMarkProbe.faces[subject] == nil)
    }

    @Test func aBadgeAndItsDoorAnswerForTheLiveRowEvenWhenItsTwinDrewTheSame() {
        let note = UUID().uuidString
        let closed = UUID(), live = UUID()
        let books = [SharedBook(id: "b1", name: "Poems"), SharedBook(id: "b2", name: "Letters")]
        let badge = OwnershipBadgeFace.Badge.shared(books)
        let door = OwnershipBadgeProbe.SharedDoor(help: "Also in Poems and Letters", books: books) { _ in }
        OwnershipBadgeProbe.recordDrawn(badge, for: note, owner: closed)
        OwnershipBadgeProbe.registerDoor(door, for: note, owner: closed)
        OwnershipBadgeProbe.recordDrawn(badge, for: note, owner: live)
        OwnershipBadgeProbe.registerDoor(door, for: note, owner: live)

        OwnershipBadgeProbe.withdrawDrawn(note, owner: closed)
        OwnershipBadgeProbe.withdrawDoor(note, owner: closed)
        #expect(OwnershipBadgeProbe.drawn[note] == badge, "the live row's badge stands")
        #expect(OwnershipBadgeProbe.doors[note]?.books == books, "…and its door")

        OwnershipBadgeProbe.withdrawDrawn(note, owner: live)
        OwnershipBadgeProbe.withdrawDoor(note, owner: live)
        #expect(OwnershipBadgeProbe.drawn[note] == nil, "the live row's own teardown takes them")
        #expect(OwnershipBadgeProbe.doors[note] == nil)
    }

    @Test func theMembershipChoiceAnswersForTheLiveSheetEvenWhenItAsksTheSame() {
        let closed = UUID(), live = UUID()
        let choice = MembershipChoice(
            kind: .copyOnly, postID: UUID().uuidString, noteTitle: "Ode",
            book: Queries.BookRef(id: "b", name: "Poems"), elsewhere: ["Owner"],
            owner: Queries.BookRef(id: "o", name: "Owner"), severed: [])
        MembershipChoiceProbe.record(choice, owner: closed)
        MembershipChoiceProbe.record(choice, owner: live)

        MembershipChoiceProbe.release(owner: closed)
        #expect(MembershipChoiceProbe.shown == choice, "the live sheet's choice stands")

        MembershipChoiceProbe.release(owner: live)
        #expect(MembershipChoiceProbe.shown != choice, "the live sheet's own teardown takes it")
    }

    @Test func theBookStateConfirmAnswersForTheLiveSheetEvenWhenItAsksTheSame() {
        let closed = UUID(), live = UUID()
        let confirm = BookStateConfirm(
            act: .deleteBook, readingID: UUID().uuidString, title: "Delete “Poems”?",
            lines: ["It goes to the Trash."], list: [], after: [], confirmLabel: "Delete")
        BookStateProbe.record(confirm, owner: closed)
        BookStateProbe.record(confirm, owner: live)

        BookStateProbe.release(owner: closed)
        #expect(BookStateProbe.shown == confirm, "the live sheet's confirm stands")

        BookStateProbe.release(owner: live)
        #expect(BookStateProbe.shown != confirm, "the live sheet's own teardown takes it")
    }

    /// The pin's order is the one a clear guarded by the engine alone gets
    /// wrong: the LIVE tour is the older overlay, the closing one the newer,
    /// and the live card and doors report again after both registered (their
    /// frames are geometry writes). The closing overlay is still the
    /// registered engine, so such a clear would take the live overlay's card
    /// and doors.
    @Test func theTourOracleAnswersForTheLiveOverlay() throws {
        let db = try AppDatabase.inMemory()
        withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
        } operation: {
            let session = AppSession(database: db)
            let landmarks = Queries.TourLandmarks(
                seededBookID: "book", firstStoryID: "story", fieldGuideID: "guide")
            let doors = TourEngine.Doors(
                navigate: { _ in }, openFieldGuide: {}, recordCompleted: {}, finished: { _ in })
            let closedEngine = TourEngine(
                session: session, landmarks: landmarks, facts: Tour.Facts(place: .area(.bookcase)),
                doors: doors)
            let liveEngine = TourEngine(
                session: session, landmarks: landmarks, facts: Tour.Facts(place: .area(.bookcase)),
                doors: doors)
            let closed = UUID(), live = UUID()
            TourOracle.register(liveEngine, owner: live)
            TourOracle.recordCardFrame(rect(2), owner: live)
            TourOracle.recordEndDoor("readme", rect(2), owner: live)
            TourOracle.register(closedEngine, owner: closed)
            TourOracle.recordCardFrame(rect(1), owner: closed)
            TourOracle.recordEndDoor("readme", rect(1), owner: closed)
            TourOracle.recordCardFrame(rect(2), owner: live)
            TourOracle.recordEndDoor("readme", rect(2), owner: live)

            TourOracle.release(owner: closed)
            #expect(TourOracle.overlay === liveEngine, "the live overlay's engine answers")
            #expect(TourOracle.cardFrame == rect(2), "the live overlay's card stands")
            #expect(TourOracle.endDoorFrames["readme"] == rect(2), "…and its door")

            TourOracle.release(owner: live)
            #expect(TourOracle.overlay !== liveEngine, "the live overlay's own teardown takes them")
            #expect(TourOracle.cardFrame != rect(2))
            #expect(TourOracle.endDoorFrames["readme"] != rect(2))
        }
    }
}
#endif
