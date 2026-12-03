//
//  TagChips.swift
//  Variorum (MAC ONLY) — Core/Views: THE tag chip, its rows and its adder
//
//  ── VX-1036 batch 2 — THE SHARED HOME (CLAUDE.md's two-features rule) ────
//  The chip was `Features/Tags/NoteTagChips.swift` and is rendered by four
//  features now (Tags' masthead, the Library's rows, the Pool's, and the book
//  Outline's card headers — VX-1038), so it moved here at this touch. A MOVE,
//  not a rename: every type keeps its name, so no call site and no test
//  changed (the 3C parity pattern — zero test edits is the proof). ONE type
//  stayed behind at the old address: `TagChipColor`, the tag's hashed hue —
//  the literal-colour pin (`NoLiteralColourTests`) allows `Color(hue:` in that
//  ONE file by path, and moving the form would be a pin edit.
//
//  Phase 13g, batch 7 — her ruling R6-1, from round 5's ask: *"I also want
//  better ergonomics on the tags - I'm open to suggestions on how to achieve
//  that, but I like it when there are little tag cards that are different
//  colors and it's easier to add and remove them and they might belong on
//  the top bar."*
//
//  So: coloured tag cards on the CONTEXT BAR — the pane's own top bar, which
//  already answers "where is this note" and now answers "what is it about"
//  in the same line. `＋` opens a popover that types-to-apply with
//  autocomplete over the live taxonomy; `✕` on a chip removes it. The bottom
//  bar's `tags…` sheet door retires with this (R6-1's letter, "tags leave
//  the bottom bar entirely"); every OTHER tag door is untouched — the
//  Library row's Tags…, the Pool's, and the tag manager in Settings (R52).
//
//  ── THE COLOUR IS THE TAG'S, FOREVER ────────────────────────────────────
//  Derived from the tag's PATH through `BlockTint.stableHash` — the 9d
//  stable-colour family, chosen deliberately over an index into a palette:
//  the same tag is the same colour in every note, across launches and across
//  devices, and applying a new tag never re-ripples the colours of the ones
//  already there (the never-re-ripple rule the tint mode was built on).
//
//  ── 13k K12: THE CARDS ARE VISIBLE BY DEFAULT, AND THE FOLD LEFT THIS
//     FILE ────────────────────────────────────────────────────────────────
//  Her ruling flipped #52(d): *"tag cards should fold into the bar if you
//  deliberately choose that but it should default to visible."* So the
//  cards render at rest, and the ＃ door that folds them is the CONTEXT
//  BAR's — it belongs to the constant icon row (← · book · ＃ · →), not to
//  the variable-width run of chips it hides. This view therefore renders
//  the cards and their `＋`, and nothing else: it is mounted only when they
//  are showing.
//

import AppKit
import SwiftUI
import VariorumCore

/// **What a chip SAYS** — her ruling K3 (13k, 2026-08-02, overturning the
/// 13g build-time call at QUESTIONS #52(e)): *"chips should show leaf
/// only"*, the alternative that entry offered — shorter cards, the full path
/// in the tooltip.
///
/// Keyed on the PATH rather than read off `tag.name` deliberately: the chip
/// already has exactly one input, and the colour beside it is keyed on the
/// whole path (`TagChipColor`), so the two rules read together — **the label
/// narrows, the colour does not**. `life/goals` and `work/goals` therefore
/// both say "goals" and stay two different colours, which is the whole point
/// of leaving the colour alone. Hierarchy stays surfaced (R45) in the
/// tooltip, in the adder's suggestions, and in the tag manager.
nonisolated enum TagChipLabel {
    /// The last segment of a hierarchical path. A path with no separator is
    /// its own leaf; a degenerate path (empty, or trailing "/") reads as
    /// itself rather than as nothing — a chip must never be blank.
    static func leaf(of path: String) -> String {
        guard let last = path.split(separator: "/").last else { return path }
        return String(last)
    }
}

