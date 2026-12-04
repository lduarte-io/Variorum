//
//  WingToolbarLabel.swift
//  Variorum (MAC ONLY) — Core/Views (the window toolbar's "in ‹wing›", the
//  wing switcher's door — `RootView` composes it)
//
//  **VX-833 (2) + VX-844 (the VX-828 run, batch B).** Her two asks about the
//  toolbar's "in ‹wing›" label (VX-552/VX-644 — the switcher's door):
//  · VX-833: it sits RIGHT-ALIGNED in the sidebar's top bar, never crossing
//    the vertical divider into the content area (her screenshot: it floated
//    loosely after the sidebar buttons);
//  · VX-844: a name longer than its space SCROLLS within the space it has,
//    car-radio style — the ellipsis explicitly declined.
//
//  THE MECHANISM (traced, B0): the label was the toolbar's third `.navigation`
//  item with `.frame(maxWidth: 160, alignment: .leading)` and a tail
//  truncation — a width that knew nothing of the column. The toolbar's leading
//  items are laid out by the WINDOW (traffic lights, the sidebar toggle, New
//  Note's glass group), never by the column (`ShellSplit` is an `HStack`), so
//  the label floated after New Note, and any name past the ≈ 58 pt left at the
//  240-pt default crossed the line (J5's "in walk wing").
//
//  THE BUILD (the fork's ruling — VX-833 (2)'s shape confirmed; P-828-2 (a)):
//  · the SPACE (pure, `WingLabelSpace`): the column's line (the clamped
//    `shellSidebarWidth` — the column's width IS its line's x) − 8 pt of air
//    (`FreshSidebarWidthTests.air`) − the item's own leading edge, READ live in
//    window coordinates by a zero-size AppKit probe (`WindowLeadingEdgeProbe` —
//    the leading items move: full screen drops the traffic lights), the VX-736
//    measurement standing in until the first read. The words stand at the
//    space's TRAILING edge; the hover wash hugs the words, never the empty run
//    before them. Two edges, ruled: under a 24-pt space the label is NOT drawn
//    (a sliver that cannot show a letter is no door — P-2; ⌘L and both
//    mastheads remain); with the sidebar hidden there is no line, so the label
//    keeps its old place after New Note with the old 160-pt cap.
//  · the MARQUEE (pure plan, `WingMarqueePlan`; the view, `WingMarquee`): the
//    TICKER — rest on the name's start 2.5 s, travel left at 25 pt/s with a
//    24-pt gap and the name again behind it, until that copy stands exactly
//    where the start rested (a seamless wrap), rest, repeat. Decided purely by
//    (the words' width, the space): when the words fit there is NO clock of
//    any kind (no TimelineView, no timer, no repeating animation — P-8); the
//    loop is a cancellable task keyed on (name, space, plan), so a rename, a
//    resize or a switch that makes the name fit stops it, and so does the view
//    leaving. A pass travels on a layer of its own (`WingMarqueeTrack` — Core
//    Animation carries it), so a ticking name lays out and re-renders nothing
//    per frame (VX-1132). Hard clips at both edges (no ellipsis — declined; no
//    fade — the car radio's own window). Reduce Motion: no movement — the
//    start, clipped; the hover's help carries the whole name.
//

import AppKit
import SwiftUI

// MARK: - The space (pure, pinned)

