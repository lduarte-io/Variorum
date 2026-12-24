//
//  MCPPaneCopy.swift
//  Variorum (MAC ONLY)
//
//  Settings ▸ MCP's words, ONE home. The register is DIRECT AND TECHNICAL
//  inside this pane and its sheets (R-13n-5); the app-wide faces an AI act
//  produces keep the app's own voice (P-13n-1). A pending client is a
//  CONNECTION REQUEST (Approve… / Deny), never the Arrivals door idiom.
//  Sentence case everywhere. Settings-class words say "client", never "AI"
//  (VX-272 — the pane's "Shared with AI" title is the one carve-out), and
//  name no provider outside the setup (O-4). The approved mockup's words
//  (`notes/plans/13n-sitting-mockups/mcp-door-mockups.html` §1–§3) are used
//  verbatim where they are true. Most words await VX-234's wording pass.
//

import Foundation
import VariorumCore
import VariorumMCP
import VariorumMCPSocket

nonisolated enum MCPPaneCopy {
    // MARK: - The server

    /// The toggle (mockup §1, verbatim).
    static let enableTitle = "Enable the MCP server"
    /// The toggle's sentence. Must stay TRUE to what the server serves: when
    /// a client CAN change her text (only where she grants edit) and what
    /// guards it — the commits around a take's rewrite (`edit_take`,
    /// `restore_commit`), never "a commit before and after every change".
    /// Must never name a provider ("MCP clients") or say "AI". PROVISIONAL
    /// P-13nb-U3-17.
    static let enableBlurb =
        "Runs a local MCP server while Variorum is open, so MCP clients can read "
        + "and write here through Variorum's own operations. Nothing is readable until you grant "
        + "it, every grant is revocable, and a client's work lands as takes beside your own \u{2014} a "
        + "client changes your text only where you grant it edit, and when it rewrites a take, the "
        + "take's words before and after are kept as commits."

    // MARK: - The show dial (VX-676; P-676-1)

    /// The dial's row title — the catalog's (`mcpShowDial`) and the picker's.
    static let showDialTitle = "When a client shows you something"

    /// The three values, in this order (move at once · ask · never).
    static func showDialChoice(_ dial: MCPShowDial) -> String {
        switch dial {
        case .moveAtOnce: "Move at once"
        case .ask: "Ask"
        case .never: "Never"
        }
    }

    /// The dial's one line (its whole text: `showDialDetail`).
    static let showDialSummary = "Ask offers it for one press; away from Variorum, it always asks."
    /// The dial's whole text, behind its (i).
    static let showDialDetail =
        "When a client asks to show you something \u{2014} a note, a book, two notes side by side in "
        + "Compare \u{2014} Variorum can ask first, move there at once, or never show it. Ask, the default, "
        + "says what the client wants to show you at the bottom of the window, with Open \u{203A} (or "
        + "\u{2325}\u{2318}O); it waits there until you open it, dismiss it with \u{2715}, or the client "
        + "disconnects. Move at once moves only while Variorum is the app in front, in a full window "
        + "\u{2014} otherwise it asks, so you're never moved somewhere new while you were away. Nothing ever "
        + "brings a window forward. Never shows and offers nothing, and the client is told so."

    // MARK: - The trail dial (VX-874; P-874-4 — QUESTIONS #264)

    /// The control's row title — the catalog's (`mcpTrailDial`) and the picker's.
    static let trailDialTitle = "Client activity in the sidebar"

    /// The three values, in this order (everything on · notices off · fully off).
    static func trailDialChoice(_ dial: MCPTrailDial) -> String {
        switch dial {
        case .everything: "Everything on"
        case .asksOnly: "Notices off"
        case .off: "Fully off"
        }
    }

    /// The control's one line (its whole text: `trailDialDetail`).
    static let trailDialSummary = "Notices off keeps only a client\u{2019}s asks to show you something."
    /// The control's whole text, behind its (i).
    static let trailDialDetail =
        "Near the bottom of the sidebar, Variorum lists each place a client showed you or changed this "
        + "session. Everything on lists both. Notices off lists only a client\u{2019}s asks to show you "
        + "something that you haven\u{2019}t opened yet \u{2014} what it changed, and what you opened, are "
        + "left off. Fully off hides the list. This changes only the list \u{2014} an ask to show you "
        + "something still lands the way \u{201C}\(showDialTitle)\u{201D} says."

    // MARK: - The AI pair's switch (VX-934; the words are QUESTIONS #273's, F-934-B)

    /// The switch's row title — the catalog's (`mcpAIMarks`) and the toggle's.
    /// "Private" is the mark's own name (the Private row, the Private mark),
    /// never an emphasis.
    static let aiMarksTitle = "Show the shared and Private marks"
    /// The switch's one line (its whole text: `aiMarksDetail`).
    static let aiMarksSummary =
        "The shared icon on what a client can reach, and the closed eye on what\u{2019}s Private."
    /// The switch's whole text, behind its (i). It names exactly what the
    /// switch governs (the shared icon, the closed eye — never the pending-ask
    /// glyph or any door), when they show (a client approved; greyed while the
    /// server is off — VX-900), that off changes nothing else, and where the
    /// books' own marks now live (VX-934's split).
    static let aiMarksDetail =
        "While a client is approved, the notes, books, gatherings and wings it can reach wear the "
        + "shared icon (hover it to see who and how far, click it to change or revoke), and a Private "
        + "note or book wears a closed eye (hover it to see why). While the MCP server is off, both "
        + "still show, greyed out. Off: neither mark shows, and nothing else changes \u{2014} the "
        + "books\u{2019} own marks keep their switch in Settings \u{25B8} Editor. Synced."

    // MARK: - The one-line explainers (R-VX184-6)
    //
    // Every explainer is one line with the full text behind an (i) popover.
    // Each SUMMARY below is what the pane shows (one line — `ExplainerLine`,
    // pinned to fit); its FULL text is the constant it summarizes, unchanged,
    // in the (i)'s popover — so every truth pin on the full texts stands.

    /// The server's line (its whole text: `enableBlurb`).
    static let enableSummary =
        "A local MCP server while Variorum is open \u{2014} nothing is readable until you grant it."
    /// L1's line (its whole text: `clientBoundary`): the binding AND what it
    /// cannot promise — never promising more than the full text.
    static let clientBoundarySummary =
        "A setup key tells two clients apart \u{2014} not programs running as you."
    /// The setup key's line (its whole text: `keyLine`). Must stay scoped to
    /// the truth (VX-258): a CLIENT'S OWN setup, run again, replaces the old
    /// one; an "Any MCP client" copy waits for her OK (said in the (i)).
    static let keySummary =
        "Each copy carries a fresh key; running a client's own setup again replaces the old one."
    /// The door's one line (its whole text: `stdioLine`), above the path.
    static let stdioSummary = "A standard MCP server over stdio \u{2014} one program, at this path:"

    /// HOW MUCH's line in the grant sheet (its whole text: `rungDetail`, the
    /// ask sheet's lead too). Read and write new already read as one line; the
    /// suggest and edit sentences are cut. The edit line names nothing a note
    /// grant can't do, and never "every change".
    static func rungSummary(_ rung: MCPGrantRule.Rung, scope: MCPGrantRule.ScopeKind? = nil) -> String {
        switch rung {
        case .read, .writeNew: rungDetail(rung, scope: scope)
        case .suggest: "it can add new takes and comments beside your text \u{2014} it cannot touch a word you wrote"
        case .edit: "it can also change, archive and delete what you shared, your own words included"
        }
    }

    /// The Connect tab's label (R-VX184-6 — the tabs Connect · Clients ·
    /// Shared with AI · Activity; the other three are their sections' own
    /// titles). Its section keeps "Connect a client" (`connectSection`), the
    /// field guide's lesson 2 words.
    static let connectTab = "Connect"

    /// The status line beside the toggle (mockup §2).
    static func status(_ state: MCPDoor.ServerState) -> String {
        switch state {
        case .off: "off"
        case .running: "running \u{00B7} socket in the app container \u{00B7} serves while Variorum is open"
        case .waitingForLibrary: "on \u{00B7} starts when the library is open"
        case .failed(let reason): "couldn't start: \(reason)"
            // VX-612: the listener died while it ran; her
            // switch restarts it.
        case .stoppedByItself(let reason): "stopped by itself (\(reason)) \u{00B7} turn it off and on to restart"
        }
    }

    // MARK: - Waiting

    /// The asks waiting for her answer, above Connection requests. Nothing
    /// appears by itself: an ask waits here and at its glyph on the thing it
    /// names, until she answers it.
    static let waitingSection = "Waiting"

    // MARK: - Connection requests

    static let requestsSection = "Connection requests"
    static func requestTitle(_ name: String) -> String { "Connection request \u{2014} \(name)" }
    static func requestDetail(firstSeen: String) -> String {
        "First seen \(firstSeen). No access until approved."
    }

    // MARK: - A setup waiting for her OK (VX-258)

    /// Waiting's re-bind row: a connection presented, under the name of a
    /// client she approved, a setup key that was not copied for that client.
    static func rebindTitle(_ name: String) -> String { "New setup for \(name)" }
    /// Who connected (the version it declared — what tells a stranger from
    /// the client she knows), when, and what each answer does.
    static func rebindDetail(name: String, version: String?, firstSeen: String) -> String {
        let declared = version.map { " (version \($0))" } ?? ""
        return "Connected as \(name)\(declared) with a setup that wasn't copied for it, \(firstSeen). "
            + "It reaches nothing until you allow it; allowing moves the name, with its grants, to this setup."
    }

    // MARK: - Clients

    static let clientsSection = "Clients"
    /// Must say a client is LISTED here once decided — "no clients yet"
    /// reads wrong beside a waiting request.
    static let noClients = "None yet \u{2014} a client is listed here once you approve or deny its connection request."
    static let connectedNow = "connected now"
    static func lastSeen(_ when: String) -> String { "last seen \(when)" }
    static let deniedState = "denied"
    static let noAccess = "approved \u{00B7} nothing shared"
    /// Rung-agnostic ("reads" would be false of a suggest or write-new
    /// grant), and the count is of GRANTS that reach (a client can hold
    /// several on one place — each a live fact), so the noun says grants,
    /// never places.
    static func reads(_ count: Int) -> String {
        count == 1 ? "1 grant" : "\(count) grants"
    }

    // MARK: - Deny… on a client row

    static func denyClientTitle(_ name: String) -> String { "Deny \(name)?" }
    /// Must say, before the press, everything it does: the client shut out
    /// AND every grant revoked, and the name's setup key forgotten, so letting
    /// it back takes its setup run again (P-VX168-U1-1).
    static func denyClientDetail(grants: Int) -> String {
        let shut = "It can't connect again until you approve it and run its setup again."
        switch grants {
        case 0: return shut
        case 1: return shut + " Its grant is revoked now, and approving it later shares nothing back."
        default: return shut + " Its \(grants) grants are revoked now, and approving it later shares nothing back."
        }
    }
    static let denyClientConfirm = "Deny"

    /// The client row counts only grants that REACH as shared; an inert one
    /// is said as inert (P-13nb-U2-3).
    static func reads(_ count: Int, inert: Int) -> String {
        guard inert > 0 else { return reads(count) }
        let shared = count == 0 ? "nothing shared" : reads(count)
        return "\(shared) \u{00B7} \(inert) inert"
    }

    /// **L1 — the A-4 boundary, said where clients are listed** (the VX-156
    /// brief §12, mockup §11 — the line the canon says the pane carries).
    /// Direct and technical (R-13n-5). Must stay true of the rule as built
    /// and never promise more: the client's OWN setup, run again, moves the
    /// name; a setup copied for any MCP client waits for her OK before it
    /// takes a name she approved (a waiting connection is admitted with no
    /// reach, so it is neither "moved" nor "refused"); any other key, or
    /// none, is refused — and any program running as her can read the key,
    /// said in the same breath. PROVISIONAL P-VX168-U1-5, P-VX198-2.
    static let clientBoundary =
        "A client names itself when it connects. Each setup copied here carries a key that binds "
        + "that name to it. Running the client's own setup again moves the name to the new key; a setup "
        + "copied for any MCP client waits for your OK before it takes a name you approved; any other "
        + "key, or none, is refused. That tells two tools apart, not programs running as you: any of "
        + "them can read the key in the client's settings."

    /// L1's room (VX-168): its four sentences run past the quiet captions'
    /// three lines at the pane's width.
    static let clientBoundaryLines = 5

    // MARK: - The setup key (VX-168)

    /// What the pane SHOWS where a copy's key goes: a key is minted only by
    /// the copy act and never displayed (the clipboard is its one road out).
    static let shownKey = "\u{2022}\u{2022}\u{2022}\u{2022}\u{2022}\u{2022}\u{2022}\u{2022}"
    /// The line under the shown setup (PROVISIONAL P-VX168-U1-5). Must say a
    /// re-run of the CLIENT'S OWN setup (a key copied for its name) replaces
    /// the old one — the whole road, no Deny, no re-approval — and that an
    /// "Any MCP client" copy under a name she approved waits for her OK; said
    /// under every client's code block, so neither tab's line promises the
    /// other's road.
    static let keyLine =
        "Each copy carries a fresh setup key, shown here as dots, that ties a client's name to that "
        + "setup. Running a client's own setup again replaces the old one; a setup copied for any MCP "
        + "client waits for your OK before it takes a name you approved."
    /// Copy setup command with no library open: the key it mints is kept in
    /// the library, so there is nowhere to keep one.
    static let setupNeedsLibrary = "Open your library to copy a setup \u{2014} its key is kept there."

    // MARK: - Shared with AI

    /// The pane's one "AI" title — VX-272's carve-out: inside the MCP pane,
    /// "Shared with AI" is fair wording. The pane's other words keep the rule.
    static let sharedSection = "Shared with AI"
    static let nothingShared = "Nothing is shared."

    /// A live grant whose target is fenced since reaches NOTHING — the row
    /// says so instead of calling it shared, and why.
    static func inertDetail(_ fence: MCPGrantRule.Fence, kind: MCPGrantRule.ScopeKind) -> String {
        // VX-549: a gathering grant is inert while its gathering is fenced (a
        // stale row — no op fences one).
        let place = switch kind {
        case .note: "note"
        case .gathering: "gathering"
        case .book, .wing: "book"
        }
        switch fence {
        case .privateMark: return "inert \u{2014} the \(place) is marked Private, which always asks"
        case .journal:
            return kind == .note
                ? "inert \u{2014} a daily Journal entry always asks"
                : "inert \u{2014} it's your daily Journal now, which always asks"
        }
    }
    static func sharedDetail(client: String, rung: MCPGrantRule.Rung, duration: MCPGrantRule.Duration) -> String {
        "\(client) \u{00B7} \(rungWord(rung)) \u{00B7} \(durationWord(duration))"
    }
    static let missingTarget = "(gone)"

    // MARK: - One act's row (VX-156; mockup §2)

    /// One note is "1 note" (the members sheet can show a single member once
    /// the rest are revoked).
    static func groupTitle(_ count: Int) -> String { count == 1 ? "1 note" : "\(count) notes" }
    static let groupChip = "notes"
    /// The act's members, named — the titles read (at most three); a member
    /// gone since reads "(gone)"; the rest are a door, `groupMoreRoad`, to the
    /// act's whole list.
    static func groupMembers(_ titles: [String?]) -> String {
        titles.map { $0 ?? missingTarget }.joined(separator: " \u{00B7} ")
    }
    /// The road to the members the row does not name (R-13n-10's "all N ›"
    /// idiom, said as the sentence's own tail).
    static func groupMoreRoad(_ rest: Int) -> String { "and \(rest) more \u{203A}" }
    /// The members sheet's title.
    static func membersTitle(_ count: Int) -> String { "\(groupTitle(count)) shared in one act" }
    /// R2-3's rule on an act: its members fenced since reach nothing.
    static func groupInert(_ count: Int) -> String {
        count == 1
            ? "1 inert \u{2014} a note fenced since (Private or your daily Journal), which always asks"
            : "\(count) inert \u{2014} notes fenced since (Private or your daily Journal), which always ask"
    }

    static func kindChip(_ kind: MCPGrantRule.ScopeKind) -> String {
        switch kind {
        case .note: "note"
        case .book: "book"
        case .wing: "wing"
        case .gathering: "gathering"
        }
    }

    /// The shared rows' rung (mockup §2 — "read and suggest"); one table
    /// with the note's line (`MCPRungWords`).
    static func rungWord(_ rung: MCPGrantRule.Rung) -> String { MCPRungWords.reach(rung) }

    /// The duration says WHEN IT ENDS — "until it disconnects" (the grant
    /// lives while that client stays connected and is swept when it goes,
    /// R-13nb-20); never the vague "while connected". PROVISIONAL
    /// P-13nc-U4-1. Every face that says the duration reads it from here (the
    /// sheet, the ask's buttons, the pane's rows, the popovers, the receipts,
    /// the confirm).
    static let untilDisconnects = "until it disconnects"

    static func durationWord(_ duration: MCPGrantRule.Duration) -> String {
        switch duration {
        case .once: "once"
        case .connection: untilDisconnects
        case .always: "always"
        }
    }

    // MARK: - The open book (mockup §2, verbatim)

    static let openBookSection = "Open book"
    static let openBookTitle = "Everything is readable, always"
    /// Only THE daily Journal and anything Private still ask (VX-163). The
    /// open book reads everything unfenced, so its clients may PROPOSE notes
    /// to books too (`propose_notes_to_book` is a read-rung act — VX-811), and
    /// the line says so.
    static let openBookDetail =
        "clients can also propose notes to books; your daily Journal and anything Private still ask every time"

    // MARK: - Activity (the coarse log's face; R-13n-10's caps)

    static let activitySection = "Activity"
    /// The log is coarse and capped (the newest `mcpActivityCap` rows), so it
    /// must never say "every call" — "the calls clients made recently".
    static let noActivity = "Nothing yet \u{2014} the calls clients made recently are listed here."

    /// One line of the ACTIVITY list: who, what, where — the MCP room's
    /// register, direct. A refused call says WHAT was refused in the act
    /// table's words ("ux-walk was refused reading “a letter”"), never the
    /// tool's raw id.
    static func activityLine(_ line: MCPActivityFace.Line) -> String {
        let target = line.targetTitle.map { "\u{201C}\($0)\u{201D}" }
        if let setup = rebindPhrase(line) { return setup }
        if let ended = connectionEndPhrase(line) { return ended }
        if let show = showOfferPhrase(line, target: target) { return show }
        guard line.allowed else {
            let times = line.count > 1 ? " (\(line.count) times)" : ""
            return "\(line.clientName) was refused "
                + refusedPhrase(line.act, target: target, kind: line.targetKind) + times
        }
        return "\(line.clientName) \(activityPhrase(line.act, count: line.count, target: target, kind: line.targetKind))"
    }

    /// **A setup waiting for her OK, said in words** (VX-258). The wait is
    /// logged as not allowed (it reaches nothing — P-VX258-5), but it is no
    /// refusal of the client, so it reads as the ask it is; her two answers
    /// say what she did. nil for any other act.
    private static func rebindPhrase(_ line: MCPActivityFace.Line) -> String? {
        let times = line.count > 1 ? " (\(line.count) times)" : ""
        switch line.act {
        case MCPSetupKeyRule.awaitingAct:
            return "\(line.clientName) asked to use a setup that wasn't copied for it" + times
        case MCPSetupKeyRule.rebindAllowedAct:
            // The row's target is the key the allowed setup replaced (nil
            // when the name had none bound).
            let replaced = line.targetKind == MCPSetupKeyRule.replacedTargetKind
            return "\(line.clientName) took the new setup you allowed"
                + (replaced ? ", which replaced its earlier one" : "") + times
        case MCPSetupKeyRule.rebindDeclinedAct:
            return "\(line.clientName)\u{2019}s new setup wasn\u{2019}t allowed" + times
        default:
            return nil
        }
    }

    /// **The ask and her take, each its own line** (VX-676): the client's
    /// call that landed as an ask, and HER take of it (her act, so the
    /// line's subject is her). nil for any other act.
    private static func showOfferPhrase(_ line: MCPActivityFace.Line, target: String?) -> String? {
        let times = line.count > 1 ? " (\(line.count) times)" : ""
        switch line.act {
        case MCPShowActivity.offeredAct:
            return "\(line.clientName) asked to show you \(target ?? fallbackNoun(line.targetKind))" + times
        case MCPShowActivity.takenAct:
            guard let target else { return "You opened what \(line.clientName) asked to show you" + times }
            return "You opened \(target), which \(line.clientName) asked to show you" + times
        default:
            return nil
        }
    }

    /// **A connection's end, said with why** (VX-394): the
    /// four ends `MCPConnectionEnd` names — the client's own close, the
    /// library locking or closing, her switch, a message over the cap. Logged
    /// as an event (never a refusal), so it reads as what happened. nil for
    /// any other act.
    private static func connectionEndPhrase(_ line: MCPActivityFace.Line) -> String? {
        guard let end = MCPConnectionEnd(act: line.act) else { return nil }
        let times = line.count > 1 ? " (\(line.count) times)" : ""
        let name = line.clientName
        switch end {
        case .clientClosed: return "\(name) disconnected" + times
        case .libraryClosed: return "\(name) was disconnected when the library locked or closed" + times
        case .serverOff: return "\(name) was disconnected when the MCP server was turned off" + times
        case .overLimit: return "\(name) was disconnected after a message over the size limit" + times
        }
    }

    /// The noun a line falls back on when its target's title did not
    /// resolve: the LOGGED kind's ("making a book in a wing", never "… in a
    /// note").
    private static func fallbackNoun(_ kind: String?) -> String {
        switch kind {
        case "book": "a book"
        case "wing": "a wing"
        // VX-549: a note written into a gathering logs the gathering.
        case "gathering": "a gathering"
        default: "a note"
        }
    }

    /// What a refused call was trying to do, as a gerund. A TWO-SIDED act
    /// (`add_note_to_book`, `file_note_in_chapter`, `move_note_to_wing`) logs
    /// the side that refused — the note, or the book / destination wing — so
    /// the line says that side as itself and leaves the other unnamed, as
    /// the log does.
    private static func refusedPhrase(_ act: String, target: String?, kind: String?) -> String {
        let at = target ?? fallbackNoun(kind)
        switch act {
        case "list_books": return "listing books"
        case "list_notes":
            switch kind {
            case "book": return "listing a book\u{2019}s notes"
            case "wing": return "listing a wing\u{2019}s notes"
            default: return "listing notes"
            }
        case "read_note": return "reading \(at)"
        // VX-817 — the words are the QUESTIONS #266 bundle's.
        case "list_note_lineage": return "reading the lineage of \(at)"
        case "export_note": return "exporting \(at)"
        case "search": return "searching"
        case "show_in_app": return "showing you \(at)"
        case "add_take": return "adding a take to \(at)"
        case "add_comment": return "commenting in \(at)"
        case "save_lens": return "saving a lens on \(at)"
        case "create_note": return "making a note in \(at)"
        case "import_document": return "importing a document into \(at)"
        case "apply_tag": return "tagging \(at)"
        case "create_book": return "making a book in \(at)"
        // VX-769 — a gathering minted in a wing, the wing logged as
        // create_book's is.
        case "create_gathering": return "making a gathering in \(at)"
        case "add_note_to_book": return kind == "book" ? "adding a note to \(at)" : "adding \(at) to a book"
        case "create_section": return "adding a chapter to \(at)"
        case "save_version": return "saving a version of \(at)"
        case "file_note_in_chapter":
            return kind == "book" ? "filing a note in a chapter of \(at)" : "filing \(at) in a chapter"
        case "set_book_rule": return "setting what \(at) collects"
        case "edit_take": return "editing \(at)"
        case "divide_block": return "dividing a block in \(at)"
        case "merge_blocks": return "merging blocks in \(at)"
        case "move_block": return "moving a block in \(at)"
        case "delete_block": return "deleting a block in \(at)"
        case "set_block_name": return "naming a block in \(at)"
        case "put_back": return "putting back a block in \(at)"
        case "set_entry_date": return "setting the date of \(at)"
        case "move_note_to_wing": return kind == "wing" ? "moving a note to \(at)" : "moving \(at) to another wing"
        // VX-765 — Copy to Wing on the wire: TWO-SIDED, the note at read and
        // the destination wing at write new, so the line says the side that
        // refused as itself.
        case "copy_note_to_wing": return kind == "wing" ? "copying a note to \(at)" : "copying \(at) to another wing"
        // The edit rung's deliberate acts: VX-169's commit, VX-174's merge button.
        case "save_commit": return "committing a take in \(at)"
        case "choose_take": return "choosing a take in \(at)"
        case "adopt_lens": return "making a lens of \(at) the note"
        // VX-173's batch doors.
        case "add_takes": return "adding takes to \(at)"
        case "add_comments": return "leaving comments in \(at)"
        // VX-255 — blocks added to a note (the takes batch's family).
        case "insert_blocks": return "adding blocks to \(at)"
        // VX-311's duplicate: a TWO-SIDED act — the note
        // at read, its wing at write new — so the line says the side that
        // refused as itself; the landing may be a BOOK (write new on it),
        // said as itself too (VX-371).
        case "duplicate_note":
            switch kind {
            case "wing": return "duplicating a note in \(at)"
            case "book": return "duplicating a note into \(at)"
            default: return "duplicating \(at)"
            }
        // VX-261: a client reading its OWN recent acts (target-less).
        case "list_my_activity": return "checking its recent activity"
        // VX-392: a client listing the wings shared with it (target-less, like
        // every listing).
        case "list_wings": return "listing its shared wings"
        // VX-188 — a client deleting a comment (its own, at suggest).
        case "delete_comment": return "deleting a comment in \(at)"
        // VX-190 — un-tagging a note at edit.
        case "remove_tag": return "removing a tag from \(at)"
        // VX-812 — one note's tag replaced, an item of `replace_tag`'s sweep
        // (logged per note).
        case "replace_tag": return "replacing a tag on \(at)"
        // VX-187 — two notes linked as versions (the log names one side).
        case "link_versions": return "linking \(at) and another note as versions"
        // VX-943 — its opposite (the log names the note that refused, else
        // the link's first).
        case "unlink_versions": return "removing a version link from \(at)"
        // VX-195's edit parity inside a note.
        case "edit_comment": return "editing a comment in \(at)"
        case "restore_comment": return "restoring a comment in \(at)"
        case "delete_take": return "deleting a take in \(at)"
        case "archive_take": return "archiving a take in \(at)"
        case "unarchive_take": return "unarchiving a take in \(at)"
        case "set_take_label": return "labeling a take in \(at)"
        case "lock_take": return "locking a take in \(at)"
        case "unlock_take": return "unlocking a take in \(at)"
        case "restore_commit": return "restoring a commit in \(at)"
        case "rename_commit": return "renaming a commit in \(at)"
        case "rename_note": return "renaming \(at)"
        case "delete_lens": return "deleting a lens of \(at)"
        // VX-196's edit parity across the library. The book acts log the
        // BOOK; the chapter acts their chapter's book; the two-sided
        // membership acts the side that refused (UXR1-1's rule); the note
        // acts the note.
        case "rename_book": return "renaming \(at)"
        case "finish_book": return "finishing \(at)"
        case "reopen_book": return "reopening \(at)"
        case "archive_book": return "archiving \(at)"
        case "unarchive_book": return "unarchiving \(at)"
        case "delete_book": return "deleting \(at)"
        case "remove_note_from_book":
            return kind == "book" ? "taking a note out of \(at)" : "taking \(at) out of a book"
        case "move_note_in_book":
            return kind == "book" ? "moving a note in \(at)" : "moving \(at) in a book"
        case "rename_chapter": return "renaming a chapter of \(at)"
        case "delete_chapter": return "deleting a chapter of \(at)"
        case "move_chapter": return "moving a chapter of \(at)"
        case "delete_note": return "deleting \(at)"
        case "archive_note": return "archiving \(at)"
        case "unarchive_note": return "unarchiving \(at)"
        // VX-596 — the star on the wire: ONE tool both ways (`starred` true
        // or false) and a coarse log that keeps no direction, so the line says
        // the act without it.
        case "set_starred": return "changing the star on \(at)"
        // VX-813 / VX-807: a book's order; a whole book's move, TWO-SIDED —
        // the book at edit, the destination wing at write new.
        case "set_book_order": return "setting the order of \(at)"
        // VX-1079: a gathering's lanes (logged on the gathering), and a lane
        // move — TWO-SIDED (UXR1-1): the gathering at read, the note at edit
        // — so the line says the side that refused as itself.
        case "set_gathering_lanes": return "setting the lanes of \(at)"
        case "move_note_to_lane":
            return kind == "book" ? "moving a note between the lanes of \(at)" : "moving \(at) to another lane"
        // VX-1050: a tag rename, refused at the WING (its place) or at the
        // tag (logged by its path).
        case "rename_tag": return kind == "wing" ? "renaming a tag in \(at)" : "renaming the tag \(at)"
        // The passage acts, logged on the block or the take, titled by its note.
        case "extract_block": return "extracting a passage in \(at)"
        case "move_span_to_take": return "moving a passage into a new take in \(at)"
        // Takes made blocks — logged on the take (one take) or the block (the
        // fan), titled by its note.
        case "take_to_block":
            return kind == "block" ? "turning a block's takes into blocks in \(at)" : "moving a take into a block in \(at)"
        case "move_book_to_wing": return kind == "wing" ? "moving a book to \(at)" : "moving \(at) to another wing"
        // VX-811: a proposal is TWO-SIDED (UXR1-1) — the note and the book,
        // both at read — so the line says the side that refused as itself.
        case "propose_notes_to_book": return kind == "book" ? "proposing notes to \(at)" : "proposing \(at) to a book"
        // A book's settings and pins: a word target refused on the note or the
        // book it names; a pin TWO-SIDED (UXR1-1), the side that refused said as
        // itself (the log keeps no direction, so neither does the line).
        case "set_word_target":
            return kind == "book" ? "setting the length and extent of \(at)" : "setting the word target of \(at)"
        case "pin_note_in_book":
            return kind == "book" ? "pinning or unpinning a note in \(at)" : "pinning or unpinning \(at) in a book"
        // A book's journal setting (logged on the book) and a gathering's
        // hide-owned setting (logged on the id the client sent — its wing is
        // the decision, never the logged target), neither with a direction.
        case "set_book_journal": return "changing date-stamped entries in \(at)"
        case "set_hide_owned": return "changing whether \(at) shows notes an owned book holds"
        // The Bookcase's furniture: a wing's rename (logged on the wing sent);
        // a book's or gathering's shelf (logged on the reading sent).
        case "rename_wing": return "renaming \(at)"
        case "set_book_shelf": return "changing the shelf of \(at)"
        // The shelf family: a listing and a shelf made, logged on the wing
        // sent; every act on a shelf, on the shelf sent (titled while it
        // resolved).
        case "list_shelves": return "listing a wing\u{2019}s shelves"
        // What waits at a book's Arrivals, logged on the book sent (untitled,
        // as every listing is).
        case "list_arrivals": return "listing a book\u{2019}s Arrivals"
        // The tags the notes in reach wear, logged on the wing sent or on nothing:
        // the same words either way, as every listing is untitled.
        case "list_tags": return "listing the tags on its shared notes"
        case "create_shelf": return "making a shelf in \(at)"
        case "rename_shelf": return "renaming " + shelfWords(target)
        case "set_shelf_glyph": return "setting the glyph of " + shelfWords(target)
        case "move_shelf": return "moving " + shelfWords(target)
        case "delete_shelf": return "deleting " + shelfWords(target)
        // A book's own copy of a note: TWO-SIDED (UXR1-1) — the note and the
        // book, both at edit — so the line says the side that refused as itself.
        case "diverge_note_for_book": return kind == "book" ? "diverging a note for \(at)" : "diverging \(at) for a book"
        // A book's duplicate: TWO-SIDED — the book at read, its wing at write
        // new — so the line says the side that refused as itself.
        case "duplicate_book": return kind == "wing" ? "duplicating a book in \(at)" : "duplicating \(at)"
        // A note put back from the Trash: a refused one logs no title (the
        // note is still in the Trash), so the line says "a note".
        case "restore_note": return "putting back \(at) from the Trash"
        // A book or a gathering put back from the Trash (a refused dead id logs
        // no title, so the line says "a book"); a chapter restored, logged on
        // its book.
        case "restore_book": return "putting back \(at) from the Trash"
        case "restore_chapter": return "restoring a chapter of \(at)"
        // VX-168 — a connection the setup key turned away, said precisely
        // here (the client hears one sentence for all of them).
        case "connect_bare": return "connecting without a setup key"
        case "connect_not_issued": return "connecting with a setup key this library doesn\u{2019}t hold"
        case "connect_another_names_key": return "connecting with another client\u{2019}s setup key"
        case "connect_not_this_names_key": return "connecting with a setup key other than its own"
        // VX-198: the key a newer setup replaced (PROVISIONAL P-VX198-2).
        case "connect_replaced_key": return "connecting with a setup a newer one replaced"
        case "connect_unnamed": return "connecting without a name"
        default: return "using " + spokenAct(act)
        }
    }

    /// A shelf a row names: "the shelf “X”", or "a shelf" when its title
    /// did not resolve.
    private static func shelfWords(_ target: String?) -> String {
        target.map { "the shelf \($0)" } ?? "a shelf"
    }

    /// A tool no row words yet (a future tool), said without its underscores.
    private static func spokenAct(_ act: String) -> String {
        act.replacingOccurrences(of: "_", with: " ")
    }

    private static func activityPhrase(_ act: String, count n: Int, target: String?, kind: String?) -> String {
        let at = target ?? fallbackNoun(kind)
        let times = n > 1 ? " (\(n) times)" : ""
        switch act {
        case "list_books": return "listed books" + times
        case "list_notes":
            switch kind {
            case "book": return "listed a book\u{2019}s notes" + times
            case "wing": return "listed a wing\u{2019}s notes" + times
            default: return "listed its shared notes" + times
            }
        case "read_note": return "read \(at)" + times
        // VX-817 — the words are the QUESTIONS #266 bundle's.
        case "list_note_lineage": return "read the lineage of \(at)" + times
        case "export_note": return "exported \(at)" + times
        case "search": return "searched" + times
        case "add_take": return n == 1 ? "added a take to \(at)" : "added \(n) takes to \(at)"
        case "add_comment": return n == 1 ? "commented in \(at)" : "left \(n) comments in \(at)"
        case "save_lens": return "saved a lens on \(at)" + times
        // A coalesced CREATION run spans different creations (the log's
        // target is the PLACE, its title the newest creation's), so a count
        // never rides one creation's title — the line speaks the count plainly.
        // A creation's title is the CREATION's (the logged kind names its
        // place), so a missing one says the creation plainly.
        case "create_note": return n == 1 ? target.map { "made the note \($0)" } ?? "made a note" : "made \(n) notes"
        case "import_document":
            return n == 1 ? target.map { "imported \($0)" } ?? "imported a document" : "imported \(n) documents"
        case "apply_tag": return "tagged \(at)" + times
        case "create_book": return n == 1 ? target.map { "made the book \($0)" } ?? "made a book" : "made \(n) books"
        // VX-769: create_book's line, in a gathering's words.
        case "create_gathering":
            return n == 1 ? target.map { "made the gathering \($0)" } ?? "made a gathering" : "made \(n) gatherings"
        case "add_note_to_book": return "added \(at) to a book" + times
        case "create_section": return n == 1 ? "added a chapter to \(at)" : "added \(n) chapters to \(at)"
        case "edit_take": return n == 1 ? "edited \(at)" : "made \(n) edits in \(at)"
        case "divide_block": return "divided a block in \(at)" + times
        case "merge_blocks": return "merged blocks in \(at)" + times
        case "move_block": return "moved a block in \(at)" + times
        case "delete_block": return "deleted a block in \(at)" + times
        case "set_block_name": return "named a block in \(at)" + times
        // The wing move (the log's target is the NOTE) and the navigation
        // tool (its target a note, a book or a wing).
        case "move_note_to_wing": return n == 1 ? "moved \(at) to another wing" : "moved \(at) between wings" + times
        // VX-765: logged on the SOURCE note, as the wing move is.
        case "copy_note_to_wing": return "copied \(at) to another wing" + times
        case "show_in_app": return "showed you \(at)" + times
        // Acts worded here rather than falling to the raw "used save_version".
        case "save_version": return n == 1 ? "saved a version of \(at)" : "saved \(n) versions of \(at)"
        case "file_note_in_chapter": return "filed \(at) in a chapter" + times
        case "set_book_rule": return "set what \(at) collects" + times
        case "put_back": return "put back a block in \(at)" + times
        case "set_entry_date": return "set the date of \(at)" + times
        // The deliberate acts.
        case "save_commit": return n == 1 ? "committed a take in \(at)" : "made \(n) commits in \(at)"
        case "choose_take": return n == 1 ? "chose a take in \(at)" : "chose \(n) takes in \(at)"
        case "adopt_lens": return "made a lens of \(at) the note" + times
        // VX-173's batch doors: one log row per CALL (the log is
        // coarse — its row carries no item count; the receipt counts them).
        case "add_takes": return "added takes to \(at)" + times
        case "add_comments": return "left comments in \(at)" + times
        // VX-255: one log row per CALL, the batches' rule (the
        // receipt counts the blocks).
        case "insert_blocks": return "added blocks to \(at)" + times
        // VX-311: logged on the SOURCE note (the copy wears its title); a copy
        // FILED into a book is logged on that BOOK (the row's one target names
        // where it went — VX-371, PROVISIONAL P-U2-2), so the line names the
        // book.
        case "duplicate_note":
            guard kind == "book" else { return "duplicated \(at)" + times }
            return n == 1 ? "duplicated a note into \(at)" : "duplicated \(n) notes into \(at)"
        // VX-261: the client read its own recent acts.
        case "list_my_activity": return "checked its recent activity" + times
        // VX-392.
        case "list_wings": return "listed its shared wings" + times
        case "delete_comment": return n == 1 ? "deleted a comment in \(at)" : "deleted \(n) comments in \(at)"
        case "remove_tag": return "removed a tag from \(at)" + times
        case "replace_tag": return "replaced a tag on \(at)" + times
        case "link_versions": return "linked \(at) and another note as versions" + times
        // VX-943 — logged on the link's first note.
        case "unlink_versions":
            return n == 1 ? "removed a version link from \(at)" : "removed \(n) version links from \(at)"
        // VX-195's edit parity inside a note.
        // A block's LAST take deleted is logged on the BLOCK (R-VX184-1 — the
        // block went), so the line says so.
        case "edit_comment": return n == 1 ? "edited a comment in \(at)" : "edited \(n) comments in \(at)"
        case "restore_comment": return n == 1 ? "restored a comment in \(at)" : "restored \(n) comments in \(at)"
        case "delete_take":
            if kind == "block" { return "deleted a block in \(at) (its last take)" + times }
            return n == 1 ? "deleted a take in \(at)" : "deleted \(n) takes in \(at)"
        case "archive_take": return n == 1 ? "archived a take in \(at)" : "archived \(n) takes in \(at)"
        case "unarchive_take": return n == 1 ? "unarchived a take in \(at)" : "unarchived \(n) takes in \(at)"
        case "set_take_label": return n == 1 ? "labeled a take in \(at)" : "labeled \(n) takes in \(at)"
        case "lock_take": return n == 1 ? "locked a take in \(at)" : "locked \(n) takes in \(at)"
        case "unlock_take": return n == 1 ? "unlocked a take in \(at)" : "unlocked \(n) takes in \(at)"
        case "restore_commit": return n == 1 ? "restored a commit in \(at)" : "restored \(n) commits in \(at)"
        case "rename_commit": return n == 1 ? "renamed a commit in \(at)" : "renamed \(n) commits in \(at)"
        case "rename_note": return "renamed a note to \(at)" + times
        case "delete_lens": return n == 1 ? "deleted a lens of \(at)" : "deleted \(n) lenses of \(at)"
        // VX-196's edit parity across the library. A renamed book is logged
        // under its NEW name; a gathering renamed at edit is logged as one
        // (VX-639).
        case "rename_book":
            return (kind == "gathering" ? "renamed a gathering to \(at)" : "renamed a book to \(at)") + times
        case "finish_book": return "finished \(at)" + times
        case "reopen_book": return "reopened \(at)" + times
        case "archive_book": return "archived \(at)" + times
        case "unarchive_book": return "unarchived \(at)" + times
        case "delete_book": return "deleted \(at)" + times
        case "remove_note_from_book": return "took \(at) out of a book" + times
        case "move_note_in_book": return n == 1 ? "moved a note in \(at)" : "moved \(n) notes in \(at)"
        case "rename_chapter": return n == 1 ? "renamed a chapter of \(at)" : "renamed \(n) chapters of \(at)"
        case "delete_chapter": return n == 1 ? "deleted a chapter of \(at)" : "deleted \(n) chapters of \(at)"
        case "move_chapter": return n == 1 ? "moved a chapter of \(at)" : "moved \(n) chapters of \(at)"
        case "delete_note": return "deleted \(at)" + times
        case "archive_note": return "archived \(at)" + times
        case "unarchive_note": return "unarchived \(at)" + times
        // VX-596 — the star on the wire, either way (the log keeps no
        // direction; the receipt says which).
        case "set_starred": return "changed the star on \(at)" + times
        // VX-1079: lanes set on a gathering; a note moved between lanes
        // (logged on the NOTE).
        case "set_gathering_lanes": return "set the lanes of \(at)" + times
        case "move_note_to_lane": return "moved \(at) to another lane" + times
        // VX-1050: logged on the TAG under its new path, as a renamed book is
        // logged under its new name.
        case "rename_tag": return "renamed a tag to \(at)" + times
        // The passage acts, logged on the block or the take, titled by its note.
        case "extract_block": return n == 1 ? "extracted a passage in \(at)" : "extracted \(n) passages in \(at)"
        case "move_span_to_take":
            return n == 1 ? "moved a passage into a new take in \(at)" : "moved \(n) passages into new takes in \(at)"
        // Takes made blocks — logged on the take (one take) or the block (the
        // fan), titled by its note.
        case "take_to_block":
            if kind == "block" {
                return n == 1 ? "turned a block's takes into blocks in \(at)"
                    : "turned the takes of \(n) blocks into blocks in \(at)"
            }
            return n == 1 ? "moved a take into a block in \(at)" : "moved \(n) takes into blocks in \(at)"
        // VX-813 / VX-807: a book's order; a whole book moved (logged on the
        // BOOK).
        case "set_book_order": return "set the order of \(at)" + times
        case "move_book_to_wing": return n == 1 ? "moved \(at) to another wing" : "moved \(at) between wings" + times
        // VX-811: a landed item is logged on the BOOK, so a call's items
        // coalesce into one line.
        case "propose_notes_to_book": return n == 1 ? "proposed a note to \(at)" : "proposed \(n) notes to \(at)"
        // A book's settings and pins: a word target on the note or the book it
        // names; a pin logged on the BOOK (its order), with no direction.
        case "set_word_target":
            return (kind == "book" ? "set the length and extent of \(at)" : "set the word target of \(at)") + times
        case "pin_note_in_book":
            return n == 1 ? "pinned or unpinned a note in \(at)" : "pinned or unpinned \(n) notes in \(at)"
        // A book's journal setting; a gathering's hide-owned setting (logged
        // on the gathering).
        case "set_book_journal": return "changed date-stamped entries in \(at)" + times
        case "set_hide_owned": return "changed whether \(at) shows notes an owned book holds" + times
        // The Bookcase's furniture: a renamed wing is logged under its NEW
        // name, as a renamed book is.
        case "rename_wing": return "renamed a wing to \(at)" + times
        // A book's or gathering's shelf, with no direction (the receipt says
        // which shelf).
        case "set_book_shelf": return "changed the shelf of \(at)" + times
        // The shelf family. A listing on the wing; a shelf made logged on its
        // wing under the shelf's name (a run of makes counted plainly, as a
        // book's are); a renamed shelf under its NEW name; the rest on the
        // shelf.
        case "list_shelves": return "listed a wing\u{2019}s shelves" + times
        case "list_arrivals": return "listed a book\u{2019}s Arrivals" + times
        case "list_tags": return "listed the tags on its shared notes" + times
        case "create_shelf":
            return n == 1 ? target.map { "made the shelf \($0)" } ?? "made a shelf" : "made \(n) shelves"
        case "rename_shelf": return (target.map { "renamed a shelf to \($0)" } ?? "renamed a shelf") + times
        case "set_shelf_glyph": return "changed the glyph of " + shelfWords(target) + times
        case "move_shelf": return "moved " + shelfWords(target) + times
        case "delete_shelf": return "deleted " + shelfWords(target) + times
        // A book's own copy of a note, logged on the BOOK (where the act
        // happened), so a run of them in one book reads as one line.
        case "diverge_note_for_book": return n == 1 ? "diverged a note for \(at)" : "diverged \(n) notes for \(at)"
        // A book's duplicate, logged on the SOURCE book (the id the client
        // sent); with copies, her own line beside it names the new book and
        // how many of the source's notes the client could not copy.
        case "duplicate_book": return "duplicated \(at)" + times
        // A note put back from the Trash, logged on the note.
        case "restore_note": return "put back \(at) from the Trash" + times
        // A book or a gathering put back, logged on it; a chapter restored,
        // logged on its book.
        case "restore_book": return "put back \(at) from the Trash" + times
        case "restore_chapter":
            return n == 1 ? "restored a chapter of \(at)" : "restored \(n) chapters of \(at)"
        case _ where MCPDuplicateBookActivity.leftOut(inAct: act) != nil:
            return "filled \(at) with copies of the notes"
                + MCPReceiptCopy.leftOutWords(MCPDuplicateBookActivity.leftOut(inAct: act) ?? 0, form: .activity) + times
        // VX-168: a known name's first setup key, bound as it connected.
        case "connect_bound": return "connected with a new setup, now bound to its name" + times
        // VX-198 (R-VX184-5): the newest copied setup took the name.
        case "connect_rebound": return "connected with a newer setup, which replaced its earlier one" + times
        default: return "used " + spokenAct(act) + times
        }
    }

    // MARK: - Connect a client (R-13nb-5 — "Copy setup command")

    // O-4 SETUP COPY BEGIN — the provider setup: the setup menu's own words,
    // the one place outside `MCPSetupClient` a provider is named
    // (`MCPProviderNeutralityTests` reads this fence).
    static let connectSection = "Connect a client"
    /// Must say the command replaces an earlier setup (VX-168 — re-running
    /// the setup is all it takes).
    static let connectSentence =
        "Claude Code registers Variorum with one command. Copy it, run it in a terminal, then "
        + "start a new Claude Code session \u{2014} it adds Variorum for every folder (user scope), "
        + "replacing an earlier Variorum setup there."
    /// The name the client registers the server under: the Debug build's is
    /// its own, so a dev setup never replaces the real one in Claude Code's
    /// config (the A4 fence, extended to the client's registration).
    static func serverName(isDebugBuild: Bool) -> String {
        isDebugBuild ? "variorum-dev" : "variorum"
    }

    /// The command (R-13nb-5): user scope (the CLI's default `local` would
    /// register only the folder she ran it in), the shim's absolute path
    /// quoted for a POSIX shell. It carries the copy's fresh setup KEY as the
    /// shim's environment (`-e` after the name — the flag is variadic; the
    /// CLI's own example), and it REPLACES any earlier user-scope registration
    /// first — `claude mcp add` refuses a name that exists ("already exists
    /// in user config"), and re-running the setup must be all it takes.
    static func setupCommand(shimPath: String, isDebugBuild: Bool, key: String = shownKey) -> String {
        let name = serverName(isDebugBuild: isDebugBuild)
        return "claude mcp remove -s user \(name) >/dev/null 2>&1; claude mcp add -s user \(name) "
            + "-e \(MCPPreamble.environmentVariable)=\(key) -- \(shellQuoted(shimPath))"
    }

    static func shellQuoted(_ path: String) -> String {
        var escaped = ""
        for character in path {
            if "\"\\$`".contains(character) { escaped.append("\\") }
            escaped.append(character)
        }
        return "\"\(escaped)\""
    }

    // MARK: - The setup menu (VX-274: Claude Code · Codex · a generic path/JSON shape)

    /// **The one direct line** (VX-274): the door is a standard MCP stdio
    /// server at one binary path — above the menu, with the path itself
    /// under it. Direct and technical (R-13n-5); no "AI".
    static let stdioLine =
        "Variorum's door is a standard MCP server that speaks over stdio: one program, at this path "
        + "inside the app."

    /// The Codex setup (`codex mcp add <name> -- <command>`, which writes the
    /// user-global `~/.codex/config.toml`): the same name rule and the same
    /// shell quoting as Claude Code's; `--env KEY=VALUE` before the `--`
    /// (repeatable, no short form).
    static func codexCommand(shimPath: String, isDebugBuild: Bool, key: String = shownKey) -> String {
        "codex mcp add \(serverName(isDebugBuild: isDebugBuild)) --env \(MCPPreamble.environmentVariable)=\(key) "
            + "-- \(shellQuoted(shimPath))"
    }

    /// **The generic stanza** — the `mcpServers` JSON shape most MCP clients
    /// read (modelcontextprotocol.io's local-server page; Cursor's
    /// `mcp.json`): the absolute path as `command`, no arguments. Written by
    /// hand so it reads as the docs print it (two-space indent, `"key": value`)
    /// and the path is never slash-escaped; `jsonQuoted` makes any path legal
    /// JSON (pinned by parsing it back).
    /// VX-168: the key rides as the stanza's `env` (the sibling of `command`
    /// and `args` in the shape modelcontextprotocol.io and Cursor document).
    static func setupJSON(shimPath: String, isDebugBuild: Bool, key: String = shownKey) -> String {
        let name = jsonQuoted(serverName(isDebugBuild: isDebugBuild))
        return """
            {
              "mcpServers": {
                \(name): {
                  "command": \(jsonQuoted(shimPath)),
                  "args": [],
                  "env": {
                    \(jsonQuoted(MCPPreamble.environmentVariable)): \(jsonQuoted(key))
                  }
                }
              }
            }
            """
    }

    /// A JSON string literal (RFC 8259 §7): the quote, the backslash and the
    /// control characters escaped; everything else as written.
    static func jsonQuoted(_ text: String) -> String {
        var escaped = "\""
        for scalar in text.unicodeScalars {
            switch scalar {
            case "\"": escaped += "\\\""
            case "\\": escaped += "\\\\"
            case "\n": escaped += "\\n"
            case "\r": escaped += "\\r"
            case "\t": escaped += "\\t"
            case _ where scalar.value < 0x20:
                escaped += String(format: "\\u%04x", scalar.value)
            default: escaped.unicodeScalars.append(scalar)
            }
        }
        return escaped + "\""
    }

    // O-4 SETUP COPY END

    // MARK: - The "all N" road (R-13n-10)

    static func allRoad(_ count: Int) -> String { "all \(count) \u{203A}" }
    static let doneButton = "Done"

    // MARK: - The grant sheet (mockup §3; A-9)

    static func sheetTitle(_ client: String) -> String { "Grant access \u{2014} \(client)" }
    /// The sheet opened from a place, its client chosen in WHO.
    static let sheetTitleChoosing = "Grant access"
    /// The one title rule — a client named or chosen, and Change… (VX-270 —
    /// the sheet replaces what it was opened on) says so.
    static func sheetTitle(client: String?, changing: Bool) -> String {
        guard changing else { return client.map(sheetTitle) ?? sheetTitleChoosing }
        return client.map { "Change access \u{2014} \($0)" } ?? "Change access"
    }

    /// Change…'s one line under the title: the confirm REPLACES what the
    /// sheet was opened on. The sheet says it NAMED where it can (below);
    /// this plain sentence is for a sheet whose place has no name to hand.
    static let replacesLine = "Confirming replaces the grant you opened this from."

    /// **The replace, named before she confirms** (VX-516) — whose grant, on
    /// which place, at what rung and for how long (the receipt's own shape):
    /// "Confirming replaces claude-code's grant on the PlanetLillian wing —
    /// read and suggest, always." It shows only while the place picked IS the
    /// place the sheet was opened on; another place picked is a new grant and
    /// the line goes. `place` is already said ("“parser notes”", "3 notes",
    /// "the Home wing").
    static func replacesLine(
        client: String, place: String, rung: MCPGrantRule.Rung, duration: MCPGrantRule.Duration
    ) -> String {
        "Confirming replaces \(client)\u{2019}s grant on \(place) \u{2014} \(MCPRungWords.reach(rung)), "
            + "\(durationWord(duration))."
    }

    // MARK: - The pane's adding doors (VX-515; MB-2)

    /// A client row's door (`.mcpChangeClientAccess`) — it ADDS a grant (the
    /// sheet with the client, nothing else pre-filled, nothing replaced); it
    /// read "Change…", which said the opposite of what it did.
    static let sharePlaceVerb = "Share a place\u{2026}"
    /// Shared with AI's own door (`.mcpShareAnotherPlace`) — her candidate's
    /// words ("Share another place…"), drawn while the tab lists a grant.
    static let shareAnotherPlaceVerb = "Share another place\u{2026}"

    // MARK: - A library's own clients (VX-512; MB-3)

    /// The pane's line while the library has no client at all (none waiting,
    /// approved or denied): the clients and their grants are this library's
    /// LOCAL-ONLY rows (§7's grants family — never synced, never carried into
    /// another library), so a library started fresh, or filled by sync, has
    /// none — and nothing said so (her Air: "Failed to connect to Variorum
    /// -32000. re-set up? unexpected or normal?"). One line; the whole text
    /// behind its (i). No "AI" (VX-272), no shouted word.
    static let libraryClientsSummary =
        "Clients belong to the library they were set up in \u{2014} run each one\u{2019}s setup here."
    static let libraryClientsDetail =
        "MCP clients, their approvals and everything shared with them are kept in the library they were "
        + "set up in, on this Mac. They are never synced and never carried into another library, so a "
        + "library you start fresh, or fill from your account by sync, begins with the server off and no "
        + "clients. Turn the server on above, then run each client\u{2019}s setup again from Connect."

    // MARK: - Several notes (the Library's "Share N notes…"; mockup §2)

    static func theseNotes(_ count: Int) -> String {
        count == 1 ? "This note" : "These \(count) notes"
    }
    /// The pick, named — at most three, then "and N more".
    static func notesList(_ titles: [String]) -> String {
        let named = titles.prefix(3).joined(separator: " \u{00B7} ")
        return titles.count > 3 ? "\(named) and \(titles.count - 3) more" : named
    }
    /// **Why "always" is not offered** when ANY picked note is fenced (mockup
    /// §2, verbatim shape: "Always isn't offered: 1 of these notes is a daily
    /// Journal entry, which is only ever shared one ask at a time.").
    static func alwaysWithheldAmong(_ fences: [MCPGrantRule.Fence]) -> String {
        let count = fences.count
        let journal = fences.allSatisfy { $0 == .journal }
        let privateOnly = fences.allSatisfy { $0 == .privateMark }
        let what: String = switch (count == 1, journal, privateOnly) {
        case (true, true, _): "is a daily Journal entry"
        case (true, _, true): "is marked Private"
        case (false, true, _): "are daily Journal entries"
        case (false, _, true): "are marked Private"
        default: "are Private or daily Journal entries"
        }
        return "Always isn't offered: \(count) of these notes \(what), which "
            + (count == 1 ? "is" : "are") + " only ever shared one ask at a time."
    }
    /// The confirm for several notes: "Grant read on 3 notes while connected"
    /// (mockup §2) — no quotes (the count is not a name), no clause (notes,
    /// not a place that grows).
    static func confirmPartsForNotes(
        verb: String, rung: MCPGrantRule.Rung, count: Int, duration: MCPGrantRule.Duration
    ) -> (lead: String, place: String, tail: String) {
        ("\(verb) \(rungName(rung).lowercased()) on ", count == 1 ? "1 note" : "\(count) notes",
         " \(durationWord(duration))")
    }
    // MARK: - The approval road: APPROVE ALONE, GRANT SEPARATE

    /// The approval sheet's title — the request row's Approve… (or a denied
    /// client's).
    static func approvalTitle(_ client: String) -> String { "Approve \(client)" }
    /// Its lead: approving admits with zero reach; a grant is its own act.
    static let approvalLead =
        "Approving lets it connect, and it reaches nothing yet. You can grant it a place below, or "
        // VX-515: the row's door is named for what it does now.
        + "later with \(sharePlaceVerb) on its row."
    /// WHERE's first answer on the approval road — and the one it starts on.
    static let nothingYet = "Nothing yet"
    /// The line under WHERE when nothing is picked — honest about the open
    /// book (lesson 3: it lets every approved client read everything).
    static func approveAloneDetail(openBook: Bool) -> String {
        openBook
            ? "The open book is on, so once approved it can read everything except what always asks."
            : "Approved, it reaches nothing until you grant it something."
    }
    /// The confirm with nothing picked: the approval alone.
    static func approveAlone(_ client: String) -> String { "Approve \(client)" }
    /// The confirm's verb when a grant rides the approval ("Approve and grant
    /// read in “X” once").
    static let approveAndGrantVerb = "Approve and grant"

    static let sheetLead =
        "The client sees what you grant and nothing else. Refusals speak to it exactly as they "
        + "speak to you."
    static let whereSection = "Where"
    static let howMuchSection = "How much"
    static let howLongSection = "How long"
    /// WHO (mockup §1/§2): shown whenever the sheet's opener did not name a
    /// client.
    static let whoSection = "Who"
    static let noApprovedClient =
        "No client is approved yet \u{2014} approve a connection request first."
    static let aNote = "A note"
    static let aBook = "A book"
    static func aBookDetail(_ name: String?) -> String {
        name.map { "\u{201C}\($0)\u{201D} \u{2014} its notes, takes and tags" } ?? "choose a book"
    }
    static let thisWing = "A wing"
    /// A gathering as a grant place (VX-549). Its detail
    /// says the feature in one line: reach follows her tags.
    static let aGathering = "A gathering"
    static func aGatheringDetail(_ name: String?) -> String {
        name.map { "\u{201C}\($0)\u{201D} \u{2014} the notes its rule gathers now, as your tags change" }
            ?? "choose a gathering"
    }
    static let gatheringPrompt = "Find a gathering"
    static let chooseGathering = "Choose a gathering"
    static let noGatherings = "No gathering can be shared yet."
    static let allGatherings = "All gatherings"
    /// **The heads-up under HOW MUCH on a star-rule gathering** (VX-596):
    /// every rung is offered; at write new or edit the line says what such a
    /// grant does with her stars — a note a client writes here is born
    /// starred, as one she makes there is (`MCPGrantPicker.starHeadsUp`).
    /// Must never say a client cannot write new or edit here (the star is on
    /// the wire).
    static let starHeadsUp = "Its rule needs a star, so a new note a client writes here is starred."
    /// An archived gathering assembles nothing until it is unarchived.
    static let archivedGatheringNote =
        "This gathering is archived, so it gathers nothing until you unarchive it."
    /// A journal-style book is in the wing like any book; only the daily
    /// Journal and anything Private ask (VX-163).
    static func wingDetail(_ name: String) -> String {
        "everything in \(name) except your daily Journal and anything Private, which always ask"
    }
    /// Change… on a grant whose book is fenced since: the book is not
    /// offered (no grant reaches it now).
    static let prefilledBookNotOffered =
        "That book is your daily Journal or marked Private now, so no grant reaches it \u{2014} "
        + "choose another book, or Revoke the grant."
    static let noBooks =
        "No book can be shared yet (your daily Journal and Private books are shared one ask at a time)."

    // MARK: - The pickers (VX-156; mockup §1)

    static let bookPrompt = "Find a book"
    static let notePrompt = "Find a note"
    static let wingPrompt = "Find a wing"
    static let clientPrompt = "Find a client"
    static let chooseBook = "Choose a book"
    static let chooseNote = "Choose a note"
    static let chooseClient = "Choose a client"
    static let noNotes = "No notes in this wing yet."
    /// The picker's foot line (mockup §1, verbatim): why some books are
    /// never in the list.
    static let fencedBooksNote =
        "Your daily Journal and Private books aren't listed \u{2014} they're shared one ask at a time."
    /// The sections: by shelf, starred, and recently edited.
    static let recentlyEdited = "Recently edited"
    static let starred = "Starred"
    static let unshelved = "Unshelved"
    /// The a–z layout's one list, with a header of its own (without one it
    /// reads as Starred's continuation).
    static let allBooks = "All books"
    /// A shelf section in a wing other than Home names its wing first.
    static func shelfSection(_ shelf: String, glyph: String?, wing: String?) -> String {
        let name = [glyph, shelf].compactMap { $0 }.joined(separator: " ")
        return wing.map { "\($0) \u{00B7} \(name)" } ?? name
    }
    static func unshelvedSection(wing: String?) -> String {
        wing.map { "\($0) \u{00B7} unshelved" } ?? unshelved
    }
    /// The picker's two layouts (PROVISIONAL P-13nc-U2-3).
    static let byShelf = "by shelf"
    static let alphabetical = "a\u{2013}z"
    /// A note row's fence word (the mockup §1 note leg's "daily Journal entry").
    static func noteFenceWord(_ fence: MCPGrantRule.Fence) -> String {
        switch fence {
        case .journal: "daily Journal entry"
        case .privateMark: "Private"
        }
    }
    /// The note leg's wing row, when the library has more than one wing.
    static let noteWingLabel = "Notes in"
    static func aNoteDetail(_ title: String?) -> String {
        title.map { "\u{201C}\($0)\u{201D} \u{2014} its takes, comments and tags" } ?? "choose a note"
    }
    /// **Why "always" is not offered** (mockup §1's note leg, verbatim shape):
    /// a fenced note is only ever shared one ask at a time.
    /// When the note's Private mark comes through Private BOOKS
    /// (`throughBooks` — the lock popover's own read, display-only; empty
    /// when the note wears its own mark), the why names the book and says
    /// where the mark is changed (its Book Settings).
    static func alwaysWithheld(
        _ title: String, _ fence: MCPGrantRule.Fence, throughBooks: [String] = []
    ) -> String {
        switch fence {
        case .journal:
            return "\u{201C}\(title)\u{201D} is a daily Journal entry \u{2014} it's only ever shared one ask at "
                + "a time, so always isn't offered."
        case .privateMark where !throughBooks.isEmpty:
            let quoted = throughBooks.prefix(2).map { "\u{201C}\($0)\u{201D}" }
            let names = throughBooks.count > 2
                ? quoted.joined(separator: ", ") + " and \(throughBooks.count - 2) more"
                : quoted.joined(separator: " and ")
            let are = throughBooks.count == 1 ? "is" : "are"
            return "\u{201C}\(title)\u{201D} is in \(names), which \(are) marked Private \u{2014} it's only "
                + "ever shared one ask at a time, so always isn't offered. "
                + (throughBooks.count == 1 ? "The book's" : "A book's") + " mark is changed in its Book Settings."
        case .privateMark:
            return "\u{201C}\(title)\u{201D} is marked Private \u{2014} it's only ever shared one ask at a "
                + "time, so always isn't offered."
        }
    }
    /// HOW MUCH — the rungs the server serves, each with the mockup §3
    /// sentence; a rung it couldn't serve is never offered (P-2).
    static let offeredRungs: [MCPGrantRule.Rung] = [.read, .suggest, .writeNew, .edit]

    static func rungName(_ rung: MCPGrantRule.Rung) -> String {
        switch rung {
        case .read: "Read"
        case .suggest: "Suggest"
        case .writeNew: "Write new"
        case .edit: "Edit"
        }
    }

    /// The mockup §3 sentences, said for the SCOPE a grant names (nil and a
    /// wing: the mockup's words): a book grant can never build a book
    /// (`create_book` is wing-only) and a note grant makes no new notes, so
    /// those claims are left out where they could never be true (the truth
    /// pin reads `MCPToolFacts`).
    ///
    /// EDIT must never say "a commit before and after every change": the
    /// rung also deletes notes, books, chapters, takes and blocks, archives
    /// and finishes books, rewrites her comments and renames — and only a
    /// take's rewrite (`edit_take`, `restore_commit`) keeps commits around
    /// the change (its "before" skipped when the take's latest commit already
    /// holds those words, so the words are still kept). The clause names no
    /// act a NOTE grant can't do ("what you shared" holds at every scope). It
    /// is also the ask sheet's lead for an edit ask (`MCPAskCopy.lead`).
    static func rungDetail(_ rung: MCPGrantRule.Rung, scope: MCPGrantRule.ScopeKind? = nil) -> String {
        switch rung {
        // READ also PROPOSES notes to a book's Arrivals
        // (`propose_notes_to_book`, scopes book · wing — the truth pin reads
        // `MCPToolFacts`), so a note or a gathering grant, which can never
        // reach a book, keeps the old words (VX-811).
        case .read:
            switch scope {
            case .note?, .gathering?: "it can read and search what you shared"
            case .book?, .wing?, nil: "it can read and search what you shared, and propose notes to books"
            }
        case .suggest:
            "it can add new takes and comments beside your text, and save a lens of its takes "
                + "\u{2014} it cannot touch a word you wrote"
        case .writeNew:
            switch scope {
            case .note?: "it can also apply tags and save versions of it"
            case .book?: "it can also make new notes and chapters in it and apply tags"
            // create_note and apply_tag act under a gathering grant
            // (`MCPToolFacts` — the truth pin reads it), and a rule only a star
            // satisfies takes the note STARRED, so the sentence — the sheet's
            // HOW MUCH line and the ask's lead, one function — says so
            // (VX-549, VX-596).
            case .gathering?:
                "it can also make new notes in it, wearing the tags its rule needs (starred, if it needs a star), "
                    + "and apply tags"
            case .wing?, nil: "it can also make new notes, apply tags and build books"
            }
        case .edit:
            "it can also change, archive and delete what you shared, your own words included \u{2014} "
                + "when it rewrites a take, the take's words before and after are kept as commits, so you "
                + "can always compare and come back"
        }
    }

    static let readRung = "Read"
    static let readRungDetail = rungDetail(.read)
    static let cancel = "Cancel"
    /// Why the bounded duration is missing (the client is not connected now).
    static let whileConnectedNote =
        "\u{201C}Until it disconnects\u{201D} is offered while this client is connected."

    /// "Grant suggest in “the lightning thief” while connected" (mockup §3),
    /// with the clause that says membership is LIVE on EVERY book grant
    /// (VX-269 — notes added later become visible) and its parallel on a wing
    /// grant (P-13nc-3), kept on every duration (a once or until-disconnects
    /// grant's reach grows the same way while it lives). A note grant names
    /// one note — no clause. The `scope` is required so no grant door can
    /// forget it. A button label, so no closing period (PROVISIONAL
    /// P-13nc-U1-1).
    static func confirm(
        verb: String, rung: MCPGrantRule.Rung = .read, scope: MCPGrantRule.ScopeKind, place: String,
        distinguisher: String? = nil, duration: MCPGrantRule.Duration
    ) -> String {
        let parts = confirmParts(
            verb: verb, rung: rung, scope: scope, place: place, distinguisher: distinguisher,
            duration: duration)
        return parts.lead + parts.place + parts.tail
    }

    /// The confirm in its three parts, so the sheet can let ONLY the place
    /// compress: a voiced button is one line and tail-truncates, which in
    /// Terminal's mono would cut the live-reach clause off — the very words
    /// it exists for. The verb, rung, duration and clause never truncate; the
    /// place, shown whole in WHERE just above, takes what room is left.
    ///
    /// The place wears its DISTINGUISHER after its closing quote
    /// (`PlaceLabels` — "“the adventures of sherlock holmes” (made Oct 9)"),
    /// in the tail, so it never compresses away — it is the very fact that
    /// names the right book; and a NOTE grant reads "on" ("Grant read on
    /// “morning pages — oct 9” once").
    static func confirmParts(
        verb: String, rung: MCPGrantRule.Rung = .read, scope: MCPGrantRule.ScopeKind, place: String,
        distinguisher: String? = nil, duration: MCPGrantRule.Duration
    ) -> (lead: String, place: String, tail: String) {
        let preposition = scope == .note ? "on" : "in"
        let distinct = distinguisher.map { $0.isEmpty ? "" : " (\($0))" } ?? ""
        return ("\(verb) \(rungName(rung).lowercased()) \(preposition) \u{201C}", place,
                "\u{201D}\(distinct) \(durationWord(duration))" + liveReachClause(scope))
    }

    /// The confirm's TWO-LINE form: when one line cannot hold the whole
    /// sentence (in Terminal's mono even an example with a day
    /// distinguisher is 554 pt against 489 pt of room), the label takes two
    /// lines, and a place longer than this many characters is middle-
    /// shortened so the verb, rung, distinguisher, duration and clause always
    /// read whole. The place shows whole in WHERE just above.
    static let confirmPlaceLimit = 40

    static func shortPlace(_ place: String) -> String {
        guard place.count > confirmPlaceLimit else { return place }
        let keep = confirmPlaceLimit - 1
        let head = place.prefix((keep + 1) / 2)
        let tail = place.suffix(keep / 2)
        return "\(head)\u{2026}\(tail)"
    }

    /// VX-269's clause (book) and D-3's twin (wing), with its leading comma.
    static func liveReachClause(_ scope: MCPGrantRule.ScopeKind) -> String {
        switch scope {
        case .book: ", including to future entries"
        case .wing: ", including notes added later"
        // VX-549: a gathering's reach is its rule's, live.
        case .gathering: ", including notes its rule gathers later"
        case .note: ""
        }
    }

    // MARK: - Refusals in the pane (the operations layer's own errors)

    static func refusal(_ error: Error) -> String {
        switch error as? OperationError {
        case .mcpClientNotApproved?: "Approve the client before granting it access."
        case .mcpGrantScopeFenced?:
            // VX-163 (mockup §8's words).
            "Your daily Journal and Private notes are shared one ask at a time, never by a standing grant."
        case .mcpGrantScopeNotFound?: "That place no longer exists."
        case .mcpClientNotFound?: "That client no longer exists."
        case .mcpGrantNotFound?: "That grant no longer exists."
        // VX-258: Allow / Don't allow on a setup no longer waiting — answered
        // elsewhere, its client denied, a library adopted.
        case .mcpRebindRequestNotFound?: "That setup isn't waiting any more."
        default: "Couldn't do that: \(error)"
        }
    }
}

