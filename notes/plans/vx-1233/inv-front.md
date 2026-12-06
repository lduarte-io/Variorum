# INV-FRONT — why the hosted test app cannot come to the front, and what would let it

**NOT DONE BY THIS INVESTIGATOR (first line, kept current):** no hosted run of any kind — no `xcodebuild test`, no `test-without-building`, no `osascript` or System Events act, nothing on screen (the stage is the orchestrator's; every leg in §6 waits for its GO); no fix; no tracked source, test, scheme or tool file changed; nothing written to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md` or Linear. What I DID read outside the repo: the Pro's unified system log (`/usr/bin/log show`, read-only) for past hosted runs and one walk launch — §1 rests on it.

Unit INV-FRONT of the VX-1233 sitting (`notes/plans/vx-1233-dec-5-sitting.md`, INV-FRONT BRIEF). Her words: "I also don't know why the test app can't be brought to the front - maybe we should fix that."

Evidence classes, on every claim: **TRACED** (in code or a committed file) · **MEASURED** (in a named run or log line) · **READING** (not yet proven) · **EXTERNAL** (a public source, with its kind: *documented* — Apple's docs, SDK headers, WWDC; *reported* — forums and issues). PENDING marks what a window owes.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the sitting record's kickoff, facts, INV-FRONT brief, environment traps; `SessionResiliencyProtocol`; INV-701's and INV-746's findings; `WindowsTests`' host facts; VX-1151's W-3 rows and live trace; VX-984's unit 4 record; the walk kit) | DONE (`993b975c8`) |
| 2 | Build tree `~/dev/variorum-vx-1233-front` (detached, `origin/main` = `83e793193`, code-identical to main) | DONE (`993b975c8`) |
| 3 | Question 1 — the host's state and why: the system log of past hosted runs read; the external facts (one Sonnet lookup) | DONE (`56ffea221`) — §1 |
| 4 | Question 3 — what an active host would cost | DONE (`56ffea221`) — §3; the activated slice in §6 (leg F) measures it |
| 5 | The probe (two throwaway files, ignored scratchpad path of the build tree) and its products | DONE (`56ffea221`) — §5; `TEST BUILD SUCCEEDED` 21:18, symbols in the product, tree clean |
| 6 | Question 2 + the window plan — candidates cheapest first, each leg's command and predicted reading | DONE (`56ffea221`) — §2, §6 |
| 7 | Question 4 — the options for her | DONE (`56ffea221`) — §4 |
| 8 | The window's legs (the orchestrator's GO) | NOT STARTED — waits for the GO |

## 1. THE HOST'S STATE, AND WHY

### 1a. What the host is (TRACED)

- The hosted Mac suites run inside the Debug app itself: `VariorumTests`' `TEST_HOST` is `Variorum.app/Contents/MacOS/Variorum`, bundle id `io.lduarte.Variorum.debug` (the same id as the dev-store Debug app), sandboxed (`ENABLE_APP_SANDBOX = YES`), a regular app (no `LSUIElement`; nothing in the app sets an activation policy). The scheme's TestAction carries nothing about launch or activation (`parallelizable = "NO"` only).
- In the host the app boots inert (`AppBootstrap.Launch.hostingTests`, VX-604): its `WindowGroup` window shows "Running tests — no library is open.", the `MenuBarExtra` status item is installed, and the delegate's `applicationDidFinishLaunching` runs as in the app (appearance, the calm-asks loop, the `OneWingChord` key monitor, the became-active sync hook — with no services, so it syncs nothing). Nothing in the launch path asks to activate (TRACED: no `activate`, no `setActivationPolicy` anywhere in the app target except `GlobalHotKey`'s summon door).

### 1b. How it is launched, and what the system says (MEASURED — the Pro's system log)

Read for two hosted runs that survive in the log — VX-1151's whole-Mac gate (host pid 4958, launched 2026-12-04 07:39:03) and its W-3 instrument run (host pid 80227, 06:13:43, the run whose two key-window arms called `NSApp.activate()`) — beside one walk launch of the Debug app (pid 35270, 2026-12-05 20:13:33, the app up for her look now):