nonisolated enum WingLabelSpace {
    /// Air between the label's hover wash and the column's line — the VX-736
    /// oracle's (`FreshSidebarWidthTests.air`).
    static let air: CGFloat = 8
    /// Under this the label is not drawn (P-828-2's first edge).
    static let floor: CGFloat = 24
    /// The words' cap where no column line exists (the sidebar hidden) — the
    /// label's old frame, kept for that one case (P-828-2's second edge).
    static let looseWordsCap: CGFloat = 160
    /// The item's leading edge before the probe's first read — VX-736's
    /// measurement (the words' origin ≈ 173.8 pt in both voices, less the
    /// quiet style's 5-pt wash inset; `vx-736-hotfix-101.md:370`).
    static let fallbackOrigin: CGFloat = 169

    enum Placement: Equatable, Sendable {
        /// No room for a letter — nothing drawn.
        case hidden
        /// The item's whole width, its words trailing — the line minus the
        /// air minus the item's leading edge.
        case column(CGFloat)
        /// The sidebar hidden: the old leading place, the words capped here.
        case loose(wordsCap: CGFloat)
    }

    /// **THE RULE.** `columnLine` is the column's width (its line's x in the
    /// window); `origin` the item's leading edge in the window, nil until read.
    static func placement(sidebarShown: Bool, columnLine: CGFloat, origin: CGFloat?) -> Placement {
        guard sidebarShown else { return .loose(wordsCap: looseWordsCap) }
        let space = columnLine - air - (origin ?? fallbackOrigin)
        return space < floor ? .hidden : .column(space)
    }

    /// The widest the words may draw inside a placement — the space less the
    /// quiet style's wash inset on both sides (the wash IS the button's frame).
    static func wordsMaxWidth(in placement: Placement, washInset: CGFloat) -> CGFloat {
        switch placement {
        case .hidden: 0
        case .column(let width): max(width - 2 * washInset, 0)
        case .loose(let cap): cap
        }
    }
}

// MARK: - The marquee's plan (pure, pinned — P-828-2 (a), the ticker)

nonisolated enum WingMarqueePlan: Equatable, Sendable {
    /// The words fit (or Reduce Motion): drawn still — no clock exists.
    case still
    /// The words overflow: the ticker.
    case ticker(Ticker)

    struct Ticker: Equatable, Sendable {
        /// How far one pass travels — the words and the gap — so the copy
        /// behind them ends exactly where the start rested.
        let travel: CGFloat
        /// One pass, at the steady speed.
        let duration: Double
        /// The rest on the name's start before each pass.
        let rest: Double
        /// **VX-1104 — the wait before the FIRST pass, when it is not the
        /// rest**: a book title under the pointer starts after the short
        /// hover-intent lead (`hoverLead`). Nil — the wing label, a book's
        /// live note — is the rest, exactly as every later pass waits.
        var lead: Double? = nil

        /// The wait before the first pass.
        var firstWait: Double { lead ?? rest }
    }

    /// The ruled numbers (PROVISIONAL — her eye on the walk).
    static let rest: Double = 2.5
    static let speed: CGFloat = 25
    static let gap: CGFloat = 24
    /// Sub-point differences are measurement noise, never an overflow.
    static let tolerance: CGFloat = 0.5

    /// **VX-1104 — the hover-intent lead** (her words: *"it should start
    /// faster, not if the mouse just briefly is over it while moving around
    /// the screen but as soon as it's long enough to tell it's a hover"*):
    /// long enough that a pointer crossing a title on its way elsewhere starts
    /// nothing, short enough to read as immediate. PROVISIONAL P-1101-B1-3
    /// (alternatives 0.25 s and 0.6 s — her eye at the look decides).
    static let hoverLead: Double = 0.4

    /// **Who asks the words to move** (VX-1104) — which decides the first
    /// pass's lead; every pass after waits the rest.
    enum Asker: Equatable, Sendable {
        /// The wing label, and a book's live note (PROVISIONAL P-1101-B1-4):
        /// the first pass waits the rest, as every pass does.
        case standing
        /// A book title under the pointer: the first pass waits the
        /// hover-intent lead.
        case pointer
    }

    /// `active` (VX-1080, the book title's arm — R-1036-35): whether these
    /// words may move NOW. The wing label always may (the default); a book's
    /// title only under the pointer or on the live note, one at a time
    /// (`BookTitleTicker`). Inactive is still — no clock. `asker` (VX-1104):
    /// who asked — the pointer's title leads with `hoverLead`; the default
    /// (the wing label's call) is the standing plan, byte for byte.
    static func plan(
        words: CGFloat, viewport: CGFloat, reduceMotion: Bool, active: Bool = true,
        asker: Asker = .standing
    ) -> WingMarqueePlan {
        guard active, !reduceMotion, viewport > 0, words > viewport + tolerance else { return .still }
        let travel = words + gap
        return .ticker(Ticker(
            travel: travel, duration: Double(travel / speed), rest: rest,
            lead: asker == .pointer ? hoverLead : nil))
    }

    /// Whether words of this width overflow this viewport (the plan's own
    /// test, without the motion gates) — what a book title reports so the
    /// pointer's claim goes only to a title that would move (VX-1080).
    static func overflows(words: CGFloat, viewport: CGFloat) -> Bool {
        viewport > 0 && words > viewport + tolerance
    }

    /// Whether this plan runs a loop at all — false is "no standing timer on
    /// the common case" (P-8), as a state.
    var loops: Bool {
        if case .ticker = self { return true }
        return false
    }

    /// The loop's key: the name, the space (whole points) and the plan — a
    /// change to any restarts (or ends) the loop.
    struct LoopKey: Equatable, Sendable {
        let words: String
        let space: Int
        let plan: WingMarqueePlan
    }
}

