import Foundation
import VariorumCore
import VariorumMCPSocket

/// **What the app tells a client as it ends its connection** (VX-762; the
/// words P-771-3). One
/// sentence per stop that has a reason, sent as the connection's last line
/// (`MCPCloseLine`) and said by the shim on the client's stderr — the client's
/// MCP log, never the protocol. Provider-neutral beyond the command (O-4's net
/// bans names, not "/mcp" — VX-640). These are the CLIENT's words: the
/// Activity log's lines for the same ends (`MCPConnectionEnd`, the pane's own
/// words) are untouched by them.
enum MCPCloseWords {
    /// Her switch OFF (Settings ▸ MCP).
    static let serverOff =
        "Variorum's MCP server was turned off, so it closed this connection — reconnect with /mcp once it's on again."

    /// The library closed on a road the server does not survive (another
    /// library opened in its place, an unnamed road — `MCPDoor.detach`), or a
    /// lock met a server that was not running. A running server survives a lock
    /// and a re-keying reopen of the same library, and says nothing (VX-818).
    static let libraryClosed =
        "Variorum's library locked or closed, so it closed this connection — reconnect with /mcp once it's open again."

    /// The app quit. This line is the client's; the quit still writes no
    /// Activity line (P-VX394-5).
    static let quit = "Variorum quit, so it closed this connection — reconnect with /mcp once it's open again."

    /// The words for a stop that ended a connection for `end` — nil for the ends
    /// that are not a stop's (the client's own close, a message over the cap).
    static func words(for end: MCPConnectionEnd) -> String? {
        switch end {
        case .serverOff: serverOff
        case .libraryClosed: libraryClosed
        case .clientClosed, .overLimit: nil
        }
    }

    /// The close line for `end`'s stop, framed (`MCPCloseLine.line`).
    static func line(for end: MCPConnectionEnd) -> Data? { words(for: end).flatMap(MCPCloseLine.line) }

    /// The quit's close line, framed.
    static var quitLine: Data? { MCPCloseLine.line(quit) }
}
