import CryptoKit
import Foundation

/// The canonical form two copies of one row share, whichever way their
/// numbers are spelled: the device reads a REAL column as `.real(5)` and the
/// server answers it as `.integer(5)` (`SyncValue`'s wire note), on every
/// note's row.
extension SyncRow {
    /// SHA-256, in hex, over the row's canonical bytes: the table, the row id,
    /// then every column in name order. Each string is length-prefixed and
    /// carries a mark of what it is, so a name is never read as a value, the
    /// text `5` is never the number 5, and two neighbours never run together.
    /// A NULL column is left out, so a missing column and a NULL one are the
    /// same row. `sync_version` is not a column (it rides outside `columns`).
    ///
    /// Taken over rows as the engine holds them inland: before sealing on the
    /// way out, after opening on the way in. Never over ciphertext, whose
    /// nonce is fresh at every sealing.
    var contentDigest: String {
        var bytes = Data()
        func append(_ mark: UInt8, _ text: String) {
            let utf8 = Data(text.utf8)
            bytes.append(mark)
            withUnsafeBytes(of: UInt64(utf8.count).bigEndian) { bytes.append(contentsOf: $0) }
            bytes.append(utf8)
        }
        append(UInt8(ascii: "T"), table)
        append(UInt8(ascii: "K"), rowID)
        for name in columns.keys.sorted() {
            guard let value = Self.canonicalForm(of: columns[name] ?? .null) else { continue }
            append(UInt8(ascii: "C"), name)
            append(value.mark, value.text)
        }
        let digits = Array("0123456789abcdef".utf8)
        return String(
            decoding: SHA256.hash(data: bytes).flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 0xF)]] },
            as: UTF8.self)
    }

    /// The names of the columns two copies of one row differ in, by the same
    /// canonical form the digest is taken over.
    static func differingColumns(_ lhs: SyncRow, _ rhs: SyncRow) -> [String] {
        Set(lhs.columns.keys).union(rhs.columns.keys).filter { name in
            let (left, right) = (canonicalForm(of: lhs.columns[name] ?? .null),
                                 canonicalForm(of: rhs.columns[name] ?? .null))
            return left?.mark != right?.mark || left.map { Array($0.text.utf8) } != right.map { Array($0.text.utf8) }
        }.sorted()
    }

    /// One value's mark and text, nil for NULL. Numbers go by value: a
    /// whole-valued REAL inside `Int64`'s range is the integer it equals, and
    /// -0 is 0. A fractional REAL, and a whole one outside that range, are a
    /// REAL on both sides (the wire's decoder tries `Int64` first and falls
    /// back to `Double`), written as Swift's shortest text that reads back to
    /// the same double.
    private static func canonicalForm(of value: SyncValue) -> (mark: UInt8, text: String)? {
        switch value {
        case .null: nil
        case .integer(let number): (UInt8(ascii: "i"), String(number))
        case .real(let number):
            if let whole = Int64(exactly: number) {
                (UInt8(ascii: "i"), String(whole))
            } else {
                (UInt8(ascii: "r"), number.description)
            }
        case .text(let text): (UInt8(ascii: "t"), text)
        }
    }
}
