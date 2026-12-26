//
//  MobileShellView.swift
//  VariorumMobile
//
//  Mobile Stage 3, batch 1 — the app's real shape (M7): shelf-first home,
//  tabs Shelf · Library (LK7: text-only, voice-cased), navigation to book
//  lists and THE editor (the S1/S2 Write surface). This replaces Phase
//  8's `MobileRootView` + capture stack.
//
//  Both tab stacks stay ALIVE (opacity-switched) so each keeps its
//  navigation state; the bottom bar (`MobileTabBar`, VM-52) stands under the
//  tab ROOTS and every pushed LIST, never inside a note (her LK-5 — "Roots and
//  lists, not notes") — drawn ONCE by this shell over the band's foot since
//  VM-253, so a swipe moves the pages and never the bar. Pushed screens keep the system navigation
//  back door in minimal inline form (functional; the nav chrome's exact
//  voice is look-track material, recorded PROVISIONAL — and VM-52's trace
//  of each screen's top edge is P-47-20).
//
//  The Stage 0 spike's DEBUG auto-run cover survives at the root (the
//  gate record's KEPT deviation — `TK2SpikeUITests` drives it); the
//  manual spike door moved to Settings. The S1 "Write S1" DEBUG door
//  RETIRED with the capture surface (the app shape is its replacement).
//

import SwiftUI
import VariorumCore

/// Where the shell can navigate. `focus` on a note ⇒ raise the keyboard
/// on arrival (the Today door's straight-into-typing invitation).
enum MobileRoute: Hashable {
    /// A book's front: the CONTENTS list (the S3 screen). P35's ruled
    /// inversion (parity A3) — "book-tap INVERTS — contents list first;
    /// Read is the door": this supersedes S4's Read-first reading of M8.
    case book(String)
    /// The Read flow (the calm continuous column) — reached through the
    /// contents screen's "Read" door, never by the book tap itself.
    case bookRead(String)
    case note(String, focus: Bool)
    /// **THE TWO ROOMS** (batch 6c — her QUESTIONS #84 ruling: *"Two rooms
    /// … two doors, two destinations, nothing shared."*). Batch 4's single
    /// `.recovery` route opened one screen holding both states and RETIRES
    /// here. Both are pushed, never held: the Trash's stranded-originals arm
    /// walks lineage families, so it is a deliberately-opened room (the
    /// Mac's own posture), and Archive follows its sibling.
    case trash
    case archive
    /// **Note ▸ Versions** (batch 6c — PL-14(f)): the moments of one note,
    /// pushed over it. The phone covers and stands its editor down, which is
    /// the honest answer to a Mac side panel it cannot have.
    case versions(String)
    /// **Settings ▸ Protection** (VM-8 unit 1, PROVISIONAL P-VM8-2): the phone's Protection screen, pushed on the stack
    /// Settings was opened over (VM-53, P-47-23: every root and a note carry Settings' door now) — and on the shelf's
    /// again after an act's reopen (F-U1-3: the shell adopts `ProtectionController.settingsRequest`).
    case protection
}

/// A ROOT SURFACE — and, since batch 10, a position in the swipe band.
///
/// It is the stack's identity (`MobileLivenessAuthority` keys registration
/// on it), so a third root surface is a third case here and nothing else:
/// the authority's rules are written against the value, never against a
/// list of two. `MobileShellBand.pages` owns the ARRANGEMENT — this enum
/// stays a plain identity.
enum MobileTab {
    /// Batch 10 (her *"a list of starred notes on the home page"*): the
    /// shelf's left-hand neighbour.
    case starred
    case shelf
    case library
}

struct MobileShellView: View {
    /// **THE SETTLE — a page ARRIVES, it does not teleport** (the batch-10
    /// cold review, MAJOR 1).
    ///
    /// The band tracked the finger one point per point and then hard-cut on
    /// every release: `tab` and the drag were written in the same
    /// synchronous turn, and neither a `Button` action nor a `DragGesture`
    /// callback carries an animation, so a page 243 pt away simply *was*
    /// at zero on the next frame. A drag has a continuous phase, so a
    /// discontinuous end reads as a bug rather than as a page turn — and
    /// this is the one feature she said was *"killing me"*.
    ///
    /// **ONE settle, both roads.** It lives on `selectPage` (the single
    /// road to a page change) and on the drag's own reset transaction, so
    /// a tap and a swipe arrive the same way and neither can drift from
    /// the other. The live drag itself is deliberately NOT animated — an
    /// animated `updating` would lag the finger, which is the 13e
    /// drag-jitter lesson from the other direction.
    static let settle: Animation = .interactiveSpring(
        response: 0.32, dampingFraction: 0.86)

    let session: AppSession
    let services: AppServices?
    let router: MobileShellRouter
    /// 13p Batch 4: the launch/protection brain — the protection screen's
    /// controller, and `canLock` for the Lock Now door (P-2: a door that
    /// cannot act is not rendered). Optional so any future composition
    /// without one still builds; the app always passes it.
    var bootstrap: AppBootstrap?

