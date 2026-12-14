# VX-1324 UNIT 1, SESSION 1b — the phone's fixed waits, converted from session 1a's trace (VX-1266; A-1324-32)

**NOT DONE (first line, kept current):** RULED (A-1324-33). C1 (the vocabulary and the harness entries) and C2 (the pins and the probe's kept text) are WRITTEN, NOT COMPILED — nothing has been built or run, no pin has been seen red or green; none of the eight suites is converted (session 1c's, FOR SESSION 1c below); no window has run; every seconds figure is a prediction. The eight suites were read at their settle sites for this proposal (the tray and block-selection suites, `MobileScreenEdgeGroundsTests` and `MobileNoteTopRowTests` whole; the tab-bar, filter, Trash and Versions suites at every settle and act with their context) — each is read whole again before its conversion (piece B).

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 1 BRIEF, SESSION 1b; its BINDING PRINCIPLES (S-1…S-6, VX-1260's H-1…H-5), A-1324-5, -6, -29, -31, -32, the review foci and the ENVIRONMENT TRAPS bind. Session 1a's record (`notes/plans/vx-1324/unit-1-phone-waits.md`) is the input and is not edited. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window or a build owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none. **The QUIET** (`App/Variorum/DerivedData/vx1324-QUIET`) was on through this turn; nothing was built or run.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; session 1a's record whole; `vx-1261/unit-4-phone.md` whole; `vx-1261/unit-3-slow-classes.md` L2 whole; VX-1260's H-1…H-5; `HostedEventWait.swift`, `LibraryCatalogEventWait.swift`; 5b's ROW A AS BUILT, WINDOW (UNTIMED) READ, THE RULING ON VX-349's READ; the phone harness whole — `MobileSurfaceDriver.swift`, `MobileRenderedPixels.swift`, `MobileEditorTestSupport.swift`; `MobileStoreMoments.swift` and unit 2's PIECE 1–4; the predicate waits the target has) | DONE — the rig in `MobileFilterRowGeometryTests.swift` read only at its mount (`withHostedRow`; its suite is not one of the eight). The product files read, READ ONLY, as far as each event: `MobileNoteTray.swift`, `MobileBlockList.swift`, `MobileWriteView.swift`, `MobileMembership.swift` / `MobileNoteTags.swift` (the chips), `MobileVersions.swift`, `MobileTrashModel.swift` / `MobileTrashView.swift`, `MobileArchiveModel.swift`, `MobileShelfViewModel.swift`, `MobileLibraryViewModel.swift` / `MobileLibraryView.swift`, `MobileShellRouter.swift`, `MobileEditorViewModel.swift` (`arrive`), `AppTiming.swift` (the Library marks) |
| P | THE PROPOSAL (seven parts, below) | DONE (`bb2574013`) — RULED, A-1324-33 (six conditions) |
| B1 | C1 — `MobileSurfaceWaits.swift` (new) and the two harness entries (`MobileSurfaceDriver.swift`, `MobileRenderedPixels.swift`: `mount:`, the guard, the summary line, the animation knob) | WRITTEN, NOT COMPILED (`83bc7eeab`) — C1, AS WRITTEN, below |
| B2 | C2 — `MobileSurfaceWaitsTests.swift` (new; pins (a)–(f) and `whether`) and `probes/u1b-waits-probe.swift.txt` (the broken variants) | WRITTEN, NOT COMPILED (this commit) — C2, AS WRITTEN, below — **SEAM** |
| B3 | The eight suites | NOT-STARTED — session 1c's: FOR SESSION 1c, below |
| C | Nothing pins less (the audit, held back, never comes) | NOT-STARTED |
| D | Measured (alternating on one set, three a side) | NOT-STARTED |

## FENCE CHECK (A-1324-4)

At this turn's start (`git fetch origin`; remote branches newer than `origin/main` at `41356184a`: `vx-1232-lanes-tags-polish-2` `dd7a465e0`, `vx-1323-tag-delete` `73080e67d`, `vx-1170-takes-compare-follow-ups` `daae1d11f`, `vx-1232-comment-pass` `06df7b617`; plus the brief's `vm-271-phone-editor-design` `b6e979eae`): `git diff --name-only origin/main...origin/<branch> -- App/Variorum/VariorumMobileTests` names one file, on the tag-delete build — `MobileTagDeleteDoorTests.swift` — which this unit does not touch. None of the three harness files or the eight suites' files is changed on any open branch. **YIELDED: none.** Re-run before the first edit of each file and before the final commit (piece B).

## WHERE THE CODE AT THE TIP DIFFERS FROM SESSION 1a's TRACE (TRACED; named by site)

**The code itself has not moved:** `git diff 37bce4a67 HEAD` over the three harness files and the eight suites' files is empty, so every line number of 1a's trace holds; the only phone-reachable product file changed since is `Shared/SampleLibrary/SampleLibrarySeeder.swift` (the tag fold), and none of the eight suites seeds the sample library (grep: no `SampleLibrary`, `seedSample` or `Welcome` in them). What differs is what the code says about 1a's events:

