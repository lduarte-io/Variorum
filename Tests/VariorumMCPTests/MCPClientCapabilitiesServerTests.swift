import Darwin
import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// A CLIENT'S EXPERIMENTAL CAPABILITIES on the socket road (the record
// `notes/plans/vx-1387/unit-1-codex-handshake.md`). MCP spells each one as an
// OBJECT; the pinned SDK types them as strings and throws on an object, so an
// `initialize` that declares one correctly would answer -32603 and the
// connection would never be named. The door leaves the object entries out of
// the frame it replays to the SDK (`MCPHandshake.replayed`).
//
// The socket pins drive a real `MCPServerHost` with RAW lines and name nothing
// of the rule itself, so they compile on a tree without it.

/// Codex 0.179.0's own frames, captured from the installed client, byte for
/// byte (`notes/plans/vx-1387/probes/`). It sends each request after the answer
/// before it.
enum CapturedCodex {
    static let discover = #"{"jsonrpc":"2.0","id":0,"method":"server/discover","params":{"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientInfo":{"name":"codex-mcp-client","title":"Codex","version":"0.179.0"},"io.modelcontextprotocol/clientCapabilities":{"experimental":{"codex/auth-change":{}},"extensions":{"codex/connection-lease":{}},"elicitation":{"form":{},"url":{}}}}}}"#
    static let initialize = #"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{"experimental":{"codex/auth-change":{}},"extensions":{"codex/connection-lease":{}},"elicitation":{"form":{},"url":{}}},"clientInfo":{"name":"codex-mcp-client","title":"Codex","version":"0.179.0"}}}"#
    static let initialized = #"{"jsonrpc":"2.0","method":"notifications/initialized"}"#
    static let listTools = #"{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{"_meta":{"progressToken":0}}}"#
    /// Its `initialize` when it only checks a server's status: nothing experimental.
    static let statusCheck = #"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{"elicitation":{"form":{},"url":{}}},"clientInfo":{"name":"codex-mcp-client","title":"Codex","version":"0.179.0"}}}"#
    static let name = "codex-mcp-client"

    /// Its `tools/call`, the captured shape, aimed at `read_note`.
    static func readNote(_ noteID: String, id: Int = 3) -> String {
        #"{"jsonrpc":"2.0","id":\#(id),"method":"tools/call","params":{"_meta":{"threadId":"01a29d5d-60c5-7982-9a47-be591e61bee6","progressToken":1},"name":"read_note","arguments":{"note_id":"\#(noteID)"}}}"#
    }

    /// Its `initialize` with `capabilities` in place of its own.
    static func initialize(capabilities: String) -> String {
        #"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":\#(capabilities),"clientInfo":{"name":"codex-mcp-client","title":"Codex","version":"0.179.0"}}}"#
    }
}

private func errorOf(_ answer: [String: Any]?) -> (code: Int?, message: String?) {
    let error = answer?["error"] as? [String: Any]
    return (error?["code"] as? Int, error?["message"] as? String)
}

private func result(_ answer: [String: Any]?) -> [String: Any]? { answer?["result"] as? [String: Any] }

private func toolNames(_ answer: [String: Any]?) -> [String]? {
    (result(answer)?["tools"] as? [[String: Any]])?.compactMap { $0["name"] as? String }
}

private func said(_ answer: [String: Any]?) -> String {
    (result(answer)?["content"] as? [[String: Any]])?.compactMap { $0["text"] as? String }.joined() ?? ""
}

/// A note her grant reaches, and Codex set up and approved to read it.
private func approvedCodex(_ h: ServerHarness) async throws -> String {
    let note = try h.operations.createPost(title: "the dunes")
    _ = try h.operations.newBlock(in: note.id, text: "marram on the dunes", registeringUndo: false)
    let first = try await h.connect(as: CapturedCodex.name)
    _ = try h.approve(CapturedCodex.name, .init(rung: .read, scopeKind: .note, scopeID: note.id, duration: .always))
    await h.hangUp(first)
    #expect(try await h.eventually { h.host.connectedClientNames.isEmpty })
    return note.id
}