    @State private var tab: MobileTab = MobileShellBand.home
    /// Each stack's screens, TYPED (VM-253): the shell reads the visible stack's
    /// top screen to know whether the one bar stands (`MobileTabBarPlace`) — at
    /// the push itself, never a frame later. Every screen is a `MobileRoute`.
    @State private var shelfPath: [MobileRoute] = []
    @State private var libraryPath: [MobileRoute] = []
    /// The starred page's own stack (batch 10) — a starred row opens a note
    /// or a book, and a root surface that pushes needs somewhere to push.
    @State private var starredPath: [MobileRoute] = []
    /// The live band drag, in points, in the NAMED coordinate space
    /// (`MobileShellBand.coordinateSpace` — the 13e jitter rider). Zero
    /// whenever no page drag is in flight.
    ///
    /// **`@GestureState`, not `@State`** (the batch-10 cold review, MINOR 1).
    /// `onEnded` was the only road back to zero, and a DragGesture that is
    /// CANCELLED rather than ended — a system edge gesture taking over, a
    /// call sheet, an interruption mid-pan — does not reliably deliver it.
    /// A stranded value left the shell parked part-way between two pages
    /// with a sliver of each showing and the neighbour inert. SwiftUI resets
    /// gesture state however the gesture ends, cancellation included, so
    /// the failure cannot occur rather than being cleaned up after.
    ///
    /// **And the reset carries THE SETTLE** (`resetTransaction`): a
    /// snap-back is the commoner outcome of a release — the landing distance
    /// is 28 % of the screen — and it must glide back exactly as a landing
    /// glides forward, or the band's most frequent release is its ugliest.
    @GestureState(resetTransaction: Transaction(animation: MobileShellView.settle))
    private var bandDrag: CGFloat = 0
    /// **A band drag HELD at this offset — a TEST SEAM and nothing else** (VM-253;
    /// `MobileWriteScreen`'s `editor:` precedent): the app passes nothing, so it is
    /// zero and the band is exactly the finger's. A pin hands in a value to draw the
    /// band MID-SWIPE — the frame VM-253 is about — which no in-process harness can
    /// reach with a real finger (a `DragGesture` is not drivable through
    /// `accessibilityActivate`). Clamped by the band's own rule, as a finger is.
    private let heldDrag: CGFloat
    /// VM-260 F-1a-W1 — **the keyboard as UIKit's keyboard layout guide reads
    /// it** (its top and the window's resting foot, window points; nil while no
    /// keyboard is up), reported by the probe behind the band
    /// (`MobileKeyboardFloorProbe`). The band's foot is never left below it
    /// (`MobileKeyboardFloor.lift`).
    @State private var keyboardReading: MobileKeyboardFloor.Reading?
    /// VM-260 G-3 — **whether SwiftUI's own avoidance has met the keyboard the
    /// probe reads** (`MobileKeyboardFloor.sawAvoidance`): the memory that tells
    /// a keyboard leaving (the floor gives a band at rest nothing) from one
    /// SwiftUI never avoided (the floor lifts the band to it). Forgotten with
    /// the reading.
    @State private var avoidanceSawKeyboard = false
    /// **A keyboard reading HELD — a TEST SEAM and nothing else** (`heldDrag`'s
    /// precedent): the app passes nil, so the probe's reading stands; a pin
    /// hands one in to see the band answer a keyboard the in-process harness
    /// cannot raise.
    private let heldKeyboard: MobileKeyboardFloor.Reading?
    /// **THE DIRECTION LATCH**, decided once per gesture and then not
    /// re-asked: `nil` while undecided, `true` for a page, `false` for a
    /// drag this band has declined (a vertical scroll). Without the latch a
    /// drag that starts vertical and curves could begin paging mid-scroll.
    @State private var bandEngaged: Bool?
    @State private var shelfModel: MobileShelfViewModel
    @State private var libraryModel: MobileLibraryViewModel
    /// The scraps area's model (parity C3 — the Library's third filter).
    @State private var scrapsModel: MobileScrapsModel
    /// The Trash room's model (PR2) — one per shell, so the filter and sort
    /// survive a push/pop the way the Library's do.
    @State private var trashModel: MobileTrashModel
    /// The Archive room's own model (batch 6c). Two rooms, two models —
    /// *"nothing shared"* is the ruling's own clause, and a shared model
    /// would have kept one error slot and one receipt slot between two rooms
    /// that exist to be read apart.
    @State private var archiveModel: MobileArchiveModel
    /// The starred set (parity C3 — ONE model threaded to every surface
    /// carrying the star door, the Mac StarDoor discipline).
    @State private var starsModel: MobileStarsModel
    /// VM-56 — the wing the phone stands in: the held wings read (a wing
    /// that dies returns the phone to Home) and its name, the roots' title.
    /// VM-225 — the SHARED brain (VM-63's hoist; batch 1's interim holder
    /// folded into it), and the interim wing door over it.
    @State private var wings: WingsModel
    @State private var wingDoor: MobileWingDoor
    @State private var settingsPresented = false
    /// VM-8 unit 2 — F-U2-E (PROVISIONAL P-VM8-8): the open library's protection receipts on the phone — the faces'
    /// `speak` door, shown by the Protection screen (one shell per open: a re-keying act's receipt owed to its reopen is
    /// spoken into the shell that re-pushes the screen).
    @State private var protectionReceipts = MobileProtectionReceipts()
    /// VM-61 — the phone's ONE message line (the face of `session.status`),
    /// hosted once, here, above everything this shell presents.
    @State private var messageLine: MobileMessageLineModel
    /// VM-61 — the tab bar's drawn height, so the line sits above its doors on
    /// a root and (VM-52) a pushed list (measured on `MobileTabBar`, never
    /// assumed: umbrella VM-47 owns the bar's size).
    @State private var tabBarHeight: CGFloat = 0
    /// VM-253 — the Versions LISTINGS showing now, per stack: the one screen
    /// whose route cannot say whether it stands over the bar (its listing does,
    /// a moment's reader does not). Counted by the listing's reserved place
    /// appearing and leaving, read by `barOnScreen`. (VM-47's count of every
    /// list's own bar retired with those copies.)
    @State private var versionsListingsShowing: [MobileTab: Int] = [:]
    /// VM-47 (the walk's W-A1, redone) — each page's declared edge grounds, for
    /// the strips the shell paints beyond the band (`MobileEdgeGrounds.swift`).
    @State private var edgeGrounds = MobileEdgeGroundsBoard()
    @Environment(\.colorScheme) private var scheme
    #if DEBUG
    // Stage 0 TK2 spike auto-run (KEPT — the executable §5 form).
    @State private var spikePresented = SpikeLaunch.autoRunRequested || SpikeLaunch.uiTestBenchRequested
    #endif