// MARK: - The marquee (the words, still or ticking)

#if DEBUG
/// The idle-cost pin's premise (VX-1132): the passes each ticker has begun,
/// keyed by its words, so the pin proves its own label is mid-pass and never
/// counts another ticker's.
@MainActor
enum WingMarqueePasses {
    static var began: [String: Int] = [:]
}
#endif

struct WingMarquee: View {
    /// The words as drawn (the voice's chrome case already applied).
    let words: String
    /// The widest the words may draw before they scroll. (The `.ellipsis`
    /// rest ignores it: its width is what the layout proposes.)
    let maxWidth: CGFloat
    /// **VX-1080 (her R-1036-35) — how the words REST.** `.clip` is the wing
    /// label's (a hard clip at the space's edge, the ellipsis declined there —
    /// P-828-2 (a)); `.ellipsis` is a book note title's: at rest ONE line cut
    /// with "…", flexible to the width its row proposes, and the ticker only
    /// while `active` (*"only under the pointer and on the live note,
    /// otherwise just ... - and only one at a time scrolling"*). One ticker,
    /// one plan, one loop — the difference is this parameter, never a copy.
    var resting: Rest = .clip
    /// Whether the words may move now (the title's arbiter decides; the wing
    /// label always may).
    var active = true
    /// Who asked them to move (VX-1104 — the title's arbiter; the wing label
    /// is always `.standing`): decides the first pass's lead.
    var asker: WingMarqueePlan.Asker = .standing
    /// Reports whether the words overflow their width (the `.ellipsis` rest
    /// only) — so the pointer's claim goes to a title that would move.
    var onOverflow: ((Bool) -> Void)? = nil

    enum Rest: Equatable, Sendable { case clip, ellipsis }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The words' natural width in the environment's face (read, not guessed).
    @State private var wordsWidth: CGFloat?
    /// The loop's pass count: each new value is one pass the track runs; 0 is
    /// the rest (the start, still).
    @State private var pass = 0
    /// The `.ellipsis` rest's laid-out width — its viewport, read.
    @State private var shownWidth: CGFloat?

    var body: some View {
        switch resting {
        case .clip: clipBody
        case .ellipsis: ellipsisBody
        }
    }