/// **What a chip is SHAPED like** — her round-4 ruling, after flicking the
/// batch-3 captures: *"i also think that it shouldn't be such rounded pill
/// shape - i want to experiment with having a boxier look around it (maybe
/// still with rounded corners, but a little more box like)"*.
///
/// So the `Capsule` retires for a small-radius rounded box. The radius is a
/// CONSTANT rather than a literal in the view for two reasons: the fill and
/// the border must never disagree about the shape (they read the same value),
/// and her framing was an EXPERIMENT — the variants below are what the
/// capture harness renders for her to pick from, and picking one is editing
/// a single number here.
nonisolated enum TagChipShape {
    /// The shipped default. Small enough to read as a box rather than a
    /// pill (a pill at this chip's height would be ~9), large enough not to
    /// look like a mistake at 2×.
    static let cornerRadius: CGFloat = 3

    /// The propose-only set, rendered side by side in the round-4 capture
    /// strip: sharp · barely-eased · shipped · softest-still-boxy.
    static let variants: [CGFloat] = [0, 2, 3, 5]
}

/// **The window's live tag colours** (VX-1109, VX-1150). A tag's colour is
/// its row's `tag.color`, read as a `TagColorChoice` — a default or her own
/// hex, chosen in Settings ▸ Tags; this book holds the CURRENT WING's live
/// vocabulary's choices (`TagsViewModel`, already observed and wing-keyed by
/// every host that holds one), handed to every pill in the window through the
/// environment (`\.tagColorBook`). It exists because the Library's and the
/// Pool's rows are ONE-SHOT reads: without it a colour chosen in Settings
/// would stand on their pills only from their next question. With it, no host
/// re-reads anything for a colour — the change reaches the realized pills
/// through the one value (P-8: ∝ realized rows).
///
/// A pill reads the book FIRST and its own row SECOND: a tag the book does not
/// know (another wing's — a note window's own read, a capture pick's landing
/// wing) wears its row's stored choice. A value no build can read is no colour
/// either way (`TagColorChoice(stored:)`).
nonisolated struct TagColorBook: Equatable, Sendable {
    /// The vocabulary's tags that HAVE a colour, by id and by path.
    private var byID: [String: TagColorChoice] = [:]
    private var byPath: [String: TagColorChoice] = [:]
    /// Every tag the book speaks for — so a colour TAKEN OFF reads as none at
    /// once, never as a one-shot row's stale choice.
    private var known: Set<String> = []

    /// The book that knows nothing: every pill wears its row's own choice
    /// (the environment's default — a host with no vocabulary).
    static let empty = TagColorBook()

    private init() {}

    init(_ vocabulary: [Tag]) {
        for tag in vocabulary {
            known.insert(tag.id)
            if let choice = TagColorChoice(stored: tag.color) {
                byID[tag.id] = choice
                byPath[tag.path] = choice
            }
        }
    }

    /// The colour a tag pill wears.
    func color(for tag: Tag) -> TagColorChoice? {
        known.contains(tag.id) ? byID[tag.id] : TagColorChoice(stored: tag.color)
    }

    /// A tag named by id alone (a one-tag lane's heading — VX-1037's lanes).
    func color(forTagID id: String) -> TagColorChoice? { byID[id] }

    /// A tag named by its path alone (the search band's `#tag` chips and its
    /// offers — the field's words, never a row).
    func color(forPath path: String) -> TagColorChoice? { byPath[path] }
}

private struct TagColorBookKey: EnvironmentKey {
    static let defaultValue = TagColorBook.empty
}

extension EnvironmentValues {
    /// VX-1109: the window's live tag colours (`TagColorBook`).
    var tagColorBook: TagColorBook {
        get { self[TagColorBookKey.self] }
        set { self[TagColorBookKey.self] = newValue }
    }
}

/// **The ONE tint a tag's name is drawn in** (VX-1109): the chosen colour's
/// ink (`TagColorInk`, the token layer — a default's, or her own hex's derived
/// ink) where the tag has one, else the hashed identity hue it has always worn
/// (`TagChipColor`) — so a tag with no colour draws byte for byte what it drew.
nonisolated enum TagChipTint {
    /// The chosen colour's ink, or nil where the tag has none.
    @MainActor
    static func chosen(_ tag: Tag, book: TagColorBook, dark: Bool) -> Color? {
        book.color(for: tag).map { TagColorInk.color($0, dark: dark) }
    }

    /// A tag named by its PATH alone (the search band's `#tag` chips and its
    /// offers): the chosen ink the window's book holds for it, else nil — the
    /// face's own shipped ink.
    @MainActor
    static func chosen(path: String, book: TagColorBook, dark: Bool) -> Color? {
        book.color(forPath: path).map { TagColorInk.color($0, dark: dark) }
    }

    /// A tag named by its ID alone (a one-tag lane's headings): the chosen ink
    /// the window's book holds for it, else nil — the face's own shipped ink.
    @MainActor
    static func chosen(tagID: String, book: TagColorBook, dark: Bool) -> Color? {
        book.color(forTagID: tagID).map { TagColorInk.color($0, dark: dark) }
    }

    /// The pill's tint: the chosen ink, else the hashed hue.
    @MainActor
    static func color(_ tag: Tag, book: TagColorBook, dark: Bool) -> Color {
        chosen(tag, book: book, dark: dark) ?? TagChipColor.color(forPath: tag.path, dark: dark)
    }
}