| | Test host (both runs) | Walk-launched Debug app |
|---|---|---|
| Who launched it | `xcodebuild … (LaunchServices) LaunchServices.launchViaCSUA` → launchd `xpcproxy spawned … Successfully spawned Variorum[4958] because launch job demand` | LaunchServices (`launchedByLS=1`) → launchd (ppid 1) |
| The launch's front request | `BringForward: … launchedByLS=1 …` then **`BringFrontModifier: … dontMakeFrontmost=1`** | `BringFrontModifier: … dontMakeFrontmost=0` → `SetFrontProcess: … options=0` → launchservicesd `SETFRONT: pid=35270 … oldFrontPid=<the terminal>` |
| WindowServer at launch | **`SetFrontProcessWithInfo: CPS: The requested process (pid = 4958) presents 0 windows, is not a UI element and is frontable. Denying the request.`** (the same line for 80227) | frontmost at once ("Deferring events from frontmost process … (Variorum Dev)") |
| The host's own `NSApp.activate()` (80227's two key-window arms, 06:13:52 and 06:14:01; two more refusals for pid 86416 at 06:43:03 and 06:43:14 fit a re-run of the same arms — not checked) | **`CPS: Rejecting the request for pid 80227 due to the activation count being 0; … window count = 1.`** — VX-1151's premise line in the same run read `active=false key=false keyWindow=none` | — |
| At quit | `QUITTING: pid=80227 … wasFront=0` | front returns to the terminal (`SETFRONT: pid=<terminal> … oldFrontPid=<the app>`) |

Over the log's whole span (2026-12-02 21:12 → now), WindowServer printed **93** "presents 0 windows … Denying the request" lines and **49** "activation count being 0" rejections (4 of them with a window present — the two pairs above; the other 45 with no window present, among them the Ambient app launched from a shell — the 2026-12-03 11:18 pair is `io.lduarte.Ambient`, VX-531's "activation declined" — the rest not identified). Every one of them is on 12-03 or 12-04, the nights of hosted windows.

**The frontmost process during hosted runs is the terminal the sessions run in** (MEASURED): every WindowServer focus line of the three gates of 12-04 names it as `frontmostProcess`, and no `SETFRONT` line falls inside VX-1151's gate (the last before it is 06:51, back to the terminal; the next 23:42, the lid).

### 1c. The rule behind it (EXTERNAL, documented)

- The macOS 27.0 SDK header for `-[NSApplication activate]`: "Makes the receiver the active app, if possible. … The framework also does not guarantee that the app will be activated at all. For cooperative activation, the other application should call `-yieldActivationToApplication:` or equivalent prior to the target application invoking `-activate`." And `NSApplicationActivateIgnoringOtherApps`: "ignoringOtherApps is deprecated in macOS 14 and will have no effect."
- WWDC23 session 10054 ("What's new in AppKit", cooperative app activation): "Activate is now a request, as opposed to a command." / "the ignoringOtherApps parameter and option are ignored." Apple's article *Passing control from one app to another with cooperative activation*: "Only the active app can influence the activation context. It does so by yielding to an explicit target app before the target app activates… NSWorkspace automatically handles this for you when opening URLs or applications."
- `NSApplication.keyWindow` "might be nil … when the receiver is not active"; the window guide: key status "is in the active application." A `.nonactivatingPanel` panel "can receive keyboard input without activating the owning app."
- No Apple document says how `xcodebuild` launches a hosted unit-test app or offers a scheme, test-plan, `.xctestrun` or environment knob for activating it (EXTERNAL: none found — UNKNOWN, not "none exists").

### 1d. So — why (MEASURED where the log says it; READING where it interprets)