    /// **The title's arm** (VX-1080): the resting words are the layout
    /// element — one line, "…" at the cut, as wide as the row lets them —
    /// and while the plan ticks they hide under the ticker, which draws in
    /// exactly their frame and clips there.
    private var ellipsisBody: some View {
        let viewport = shownWidth ?? 0
        let plan = WingMarqueePlan.plan(
            words: wordsWidth ?? 0, viewport: viewport, reduceMotion: reduceMotion, active: active,
            asker: asker)
        return Text(words)
            .lineLimit(1)
            .truncationMode(.tail)
            .opacity(plan.loops ? 0 : 1)
            .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { width in
                if shownWidth != width { shownWidth = width }
            }
            .background(alignment: .leading) {
                Text(words)
                    .lineLimit(1)
                    .fixedSize()
                    .hidden()
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { width in
                        if wordsWidth != width { wordsWidth = width }
                    }
            }
            .overlay(alignment: .leading) {
                if case .ticker(let ticker) = plan {
                    WingMarqueeTrack(words: words, wordsWidth: wordsWidth ?? 0, ticker: ticker, pass: pass)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(words)
            .onChange(of: WingMarqueePlan.overflows(words: wordsWidth ?? 0, viewport: viewport), initial: true) { _, now in
                onOverflow?(now)
            }
            .task(id: WingMarqueePlan.LoopKey(words: words, space: Int(viewport.rounded()), plan: plan)) {
                await run(plan)
            }
    }

    /// **The wing label's arm** (P-828-2 (a)): the words at their natural
    /// width, cut hard at the viewport's edge; while the plan ticks they hide
    /// under the track, which draws in exactly their frame.
    @ViewBuilder
    private var clipBody: some View {
        let plan = WingMarqueePlan.plan(
            words: wordsWidth ?? 0, viewport: maxWidth, reduceMotion: reduceMotion, active: active)
        let viewport = max(min(wordsWidth ?? maxWidth, maxWidth), 0)
        Text(words)
            .lineLimit(1)
            .fixedSize()
            .opacity(plan.loops ? 0 : 1)
            .frame(width: viewport, alignment: .leading)
            .clipped()
            .overlay(alignment: .leading) {
                if case .ticker(let ticker) = plan {
                    WingMarqueeTrack(words: words, wordsWidth: wordsWidth ?? 0, ticker: ticker, pass: pass)
                }
            }
            .background(alignment: .leading) {
                Text(words)
                    .lineLimit(1)
                    .fixedSize()
                    .hidden()
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { width in
                        if wordsWidth != width { wordsWidth = width }
                    }
            }
            // The words once, whatever the ticker draws.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(words)
            .task(id: WingMarqueePlan.LoopKey(words: words, space: Int(maxWidth.rounded()), plan: plan)) {
                await run(plan)
            }
    }

    /// The loop — only for a ticker; a still plan returns at once (no clock).
    /// It wakes twice a cycle, never per frame: a pass is one step of `pass`,
    /// and the track carries the travel (VX-1132). VX-1104: the FIRST wait is
    /// the plan's (`firstWait` — the rest, or the pointer's hover-intent
    /// lead), every later one the rest. A plan that ends before the first
    /// wait does (the pointer left) starts nothing; one that comes back starts
    /// its lead again (the loop is keyed on the plan).
    private func run(_ plan: WingMarqueePlan) async {
        // The rest: a pass in flight under an older key stops on the start.
        if pass != 0 { pass = 0 }
        guard case .ticker(let ticker) = plan else { return }
        var wait = ticker.firstWait
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(wait))
            guard !Task.isCancelled else { return }
            #if DEBUG
            WingMarqueePasses.began[words, default: 0] += 1
            #endif
            pass += 1
            // The pass ends on its own: the copy behind the words stands
            // where the start rested, and the track's wrap draws that frame.
            try? await Task.sleep(for: .seconds(ticker.duration))
            guard !Task.isCancelled else { return }
            wait = ticker.rest
        }
    }
}

// MARK: - The track (the moving words, on a layer of their own)

/// **The ticker's moving words** (VX-1132): the words, the gap and the words
/// again, drawn ONCE by SwiftUI in a hosting view of their own, and moved by
/// a Core Animation animation on that view's layer. A pass changes no frame
/// and runs no view update while it travels, so nothing in the window is laid
/// out or re-rendered per frame — an offset animated by SwiftUI would re-run
/// the enclosing host's view graph every frame of every pass, and in the
/// toolbar the toolbar's and the window's layout with it.
struct WingMarqueeTrack: NSViewRepresentable {
    let words: String
    /// The words' own width: the copy behind them starts one `travel` along.
    let wordsWidth: CGFloat
    let ticker: WingMarqueePlan.Ticker
    /// The loop's pass count: a new value runs one pass; 0 is the rest.
    let pass: Int

    func makeNSView(context: Context) -> TrackView {
        // A track mounted mid-loop waits for the loop's next pass.
        TrackView(passSeen: pass)
    }