    init(
        session: AppSession, services: AppServices?, router: MobileShellRouter,
        bootstrap: AppBootstrap? = nil, heldDrag: CGFloat = 0,
        heldKeyboard: MobileKeyboardFloor.Reading? = nil
    ) {
        self.session = session
        self.services = services
        self.router = router
        self.bootstrap = bootstrap
        self.heldDrag = heldDrag
        self.heldKeyboard = heldKeyboard
        _shelfModel = State(initialValue: MobileShelfViewModel(session: session))
        _libraryModel = State(initialValue: MobileLibraryViewModel(session: session))
        _scrapsModel = State(initialValue: MobileScrapsModel(session: session))
        _trashModel = State(initialValue: MobileTrashModel(session: session))
        _archiveModel = State(initialValue: MobileArchiveModel(session: session))
        _starsModel = State(initialValue: MobileStarsModel(session: session))
        let wings = MobileWingDoor.phoneWings(session)
        _wings = State(initialValue: wings)
        _wingDoor = State(initialValue: MobileWingDoor(
            wings: wings,
            // P-55-18: a switch files the box's draft in its own wing first.
            fileCaptureFirst: { [quickNote = router.quickNote] in
                await quickNote.fileOnLeaving()
            }))
        _messageLine = State(initialValue: MobileMessageLineModel(
            status: session.status, voice: { [router] in router.voice },
            // VM-51 (the VM-47 run): the line wears the shell's look — voice,
            // palette and tint, the shell's own settings road; since VM-247
            // this phone's own look, laid over the library's settings.
            look: { [router] dark in router.tokens(dark: dark) }))
        // The quick-note box's session (round 2, M5). Bound HERE and not
        // in a `.task` deliberately: `bind` is idempotent and writes only
        // `@ObservationIgnored` storage, so it cannot re-enter the view
        // update — and doing it synchronously leaves no window in which a
        // keystroke could find a box with no store to mint into.
        router.quickNote.bind(session: session)
        // VM-51: the open library's theme (the hoisted store), bound here for
        // the quick note's reason — idempotent per session, `@ObservationIgnored`
        // storage only; started by this view's `.task`.
        router.bindTheme(session: session)
    }

    /// This phone's voice and palette (VM-247; the library's until then,
    /// VM-51), in this device's appearance (LK-2) — the ONE settings → tokens
    /// road, via the router.
    private var tokens: VoiceTokens {
        router.tokens(dark: scheme == .dark)
    }