/// **Where the card's × stands, and what it is** (VX-1081, her R-1036-20 —
/// *"the x on the tag pill is not centered with the text"*). The card aligns on
/// the label's first text baseline; the × is DRAWN — two strokes whose ink box
/// is exactly their frame, so its centre is its frame's centre (a symbol
/// image's frame is its alignment rect, which sat its ink a third of a point
/// low inside it: the first fix measured that, and this is why the × is a
/// shape) — and its baseline is declared half its height plus half the
/// label's x-height below its top, which puts that centre on the x-height's
/// middle: the line the eye centres a lowercase label on. Pure, so the rule is
/// read without a window; the ink pin (`TagChipCrossCentredTests`) holds the
/// drawn result.
nonisolated enum TagChipCross {
    /// The ×'s ink box side — the retired 7-pt bold symbol's own ink, measured.
    static let side: CGFloat = 5
    /// Its stroke — the bold symbol's weight at that size.
    static let stroke: CGFloat = 1.2
    /// The hit target's padding around the ink, the same on every side, so the
    /// target's centre is the ink's.
    static let targetPadding: CGFloat = 2

    /// The baseline guide, from the top of the ×'s frame.
    static func baseline(height: CGFloat, labelXHeight: CGFloat) -> CGFloat {
        height / 2 + labelXHeight / 2
    }
}

/// The × itself: two diagonals, round-capped, inset by half the stroke so the
/// ink fills the frame exactly.
nonisolated struct TagChipCrossShape: Shape {
    var stroke: CGFloat = TagChipCross.stroke

    func path(in rect: CGRect) -> Path {
        let inset = stroke / 2
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + inset, y: rect.minY + inset))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY - inset))
        path.move(to: CGPoint(x: rect.maxX - inset, y: rect.minY + inset))
        path.addLine(to: CGPoint(x: rect.minX + inset, y: rect.maxY - inset))
        return path.strokedPath(StrokeStyle(lineWidth: stroke, lineCap: .round))
    }
}

/// The note's tags, as cards, with their add and remove doors.
struct NoteTagChips: View {
    let tokens: VoiceTokens
    let tags: [Tag]
    /// The live taxonomy — the popover's autocomplete pool. Typing a path
    /// that is not in it CREATES it (through the standing ops), which is
    /// `TagAssignmentViewModel.applyTypedPath`'s long-shipped behaviour.
    let allTags: [Tag]
    /// A typed path — applied (and created on the way) by the caller.
    let onApply: (String) -> Void
    let onRemove: (Tag) -> Void
    /// R4-3: the shipped default, overridable so the capture harness can
    /// render her radius variants without a second copy of the chip.
    var cornerRadius: CGFloat = TagChipShape.cornerRadius
    /// What the add door SAYS. The dense listing rows keep the bare ＋.
    var addLabel: String = "＋"
    /// Whether the cards carry their own ＋ (the listing rows do). The
    /// masthead cluster passes `false` since the correction round (row 15):
    /// its ONE door is the ＃ beside the cards, which opens the inline field.
    var showsAddDoor = true
    /// The correction round (rows 10/11): a DEBUG baseline probe prefix —
    /// the first chip's text reports under `<prefix>.chip`, the ＋ under
    /// `<prefix>.plus`, in the row's named space. nil (the default) probes
    /// nothing.
    var baselineProbePrefix: String? = nil
    var baselineProbeSpace: String = ""
    /// VX-576 (the VX-1036 run, batch 3): how many live notes wear each tag,
    /// for the popover's most-used-first order — handed by a host that reads
    /// them (the book's List rows); empty keeps the path order (every other
    /// caller, byte for byte).
    var uses: [String: Int] = [:]
    /// The paths the note WEARS, when they are more than the chips show (the
    /// VX-1036 ladder's N2 — the book's List under "other tags" draws no chip
    /// for a tag that places the note, yet the note wears it, so the ＋ must not
    /// suggest it). nil — every other caller — is the shown chips' paths, byte
    /// for byte as before.
    var applied: Set<String>? = nil

