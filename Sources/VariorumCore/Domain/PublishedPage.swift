import CryptoKit
import Foundation

/// **The browser reader's page as the Mac carries it, and the one step that
/// puts a published file into it.** What comes out is the preview, and the web
/// page an author saves.
///
/// The page is made on the reader's side and is carried as it was handed over
/// (`notes/plans/vx-24/from-the-reader.md`). Its own security policy names its
/// style and its script by their hashes, so a changed byte leaves a page that
/// draws nothing, or one without its style. Nothing of it changes but what
/// stands in the slot (`notes/plans/vx-24/agreed-with-the-reader.md` §1).
///
/// **None of this is public.** A page is only ever made of a file that was
/// built in the same act: `Publishing.edition(of:_:)` is the one road here, so
/// no door can hand it a file from disk. The bytes are checked again all the
/// same.
enum PublishedPage {
    /// The version the page says it is, in its `variorum-reader` line.
    static let version = "0.1.3"
    static let byteCount = 34_290
    static let sha256 = "03729a5da26dd7775069ced94b13dca7e03faef16353a7cf17a0bf946b649f24"

    /// The slot's opening tag, byte for byte. The page has it once, and while
    /// it carries no file `slotCloses` follows at once.
    static let slotOpens = Data(#"<script type="application/octet-stream" id="variorum-edition">"#.utf8)
    static let slotCloses = Data("</script>".utf8)

    /// The page, loaded once. Nil where it is missing from this build or is not
    /// the page that was handed over.
    static let carried: Data? = {
        guard let url = Bundle.module.url(forResource: "variorum-reader", withExtension: "html"),
              let page = try? Data(contentsOf: url), isThePage(page)
        else { return nil }
        return page
    }()

    static func isThePage(_ page: Data) -> Bool {
        page.count == byteCount && SHA256.hash(data: page).map { String(format: "%02x", $0) }.joined() == sha256
    }

    enum Failure: Error, Equatable {
        /// The bytes are no published file. `pageRefusal` says it.
        case refused(VariorumFile.Failure)
        /// The page does not have exactly one slot with nothing in it, so it is
        /// another page or it carries a file already.
        case noSlot
    }

    /// `page` carrying a published file: the standard base64 of its exact bytes
    /// in the slot, and every other byte the page's own.
    static func carrying(_ file: Data, in page: Data) throws(Failure) -> Data {
        do {
            _ = try VariorumFile.published(from: file)
        } catch {
            throw .refused(error)
        }
        guard let slot = page.firstRange(of: slotOpens), page[slot.upperBound...].starts(with: slotCloses),
              page[slot.upperBound...].firstRange(of: slotOpens) == nil
        else { throw .noSlot }
        return page[..<slot.upperBound] + file.base64EncodedData() + page[slot.upperBound...]
    }
}