    var body: some View {
        // **THE BAND** (batch 10 — her *"we need a swipe gesture for between
        // shelf and library it's killing me"*). The reader supplies the ONE
        // number the arithmetic needs: a page's width. Everything else is
        // `MobileShellBand`'s.
        //
        // **No paging container, deliberately** — the brief's in-batch fork.
        // Each stack below is constructed by the same code, in the same
        // order, with the same modifiers as before this batch; the band only
        // OFFSETS them. That is what makes "both stacks stay alive exactly as
        // today" a structural fact rather than a claim about a container's
        // undocumented offscreen-page lifetime.
        GeometryReader { proxy in
            let width = proxy.size.width
            // VM-260 F-1a-W1: how far the band rises so its foot meets the
            // keyboard — zero wherever SwiftUI's own avoidance already reaches
            // it (every case but the short ones: the walk's 52, and G-3's
            // keyboard SwiftUI never avoided).
            let sighting = MobileKeyboardFloor.Sighting(
                bandFoot: proxy.frame(in: .global).maxY, reading: heldKeyboard ?? keyboardReading)
            let lift = MobileKeyboardFloor.lift(
                bandFoot: sighting.bandFoot,
                reading: sighting.reading,
                noteShowing: noteShowing,
                avoidanceSawKeyboard: avoidanceSawKeyboard)
            ZStack {
                page(.starred, width: width) {
                    stack(path: $starredPath, owner: .starred) {
                        MobileStarredView(
                            stars: starsModel, tokens: tokens,
                            wingName: MobileWingTitle.name(of: wings),
                            onWingDoor: { wingDoor.open() },
                            tabBar: { barSpace },
                            onOpen: { push($0, in: .starred) })
                    }
                }
                page(.shelf, width: width) {
                    stack(path: $shelfPath, owner: .shelf) {
                        MobileShelfView(
                            model: shelfModel, stars: starsModel,
                            quickNote: router.quickNote, tokens: tokens,
                            wingName: MobileWingTitle.name(of: wings),
                            onWingDoor: { wingDoor.open() },
                            tabBar: { barSpace },
                            // VM-256: every road onto a stack is the one push door,
                            // which lands nothing on a page she has since left.
                            onOpenBook: { id in
                                leavingShelf { push(.book(id), in: .shelf) }
                            },
                            onOpenForWriting: { id in
                                leavingShelf { push(.note(id, focus: true), in: .shelf) }
                            })
                            // (VM-255: the Trash's door is the Library's alone — her
                            // "only show the trash icon within library".)
                    }
                }
                page(.library, width: width) {
                    stack(path: $libraryPath, owner: .library) {
                        MobileLibraryView(
                            model: libraryModel, scraps: scrapsModel, stars: starsModel,
                            // The filter batch (#92(a)): the books filter lists her
                            // books as rows, through the SHELF's own model — one held
                            // observation and one set of row faces, never a second.
                            books: shelfModel,
                            tokens: tokens,
                            wingName: MobileWingTitle.name(of: wings),
                            onWingDoor: { wingDoor.open() },
                            tabBar: { barSpace },
                            onOpen: { push($0, in: .library) },
                            onOpenTrash: { push(.trash, in: .library) },
                            onOpenArchive: { push(.archive, in: .library) },
                            isOnScreen: libraryOnScreen(width: width))
                    }
                }
            }
            // F-1a-W1: lifted off a keyboard its avoidance fell short of — the
            // pages, the one bar and the clip together (the reader sets this
            // frame at its top; what the lift leaves below is the shell's edge
            // grounds, behind the keyboard's glass).
            .frame(width: proxy.size.width, height: max(0, proxy.size.height - lift))
            // **VM-253 — THE ONE BAR, OUTSIDE THE PAGES.** Her words: "the bar
            // should stay still and just the highlighted pill should change."
            // Laid over the band's foot, where every root and pushed list keeps
            // its place (`barSpace`), so the band's offset moves the pages under
            // it and never the bar; only `current` — the chip — follows `tab`.
            // Inside the band's frame (it rides above a keyboard exactly as the
            // pages' feet do) and before its clip (drawn exactly as a page's
            // copy was).
            .overlay(alignment: .bottom) {
                if barOnScreen { tabBar }
            }
            // Neighbours sit exactly one screen away, so nothing but the
            // current page can draw — and the clip says so rather than
            // relying on the window's own edge to hide them.
            .clipped()
            .contentShape(Rectangle())
            .coordinateSpace(name: MobileShellBand.coordinateSpace)
            // `.simultaneousGesture`, because the roots underneath are
            // vertical `ScrollView`s and a page swipe must not take the
            // scroll's place — the two recognize together and the LATCH
            // decides which one this drag was.
            //
            // `including:` is the ROOT-SURFACES-ONLY rule made structural
            // (the brief: *"the shell pages only when the ROOT surfaces are
            // showing, never inside a pushed note"*): inside a pushed note
            // the mask drops to `.subviews`, so the editor's own horizontal
            // gestures are the only ones on the screen and the band cannot
            // fight them.
            .simultaneousGesture(
                bandGesture(width: width),
                including: pagingAllowed ? .all : .subviews)
            // VM-260 G-3: the floor's memory of whether SwiftUI's avoidance has
            // met this keyboard — read after each change of the band's foot or the
            // reading, outside the body (`MobileKeyboardFloor.sawAvoidance`).
            .onChange(of: sighting, initial: true) { _, now in
                avoidanceSawKeyboard = MobileKeyboardFloor.sawAvoidance(
                    avoidanceSawKeyboard, bandFoot: now.bandFoot, reading: now.reading)
            }
        }
        // VM-47 (the walk's W-A1, redone): the strips BEYOND the band — under
        // the status bar, past the home indicator, behind a keyboard — painted
        // here, behind the band, in the showing page's declared grounds
        // (`MobileEdgeGrounds.swift`). The band's own clip stays the safe area,
        // so no content of a page ever reaches them; with a bar at the foot the
        // bottom strip continues the bar's own ground (`MobileTabBar.body`'s
        // room). A background: no frame inside the band moves.
        .background {
            MobileEdgeGroundsLayer(
                board: edgeGrounds, stack: tab, atRoot: pagingAllowed,
                barGround: barOnScreen ? tokens.room : nil,
                fallback: tokens.room)
        }
        // VM-260 F-1a-W1: the keyboard layout guide's reader — filling the
        // window behind everything, untouchable and unheard — the band's floor.
        .background {
            MobileKeyboardFloorProbe(active: !noteShowing) { reading in
                withAnimation(.easeOut(duration: 0.25)) { keyboardReading = reading }
            }
            .ignoresSafeArea()
        }
        // VM-61: the one message line — its own overlay window over this
        // scene, above every sheet and alert this shell presents; it lifts
        // over the tab bar wherever a bar is on screen — a root, and (VM-52)
        // a pushed list.
        .background(MobileMessageLineHost(
            model: messageLine, chromeInset: barOnScreen ? tabBarHeight : 0))
        // (13p Batch 4's notice bar — today's nudge and reminder — left with today's road at VX-329 U1.)
        // VM-53: Settings' door from every root's gear (a ⋯ menu until VM-255) and a note's ⋯ sheet
        // (`MobileSettingsGear.swift`).
        .environment(\.mobileSettingsDoor, MobileSettingsDoor { settingsPresented = true })
        .sheet(isPresented: $settingsPresented) {
            settingsSheet
        }
        // VM-225 — the interim wing door's plain list (the name on any root
        // opens it). A pick lands on the wing's Bookcase: the door counts the
        // landing, and the shell shows the Shelf page through its one page
        // road (P-55-14: the door is on a root's line, so the page left
        // already stands at its root and nothing she has open is closed. The
        // Shelf's own stack never holds a screen while hidden — VM-256: the one
        // page road returns every page left to its root, and the one push door
        // lands nothing on a page not showing — so the landing always shows the
        // Bookcase itself).
        .sheet(isPresented: $wingDoor.isOpen) {
            MobileWingListSheet(door: wingDoor, tokens: tokens)
                .presentationDetents([.medium, .large])
        }
        .onChange(of: wingDoor.landings) { _, _ in selectPage(.shelf) }
        // VM-8 unit 1 — F-U1-3: a reopen's ask for Protection, adopted once (a fresh shell on appear; a standing one on
        // change).
        .onAppear { adoptProtectionRequest() }
        .onChange(of: bootstrap?.protection.settingsRequest) { _, _ in adoptProtectionRequest() }
        // VM-8 unit 2 — F-U2-E: the open library's faces speak their receipts into this shell's holder (the owed ones at
        // once — `RoadStandingModel.speak`'s own rule).
        .onAppear { attachProtectionReceipts() }
        .onChange(of: bootstrap?.roadStanding.map { ObjectIdentifier($0) }) { _, _ in attachProtectionReceipts() }
        .task { await starsModel.start() }
        // VM-51: the library's theme — held for the shell's life, so the
        // library's settings land here and in the editors (since VM-247 under
        // this phone's own look: a voice or palette chosen on the Mac moves
        // nothing here).
        .task {
            #if DEBUG
            // The walk's palette seam (DEBUG only; nothing without its env) —
            // this phone's palette since VM-247.
            MobileWalkLaunch.applyPalette(to: router.look)
            #endif
            await router.theme?.start()
        }
        .task { await wings.track() }
        // VM-65: the timing layer's "home on screen" (launch and unlock).
        .onAppear { MobileTiming.homeAppeared() }
        #if MEASURING_BUILD && targetEnvironment(simulator)
        // VM-297: what a simulator's launch does here with no finger on the screen (`MeasuringRehearsal`). Each reads
        // `tab` as it is called, so it lands on the page showing then.
        .onAppear {
            MeasuringRehearsal.shellIsUp(MeasuringRehearsal.ShellActs(
                openSettings: { settingsPresented = true },
                openBook: { bookID in
                    settingsPresented = false
                    push(.book(bookID), in: tab)
                },
                openNote: { noteID in push(.note(noteID, focus: false), in: tab) },
                leaveTheTop: {
                    let stood = !pagingAllowed
                    pop(in: tab)
                    return stood
                }))
        }
        #endif
        // R27b's starter Journal used to be seeded from HERE, concurrently
        // with the task that composes AppServices — which is what the
        // batch-5 cold review's MAJOR was about: the seed always won that
        // race, so its virgin-store guard was asked before sync could
        // possibly have answered. It now runs in `VariorumMobileApp`'s own
        // task, AFTER `services.start()`, where sign-in is settled and the
        // sync gate has something true to read.
        #if DEBUG
        .fullScreenCover(isPresented: $spikePresented) { SpikeScreen() }
        #endif
        // VM-254: her text-size setting reaches every her-words role under the
        // shell — both pages, every pushed screen, and every sheet presented
        // above (they inherit their presenter's environment) — through the type
        // layer's one environment value. Outermost, so every sheet is inside it.
        .environment(\.phoneWordsScale, router.look.choice.textSize.wordsScale)
    }