1. `xcodebuild` launches the host through LaunchServices **asking it not to make the host frontmost** (`dontMakeFrontmost=1`, MEASURED). The system's own launch-time front request is denied besides (0 windows yet, MEASURED).
2. Since macOS 14 an app's own activation is a request the system grants only with an activation context — a launch that brings it forward, the user's click, or a yield from the app that is active (EXTERNAL, documented). The host has none of these: the launch declined the front, nobody clicks it, and the active app is a terminal that yields nothing. WindowServer's own words for the refusal are "the activation count being 0" (MEASURED; that the count means "activations ever granted" is a READING consistent with the documented model).
3. So `NSApp.isActive` stays false for the whole run, and AppKit never makes an ordinary window key, because key status lives in the active application (EXTERNAL, documented; WindowsTests' 26.5.2 measurement and VX-1151's 27.0 premise line agree). The one road the host has to keyboard focus is WindowServer's key-thief road: in the hours of the three gates of 12-04 the log holds 95 · 95 · 95 key-thief policy updates naming the host (`StealKeyFocusReturningID` / `ReleaseKeyFocusWithID` — steals and releases; hours 01, 03, and 07–08 together) while the terminal stays `frontmostProcess` (MEASURED). Which windows do it — the non-activating panels eleven suites build, popovers — is a READING; the window's leg 0 shows the panel's case.
4. **"Cannot be brought to the front" is therefore not a bug in the app or the tests: the in-process road is refused by the system by design, and every road tried so far was in-process.** VX-1151 tried exactly one (`NSApp.activate()` plus `makeKeyAndOrderFront`, two arms — refused twice in its 06:13 run, MEASURED above); no outside road has ever been tried on a test host.

Not causes (TRACED or MEASURED): the scheme (nothing in it); the app's code (asks nothing); the sandbox (not in any refusal). RunningBoard's `running-active-NotVisible` does not discriminate — the walk-launched app, frontmost, reads the same (MEASURED).

**A note for INV-701 (not this unit's question):** the WindowServer `Focus` category's retention on this Mac begins at 2026-12-04 00:09:12, so the two green gates of 12-03 cannot be compared with the three red ones for key-thief episodes — NOT SHOWN either way. A whole-target leg that wants that comparison must save `/usr/bin/log show --style compact --start <leg start> --end <leg end> --predicate 'process == "WindowServer" AND category == "Focus"'` within a day of the run. (In zsh, `log` is a builtin: write `/usr/bin/log`.)

### 1e. What stays a READING until the window (PENDING — leg 0)

The host's activation policy, task role, main-thread QoS and timer lateness at test time (App Nap's documented candidates include "It isn't the foreground app"; EXTERNAL: no source says XCTest exempts the host); whether its windows are occluded by the terminal's; the screen-lock and console state during an unattended run; and — the question that matters for focus pins — **whether a SwiftUI field's focus request lands and is reported in a non-key window of the inactive host.** The record disagrees with itself here: `SidebarSearchFieldTests` overrides `isKeyWindow` because "SwiftUI's focus answers a key window", while VX-984's thirteen VX-701 probe cases HELD (the find bar's field took the keyboard and SwiftUI reported it) in the pin's own titled harness windows in this host — whose key state that record logged but did not write down.

## 2. WHAT COULD MAKE IT ACTIVE — the candidates, cheapest first

Each is one window leg (§6) in a FRESH host process, measured the same way: the photo before and after (policy, active, key and main windows, the frontmost process, task role, timer lateness, the screen), the request's own return, `isActive` polled for up to 4 s, then the focus check in three window kinds (a plain titled window, a non-activating panel, a window that claims key), and WindowServer's own reason read from the system log for the leg's minutes.