/// **THE SETUP MENU's clients** (VX-274 — Claude Code · Codex · a generic
/// path/JSON shape). ONE table: the menu's order, each client's label, its
/// text (the command or the stanza), the sentence that says how to use it,
/// and the receipt its copy speaks. The ONE declared act
/// (`.mcpCopySetupCommand`, R-13nb-5) copies whichever is chosen — choosing
/// is the pane's view state, never a second act.
nonisolated enum MCPSetupClient: String, CaseIterable, Identifiable, Sendable {
    // O-4 SETUP COPY BEGIN — the setup menu's clients, named (her exclusion).
    case claudeCode, codex, anyClient

    var id: String { rawValue }

    var label: String {
        switch self {
        case .claudeCode: "Claude Code"
        case .codex: "Codex"
        case .anyClient: "Any MCP client"
        }
    }

    /// **The name this tab's client declares in its `initialize`**
    /// (`clientInfo.name`, VX-258). A copy from this tab mints a key CARRYING
    /// it (`MCPDoor.copySetupCommand` → `mintMCPSetupKey(copiedFor:)`), so the
    /// client's OWN setup, run again, takes its name with zero clicks; "Any
    /// MCP client" names nobody, and its copy takes a name she approved only
    /// by her OK (Waiting). Both names were seen live, each in the installed
    /// client's own `initialize`. A client whose real name differs connects as a
    /// request (an unknown name) or waits for her OK (a known one) — never
    /// refused.
    var expectedName: String? {
        switch self {
        case .claudeCode: "claude-code"
        case .codex: "codex-mcp-client"
        case .anyClient: nil
        }
    }

    /// What the chosen client's copy puts on the clipboard (and the pane
    /// shows verbatim): Claude Code's command unchanged, Codex's command, or
    /// the generic `mcpServers` stanza. Debug keeps `variorum-dev`
    /// (P-13nb-U1-10) in all three.
    /// `key` is the copy's fresh setup key; the pane SHOWS the text with
    /// `MCPPaneCopy.shownKey` in its place (a key is minted only by the copy
    /// act, and never shown — the clipboard is its one road out).
    func text(shimPath: String, isDebugBuild: Bool, key: String = MCPPaneCopy.shownKey) -> String {
        switch self {
        case .claudeCode: MCPPaneCopy.setupCommand(shimPath: shimPath, isDebugBuild: isDebugBuild, key: key)
        case .codex: MCPPaneCopy.codexCommand(shimPath: shimPath, isDebugBuild: isDebugBuild, key: key)
        case .anyClient: MCPPaneCopy.setupJSON(shimPath: shimPath, isDebugBuild: isDebugBuild, key: key)
        }
    }

    /// How to use it — one sentence each.
    var sentence: String {
        switch self {
        case .claudeCode: MCPPaneCopy.connectSentence
        case .codex:
            "Codex registers Variorum with one command. Copy it, run it in a terminal, then start a new "
                + "Codex session \u{2014} it adds Variorum for every folder (in ~/.codex/config.toml)."
        // A client given only the path would run the shim with no key —
        // refused — so the sentence names the variable it also needs. The path
        // sits BELOW the code block (the setup comes first — R-VX184-6).
        case .anyClient:
            "Most MCP clients read their servers from an \u{201C}mcpServers\u{201D} list in JSON. Paste "
                + "this into your client's MCP settings and restart it \u{2014} or give a client that "
                + "asks for a command the path below, with the environment variable this sets."
        }
    }

    /// The sentence above cut to ONE line under the code block, the whole
    /// sentence behind its (i) (R-VX184-6).
    var summary: String {
        switch self {
        case .claudeCode: "Run it in a terminal, then start a new Claude Code session."
        case .codex: "Run it in a terminal, then start a new Codex session."
        case .anyClient: "Paste it into your client's MCP settings, then restart the client."
        }
    }

    /// The copy's receipt: the client's one-line next step (`summary`) with
    /// "Copied." in front — one sentence, one constant.
    var copiedReceipt: String { "Copied. " + summary }
    // O-4 SETUP COPY END
}