    /// The Settings sheet. FIX-B4 (fire-and-DO): the DEBUG "Open the
    /// pocket guide" door really OPENS the book — dismiss the sheet and
    /// push the book's contents onto the VISIBLE stack (VM-53: Settings
    /// opens from every root and a note now, so it is no longer always the
    /// shelf's; the tab itself is deliberately not written — the tab doors
    /// own the liveness handoff).
    private var settingsSheet: some View {
        #if DEBUG
        return MobileSettingsView(
            session: session, router: router, services: services,
            bootstrap: bootstrap,
            onOpenProtection: { openProtection() },
            onOpenTutorialBook: { bookID in
                settingsPresented = false
                push(.book(bookID), in: tab)
            })
        #else
        return MobileSettingsView(
            session: session, router: router, services: services,
            bootstrap: bootstrap,
            onOpenProtection: { openProtection() })
        #endif
    }

    // MARK: - The band (batch 10)

    /// One page of the band: offset by its distance from the current page
    /// plus the live drag, and inert + invisible to assistive technology
    /// unless it IS the current page.
    ///
    /// The three flags are the pre-batch ones, minus opacity: a neighbour
    /// used to be hidden by `opacity(0)` and is now hidden by being a
    /// screen away, which is what lets a drag reveal it.
    private func page<Content: View>(
        _ owner: MobileTab, width: CGFloat, @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .offset(
                x: MobileShellBand.offset(
                    for: owner, current: tab, drag: drag(width: width), width: width))
            .allowsHitTesting(tab == owner)
            .accessibilityHidden(tab != owner)
            // VM-47 (the walk's W-C2): what a page's fields read so a page that
            // is not on screen never holds the keyboard.
            .environment(\.mobilePageShowing, tab == owner)
            // VM-47 (the walk's W-A1, redone): where this page's screens
            // declare their edge grounds, and which stack they stand on.
            .environment(\.mobileEdgeGroundsBoard, edgeGrounds)
            .environment(\.mobileEdgeGroundsStack, owner)
    }

    /// **VM-68 — THE LIBRARY IS ON SCREEN**: its page is drawn at all (the
    /// current page, or revealed by a band drag — `MobileShellBand.isDrawn`)
    /// AND its stack is at its root (a note pushed on it covers the listing).
    /// Its listings are held only while this is true: off screen in the band
    /// it is alive but idle, so typing in the box or in a note sets off no
    /// Library read and no redraw; the moment any of it is drawn again, its
    /// held page's first fetch re-asks it.
    private func libraryOnScreen(width: CGFloat) -> Bool {
        libraryPath.isEmpty
            && MobileShellBand.isDrawn(.library, current: tab, drag: drag(width: width), width: width)
    }

    /// The band's drag as the pages read it: the finger's (already clamped by the
    /// gesture), plus the held test seam, clamped by the same rule (zero in the app).
    private func drag(width: CGFloat) -> CGFloat {
        bandDrag + MobileShellBand.clampedDrag(heldDrag, current: tab, width: width)
    }

    /// **THE ROOT-SURFACES-ONLY RULE.** The band pages only while the
    /// visible stack is at its root; inside a pushed note or book the
    /// gesture is masked off entirely, so the editor's horizontal gestures
    /// and the system's back-swipe never share a screen with it.
    private var pagingAllowed: Bool {
        switch tab {
        case .starred: return starredPath.isEmpty
        case .shelf: return shelfPath.isEmpty
        case .library: return libraryPath.isEmpty
        }
    }

    /// **The one bar stands** (VM-253; the VM-55 re-land's meeting 2 for the
    /// line's lift): the visible stack's top screen is a root or a pushed list
    /// (`MobileTabBarPlace` — read from the route at the push itself, so a push
    /// from a root to a list never drops the bar for a frame), or Versions while
    /// its listing shows. Inside a note, on Read, the Versions reader and
    /// Protection there is none, and the line keeps to the safe area's foot.
    private var barOnScreen: Bool {
        MobileTabBarPlace.stands(
            over: path(of: tab).last,
            versionsListingShowing: (versionsListingsShowing[tab] ?? 0) > 0)
    }

    /// VM-260 F-1a-W1: a NOTE is the visible stack's top screen — the keyboard
    /// floor leaves it alone (its text view rides the keyboard guide itself, and
    /// its screen ignores the keyboard region).
    private var noteShowing: Bool {
        if case .note = path(of: tab).last { return true }
        return false
    }

    /// One stack's screens, by its identity.
    private func path(of owner: MobileTab) -> [MobileRoute] {
        switch owner {
        case .starred: starredPath
        case .shelf: shelfPath
        case .library: libraryPath
        }
    }