    func updateNSView(_ view: TrackView, context: Context) {
        // The words wear the marquee's own environment (its font, ink,
        // appearance and scale), so the track draws them as the rest does.
        view.show(
            AnyView(Self.words(words).environment(\.self, context.environment)),
            width: wordsWidth + ticker.travel)
        view.run(pass: pass, travel: ticker.travel, duration: ticker.duration)
    }

    /// The track fills exactly the frame the resting words hold.
    func sizeThatFits(_ proposal: ProposedViewSize, nsView: TrackView, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? 0, height: proposal.height ?? 0)
    }

    /// The words, the gap, the words — from the leading edge, centred on the
    /// line, as the resting words stand.
    private static func words(_ words: String) -> some View {
        HStack(spacing: WingMarqueePlan.gap) {
            Text(words).lineLimit(1).fixedSize()
            Text(words).lineLimit(1).fixedSize()
        }
        .fixedSize()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityHidden(true)
    }

    /// Clips at its own bounds; holds the RAIL (the layer a pass animates),
    /// and the words' hosting view rides the rail. Never takes a click or a
    /// focus — the button around the marquee does.
    final class TrackView: NSView {
        /// The pass's animation key on the rail's layer.
        static let passKey = "wing-marquee-pass"

        let rail = NSView()
        private let host = NSHostingView(rootView: AnyView(EmptyView()))
        private var railWidth: CGFloat = 0
        private var passSeen: Int

        init(passSeen: Int) {
            self.passSeen = passSeen
            super.init(frame: .zero)
            wantsLayer = true
            layer?.masksToBounds = true
            clipsToBounds = true
            rail.wantsLayer = true
            // Sized by hand, never by its content's constraints; no safe-area
            // insets from the titlebar; never the window's toolbar or title.
            host.sizingOptions = []
            host.safeAreaRegions = []
            host.sceneBridgingOptions = []
            rail.addSubview(host)
            addSubview(rail)
            setAccessibilityElement(false)
        }

        required init?(coder: NSCoder) { nil }

        override var isFlipped: Bool { true }

        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        func show(_ words: AnyView, width: CGFloat) {
            host.rootView = words
            if railWidth != width {
                railWidth = width
                needsLayout = true
            }
        }

        override func layout() {
            super.layout()
            rail.frame = NSRect(x: 0, y: 0, width: railWidth, height: bounds.height)
            host.frame = rail.bounds
        }

        /// A new pass count runs one pass — the rail travels `travel` to the
        /// left, linearly, over `duration`; at its end the animation leaves
        /// and the rail stands at the start again, which draws the same frame
        /// (the copy behind the words is where the start rested). 0 stops a
        /// pass in flight on the start.
        func run(pass: Int, travel: CGFloat, duration: Double) {
            guard pass != passSeen else { return }
            passSeen = pass
            guard let layer = rail.layer else { return }
            layer.removeAnimation(forKey: Self.passKey)
            guard pass > 0 else { return }
            let move = CABasicAnimation(keyPath: "transform.translation.x")
            move.fromValue = 0
            move.toValue = -travel
            move.duration = duration
            move.timingFunction = CAMediaTimingFunction(name: .linear)
            layer.add(move, forKey: Self.passKey)
        }
    }
}

// MARK: - The placement (the slot's layout — what the geometry pin mounts)

struct WingLabelPlacementView<Content: View>: View {
    let placement: WingLabelSpace.Placement
    let content: (_ wordsMaxWidth: CGFloat) -> Content

    init(
        placement: WingLabelSpace.Placement,
        @ViewBuilder content: @escaping (_ wordsMaxWidth: CGFloat) -> Content
    ) {
        self.placement = placement
        self.content = content
    }

    var body: some View {
        let words = WingLabelSpace.wordsMaxWidth(in: placement, washInset: VoicedButtonStyle.labelInset)
        switch placement {
        case .hidden:
            // Nothing drawn — one clear point keeps the item (and its probe)
            // in the toolbar, so a wider column brings the label back.
            Color.clear.frame(width: 1, height: 1)
        case .column(let width):
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                content(words)
            }
            .frame(width: width)
        case .loose:
            content(words)
        }
    }
}