    @State private var adding = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        // Rows 10/11 (the correction round): the row aligns on the FIRST
        // TEXT BASELINE all the way down — this stack, each chip's stack —
        // so the baseline the listing row aligns to IS the chip text's. The
        // old `.center` stacks handed up a symbol image's bottom edge as the
        // "baseline", and the chip text landed ~2 pt under the title's.
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            ForEach(Array(tags.enumerated()), id: \.element.id) { index, tag in
                chip(tag, probe: index == 0 ? baselineProbePrefix.map { "\($0).chip" } : nil)
            }
            if showsAddDoor { addDoor }
        }
        .popover(isPresented: $adding, arrowEdge: .bottom) {
            TagChipAdder(
                tokens: tokens, allTags: allTags, applied: applied ?? Set(tags.map(\.path)),
                onApply: { path in
                    adding = false
                    onApply(path)
                },
                uses: uses)
        }
    }

    /// One card: the tag's own colour (keyed on the WHOLE path), its LEAF
    /// (her K3 ruling — the path rides the tooltip), and the ✕ that takes it
    /// off this note.
    ///
    /// **R4-2 — IT FITS ITS TEXT.** Her round-4 report: *"i don't like how
    /// the tags have so much whitespace in them, it's like goals and just
    /// very stretched out. i think the tag chip should fit to the length of
    /// the tag."* The mechanism was one modifier: the label carried
    /// `.frame(maxWidth: 150)`, and `maxWidth` in SwiftUI does not mean "cap
    /// it" — it means *flexible, up to* — so in a row with space to spare a
    /// five-character tag claimed all 150 points and the chip drew around
    /// the claim. Removing the frame lets the `Text` ask for its ideal
    /// width, which is what "fits the tag" is. Long tags are still safe:
    /// `Text` compresses under a tight proposal and `truncationMode(.tail)`
    /// is still what it does when it must.
    private func chip(_ tag: Tag, probe: String? = nil) -> some View {
        TagChipCard(
            tokens: tokens, tag: tag, cornerRadius: cornerRadius, onRemove: onRemove,
            baselineProbeID: probe, baselineProbeSpace: baselineProbeSpace)
    }
}

/// **ONE tag card** — the body every renderer of the cards draws (the
/// listing rows and note cards through `NoteTagChips`; the masthead's
/// cluster directly, one card per flow item — the correction round's row
/// 58, where the cards became items of a wrapping row and so needed to be
/// views of their own). The card is the tag's own colour (keyed on the
/// WHOLE path), its LEAF (her K3 ruling — the path rides the tooltip), and
/// the ✕ that takes it off this note.
///
/// **R4-2 — IT FITS ITS TEXT.** Her round-4 report: *"i don't like how
/// the tags have so much whitespace in them, it's like goals and just
/// very stretched out. i think the tag chip should fit to the length of
/// the tag."* The mechanism was one modifier: the label carried
/// `.frame(maxWidth: 150)`, and `maxWidth` in SwiftUI does not mean "cap
/// it" — it means *flexible, up to* — so in a row with space to spare a
/// five-character tag claimed all 150 points and the chip drew around
/// the claim. Removing the frame lets the `Text` ask for its ideal
/// width, which is what "fits the tag" is. Long tags are still safe:
/// `Text` compresses under a tight proposal and `truncationMode(.tail)`
/// is still what it does when it must.
struct TagChipCard: View {
    let tokens: VoiceTokens
    let tag: Tag
    var cornerRadius: CGFloat = TagChipShape.cornerRadius
    let onRemove: (Tag) -> Void
    /// Rows 10/11's DEBUG baseline probe (nil probes nothing).
    var baselineProbeID: String? = nil
    var baselineProbeSpace: String = ""
    /// The card's hover words; nil is a FILED note's (`TagChipHelp.filed`).
    /// A capture pick, on no note until the filing, says its own (the VX-1036
    /// ladder's R2-3 — `CaptureTagCopy.pickHelp`).
    var help: TagChipHelp? = nil

