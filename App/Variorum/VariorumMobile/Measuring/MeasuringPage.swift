//
//  MeasuringPage.swift
//  VariorumMobile
//
//  VM-297 — TEXTS AS THE RECORD KEEPS THEM, AND WHERE TWO PAGES DIFFER. This file
//  is compiled into the measuring build only (`MEASURING_BUILD`, the phone
//  target's Debug configuration on the measuring branch).
//
//  Everything here is plain arithmetic over UTF-16 text, the unit the editor's
//  ranges are in. It works through a small buffer, so a page of a hundred thousand
//  words is compared without being copied, and a long text is kept as its two
//  ends, its length and a checksum.
//

#if MEASURING_BUILD

import CryptoKit
import Foundation

/// The one clock of the record: nanoseconds since the device started, not counting its sleep.
nonisolated enum MeasuringClock {
    static func now() -> UInt64 { clock_gettime_nsec_np(CLOCK_UPTIME_RAW) }
}

/// A text as the record keeps it: whole when it is short, else its two ends, its length and a checksum.
nonisolated struct MeasuringText: Equatable, Sendable {
    /// The longest text kept whole, in UTF-16 units: a made-up short note's whole page is under it.
    static let longestWhole = 400
    /// How much of each end of a longer text is kept.
    static let end = 40

    let length: Int
    /// The whole text, or the first characters of a long one.
    let head: String
    /// The last characters of a long text; nil when `head` is all of it.
    let tail: String?
    let checksum: String?

    init(_ text: NSString, _ range: NSRange? = nil) {
        let range = range ?? NSRange(location: 0, length: text.length)
        length = range.length
        guard range.length > Self.longestWhole else {
            head = text.substring(with: range)
            tail = nil
            checksum = nil
            return
        }
        // Whole characters at the cuts: half of one would not survive being written out.
        head = text.substring(with: text.rangeOfComposedCharacterSequences(
            for: NSRange(location: range.location, length: Self.end)))
        tail = text.substring(with: text.rangeOfComposedCharacterSequences(
            for: NSRange(location: range.upperBound - Self.end, length: Self.end)))
        checksum = MeasuringPage.checksum(of: text, in: range)
    }

    init(_ text: String) { self.init(text as NSString) }

    /// The text in quotes, a line break as `\n`.
    var quoted: String {
        guard let tail, let checksum else { return head.debugDescription }
        return "\(head.debugDescription) … \(tail.debugDescription) (\(length) long, checksum \(checksum))"
    }
}

nonisolated enum MeasuringPage {
    /// Where one page differs from another: the shortest stretch of the first that something else stands for in the
    /// second. Of a letter repeated there is more than one such stretch, and this is the last of them.
    struct Difference: Equatable, Sendable {
        /// In the first page.
        let range: NSRange
        let old: MeasuringText
        let new: MeasuringText
    }

    private static let pieceLength = 8192

    /// nil when the two are the same text.
    static func difference(from old: NSString, to new: NSString) -> Difference? {
        let mine = UnsafeMutablePointer<unichar>.allocate(capacity: pieceLength)
        let theirs = UnsafeMutablePointer<unichar>.allocate(capacity: pieceLength)
        defer { mine.deallocate(); theirs.deallocate() }
        let shorter = min(old.length, new.length)

        var ahead = 0
        while ahead < shorter {
            let length = min(pieceLength, shorter - ahead)
            let here = NSRange(location: ahead, length: length)
            old.getCharacters(mine, range: here)
            new.getCharacters(theirs, range: here)
            if memcmp(mine, theirs, length * MemoryLayout<unichar>.size) == 0 {
                ahead += length
            } else {
                var same = 0
                while mine[same] == theirs[same] { same += 1 }
                ahead += same
                break
            }
        }
        if ahead == old.length, ahead == new.length { return nil }

        var behind = 0
        while behind < shorter - ahead {
            let length = min(pieceLength, shorter - ahead - behind)
            old.getCharacters(mine, range: NSRange(location: old.length - behind - length, length: length))
            new.getCharacters(theirs, range: NSRange(location: new.length - behind - length, length: length))
            if memcmp(mine, theirs, length * MemoryLayout<unichar>.size) == 0 {
                behind += length
            } else {
                var last = length - 1
                while mine[last] == theirs[last] { last -= 1 }
                behind += length - 1 - last
                break
            }
        }
        let range = NSRange(location: ahead, length: old.length - ahead - behind)
        let came = NSRange(location: ahead, length: new.length - ahead - behind)
        return Difference(range: range, old: MeasuringText(old, range), new: MeasuringText(new, came))
    }

    /// The first eight digits of the text's SHA-256: enough to tell a page from its neighbour, and nothing of its words.
    static func checksum(of text: NSString, in range: NSRange) -> String {
        let buffer = UnsafeMutablePointer<unichar>.allocate(capacity: pieceLength)
        defer { buffer.deallocate() }
        var hash = SHA256()
        var at = range.location
        while at < range.upperBound {
            let length = min(pieceLength, range.upperBound - at)
            text.getCharacters(buffer, range: NSRange(location: at, length: length))
            hash.update(bufferPointer: UnsafeRawBufferPointer(
                start: buffer, count: length * MemoryLayout<unichar>.size))
            at += length
        }
        return hash.finalize().prefix(4).map { String(format: "%02x", $0) }.joined()
    }

    /// The few characters before and after a place, for a change at a block's edge.
    static func window(of text: NSString, around range: NSRange, reach: Int = 12) -> (before: String, after: String) {
        let start = max(0, range.location - reach)
        let end = min(text.length, range.upperBound + reach)
        guard range.location <= text.length, range.upperBound <= end else { return ("", "") }
        return (text.substring(with: NSRange(location: start, length: range.location - start)),
                text.substring(with: NSRange(location: range.upperBound, length: end - range.upperBound)))
    }
}

#endif