// MARK: - The slot (the column's line, the item's edge, the placement)

struct WingToolbarSlot<Content: View>: View {
    let sidebarShown: Bool
    let content: (_ wordsMaxWidth: CGFloat) -> Content

    /// The column's remembered width — the shell's own key and default
    /// (`ShellSplit`), read here so a seam drag re-lays the label alone.
    @AppStorage(ShellSplit<EmptyView, EmptyView>.widthKey)
    private var sidebarWidth: Double = ShellSplit<EmptyView, EmptyView>.idealWidth
    /// The item's leading edge in the window, as the probe last read it.
    @State private var origin: CGFloat?

    init(
        sidebarShown: Bool,
        @ViewBuilder content: @escaping (_ wordsMaxWidth: CGFloat) -> Content
    ) {
        self.sidebarShown = sidebarShown
        self.content = content
    }

    var body: some View {
        WingLabelPlacementView(
            placement: WingLabelSpace.placement(
                sidebarShown: sidebarShown,
                columnLine: ShellSplit<EmptyView, EmptyView>.clamped(sidebarWidth),
                origin: origin),
            content: content)
        .background {
            WindowLeadingEdgeProbe { edge in
                if origin != edge { origin = edge }
            }
        }
    }
}

// MARK: - The probe (the item's leading edge, in window coordinates)

/// A zero-hit AppKit view that reports where its own leading edge sits in the
/// WINDOW — read on every layout and update, on arriving in a window, and on
/// the window's resize and full-screen moves (the toolbar's leading items
/// shift when the traffic lights leave). A read costs a coordinate
/// conversion; only an edge that moved half a point or more since the last
/// report schedules one (VX-1132).
struct WindowLeadingEdgeProbe: NSViewRepresentable {
    let onEdge: (CGFloat) -> Void

    func makeNSView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.onEdge = onEdge
        return view
    }

    func updateNSView(_ nsView: ProbeView, context: Context) {
        nsView.onEdge = onEdge
        nsView.measureSoon()
    }

    final class ProbeView: NSView {
        var onEdge: ((CGFloat) -> Void)?
        private var reported: CGFloat?
        /// A report is scheduled and has not landed yet.
        private var reportPending = false
        private var observers: [NSObjectProtocol] = []
        #if DEBUG
        /// The deferred reports this probe has scheduled — the idle-cost
        /// pin's count (VX-1132).
        private(set) var reportsScheduled = 0
        #endif

        /// Never takes a click — the button above it does.
        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            for observer in observers { NotificationCenter.default.removeObserver(observer) }
            observers = []
            reported = nil
            guard let window else { return }
            let moves: [Notification.Name] = [
                NSWindow.didResizeNotification,
                NSWindow.didEnterFullScreenNotification,
                NSWindow.didExitFullScreenNotification,
            ]
            for name in moves {
                observers.append(NotificationCenter.default.addObserver(
                    forName: name, object: window, queue: .main
                ) { [weak self] _ in
                    MainActor.assumeIsolated { self?.measureSoon() }
                })
            }
            measureSoon()
        }

        override func layout() {
            super.layout()
            measureSoon()
        }

        /// Reads the edge now; only when it moved does it schedule a report,
        /// which lands after the current layout pass (never a state write
        /// mid-update) — one at a time, however many reads ask before it
        /// lands. A pass whose edge held costs this read and nothing more.
        func measureSoon() {
            guard window != nil, edgeMoved else { return }
            guard !reportPending else { return }
            reportPending = true
            #if DEBUG
            reportsScheduled += 1
            #endif
            Task { [weak self] in self?.report() }
        }

        /// The report re-reads, so it carries where the pass left the edge.
        private func report() {
            reportPending = false
            guard window != nil, edgeMoved else { return }
            let edge = self.edge
            reported = edge
            onEdge?(edge)
        }

        private var edge: CGFloat { convert(bounds, to: nil).minX }

        private var edgeMoved: Bool {
            guard let reported else { return true }
            return abs(reported - edge) >= 0.5
        }
    }
}