/// **THE JUST-IN-TIME ASK's words** (mockup §4). The MCP room's register
/// (direct and technical — R-13n-5; P-13n-1's boundary keeps the grant and
/// ask sheets inside it); sentence case.
nonisolated enum MCPAskCopy {
    /// "claude-code asks to read “morning pages — oct 9”". A book (or wing)
    /// that shares its name with another offered place wears its
    /// distinguisher (`PlaceLabels`, the one rule — "claude-code asks to
    /// suggest in “the adventures of sherlock holmes” (made 11 Oct)").
    static func title(_ ask: MCPAsk, distinguisher: String? = nil) -> String {
        let verb: String = switch ask.rung {
        case .read: "read"
        case .suggest: "suggest in"
        case .writeNew: "write new in"
        case .edit: "edit in"
        }
        let distinct = distinguisher.map { $0.isEmpty ? "" : " (\($0))" } ?? ""
        let target = ask.scopeKind == .wing
            ? "the \(ask.title) wing\(distinct)" : "\u{201C}\(ask.title)\u{201D}\(distinct)"
        return "\(ask.clientName) asks to \(verb) \(target)"
    }

    /// **The pending-ask glyph's hover where it sits ON the target**
    /// (mockup §4's "claude-code asks to suggest here"): the place is the row
    /// it is on, so the sentence says "here".
    static func here(_ ask: MCPAsk) -> String {
        let verb: String = switch ask.rung {
        case .read: "read"
        case .suggest: "suggest"
        case .writeNew: "write new"
        case .edit: "edit"
        }
        return "\(ask.clientName) asks to \(verb) here"
    }

    /// **The live reach on the ask road** (VX-269): every book grant says
    /// its live reach, and an answer here MINTS one — the clause under a BOOK
    /// ask, its twin under a WING ask, nothing for a note (one note). Every
    /// duration carries it (P-13nc-3) — so one line above the buttons, never
    /// a word per button. It names the answers that DO grant ("Allowing") —
    /// never "any answer", which Don't allow is not. PROVISIONAL wording
    /// (P-13nc-U2-4).
    static func reachLine(_ ask: MCPAsk, distinguisher: String? = nil) -> String? {
        switch ask.scopeKind {
        case .note: nil
        case .book:
            // A book a fence covers NOW takes no grant at all — the lead says
            // why, and nothing here can grant it.
            ask.fence != nil ? nil
                : "Allowing grants it in \(PlaceLabels.quoted(ask.title, distinguisher: distinguisher)), "
                    + "including to future entries."
        case .wing: "Allowing grants it in the \(ask.title) wing, including notes added later."
        // VX-549: a gathering's live reach.
        case .gathering:
            ask.fence != nil ? nil
                : "Allowing grants it in \(PlaceLabels.quoted(ask.title, distinguisher: distinguisher)), "
                    + "including notes its rule gathers later."
        }
    }

    /// The sentence under it: the fence's reason (THE daily Journal's, or
    /// the Private twin — VX-163), else what the rung would let it do.
    ///
    /// A BOOK ask arrives only on an unfenced book (a fenced book never raises
    /// one), so a book that wears a fence when she opens the ask was fenced
    /// SINCE — read on current facts, it says so honestly: no grant can reach
    /// it, and Don't allow lets the ask go.
    static func lead(_ ask: MCPAsk) -> String {
        switch (ask.scopeKind, ask.fence) {
        case (.book, .journal?):
            "This book is your daily Journal now, which no grant reaches \u{2014} its entries are shared "
                + "one ask at a time. \(dontAllow) lets this ask go."
        case (.book, .privateMark?):
            "This book is marked Private now, which no grant reaches \u{2014} its notes are shared "
                + "one ask at a time. \(dontAllow) lets this ask go."
        // VX-549: a gathering fenced since (a stale row — no op fences one)
        // takes no grant at all. It names WHICH fence, as the book's arms do
        // (`askStanding` re-reads a stale 'daily' marker as `.journal`) — the
        // book's words, without the book's members clause (a gathering's
        // notes are not fenced by its row; its grant reaches none).
        case (.gathering, .journal?):
            "This gathering is your daily Journal now, which no grant reaches. \(dontAllow) lets this ask go."
        case (.gathering, .privateMark?):
            "This gathering is marked Private now, which no grant reaches. \(dontAllow) lets this ask go."
        case (_, .journal?): "A daily Journal entry. Your daily Journal is only ever shared one ask at a time."
        case (_, .privateMark?): "Marked Private. Private notes are only ever shared one ask at a time."
        // What THIS scope's grant allows, never more.
        case (_, nil): "If you allow it, " + MCPPaneCopy.rungDetail(ask.rung, scope: ask.scopeKind) + "."
        }
    }

    static func button(_ duration: MCPGrantRule.Duration) -> String {
        switch duration {
        case .once: "Once"
        // The duration's one word, capitalized (P-13nc-U4-1).
        case .connection: MCPPaneCopy.untilDisconnects.capitalizedFirst
        case .always: "Always"
        }
    }

    static let dontAllow = "Don't allow"

    /// **The ask whose place is gone:** her press opened a sheet that closed
    /// (the note or book deleted, the book now a gathering, the wing deleted),
    /// so it says why, naming the place — a refusal. PROVISIONAL
    /// (P-13nc-SB-5).
    static func gone(_ ask: MCPAsk) -> String {
        let place = ask.scopeKind == .wing ? "The \(ask.title) wing" : "\u{201C}\(ask.title)\u{201D}"
        return "\(place) is gone, so \(ask.clientName)'s ask was let go."
    }

    /// The receipt once her answer lands.
    /// A NOTE grant reads "on", as the grant sheet's confirm says it ("Grant
    /// read on “…”"); a book or wing "in".
    static func granted(_ ask: MCPAsk, duration: MCPGrantRule.Duration) -> String {
        let preposition = ask.scopeKind == .note ? "on" : "in"
        return "Allowed \(ask.clientName): \(MCPPaneCopy.rungName(ask.rung).lowercased()) \(preposition) "
            + "\u{201C}\(ask.title)\u{201D} \(MCPPaneCopy.durationWord(duration))."
    }
}