@Suite("A client's experimental capabilities on the socket road", .serialized)
struct MCPClientCapabilitiesServerTests {
    // MARK: - Codex's own handshake, on every road that reaches the SDK

    /// The captured conversation in Codex's order: the probe, its `initialize`
    /// ANSWERED (never -32603), the tools, a note read. The door's answer about
    /// itself declares its tools and nothing experimental — how MCP says a
    /// server does not support one.
    @Test func codexsCapturedHandshakeFinishesAndServes() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let noteID = try await approvedCodex(h)
            let socket = try RawSocket(h)
            defer { socket.close() }
            socket.send(preamble: try h.setupKey(for: CapturedCodex.name), CapturedCodex.discover)
            let probe = await socket.next()
            #expect(probe?["id"] as? Int == 0 && errorOf(probe).code == -32601, "\(String(describing: probe))")

            socket.send(CapturedCodex.initialize)
            let initialized = await socket.nextResponse()
            #expect(initialized?["id"] as? Int == 1)
            let answer = try #require(result(initialized), "the initialize is answered: \(String(describing: initialized))")
            #expect(answer["protocolVersion"] as? String == "2025-06-18")
            #expect((answer["serverInfo"] as? [String: Any])?["name"] as? String == VariorumMCP.serverName)
            #expect(answer["capabilities"] as? NSDictionary == ["tools": ["listChanged": true]] as NSDictionary,
                    "the door's own capabilities, unchanged: \(String(describing: answer["capabilities"]))")

            socket.send(CapturedCodex.initialized, CapturedCodex.listTools)
            let listed = await socket.nextResponse()
            #expect(listed?["id"] as? Int == 2 && toolNames(listed)?.contains("read_note") == true, "\(String(describing: listed))")
            socket.send(CapturedCodex.readNote(noteID))
            let read = await socket.nextResponse()
            #expect(read?["id"] as? Int == 3 && said(read).contains("marram on the dunes"), "\(String(describing: read))")
            #expect(try await h.eventually { h.host.connectedClientNames == [CapturedCodex.name] })
        }
    }

    /// A connection HELD while the library is locked: its `initialize` is
    /// answered then, and the same connection is served after the unlock.
    @Test func codexArrivingWhileTheLibraryIsLockedIsAnsweredThenServed() async throws {
        let h = try ServerHarness(lockable: true)
        defer { h.tearDown() }
        try await h.within {
            let noteID = try await approvedCodex(h)
            #expect(h.host.suspend())
            try h.lockStore()

            let socket = try RawSocket(h)
            defer { socket.close() }
            socket.send(preamble: try h.setupKey(for: CapturedCodex.name), CapturedCodex.initialize)
            let initialized = await socket.nextResponse()
            #expect(initialized?["id"] as? Int == 1 && result(initialized) != nil, "answered while held: \(String(describing: initialized))")
            socket.send(CapturedCodex.initialized, CapturedCodex.readNote(noteID, id: 7))
            let locked = await socket.nextResponse()
            #expect(said(locked) == MCPLockedLibrary.words, "\(String(describing: locked))")

            try h.unlockStore()
            #expect(await h.host.resume(executor: SeededExecutor(operations: h.writeOperations)) == .resumed)
            #expect(try await h.eventually { h.host.connectedClientNames == [CapturedCodex.name] }, "admitted at the resume")
            socket.send(CapturedCodex.readNote(noteID, id: 8))
            let read = await socket.nextResponse()
            #expect(said(read).contains("marram on the dunes"), "\(String(describing: read))")
        }
    }

    /// A setup WAITING for her OK (an any-client copy under the approved name):
    /// its `initialize` is answered with a connection request's face, and her
    /// Allow serves the same connection.
    @Test func codexsWaitingSetupIsAnsweredThenServedAtHerAllow() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let noteID = try await approvedCodex(h)
            let socket = try RawSocket(h)
            defer { socket.close() }
            socket.send(preamble: try h.operations.mintMCPSetupKey(), CapturedCodex.initialize)
            let initialized = await socket.nextResponse()
            #expect(initialized?["id"] as? Int == 1 && result(initialized) != nil, "answered while waiting: \(String(describing: initialized))")
            socket.send(CapturedCodex.initialized, CapturedCodex.readNote(noteID, id: 7))
            let pending = await socket.nextResponse()
            #expect(said(pending) == MCPRefusalCopy.words(.clientPending, .note), "\(String(describing: pending))")

            let request = try #require(try await h.database.read { try Queries.mcpRebindRequests($0) }.first)
            #expect(request.clientName == CapturedCodex.name && request.version == "0.179.0")
            _ = try h.operations.allowMCPRebind(request.id)
            socket.send(CapturedCodex.readNote(noteID, id: 8))
            let read = await socket.nextResponse()
            #expect(said(read).contains("marram on the dunes"), "\(String(describing: read))")
        }
    }

    // MARK: - What is read behind the initialize

    /// Frames in the SAME WRITE behind Codex's `initialize`, the last one torn
    /// in half: each reaches the session whole. The `initialized` is heard once,
    /// the list and the ping are answered on their own ids.
    @Test func whatIsPipelinedBehindCodexsInitializeIsServedWhole() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            _ = try await approvedCodex(h)
            let heard = LockIsolated<[MCPAnnounceGate.Event]>([])
            h.host.gateEventProbe = { _, event in heard.withValue { $0.append(event) } }
            let socket = try RawSocket(h)
            defer { socket.close() }
            let ping = #"{"jsonrpc":"2.0","id":"torn-ping","method":"ping"}"# + "\n"
            let torn = ping.index(ping.startIndex, offsetBy: 20)
            var bytes = MCPPreamble.line(key: try h.setupKey(for: CapturedCodex.name))
            for frame in [CapturedCodex.discover, CapturedCodex.initialize, CapturedCodex.initialized, CapturedCodex.listTools] {
                bytes.append(Data((frame + "\n").utf8))
            }
            bytes.append(Data(ping[..<torn].utf8))
            _ = MCPShim.writeAll(socket.fd, bytes)

            // The SDK answers requests side by side, so the answers are taken by id.
            var answered: [String: [String: Any]] = [:]
            for _ in 0..<3 {
                guard let response = await socket.nextResponse() else { break }
                answered["\(response["id"] ?? "nil")"] = response
            }
            #expect(Set(answered.keys) == ["0", "1", "2"], "one answer each: \(answered.keys)")
            #expect(result(answered["1"])?["serverInfo"] != nil, "the initialize answered: \(String(describing: answered["1"]))")
            #expect(toolNames(answered["2"]) != nil, "the list answered: \(String(describing: answered["2"]))")

            _ = MCPShim.writeAll(socket.fd, Data(ping[torn...].utf8))
            let pong = await socket.nextResponse()
            #expect(pong?["id"] as? String == "torn-ping" && result(pong)?.isEmpty == true, "\(String(describing: pong))")
            #expect(heard.value.filter { $0 == .clientInitialized }.count == 1, "the notification reached the session once")
        }
    }

    // MARK: - The other shapes

    /// A STRING entry is one the SDK holds: accepted alone, and beside an
    /// object entry.
    @Test func aStringEntryIsAcceptedAloneAndBesideAnObject() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        for capabilities in [#"{"experimental":{"a":"b"}}"#, #"{"experimental":{"a":"b","c":{"d":1}}}"#] {
            let answer = try await first(h, CapturedCodex.initialize(capabilities: capabilities))
            #expect(answer?["id"] as? Int == 1 && result(answer)?["serverInfo"] != nil, "\(capabilities): \(String(describing: answer))")
        }
    }

    /// The answer carries the id the client sent, one shaped like a data URL
    /// included.
    @Test func theAnswerCarriesTheIDAsItWasSent() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        for id in ["one", "data:,one", "data:text/plain;base64,b25l"] {
            let answer = try await first(h, CapturedCodex.initialize.replacingOccurrences(of: #""id":1"#, with: "\"id\":\"\(id)\""))
            #expect(answer?["id"] as? String == id && result(answer)?["serverInfo"] != nil, "\(id): \(String(describing: answer))")
        }
    }

    /// What MCP does not allow is still the SDK's to refuse, on the request's
    /// own id — an entry of another shape, a field that is no object, and any
    /// other fault, Codex's own entry beside it or not.
    @Test func malformedInitializesAreStillRefused() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        let codexs = #""experimental":{"codex/auth-change":{}}"#
        let malformed: [(String, String)] = [
            ("an entry that is true", CapturedCodex.initialize(capabilities: #"{"experimental":{"a":true}}"#)),
            ("an entry that is a number", CapturedCodex.initialize(capabilities: #"{"experimental":{"a":1}}"#)),
            ("an entry that is an array", CapturedCodex.initialize(capabilities: #"{"experimental":{"a":[]}}"#)),
            ("an entry that is null", CapturedCodex.initialize(capabilities: #"{"experimental":{"a":null}}"#)),
            ("true beside an object", CapturedCodex.initialize(capabilities: #"{"experimental":{"codex/auth-change":{},"a":true}}"#)),
            ("the field an array", CapturedCodex.initialize(capabilities: #"{"experimental":[]}"#)),
            ("the field an array of objects", CapturedCodex.initialize(capabilities: #"{"experimental":[{}]}"#)),
            ("the field a string", CapturedCodex.initialize(capabilities: #"{"experimental":"a"}"#)),
            ("the field a number", CapturedCodex.initialize(capabilities: #"{"experimental":5}"#)),
            ("capabilities an array", CapturedCodex.initialize(capabilities: "[]")),
            ("roots.listChanged a string", CapturedCodex.initialize(capabilities: #"{\#(codexs),"roots":{"listChanged":"yes"}}"#)),
            ("protocolVersion a number", CapturedCodex.initialize.replacingOccurrences(of: #""2025-06-18""#, with: "5")),
            ("clientInfo without a version", CapturedCodex.initialize.replacingOccurrences(of: #","version":"0.179.0""#, with: "")),
        ]
        for (label, frame) in malformed {
            let answer = try await first(h, frame)
            #expect(answer?["id"] as? Int == 1 && errorOf(answer).code == -32603, "\(label): \(String(describing: answer))")
        }
    }

    /// The door's own refusals answer Codex's request as they answer anyone's:
    /// another client's key, the one sentence; a name holding a null character,
    /// its own.
    @Test func theDoorsOwnRefusalsReadTheRequestAsItCame() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            _ = try await approvedCodex(h)
            let others = try h.setupKey(for: "claude-code")
            await h.hangUp(try await h.connect(as: "claude-code"))
            let withStringID = CapturedCodex.initialize.replacingOccurrences(of: #""id":1"#, with: #""id":"one""#)
            let refused = try await first(h, withStringID, key: others)
            #expect(refused?["id"] as? String == "one" && errorOf(refused).code == MCPShim.refusalCode)
            #expect(errorOf(refused).message == MCPHandshake.refusal, "\(String(describing: refused))")

            let nullName = CapturedCodex.initialize.replacingOccurrences(of: #""name":"codex-mcp-client""#, with: #""name":"codex\u0000""#)
            let unnamed = try await first(h, nullName)
            #expect(unnamed?["id"] as? Int == 1 && errorOf(unnamed).code == MCPShim.refusalCode)
            #expect(errorOf(unnamed).message != MCPHandshake.refusal, "\(String(describing: unnamed))")
        }
    }

    /// The first answer a fresh connection hears to `frame`, behind Codex's
    /// setup key unless another is given.
    private func first(_ h: ServerHarness, _ frame: String, key: String? = nil) async throws -> [String: Any]? {
        let socket = try RawSocket(h)
        defer { socket.close() }
        socket.send(preamble: try key ?? h.setupKey(for: CapturedCodex.name), frame)
        return await socket.next()
    }
}

@Suite("A client's experimental capabilities: the frame the SDK is handed (pure)")
struct MCPReplayedFrameTests {
    /// A frame's meaning as text, its keys sorted (so `true` is never `1`).
    private func canonical(_ frame: Data) throws -> String {
        let object = try JSONSerialization.jsonObject(with: frame)
        return String(decoding: try JSONSerialization.data(withJSONObject: object, options: [.sortedKeys]), as: UTF8.self)
    }

    /// With no entry to leave out the SAME BYTES come back: every client that
    /// declares none, a string entry, every malformed shape, and any frame that
    /// is no `initialize`, whatever it carries.
    @Test func aFrameWithNothingToLeaveOutIsTheSameBytes() {
        let frames = [
            CapturedClaudeCode.initialize, CapturedCodex.statusCheck,
            AnnounceRawClient.initialize("any", id: 4),
            CapturedCodex.initialize(capabilities: #"{"experimental":{"a":"b"}}"#),
            CapturedCodex.initialize(capabilities: #"{ "experimental" : {} }"#),
            CapturedCodex.initialize(capabilities: #"{"experimental":null}"#),
            CapturedCodex.initialize(capabilities: "null"),
            CapturedCodex.initialize(capabilities: "[]"),
            CapturedCodex.initialize(capabilities: #"{"experimental":[{}]}"#),
            CapturedCodex.initialize(capabilities: #"{"experimental":"a"}"#),
            CapturedCodex.initialize(capabilities: #"{"experimental":5}"#),
            CapturedCodex.initialize(capabilities: #"{"experimental":{"a":true,"b":1,"c":[{}],"d":null}}"#),
            #"{"jsonrpc":"2.0","id":1,"method":"initialize"}"#,
            CapturedCodex.initialize.replacingOccurrences(of: #""method":"initialize""#, with: #""method":"tools/list""#),
            "[\(CapturedCodex.initialize)]", CapturedCodex.discover, CapturedCodex.listTools, "not json", "",
        ]
        for frame in frames {
            let bytes = Data(frame.utf8)
            #expect(MCPHandshake.replayed(bytes) == bytes, "\(frame)")
        }
    }

    /// Codex's request reaches the SDK with its one experimental entry gone and
    /// everything else equal.
    @Test func codexsRequestLosesItsExperimentalEntryAndNothingElse() throws {
        let expected = CapturedCodex.initialize.replacingOccurrences(of: #"{"codex/auth-change":{}}"#, with: "{}")
        #expect(expected != CapturedCodex.initialize)
        #expect(try canonical(MCPHandshake.replayed(Data(CapturedCodex.initialize.utf8))) == canonical(Data(expected.utf8)))
    }

    /// Only the entries that are objects leave — an empty one, a nested one —
    /// and what stands beside them stays: a string, a malformed entry for the
    /// SDK to refuse, unknown capabilities, unknown parameters, the text as
    /// written, and the id, a number or a string — one shaped like a data URL
    /// too, which the SDK's `Value` would write back in base64.
    @Test func onlyObjectEntriesLeaveAndEverythingElseIsEqual() throws {
        for id in ["1", "0", "-7", "9007199254740993", #""one""#, #""data:,one""#, "null"] {
            func frame(_ experimental: String) -> Data {
                Data(#"""
                    {"id":\#(id),"method":"initialize","params":{"_meta":{"n":1.5,"deep":[{"a":{}},null,false]},"capabilities":\#
                    {"experimental":\#(experimental),"extensions":{"x":{"y":{}}},"roots":{"listChanged":true},"sampling":{}},\#
                    "clientInfo":{"name":"caf\u00e9 \u201cx\u201d / \"y\"","version":"1"},"protocolVersion":"2025-11-25"},"jsonrpc":"2.0"}
                    """#.utf8)
            }
            let sent = frame(#"{"empty":{},"kept":"text","nested":{"a":{"b":[1]}},"flag":true,"list":[{}]}"#)
            let left = frame(#"{"kept":"text","flag":true,"list":[{}]}"#)
            #expect(try canonical(MCPHandshake.replayed(sent)) == canonical(left), "id \(id)")
        }
    }
}