    /// The page drag. The latch is taken ONCE per gesture and honoured for
    /// its lifetime; a declined drag contributes nothing, so a vertical
    /// scroll cannot page even if it curves.
    private func bandGesture(width: CGFloat) -> some Gesture {
        DragGesture(
            minimumDistance: 1,
            coordinateSpace: .named(MobileShellBand.coordinateSpace)
        )
        // THE LATCH, and only the latch — it is ordinary view state,
        // because `onEnded` must be able to read the decision this drag
        // took, and gesture state is gone by then.
        .onChanged { value in
            guard bandEngaged == nil else { return }
            if MobileShellBand.engages(value.translation) {
                bandEngaged = true
            } else if abs(value.translation.height) > MobileShellBand.engageDistance {
                // It committed to the vertical first — this drag is the
                // scroll view's, and asking again later is what the latch
                // exists to prevent.
                bandEngaged = false
            }
        }
        // THE LIVE DRAG, as gesture state: SwiftUI owns its lifetime, so a
        // cancelled gesture cannot strand the band (MINOR 1).
        .updating($bandDrag) { value, drag, _ in
            guard bandEngaged == true else { return }
            drag = MobileShellBand.clampedDrag(
                value.translation.width, current: tab, width: width)
        }
        .onEnded { value in
            // The latch is this view's to clear; the drag is SwiftUI's.
            defer { bandEngaged = nil }
            guard bandEngaged == true else { return }
            let landed = MobileShellBand.landing(
                current: tab,
                drag: MobileShellBand.clampedDrag(
                    value.translation.width, current: tab, width: width),
                predictedEnd: value.predictedEndTranslation.width,
                width: width)
            selectPage(landed)
        }
    }

    /// **ONE ROAD TO A PAGE CHANGE — a tap and a swipe are the same act.**
    ///
    /// This is the tab door's body, lifted so the swipe cannot become a
    /// second, quieter version of it. Both halves matter and both used to
    /// live only in `tabDoor`:
    ///
    /// · **A5-8 — leaving mints and clears.** A page change is a leaving,
    ///   so the quick-note box files what is in it. A swipe that skipped
    ///   this would have been a new road off the shelf that loses what the
    ///   tab door preserves.
    /// · **The liveness handoff** (S3 ladder BLOCKER; the architectural
    ///   review's MAJOR 2): the token is minted SYNCHRONOUSLY here, in the
    ///   same turn as the `tab` assignment, so the ORDER of requests is
    ///   fixed before any task runs.
    /// · **The settle** (the cold review's MAJOR 1): the page change is the
    ///   thing being animated, so the animation belongs where the change
    ///   happens — which makes "a tap and a swipe are the same act" true of
    ///   how they LOOK as well as of what they do.
    ///
    /// · **The page left returns to its root** (VM-256, her R-260-5 — "Note
    ///   closes on leaving"): on EVERY road — a tab, a swipe, a wing landing,
    ///   the Protection ask's adoption — the stack being left is returned to
    ///   its root here, unanimated (the slide is the motion). A note standing
    ///   on it closes exactly as Back closes it: its screen's own leaving road
    ///   flushes and leaves the quiet savepoint (`closeAutoCommit`'s occasion —
    ///   the note stops being shown), so P-71-1's hidden open note is gone.
    ///   With the push door's half (`push(_:in:)` lands nothing on a page not
    ///   showing), a hidden page always stands at its root, so arriving
    ///   anywhere — a tap, or a swipe revealing the neighbour mid-flight —
    ///   shows the page itself.
    private func selectPage(_ target: MobileTab) {
        guard tab != target else { return }
        popToRoot(tab, animated: false)
        withAnimation(Self.settle) { tab = target }
        let editors = router.editors
        let handoff = editors.beginHandoff()
        let quickNote = router.quickNote
        Task {
            await quickNote.fileOnLeaving()
            await editors.tabDidBecomeVisible(target, handoff: handoff)
        }
    }