/// **AN AI ACT's RECEIPT** (mockup §5 — "claude added 2 takes and saved the
/// lens “english readings” · ⌥⌘Z undoes"). An APP-WIDE face, so the app's
/// voice (P-13n-1), sentence case; the client's own name verbatim. A RUN of
/// acts by one client on one target speaks as one line. **THE ASK's words**
/// (VX-676 — "‹client› asks to show you ‹thing› · Open ›"; PROVISIONAL
/// P-676-6): one line per `show_in_app` target, built from the request the
/// wire handed over (the decision's own titles — never a second read).
nonisolated enum MCPShowOfferCopy {
    /// The ask's door — the receipt's own face (one idiom: "Open ›").
    static let takeVerb = MCPReceiptCopy.openDoor
    /// The line's own ✕ — its help and accessibility name.
    static let dismissVerb = "Dismiss"
    /// Her take found no full window to open it in (all closed): said, and the
    /// ask stays standing.
    static let noWindow = "Open a Variorum window to see it \u{2014} the ask is still waiting."

    static func line(_ request: MCPShowRequest) -> String {
        "\(request.clientName) asks to show you \(thing(request))"
    }

    /// What the ask would show, said from what the decision read.
    static func thing(_ request: MCPShowRequest) -> String {
        let title = request.title.map(quoted)
        switch request.target {
        case .note: return title ?? "a note"
        case .takes: return "the takes in \(title ?? "a note")"
        case .lens: return "a lens of \(title ?? "a note")"
        case .book(_, let section): return section == nil ? title ?? "a book" : "a chapter of \(title ?? "a book")"
        // Home is a place-name, never quoted (`WingFollow.nowIn`'s rule).
        case .wing(let wingID, let name, _): return wingID.isEmpty ? "the Home wing" : "the wing \(quoted(name))"
        case .compare(_, let peerIDs):
            let anchor = title ?? "a note"
            guard peerIDs.count == 1 else { return "\(anchor) beside \(peerIDs.count) other notes in Compare" }
            let peer = (request.peerTitles.first ?? nil).map(quoted) ?? "another note"
            return "\(anchor) beside \(peer) in Compare"
        case .version: return "a saved version of \(title ?? "a note")"
        }
    }

    /// **Her take of an ask whose place is GONE** (the note deleted while the
    /// ask stood, the book or wing gone, the version no longer one): said
    /// where she pressed, in the grant ask's own shape (`MCPAskCopy.gone`),
    /// and the ask is let go. PROVISIONAL (P-FL2-2).
    static func gone(_ request: MCPShowRequest) -> String {
        "\(place(request.target, title: request.title)) is gone, so \(request.clientName)'s ask was let go."
    }

    /// Her take opened the note, but the rest (the takes, a lens, Compare)
    /// never landed — said in HER words; the wire's `partialShowWords` speaks
    /// to the client. PROVISIONAL (P-FL2-2).
    static func unfinished(_ request: MCPShowRequest) -> String {
        "\(place(request.target, title: request.title)) opened, but the rest of what \(request.clientName) "
            + "asked to show didn't land."
    }

    /// The place a show names, at a sentence's head — the note (a takes,
    /// lens or compare target's note; for compare, its anchor), a note's saved
    /// version, the book, the wing (Home a place-name, never quoted).
    static func place(_ target: MCPShowTarget, title: String?) -> String {
        let named = title.map(quoted)
        switch target {
        case .note, .takes, .lens, .compare: return named ?? "That note"
        case .version: return named.map { "The saved version of \($0)" } ?? "That saved version"
        case .book: return named ?? "That book"
        case .wing(let wingID, let name, _): return wingID.isEmpty ? "The Home wing" : "The wing \(quoted(name))"
        }
    }

    private static func quoted(_ text: String) -> String { "\u{201C}\(text)\u{201D}" }
}

