import Darwin
import Foundation
import MCP
import VariorumCore
import VariorumMCPSocket

/// **A CONNECTION's HANDSHAKE** (R-VX168-1). Before the MCP SDK sees a byte,
/// the session reads the connection's opening: the shim's PREAMBLE line when there is one
/// (`MCPPreamble` — the setup key), then the client's `initialize` frame (past
/// any pre-initialize traffic — VX-180, below). The session decides the
/// connection once, through
/// `Operations.admitMCPConnection` (the pure `MCPSetupKeyRule` inside one
/// transaction): refused, it answers that frame with ONE honest JSON-RPC
/// error — the shim's own refusal shape — and the connection closes; admitted,
/// the frame is REPLAYED into the transport (`replayed`), so the SDK serves the
/// connection from that frame on.
///
/// **THE PRE-INITIALIZE WINDOW** (`notes/plans/fixes/vx-180-discover-probe.md`).
/// A client may speak BEFORE its `initialize`: Claude Code 2.1.296 pipelines a `server/discover` request
/// ahead of it on every connection, and MCP's lifecycle lets any client ping
/// first. So the opening read does not take the first frame on trust: a
/// REQUEST for any other method is answered on its own id — `-32601` "Method
/// not found" (a `ping`, the empty result its utility requires) — a
/// NOTIFICATION is skipped (JSON-RPC answers none), and the read moves to the
/// next frame. Each answer is written BEFORE the next read blocks, so a client
/// that waits for it before sending `initialize` is never deadlocked. The
/// window is BOUNDED (`preInitializeLimit` frames); the frame past it — and
/// any frame that is no request or notification at all — is the opening's
/// frame, and a non-`initialize` one meets the one refusal. The window
/// answers the same bytes whatever the connection presented, so it is no
/// oracle; it decides nothing — the admission still
/// decides once, on the `initialize` frame's name and the preamble's key.
///
/// VX-952: the opening is read in chunks
/// (`MCPOpeningWindow.Reader`), and every byte read past its frame is the
/// opening's `leftover` — the transport's to start with, byte for byte, so a
/// frame pipelined behind the `initialize` reaches the SDK exactly as sent.
enum MCPHandshake {
    /// What a connection opened with.
    struct Opening: Equatable, Sendable {
        /// The key the preamble presented; nil = no preamble (a bare shim).
        let presentedKey: String?
        /// The opening's frame, its newline removed: the `initialize` — or,
        /// when none came inside the pre-initialize window, the frame that
        /// ended it (VX-180), which the admission then refuses.
        let firstFrame: Data
        /// VX-952: every byte the opening's reader read past `firstFrame`'s
        /// newline, in order — whole frames a client pipelined behind its
        /// `initialize`, and the start of the next one. The transport yields
        /// it before its first read (`MCPSocketTransport`'s `leftover`); a
        /// refusal or the over-cap answer ends the connection and drops it.
        var leftover = Data()
    }

    /// The longest opening line read — `MCPOpeningWindow.lineLimit` (1 MiB):
    /// a line past it is no honest client's, and it is ANSWERED
    /// (`overLimitRefusal`, on `id: null`) before the connection ends
    /// (VX-184).
    static let lineLimit = MCPOpeningWindow.lineLimit
    /// Blank lines skipped before the opening — `MCPOpeningWindow.blankLimit`.
    static let blankLimit = MCPOpeningWindow.blankLimit
    /// **The pre-initialize window's bound** (VX-180) —
    /// `MCPOpeningWindow.limit`: at most this many requests and notifications
    /// are answered or skipped before `initialize`; the next frame is the
    /// opening's whatever it is. The number: P-VX180-1.
    static let preInitializeLimit = MCPOpeningWindow.limit

    /// JSON-RPC 2.0's code for a method the server does not serve — the
    /// window's answer to every pre-initialize request but `ping`.
    static let methodNotFoundCode = MCPOpeningWindow.methodNotFoundCode
    /// JSON-RPC 2.0's own message for that code.
    static let methodNotFoundMessage = MCPOpeningWindow.methodNotFoundMessage

    /// **The ONE sentence every refused connection hears** — the same for a
    /// missing key, a key never issued, another name's key and a name bound
    /// to another key (no oracle; her Activity list speaks precisely).
    /// Technical register (P-13n-1, inside the door); provider-neutral; no
    /// pronouns on the wire; the words P-VX168-U1-4. It names no
    /// deny-and-approve step, since a fresh setup re-binds an approved name
    /// (R-VX184-5).
    static let refusal =
        "Variorum refused this connection: it needs the setup key from this client's own setup. In "
        + "Variorum, copy a fresh setup from Settings \u{25B8} MCP \u{25B8} Connect a client, run it, and "
        + "reconnect."