1. **A write the value does not change is not seen (1a's working note "a write is seen even when the value is equal" does not hold on this toolchain).** The `@Observable` macro in the toolchain's plugin (`libObservationMacros.dylib`, Xcode 27.1) guards every generated setter with `shouldNotifyObservers(old, new)` — `lhs != rhs` for an `Equatable` member, `lhs !== rhs` for an object, `true` otherwise — and skips `withMutation` when it answers false (TRACED: the plugin's own template strings). So `withObservationTracking` armed before an act fires only on a CHANGED value. Every listing these suites read (`rows`, `versions`, `archived`, `all`, …) is an `Equatable` array: an empty first delivery onto an empty model, or a re-read that answers what is drawn, notifies nothing. The proposal uses a write-seen event only where the write changes the value, and pins the fact both ways (part 1). Sites this moves to FIXED: `MobileBlockSelectionTests` L720 (the refused delete's re-read), `MobileVersionsTests` L441 and L615 and `MobileTabBarTests` L327 (empty Versions rooms).
2. **`MobileNoteTopRowTests` L353 HAS a readable positive event**, which 1a marked "not traced to a readable signal yet": the # door wears `.isSelected` exactly while the strip is open (`MobileWriteView.swift`, `tagsDoor`: `.accessibilityAddTraits(tagsOpen ? .isSelected : [])`). The strip leaves under a SwiftUI opacity transition (`withAnimation(.easeOut(duration: MobileNoteTopDoors.flipSeconds))`, 0.2 s; `.transition(.opacity)`), so the absence read must also follow that transition. A-1324-32 (3) rules the four sites fixed; this one is convertible (`.drawn`, part 2) if the architect says so — FOR THE ORCHESTRATOR 2.
3. **`MobileNoteTopRowTests` L428 splits in two.** The book door's accessibility value carries the membership chip's answer (`.accessibilityValue(MobileMembershipModel.labelText(bookNames:))`), so the HELD note's arm has a readable landing; the LOOSE note's answer (no book) equals the chip's initial empty state — nothing changes, nothing is seen. One source line serves both arms; it stays fixed as ruled.
4. **The Library's filter doors (`MobileFilterTests`): which switches re-ask.** `MobileLibraryViewModel.hold(onScreen:)` keys the view's `.task(id:)` on the SHOWN listing's question, and `.all` and `.notes` ask the same one — so all ↔ notes does not restart the hold (L369 is A-STATE, not A-RESTART). Books or scraps → notes or all does restart it, and the re-asked first page answers the rows already drawn: `landedWing` is already set, `place` writes `all` only when it changed, `AppTiming.libraryDelivered` counts only a changed or first delivery — no test-side event for that landing (L97, L120 FIXED; FOR THE ORCHESTRATOR 4 offers the line).
5. **The shelf model counts its deliveries** (`MobileShelfViewModel.observationTicks`, `@ObservationIgnored`, pollable from a test): a readable first-delivery event for the Library's books listing even when it is empty (`MobileFilterTests` L250, `anEmptyBooksListingSpeaks`), which 1a did not name.
6. **Versions' empty line is drawn before the room's read as after it** (`MobileVersions.swift` body: `if model.versions.isEmpty { line(noVersions) }`; `load()` is a one-shot read with no flag) — the empty-room sites have no landing to wait on (item 1).
7. **The shell's pixels do not wait on the library theme.** The phone's look (voice, palette, ground) is the device's own and lies over the library's (`MobileShellRouter`'s doc, VM-247; `tokens(dark:)`), so the room `MobileScreenEdgeGroundsTests` reads is the same before and after the theme store lands (TRACED from the router; the audit shows it — PENDING).
8. **The LOOP sites already fail by name, mostly.** `#expect(await eventually { … }, "…")` (`MobileScreenEdgeGroundsTests` L128, `MobileTabBarTests` L426) and `#expect(await settleUntil(…) { model.isSealed }, "…")` (`MobileNoteTopRowTests` L397) are expectations: they return at their event and fail by their own message. Only the bare loops are silent at their bound (`MobileNoteTopRowTests` L118–121, `MobileTabBarTests` L337–339), and each is followed at once by an expectation or `#require` naming the same event. None changes (part 5).
9. **The Trash's restart event is two changes** (`MobileTrashModel.startTrash` lowers `trashListingLoaded` as its first act, true → false, and raises it with the first value), both of which notify — 1a's mechanism, confirmed under item 1.
10. **Write's arrival has no done-flag** (`MobileEditorViewModel.arrive` — `loadLive`, the place, the focus; `arrivalCount` is counted earlier, in `takeAutosaveHold`). For a model loaded before the mount (`makeEditor` + `loadOnce`) the arrival's live reads answer what `loadOnce` holds (equal) and move nothing on screen; Write's mount event is therefore its masthead and the editor's text on screen (part 2), and the audit shows nothing moves after it.

## THE PROPOSAL

### 1. The wait vocabulary (one new file, `App/Variorum/VariorumMobileTests/MobileSurfaceWaits.swift`, and two small edits to the harness entries)

**One verb, the one `StoreMoment` uses: `until`.** `StoreMoment.until` (unit 2) waits for an event on the bare main actor; the surface's `until` waits for an event on a mounted surface, turning it. Same verb, same bound, same failure words, different subject — never two names for one thing. `StoreMoment.behindTheStore` and `behindTheMainActor` are reused as they are, never re-made.

```swift
/// What must hold across one more turn once the event holds.
enum SurfaceSettle {
    case tree   // the visible accessibility tree — every element's label, value, traits and frame, in order —
                // and the presented chain (each controller's class, isBeingPresented, isBeingDismissed)
    case drawn  // .tree, plus every layer of the window: its model frame, opacity and hidden flag
                // (the sublayers of a text input left out: its caret blinks on a timer of its own)
}

enum SurfaceMount { case turns, bodyWaits }   // the mount: today's 20 turns, or "the body's first act is a wait"

extension HostedSurface /* and SceneHostedSurface, through one internal protocol */ {
    /// Turns until `landed` holds, then until the surface holds across one more turn with no
    /// finite animation in flight; fails BY NAME at the call site when the bound expires.
    func until(
        _ event: String, old turns: Int, settle: SurfaceSettle = .tree,
        through store: AppDatabase? = nil, holding value: (() -> AnyHashable)? = nil,
        sourceLocation: SourceLocation = #_sourceLocation, _ landed: () -> Bool
    ) async throws

    /// A road with a fallback after it: returns true as soon as the event holds and the surface
    /// held; otherwise spends exactly its old turns and returns false. Never fails.
    func whether(_ event: String, old turns: Int, settle: SurfaceSettle = .tree,
                 _ landed: () -> Bool) async -> Bool

    /// A settle no event needs (a duplicate, or an effect the next line reads synchronously):
    /// nothing in an ordinary run; its old turns under the switch.
    func noWait(old turns: Int, _ reason: String) async

    /// Armed BEFORE an act: seen once a property `read` touches CHANGES (an equal write is not
    /// seen — the toolchain's @Observable skips it; pinned both ways).
    func expectChange(_ read: @escaping () -> Void) -> SurfaceChange
}
```

- **One turn is the harness's own turn, unchanged** (`settle(1)`'s body: the 20-ms sleep, the yield, the forced layout pass — `HostedSurface` on the host and the presented view, `SceneHostedSurface` on the window and the host). The layout pass stays load-bearing (a `LazyVStack` materializes no rows without it).
- **The wait:** check the event after each turn; once it holds AND no FINITE Core Animation animation is in flight anywhere in the window's layer tree (duration and repeat both finite — a caret's or a spinner's infinite repeat is not one) AND the settle's read (and `holding`'s value, where a site names one — a model value fed by geometry, e.g. the message line's `chromeInset`) equals the read a turn before, also taken after the event held — return. Minimum two turns. The test's reads after a wait follow its last layout pass with no await between.
- **The bound** is `StoreMoment.bound` (10 s, wall clock), the one bound on the phone.
- **Its expiry fails by name at the wait, apart from the claim:** `try #require(false, "WAIT EXPIRED — ‹event›: not seen within 10 s — the event held: yes/no; finite animations in flight: N (‹keys›); presented: ‹chain›; last read: ‹…›", sourceLocation: <the call site>)` — one issue, the test ends there (every later act would wait on the same missing event), and the claim's own line never runs.
- **The mount** (part 3): `withHostedSurface(_:size:mount:sourceLocation:_:)` and `withSceneSurface(_:dark:additionalInsets:mount:_:)` gain `mount: SurfaceMount = .turns`; every caller that does not pass it is byte-unchanged.
- **One line a mounted test** at its teardown: `[phone waits] ‹file:line of the mount› · N waits · S s · turns median M max X · slowest ‹event› S s` (with the audit's counts under the audit knob) — the window's per-test reading.
- **Its own pins** (a new suite, `MobileSurfaceWaitsTests`, over throwaway views, no store but where a pin needs one): (a) a synchronous flip — the wait returns within three turns; (b) a flip a Task makes 300 ms after the act — the wait returns after it (≥ 300 ms), green; (c) an event that never comes — the wait fails by name within the bound, run inside `withKnownIssue` matching the wait's own words, so the pin is green exactly when it failed there and nowhere else; (d) transitions: a UIKit sheet presented animated (returns only after `isBeingPresented` is false and its animations ended), a UIKit push, a SwiftUI `.opacity` transition of 1.0 s linear under `.drawn` (returns ≥ 1.0 s after the act), a SwiftUI spring move under `.tree` (frames); (e) `expectChange` seen on a changed write and NOT on an equal write (the toolchain fact, item 1 above, held by a test rather than a comment); (f) a `.bodyWaits` body that reads before its first wait records the guard's named issue (`withKnownIssue`). Each is shown red by construction on a probe variant (part 4's arms): the wait without its quiet check returns before the sheet, the push and the 1-s fade have ended; the wait without its event check returns over nothing; the guard removed lets the early read pass. **Whether SwiftUI's in-process opacity transition shows in the model layer's opacity is a READING** — pin (d)'s fade arm shows it; if it does not, `.drawn` cannot see that transition and the two sites that read after one (`MobileNoteTopRowTests` L331, L358 — and L353 if converted) keep the product's own declared duration (`MobileNoteTopDoors.flipSeconds`) as a floor in front of their wait, said beside each.

### 2. The events' signals, each sound by construction

| Signal | Read how | Why it cannot read early |
|---|---|---|
| **A model fact** | a property the act's own road sets as its last step (`tray.loaded`, `tray.status`, `list.isSelecting`, `model.receipt`, `model.trashListingLoaded`, `library.booklessLoaded`, `library.landedWing[.notes]`, `editor.statusMessage`, `model.reading` + `readingBlocks`), read on the main actor after a turn | the road writes it after its store work and on the main actor; a read that sees it sees everything before it on that road |
| **A count the model keeps** | `MobileShelfViewModel.observationTicks` (incremented per delivery, before the rows are adopted in the same main-actor stretch) | a delivery is counted only once it reached the model; an empty first delivery is counted too |
| **A change seen** (`expectChange`, armed before the act) | `withObservationTracking` over the property; seen on a changed write (the toolchain skips equal ones — §WHERE item 1, pin (e)) | the observation registrar calls it at the write itself; used only where the act's road writes a CHANGED value (`library.all` re-sorted; `model.versions` after a verb; `trashListingLoaded`'s fall at a restart) |
| **A presentation up or down** | `host.presentedViewController` (an alert excluded) present with `isBeingPresented == false` and its tree holding the label the next line acts on / `presentedViewController == nil`; an alert: `presentedAlert != nil` (title, message and actions exist at presentation) | UIKit flips `isBeingPresented` and drops the controller at the transition's completion, which runs only after its animation ended |
| **No finite animation in flight** | no layer in the window carries an animation whose duration and repeat count are finite | a UIKit sheet, push, popover and the alert's own come and go are Core Animation animations on this window's layers; the caret's blink and a spinner repeat forever and are not counted (A-1324-29's lesson: no product clock in the read) |
| **The surface held across one more turn** (after a positive event, never instead of one) | `.tree`'s or `.drawn`'s read equal across one more forced pass | a second-order update (a lazy row materialized, a `GeometryReader`'s second pass, SwiftUI's in-process animation moving a frame or an opacity) shows as a changed read and earns another turn; for `.drawn`, a frame or pixel read follows a held layer tree |
| **The store behind the main actor** | `StoreMoment.behindTheStore(db)` then `behindTheMainActor()` (unit 2's facts 2 and 3) | orders a ONE-SHOT store road's continuation before the test; never an observation's delivery (unit 2's fact 1) — no site here needs it once item 1's sites stay fixed; named so the reviewer sees it was weighed |

**"The surface went quiet" is never the event by itself after an act whose effect arrives from another queue** (A-1324-6): every STORE-class wait names the road's own landing (a model fact, a count, a change seen) as its event, and quiet only follows it. **A PRESENCE read waits for that thing** (1a's class: the thing must exist; its absence fails at the wait, by name). **An ABSENCE read waits for a named positive event first**, listed per site in part 5.

### 3. The mount

