import Foundation

/// **THE CAPTURE MICROSYNTAX'S GRAMMAR** — the brace grammar of R-13u4-1,
/// in core so the Variorum document format's header line (R-13n-8) reads by
/// the SAME rule her capture boxes file by. This is its one home: the app's
/// `CaptureMicrosyntax.parse` delegates here. The tokens' ACTS (applying a tag
/// after the mint) stay app-side, where the session and the refusal copy live.
///
/// THE RULE (0–6), with its reasons, is stated once, on `parse`.
public enum CaptureTokens {
    /// What a capture turns out to be: the text that becomes the note, and
    /// the tokens that were taken out of it.
    public struct Capture: Equatable, Sendable {
        /// The capture with every parsed token removed.
        public var text: String
        /// Every `{#…}` in the capture, in the order they appeared.
        public var tagPaths: [String]
        /// The FIRST `{t:"…"}` (later ones parse and disappear, but do not
        /// change the title — PROVISIONAL, QUESTIONS #127(a)).
        public var title: String?

        public init(text: String, tagPaths: [String], title: String?) {
            self.text = text
            self.tagPaths = tagPaths
            self.title = title
        }

        public var carriesTokens: Bool { !tagPaths.isEmpty || title != nil }
    }

    /// One LINE read by the grammar — the document format's header-line
    /// reader (`VariorumDocument.parse` reads exactly one line this way).
    public struct LineRead: Equatable, Sendable {
        /// The line with every parsed token (and its seam whitespace) removed.
        public var text: String
        public var tagPaths: [String]
        /// The line's first title token, if any.
        public var title: String?
        /// Whether ANY token parsed on the line (rule 5 keys on it).
        public var foundToken: Bool
    }

    /// The whole-capture parse — the app's capture doors' rule. THE RULE,
    /// stated so a reader never has to infer it from the code:
    ///
    /// 0. **Line endings are read first:** `"\r\n"` and a bare `"\r"` are
    ///    `"\n"` before any rule below runs —
    ///    `SegmentationRules.normalizedLineEndings`, the segmenter's own
    ///    reading and `PlainPaste` rule 1's. `"\r\n"` is ONE Swift `Character`
    ///    that is not `"\n"`, so without this a capture pasted from a Windows
    ///    (or classic-Mac) source is a single "line" to rules 2 and 5: an
    ///    unclosed `{#` scans across its line breaks — and, opening the
    ///    capture, could swallow it whole into a tag path — and a token-only
    ///    line keeps its break, a blank paragraph downstream. U+2028, U+2029
    ///    and U+0085 stay CONTENT, as everywhere in the block-boundary family
    ///    (`NewlineSplitting`'s doc).
    /// 1. **Only two shapes parse**, and only with their opener spelled
    ///    exactly: `{#` … `}` and `{t:"` … `"}` (the `t` is read
    ///    case-insensitively — PROVISIONAL #127(b) — because iOS capitalizes
    ///    the first letter of a capture; and the title's quotes may be
    ///    straight or CURLY, because the capture boxes substitute them as she
    ///    types — `isQuote`). Anything else that happens to contain a brace
    ///    is TEXT.
    /// 2. **A token lives on ONE line.** The scan for a closing brace never
    ///    crosses a newline, so an unclosed `{#` cannot swallow the rest of
    ///    the capture.
    /// 3. **A token's value must be non-empty after trimming, and a tag's
    ///    may not contain a brace.** `{#}`, `{t:""}` and `{#a{#b` are
    ///    malformed and pass through BYTE-INTACT — a token that cannot do
    ///    its job stays visible rather than vanishing silently.
    /// 4. **A token takes its own seam whitespace with it** (PROVISIONAL
    ///    #127(c)): the horizontal whitespace immediately before it goes,
    ///    unless the token opens its line, in which case the whitespace
    ///    immediately after it goes instead — so `Had a dream {#dream}`
    ///    files as `Had a dream` and `{#dream} Had a dream` as
    ///    `Had a dream`, with her own indentation untouched either way.
    /// 5. **A line that held nothing but tokens goes with them**, its
    ///    newline included — otherwise a title token on its own line would
    ///    leave a blank paragraph at the top of every note captured that
    ///    way (`bulkSegments` stores the blank line as content).
    /// 6. **Text with no `{` passes through BYTE-IDENTICAL** apart from rule
    ///    0's line endings, and so does text whose braces all turn out to be
    ///    malformed — the capture is hers, and the app does not tidy it
    ///    (`PlainPaste`'s own doctrine).
    public static func parse(_ raw: String) -> Capture {
        // Rule 0 — every rule below is about LINES, so the lines are read
        // first, by the segmenter's own rule.
        let raw = SegmentationRules.normalizedLineEndings(raw)
        // The fast path AND the promise: no brace, nothing to do.
        guard raw.contains("{") else {
            return Capture(text: raw, tagPaths: [], title: nil)
        }
        var tagPaths: [String] = []
        var title: String?
        var kept: [String] = []
        for line in raw.split(separator: "\n", omittingEmptySubsequences: false) {
            let read = readLine(String(line))
            tagPaths.append(contentsOf: read.tagPaths)
            // The FIRST title in the whole capture wins.
            if title == nil { title = read.title }
            // Rule 5: a line that held only tokens leaves nothing behind.
            if read.foundToken, read.text.allSatisfy(isHorizontal) { continue }
            kept.append(read.text)
        }
        return Capture(text: kept.joined(separator: "\n"), tagPaths: tagPaths, title: title)
    }

