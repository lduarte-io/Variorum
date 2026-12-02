//
//  CaptureMicrosyntax.swift
//  Variorum — SHARED (both platforms)
//
//  THE CAPTURE MICROSYNTAX (R-13u4-1): `{#tag/path}` applies the tag —
//  membership follows by the standing tag rules, no routing machinery, no
//  journal special case — and `{t:"my title"}` sets the title through the
//  standing title road (`importPost(title:)`). Only the braced forms parse, and
//  tokens disappear once parsed; the grammar is core's (`CaptureTokens`), so
//  the capture doors and the document format's header line read by one rule.
//  It runs at the HAND-OFF, never while she types (so the first-words title
//  chip offers the raw opening — PROVISIONAL, QUESTIONS #127(e)). FILING NEVER
//  BLOCKS ON A TOKEN: the note is minted first and the tags applied after
//  (`applyTags`), so a tag that fails speaks a refusal and the note is safe.
//

import Foundation
import VariorumCore

nonisolated enum CaptureMicrosyntax {
    /// What a capture turns out to be: the text that becomes the note, and
    /// the tokens that were taken out of it.
    struct Capture: Equatable, Sendable {
        /// The capture with every parsed token removed — what `importPost`
        /// is handed. Byte-identical to the input when nothing parsed, apart
        /// from its line endings (`CaptureTokens`' rule 0).
        var text: String
        /// Every `{#…}` in the capture, in the order they appeared. Several
        /// are legal; each one applies.
        var tagPaths: [String]
        /// The FIRST `{t:"…"}`. Later ones are parsed and disappear too, but
        /// do not change the title (PROVISIONAL, QUESTIONS #127(a)).
        var title: String?

        var carriesTokens: Bool { !tagPaths.isEmpty || title != nil }
    }

    /// The capture parse: `CaptureTokens.parse`, with this target's
    /// `Capture`. The grammar's rules (0–6) and their reasons live there.
    static func parse(_ raw: String) -> Capture {
        let parsed = CaptureTokens.parse(raw)
        return Capture(text: parsed.text, tagPaths: parsed.tagPaths, title: parsed.title)
    }
}

// MARK: - The tokens' acts (after the mint, never before it)

@MainActor
extension CaptureMicrosyntax {
    /// The sentence a token that did not land speaks. It is a REFUSAL — the
    /// tag door did nothing — and it names what DID
    /// happen first, because the note is already safe and that is the half
    /// she needs to read.
    ///
    /// `reason` arrives already worded by the platform's own refusal copy
    /// (the Mac's `TagsViewModel.message`), so this shared sentence names no
    /// platform and no door.
    static func tagRefusal(path: String, reason: String) -> String {
        "The note was filed — the tag “\(path)” didn't apply. \(reason)"
    }

    /// Apply the capture's tags to the note it became, through the HOISTED
    /// typed-path brain (its creation, validation and refusal rules
    /// unchanged — a token is a typed path like any other).
    ///
    /// **It never throws and never undoes anything.** The note exists before
    /// this runs; each token is tried in turn, and every one that fails
    /// comes back as a sentence for the caller to speak. Filing can never be
    /// blocked by a token — the `shelveInDailyJournalBook` posture: report
    /// what happened, never take the capture down with the bookkeeping.
    static func applyTags(
        _ capture: Capture, toPost postID: String, session: AppSession,
        wording reason: (Error) -> String
    ) async -> [String] {
        guard !capture.tagPaths.isEmpty else { return [] }
        var refusals: [String] = []
        for path in capture.tagPaths {
            switch await TypedTagPath.apply(path, toPost: postID, session: session) {
            case .applied:
                continue
            case .nothingTyped:
                // Reachable: `{#///}` is a well-formed token whose value is
                // all separators, so it parses and then names no tag.
                refusals.append(tagRefusal(path: path, reason: TypedTagPath.emptyMessage))
            case .refused(let error):
                refusals.append(tagRefusal(path: path, reason: reason(error)))
            }
        }
        return refusals
    }
}