| # | Candidate | Road | Expected, before it runs |
|---|---|---|---|
| L0 | nothing (the baseline) | — | inactive, no key window, the terminal frontmost |
| L1 | `NSApp.activate()` | in-process | REFUSED — "activation count being 0" (VX-1151's call, repeated; high confidence) |
| L2 | `NSApp.activate(ignoringOtherApps: true)` | in-process | REFUSED — the flag is ignored since macOS 14 (documented) |
| L3 | `NSRunningApplication.current.activate(options: [.activateAllWindows])` | in-process | returns true (the request is SENT), then REFUSED |
| L4 | activation policy `.accessory` → `.regular`, then both activates | in-process | REFUSED — the forums report this trick working for some menu-bar apps; the count-0 rule is not about policy (medium) |
| L5 | `NSWorkspace.openApplication(at: <its own bundle>, activates: true)` | in-process, through LaunchServices | UNKNOWN (low confidence either way). Guarded: runs only if LaunchServices lists exactly this pid for the bundle id at this path, else SKIPPED; a second instance would be announced by pid |
| O1 | System Events `set frontmost of (first application process whose unix id is <host pid>) to true` | outside — the walk kit's own line (`keys.sh`, `click.sh`), an Accessibility client | UNKNOWN — the walk uses it only on apps that were frontmost at launch; no source tests it on a never-activated app since macOS 14 (EXTERNAL: none found). 50/50 |
| O2 | `open <the host's .app path>` from the orchestrator's shell | outside — LaunchServices, with the terminal as the responsible process | UNKNOWN, medium — Apple DTS (macOS 26): `open` from a frontmost Terminal "does work most of the time"; risk: LaunchServices could start a second instance (precondition and post-check in §6) |

There is no separate launch-side candidate: no `xcodebuild` or `.xctestrun` knob is known (§1c), and an activation at the app's launch is L1–L4 earlier — the measured launch-time denial ("presents 0 windows") says the earliest moment fares no better.

## 3. WHAT AN ACTIVE HOST WOULD COST

### 3a. Suites written against the inactive host (TRACED inventory; outcomes are READINGS until leg F)

- **The fact's pins and workarounds.** `WindowsTests` (header: "this host never makes a window key … these pins POST `didBecomeKey`"); `TwoWindowMountTests.twoWindowsMountExactlyOneDetailAndOneCommandHandler` asserts "Nothing has been key yet (this host never makes a window key on its own — measured): the FALLBACK decides" and its harness "registration order decides while nothing has been key" — in an active host AppKit would post real become/resign-key notifications as windows order and close, and the registry's sticky key could move under the pin. `QuickEntryLaunchFocusTests` ("This host never makes a window key"; its rig calls `makeKeyAndOrderFront` and simulates the key moment itself — in an active host the window is key at mount, before the pin's own moment, the order its red-on-old cell depends on). `SidebarSearchFieldTests`' `KeyedTestWindow` (harmless either way).
- **Premise guards keyed on `NSApp.keyWindow`.** `LibraryWhenGridKeysTests` (`:414`, "the parent is key (or the inactive host has none)"), `VX347CommitLeavesMountTests.deliveryWindow` (`:223`) and `CommentTextAreaTests.deliveryWindow` (`:668`) stop by name when the key window is "the host app's own". In an active host the key window after a test window closes is whatever AppKit picks next — plausibly the host's own "Running tests" window — so these would fail their premise.
- **Breadth.** 178 test files call `makeKeyAndOrderFront` (84 call `orderFront`). Today that orders a window in and makes nothing key; in an active host each makes its window key for real, and AppKit's key machinery — become/resign-key notifications, first-responder hand-offs on resign, the app's own `windowDidBecomeKey` readers (`WindowRegistry`'s reporter, `CommentPanelKeys`) — runs in suites calibrated where it never ran. Only a run measures it; a whole-target run in an active host is the full answer, leg F's slice the first.
- **Eleven suites already take key without activation** through a `.nonactivatingPanel` panel (`TakesSlotDragTests`: "it takes key without the test host activating") — the files `MCPSharedIconClickTests`, `ReadLandingTests`, `CanvasDragTests`, `BlocksWorkbenchFaceTests`, `IndexClickCaretTests`, `ReadNoteHeightsTests`, `ReadModeTests`, `ReadNoteLandingTests`, `IndexTierMetricsTests`, `CanvasArrivalTests`, `TakesSlotDragTests`. They should work either way (documented).
- **The app's own became-active hook runs in the host** (TRACED): `applicationDidBecomeActive` → `sanitizeWindowFrames()` clamps every visible window larger than its screen at the activation moment, and `calmAsks.noteActive()` writes `daysOfUse` / `lastUseDay` into `UserDefaults.standard` — in the host, the `io.lduarte.Variorum.debug` domain, the dev-store Debug app's own defaults (a day of use counted for the dev app). `BecameActiveSync` asks the services for a round; the host has none.

### 3b. Her keyboard focus (TRACED from the walk kit; MEASURED pattern from the log)

An active host is the frontmost app: her keystrokes, the menu bar and ⌘-shortcuts go to it for as long as it stays active — a ⌘Q quits the host mid-run ("Restarting after unexpected exit"), a ⌘Tab deactivates it mid-run into a mixed state, typing lands in whichever test window holds the keyboard. When the host quits, the front returns to the app before it (MEASURED: the `SETFRONT … oldFrontPid=<quitting app>` lines at each walk app's quit). The walk kit's author check (`Tools/WalkKit/guard.sh --author`: her real app absent and HID idle ≥ 2 s) is run before EVERY act for this reason; one check at the start of a 55-minute whole-target run cannot cover her arriving during it. The inactive host already takes keyboard focus briefly through the key-thief road (§1d.3) — that cost exists today.

### 3c. The pointer-injection class (TRACED; the KnownIssues archive's row 85)

`BlocksWorkbenchFaceTests`, `CanvasBankHostedTests` (in `CanvasBankTests.swift`), `TakesSlotDragTests`, `ReadModeTests` (and `CanvasDragTrackingTests`, in `CanvasDragTests.swift`) synthesize mouse events through `NSApp.sendEvent` and pump `NSApp.nextEvent(matching: .any, …)`, which also dequeues real events the system delivered to the host; they go red when someone uses the machine during the run and were 3 of 3 green with HID idle. An inactive host receives the real pointer only over its own windows; an active one also owns the keyboard and the menu bar, so real input has a larger door in (READING). With nobody at the machine the difference should be nil (READING — leg F includes two of them, idle). Their rule — nobody at the machine during the run — stands either way.

## 4. THE OPTIONS FOR HER (not chosen here — what each buys)

- **(a) Leave the host as it is.** Live walks of the Debug app (with a DEBUG trace where a timing matters, VX-1151's `PageMoveTrace` shape) stay the evidence for anything that depends on activation, a key window or the live ordering; a hosted pin of such behaviour says in its doc which shape it measures. Buys: nothing changes in 178 suites; no new flake class; her keyboard never taken. Costs: a hosted pin can pass while the live app differs (VX-1151's W-3), and each such case needs a walk.
- **(b) The stage road brings the host forward from outside, for NAMED runs only** — O1 or O2, whichever the window shows works, run by the stage holder after the author check, for a targeted run that asks for an active host; never for the whole-target gate. Buys: an honest active-host shape for the pins that want it, no product or harness code. Costs: the §3a suites must not be in such a run (or must be shown to hold there — leg F); her keyboard during it.
- **(c) A test-side helper for focus-dependent pins** — a non-activating panel or a key-claiming window, which already exist in 13 suites — only where leg 0 shows a SwiftUI focus request lands and reports there. Buys: key-window behaviour without activation, no outside act, safe in the whole-target run. Costs: still not the live app's state (an active app with a main and key window); it cannot reach orderings that are not about key status.
- **(d) An activated lane**: a small, named set of suites (the focus- and landing-sensitive ones) run in an activated host by the stage road of (b), alongside the ordinary inactive whole-target gate. Buys: both shapes measured, each where it belongs. Costs: a second lane to keep, the §3b care each time.

**What the evidence supports so far:** the system refuses the in-process road by design (MEASURED + documented), so any fix is an outside act or a test-side stand-in, not a code change in the app; whether an outside act works on a never-activated host is unknown until O1/O2 run. **Whether an active host would change any red the sitting cares about is NOT SHOWN:** VX-701's pin HELD thirteen of thirteen in this inactive host (VX-984), so inactivity alone does not red it; and W-3's mechanism (an observation delivered before a continuation) was never measured in an active host, because no host was ever activated. Those two are the first things an activated lane would be pointed at.

## 5. THE PROBE (throwaway; never committed — the ignored `App/Variorum/VariorumTests/scratchpad/` of `~/dev/variorum-vx-1233-front`, and its DerivedData)

Two files (sha256): `ZZFrontProbeTests.swift` `a5db8599911b6357b325da39213f8a8fcf9df573c78dc3b1ad9e59168448cb39` · `AAAZZFrontHold.swift` `1877af9aa0d95c3593b6a420fbec12db13fb666bc133a2127c9802e60f752dba`. Every line printed starts `FRONT|HH:mm:ss.SSS|`. Every test passes; the verdict is the `VERDICT` line (a leg without one is a missing verdict).

- **The photo** (`PHOTO <label>`): pid, ppid and the parent as an app; `NSApp.activationPolicy`, `isActive`, `isHidden`; the running-app record (active, policy, owns the menu bar, launch date known); the frontmost app and the menu-bar owner (pid and bundle id); the key and main windows; every window (class, size, visible, key, main, can become key or main, level, occluded, on the active Space); the task's role (`TASK_CATEGORY_POLICY`), the main thread's QoS, darwin-background, `NSAppSleepDisabled`, thermal state; the session (on console, screen locked); the environment's variable NAMES only (XC, DYLD, …); the screen front to back (layer-0 window count, the frontmost window's owner, other apps' windows above the host's first); five 50-ms `Timer`s' and five `asyncAfter`s' lateness.
- **The focus check** (`ARM <leg>/<kind>`): a SwiftUI view with two text fields inserted AFTER the window is up (as the find bar is) — a decoy first in the key-view order, the target second with `.focused` and `.onAppear { target = true }` (the find bar's exact road) — in three window kinds: `plain` (titled `NSWindow`, `makeKeyAndOrderFront` — what 178 files do), `panel` (`.nonactivatingPanel`, `becomesKeyOnlyIfNeeded = false` — the eleven suites' road), `claimsKey` (`isKeyWindow` overridden true — `SidebarSearchFieldTests`' road). Up to 40 turns (the find pin's turn: layout, display, a 20-ms pump, a yield, a 20-ms sleep). Verdict per kind: `LANDED+REPORTED` (the field editor on the target AND the binding reported true), `LANDED-NOT-REPORTED`, `REPORTED-NOT-LANDED`, `NEITHER`, with the responder story by turn.
- **The legs as suites** (each a top-level type, so each leg is one fresh host): `ZZFrontLeg0BaselineTests` · `ZZFrontLeg1ActivateTests` · `ZZFrontLeg2IgnoringOtherAppsTests` · `ZZFrontLeg3RunningAppTests` · `ZZFrontLeg4PolicyFlipTests` · `ZZFrontLeg5LSSelfOpenTests` · `ZZFrontLeg6OutsideTests` (prints `READY pid=…`, waits up to 120 s for the outside act). Every activation leg ends with `NSApp.deactivate()` if it got active, so the front returns at once (`RELEASE` line).
- **The hold** (`AAAZZFrontHoldTests`, its file sorting before every suite file): waits up to 120 s for the outside act, then returns WITHOUT deactivating, so the suites selected after it in the same run execute in an active host (leg F).

## 6. THE WINDOW PLAN (every leg runs the prebuilt products with `test-without-building`; no build, no source or scheme edit in the window)

**The products:** `~/dev/variorum-vx-1233-front` at `83e793193` (main's code) plus §5's two files; `build-for-testing` (scheme `Variorum`, `platform=macOS`, `-configuration Debug`, `-derivedDataPath DerivedData/vx1233-front`) **TEST BUILD SUCCEEDED** 21:18 on 2026-12-05 (one earlier attempt stopped on the probe's own compile error — `RunLoop.run(until:)` from an async context — fixed in the probe); the probe's symbols in the built `VariorumTests` binary; the run description `DerivedData/vx1233-front/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`, `InProcessParallelizationEnabled = false`. `git status --porcelain` empty.

**Preconditions at the GO:** zero Variorum instances by path (`pgrep -lx Variorum`; `pgrep -lf "MacOS/Variorum$"`) — leg L5's guard and O2 both need the host to be the ONLY process with its bundle id, so the dev-store Debug app now up for her look must be quit (by her, or as the orchestrator's walk rules allow); `uptime` and every other `xcodebuild` / `swift-frontend` recorded (no other build running — the other investigators' included); the `.ips` count; the display awake; nobody at the machine (`Tools/WalkKit/guard.sh --author` exits 0) before EVERY leg from L1 on — any of them could take the front.

**The command shape, every leg** (zsh, from `~/dev/variorum-vx-1233-front/App/Variorum`; `W` a fresh scratch folder; each leg is short — L0–L5 ≈ 25–40 s each with the launch — so a foreground call is fine; L6 and F follow the setsid road below):

```
X=DerivedData/vx1233-front/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
leg() {  # leg <name> <TypeName>...
  local name=$1; shift; local only=(${@/#/-only-testing:VariorumTests/})
  local t0=$(date '+%Y-%m-%d %H:%M:%S')
  xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' \
    -resultBundlePath "$W/$name.xcresult" "${only[@]}" 2>&1 | tee "$W/$name.log"
  print -r -- "xcodebuild exit: ${pipestatus[1]}"
  ../../Tools/assert-tests-ran "$W/$name.xcresult" "$W/$name.log" --expect-at-least 1
  /usr/bin/log show --style compact --start "$t0" --end "$(date -v+5S '+%Y-%m-%d %H:%M:%S')" --predicate \
    '(process == "WindowServer" AND (eventMessage CONTAINS "Rejecting the request" OR eventMessage CONTAINS "Denying the request" OR category == "Focus")) OR (process == "launchservicesd" AND eventMessage CONTAINS "SETFRONT") OR eventMessage CONTAINS "BringFrontModifier"' > "$W/$name.syslog"
  grep -a '^FRONT|' "$W/$name.log" || xcrun xcresulttool get log --type console --path "$W/$name.xcresult" | grep 'FRONT|'
}
```

**The reading:** the `FRONT|` lines (`VERDICT`, `PHOTO`, `ARM … FOCUS`), and the leg's `.syslog` — WindowServer's own reason (`Rejecting … activation count`, `Denying …`, a `SETFRONT` naming the host, key-thief episodes).

| Leg | Selection / act | Length | Predicted, before it runs |
|---|---|---|---|
| **L0** — the baseline | `leg L0 ZZFrontLeg0BaselineTests` | ≈ 30 s | `active=false`, `policy=0` (regular), the frontmost app the terminal, `keyWin=nil`, the host's "Running tests" window visible, neither key nor main. Task role and timer lateness: no prediction worth writing (the first measurement). Focus: `panel` key=true (documented) and `LANDED+REPORTED`; `claimsKey` `LANDED+REPORTED`; `plain` key=false and **`LANDED+REPORTED`, medium confidence** (VX-984's HELD cases) — a `NEITHER` or `LANDED-NOT-REPORTED` would say SwiftUI's reflection needs a key window, and VX-701's HELD runs then had one (a key-thief window), which INV-701 would want to know. The `.syslog`: one "presents 0 windows" denial at launch; key-thief episodes for the `panel` arm. |
| **L1** | `leg L1 ZZFrontLeg1ActivateTests` | ≈ 35 s | `REQUEST … NSApp.activate()`, `VERDICT … active=false after ~4000 ms`; `.syslog` "Rejecting the request for pid … activation count being 0 … window count = 1". High confidence (VX-1151's run, repeated). Focus as L0. |
| **L2** | `leg L2 ZZFrontLeg2IgnoringOtherAppsTests` | ≈ 35 s | As L1 — refused (the flag is ignored, documented). High. |
| **L3** | `leg L3 ZZFrontLeg3RunningAppTests` | ≈ 35 s | `returned true` (the request sent) and still `active=false`, refused in the `.syslog`. Medium-high. |
| **L4** | `leg L4 ZZFrontLeg4PolicyFlipTests` | ≈ 35 s | Both policy calls `true`; refused. Medium. (The Dock icon and menu bar flicker once — the host's own.) |
| **L5** | `leg L5 ZZFrontLeg5LSSelfOpenTests` | ≈ 40 s | `GUARD L5 instancesOfThisBundleID=[<pid>*SELF] urlMatch=true`, then UNKNOWN — refused (low confidence) or `active=true` with a `SETFRONT` naming the host. **If a `SECOND-INSTANCE` line prints**, the orchestrator stops that one pid (by identity) and records it. |
| **L6 + O1** — System Events | start `leg L6o1 ZZFrontLeg6OutsideTests` in its own session (perl `POSIX::setsid`); poll until the host exists (`pgrep -f "$PWD/DerivedData/vx1233-front/Build/Products/Debug/Variorum.app/Contents/MacOS/Variorum"` — exactly one pid, and no other Variorum by path) and ~10 s have passed (or `READY` shows in the log); then `../../Tools/WalkKit/guard.sh --author` (stop on any non-zero exit) and `osascript -e "tell application \"System Events\" to set frontmost of (first application process whose unix id is $HOSTPID) to true"`; poll the log for the run's end | ≈ 1 min | UNKNOWN, 50/50. Success reads `VERDICT L6 active=true after <n> ms frontmost=<pid>*SELF`, a `SETFRONT` for the host in the `.syslog`; then the focus matrix in an ACTIVE host (`plain` key=true) and `RELEASE … active=false frontmost=<the terminal>`. Failure reads `active=false after ~120000 ms`, and the `.syslog` gives WindowServer's reason. |
| **L6 + O2** — `open` (ONLY if O1 fails) | as L6+O1, the act `open "$PWD/DerivedData/vx1233-front/Build/Products/Debug/Variorum.app"`; right after it, `pgrep -lf "MacOS/Variorum$"` must list exactly the host | ≈ 1 min | UNKNOWN, medium. A second instance (a Debug app on the dev store, launched by LaunchServices) is stopped by its one pid and recorded. |
| **F** — the activated slice (ONLY if L5, O1 or O2 activated) | control first: `leg Fctl TwoWindowMountTests WindowUnmountTests QuickEntryLaunchFocusTests SidebarSearchFieldShellTests LibraryWhenGridKeysPopoverTests VX347CommitLeavesMountTests CommentTextAreaMountedTests TakesFindBoardTests TakesSlotDragTests BlocksWorkbenchFaceTests` (foreground, ≈ 3–4 min); then the same list with `AAAZZFrontHoldTests` FIRST in the selection, started by setsid, with the act that worked (O1 or O2) once `HOLD READY` shows or ~10 s after the host exists, the author check before it | ≈ 4–5 min each | **Control: GREEN** (each is green in today's gates; `TakesFindBoardTests` with its one known issue). **Activated:** `VERDICT HOLD active=true`, then — READINGS, one per §3a row — `TwoWindowMountTests` red or green on its "nothing has been key yet" premise; `VX347CommitLeavesMountTests` / `CommentTextAreaMountedTests` / `LibraryWhenGridKeysPopoverTests` failing their key-window premises where AppKit picks the host's own window; `QuickEntryLaunchFocusTests`' red-on-old cell changed; `TakesFindBoardTests` green; the two pointer-injection suites green with the machine idle. Read the log's suite order to confirm the hold ran first. Her keyboard is the host's for these minutes. |

**At the end of every leg:** zero instances by path; `git status --porcelain` empty in the build tree; the `.ips` count; Problem Reporter not up; the front back on the terminal (`/usr/bin/log … SETFRONT`, or the next leg's photo); logs, bundles and `.syslog` files kept in the scratch folder for the record. **Whole window:** L0–L5 ≈ 4 min, L6 ≈ 1–2 min, F ≈ 8–10 min if it runs — about 15 minutes of exclusive stage at most.

**What I need from the orchestrator:** (1) the GO for L0–L6 (≈ 6 min); (2) whether O2 may run if O1 fails (its second-instance risk); (3) whether F runs if anything activates (it is the only measured answer to question 3, and it holds her keyboard for ≈ 5 minutes).

## 7. FOOTPRINT (for the cleanup; nothing here is tracked)

- **Worktree created by INV-FRONT:** `~/dev/variorum-vx-1233-front` (detached at `83e793193`, never committed to). Remove with `git worktree remove --force` once the window's legs are read (it holds the probe and its DerivedData).
- **DerivedData:** `~/dev/variorum-vx-1233-front/App/Variorum/DerivedData/vx1233-front` (3.2 GB).
- **Probe copies:** §5's two files in that tree's ignored `App/Variorum/VariorumTests/scratchpad/` only.
- **Not INV-FRONT's:** every other `~/dev/variorum-vx-1233*` tree and its DerivedData.
- **Scratch:** the three build logs and the system-log extracts read in §1 (session scratch, not in the repo).