- **Where a call site names its view's load** (every mount of the eight suites but the four in the next bullet), it passes `mount: .bodyWaits`: the harness does no turns, and the body's first act — already, at every such site, its first settle (1a's K1) — becomes `try await surface.until("‹the view›'s first read", old: <the old K1 N>, through: db) { <that view's own load landed> && <the label the next line reads> }`. The 20 turns and the K1 settle become ONE wait for the view's own load. **Sound for a body that reads loaded rows straight after the mount** because the event IS the load (a model fact, a count, or a change), never the first frame.
- **The guard, by construction:** a `.bodyWaits` surface records whether a wait has run; any read before the first one (`visibleElements`, `element(labeled:)`, `activate`, `presentedAlert`, `onScreen`, `elements`) records one issue by name — "read before the mount's wait: `.bodyWaits` promises the body waits for its view's load first" — so a body that forgot its wait fails where it read. Teardown's tree check is exempt.
- **Every unconverted call site keeps the 20 turns** (`.turns`, the default — byte-unchanged): no generic signal for "the view's `.task` reads have landed" exists (1a's fact 2, still true), so a mount that names no load cannot do better than today's turns. That covers every caller outside the eight suites, `MobileFilterRowGeometryTests.withHostedRow` (its suite is not one of the eight; its twenty 20-ms sleeps stay), and four mounts inside them: `MobileTrashTests.anEmptyAccessibilityTreeIsDiagnosedRatherThanReadAsAnAbsentDoor` (over `EmptyView` — it exists to see an empty tree reported, so it must wait for nothing), `MobileVersionsTests.anEmptyRoomInvitesTheFirstMoment` (L441 stays fixed), and `MobileNoteTopRowTests.theBookDoorIsGreyWhileTheNoteIsInNoBook`'s two scene mounts (L428 stays fixed). The two bare surfaces (`MobileNoteTopRowTests.mounted()`, `MobileTrashTests.theFirstPaintSaysNothingBeforeTheListingAnswers`) never had a harness mount; only their first settle converts.

### 4. The switch, the audit, the forcings — one home (`MobileSurfaceWaits.swift`), each read once from the environment, OFF in every ordinary run, passed by no gate, skill or scheme; each reaches the test host only as `TEST_RUNNER_<NAME>=…` in front of an explicit `xcodebuild` (the prefix is removed in the host)

| Knob | What it does | What it is for |
|---|---|---|
| `VARIORUM_PHONE_FIXED_SETTLE=1` | **the switch:** every `until`, `whether` and `noWait` runs `settle(old)` exactly — the same N, the same turn — and every `.bodyWaits` mount runs its 20 turns | before and after on ONE product set (S-2; the Mac's row A precedent) |
| `VARIORUM_PHONE_WAIT_AUDIT=1` | after each wait returns, keep turning for the site's old N and record an issue by name at the first turn whose read (the wait's own settle read, `.tree` or `.drawn`, and `holding`'s value) differs from the one it returned on: "‹event›: MOVED after the wait returned — ‹returned› → ‹moved›" | "nothing pins less", shown (piece C (a)); the evidence is 0 moved, and any move is TRACED before it is called early (A-1324-29) |
| `VARIORUM_PHONE_WAIT_STORE_HOLD=<ms>\|never` | at the start of every wait that names `through: db`, BEFORE its first await, one job is enqueued on that store's writer that blocks it `<ms>` (late) or the bound plus two seconds (never) | an act's store work is held back by construction: GRDB enqueues on its writer's serial queue in call order, and the act's own task (spawned by the activation, or the view's `.task` started at the mount) has not run yet — it runs at the wait's first await — so every store job it enqueues queues behind the held one. LATE: green, later (each held wait ≥ `<ms>`); NEVER: each test's first STORE wait fails by name |
| `VARIORUM_PHONE_WAIT_ANIMATION_SPEED=<s>` | every mounted window's root layer `speed = <s>` (0.2 late; 0 never) | a UIKit transition held back by construction: it runs in this window's Core Animation time, and its completion (the presentation's `isBeingPresented`, the push's end) comes only at its animation's end. LATE: green, later; NEVER: the first wait on a transition fails by name. SwiftUI's in-process animations are not slowed (READING), so this knob forces the PRESENCE, ABSENCE and GEOMETRY classes through UIKit's transitions only |

**The two forcings per class (piece C (b), (c)):** STORE — `MobileNoteTrayTests` (K1 and A-TASK sites) and `MobileTrashTests` (A-RESTART, A-CONFIRM); PRESENCE — a sheet (`MobileNoteTrayTests` L839, `MobileVersionsTests` L54); ABSENCE — a dismissal (`MobileTabBarTests` L427); GEOMETRY/PIXELS — a push before a render (`MobileScreenEdgeGroundsTests` L212). Each held-back leg is green, later; each never-comes leg fails by name at the wait, at the expected count of issues, and nowhere at a claim.

### 5. The per-site table — all eight suites (1a's rows, each checked against the code at the tip; the wait proposed)

**The codes** (each is `try await surface.until("‹event›", old: N, …) { ‹predicate› }` with N the site's old turns, unless marked): **K1[p]** — the view's first read, `through: db`, its mount `.bodyWaits` · **K1w[d]** — Write's mount: the door `d` the next line drives on screen and the editor's text in its text view (`model.textView?.textStorage.length ?? 0 > 0`; §WHERE item 10), `.tree` · **ST[p]** — a synchronous flip: its fact and the label it brings · **LAND[p]** — the act's own landing, `through: db` · **SHEET[l]** — presented (not an alert), not being presented, its tree holds `l` · **POP→SHEET[l]** — the popover gone and the chosen sheet presented with `l` · **GONE** — `presentedViewController == nil` · **ALERT** — `presentedAlert != nil` · **PUSH[l]**, **TAB[d,l]** — the screen's label `l` / the bar door `d` `.selected`, `settle: .drawn` · **SCROLL[p]** — the offset applied, `.drawn` · **NOWAIT(why)** — `surface.noWait(old: N, why)` · **FIXED** — `settle(N)` unchanged (the fixed list below) · **LOOP** — unchanged. "✓" = 1a's row matches the code; "≠" = a difference named above. A label in a predicate is a PRESENCE the next line reads, or the positive premise named for an ABSENCE after it.

**`MobileNoteTrayTests`** (54 sites; 21 mounts → `.bodyWaits`):

| Site | 1a | ✓/≠ | Proposed |
|---|---|---|---|
| L143 · L155 | K1 · A-TASK | ✓ | K1[`tray.loaded` ∧ "Put back archived block"] · LAND[`tray.status != nil`] |
| L180 · L191 | K1 · A-TASK | ✓ | K1[`tray.loaded` ∧ a "days left" label] (the premise before two absences) · LAND[`tray.status != nil`] |
| L210 · L222 | K1 · A-STATE | ✓ | K1[`tray.loaded` ∧ `trayTakesDisclosure(1)`] · ST[the take's Put back present] (`takesShown` is the section's `@State`; its label is the event) |
| L247 · L249 · L253 · L266 · L268 · L271 | K1 · ST · TASK · K1 · ST · TASK | ✓ | K1[loaded ∧ disclosure] · ST[Put back take] · LAND[`tray.status != nil`] · K1[`second.loaded` ∧ disclosure] · ST[Put back take] · LAND[`second.status != nil`] |
| L300 · L302 · L307 · L320 · L326 · L330 | K1 · ST · ALERT · CONFIRM · DUP · ALERT | ✓ | K1[loaded ∧ `trayTakesDisclosure(2)`] · ST[Delete Now take] · ALERT · LAND[`tray.status != nil` ∧ `tray.takes.count == 1`] (the re-delivery: the next act drives a row of the listing, two rows share one label) · NOWAIT("L320's wait covered it") · ALERT |
| L361 · L364 · L367 · L371 · L382 | K1 · ST+K1 · ST · ALERT · CONFIRM | ✓ | K1[`!list.rows.isEmpty` ∧ the Leaving segment word] · ST+K1[`tray.loaded` ∧ disclosure], `through: db` (the segment mounts the tray section, whose `.task` reads) · ST[Delete Now take] · ALERT · LAND[`tray.status != nil`] |
| L404 · L421 | K1 · K1 (absences) | ✓ | K1[`!tray.archived.isEmpty` ∧ its Put back] · K1[`!list.rows.isEmpty` ∧ a row's handle] |
| L469 · L484 · L493 | K1 · K1 · TASK | ✓ | K1[`tray.loaded` ∧ the Leaving explainer] · K1[`after.loaded` ∧ "Put back preserved original"] · LAND[`after.status != nil`] |
| L556 · L579 | K1 · K1 | ✓ | K1[`rendered.loaded`] · K1[`tray.loaded`] (the claims count markers; the event is the load, then the tree held) |
| L606 · L615 | K1 · K1 | ✓ (L615 is a SECOND mount of an already-loaded model: its new observation's first value equals what the model holds and moves nothing) | K1[`tray.loaded` ∧ archived-forever] · K1[`tray.loaded` ∧ the Leaving explainer] |
| L632 · L638 | K1 · K1 | ✓ (L638 a second mount, as L615) | K1[`tray.loaded` ∧ `trayNothingArchived(.post)`] · K1[`trayNothingLeaving(.post)`] |
| L700 · L719 · L725 | K1 · ST+K1 · ST | ✓ | K1[`!list.rows.isEmpty` ∧ the three segment words] · ST+K1[`tray.loaded` ∧ archived-forever], `through: db` · ST[the "-day clock" explainer] |
| L742 | K1 (absence) | ✓ | K1[`!list.rows.isEmpty` ∧ a row's handle] |
| L771 · L774 · L777 · L781 | K1w · POPOVER · POP→SHEET · ST+K1 | ✓ | K1w["Blocks, Lenses and More Info"] · SHEET["Blocks" row] · POP→SHEET[the Archived segment word], `through: db` · ST+K1[archived-forever], `through: db` |
| L827 · L837 · L839 | K1w · POPOVER · POP→SHEET | ✓ | K1w[the stack door] · SHEET["Lenses" row] · POP→SHEET[the lens's own row], `through: db` |
| L842 | TASK, UNNAMED | ✓ | **FIXED** (A-1324-32 (3); the lens choice lands in the screen's own `@State` model) |
| L844 · L848 · L856 · L859 · L862 · L866 | DONE · POPOVER · POP→SHEET · ST+K1 · ST · TASK | ✓ | GONE · SHEET[`lensFallbackChipLabel`] · POP→SHEET[the Leaving segment word] · ST+K1[disclosure], `through: db` · ST[Put back take] · LAND[`trayNothingLeaving(.post)` on screen] (the row's leaving is the positive event; the claim is the heal) |
| L868 | DONE, the heal = the claim | ✓ | **FIXED** (A-1324-32 (3)) |
| L873 | POPOVER | ✓ | SHEET["Lenses" row] (PRESENCE; the fallback label and "Lenses" are the one row's two faces) |

**`MobileBlockSelectionTests`** (`MobileBlockListTests.swift`; 41 sites; 10 mounts → `.bodyWaits`; the file's two `settle { }` polls in `MobileBlockListTests` are LOOP, untouched):

| Site | 1a | ✓/≠ | Proposed |
|---|---|---|---|
| L318 · L322 · L326 · L328 · L335 · L345 | K1 · ST · ST · ST · ALERT · CONFIRM | ✓ | K1[`list.rows.count == 4` ∧ Select] · ST[`list.isSelecting` ∧ the picking exit] · ST[`list.selection.count == 1`] · ST[`selection.count == 2` ∧ "Delete 2 Blocks…"] · ALERT · LAND[`!list.isSelecting`] (`deletePicked`'s last line, after the act and the re-read) |
| L425 | K1 (absences) | ✓ | K1[`rows.count == 4` ∧ Select] |
| L452 · L454 · L456 · L458 | K1 · ST · ST · ST (absence) | ✓ | K1 · ST[`isSelecting`] · ST[`selection.count == 1`] · ST[`selection.count == 2` ∧ the delete verb] |
| L492 · L494 · L496 · L509 | K1 · ST · ST · ST | ✓ (L509: the Done door's exit is synchronous in the activation; the next lines read the model) | K1 · ST · ST[`selection.count == 1`] · NOWAIT("exitSelection ran inside the activation") |
| L544 · L546 (×2 voices) · L591 · L593 (×2) | K1 · ST | ✓ | K1 · ST[`isSelecting` ∧ the picking exit] |
| L629 · L631 · L639 · L647 | K1 · ST · after an awaited refresh · SYNC | ✓ | K1 · ST[`isSelecting`] · ST[`list.rows.isEmpty` ∧ the picking exit] · NOWAIT("the exit is synchronous; the line reads the model") |
| L682 · L684 · L686 · L689 · L693 | K1 · ST · ST · ALERT · CONFIRM | ✓ | K1 · ST · ST[`selection.count == 1` ∧ the delete verb] · ALERT · LAND[`!landedList.isSelecting`] |
| L710 · L712 · L714 · L716 | K1 · ST · ST · ALERT | ✓ | K1 · ST · ST · ALERT |
| L720 | CONFIRM, refused (a write to `rows` seen) | **≠** (§WHERE item 1: the re-read answers equal rows; nothing is seen) | **FIXED** (the refused road changes nothing by design and no test-side signal marks its end; the line is FOR THE ORCHESTRATOR 4 (c)) |
| L754 · L759 · L761 | K1w · POPOVER · POP→SHEET | ✓ | K1w[the stack door] · SHEET["Blocks" row] · POP→SHEET[Select], `through: db` |
| L765 · L767 · L769 · L773 · L777 | ST · ST · ST · ALERT · CONFIRM | ✓ (the screen's block-list model is its own `@State`: the tree is the read) | ST[the picking exit] · ST["Beta here." wears `.isSelected`] · ST["Delta here." `.isSelected` ∧ "Delete 2 Blocks…"] · ALERT · LAND[Select back on screen] (after the real road, its re-read and the exit; the alert driven by `activateAlertAction` stays up, the sheet's tree is the read) |

**`MobileScreenEdgeGroundsTests`** (18 sites; 7 scene mounts → `.bodyWaits`, `settle: .drawn` before every render):

| Site | 1a | ✓/≠ | Proposed |
|---|---|---|---|
| L86 (×2) | K1 → P | ✓ (§WHERE item 7: the room does not wait on the theme) | K1["New Book" on screen], `.drawn` |
| L124 · L128 · L130 (×2) | K1 · LOOP · PUSH → P | ✓ (L128 is inside its `#expect`: §WHERE item 8) | K1[the Today door on screen] · LOOP · PUSH[Write's stack door on screen ∧ `registeredPostIDs` non-empty] |
| L163 | K1 → P | ✓ | K1["New Book" on screen], `.drawn` |
| L205 · L208 · L212 · L245 (×2) | K1 · TAB · PUSH · TAB → P | ✓ | K1[the bar's Library door] · TAB[Library, the Trash door] · PUSH[the Trash's empty line] (the line itself waits for the listing — `MobileTrashView.emptyStateLine`) · TAB[Library, "All" on screen] (the `#require` after it holds the Trash's line gone) |
| L274 · L412 · L424/L431/L435/L441 · L447 · L280 (×2) | K1 · PUSH · the road · laid out · SCROLL → P | ✓ (the road loop tries one road after another: a road that does nothing must not fail) | K1[the long book's row on screen] · PUSH[a Read door on screen] · `whether("the Read page arrived", old: 50, settle: .drawn) { arrived() }` at each of the four (returns at arrival; a road that does nothing spends its old 50 turns, exactly as now; the loop's own `arrived()` checks and its final `#require` are unchanged) · `until("the Read page laid out", old: 30, settle: .drawn) { arrived() }` · SCROLL[`scroll.contentOffset.y != rest`] |
| L317 (×2) · L355 (×2) | K1 + the road → P | ✓ | as L274 and the road |

**`MobileNoteTopRowTests`** (17 sites; `mounted()` on a bare surface; one scene test):

| Site | 1a | ✓/≠ | Proposed |
|---|---|---|---|
| L118–121 · L122 | LOOP · K1 | ✓ | LOOP · `until("Write's top up", old: 30, settle: .drawn) { "Rename Note" ∧ "Copy Note" }` |
| L156 · L172 (×2) | SCROLL · SCROLL | ✓ (the title's give-way animates, 0.2 s easeOut) | SCROLL[`tv.contentOffset.y == 300`] · SCROLL[`tv.contentOffset.y == 0`] |
| L247 · L259–269 · L273 (×2) | SCROLL · CLAIM · CLAIM | ✓ | SCROLL[the inset applied], `.drawn` · **CLAIM, unchanged** · **CLAIM, unchanged** (the time window is what the test pins) |
| L331 · L343 | ST · SCROLL | ✓ | `until("the tags strip open", old: 30, settle: .drawn) { the # door .isSelected ∧ "Add Tag" ∧ the # door's value ≠ "no tags" }` (the last term is the tags chip's own read landing — its value is `noteTags.chipLine ?? "no tags"` — the positive event before the claim that the strip shows "poems") · SCROLL |
| L353 | ST, close, unnamed | **≠** (§WHERE item 2: the # door's `.isSelected` is a signal) | **FIXED** as ruled; convertible (FOR THE ORCHESTRATOR 2) |
| L358 · L360 | ST · SHEET | ✓ | ST[# `.isSelected` ∧ "Add Tag"], `.drawn` · SHEET[the tags sheet presented] |
| L379 · L397 · L398 · L403 | SHEET · LOOP · ST · ALERT | ✓ (L397's loop is inside its `#expect`) | SHEET[the seal door ∧ "Entry Date" ∧ the first row], `.drawn` (frames read) · LOOP · ST[the unlock door] · ALERT |
| L428 (×2 mounts a case) | K1 → P, the membership read | **≠** in part (§WHERE item 3) | **FIXED** as ruled; both mounts stay `.turns` |

**`MobileTabBarTests`** (29 sites; 8 mounts — `theBarHasThreeCells…` mounts 12 times):

| Site | 1a | ✓/≠ | Proposed |
|---|---|---|---|
| L171 (×12) | static bar | ✓ | `.bodyWaits` + `until("the bar laid out", old: 12, settle: .drawn) { the three doors on screen }` |
| L211 · L215 | static · SYNC | ✓ | `.bodyWaits` + `until("the bar laid out", old: 10) { the three doors }` · NOWAIT("the closure records each tap inside the activation") |
| L234 | K1 | ✓ | K1[the three bar doors on screen], `.drawn` |
| L263 · L269 · L272 · L282 · L288 · L291 | K1 · TAB · PUSH · TAB · PUSH · TAB | ✓ | K1[the Library door] · TAB[Library, the Trash door] · PUSH[the Trash's line] · TAB[Library, "All"] · PUSH[the Trash's line] · TAB[Bookcase, "New Book"] (the positive premise before "the Trash is gone") |
| L314 · L317 · L325 · L327 · L334 · L337–339 | K1 · PUSH · SHEET · DONE→PUSH · TAB · LOOP | **≠** at L327 (§WHERE items 1 and 6: an empty Versions room) | K1[the Today door] · PUSH[`registeredPostIDs` non-empty ∧ Write's Note door] · SHEET[the Versions row] · **FIXED** · TAB[Library] · LOOP |
| L361 · L371 · L374 · L382 · L384 | K1 · TAB · PUSH · TAB · PUSH | ✓ | K1[the Bookcase door ∧ the line's probe found], `.drawn`, `holding: { line.chromeInset }` · TAB[Library] · PUSH[the Trash's line], `holding:` the inset · TAB[Bookcase] · PUSH[`registeredPostIDs` non-empty], `holding:` the inset (the claims read the line model's inset, which a measured geometry feeds) |
| L408 · L416 · L420 · L423 · L426 · L427 | K1 · PUSH · TAB · SHEET · LOOP · DONE+TAB | ✓ | K1[the book's row] · PUSH[the contents' New Chapter door] · TAB[Library, the wing door] · SHEET["Work"] · LOOP · `until("the list gone, the Bookcase landed", old: 40, settle: .drawn) { presentedViewController == nil ∧ Bookcase .selected ∧ the "Work" wing door }` |
| L463 · L468 · L472 | K1 · A-READ · ST | ✓ | K1[`!model.versions.isEmpty` ∧ the bar's Library door] · LAND[`model.reading != nil` ∧ `!model.readingBlocks.isEmpty` ∧ the back door] · ST[the bar's Library door] (`closeReader` is synchronous; PRESENCE) |

**`MobileFilterTests`** (30 sites; 12 mounts → `.bodyWaits`):

| Site | 1a | ✓/≠ | Proposed |
|---|---|---|---|
| L74 · L88 · L97 · L105 · L113 · L120 | K1 · ST · RESTART · RESTART · RESTART · RESTART | **≠** at L97, L120 (§WHERE item 4) | K1[`library.landedWing[.notes] != nil` ∧ `shelf.observationTicks >= 1` ∧ "Shelved note"] · ST[`library.filter == .books` ∧ a "Poems" row] · **FIXED** · `until("the bookless listing answered", old: 40, through: db) { library.booklessLoaded ∧ "Floating note" }` · `until("the scraps listing answered", old: 60, through: db) { !scraps.items.isEmpty }` · **FIXED** |
| L163 · L179 | K1 · SYNC | ✓ | K1[`shelf.observationTicks >= 1` ∧ the Aster row] · NOWAIT("onOpen is called inside the row's action") |
| L214 · L250 | K1 · K1 | ≠ at L250 (§WHERE item 5) | K1[`shelf.observationTicks >= 1` ∧ the Aster row] · K1[`shelf.observationTicks >= 1`] (the empty first delivery is counted; the no-books line is then the claim) |
| L279 · L282 · L287 | K1 · ST · RESTART | ≠ at L287 (books → notes re-asks equal rows; the claim reads only the Archived door — PRESENCE) | K1[`landedWing[.notes]` ∧ the Archived door] · ST[`filter == .books` ∧ the books listing drawn] · ST[`filter == .notes` ∧ the Archived door] |
| L334 · L363 · L369 | K1 · SYNC · RESTART | ≠ at L369 (all → notes asks the same question: no restart; A-STATE) | K1[`landedWing[.notes]` ∧ `observationTicks >= 1` ∧ the three rows] · NOWAIT("onOpen inside the action") · ST[`filter == .notes` ∧ "Older note"] |
| L468 · L487 · L491 · L496 | K1 · POPOVER · after a synchronous dismiss · RESTART | ✓ (the sort re-orders the listing: a CHANGED `all`) | K1[`landedWing[.notes]` ∧ the sort door] · `until("the sort menu up", old: 30) { presentedViewController != nil }` · GONE · `let resorted = surface.expectChange { _ = library.all }` before `setSort`, then `until("the listing re-sorted", old: 60, through: db) { resorted.seen }` |
| L533 · L537 (×4 in a loop) · L542 | K1 · ST/RESTART · RESTART | ≠ (the claims read only the sort door, which the filter decides; each door's own listing is the positive event) | K1[`landedWing[.notes]` ∧ the sort door] · `until("the \(door) listing drawn", old: 30, through: db) { library.filter == door ∧ <that door's own: "Poems" · "A note" · `booklessLoaded` · the filter flipped (no pool: the scraps listing is empty and drawn at once)> }` (a small local function picks the term; no expectation line changes) · ST[`filter == .all` ∧ the sort door] |
| L575 · L594 | K1 · ST | ✓ | K1[`!model.archived.isEmpty` ∧ "Set aside"] · ST[`model.filter == .notes` ∧ "Set aside"] |
| L632 · L642 | K1 · K1 | ✓ | K1[`landedWing[.notes]` ∧ the five filter words] · K1[`!archive.archived.isEmpty`] |
| L678 · L689 · L692 | K1 · TAB · ST | ✓ | K1[the Library door] · TAB[Library, the Books door] · ST[the Aster row] (the shell's own shelf model, already observing; PRESENCE) |

**`MobileTrashTests`** (30 sites; 19 mounts → `.bodyWaits` but one; one bare surface):

| Site | 1a | ✓/≠ | Proposed |
|---|---|---|---|
| L88 · L102 | K1 · K1 | ✓ | K1[`model.trashListingLoaded` ∧ a "30 days" label] · K1[`!archive.archived.isEmpty`] |
| L148 | K1 | ✓ | K1[both room doors] (the premise before the old name's absence) |
| L204 | K1 (bare surface) | ✓ | K1[`trashListingLoaded` ∧ the row] |
| L220 | K1 | ✓ | K1[`trashListingLoaded` ∧ the empty line] |
| L244 · L249 · L254 | K1 · RESTART · RESTART | ✓ (§WHERE item 9) | K1[`trashListingLoaded`] · `let fell = surface.expectChange { _ = model.trashListingLoaded }` before each tap, then `until("the book filter's listing answered", old: 40, through: db) { fell.seen ∧ model.trashListingLoaded }` · the same for "all" |
| L274 · L278 | K1 · TASK | ✓ | K1 · LAND[`model.receipt != nil`] |
| L318 | K1 | ✓ | K1[`trashListingLoaded` ∧ the version's row] |
| L425 · L428 | K1 · TASK | ✓ | K1[`!model.archived.isEmpty`] · LAND[`model.receipt != nil`] |
| L455 · L459 · L488 | K1 · ALERT · CONFIRM | ✓ | K1 · ALERT · LAND[`model.receipt != nil`] |
| L524 · L527 · L544 | K1 · ALERT (via `requestEmptyTrash`'s Task) · CONFIRM | ✓ | K1 · ALERT, `through: db` (the counts are read first) · LAND[`model.receipt != nil`] |
| L597 · L612 | K1 · K1 | ✓ | K1[`trashListingLoaded`] · K1[`!archive.archived.isEmpty`] |
| L650 · L653 · L676 · L679 | K1 · SYNC · K1 · SYNC | ✓ | K1 · NOWAIT("onOpen inside the action") · K1 · NOWAIT |
| L706 · L719 · L740 · L755 · L757 | K1 · K1 · K1 · K1w · SHEET | ✓ | K1[`trashListingLoaded` ∧ the empty line] · K1[`!archive.archived.isEmpty` ∧ Unarchive] · K1[the Trash door] · K1w[the Note door] · SHEET[the Note sheet's rows] |
| `anEmptyAccessibilityTreeIs…` | K0 only | ✓ | mount `.turns`, unchanged |

**`MobileVersionsTests`** (29 sites; 11 mounts → `.bodyWaits` but one):

| Site | 1a | ✓/≠ | Proposed |
|---|---|---|---|
| L52 · L54 | K1 · SHEET | ✓ | K1w[the Note door] · SHEET[both time rows] |
| L79 · L81 · L84 | K1 · SHEET · DONE | ✓ | K1w · SHEET[the Versions row] · `until("the push asked", old: 30) { pushed.value }` (the test's own handle) |
| L100 · L102 · L105 | K1 · SHEET · TASK | ✓ | K1w · SHEET[Save a Version] · LAND[`editor.statusMessage != nil`] |
| L129 | K1 | ✓ | K1[`!model.versions.isEmpty` ∧ the row] |
| L155 · L163 · L179 | K1 · A-READ · ST | ✓ | K1 · LAND[`model.reading != nil` ∧ `!model.readingBlocks.isEmpty` ∧ the verbs] · ST[the listing's row] (or NOWAIT if the lines after read the model only — decided at the suite's whole read) |
| L210 · L214 · L217 · L237 | K1 · A-READ · ALERT · CONFIRM→VERB | ✓ (the restore saves a moment of now: the listing CHANGES) | K1 · LAND[reading ∧ blocks] · ALERT · `let reread = surface.expectChange { _ = model.versions }` before the confirm, then LAND[`model.status != nil` ∧ `reread.seen`] |
| L274 · L278 · L281 | K1 · A-READ · VERB | ✓ (promote: the moment leaves the list) | K1 · LAND[reading ∧ blocks] · LAND[`model.status != nil` ∧ `reread.seen`] (the positive event before the alert's absence) |
| L316 · L320 · L323 · L332 | K1 · A-READ · ALERT · CONFIRM→VERB | ✓ (delete: the moment leaves) | K1 · LAND · ALERT · LAND[status ∧ `reread.seen`] |
| L441 | K1, empty | **≠** (§WHERE items 1, 6) | **FIXED**; mount `.turns` |
| L541 | K1 | ✓ | K1[`!model.versions.isEmpty`] |
| L605 · L609 · L612 · L615 | K1 · PUSH · SHEET · DONE→PUSH | **≠** at L615 (an empty room through the whole shell) | K1[the Today door] · PUSH[`registeredPostIDs` non-empty ∧ the Note door] · SHEET[the Versions row] · **FIXED** |

**What stays fixed, every one listed (S-1, H-1), per run:** the four of A-1324-32 (3) — `MobileNoteTrayTests` L842 (60) and L868 (60), `MobileNoteTopRowTests` L353 (2 × 30) and L428 (2 cases × 2 mounts × 60, their mounts' 20 turns kept); the CLAIM windows — `MobileNoteTopRowTests` L259–269 (2 × 60) and L273 (2 × 2 × 40); and the sites whose event the app does not give a test (A-1324-5; the lines in FOR THE ORCHESTRATOR 4): `MobileBlockSelectionTests` L720 (80), `MobileFilterTests` L97 and L120 (2 × 40), `MobileTabBarTests` L327 (60), `MobileVersionsTests` L441 (20 + 40) and L615 (60). About 1,120 turns, ≈ 25.8 s a launch. Every LOOP is unchanged. **Every DUP and SYNC row** becomes a `noWait` with its reason (`MobileNoteTrayTests` L326; `MobileBlockSelectionTests` L509, L647; `MobileTabBarTests` L215; `MobileFilterTests` L179, L363; `MobileTrashTests` L653, L679; `MobileVersionsTests` L179 if its next lines read the model only): no turns in an ordinary run, the old turns under the switch.

**Expectation lines:** none edited. The lines that change are the settles (to `until`/`whether`/`noWait`), the mounts (`mount: .bodyWaits`), an `expectChange` line before five acts, and one local function in `MobileFilterTests.theSortDoorRendersOnTheAllFilterOnly`. The unit's script compares every `#expect`/`#require` byte for byte, old against new (5c's `probes/u5c-expect-lines.py.txt`, pointed at these files), per suite commit.

### 6. The seconds predicted (READING; nothing on the phone measures a converted wait yet)

**Where they come from:** the fold gate's per-suite seconds (1a's PIECE 2, item 2, from `vx1186-gate-phone-test.log`, MEASURED) as the BEFORE (the profile's per-turn constancy says a phone suite alone costs what it costs in the run — a READING the window's switch legs measure); a turn ≈ 23 ms (VX-1261's unit 4, MEASURED ÷ COUNTED); and per wait, by its event's class — a synchronous or store event ≈ 2–3 turns (≈ 0.05–0.07 s; the Mac's measured median was 2), a UIKit sheet or popover ≈ 0.4–0.7 s, a push ≈ 0.4–0.7 s, a tab's spring ≈ 0.3–0.6 s, an alert ≈ 0.25–0.45 s, Write's mount ≈ 0.15–0.3 s — the transitions' lengths a READING (UIKit's own; the cut probe leg would have measured them); the kept fixed turns at 23 ms; the renders, seeds and store work as before (≈ 0.5–4 s a suite).

| Suite | BEFORE (fold gate, s) | Kept fixed (s) | AFTER, predicted (s) |
|---|---|---|---|
| `MobileNoteTrayTests` | 62.006 | 2.8 | 10–16 |
| `MobileBlockSelectionTests` | 52.657 | 1.8 | 7–11 |
| `MobileScreenEdgeGroundsTests` | 50.967 | 0 | 15–24 |
| `MobileNoteTopRowTests` | 37.856 | 16.6 (the CLAIM windows, L353, L428) | 21–26 |
| `MobileTabBarTests` | 37.299 | 1.4 | 9–14 |
| `MobileFilterTests` | 36.285 | 1.8 | 9–13 |
| `MobileTrashTests` | 35.121 (2 known issues) | 0.5 (the `EmptyView` mount) | 5–8 |
| `MobileVersionsTests` | 31.905 | 2.8 | 8–12 |
| **The eight** | **344.096** | ≈ 25.8 | **≈ 84–124** |

**The whole phone run, predicted:** the fold gate's 928.055 s less ≈ 220–260 s → **≈ 668–708 s** with these eight converted and nothing else (unit 2's scans, ≈ 30 s predicted, are its own). The window's alternating legs measure the eight; the whole run is measured only by the AFTER run (unit 3's row).

### 7. How the build splits into commits and sessions

1. **C1 — the vocabulary:** `MobileSurfaceWaits.swift` (the protocol both surfaces meet, `until`, `whether`, `noWait`, `expectChange`, the knobs, the audit, the forcings, the summary line) and the two harness entries' `mount:` parameter, the read-before-wait guard and the summary print — one commit, `Part of VX-1266`. WRITTEN, NOT COMPILED until a lift.
2. **C2 — its pins** (`MobileSurfaceWaitsTests.swift`, part 1's (a)–(f)) and the probe's kept text (`probes/u1b-waits-probe.swift.txt`: the broken variants each pin is shown red against). Then **SEAM**.
3. **One commit a suite, in the table's order:** `MobileNoteTrayTests`, `MobileBlockSelectionTests`, `MobileScreenEdgeGroundsTests`, `MobileNoteTopRowTests`, `MobileTabBarTests`, `MobileFilterTests`, `MobileTrashTests`, `MobileVersionsTests` — each with its old-to-new rows and the expectation-line script's output in this record, its file read whole first, the fence re-run first. **SEAM** after every suite or two.
4. **Then:** one phone build at a lift, in a pinned checkout the orchestrator names, at the final commit, with the probe from its kept text; the WINDOW PLAN (the switch's alternating legs, three a side, the audit, the store and animation forcings late and never, and unit 3's driver leg if no phone window ran before) and READY.

**Where I expect to hand on:** this session's reading for the proposal took most of its room (my own reckoning, FOR THE ORCHESTRATOR 6). After the ruling it can write C1 and C2 and return at SEAM; the suites go to a fresh session (1c), and to a 1d if 1c reaches its line before the eighth — each one briefed from this record, which carries the whole table.

## FOR THE ORCHESTRATOR

1. **A toolchain fact changes a working note of 1a's** (§WHERE item 1): an equal write to an `Equatable` property of an `@Observable` model notifies nothing on this toolchain (the macro's own `shouldNotifyObservers` guard, read from the plugin). The proposal uses a seen write only where the act CHANGES the value, pins the fact both ways (pin (e)), and keeps the four sites that had only an equal write fixed. If you want the fact shown before C1 rather than with C2, it is one pin with no store.
2. **`MobileNoteTopRowTests` L353 has a readable event 1a missed** (§WHERE item 2). As ruled it stays fixed (2 × 30 turns, ≈ 1.4 s). Converted, it would be `until("the tags strip closed", old: 30, settle: .drawn) { the # door not .isSelected }`, with the 0.2-s fade floor if pin (d)'s fade arm shows `.drawn` cannot see SwiftUI's opacity transition. Yours to rule.
3. **`MobileNoteTopRowTests` L428** (§WHERE item 3): the held arm's landing is readable (the book door's value), the loose arm's is not; one source line serves both. As ruled, fixed. A by-construction road for the loose arm exists test-side — unit 2's R4 shape: the chip's one-shot read seen in the store's statement trace (`OpenOnceTrace`'s mechanism), then a store barrier — if you want it, it is a few lines in that suite and no new vocabulary.
4. **The app lines that would let the six A-1324-5 sites wait for their events** (written out, never written; each is DEBUG, read by tests only; none is needed for what is proposed):
   - (a) `App/Variorum/VariorumMobile/Features/Shell/MobileLibraryViewModel.swift`, beside `landedWing` — for `MobileFilterTests` L97, L120:
     ```swift
     #if DEBUG
         /// How many times `listing` has landed (a first page, a held delivery, a
         /// re-ask) — for a pin that waits for a re-ask whose answer equals the rows
         /// drawn. Nothing in the app reads it.
         func landings(_ listing: Listing) -> Int { paging(listing).generation }
     #endif
     ```
     (`Paging.generation` already counts every `land`; the pin waits for it to pass its value at the act.)
   - (b) `App/Variorum/VariorumMobile/Features/Write/MobileVersions.swift`, in `MobileVersionsModel` — for `MobileVersionsTests` L441, L615 and `MobileTabBarTests` L327: `#if DEBUG` `@ObservationIgnored private(set) var loads = 0` `#endif`, and in `load()` after `(versions, truncated) = …`: `#if DEBUG` `loads += 1` `#endif`.
   - (c) `App/Variorum/VariorumMobile/Features/Write/MobileBlockList.swift` — for `MobileBlockSelectionTests` L720: in `MobileBlockListModel`, `#if DEBUG` `@ObservationIgnored var finishedDeletes = 0` `#endif`; in `MobileBlockListSheet.deletePicked()`, its last line: `#if DEBUG` `model.finishedDeletes += 1` `#endif`.
   Why nothing test-side reaches them: (a) the re-ask is a held observation's first value (unit 2's fact 1 — no barrier orders a delivery) and it changes nothing a test can see; (b) and (c) end in a write equal to what is drawn (item 1), and (c)'s road calls a closure whose isolation decides whether a barrier orders it. ≈ 7.6 s of the eight's run stays fixed for want of them.
5. **The forcings' reach is said plainly:** the animation knob slows UIKit's transitions only; SwiftUI's in-process animations are not slowed (READING), so the never-comes leg for an in-process animation does not exist — the held-back proof for those sites is pin (d)'s fade and spring arms. The store knob holds the writer for the bound plus two seconds under `never`; the test has failed by name by then, and the next test runs on its own store.
6. **Context:** this turn read about 330k tokens of context by my own reckoning (the plan file alone ≈ 64k; the product reading ≈ 60k). C1 and C2 fit before the line; the suites go to a fresh session (part 7).
7. **No scheme, test plan or project-file edit** is needed: the knobs reach the host as `TEST_RUNNER_…`; `VariorumMobileTests` is a synchronized folder group in the project (`PBXFileSystemSynchronizedRootGroup`, `path = VariorumMobileTests`; `MobileStoreMoments.swift` is named nowhere in `project.pbxproj` — TRACED), so the two new files join the target with no project edit.

## C1, AS WRITTEN (WRITTEN, NOT COMPILED — A-1324-33)

**The files.** New: `App/Variorum/VariorumMobileTests/MobileSurfaceWaits.swift`. Changed: `MobileSurfaceDriver.swift` and `MobileRenderedPixels.swift` — each surface class gains `let waits = SurfaceWaitState()`, the animation knob in its initializer, `waits.noteRead()` at its read doors (`HostedSurface`: `visibleElements` — which `visibleLabels`, `element(labeled:)` and `activate` go through — and `presentedAlert`; `SceneHostedSurface`: `elements` — `labels`, `onScreen` — and `render`), and `waits.finish()` first in `tearDown()`; each mount entry gains `mount: SurfaceMount = .turns` (and `withSceneSurface` a `sourceLocation:`), records the mount's site, and settles its 20 turns only for `.turns` or under the switch. Every existing caller is byte-unchanged (each new parameter has a default). The fence was re-checked for all four files before the edit (seven remote branches; none touches them).

**Where it differs from the proposal, said plainly (none changes an event):**
1. **`until` gained two parameters:** `after floor: Duration?` (A-1324-33 (2): a product's own declared animation length, waited first, where `.drawn` cannot see that animation) and `within bound: Duration = StoreMoment.bound` (the never pin's own short bound — `StoreMoment.until`'s parameter of the same name). `noWait` gained `settle:` for the audit's read.
2. **The audit watches `noWait` and `whether` too** (A-1324-33 (1)): `noWait` reads its baseline at its call and turns for its old turns; `whether` is audited for its old turns when it returned true (a road that did nothing has already spent them).
3. **The store hold blocks the main thread until the held job holds the writer** (at most 2 s, then an issue by name). `AppDatabase` offers no non-blocking enqueue, so "before the wait's first await" is made true this way: while the main thread waits, no main-actor job — the act's task — can run. A held wait prints `[phone waits hold] ‹event› · waited S s · the store held ‹hold›` so the held-back leg reads condition (5) wait by wait; the doc says what a shorter one means.
4. **The summary line** (`[phone waits] ‹mount file:line› …`, or "a bare surface") prints from `finish()` only when the test called a wait (A-1324-33 (4)); under the switch it says "the fixed settles (the switch)".
5. **`expectChange` forwards to `SurfaceChange.arm`,** a static the canary pin calls with no window.
6. **The animation knob is applied in both surfaces' initializers,** so the two bare surfaces (`MobileNoteTopRowTests.mounted()`, `MobileTrashTests.theFirstPaintSaysNothingBeforeTheListingAnswers`) run under it too.
7. **The guard watches the harness's read doors only.** A body that reads `surface.host.presentedViewController`, `surface.window` or a model directly before its first wait is not caught; every converted body starts with its wait (part 5), and 1c keeps it so.

**What I am least sure will compile (checked against existing uses in this target where one exists; the rest is a reading of the SDK as I know it — the first build says):**
- `extension HostedSurface: WaitedSurface` and `extension SceneHostedSurface: WaitedSurface` — a generic `@MainActor` class meeting a `@MainActor` protocol whose `var window: UIWindow { get }` is a `let`; `waitTreeRoot` returns `presented.view` (an implicitly unwrapped `UIView!`).
- `SurfaceChange: Sendable` (a nonisolated final class, `private let box = LockIsolated(false)`) with a `@MainActor static func arm` whose `onChange:` closure (a `@Sendable` autoclosure'd closure) writes `change.box` — the `withObservationTracking { … } onChange: { … }` form is the one `MobileMembershipTests` and `MobileNoteTitleGiveWayTests` use.
- `view is UITextInput` (an Objective-C protocol in an `is` check) and `layer.delegate as? UIView`.
- The four `nonisolated` nested types inside `@MainActor enum SurfaceWait` (the Mac's `LibraryCatalogEventWait.Still` is the precedent) and `Read`'s synthesized `Equatable`.
- `holdTheStore`'s `DispatchQueue.global().async { _ = try? db.writeWithoutTransaction { _ in … } }` — the closure is `@Sendable`; `AppDatabase` is `Sendable` (its declaration) and `DispatchSemaphore` is.
- Not a compile question but the shakiest reading: `isRunning` treats an animation whose `beginTime` is 0 as not yet committed (running). If Core Animation leaves `beginTime` at 0 on the copy `animation(forKey:)` returns, a finished animation kept by `fillMode` would read as running forever and its wait would expire by name — the pins (d) are where that shows.

## C2, AS WRITTEN (WRITTEN, NOT COMPILED)

**`App/Variorum/VariorumMobileTests/MobileSurfaceWaitsTests.swift`** — one suite, `MobileSurfaceWaitsTests` (serialized, nine tests), over its own world (`WaitPinModel`, an `@Observable` flag, listing, fading line, moving line and navigation path; `WaitPinView`, a `NavigationStack` around them) — no store, no product view:

| Pin | What it holds | Red against (the probe's arm) |
|---|---|---|
| (a) `aWaitReturnsAsSoonAsItsEventHolds` | an event already holding: the wait returns in at most three turns | — (its red is any slower wait; the summary's turns) |
| (b) `anEventThatArrivesLateIsWaitedFor` | a flag a task raises after 300 ms: the wait returns after it, on it | `lateWithoutEvent` — the wait without its event check returns before the flag |
| (c) `anEventThatNeverComesFailsByNameAtTheWait` | a predicate that never holds, `within: .milliseconds(400)`: one issue, "WAIT EXPIRED — an event that never comes …", inside `withKnownIssue` matched on those words, so the pin is green exactly when it failed there | (by construction: any other failure, or none, is unmatched) |
| (d) `aSheetsSlideHasEndedWhenTheWaitReturns` | a UIKit sheet presented animated, the event only "presented": at return the presentation has completed and no layer's presentation differs from its model | `sheetEventOnly` |
| (d) `aPushHasEndedWhenTheWaitReturns` | a push on the stack, `.drawn`: at return nothing still moves | `pushEventOnly` |
| (d) `aSwiftUIFadeHasEndedWhenADrawnWaitReturns` | a 1.0-s linear SwiftUI fade, the event (the model's flag) holding at once: a `.drawn` wait outlasts the fade (≥ 0.9 s) and the line has left the tree. **This pin is A-1324-33 (2)'s test:** red here means `.drawn` cannot see SwiftUI's in-process opacity, and the sites that read after such a fade keep the product's own declared length as a floor (`until(after:)`) | `fadeUnderTree` — the same wait under `.tree` returns before the fade ends |
| (d) `aSwiftUISpringHasEndedWhenTheWaitReturns` | a 0.8-s SwiftUI spring: at return no layer moves, and the line's frame is the same twenty turns later | `springEventOnly` |
| (e) `aChangedWriteIsSeenAndAnEqualOneIsNot` | the toolchain canary: an equal write is not seen, a changed one is | `changeOnAnUntrackedProperty` — the token is not vacuously seen |
| (f) `aBodyThatReadsBeforeItsMountsWaitIsSaidByName` | a `.bodyWaits` body reading before its first wait: one issue, "READ BEFORE THE MOUNT'S WAIT", known | `guardOff` — on a `.turns` mount the same read records nothing, so (f)'s known issue would not be recorded |
| `whetherAnswersAtTheEventOrAfterItsOldTurns` | `whether` answers true at a holding event, and false after spending its five old turns on one that never comes | — |

**`notes/plans/vx-1324/probes/u1b-waits-probe.swift.txt`** — `ZZU1bWaitsProbeTests` (eight tests): each arm runs a pin's world through `SurfaceWait.run` with the one check that pin rests on taken away, and wraps the pin's own oracle in `withKnownIssue` matched on its words, so the leg is green exactly when every variant is red where its pin is green; plus `measureTheRealWaits`, which prints what a real sheet, dismissal, push and pop wait takes (`U1bPROBE[measure] …`) — the transitions' lengths the predictions in part 6 only read. **Predicted for the leg:** "passed … with 5 known issues" (`sheetEventOnly`, `pushEventOnly`, `fadeUnderTree`, `springEventOnly`, `lateWithoutEvent`); `guardOff`, `changeOnAnUntrackedProperty` and `measureTheRealWaits` green with no issue.

**Compile notes for C2 (least sure first):** `try await withKnownIssue(…) { try await … } matching: { … }` — the form 5c's probe needed (`try` before it); if this Testing's `withKnownIssue` does not throw, the `try` only warns. `#expect(await surface.whether(…) { false } == false)` — an `await` inside `#expect` with a trailing closure, the shape `#expect(await eventually { … }, "…")` already has here. `Task { … model.flag = true }` inside a `@MainActor` test (the task inherits the actor). `UIHostingController(rootView: Text("the sheet"))` presented from `surface.host`.

## WHAT THE WRITING SHOWED THE PROPOSAL GOT WRONG OR LEFT OUT

1. **The store hold could not be enqueued "before the first await" the way part 4 said:** `AppDatabase` has no public non-blocking enqueue. C1 makes the premise true by holding the main thread (at most 2 s) until the held job holds the writer — no main-actor job, the act's task included, can run meanwhile. The premise is still shown, wait by wait, by the held-back leg (A-1324-33 (5)).
2. **`until` needed `within:` and `after:`** (the never pin's short bound; condition (2)'s floor). Neither changes a site's event.
3. **The guard sees only the harness's read doors** (C1, item 7): a body that reads `surface.host…`, `surface.window` or a model before its first wait is not caught. No converted body does (part 5); 1c keeps it so.
4. **A finished animation kept by `fillMode` may read as running** if Core Animation leaves its `beginTime` at 0 on the copy a layer returns — a reading; pins (d) show it, and if it bites, the fix is in `isRunning` alone.
5. **Two unconverted-test details 1c must handle that the table did not spell out:** a test whose world binds the store as `_` (`withEditorWorld { session, _ in`) must bind it (`{ session, db in`) where a wait names `through: db`; and a test that calls `await withHostedSurface(…)` without `try` (a non-throwing body, `rethrows`) gains `try` once its body calls `until`. Neither is an expectation line; both are listed per suite.

## FOR SESSION 1c — converting the eight suites from this record's table (one suite a commit; the brief A-1324-32 and A-1324-33 rule)

**Where and how you work.** Worktree `~/dev/variorum-vx-1324`, branch `vx-1324-test-harness-part-three`. Test code only, in `App/Variorum/VariorumMobileTests/`: the eight suites' files, and nothing else — not the harness files, `MobileSurfaceWaits.swift` or its pins (C1 and C2; a fault you find in them is said in the record and returned, never patched in passing), not unit 2's five files, not the scans' files. Your record is THIS file: continue its LIVE STATUS (say that session 1c took over, and at which commit) and add one section per suite. No build, no test run, nothing on the stage unless the orchestrator names a lift and a pinned checkout (A-1324-25); the QUIET flag `App/Variorum/DerivedData/vx1324-QUIET` is read immediately before any build. Other sessions commit in this worktree: commit only your paths (`git add <new file>`, then `git commit -m "…" -- <paths>`), push after every commit, retry once on an index lock; no attribution trailer; the repo is public.

**Required reading, yourself:** CLAUDE.md and its canon · the plan, `notes/plans/vx-1324-test-harness-part-three.md`, whole: its BINDING PRINCIPLES (S-1…S-6, H-1…H-5), A-1324-32 and A-1324-33 above all, the review foci and the ENVIRONMENT TRAPS · `notes/SessionResiliencyProtocol.md` · this record whole — §WHERE (what the code says about 1a's events), THE PROPOSAL (part 5 is your table, part 2 the signals, part 3 the mount), C1 and C2 AS WRITTEN, what the writing showed · `MobileSurfaceWaits.swift` and `MobileSurfaceWaitsTests.swift` · `MobileStoreMoments.swift` · the harness files (`MobileSurfaceDriver.swift`, `MobileRenderedPixels.swift`, `MobileEditorTestSupport.swift`) · session 1a's record, PIECE 1 (the shapes K0…LOOP) · `notes/TEXTKIT2_NOTES.md` §0, §3's macOS 27.0 findings and §4 before the suites that mount Write (the tray, block-selection, note-top-row, Trash and Versions suites) · and, per suite, the suite whole and the product files part 5 names for its events (READ ONLY).

**The order:** `MobileNoteTrayTests`, `MobileBlockSelectionTests` (in `MobileBlockListTests.swift`; leave `MobileBlockListTests`' own two `settle { }` polls alone), `MobileScreenEdgeGroundsTests`, `MobileNoteTopRowTests`, `MobileTabBarTests`, `MobileFilterTests`, `MobileTrashTests`, `MobileVersionsTests`.

**The routine, per suite:**
1. **The fence** for the file (`git fetch origin`; `git diff --name-only origin/main...origin/<branch> -- <the file>` for every remote branch newer than `origin/main`, plus `vm-271-phone-editor-design`): a file an open branch changed is not edited — it goes under YIELDED with its seconds.
2. **Read the suite whole, then check each of its rows in part 5 against the code.** A row the code contradicts (an event that is not where the table says, a predicate that names a fact the model does not have): stop on that site, keep its fixed settle, and write the difference in the record — never a smaller count against the same clock (S-1, H-1).
3. **Convert, exactly as the table says:** every mount but the listed `.turns` ones takes `mount: .bodyWaits` (and its body's first act is its K1 wait — nothing read before it); each `await surface.settle(N)` becomes its code with `old: N`, the old N exactly; `through: db` on every K1 and LAND (bind the store where the world binds it as `_`); an `expectChange` on the line before its act; DUP and SYNC rows become `noWait(old: N, "<the reason in the table>")`; FIXED, CLAIM and LOOP lines are untouched. `MobileNoteTopRowTests` L353 converts (A-1324-33 (2)): `try await surface.until("the tags strip closed", old: 30, settle: .drawn) { the # door's traits lack .selected }`. **If C2's fade pin was red at its first window,** L331, L353 and L358 take `after: .seconds(MobileNoteTopDoors.flipSeconds)` (the product's own declared length), said beside each; if it has not run yet, write them without it and say in LIVE STATUS that the window decides. Event names are short and say the event ("the tray's first read", "the confirm up", "the put-back landed"); a predicate reads labels through `surface.visibleLabels` (`surface.labels` / `surface.onScreen` on a scene) — inside a wait, so the guard stands down.
4. **The expectation lines, by script, before the commit** (A-1324-33 (6)): `notes/plans/vx-1324/probes/u5c-expect-lines.py.txt` (copied to your scratch, run with `python3 -I`) over the file at the commit before your edit and at your edit — every `#expect` and `#require` byte-identical, none new, none missing. Its output line goes in the record. A line that changes anything but its wait is listed with its reason (none is expected).
5. **The old-to-new rows** in the record: each site — its line, the old N, the wait as written, its event — and the lines that changed that are not expectations (`try` added, the store bound, `mount:`).
6. **Commit the suite by path** (`Part of VX-1266`; the message says the suite, how many sites converted, which stay fixed, that it is WRITTEN, NOT COMPILED), push, and update LIVE STATUS in the same commit. **SEAM** to the orchestrator after every suite or two: the sha, what is written, what is not compiled, your context.

**Stop at a suite boundary** when your context passes about 400k tokens; write what remains in LIVE STATUS. **When the eight are written:** the fence again for every file you touched; then the WINDOW PLAN (the plan's five points) for one phone build at a lift in a pinned checkout at your last commit, with the probe from `probes/u1b-waits-probe.swift.txt` in the pin's ignored scratchpad — its legs: the pins (`MobileSurfaceWaitsTests`, 9 tests) and the probe (`ZZU1bWaitsProbeTests`, 8 tests, predicted "passed … with 5 known issues"); the eight suites alternating three a side by `TEST_RUNNER_VARIORUM_PHONE_FIXED_SETTLE=1` (B) and nothing (A), each suite's seconds from its own end line against part 6; AUDIT (`TEST_RUNNER_VARIORUM_PHONE_WAIT_AUDIT=1`, predicted 0 moved — any move is traced before it is called early); STORE LATE (`TEST_RUNNER_VARIORUM_PHONE_WAIT_STORE_HOLD=1500`, the tray and Trash suites: green, every `[phone waits hold]` line ≥ 1.5 s) and STORE NEVER (`=never`, the Trash suite: each test red by name at its first STORE wait, nowhere at a claim); ANIMATION LATE (`TEST_RUNNER_VARIORUM_PHONE_WAIT_ANIMATION_SPEED=0.2`, the tray, tab-bar and screen-edge suites: green, later) and ANIMATION NEVER (`=0`, the tab-bar suite: each test that reaches a UIKit transition red by name at that wait); and unit 3's driver leg if no phone window ran before (`notes/plans/vx-1324/unit-3-run-driver.md`, PIECE 5 (2)). Then READY.