    /// **The REPLACED key's own sentence** (R-VX184-5): heard ONLY by a
    /// connection presenting the key a newer setup replaced under the name it
    /// claims — it tells that key's holder its own key's history and nothing
    /// about any other key or name, so it opens no oracle. The words
    /// P-VX198-2.
    static let replacedRefusal =
        "Variorum refused this connection: a newer setup replaced this one. Run this client's setup "
        + "again \u{2014} copy a fresh one from Settings \u{25B8} MCP \u{25B8} Connect a client \u{2014} "
        + "and reconnect."

    /// The sentence a refusal speaks: the replaced key's own, else the one.
    static func refusal(for reason: MCPSetupKeyRule.Refusal) -> String {
        reason == .replaced ? replacedRefusal : refusal
    }

    /// **The STORE-ERROR sentence**: the admission's store
    /// threw, so the connection fails CLOSED — but the answer must not be the
    /// key advice above (a correctly keyed client told to re-copy its setup
    /// would rotate a good key for nothing). A store error is orthogonal to
    /// key standing, so a distinct sentence is no oracle. Nothing is logged
    /// for this arm: the store it would log to is the one that failed. The
    /// words are P-VX168-U1-4's family.
    static let storeErrorRefusal =
        "Variorum couldn't check this connection \u{2014} try again."

    /// **The OVER-LIMIT sentences** (VX-184): a line ran past a cap before its newline, so its id cannot
    /// be read — the answer rides `id: null` (JSON-RPC 2.0's rule when the id
    /// cannot be detected), in the door's refusal shape (`MCPShim.refusalCode`),
    /// and the connection then closes. Before admission nothing was decided —
    /// the admission never ran — so the answer is the same for every
    /// connection: no oracle.
    static func overLimitRefusal(limit: Int, beforeInitialize: Bool) -> String {
        let size = "\(limit >> 20) MiB (\(grouped(limit)) bytes)"
        return beforeInitialize
            ? "Variorum closed this connection: a message before initialize ran past \(size)."
            : "Variorum closed this connection: a message ran past \(size), the most one message may "
                + "carry. Send smaller messages and reconnect."
    }

    /// The opening's over-limit answer, framed (`id: null`).
    static var overLimitResponse: Data {
        MCPShim.refusalResponse(
            toFirstLine: Data(), message: overLimitRefusal(limit: lineLimit, beforeInitialize: true))
    }

    /// 1048576 → "1,048,576" (fixed grouping — no locale on the wire).
    private static func grouped(_ value: Int) -> String {
        let digits = Array(String(value))
        var out = ""
        for (index, digit) in digits.enumerated() {
            if index > 0, (digits.count - index) % 3 == 0 { out.append(",") }
            out.append(digit)
        }
        return out
    }

    /// Read the opening on its OWN thread (blocking reads — and the window's
    /// small answers — never hold a cooperative-pool thread). nil when the
    /// connection ends (or a line overruns `lineLimit`, or a window answer
    /// cannot be written) before the opening's frame arrives.
    static func opening(fd: Int32) async -> Opening? {
        guard case .opened(let opening) = await openingOutcome(fd: fd) else { return nil }
        return opening
    }

    /// The same read, its ending told apart (VX-184: the session answers an
    /// over-limit opening before it closes).
    static func openingOutcome(fd: Int32) async -> OpeningRead {
        await withCheckedContinuation { continuation in
            let reader = Thread { continuation.resume(returning: readOpeningOutcome(fd: fd)) }
            reader.name = "variorum.mcp.handshake"
            reader.start()
        }
    }

    /// How an opening read ended (VX-184 — the over-limit arm told apart,
    /// so it can be answered).
    enum OpeningRead: Equatable, Sendable {
        case opened(Opening)
        /// EOF or error first (or a window answer that could not be written).
        case ended
        /// A line ran past `lineLimit` before its newline.
        case overLimit
    }

    /// The blocking read over ONE descriptor — no store, no state; it also
    /// WRITES to that descriptor, and only the pre-initialize window's fixed
    /// answers, each before the next read. The window is
    /// `MCPOpeningWindow`'s — the SAME read the shim's closed-app refusal
    /// runs — and one buffered reader reads it all; what it read past the
    /// frame is the opening's `leftover`. Pinned headless over
    /// a socket pair (and over a pipe where no frame asks for an answer).
    static func readOpeningOutcome(fd: Int32) -> OpeningRead {
        var reader = MCPOpeningWindow.Reader(fd)
        let first: Data
        switch reader.nextLine() {
        case .line(let line): first = line
        case .ended: return .ended
        case .overLimit: return .overLimit
        }
        let presentedKey: String?
        let start: Data
        switch MCPPreamble.classify(first) {
        case .frame:
            presentedKey = nil
            start = first
        case .preamble(let key):
            switch reader.nextLine() {
            case .line(let next): start = next
            case .ended: return .ended
            case .overLimit: return .overLimit
            }
            // A tag-only preamble presents NOTHING — the
            // connection is bare (`classify` stays honest about the line;
            // the nothing-key maps to no key here, so her Activity says
            // "without a setup key"). The shim never speaks an empty key;
            // only a hand-rolled client reaches this.
            presentedKey = key.isEmpty ? nil : key
        }
        // VX-180: the pre-initialize window — bounded; the frame past it is
        // the opening's, whatever it is.
        switch MCPOpeningWindow.read(startingWith: start, from: &reader, answeringOn: fd) {
        case .frame(let frame):
            return .opened(Opening(presentedKey: presentedKey, firstFrame: frame, leftover: reader.leftover))
        case .ended: return .ended
        case .overLimit: return .overLimit
        }
    }