nonisolated enum MCPReceiptCopy {
    static let undoes = "\u{2325}\u{2318}Z undoes"
    /// The receipt's one-press door, "Open ›" (R-13nb-23). App voice
    /// (P-13n-1).
    static let openDoor = "Open \u{203A}"

    /// A receipt's Open › (or ⌥⌘O) with every full window closed SAYS so — the
    /// take's `noWindow` sibling, with no ask to keep. PROVISIONAL (P-FL2-2).
    static let noWindow = "Open a Variorum window to see it."

    /// A receipt's Open › (or ⌥⌘O) on a change whose place has GONE since it
    /// landed — the place and the client named, as the take's refusal does.
    /// PROVISIONAL (P-FL2-2).
    static func gone(_ target: MCPShowTarget, title: String?, client: String) -> String {
        "\(MCPShowOfferCopy.place(target, title: title)) is gone, so \(client)'s change can't be opened."
    }

    /// The change's note opened, but the rest of its landing never did.
    /// PROVISIONAL (P-FL2-2).
    static func unfinished(_ target: MCPShowTarget, title: String?, client: String) -> String {
        "\(MCPShowOfferCopy.place(target, title: title)) opened, but the rest of \(client)'s change didn't land."
    }

    /// **A client's change landed and its Activity line could not be
    /// written** (VX-775): the error goes to her, the truth to the client — a
    /// refusal-kind line on the status seam naming the client and the store's
    /// own words (SQLite's code and message, never the SQL); a no-op landing
    /// whose log fails also reads "change landed".
    ///
    /// `show_in_app` rides the same road when the app MOVED her view or
    /// POSTED the ask and the line failed (VX-961) — a show is no "change", so
    /// it says its own subject, true of the move and the ask alike
    /// (P-981-B2-3 — QUESTIONS #278).
    static func activityLogFailed(_ failure: MCPActivityLogFailure) -> String {
        let landed = if failure.tool == showTool {
            "\(failure.clientName)'s request to show you something went through, but the activity log couldn't "
                + "record it"
        } else if failure.unrecorded > 1 {
            "\(failure.clientName)'s \(failure.unrecorded) changes landed, but the activity log couldn't record them"
        } else {
            "\(failure.clientName)'s change landed, but the activity log couldn't record it"
        }
        return landed + (failure.storeWords.map { " \u{2014} \($0)." } ?? ".")
    }

    /// The navigation tool's wire name (`MCPToolFacts` — the catalog's own).
    private static let showTool = "show_in_app"

    static func line(_ run: [MCPWriteReceipt]) -> String {
        guard let first = run.first else { return "" }
        var order: [Operations.MCPWriteAct] = []
        var byAct: [Operations.MCPWriteAct: [MCPWriteReceipt]] = [:]
        for receipt in run {
            if byAct[receipt.act] == nil { order.append(receipt.act) }
            byAct[receipt.act, default: []].append(receipt)
        }
        let parts = order.map { phrase($0, byAct[$0] ?? []) }
        // "⌥⌘Z undoes" is said only over a run holding an act ⌥⌘Z
        // walks back — a client's COMMIT is append-only, exactly as hers (no
        // undo entry), so a run of commits alone says what landed and stops.
        let tail = run.contains { $0.act.isUndoable } ? " \u{00B7} \(undoes)" : ""
        // The mockup's line, no "in “title”" clause, and never
        // so long that the bar's truncation eats the undo — past the budget
        // the run speaks as a count.
        let line = "\(first.clientName) \(joined(parts))\(tail)"
        guard line.count > budget else { return line }
        // ONE wing move keeps what it must say — where the note went
        // and the books it left — dropping only the note's title (Open › opens
        // it) before the count fallback below.
        if run.count == 1, first.act == .wingMove {
            let short = "\(first.clientName) \(wingMovePhrase(first, titled: false))\(tail)"
            if short.count <= budget { return short }
        }
        // VX-765: ONE wing copy keeps WHERE THE COPY WENT — the wing — dropping
        // only the note's title (Open › opens the copy), the wing move's rule.
        if run.count == 1, first.act == .wingCopy {
            let short = "\(first.clientName) copied a note to \(wingWords(first))\(tail)"
            if short.count <= budget { return short }
        }
        // ONE filed duplicate keeps WHERE THE COPY WENT — the book — dropping
        // only the note's title (Open › opens the copy), the wing move's
        // precedent above.
        if run.count == 1, first.act == .duplicate, let book = first.detail {
            let short = "\(first.clientName) duplicated a note into \u{201C}\(book)\u{201D}\(tail)"
            if short.count <= budget { return short }
        }
        // ONE owned book's delete keeps WHERE ITS NOTES WENT — her "Delete
        // Book Only" receipt's point — dropping only the book's name (it is
        // in the Trash; Open › has nowhere to go) before the count fallback.
        if run.count == 1, first.act == .bookDelete, let whereNotesWent = first.detail {
            let short = "\(first.clientName) deleted a book \u{2014} \(whereNotesWent)\(tail)"
            if short.count <= budget { return short }
        }
        // ONE version link or unlink keeps WHAT it did — two notes linked or
        // unlinked as versions — dropping only the titles (Open › opens the
        // pair; Settings ▸ MCP's Activity keeps the names), the wing move's
        // precedent above (VX-979). The one-note unlink says "inside a note"
        // (P-981-B2-1, -2 — QUESTIONS #278).
        if run.count == 1, let words = titleFreeVersionPhrase(first) {
            let short = "\(first.clientName) \(words)\(tail)"
            if short.count <= budget { return short }
        }
        // ONE book's duplicate keeps what it did — and, with copies, how many
        // notes were left out — dropping the source's name, then the new
        // book's, never the count.
        if run.count == 1, first.act == .bookDuplicate || first.act == .bookDuplicateWithCopies {
            for words in duplicateBookTwins(first) {
                let short = "\(first.clientName) \(words)\(tail)"
                if short.count <= budget { return short }
            }
        }
        // ONE diverge keeps WHICH BOOK holds the copy, dropping only the note's
        // title (Open › opens the copy) — the filed duplicate's rule — and past
        // that the book's name too, never the act.
        if run.count == 1, first.act == .diverge {
            let book = first.detail.map { "diverged a note for \u{201C}\($0)\u{201D}" }
            for words in [book, "diverged a note for a book"].compactMap({ $0 }) {
                let short = "\(first.clientName) \(words)\(tail)"
                if short.count <= budget { return short }
            }
        }
        // ONE note put back keeps what it did, its title dropped (Open › opens
        // the note).
        if run.count == 1, first.act == .noteRestore {
            let short = "\(first.clientName) put back a note from the Trash\(tail)"
            if short.count <= budget { return short }
        }
        // ONE book or gathering put back, or chapter restored, keeps what it did
        // — a book with every note that came back with it — its titles dropped.
        if run.count == 1 {
            for words in titleFreeRestorePhrases(first) {
                let short = "\(first.clientName) \(words)\(tail)"
                if short.count <= budget { return short }
            }
        }
        // A run of ONE configuration act keeps what it did, its titles dropped.
        if let words = titleFreeConfigurationPhrase(run) {
            let short = "\(first.clientName) \(words)\(tail)"
            if short.count <= budget { return short }
        }
        // ONE act is "a change", never "1 changes" (pinned).
        let made = run.count == 1 ? "made a change" : "made \(run.count) changes"
        return "\(first.clientName) \(made)\(tail)"
    }

    /// **A version link or unlink without its titles** (VX-979): the
    /// two-note unlink ("unlinked two notes as versions"), the link's plain
    /// mirror, and the one-note unlink's "inside a note" (P-981-B2-1, -2 —
    /// QUESTIONS #278); nil for every other act.
    private static func titleFreeVersionPhrase(_ receipt: MCPWriteReceipt) -> String? {
        switch receipt.act {
        case .versionLink: "linked two notes as versions"
        case .versionUnlink:
            receipt.detail == nil ? "removed a version link inside a note" : "unlinked two notes as versions"
        default: nil
        }
    }

    /// One wing move, as her door's receipt says it (`WingCopy.moved`): the
    /// note (or "a note"), where it went — Home unquoted — and the books it
    /// left.
    private static func wingMovePhrase(_ receipt: MCPWriteReceipt, titled: Bool) -> String {
        let note = titled ? receipt.detail.map { "\u{201C}\($0)\u{201D}" } ?? "a note" : "a note"
        let left = receipt.leftBooks ?? 0
        return "moved \(note) to \(wingWords(receipt))"
            + (left == 0 ? "" : " \u{2014} it left \(left) book\(left == 1 ? "" : "s")")
    }

    private static func wingWords(_ receipt: MCPWriteReceipt) -> String {
        receipt.targetID == "" ? "Home" : "\u{201C}\(receipt.targetTitle ?? "")\u{201D}"
    }

    /// The longest line the bottom bar's quiet slot shows whole at the
    /// default window width (measured).
    static let budget = 72

    /// **VX-679 — ONE write said as its receipt says it** ("edited a take",
    /// "moved “x” to Home"): the trail's details popover names which operation
    /// in the receipt line's own words — one source, never a second table.
    static func actPhrase(_ receipt: MCPWriteReceipt) -> String {
        phrase(receipt.act, [receipt])
    }

    private static func phrase(_ act: Operations.MCPWriteAct, _ receipts: [MCPWriteReceipt]) -> String {
        let n = receipts.count
        let quoted = { (text: String?) in text.map { "\u{201C}\($0)\u{201D}" } ?? "" }
        switch act {
        case .take: return n == 1 ? "added a take" : "added \(n) takes"
        case .comment: return n == 1 ? "left a comment" : "left \(n) comments"
        case .lens: return n == 1 ? "saved the lens \(quoted(receipts[0].detail))" : "saved \(n) lenses"
        case .tag: return n == 1 ? "added the tag #\(receipts[0].detail ?? "")" : "added \(n) tags"
        case .note: return n == 1 ? "made the note \(quoted(receipts[0].targetTitle))" : "made \(n) notes"
        case .importNote: return n == 1 ? "imported \(quoted(receipts[0].targetTitle))" : "imported \(n) notes"
        case .importBook:
            let notes = receipts[0].count
            return "imported the book \(quoted(receipts[0].targetTitle)) (\(notes) \(notes == 1 ? "note" : "notes"))"
        case .book: return "made the book \(quoted(receipts[0].targetTitle))"
        case .bookAdd:
            return n == 1
                ? "added \(quoted(receipts[0].targetTitle)) to \(quoted(receipts[0].detail))"
                : "added \(n) notes to books"
        // The chapter (write new) and the edit rung's acts.
        case .chapter:
            return n == 1 ? "made the chapter \(quoted(receipts[0].detail))" : "made \(n) chapters"
        case .edit: return n == 1 ? "edited a take" : "edited \(n) takes"
        case .divide: return n == 1 ? "divided a block" : "divided \(n) blocks"
        case .merge: return n == 1 ? "merged two blocks" : "merged blocks \(n) times"
        case .move: return n == 1 ? "moved a block" : "moved \(n) blocks"
        // A block's LAST take deleted IS the block — `delete_block`'s act,
        // its detail saying why (R-VX184-1).
        case .delete:
            return n == 1 ? receipts[0].detail.map { "deleted a block (\($0))" } ?? "deleted a block"
                : "deleted \(n) blocks"
        case .blockName:
            return n == 1
                ? (receipts[0].detail.map { "named a block \(quoted($0))" } ?? "cleared a block's name")
                : "named \(n) blocks"
        // The carriage's acts (P-13nb-U4-2's words).
        case .putBack: return n == 1 ? "put back \(receipts[0].detail ?? "a block")" : "put back \(n) things"
        case .version: return n == 1 ? "saved a version" : "saved \(n) versions"
        case .entryDate:
            return n == 1
                ? (receipts[0].detail.map { "dated the note \($0)" } ?? "cleared the note's date")
                : "changed \(n) dates"
        case .filing:
            return n == 1
                ? (receipts[0].detail.map { "filed a note under \(quoted($0))" } ?? "unfiled a note")
                : "filed \(n) notes"
        case .bookRule:
            return n == 1 ? "changed what \(quoted(receipts[0].targetTitle)) collects" : "changed \(n) books' rules"
        // A note moved to another wing (her door's receipt's words,
        // `WingCopy.moved`; the run is keyed on the DESTINATION, so a sweep's
        // moves to one wing read as one line).
        case .wingMove:
            return n == 1 ? wingMovePhrase(receipts[0], titled: true)
                : "moved \(n) notes to \(wingWords(receipts[0]))"
        // VX-765 — a note copied into another wing, in her door's receipt's
        // words (`WingCopy.copied`): keyed on the DESTINATION, so a run of
        // copies to one wing reads as one line, the wing move's precedent.
        case .wingCopy:
            guard n == 1 else { return "copied \(n) notes to \(wingWords(receipts[0]))" }
            let note = receipts[0].detail.map { "\u{201C}\($0)\u{201D}" } ?? "a note"
            return "copied \(note) to \(wingWords(receipts[0]))"
        // The deliberate acts — VX-169's commit, VX-174's merge button (the
        // "✓ Make this the note" door) — said back in her door's words.
        case .commit: return n == 1 ? "committed a take" : "made \(n) commits"
        case .choice: return n == 1 ? "chose a take" : "chose \(n) takes"
        case .lensAdoption:
            return n == 1 ? "made the lens \(quoted(receipts[0].detail)) the note" : "adopted \(n) lenses"
        // VX-173's batch doors: a batch's receipt counts its ITEMS (`count`),
        // and a run of batches sums them.
        case .takes:
            let total = receipts.reduce(0) { $0 + $1.count }
            return total == 1 ? "added a take" : "added \(total) takes"
        case .comments:
            let total = receipts.reduce(0) { $0 + $1.count }
            return total == 1 ? "left a comment" : "left \(total) comments"
        // VX-255's blocks added to a note, counted and summed as the takes
        // batch's are.
        case .blocks:
            let total = receipts.reduce(0) { $0 + $1.count }
            return total == 1 ? "added a block" : "added \(total) blocks"
        // VX-311's duplicate: the run is keyed on the COPY, so it names the
        // note the copy is of; a copy FILED into a book says the book
        // (`detail` — VX-371).
        case .duplicate:
            guard n == 1 else { return "made \(n) duplicates" }
            let copy = "duplicated \(quoted(receipts[0].targetTitle))"
            return receipts[0].detail.map { copy + " into \(quoted($0))" } ?? copy
        // VX-188 — the client's own comment, deleted.
        case .commentDelete: return n == 1 ? "deleted a comment" : "deleted \(n) comments"
        // VX-190 — the client's un-tag.
        case .untag: return n == 1 ? "removed the tag #\(receipts[0].detail ?? "")" : "removed \(n) tags"
        // VX-812 — `replace_tag`'s notes, one receipt each on the call's run
        // key, so a sweep reads as one line (A-809-19).
        case .tagReplace:
            let swap = "#\(receipts[0].detail ?? "") with #\(receipts[0].replacementPath ?? "")"
            return n == 1 ? "replaced \(swap) on \(quoted(receipts[0].targetTitle))" : "replaced \(swap) on \(n) notes"
        // VX-811 — `propose_notes_to_book`'s notes, one receipt each on the
        // call's run key (A-809-19), so a call reads as one line; the
        // receipt's target is the BOOK, its detail the note.
        case .proposal:
            return n == 1
                ? "proposed \(quoted(receipts[0].detail)) to \(quoted(receipts[0].targetTitle))"
                : "proposed \(n) notes to \(quoted(receipts[0].targetTitle))"
        // VX-1079 — a gathering's lanes replaced whole (the target the
        // GATHERING), and one note moved between them (the target the NOTE,
        // its detail the lane's name — nil for the unfiled group), said as
        // her own move's receipt says it.
        case .gatheringLanes:
            return n == 1 ? "set the lanes of \(quoted(receipts[0].targetTitle))"
                : "set the lanes of \(quoted(receipts[0].targetTitle)) \(n) times"
        case .laneMove:
            return n == 1 ? "moved \(quoted(receipts[0].targetTitle)) to \(receipts[0].detail ?? "unfiled")"
                : "moved \(quoted(receipts[0].targetTitle)) between lanes \(n) times"
        // VX-1050 — a tag and its subtree renamed (the target the TAG, its
        // title the NEW path — the logged one, as a renamed book logs under
        // its new name — its detail the old).
        case .tagRename:
            return n == 1 ? "renamed #\(receipts[0].detail ?? "") to #\(receipts[0].targetTitle ?? "")"
                : "renamed a tag \(n) times"
        // A passage made its own block, and a passage moved into a new take.
        case .extract: return n == 1 ? "extracted a passage into its own block" : "extracted \(n) passages into blocks"
        case .spanMove: return n == 1 ? "moved a passage into a new take" : "moved \(n) passages into new takes"
        // A take made a block; a block's other takes made blocks — counted by
        // the blocks each act made (`count`), and a run sums them.
        case .takeToBlock: return n == 1 ? "moved a take into a block of its own" : "moved \(n) takes into blocks"
        case .takesToBlocks:
            let total = receipts.reduce(0) { $0 + $1.count }
            return total == 1 ? "turned a take into a block of its own" : "turned \(total) takes into blocks"
        // VX-187 — two notes made versions.
        case .versionLink:
            return n == 1
                ? "linked \(quoted(receipts[0].targetTitle)) and \(quoted(receipts[0].detail)) as versions"
                : "linked \(n) pairs of notes as versions"
        // VX-943 — one link taken back: the two-note line is
        // `.versionLink`'s MIRROR ("unlinked “A” and “B” as versions"),
        // sharing the link's own long-title class — over `budget` it drops
        // the titles rather than the act (`titleFreeVersionPhrase`). A link
        // inside ONE note (her moveBlock re-homed an end) arrives with no far
        // side (`detail` nil — the tool carries the note once), and says so
        // rather than "… “A” and “A” …".
        case .versionUnlink:
            guard n == 1 else { return "removed \(n) version links" }
            return receipts[0].detail.map {
                "unlinked \(quoted(receipts[0].targetTitle)) and \(quoted($0)) as versions"
            } ?? "removed a version link inside \(quoted(receipts[0].targetTitle))"
        // VX-195 — edit parity inside a note.
        case .commentEdit: return n == 1 ? "edited a comment" : "edited \(n) comments"
        case .commentRestore: return n == 1 ? "restored a comment" : "restored \(n) comments"
        case .takeDelete: return n == 1 ? "deleted a take" : "deleted \(n) takes"
        case .takeArchive: return n == 1 ? "archived a take" : "archived \(n) takes"
        case .takeUnarchive: return n == 1 ? "unarchived a take" : "unarchived \(n) takes"
        case .takeLabel:
            return n == 1
                ? (receipts[0].detail.map { "labeled a take \(quoted($0))" } ?? "cleared a take's label")
                : "labeled \(n) takes"
        case .takeLock: return n == 1 ? "locked a take" : "locked \(n) takes"
        case .takeUnlock: return n == 1 ? "unlocked a take" : "unlocked \(n) takes"
        case .commitRestore: return n == 1 ? "restored a commit" : "restored \(n) commits"
        case .commitRename:
            return n == 1
                ? (receipts[0].detail.map { "renamed a commit \(quoted($0))" } ?? "cleared a commit's name")
                : "renamed \(n) commits"
        case .noteTitle:
            return n == 1
                ? (receipts[0].detail.map { "renamed the note \(quoted($0))" } ?? "cleared the note's title")
                : "renamed \(n) notes"
        case .lensDelete:
            return n == 1 ? "deleted the lens \(quoted(receipts[0].detail))" : "deleted \(n) lenses"
        // VX-196 — edit parity across the library: a book act's target is
        // the BOOK (its name); a membership act's the NOTE, its detail the
        // book; a chapter act's detail the chapter's name.
        case .bookName:
            return n == 1 ? "renamed the book \(quoted(receipts[0].detail))" : "renamed \(n) books"
        case .bookFinish: return n == 1 ? "finished \(quoted(receipts[0].targetTitle))" : "finished \(n) books"
        case .bookReopen: return n == 1 ? "reopened \(quoted(receipts[0].targetTitle))" : "reopened \(n) books"
        case .bookArchive: return n == 1 ? "archived \(quoted(receipts[0].targetTitle))" : "archived \(n) books"
        case .bookUnarchive:
            return n == 1 ? "unarchived \(quoted(receipts[0].targetTitle))" : "unarchived \(n) books"
        case .bookDelete:
            guard n == 1 else { return "deleted \(n) books" }
            // Her "Delete Book Only" on an OWNED book says where the notes went.
            return "deleted the book \(quoted(receipts[0].targetTitle))"
                + (receipts[0].detail.map { " \u{2014} \($0)" } ?? "")
        case .bookRemove:
            return n == 1
                ? "took \(quoted(receipts[0].targetTitle)) out of \(quoted(receipts[0].detail))"
                : "took \(n) notes out of books"
        case .bookRelease:
            return n == 1
                ? "released \(quoted(receipts[0].targetTitle)) from \(quoted(receipts[0].detail))"
                : "released \(n) notes from books"
        case .bookOrder:
            return n == 1 ? "moved a note in \(quoted(receipts[0].targetTitle))"
                : "moved \(n) notes in \(quoted(receipts[0].targetTitle))"
        case .chapterName:
            return n == 1 ? "renamed a chapter \(quoted(receipts[0].detail))" : "renamed \(n) chapters"
        case .chapterDelete:
            return n == 1 ? "deleted the chapter \(quoted(receipts[0].detail))" : "deleted \(n) chapters"
        case .chapterMove:
            return n == 1 ? "moved the chapter \(quoted(receipts[0].detail))" : "moved \(n) chapters"
        case .noteDelete:
            return n == 1 ? "deleted \(quoted(receipts[0].targetTitle)) (it's in the Trash)" : "deleted \(n) notes"
        case .noteArchive: return n == 1 ? "archived \(quoted(receipts[0].targetTitle))" : "archived \(n) notes"
        case .noteUnarchive:
            return n == 1 ? "unarchived \(quoted(receipts[0].targetTitle))" : "unarchived \(n) notes"
        // VX-596 — the star on the wire, in her door's verbs (`StarCopy`); a
        // run is ONE target — a note or a book — so a count says how many
        // times.
        case .star:
            return n == 1 ? "starred \(quoted(receipts[0].targetTitle))"
                : "starred \(quoted(receipts[0].targetTitle)) \(n) times"
        case .unstar:
            return n == 1 ? "unstarred \(quoted(receipts[0].targetTitle))"
                : "unstarred \(quoted(receipts[0].targetTitle)) \(n) times"
        // VX-639 — a gathering's own acts at edit (book parity, the rule
        // staying hers — RB-7), said as a gathering's.
        case .gatheringName:
            return n == 1 ? "renamed the gathering \(quoted(receipts[0].detail))" : "renamed \(n) gatherings"
        case .gatheringArchive:
            return n == 1 ? "archived \(quoted(receipts[0].targetTitle))" : "archived \(n) gatherings"
        case .gatheringUnarchive:
            return n == 1 ? "unarchived \(quoted(receipts[0].targetTitle))" : "unarchived \(n) gatherings"
        case .gatheringDelete:
            return n == 1 ? "deleted the gathering \(quoted(receipts[0].targetTitle))" : "deleted \(n) gatherings"
        // VX-769 — a gathering minted on the wire, `.book`'s line in a
        // gathering's words.
        case .gathering:
            return n == 1 ? "made the gathering \(quoted(receipts[0].targetTitle))" : "made \(n) gatherings"
        // VX-813 — a book's (or a gathering's) order set on the wire.
        case .bookSort:
            return n == 1 ? "set the order of \(quoted(receipts[0].targetTitle))" : "set the order of \(n) books"
        case .gatheringSort:
            return n == 1 ? "set the order of \(quoted(receipts[0].targetTitle))" : "set the order of \(n) gatherings"
        // VX-807 — a whole book moved to another wing, keyed on the
        // DESTINATION (the note move's coalescing key) and said as her door's
        // receipt says it (`WingCopy.bookMoved` — her count, every note).
        case .bookWingMove:
            guard n == 1 else { return "moved \(n) books to \(wingWords(receipts[0]))" }
            let notes = receipts[0].count
            return "moved the book \(quoted(receipts[0].detail)) to \(wingWords(receipts[0]))"
                + (notes == 0 ? "" : " with its \(notes) note\(notes == 1 ? "" : "s")")
        // A book's settings and pins. A note's word target: its detail the
        // target as stored (nil: cleared). A book's Length & Extent, its
        // target the BOOK. A pin keyed on the BOOK, its detail the note. The
        // journal and hide-owned settings' details say which way
        // (`MCPBookSettingDetail`, the wire's one spelling).
        case .noteWordTarget:
            guard n == 1 else { return "set the word target of \(quoted(receipts[0].targetTitle)) \(n) times" }
            let words = receipts[0].detail.map { Int($0)?.formatted() ?? $0 }
            return words.map { "set a word target of \($0) words on \(quoted(receipts[0].targetTitle))" }
                ?? "cleared the word target of \(quoted(receipts[0].targetTitle))"
        case .bookExtent:
            return n == 1 ? "set the length and extent of \(quoted(receipts[0].targetTitle))"
                : "set the length and extent of \(quoted(receipts[0].targetTitle)) \(n) times"
        case .pin:
            return n == 1 ? "pinned \(quoted(receipts[0].detail)) in \(quoted(receipts[0].targetTitle))"
                : "pinned \(n) notes in \(quoted(receipts[0].targetTitle))"
        case .unpin:
            return n == 1 ? "unpinned \(quoted(receipts[0].detail)) in \(quoted(receipts[0].targetTitle))"
                : "unpinned \(n) notes in \(quoted(receipts[0].targetTitle))"
        case .journalSetting:
            guard n == 1 else { return "changed date-stamped entries in \(quoted(receipts[0].targetTitle)) \(n) times" }
            let book = quoted(receipts[0].targetTitle)
            switch receipts[0].detail {
            // Longer than the bar holds at any title: the bar says its
            // title-free twin, the trail's details popover says this.
            case MCPBookSettingDetail.journalOnSorted:
                return "turned date-stamped entries on in \(book) and sorted it by date, newest first"
            case MCPBookSettingDetail.journalOn: return "turned date-stamped entries on in \(book)"
            default: return "turned date-stamped entries off in \(book)"
            }
        // Her registry verb's words ("Show or Hide Owned Notes"), short
        // enough that the bar says them at an everyday name.
        case .hideOwned:
            let gathering = quoted(receipts[0].targetTitle)
            guard n == 1 else { return "set the owned notes of \(gathering) \(n) times" }
            switch receipts[0].detail {
            case MCPBookSettingDetail.hidesOwned: return "set \(gathering) to hide owned notes"
            case MCPBookSettingDetail.showsOwned: return "set \(gathering) to show owned notes"
            default: return "set \(gathering) to the default for owned notes"
            }
        // The Bookcase's furniture. A wing's rename: the target the WING, its
        // title the new name, its detail the old.
        case .wingRename:
            return n == 1 ? "renamed the wing \(quoted(receipts[0].detail)) to \(quoted(receipts[0].targetTitle))"
                : "renamed a wing \(n) times"
        // A book's or gathering's shelf: the target the READING, its detail
        // the shelf it now sits on (nil: taken off).
        case .bookShelf, .gatheringShelf:
            let reading = quoted(receipts[0].targetTitle)
            guard n == 1 else { return "changed the shelf of \(reading) \(n) times" }
            return receipts[0].detail.map { "moved \(reading) to the shelf \(quoted($0))" } ?? "took \(reading) off its shelf"
        // The shelf family, each keyed on the SHELF, its title the shelf's
        // name (a rename's: the new one, its detail the old). A glyph's detail
        // is the glyph (nil: cleared); a delete's count is how many books sat
        // on the shelf, every one — her door's receipt's count.
        case .shelf: return n == 1 ? "made the shelf \(quoted(receipts[0].targetTitle))" : "made \(n) shelves"
        case .shelfRename:
            return n == 1 ? "renamed the shelf \(quoted(receipts[0].detail)) to \(quoted(receipts[0].targetTitle))"
                : "renamed a shelf \(n) times"
        case .shelfGlyph:
            let shelf = quoted(receipts[0].targetTitle)
            guard n == 1 else { return "changed the glyph of \(shelf) \(n) times" }
            return receipts[0].detail.map { "set the glyph of \(shelf) to \($0)" } ?? "cleared the glyph of \(shelf)"
        case .shelfMove:
            let shelf = quoted(receipts[0].targetTitle)
            return n == 1 ? "moved the shelf \(shelf)" : "moved the shelf \(shelf) \(n) times"
        case .shelfDelete:
            let shelf = quoted(receipts[0].targetTitle)
            guard n == 1 else { return "deleted the shelf \(shelf) \(n) times" }
            return "deleted the shelf \(shelf)" + unshelvedBooks(receipts[0].count)
        // A book's own copy of a note, keyed on the COPY (its title the note's),
        // its detail the book that holds it now — her door's "Diverge for “B”".
        case .diverge:
            return n == 1 ? "diverged \(quoted(receipts[0].targetTitle)) for \(quoted(receipts[0].detail))"
                : "diverged \(n) notes"
        // A book's duplicate, keyed on the NEW book (its title the new name),
        // its detail the source's name; with copies, its count the notes left
        // out — her door's receipt says what the duplicate is.
        case .bookDuplicate:
            return n == 1 ? "duplicated \(quoted(receipts[0].detail)) as \(quoted(receipts[0].targetTitle))"
                : "duplicated \(n) books"
        case .bookDuplicateWithCopies:
            let left = leftOutWords(receipts.reduce(0) { $0 + $1.count }, form: .receipt)
            return n == 1
                ? "duplicated \(quoted(receipts[0].detail)) with copies as \(quoted(receipts[0].targetTitle))" + left
                : "duplicated \(n) books with copies" + left
        // A note put back from the Trash, keyed on the note (Open › opens it).
        case .noteRestore:
            return n == 1 ? "put back \(quoted(receipts[0].targetTitle)) from the Trash" : "put back \(n) notes from the Trash"
        // A book put back, keyed on it, its count HER count: every note that came
        // back from the Trash with it. A gathering holds none. A chapter
        // restored, keyed on its book, its detail the chapter's name.
        case .bookRestore:
            return n == 1
                ? "put back the book \(quoted(receipts[0].targetTitle)) from the Trash" + notesBack(receipts[0].count)
                : "put back \(n) books from the Trash"
        case .gatheringRestore:
            return n == 1 ? "put back the gathering \(quoted(receipts[0].targetTitle)) from the Trash"
                : "put back \(n) gatherings from the Trash"
        case .chapterRestore:
            return n == 1 ? "restored the chapter \(quoted(receipts[0].detail))" : "restored \(n) chapters"
        }
    }

    /// One book or gathering put back, or chapter restored, said without its
    /// titles, longest first — a book's count of the notes that came back with
    /// it in every form; empty for every other act.
    private static func titleFreeRestorePhrases(_ receipt: MCPWriteReceipt) -> [String] {
        switch receipt.act {
        case .bookRestore:
            let notes = notesBack(receipt.count)
            return ["put back a book from the Trash" + notes, "put back a book" + notes]
        case .gatheringRestore: return ["put back a gathering from the Trash"]
        case .chapterRestore: return ["restored a chapter"]
        default: return []
        }
    }

    /// The notes a book put back brought back with it — nothing while none.
    private static func notesBack(_ count: Int) -> String {
        count == 0 ? "" : " with its \(count) note\(count == 1 ? "" : "s")"
    }

    /// One duplicate's shorter forms, longest first: the new book's name
    /// kept, then only the act — and, with copies, the count of the notes left
    /// out in every form while any were (its short spelling before the act's
    /// "with copies" goes).
    private static func duplicateBookTwins(_ receipt: MCPWriteReceipt) -> [String] {
        let named = receipt.targetTitle.map { " as \u{201C}\($0)\u{201D}" } ?? ""
        guard receipt.act == .bookDuplicateWithCopies else { return ["duplicated a book" + named, "duplicated a book"] }
        guard receipt.count > 0 else { return ["duplicated a book with copies" + named, "duplicated a book with copies"] }
        let notes = leftOutWords(receipt.count, form: .receipt)
        let short = leftOutWords(receipt.count, form: .short)
        return ["duplicated a book with copies" + named + notes, "duplicated a book with copies" + short,
                "duplicated a book" + notes, "duplicated a book" + short]
    }

    /// How the notes a duplicate with copies left out are said.
    enum LeftOutForm { case activity, receipt, short }

    /// The notes a duplicate with copies left out — nothing while none were.
    static func leftOutWords(_ count: Int, form: LeftOutForm) -> String {
        guard count > 0 else { return "" }
        let notes = count == 1 ? "1 note" : "\(count) notes"
        switch form {
        case .activity: return " \u{2014} \(notes) it may not copy \(count == 1 ? "was" : "were") left out"
        case .receipt: return " \u{2014} \(notes) left out"
        case .short: return " \u{2014} \(count) left out"
        }
    }

    /// What a shelf's delete left: its books, unshelved (none: nothing said).
    private static func unshelvedBooks(_ books: Int) -> String {
        books == 0 ? "" : " \u{2014} \(books) book\(books == 1 ? "" : "s") unshelved"
    }

    /// **A configuration act without its titles** — a book's settings, a
    /// wing's name, a book's shelf: past `budget` a run of ONE of these acts
    /// keeps what it did — "a note", "a book", "a gathering", "a wing", "a
    /// shelf" in the titles' place (Open › opens the place) — rather than the
    /// count fallback, `titleFreeVersionPhrase`'s rule; nil for every other
    /// run.
    private static func titleFreeConfigurationPhrase(_ run: [MCPWriteReceipt]) -> String? {
        guard let first = run.first, run.allSatisfy({ $0.act == first.act }) else { return nil }
        let n = run.count
        switch first.act {
        case .noteWordTarget:
            guard n == 1 else { return "set a note's word target \(n) times" }
            let words = first.detail.map { Int($0)?.formatted() ?? $0 }
            return words.map { "set a note's word target of \($0) words" } ?? "cleared a note's word target"
        case .bookExtent:
            return n == 1 ? "set a book's length and extent" : "set a book's length and extent \(n) times"
        case .pin: return n == 1 ? "pinned a note in a book" : "pinned \(n) notes in a book"
        case .unpin: return n == 1 ? "unpinned a note in a book" : "unpinned \(n) notes in a book"
        case .journalSetting:
            guard n == 1 else { return "changed a book's date-stamped entries \(n) times" }
            switch first.detail {
            case MCPBookSettingDetail.journalOnSorted: return "turned date-stamped entries on, newest first"
            case MCPBookSettingDetail.journalOn: return "turned date-stamped entries on in a book"
            default: return "turned date-stamped entries off in a book"
            }
        case .hideOwned:
            guard n == 1 else { return "set the owned notes of a gathering \(n) times" }
            switch first.detail {
            case MCPBookSettingDetail.hidesOwned: return "set a gathering to hide owned notes"
            case MCPBookSettingDetail.showsOwned: return "set a gathering to show owned notes"
            default: return "set a gathering to the default for owned notes"
            }
        case .wingRename: return n == 1 ? "renamed a wing" : "renamed a wing \(n) times"
        case .bookShelf, .gatheringShelf:
            let noun = first.act == .bookShelf ? "book" : "gathering"
            guard n == 1 else { return "changed a \(noun)'s shelf \(n) times" }
            return first.detail == nil ? "took a \(noun) off its shelf" : "moved a \(noun) to a shelf"
        case .shelf: return n == 1 ? "made a shelf" : "made \(n) shelves"
        case .shelfRename: return n == 1 ? "renamed a shelf" : "renamed a shelf \(n) times"
        case .shelfGlyph:
            guard n == 1 else { return "changed a shelf's glyph \(n) times" }
            return first.detail.map { "set a shelf's glyph to \($0)" } ?? "cleared a shelf's glyph"
        case .shelfMove: return n == 1 ? "moved a shelf" : "moved a shelf \(n) times"
        case .shelfDelete: return n == 1 ? "deleted a shelf" + unshelvedBooks(first.count) : "deleted a shelf \(n) times"
        default: return nil
        }
    }

    /// An agent's `show_in_app` to a WING, said as the wing switcher's "Now
    /// in …" with who moved her (VX-158). Home is a place-name, never quoted
    /// (`WingFollow.nowIn`'s rule). A receipt (her receipt style governs it).
    static func shownWing(_ wingName: String, isHome: Bool, client: String) -> String {
        let wing = isHome ? "Home" : "\u{201C}\(wingName)\u{201D}"
        return "Now in \(wing) \u{2014} \(client) showed you this wing."
    }

    private static func joined(_ parts: [String]) -> String {
        guard parts.count > 1 else { return parts.first ?? "" }
        return parts.dropLast().joined(separator: ", ") + " and " + (parts.last ?? "")
    }
}