    @Environment(\.colorScheme) private var scheme
    /// VX-1081: the label's font, resolved where it is drawn — its x-height
    /// is what the × centres on.
    @Environment(\.fontResolutionContext) private var fontContext
    /// VX-1109: the window's live tag colours — the chosen token's ink where
    /// the tag has one (`TagChipTint`), else the hashed hue.
    @Environment(\.tagColorBook) private var colorBook

    var body: some View {
        let tint = TagChipTint.color(tag, book: colorBook, dark: scheme == .dark)
        let labelXHeight = (tokens.small.resolve(in: fontContext).ctFont as NSFont).xHeight
        let words = help ?? .filed(tag.path)
        // Rows 10/11: the card's stack aligns on the FIRST TEXT BASELINE,
        // so the baseline a row aligns to IS the chip text's.
        return HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(tokens.chromeLabel(TagChipLabel.leaf(of: tag.path)))
                .font(tokens.small)
                .foregroundStyle(tint)
                .lineLimit(1)
                .truncationMode(.tail)
                .baselineProbe(baselineProbeID, in: baselineProbeSpace)
            Button {
                onRemove(tag)
            } label: {
                // VX-1081 (her R-1036-20): the × DRAWN, its ink box its frame,
                // told where its baseline is (`TagChipCross`), so its centre
                // lands on the label's x-height middle. It used to be a `Text`
                // around a 7-pt bold symbol, whose baseline sat ON the
                // label's: the ✕'s ink stood from the line up, half a point
                // and more under the letters' middle (the pin's measure). The
                // stack still aligns on the label's text baseline, so a row's
                // alignment is unchanged.
                TagChipCrossShape()
                    .fill(tokens.faint)
                    .frame(width: TagChipCross.side, height: TagChipCross.side)
                    .padding(TagChipCross.targetPadding)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .alignmentGuide(.firstTextBaseline) { d in
                TagChipCross.baseline(height: d.height, labelXHeight: labelXHeight)
            }
            .help(words.remove)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 1)
        // R4-3: ONE radius, read by both the fill and the border, so the
        // box and its outline can never disagree. VX-1109: the two opacities
        // are the token layer's (the same 0.12 and 0.45 — the floor the
        // chosen inks are measured to is the label on THIS fill).
        .background(
            tint.opacity(TagColorInk.fillOpacity), in: RoundedRectangle(cornerRadius: cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(tint.opacity(TagColorInk.borderOpacity), lineWidth: 1))
        .help(words.card)
    }
}

/// **A tag card's hover words** (public copy, sentence case): the card's own
/// and its ×'s. A FILED note's by default — the card says the note is tagged,
/// the × takes the tag off it. The VX-1036 ladder's R2-3: a capture pick is on
/// no note until the filing, so its card says its own words
/// (`CaptureTagCopy.pickHelp`) rather than claim a tag that is not there yet.
nonisolated struct TagChipHelp: Equatable, Sendable {
    /// The card's hover.
    var card: String
    /// The ×'s hover.
    var remove: String

    /// A tag a note wears — the words every filed card has always said.
    static func filed(_ path: String) -> TagChipHelp {
        TagChipHelp(
            card: "Tagged \(path)",
            remove: "Take \u{201C}\(path)\u{201D} off this note")
    }
}

extension NoteTagChips {