    /// The opening, or nil when the connection ended or overran first (the
    /// over-cap refusal's read, and the VX-168/180 pins').
    static func readOpening(fd: Int32) -> Opening? {
        guard case .opened(let opening) = readOpeningOutcome(fd: fd) else { return nil }
        return opening
    }

    // MARK: - The pre-initialize window (VX-180) — `MCPOpeningWindow`'s

    /// What a frame read before `initialize` is, to the window.
    typealias WindowFrame = MCPOpeningWindow.Frame

    /// Classify one frame read inside the window (pure).
    static func windowFrame(_ frame: Data) -> WindowFrame { MCPOpeningWindow.classify(frame) }

    /// The window's answer to a REQUEST (pure; newline-framed).
    static func windowAnswer(toRequest frame: Data) -> Data { MCPOpeningWindow.answer(toRequest: frame) }

    /// The first frame as an `initialize` request: the name and version its
    /// `clientInfo` declared. nil when the frame is not one (a client must
    /// open with `initialize` — MCP's lifecycle).
    static func initialize(_ frame: Data) -> (name: String, version: String?)? {
        guard let object = try? JSONSerialization.jsonObject(with: frame) as? [String: Any],
              object["method"] as? String == "initialize",
              let params = object["params"] as? [String: Any],
              let info = params["clientInfo"] as? [String: Any],
              let name = info["name"] as? String
        else { return nil }
        return (name, info["version"] as? String)
    }

    /// **The opening's frame as the SDK is handed it** (pure): every opening
    /// goes to the SDK through this. MCP spells a client's EXPERIMENTAL
    /// capabilities as objects (`{ [key: string]: object }`); the pinned SDK
    /// types them as strings, so one object throws in its decoder, the whole
    /// `initialize` is answered -32603 and the connection is never named. Each
    /// entry whose value is an object is therefore left out. The client loses
    /// nothing by it: the door's own answer declares nothing experimental, which
    /// is how MCP says a server supports none.
    ///
    /// Everything else is the SDK's to judge as it came: a string entry stays,
    /// and an entry or a field of any other shape (malformed by MCP) is refused
    /// there. With nothing to leave out the SAME BYTES come back. A rewritten
    /// frame goes through the SDK's own `Value`, the round trip the SDK gives
    /// every request's parameters before it reads them. The id takes no such
    /// trip there and the answer must carry the one the client sent, so a text
    /// id is put back as it came (`Value` reads a text shaped like a data URL as
    /// data and writes it in base64). Only the replay is rewritten: what the
    /// door decides or answers from an opening reads the frame as it came. The
    /// trace: `notes/plans/vx-1387/unit-1-codex-handshake.md`.
    static func replayed(_ frame: Data) -> Data {
        guard case .object(var request)? = try? JSONDecoder().decode(Value.self, from: frame),
              request["method"] == .string(Initialize.name),
              case .object(var params)? = request["params"],
              case .object(var capabilities)? = params["capabilities"],
              case .object(let experimental)? = capabilities["experimental"]
        else { return frame }
        let kept = experimental.filter { entry in
            if case .object = entry.value { return false }
            return true
        }
        guard kept.count < experimental.count else { return frame }
        capabilities["experimental"] = .object(kept)
        params["capabilities"] = .object(capabilities)
        request["params"] = .object(params)
        if let sent = try? JSONDecoder().decode(TextID.self, from: frame) { request["id"] = .string(sent.id) }
        return (try? JSONEncoder().encode(Value.object(request))) ?? frame
    }

    /// A request's id where it is a text.
    private struct TextID: Decodable { let id: String }

    /// The refusal on the wire: the shim's shape, answering the first frame
    /// by its id (VX-198: in the sentence `reason` speaks).
    static func refusalResponse(toFirstFrame frame: Data, reason: MCPSetupKeyRule.Refusal? = nil) -> Data {
        MCPShim.refusalResponse(toFirstLine: frame, message: reason.map(refusal(for:)) ?? refusal)
    }
}
