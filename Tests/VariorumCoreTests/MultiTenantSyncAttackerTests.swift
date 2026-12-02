import CryptoKit
import Dependencies
import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The two-user suite's WIRE arm: no ownership-change instruction exists on
/// the wire (arm 9). The protection road's attacker promise is pinned in
/// `Tests/VariorumCoreTests/Protection/Scenario/Promises.swift` (THE
/// ATTACKER over every device × posture).
extension MultiTenantSyncTests {

    // MARK: - (9) No ownership-change instruction on the wire

    /// ARM 9 — NO OWNERSHIP-CHANGE INSTRUCTION EXISTS ON THE WIRE: the
    /// client's RPC request set, the transport protocols' requirements and
    /// the deployed function set are asserted BY NAME — none moves rows
    /// between owners, none takes an owner parameter (the push/pull stamp
    /// `auth.uid()`); the only road between partitions is arm 8's LOCAL
    /// re-stamp + a push under the other account's own gate. A text pin over
    /// the sources (the `AuthRLSDDLTests` precedent), so a road that grew
    /// back would announce itself by name.
    @Test func noOwnershipChangeInstructionExistsOnTheWire() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        func source(_ relative: String) throws -> String {
            try String(contentsOf: root.appendingPathComponent(relative), encoding: .utf8)
        }
        func names(_ pattern: String, in text: String) throws -> Set<String> {
            let regex = try NSRegularExpression(pattern: pattern)
            let range = NSRange(text.startIndex..., in: text)
            return Set(regex.matches(in: text, range: range).compactMap { match in
                Range(match.range(at: 1), in: text).map { String(text[$0]) }
            })
        }

        // THE CLIENT's request set, exactly.
        let transport = try source("Sources/VariorumCore/Sync/SupabaseTransport.swift")
        let vaultClient = try source("Sources/VariorumCore/Crypto/KeyVaultClient.swift")
        let lifecycle = try source("Sources/VariorumCore/Auth/AccountLifecycle.swift")
        // `rpc("name", body:)` for the bodied calls; `send("name", payload:)`
        // for the schema-version probe — both are the transport's one road.
        var clientRPCs = try names(#"(?:rpc|send)\(\s*"([a-z_]+)""#, in: transport)
        clientRPCs.formUnion(try names(#"rest/v1/rpc/([a-z_]+)"#, in: vaultClient + lifecycle + transport))
        // `sync_visibility_horizon_ms` — the served A5 horizon (the
        // transport's `visibilityHorizonMillis`). Zero parameters, so the
        // forbidden-word scan below covers it like every other road.
        // 13y UNIT B: `sync_challenge` (the nonce mint — one int) and
        // `key_proof_enroll` (kp1/kp2/active_key_id) joined — the
        // challenge protocol's two roads; both scanned below like every
        // other, and the allowlist extends by EXACTLY them (UNIT A's
        // precedent: never a relaxation of the blanket scans).
        // VX-496 (VX-500 U1a, D-496): `sync_pull_remaining` joined — the
        // catch-up's row count, a READ under the pull's own gates
        // (`since_seq` + the gate's three; `maintenance/vx495-pull-keyset.sql`,
        // deployed AFTER the chain). Scanned below like every other; the
        // allowlist extends by exactly it.
        #expect(clientRPCs == [
            "sync_push", "sync_pull", "sync_schema_version",
            "sync_horizon", "sync_purge_ledger", "sync_purge_execute",
            "key_vault_update", "account_data_truncate", "account_purge",
            "sync_visibility_horizon_ms",
            "sync_challenge", "key_proof_enroll",
            "sync_pull_remaining",
        ], "the client's RPC set, by name — \(clientRPCs.sorted())")

        // THE TRANSPORT PROTOCOLS' requirements, exactly.
        let protocols = try source("Sources/VariorumCore/Sync/SyncTransport.swift")
        #expect(try names(#"\n\s*func ([a-zA-Z]+)\("#, in: protocols)
                == ["push", "pull", "schemaVersion", "syncHorizon", "purgeLedger", "executePurge",
                    "visibilityHorizonMillis",
                    // 13y UNIT B: the challenge surface's two requirements.
                    "fetchChallenges", "enrollKeyProof",
                    // VX-496: the optional count surface's one requirement (`SyncPullCountTransport`).
                    "pullRemaining"])
        let lifecycleProtocol = try #require(lifecycle.components(separatedBy: "public protocol AccountLifecycleProviding").dropFirst().first?
            .components(separatedBy: "\n}").first)
        #expect(try names(#"func ([a-zA-Z]+)\("#, in: lifecycleProtocol)
                == ["truncateAccountData", "purgeAccount", "fetchEntitlements"])

        // THE DEPLOYED function set: every client name exists server-side;
        // no function's NAME or PARAMETER LIST names an owner, a transfer,
        // a move, an adoption or a hand-over — the owner is `auth.uid()`.
        let sqlDir = root.appendingPathComponent("Server/supabase")
        var sqlFiles = try FileManager.default.contentsOfDirectory(at: sqlDir, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "sql" }.sorted { $0.lastPathComponent < $1.lastPathComponent }
        #expect(sqlFiles.count >= 11, "the numbered chain — the pin isn't vacuous")
        // VX-495/VX-496 (VX-500 U1a; the server-half ladder's F2): the maintenance artifacts that DEFINE functions
        // after the whole chain are read last, in deploy order, FROM THE ONE LIST `AuthRLSDDLTests.postChainFunctionArtifacts`
        // (the same module's single source of truth — `finalBody(of:)` reads past the chain through it too) — never
        // the maintenance folder wholesale, whose historical overlays (the pre-13x ladder guard, 13j's in-window
        // rename) would overwrite the chain's FINAL parameter lists with older ones.
        #expect(!AuthRLSDDLTests.postChainFunctionArtifacts.isEmpty, "the post-chain list — the appended scan isn't vacuous")
        for artifact in AuthRLSDDLTests.postChainFunctionArtifacts {
            sqlFiles.append(sqlDir.appendingPathComponent(artifact))
        }
        var deployed: [String: String] = [:]  // name → the LAST parameter list deployed
        let signature = try NSRegularExpression(pattern: #"create or replace function ([a-z_]+)\(([^)]*)\)"#)
        for file in sqlFiles {
            let text = try String(contentsOf: file, encoding: .utf8)
            for match in signature.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
                guard let name = Range(match.range(at: 1), in: text).map({ String(text[$0]) }),
                      let params = Range(match.range(at: 2), in: text).map({ String(text[$0]) }) else { continue }
                deployed[name] = params
            }
        }
        for rpc in clientRPCs {
            #expect(deployed[rpc] != nil, "\(rpc) is a deployed function")
        }
        let forbidden = ["owner", "transfer", "reassign", "move", "adopt", "handover", "hand_over"]
        for (name, params) in deployed {
            for word in forbidden {
                #expect(!name.contains(word), "no deployed function is named for \(word): \(name)")
                #expect(!params.lowercased().contains(word), "no deployed function takes a \(word) parameter: \(name)(\(params))")
            }
        }
        // The row's owner is the CALLER's — stamped from `auth.uid()` in the
        // push body, compared, never received.
        let sql11 = try source("Server/supabase/11_pre13x_postures.sql")
        #expect(sql11.contains("is distinct from") && sql11.contains("auth.uid()"),
                "the push guard reads the caller's uid — a payload never names another owner")
    }
}