/// **The sidebar's AI section, said** (VX-679): the group heading, the three
/// kinds (shown · opened · edited), each row's names for a place, its time,
/// the two doors' verbs and helps, the details popover's lines. The heading
/// and the three kinds are her words; the rest stands as built (P-809-14 —
/// QUESTIONS #262).
nonisolated enum MCPTrailCopy {
    /// **The group's heading** (VX-902, QUESTIONS #264): "From ‹provider› ·
    /// N" where the setup menu's own table names the client
    /// (`provider(of:)`), else "MCP · N" — N the places listed; never the
    /// client's self-declared name, which stays in the header's hover, the
    /// row's helps, its details popover and the pane (F-902 — QUESTIONS
    /// #269).
    static func header(client: String, count: Int) -> String {
        guard let provider = provider(of: client) else { return "MCP \u{00B7} \(count)" }
        return "From \(provider) \u{00B7} \(count)"
    }

    /// **The provider a heading may name — the setup menu's OWN table**
    /// (`MCPSetupClient`): a client whose declared name is exactly a named
    /// setup's expected name reads as that setup's label; every other client —
    /// one set up through "Any MCP client", whatever it calls itself — names
    /// none. No provider brand rides the wire and the library keeps a bound
    /// key only by its hash, so this is the name's fact, never proof of the
    /// program (F-902); it reads the fenced labels,
    /// so no provider is typed outside the setup copy (O-4).
    static func provider(of client: String) -> String? {
        MCPSetupClient.allCases.first { $0.expectedName == client }?.label
    }

    /// The three kinds — shown · opened · edited (R-679).
    static func kind(_ kind: MCPTrail.Kind) -> String { kind.rawValue }

    /// The row's text door (`.mcpOpenTrailPlace`): it takes her to the place
    /// (VX-676).
    static let openVerb = "Go There"
    /// The row's symbol door (`.mcpShowTrailDetails`).
    static let detailsVerb = "Show Details"
    static let unavailableNote =
        "What a client showed you or changed this session is listed near the bottom of the sidebar while "
        + "there is any."

    /// When a request came in: its time today; its day and time on another.
    static func when(_ date: Date, now: Date = Date(), calendar: Calendar = .current) -> String {
        let time = date.formatted(date: .omitted, time: .shortened)
        guard !calendar.isDate(date, inSameDayAs: now) else { return time }
        return "\(date.formatted(.dateTime.month(.abbreviated).day())), \(time)"
    }

    /// The row's line after the place: the kind, then when.
    static func detail(_ entry: MCPTrail.Entry, now: Date = Date()) -> String {
        "\(kind(entry.kind)) \u{00B7} \(when(entry.at, now: now))"
    }

    /// The place a row names, as a sidebar row names it (unquoted, the Open
    /// list's register): its title, else its noun; a saved version says whose;
    /// Home is a place-name.
    static func place(_ target: MCPShowTarget, title: String?) -> String {
        switch target {
        case .note, .takes, .lens, .compare: return title ?? "a note"
        case .version: return title.map { "a saved version of \($0)" } ?? "a saved version"
        case .book: return title ?? "a book"
        case .wing(let wingID, let name, _): return wingID.isEmpty ? "Home" : name
        }
    }

    /// The row's text door's help: where it goes.
    static func openHelp(_ entry: MCPTrail.Entry) -> String {
        "Go to \(place(entry.target, title: entry.title)) \u{2014} where \(entry.clientName)\u{2019}s "
            + (isAsk(entry) ? "ask" : "change") + " landed"
    }

    /// The symbol door's help.
    static func detailsHelp(_ entry: MCPTrail.Entry) -> String {
        "What \(entry.clientName) asked or did here"
    }

    // MARK: - Her hand on the section (VX-874; P-874-4 — QUESTIONS #264)

    /// The row's ✕ and its right-click item (`.mcpDismissTrailEntry`).
    static let dismissVerb = "Dismiss"
    /// The ✕'s help: the row goes, nothing else (rail (b)).
    static let dismissHelp = "Take this off the list \u{2014} nothing else changes"
    /// The right-click item on every row and header (`.mcpClearTrail`).
    static let clearVerb = "Clear All"
    /// What the dial's right-click twin is called on a header
    /// (`.mcpSetTrailDial`) — the pane's own title.
    static var dialVerb: String { MCPPaneCopy.trailDialTitle }

    // MARK: - A whole client group folds (VX-904)

    /// The header's fold glyph — the Shortcuts tab's pair (▾ open, ▸ folded),
    /// the app's one fold idiom.
    static func foldGlyph(folded: Bool) -> String { folded ? "\u{25B8}" : "\u{25BE}" }

    /// The header's hover — the Shortcuts tab's "Fold ‹X›" / "Show ‹X›"
    /// grammar, naming the CLIENT (F-902 (i): two groups may share a heading,
    /// so the hover tells them apart).
    static func foldHelp(client: String, folded: Bool) -> String {
        folded ? "Show \(client)\u{2019}s rows" : "Fold \(client)\u{2019}s rows"
    }

    // MARK: - The details popover (client · when · kind of act · target)

    static func detailsWhen(_ entry: MCPTrail.Entry, now: Date = Date()) -> String {
        "Came in \(Calendar.current.isDate(entry.at, inSameDayAs: now) ? "at " : "")\(when(entry.at, now: now))"
    }

    /// What kind of act it was: a navigation ask, or a write and which operation.
    static func detailsAct(_ entry: MCPTrail.Entry) -> String {
        switch entry.act {
        case .show(let request):
            return "A navigation ask: it asked to show you \(MCPShowOfferCopy.thing(request))."
        case .write(let receipt):
            return "A write: it \(MCPReceiptCopy.actPhrase(receipt))."
        }
    }

    /// What it targeted.
    static func detailsTarget(_ entry: MCPTrail.Entry) -> String {
        let named = entry.title.map { "\u{201C}\($0)\u{201D}" }
        switch entry.target {
        case .note, .takes, .lens: return "Target: \(named.map { "the note \($0)" } ?? "a note")"
        case .compare(_, let peerIDs):
            return "Target: \(named.map { "the note \($0)" } ?? "a note") beside \(peerIDs.count) "
                + (peerIDs.count == 1 ? "other note" : "other notes") + " in Compare"
        case .version: return "Target: \(named.map { "a saved version of \($0)" } ?? "a saved version")"
        case .book: return "Target: \(named.map { "the book \($0)" } ?? "a book")"
        case .wing(let wingID, let name, _):
            return "Target: " + (wingID.isEmpty ? "the Home wing" : "the wing \u{201C}\(name)\u{201D}")
        }
    }

    /// Where the row stands (an ask's offer, or what opened it) — said only
    /// for an ask; a write's row is its act.
    static func detailsState(_ entry: MCPTrail.Entry) -> String? {
        guard isAsk(entry) else { return nil }
        switch entry.kind {
        case .shown: return "Offered to you; not opened yet."
        case .opened: return "Opened."
        case .edited: return nil
        }
    }

    /// A row that gathers several requests says how many (P-809-14 — one row
    /// per place).
    static func detailsCount(_ entry: MCPTrail.Entry) -> String? {
        entry.count > 1 ? "The newest of \(entry.count) requests here this session." : nil
    }

    private static func isAsk(_ entry: MCPTrail.Entry) -> Bool {
        if case .show = entry.act { return true }
        return false
    }
}