    private var addDoor: some View {
        Button { adding = true } label: {
            Text(addLabel)
                .font(tokens.small)
                .foregroundStyle(tokens.faint)
                .baselineProbe(baselineProbePrefix.map { "\($0).plus" }, in: baselineProbeSpace)
                .padding(.horizontal, 4)
                .padding(.vertical, 1)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help("Tag this note — type a path (“/” nests: life/goals)")
    }
}

/// **13e E8 — the same cards, on a LISTING row.** Her 13f round-11 ask was
/// two halves: *"a quick and intuitive area where you can see the posts at a
/// high level and remove / add them"*, and *"does it exist within the
/// post?"*. The second half shipped at 13g R6-1 (these chips, on the context
/// bar) and 13k K12/K3 (visible by default, leaf labels). The FIRST half —
/// the high-level area — had a tags column that could only ADD, and only
/// from tags that already existed: plain `#path` text, a `＋` menu of the
/// taxonomy, and no way to take one off without opening a sheet.
///
/// So the listing row wears the note's own grammar: the tag's colour, its
/// leaf, `✕` to take it off, `＋` to type one on (creating it if it is new).
/// This is deliberately NOT a third tag mechanism — it is `NoteTagChips`,
/// the one the context bar renders, given a row's worth of room:
///
///   - `compact` drops the row when a note carries no tags AND nothing is
///     hovered, so a listing of untagged notes stays as calm as it is today
///     (the `＋` appears with the pointer — the margin-hover discipline E7
///     brings to comments, one surface over);
///   - the doors are the caller's, so the Library's model owns every write
///     and this view stays chrome.
struct NoteTagsRow: View {
    let tokens: VoiceTokens
    let tags: [Tag]
    let allTags: [Tag]
    let onApply: (String) -> Void
    let onRemove: (Tag) -> Void
    /// True on rows that must stay quiet until pointed at (the note-card
    /// listing); false where the row always shows (the List mode's column).
    var revealsOnHover = false
    /// The DEBUG baseline probe, passed through to the chips (rows 10/11).
    var baselineProbePrefix: String? = nil
    var baselineProbeSpace: String = ""
    /// VX-576: the popover's use counts (`NoteTagChips.uses`); empty by default.
    var uses: [String: Int] = [:]
    /// The VX-1036 ladder's N2: the paths the note wears (`NoteTagChips.applied`);
    /// nil by default (the chips' own paths).
    var applied: Set<String>? = nil

    /// The chip row's height, RESERVED even when nothing is drawn, so a card
    /// does not jump the moment the pointer arrives (the N40 jumping class:
    /// a hover that re-heights its row is worse than the affordance is
    /// worth). It costs one small constant on untagged cards and nothing at
    /// all on the List mode's column, which always shows its `＋`.
    static let reservedHeight: CGFloat = 18

    @State private var hovering: Bool

    init(
        tokens: VoiceTokens, tags: [Tag], allTags: [Tag],
        onApply: @escaping (String) -> Void, onRemove: @escaping (Tag) -> Void,
        revealsOnHover: Bool = false,
        baselineProbePrefix: String? = nil, baselineProbeSpace: String = "",
        initiallyHovering: Bool = false,
        uses: [String: Int] = [:],
        applied: Set<String>? = nil
    ) {
        self.tokens = tokens
        self.tags = tags
        self.allTags = allTags
        self.onApply = onApply
        self.onRemove = onRemove
        self.revealsOnHover = revealsOnHover
        self.baselineProbePrefix = baselineProbePrefix
        self.baselineProbeSpace = baselineProbeSpace
        self.uses = uses
        self.applied = applied
        _hovering = State(initialValue: initiallyHovering)
    }

    var body: some View {
        if revealsOnHover {
            // **17y B1 (k) — the hover target is the ROW, never what it is
            // drawing.** Measured on the Cards view: with the pointer resting
            // on an untagged card's chip row the app ran at 100 % CPU forever
            // (pre-existing, 13e E8's shape): the quiet state's room spans the
            // row, the revealed `＋` is narrow, so revealing moved the pointer
            // OUT of the hovered view, which hid the `＋`, which put the
            // pointer back IN — a loop at display rate. One frame for both
            // states (the row's width, the reserved height), one hit shape.
            chips
                .frame(maxWidth: .infinity, minHeight: Self.reservedHeight, alignment: .leading)
                .contentShape(Rectangle())
                #if DEBUG
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                    NoteTagsRowProbe.hoverRegions[hovering] = $0
                }
                #endif
                .onHover { hovering = $0 }
        } else {
            chips
        }
    }