    /// One tab's navigation stack: a voiced root + the shared route
    /// destinations. `owner` is the STACK's identity, not the visible tab
    /// (S3 ladder BLOCKER wiring: a hidden stack's screens re-render while
    /// the other tab shows, so liveness registration must carry the
    /// owning stack, never `tab`'s current value).
    private func stack<Root: View>(
        path: Binding<[MobileRoute]>, owner: MobileTab, @ViewBuilder root: () -> Root
    ) -> some View {
        NavigationStack(path: path) {
            root()
                // VM-47 (the walk's W-A1, redone): the root's edge declaration
                // is the root's; every pushed screen says it is not, explicitly
                // (whichever environment a destination inherits).
                .environment(\.mobileEdgeGroundsAtRoot, true)
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: MobileRoute.self) { route in
                    destination(route, in: owner)
                        .environment(\.mobileEdgeGroundsAtRoot, false)
                }
        }
    }

    @ViewBuilder
    private func destination(_ route: MobileRoute, in owner: MobileTab) -> some View {
        switch route {
        case .book(let readingID):
            // P35 (parity A3, her ruled flip): a book opens into its
            // CONTENTS list; Read is the door from there. Tapping into a
            // note edits it in Write — both roads unchanged.
            MobileBookView(
                session: session, readingID: readingID, tokens: tokens,
                onOpen: { push(.note($0, focus: false), in: owner) },
                onRead: { push(.bookRead(readingID), in: owner) },
                // Batch 10: a note minted INSIDE the book opens for
                // writing (the `+ New Note` grammar on both other roots).
                onOpenForWriting: { push(.note($0, focus: true), in: owner) },
                // PR4: the book went — never leave a contents list standing
                // on a tombstone. Any road that ends the book may report it,
                // and more than one may report the same going, so the leaving
                // is scoped to this route: a second report pops nothing.
                onDeleted: { leave(.book(readingID), in: owner) })
                // VM-52: a LIST — the bar stands at its foot (VM-253: the list
                // keeps the place; the shell draws the one bar over it).
                .safeAreaInset(edge: .bottom, spacing: 0) { barSpace }
        case .bookRead(let readingID):
            MobileReadView(
                session: session, readingID: readingID, tokens: tokens,
                onOpen: { push(.note($0, focus: false), in: owner) })
        case .note(let postID, let focus):
            MobileWriteScreen(
                session: session, postID: postID, router: router,
                beginEditing: focus, tab: owner,
                onOpenNote: { push(.note($0, focus: false), in: owner) },
                // PR1: the note went — pop, because a Write surface standing
                // on a tombstoned note is exactly what the delete door must
                // not leave behind.
                onDeleted: { pop(in: owner) },
                // Batch 6c: the ⋯ sheet's Versions… row, pushed onto the
                // OWNING stack (never the visible tab's — the S3 rule).
                onOpenVersions: { push(.versions(postID), in: owner) })
        case .trash:
            MobileTrashView(
                model: trashModel, tokens: tokens,
                onOpen: { push(.note($0, focus: false), in: owner) })
                .safeAreaInset(edge: .bottom, spacing: 0) { barSpace }  // VM-52: a list
        case .archive:
            MobileArchiveView(
                model: archiveModel, tokens: tokens,
                onOpen: { push(.note($0, focus: false), in: owner) })
                .safeAreaInset(edge: .bottom, spacing: 0) { barSpace }  // VM-52: a list
        case .versions(let postID):
            // Built per push: a note's moments are that note's, and this
            // screen's whole lifetime is one visit (the read is the note's
            // own version count — never corpus-shaped).
            // VM-52: the bar stands over the LISTING (a list) and leaves while a
            // moment's words are read (the reader is her words, not a list) —
            // the listing keeps the place and says it is showing (VM-253).
            MobileVersionsScreen(
                session: session, postID: postID, tokens: tokens,
                listingBar: AnyView(versionsListingSpace(owner)))
        case .protection:
            // VM-52: NO bar here (PROVISIONAL P-47-18) — not a root, not a
            // list, and while new words are held on screen it gives no way off
            // it but her close (the screen's `navigationBarBackButtonHidden`);
            // a tab would be one.
            // VM-8 unit 1: the bootstrap's standing faces (kept across every reopen with the presenter and the account
            // section's model); the services for the Account sheet.
            MobileProtectionScreen(standing: bootstrap?.roadStanding, services: services, tokens: tokens)
                // VM-8 unit 2 — F-U2-E: the receipts the open library's faces spoke (P-VM8-8).
                .environment(protectionReceipts)
        }
    }

    /// **VM-8 unit 2 — F-U2-E (PROVISIONAL P-VM8-8): THE PROTECTION RECEIPTS' PHONE HOME.** The open library's faces speak
    /// through `RoadStandingModel.speak` (the Mac's ready window hands it the status seam); the phone hands it this shell's
    /// holder, which the Protection screen shows. Setting it speaks the receipts the open owes at once (rule 1's restore
    /// receipt, the key-file offer's, a crossing's or a re-keying account act's owed to its reopen).
    private func attachProtectionReceipts() {
        guard let standing = bootstrap?.roadStanding else { return }
        let receipts = protectionReceipts
        standing.speak = { text in receipts.say(text) }
    }

    /// **VM-8 unit 1 — F-U1-3: SETTINGS ASKED BACK TO PROTECTION** (VX-206's road, the Mac's `AppSettingsView
    /// .adoptProtectionRequest` idiom). A re-keying act from the Protection screen — her join into her Castle account —
    /// reopens the library: the `.ready` tree goes down (this shell and the pushed screen with it) and comes back fresh,
    /// while the act's confirm (its words moment, its first round) lives on in the bootstrap's presenter. The reopen asks
    /// for Protection back (`requestProtectionPaneForRoadCrossing`); this shell adopts each ask ONCE (the controller's
    /// counter and its "adopted" mark both live on the controller, which outlives the shell) and pushes the screen again on
    /// the shelf's stack, where the standing sheet presents again.
    private func adoptProtectionRequest() {
        guard let protection = bootstrap?.protection, Self.adoptsProtectionRequest(protection) else { return }
        settingsPresented = false
        if tab != .shelf { selectPage(.shelf) }
        shelfPath = [.protection]
    }

    /// The adoption rule, pinnable: an ask newer than the last adopted one is adopted ONCE (and marked so); every other
    /// read adopts nothing.
    static func adoptsProtectionRequest(_ protection: ProtectionController) -> Bool {
        guard protection.settingsRequest > protection.settingsRequestAdopted else { return false }
        protection.settingsRequestAdopted = protection.settingsRequest
        return true
    }

    /// VM-8 unit 1 — Settings' *Protection…* door: Settings goes, the screen is pushed on the VISIBLE stack (VM-53 —
    /// Settings opens from every root and from a note now, so the screen lands where she is and Back returns her there;
    /// it was the shelf's, when Settings was the shelf's own door). Leaving the shelf files the quick-note box first
    /// (A5-8); on another root the box is already filed. PROVISIONAL P-47-23.
    private func openProtection() {
        settingsPresented = false
        let here = tab
        leavingShelf { push(.protection, in: here) }
    }

    /// A5-8 — LEAVING MINTS AND CLEARS. Every road OFF the shelf root
    /// files what is in the quick-note box first: the push happens
    /// immediately (navigation must never wait on a write), and the filing
    /// runs to completion on its own because the box's text lives on the
    /// router's model, not on a view that is about to be covered. The box
    /// comes back empty, which is the Mac pad's closing-files-it grammar.
    private func leavingShelf(_ push: () -> Void) {
        let quickNote = router.quickNote
        Task { await quickNote.fileOnLeaving() }
        push()
    }

    /// **The ONE push door** — the OWNING stack's path, never the visible
    /// tab's (the S3 BLOCKER wiring rule) — **and it lands nothing on a page
    /// that is not showing** (VM-256, R-260-5). A door that mints and then opens
    /// (New Note, Today, a created book, a diverged copy) pushes when its mint
    /// returns; if she has changed page meanwhile, the screen is NOT pushed onto
    /// the page she left: it would mount there hidden — an editor registering and
    /// taking the pen on a page she cannot see — and be what that page shows when
    /// she comes back. The made thing is kept (it lists where it lives); nothing
    /// opens it. PROVISIONAL (the record's P-260-1a). **And it says so** (A-260-1,
    /// batch 1b): a kept-not-opened note or book is an outcome other than the
    /// one she asked for — a DIRECTION naming where it is (`MobilePushLanding`),
    /// on the one line, never a refusal, no Undo.
    private func push(_ route: MobileRoute, in owner: MobileTab) {
        guard owner == tab else {
            MobileLine.say(MobilePushLanding.direction(for: route), as: .direction, session: session)
            return
        }
        switch owner {
        case .starred: starredPath.append(route)
        case .shelf: shelfPath.append(route)
        case .library: libraryPath.append(route)
        }
    }

    /// Its mirror (round 2 batch 4): a screen whose subject just went pops
    /// off the OWNING stack, by the same rule — never the visible tab's.
    /// Guarded, because a pop of an empty path traps.
    private func pop(in owner: MobileTab) {
        switch owner {
        case .starred: if !starredPath.isEmpty { starredPath.removeLast() }
        case .shelf: if !shelfPath.isEmpty { shelfPath.removeLast() }
        case .library: if !libraryPath.isEmpty { libraryPath.removeLast() }
        }
    }

    /// `pop(in:)` for one route: it leaves only while it is the owning
    /// stack's top, so a second report of the same going pops nothing, and a
    /// report from a screen under another never pops the one above it.
    private func leave(_ route: MobileRoute, in owner: MobileTab) {
        switch owner {
        case .starred: if starredPath.last == route { starredPath.removeLast() }
        case .shelf: if shelfPath.last == route { shelfPath.removeLast() }
        case .library: if libraryPath.last == route { libraryPath.removeLast() }
        }
    }

    /// **The bottom bar** (VM-52, her LK-5 — "Words on a chip"): Starred ·
    /// Bookcase · Library, the current one on a chip, 56 pt targets — the
    /// face is `MobileTabBar`. **Drawn ONCE, here, over the band's foot**
    /// (VM-253 — `body`'s overlay), wherever the visible stack's top screen is a
    /// root or a pushed list (`barOnScreen`); each of those pages only keeps
    /// its place (`barSpace`). A note pushed over a list has none ("Roots and
    /// lists, not notes").
    ///
    /// **It IS the band's index** (batch 10): its doors are in
    /// `MobileShellBand.pages` order, so what the bar shows and what a swipe
    /// traverses are one arrangement — and a page reachable only by a gesture
    /// would be a page a VoiceOver user cannot reach at all.
    private var tabBar: some View {
        MobileTabBar(current: tab, tokens: tokens, select: { tabSelected($0) })
            // VM-61: the message line sits above the bar's doors — measured on
            // the bar itself (re-attached here at the VM-55 re-land: VM-55's
            // measurement rode the old `tabBar` body, which `MobileTabBar`
            // replaced).
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { tabBarHeight = $0 }
    }

    /// **The bar's place at a page's foot** (VM-253): each root and pushed list
    /// keeps it (`MobileTabBarSpace` — the bar itself, never drawn, heard or
    /// touched), so its layout is what it was when it drew its own copy and the
    /// one bar above covers exactly that place.
    private var barSpace: some View {
        MobileTabBarSpace(current: tab, tokens: tokens)
    }

    /// **The Versions listing's place** — the bar's place, counted while it
    /// shows (it leaves when a moment's reader replaces the listing, and with the
    /// screen), so `barOnScreen` knows the listing stands over the bar.
    private func versionsListingSpace(_ owner: MobileTab) -> some View {
        barSpace
            .onAppear { versionsListingsShowing[owner, default: 0] += 1 }
            .onDisappear { versionsListingsShowing[owner, default: 0] -= 1 }
    }

    /// **A TAB TAP RETURNS TO THAT ROOT** (VM-52 — the ticket's "changing
    /// room means backing out first", answered). The page change itself is
    /// `selectPage`, the ONE road a swipe also takes (the liveness handoff,
    /// A5-8's leaving-files-it rule and the settle all live there).
    ///
    /// · The CURRENT tab, from a pushed list: back to its root (the system's
    ///   own tab grammar).
    /// · Another tab: the page changes, and the stack being left returns to
    ///   ITS root — since VM-256 inside `selectPage`, so every road does it,
    ///   not only this one. A hidden stack always stands at its root
    ///   (PROVISIONAL P-47-19, made the law of every road by R-260-5) — the
    ///   band never reveals a pushed screen, a page change always lands on a
    ///   root, and nothing she left open in another room keeps a note mounted
    ///   behind the one on screen. (A note BELOW a list — Versions pushed over
    ///   its note — closes exactly as Back would close it, its leaving road and
    ///   savepoint included.)
    private func tabSelected(_ target: MobileTab) {
        guard target != tab else {
            popToRoot(tab, animated: true)
            return
        }
        selectPage(target)
    }

    /// One stack back to its root — the OWNING stack's path, by the S3 rule.
    /// Unanimated when the page is leaving (the slide is the motion).
    private func popToRoot(_ owner: MobileTab, animated: Bool) {
        var transaction = Transaction()
        transaction.disablesAnimations = !animated
        withTransaction(transaction) {
            switch owner {
            case .starred: if !starredPath.isEmpty { starredPath = [] }
            case .shelf: if !shelfPath.isEmpty { shelfPath = [] }
            case .library: if !libraryPath.isEmpty { libraryPath = [] }
            }
        }
    }
}

extension EnvironmentValues {
    /// **Whether the page a view is on is the band's current page** (VM-47,
    /// the walk's W-C2). The shell sets it per page; outside a shell every view
    /// is on screen (true). A field reads it so a page she is not on never
    /// holds the keyboard (`MobileLibraryView`'s search).
    @Entry var mobilePageShowing: Bool = true
}