/// **THE ACTIVITY FACE's coalescing** (R-13n-10: the list stays legible at
/// length): consecutive log rows by one client, of one act, on one target,
/// with one outcome, read as ONE line with a count — the mockup's "added 3
/// takes to …". Pure: the rows in, newest first; the lines out.
nonisolated enum MCPActivityFace {
    struct Line: Equatable, Identifiable, Sendable {
        /// The newest row's id (stable while the run grows older).
        let id: Int64
        let clientName: String
        let act: String
        let targetKind: String?
        let targetID: String?
        let targetTitle: String?
        let allowed: Bool
        let count: Int
        /// The newest row's stamp.
        let at: String
    }

    static func lines(_ rows: [MCPActivityRow]) -> [Line] {
        var lines: [Line] = []
        for row in rows {
            if let last = lines.last, last.clientName == row.clientName, last.act == row.act,
               last.targetID == row.targetID, last.targetKind == row.targetKind, last.allowed == row.allowed {
                lines[lines.count - 1] = Line(
                    id: last.id, clientName: last.clientName, act: last.act, targetKind: last.targetKind,
                    targetID: last.targetID, targetTitle: last.targetTitle ?? row.targetTitle,
                    allowed: last.allowed, count: last.count + 1, at: last.at)
            } else {
                lines.append(Line(
                    id: row.id, clientName: row.clientName, act: row.act, targetKind: row.targetKind,
                    targetID: row.targetID, targetTitle: row.targetTitle, allowed: row.allowed,
                    count: 1, at: row.at))
            }
        }
        return lines
    }
}