    /// Reads ONE line (no newline inside it) by the grammar.
    public static func readLine(_ line: String) -> LineRead {
        guard line.contains("{") else {
            return LineRead(text: line, tagPaths: [], title: nil, foundToken: false)
        }
        var out = ""
        var tagPaths: [String] = []
        var title: String?
        var foundToken = false
        var i = line.startIndex
        while i < line.endIndex {
            guard line[i] == "{", let token = token(in: line, at: i) else {
                // Not a token: the character is hers, byte for byte. A
                // MALFORMED opener resumes the scan one character on, so a
                // well-formed token inside it is still found (`{#a{#b}` is
                // the text "{#a" and the tag "b").
                out.append(line[i])
                i = line.index(after: i)
                continue
            }
            foundToken = true
            switch token.value {
            case .tag(let path):
                tagPaths.append(path)
            case .title(let name):
                if title == nil { title = name }
            }
            var next = token.end
            if out.allSatisfy(isHorizontal) {
                // The token opens the line (only her indentation before it),
                // so the whitespace AFTER it is the seam.
                while next < line.endIndex, isHorizontal(line[next]) {
                    next = line.index(after: next)
                }
            } else {
                while let last = out.last, isHorizontal(last) { out.removeLast() }
            }
            i = next
        }
        return LineRead(text: out, tagPaths: tagPaths, title: title, foundToken: foundToken)
    }

    // MARK: - Internals

    private enum TokenValue {
        case tag(String)
        case title(String)
    }

    private struct Token {
        let value: TokenValue
        /// The index just past the token's closing brace.
        let end: String.Index
    }

    /// Reads a token at `start` (which is a `{`), or nil when what stands
    /// there is ordinary text.
    private static func token(in line: String, at start: String.Index) -> Token? {
        let afterBrace = line.index(after: start)
        guard afterBrace < line.endIndex else { return nil }

        if line[afterBrace] == "#" {
            let contentStart = line.index(after: afterBrace)
            guard let close = line[contentStart...].firstIndex(of: "}") else { return nil }
            let content = String(line[contentStart..<close])
            // A brace inside means an unclosed token ran into the next one.
            guard !content.contains("{") else { return nil }
            let path = content.trimmingCharacters(in: .whitespaces)
            guard !path.isEmpty else { return nil }
            return Token(value: .tag(path), end: line.index(after: close))
        }

        guard line[afterBrace] == "t" || line[afterBrace] == "T" else { return nil }
        let afterT = line.index(after: afterBrace)
        guard afterT < line.endIndex, line[afterT] == ":" else { return nil }
        let afterColon = line.index(after: afterT)
        guard afterColon < line.endIndex, isQuote(line[afterColon]) else { return nil }
        let contentStart = line.index(after: afterColon)
        // Scanning to the first QUOTE FOLLOWED BY `}` rather than to the
        // first quote is what lets a title carry quotes of its own:
        // {t:"say "hi""} is `say "hi"`.
        var cursor = contentStart
        var close: String.Index?
        while cursor < line.endIndex {
            let next = line.index(after: cursor)
            if isQuote(line[cursor]), next < line.endIndex, line[next] == "}" {
                close = cursor
                break
            }
            cursor = next
        }
        guard let close else { return nil }
        let name = String(line[contentStart..<close])
            .trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return nil }
        return Token(value: .title(name), end: line.index(after: line.index(after: close)))
    }

    /// Straight or curly — the capture boxes substitute quotes as she types
    /// (measured on the boxes), so `"` · `“` · `”` are all accepted, opener
    /// and closer independently.
    static func isQuote(_ character: Character) -> Bool {
        character == "\"" || character == "\u{201C}" || character == "\u{201D}"
    }

    static func isHorizontal(_ character: Character) -> Bool {
        character != "\n"
            && character.unicodeScalars.allSatisfy(CharacterSet.whitespaces.contains)
    }
}