    @ViewBuilder
    private var chips: some View {
        if tags.isEmpty && revealsOnHover && !hovering {
            // Nothing to say and nothing being pointed at: the room the
            // chips would take, held open and empty.
            Color.clear.frame(height: Self.reservedHeight)
        } else {
            NoteTagChips(
                tokens: tokens, tags: tags, allTags: allTags,
                onApply: onApply, onRemove: onRemove,
                baselineProbePrefix: baselineProbePrefix,
                baselineProbeSpace: baselineProbeSpace,
                uses: uses,
                applied: applied)
        }
    }
}

#if DEBUG
/// 17y B1 (k): the hover region a reveal-on-hover row tracks, by state
/// (quiet · revealed) — the pin holds the two to one rectangle.
@MainActor
enum NoteTagsRowProbe {
    static var hoverRegions: [Bool: CGRect] = [:]
}
#endif

/// The `＋` popover: type a path, ⏎ applies. Suggestions are the live
/// taxonomy filtered by what has been typed, already-applied paths dropped —
/// clicking one applies it.
struct TagChipAdder: View {
    let tokens: VoiceTokens
    let allTags: [Tag]
    let applied: Set<String>
    let onApply: (String) -> Void
    /// VX-576: the use counts that order the suggestions (empty — the
    /// default — keeps the path order).
    var uses: [String: Int] = [:]

    @State private var typed = ""
    @FocusState private var focused: Bool

    /// The autocomplete list — case-insensitive substring over paths, the
    /// already-applied removed, capped so the popover never grows into a
    /// scroll of a whole taxonomy.
    var suggestions: [Tag] {
        Self.suggestions(allTags, typed: typed, applied: applied, uses: uses)
    }

    /// Pure, so the matching rule is pinnable without a popover.
    ///
    /// **VX-576 — most-used first** (the rider seated in VX-1036 batch 2):
    /// given `uses` (how many live notes wear each tag, by id —
    /// `Queries.tagUseCounts`), the matches order by it, most first, BEFORE
    /// the cap — so a much-worn tag deep in the alphabet still makes the
    /// list; ties (and every tag when `uses` is empty — the callers that hand
    /// none) keep the taxonomy's own path order, byte for byte today's.
    static func suggestions(
        _ all: [Tag], typed: String, applied: Set<String>, limit: Int = 8,
        uses: [String: Int] = [:]
    ) -> [Tag] {
        let needle = typed.trimmingCharacters(in: .whitespaces).lowercased()
        let matches = all
            .filter { !applied.contains($0.path) }
            .filter { needle.isEmpty || $0.path.lowercased().contains(needle) }
        let ordered = uses.isEmpty
            ? matches
            : matches.enumerated()
                .sorted { a, b in
                    let (ua, ub) = (uses[a.element.id] ?? 0, uses[b.element.id] ?? 0)
                    return ua != ub ? ua > ub : a.offset < b.offset
                }
                .map(\.element)
        return Array(ordered.prefix(limit))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField("tag — ⏎ applies it (“/” nests: life/goals)", text: $typed)
                .textFieldStyle(.roundedBorder)
                .frame(width: 240)
                .focused($focused)
                .onSubmit { apply(typed) }
            if suggestions.isEmpty {
                Text(allTags.isEmpty
                    ? "No tags yet — type one and ⏎ makes it."
                    : "⏎ makes “\(typed.trimmingCharacters(in: .whitespaces))” a new tag.")
                    .font(tokens.small)
                    .foregroundStyle(tokens.faint)
                    .lineLimit(2)
                    .frame(width: 240, alignment: .leading)
            } else {
                ForEach(suggestions, id: \.id) { tag in
                    Button { apply(tag.path) } label: {
                        TagSuggestionText(tokens: tokens, tag: tag)
                            .frame(width: 234, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(10)
        .task { focused = true }
    }

    private func apply(_ path: String) {
        let trimmed = path.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        onApply(trimmed)
    }
}

/// **A suggestion row's words** — the tag's path in the one tint
/// (`TagChipTint.color`: its chosen colour's ink, else its hashed hue) for the
/// appearance the list is drawn in, so a row on a dark card never wears the
/// light hue (VX-1136). Both suggestion lists (this popover's and
/// `TagInlineField`'s) draw their rows' words here, so the two can never
/// disagree about a row's ink.
struct TagSuggestionText: View {
    let tokens: VoiceTokens
    let tag: Tag

    @Environment(\.tagColorBook) private var colorBook
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Text(tokens.chromeLabel(tag.path))
            .font(tokens.small)
            .foregroundStyle(TagChipTint.color(tag, book: colorBook, dark: scheme == .dark))
            .lineLimit(1)
    }
}
