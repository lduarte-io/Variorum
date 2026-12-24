# VM-297 — a measuring build of the phone's editor (never merged)

**STATUS: OPEN — kickoff 2026-12-24. NEVER MERGED: no pull request, no closeout into main; this branch stays a branch.**

Ticket VM-297 (under VM-271) · Branch `vm-297-phone-editor-measuring-build`, from commit `6408d89d6` · Worktree `~/dev/variorum-vm-297` · the Pro · /architect-phase (Fable orchestrates; Opus implements and cold-reviews, one at a time).

## FOR A LATER READER

Kept current; everything below it is the working record.

- **What this is.** One Debug build of the phone app that measures today's phone editor for the design work on VM-271. It records what the keyboard asks the editor and what the text storage receives, on made-up notes only, and carries three probes, each behind its own switch and off by default. It changes none of the editor's rules and repairs nothing.
- **Where it stands (2026-12-24 15:33).** Kickoff and preflight done. The stage coordinator has acknowledged the identity and entitlements lines (D-3) and the start (D-1, Road A). The specification is section 6, the two units section 7, the rules for every brief section 8. No code yet: the first builder starts on unit A.
- **Its limits** are section 1. The three conditions there bind every commit on this branch.

## 1. What this build is, and its limits

1. **A measuring build only.** Debug, made-up notes only, never shipped, never merged. The recording and each of the three probes sit behind their own switches, all off by default.
2. **No rule of the editor changes and nothing in today's phone editor is repaired,** even where a fix looks small. No riders: the open tickets near this code are not taken.
3. **Three conditions, at her choice of 2026-12-24, under which this build runs beside the one `Sync/`-touching effort (VX-1334):**
   - the branch is never merged;
   - no test account and no contact with any server: the build signs in to nothing and reaches no sync, account or other server;
   - nothing in the protection code or the sync code changes.
   The moment one would stop being true the work stops, and it does not go on without her word.
4. **How the third condition is read here (the stage coordinator's reading, taken as binding):** no line of `App/Variorum/Shared/AppBootstrap.swift` changes, and nothing under `App/Variorum/Shared/Protection/`, `Sources/VariorumCore/Protection/` or `Sources/VariorumCore/Sync/`. A line that decides where a key is kept at launch counts as protection code whichever folder it is in, so a change to such a line needs her own yes to that line.
5. **A different app from hers, shown before any install is asked of her:** an identity, a name, an icon and storage of its own; a mark that stays on screen; no shared keychain group; nothing written that travels. Shown first on a simulator beside a stand-in for her app, then read from the signed device build's own entitlements.
6. **Her phone.** Nothing is installed on it, launched on it, done to it over the cable or removed from it without her explicit go for that act.
7. **The twelve words** a fresh library shows are never captured, printed, logged or saved, on a simulator or on her phone, made-up library or not.
8. **No schema change, no operation change.**

## 2. Binding principles (the constitution, P-1 … P-9, copied verbatim from the /architect-phase skill)

- **P-1 — One capability registry.** Every user-facing act is declared
  exactly once: verb, scope (block/take/post/book), per-mode availability
  rule, its doors (menu / context / bar / shortcut / palette), and its
  refusal copy. Surfaces render their doors FROM the registry; gating is
  data, never per-view if-statements. A registry-walk test asserts every
  declared door exists and every rendered door is declared. This kills the
  D3/D4 class structurally — the capability matrix stays green by
  construction instead of by audit.
- **P-2 — Fire-and-DO (R115).** A rendered door either performs the act —
  including any mode-switch choreography, done visibly for the user — or
  delivers the operations layer's real refusal. A door that can never act in
  its context isn't rendered. Lecture-and-redirect is retired.
- **P-3 — One text surface, one liveness authority.** ONE TK2 surface
  component (live + read modes; one measurement brain — the width-gated
  remeasure; the shared canary) that every pane composes; the live editor
  core's identity machinery (`BlockRangeIndex`, crystallization) becomes its
  live mode, not a sibling implementation. "What text does this pane show,
  and is it live" is answered by ONE pure, unit-tested authority
  (`PaneTextAuthority`); views never re-derive it. Its invariants stated as
  code: exactly one live pane; the live pane is buffer-authoritative; read
  panes are projection-authoritative once caught up.
- **P-4 — Broadcasts carry signals, never decisions.** NotificationCenter
  may announce that something happened (mode changed, post opened); no
  listener derives business state or availability from a broadcast, and no
  flow's correctness depends on broadcast ordering. Cross-feature flows
  route through composition. (Stage 0's survey enumerates today's
  notification bus; Stage 1 disciplines it.)
- **P-5 — The friction doctrine (R116).** Repeated pushback against a rule
  marks an under-architected feature. The response is never another patch:
  write the feature's DESIGN MEMO — intended behavior whole, edge cases
  enumerated on paper, refusal wordings, undo story — get the author's
  rulings on the product-flavored edges, then build to the memo. Happy path
  ships first, but the edges are *decided at design time*, not discovered by
  the author. First two memos owed: **merge** and **the W ceremony**.
- **P-6 — The tutorial is the executable spec (R113).** The guided tutorial
  flow is the contract for every happy path. It stays green — automated
  where the harness allows, screenshot-walked otherwise — and any change
  that breaks a tutorial step is a regression by definition.
- **P-7 — Find bugs before she does.** Every layer keeps a proactive
  harness: the ops-layer soaks (exist), the board/view-model invariant soak
  (Stage 1), the registry walk (P-1), the per-batch scripted screenshot
  walkthrough. Red-on-old stays absolute: no bug-class fix without a pin
  that fails on the pre-fix code.
- **P-8 — Standing law, consolidated.** P1–P3 performance invariants bind
  the rebuilt layer exactly as they bind the substrate (invalidation ∝
  realized rows; one live editor; virtualized long views). Overlays, never
  rendering attributes. Chrome `fixedSize` texts always carry a `lineLimit`
  (the b6dae25 class). `Theme/VoiceControls.swift` is THE chrome vocabulary.
  Complexity lives in the store; restraint lives in the UI.
- **P-9 — No god objects in the frontend either.** A view model mixing
  board layout, text authority, and gesture routing splits by concern
  (`TakesViewModel` at 890 lines is the standing counterexample). Same
  hygiene rule as the substrate, applied where it was being waived.

How they apply to a build that only measures: P-3 (one text surface, one liveness authority) and P-8 (performance law) bind the instrumentation — it adds no second liveness mechanism, no rendering attribute, and its cost is measured and stated. P-7's red-on-old does not arise: no bug-class fix is made here. P-1, P-2, P-5, P-6 and P-9 bind in the ordinary way wherever a probe adds a door: each probe's door is rendered only when its switch is on.

## 3. Preflight record

Complete 2026-12-24, by the orchestrator, none of it delegated.

- **Read whole:** CLAUDE.md and its loaded canon (CoreDescription, OverallModel, AppSpec); the master plan with its in-flight table; `notes/plans/workflow-transition-2026-10-06.md`; `notes/TICKETS.md` (the snapshot of 2026-12-24 15:25); `notes/SessionResiliencyProtocol.md`; `notes/TEXTKIT2_NOTES.md`; `notes/SyncSpec.md`; `notes/CastleRules.md`; `notes/SurfaceContracts.md`'s sections The app, The note and Doors to the outside.
- **Read by search:** `notes/QUESTIONS.md` (the phone editor, the edit trace, the keystroke fence #280, the VM-24 bundle #282, the build's identity).
- **Not read, and why:** `notes/OperationContracts.md` (no operation changes; AppSpec §9's lines are loaded); `notes/MCPSpec.md` (the door is not touched); SurfaceContracts' Library and Bookcase sections (not touched).
- **Code read by the orchestrator for D-1 to D-3:** `AppBootstrap.swift` 1–547 and 1548–1612; `ProtectionSystem.swift`, `ProtectionKeychain.swift`, `StoreLocation.swift`, `VariorumMobileApp.swift` whole; `RoadInputs` and the test harness in `ProtectionOpenRoad.swift`; `createLibrary` in `DeviceActs.swift`; the head of `ICloudAppleKeysLeaf.swift`; the phone target's build settings in `project.pbxproj`.
- **Overlap with the in-flight table:** VM-271's design record (`~/dev/variorum-vm-271`) is read-only to this build and is not touched; VM-296 touches the capture box and nothing under the phone's Write feature; VX-1334 holds the one `Sync/` place and this build changes nothing there (section 1.3).

## 4. Design notes

### D-1 — the app's start: a key kept in memory without changing the protection code (settled by reading; to be shown by a run)

**The need.** The phone app's entitlements list two keychain groups: the app's own and a shared one (`VariorumMobile.entitlements`). Creating a library writes a key into the shared group as a synchronizable item (`ICloudAppleKeysLeaf.addAppleKey`, through `ProtectionKeychain.base(… residence: .synchronizable)`). A measuring build must write nothing that travels, so it carries no shared group.

**Dropping the group alone does not work.** `ProtectionExecutor.createLibrary` calls `try leaves.apple.addAppleKey(apple, libraryID: libraryID)` (`Sources/VariorumCore/Protection/Executor/Acts/DeviceActs.swift:135`) with no catch. Without the group the write is refused by the system, the call throws, and no library is created.

**What the code offers as it stands.**
- `ProtectionSystem.init` takes the Apple-keys leaf as a parameter (`apple:`), and the vault leaf (`vault:`); the app's own composition (`ProtectionSystem.live`, called from `RoadInputs.live`) passes neither, so it gets the iCloud leaf.
- `AppBootstrap` stores its road inputs privately and sets them in its two initializers only. The app's initializer (`init(variant:launch:)`, line 227) composes `RoadInputs.live` at line 258. The other, `init(testStoreURL:protectionRoad:)` (line 275), is handed a composed system (`ProtectionRoadTestHarness`) and is marked test-only.
- An extension in another file cannot set the road inputs: a convenience initializer must delegate to one of those two.

**So there are two roads, and only two.**

*Road A — a start of its own, in a file of its own; no protected file changes.* A new file, compiled into the measuring build only:
1. an Apple-keys leaf kept in memory (a conformer to the core's `AppleKeysLeaf`; the test targets' `InMemoryAppleKeysLeaf` is the model);
2. `ProtectionSystem(scope:places:syncKeys:apple:session:vault:)` through its existing initializer, with that leaf, and with the existing `UnreachableVaultLeaf` as the vault, so the protection core has no road to a server;
3. `AppBootstrap(testStoreURL:protectionRoad:)` with the store's own address and an opener that calls the core's `AppDatabase.openStore(at:custody:)` with the key in hand;
4. one changed line at the phone's app entry (`VariorumMobileApp.swift:59`), which today reads `AppBootstrap()`.

What Road A costs in likeness to today's app, beyond the key in memory, because that initializer was written for tests:
- it skips installing the open database as the app's ambient one, and the owner identity (`AppBootstrap.swift:482–501`); the new start installs both itself, through the same public calls, once the library is open and before the shell is shown. Whether that order holds in a launched phone build is unknown until a run shows it: a dependency read of the database before the install would open a second, default store and say so in the log;
- the store-open step is typed again in the new file, because the app's (`openStoreOffMain`, `prepareStoreDirectoryProtection`) is private to `AppBootstrap.swift`: about 25 lines, including the pick of the store folder's file-protection class;
- one protection system for the life of the process, where the app composes a fresh one at each open;
- the sign-in authority is in memory and signed out (which this build wants);
- the passphrase reminder's schedule and the plain-text export switch read the tests' settings domain;
- the opt-in that points a Debug build at the real store is never read: that initializer fixes the dev store, and `StoreLocation.resolve()` has one caller in the app, the default argument at `AppBootstrap.swift:227`.

*Road B — one line of `AppBootstrap.swift`.* Line 258, before: `roadInputs = RoadInputs.live(variant: variant, auth: auth, syncKeys: syncKeys)`. After, in the measuring build only: the same call replaced by one that takes the road inputs from a new file, which composes the same system with the key kept in memory. Everything else of the app's start stays the app's own (the install, the open, a fresh composition at each open). It is the closer copy of today's app. **It is not taken: it changes a line that composes protection, which condition 3 as read in section 1.4 does not cover.** It would need her own yes to that line.

**Decision (2026-12-24):** Road A is built and shown on a simulator. If the run shows it cannot work, the work on the start stops there and Road B's exact line goes to her.

**After a kill.** The memory leaf is empty at the next launch, so the library opens through the on-device road (the silent custody item: device-only, in the app's own group), and the open then makes a fresh key into the memory leaf again (CastleRules rule 8; `ExecutorRepairs.swift:153–157`). That reopening is the proof owed, and the write it makes to the library's protection record at each launch is one of the listed differences from today's app.

### D-2 — the provisioning profile (read on the Pro, 2026-12-24 15:26)

An iOS team wildcard profile is installed on the Pro (application identifier `<team>.*`, keychain groups `<team>.*`, one provisioned device, valid into July 2027). No profile for the phone app's own identifier is installed, so the wildcard is what signs today's phone builds. A new identifier is therefore covered with nothing new registered, provided that one device is her phone: to be confirmed against the Mac's own list of known devices before any signed build. The profile allows the shared group; what the measuring build claims is read from its own signed entitlements.

### D-3 — the identity and the entitlements: the exact lines (acknowledged by the stage coordinator on 2026-12-24, before 15:29:34, the stamp of the commit that first recorded it)

- `App/Variorum/VariorumMobile.entitlements`: **unchanged, byte for byte.**
- A new file, `App/Variorum/VariorumMeasuring.entitlements`, whose `keychain-access-groups` array holds the app's own group only: `$(AppIdentifierPrefix)$(PRODUCT_BUNDLE_IDENTIFIER)`. The shared group's line is absent.
- `App/Variorum/Variorum.xcodeproj/project.pbxproj`, target `VariorumMobile`, configuration **Debug only** (the Release configuration is untouched):

| Setting | Before (at `6408d89d6`) | After |
|---|---|---|
| `CODE_SIGN_ENTITLEMENTS` | `VariorumMobile.entitlements` | `VariorumMeasuring.entitlements` |
| `PRODUCT_BUNDLE_IDENTIFIER` | `io.lduarte.VariorumMobile` | `io.lduarte.VariorumMeasuring` |
| `INFOPLIST_KEY_CFBundleDisplayName` | `Variorum` | `Measuring` |
| `ASSETCATALOG_COMPILER_APPICON_NAME` | `AppIcon` | `MeasuringIcon` |
| the compile flag | (none of its own) | `MEASURING_BUILD` added. If it goes in through `SWIFT_ACTIVE_COMPILATION_CONDITIONS`, the value keeps `$(inherited)`, or the target loses `DEBUG` and with it the dev store's fence |

- **The check both the builder and the reviewer run, every batch:** `git diff --name-only 6408d89d6 <tip>` names no file under `App/Variorum/Shared/Protection/`, `Sources/VariorumCore/Protection/` or `Sources/VariorumCore/Sync/`, and neither `App/Variorum/Shared/AppBootstrap.swift` nor `App/Variorum/VariorumMobile.entitlements`.
- No custom build configuration is added (CLAUDE.md, Commands): the measuring build IS this branch's Debug configuration of the phone target.
- Nothing is registered with Apple and nothing goes on her phone without her own go for that act.

### D-4 — what the rows that time the library's writer need from the start (2026-12-24)

Rows 1c and 1h (section 6.6) time the road from a key to the library's write and back. They count as readings of today's editor only if these three are confirmed in this record after the first simulator run, each with what was run:

- (a) once the library is open, the write road is today's code unchanged: the same store file on disk, encrypted, opened by the same core call with the same file-protection class; the same pool, operations and save coordinator;
- (b) the late install lands before any editor can exist: no note screen can be built while the database is not yet installed;
- (c) the made-up library and its seeded notes survive a kill and a relaunch. If a relaunch cannot reopen the library, seeding must be one tap and the steps must say what to do after a kill.

Beside every timing the record says two things that are not this build's to remove: it is a Debug build, so the editor's Debug-only audits run at each key (which ran, and their cost per key where it can be measured); and it is signed out, so no real sync round ever holds the writer.

For the pass that backgrounds the app with a completion showing, the record stamps the backgrounding, the leaving save and any lock, and says whether the build locks its library on backgrounding.

### D-5 — the made-up catch-up (probe 3): two roads, the second certain

1. **Made-up rows through the unchanged apply road, locally.** `SyncTransport` and `SyncKeyProviding` are public protocols the engine is handed, so an in-process transport and a made-up key provider in the measuring build's own files could feed made-up rows through `SyncEngine`'s pull and its one apply transaction with no server and no line of `Sync/` changed. Nearer to a real catch-up. Not yet shown to be reachable: the builder reads the engine's seams (the account-binding gate, the key proof, the lockstep check) and reports before building it.
2. **A plain hold of the writer for a known time.** One write transaction held open through the same pool. Certain. It measures how a held writer feels, not what sync does, and every reading taken under it is labelled so.

Either way the record marks exactly when the writer was entered and released. Road 2 is built first; road 1 only if the builder's report shows it fits inside section 1's limits.

### D-6 — the twelve words at a first launch

On the phone a fresh library's first launch shows the words card (`AppBootstrap.State.newLibraryWords`; title "Your twelve words", one button, "I've written them down") before the shell. The build changes no protection face and seeds nothing past the card.

- **On her phone:** she taps the card's button herself, on the made-up library. Her steps say so in plain words.
- **On a simulator:** the card is passed inside the test framework by a driver that finds the button by its label and presses it, takes no screenshot and no snapshot of the screen's tree, attaches nothing, with screen recording off, as the first run on a fresh device. Held until the question whether her word of 2026-12-24 on the test framework covers this build's simulators is answered.
- The build's own recording logs nothing of that screen: recording starts only inside an open note.

## 6. The specification: what the build is and what it records

### 6.1 The base and the switches

Today's phone editor at `6408d89d6`, its rules unchanged. Every measuring line sits behind the compile flag `MEASURING_BUILD` (D-3) and, at run time, behind its own switch: **Record**, **Probe 1**, **Probe 2**, **Probe 3**. All four are off at every launch until switched on in the build's own Measuring screen (6.5). With all four off the editor runs exactly as today's, with one exception that must be stated and measured: if the listening storage of 6.3 has to be installed when the text view is made, it is installed always and is silent while Record is off.

### 6.2 The record

One record per pass (one of her steps or one editing pass of the storage), numbered, in order:

1. **The header, once per export:** the build's version, number, revision and instrumentation version; the device model, the iOS build, the keyboard, the language and the settings that bear on typing; which switches were on.
2. **Each question the keyboard asks the editor** (`shouldChangeTextIn`), with its range, its replacement and the answer.
3. **Each replacement the text storage receives, one by one,** with its range, old text and new text, beside the pass's first report (`willProcessEditing`) and final report (`didProcessEditing`). A pass that held two replacements is visible as two.
4. **The marked range** at every report, and every call the text view receives about marked text.
5. **The selection** before and after.
6. **The editor's own acts:** the idle mint, a structural act, a repair, a suppressed change.
7. **The page's true difference:** a snapshot of the made-up page before and after the pass, compared, beside what the storage reported.
8. **A count of every change that crossed a block boundary without asking,** with how many changes there were in all, split three ways: shaped like hers (exactly her selection, or a deletion that ends or starts at her caret), not shaped like hers, and cannot be told. One replacement and the same change sent as a deletion and an insertion are never counted differently without the record saying so.
9. **The block index, the visible slot and the card, by id.**
10. **Each save:** its take, the text it expected and the text it wrote.
11. **The library's writer:** asked, entered, committed, replied.
12. **The first correct frame, and the next key.**
13. **After each pass** the note's rows read fresh; and again after leaving and reopening.

It logs the made-up fixture's changed characters and a small window either side of a block boundary, and nothing else: never a title, never text outside a seeded note. Recording is refused in any note the build did not seed. Every timing is labelled as from an instrumented Debug build. What the recording itself costs is measured on the long note (6.4) and stated.

### 6.3 How each replacement is recorded

A text storage subclass that hears its own replace call, installed as the text view's storage with TextKit 2 kept. Three checks are owed under today's editor with its attribute writers running: (1) it is still the text view's storage after every pass; (2) nothing reaches the page without passing it: its record is compared with the page's true difference pass by pass and any miss is counted; (3) what it costs on the long note. The fallback canary must stay quiet. If it cannot be had without leaving TextKit 2, the record says so and item 3 falls back to the page's true difference alone.

The app's own edit trace (`VariorumMobile/Features/Write/MobileEditTrace.swift`) already records each question and each report with positions, lengths and flags and no characters. It is the place to start from; it is not changed in meaning, and the released trace's own door keeps working as today.

### 6.4 The three probes and the fixtures

- **Probe 1:** a button that makes one small change through the text view's own replace call: a same-length change above the caret, a change of length above the caret, or a change at the caret.
- **Probe 2:** on closing the takes sheet, the keyboard and the caret are given back.
- **Probe 3:** the made-up catch-up of D-5, started from the Measuring screen, with the writer's hold marked in the record. A reading taken while the writer was not held says nothing about sync and is marked so.

Fixtures, each copy carrying a fresh marker word of its own, away from the edit, so that a reopened note is known for the right one:

- **T** = `Alpha first paragraph` / `- Bravo second item` / `Charlie last paragraph sable grove`
- **C** = `Alpha one` / `Beta two` / `Gamma three`
- **L** = a note ending in the list line `- Delta first item`
- **P** = two blocks, the upper one locked and the lower one editable
- **Long** = a made-up note of 100,000 words

### 6.5 The Measuring screen

One screen, in the measuring build only, reached from Settings ▸ Diagnostics: the four switches; **Seed** (one row's fixtures at a time, by the row's label); **Reset** (removes every seeded note and clears the record); **Start catch-up** (probe 3); **Export** (the record as one text file, through the share sheet and into the app's own Documents folder). Each of those acts also answers a launch argument, so that it can be done over the cable at her go without a tap. Nothing on this screen reaches a note the build did not seed.

### 6.6 The rows the build must serve

Her steps are counted as budgets on success. Probes are off unless the row says otherwise.

| Row | Fixture | What is done | What the record must show |
|---|---|---|---|
| **S** | T | caret at Alpha's end; ` tomor` slowly; take the grey completion with Space; caret at Charlie's end; Return; `Dog`; Takes once; Done; ` walks` without touching the page; Back; reopen | every pass of the whole task, uninterrupted; where the accepted word went; whether Bravo kept its dash; what Takes answered; whether the keyboard came back; the four paragraphs after reopening |
| **1c** | T × 5 | one copy: caret at the end, Return, Takes at once, Done if it opened, Back, reopen. Four copies: Return, `Dog`, wait for the cue just after the editor's idle moment, Takes, Done if it opened, Back, reopen; one at rest, three with probe 3 holding the writer | stamps: the key, the first save of `Dog`, the idle moment, the request, the writer entered, committed, the block in the index, in the slots, the card |
| **1e** | T × 3, L | probe 1 on: the button's three changes, ten letters typed after each, Back, reopen. On L: Return at the end of the list line, `Echo` at once, Back, reopen | where each next letter landed |
| **1f** | C, P | on C: select from Alpha's start through `Ga` of Gamma, type `New text` without stopping, Back, reopen. On P: caret at the lower block's start, Backspace, `Z`, Back, reopen | the declined change, the editor's own act after it, and every key between the two with where each landed |
| **1a** | T × 5 | caret at Alpha's end, ` tomor` until grey shows, then one of: tap it; type `x`; Backspace; tap Takes while it shows; leave while it shows. Back where not already left; reopen | whether taking and refusing a completion leave different records; what a tool tap or a leaving does to forming text |
| **1a+** | T | caret at Charlie's end, Return, `tomor` until grey shows, wait past the idle moment without taking it, Back, reopen | whether a standing completion holds back the making of the block; what is saved |
| **1b** | T | caret at Alpha's end, ` teh`, Space, Back, reopen | whether a correction asks first and stays inside its block |
| **1b+** | T | caret at Charlie's end, ` teh`, Return, Backspace, Backspace, Back, reopen | the text and the caret after each Backspace; whether the correction happened at all |
| **1d** | T | probe 2 on: a settled block: caret in it, Takes, Done, type a word without touching the page, Back, reopen | whether the keyboard and the caret came back after the sheet |
| **1h** | C | probe 3 holding the writer: the 1f selection typed at the cue, Back, reopen | whether the next two keys land while the library is busy |
| **Held Backspace** | C | caret after two block boundaries; hold Backspace through both; `Z`; Back; reopen | whether an accelerating delete takes whole blocks in one change, and whether it asks first |
| **1a++** | T | caret at Alpha's end, ` tomor` until grey shows, Home, back to the app, Back, reopen | what is settled and saved when the app is put away with a completion showing (D-4's last paragraph) |
| **1h, long** | Long | fast scroll, tap, the 1f selection typed over, Back, reopen | writer wait against main-thread and layout time on a very long note |

A row that cannot be measured as written is reported with its reason before anything is built in its place.

## 7. The units

Two acceptance units, one builder session each at a time.

**Unit A — a separate, safe app.** D-1 (Road A), D-3, the name, the icon, the on-screen mark, and the real-store opt-in out of the build's road. Evidence, all on a simulator, written into section 9 with what was run:

- A1. The build launches, makes a made-up library, and reaches the shell. D-4 (b): no note screen is built before the database install. The log shows no dependency fault and no second store file exists anywhere in the app's container.
- A2. D-4 (a): the store on disk is the encrypted store at the dev store's address in the app's own container, opened by `AppDatabase.openStore(at:custody:)`.
- A3. D-4 (c): kill, relaunch, the library and a seeded note are back.
- A4. Everything a first run writes to the keychain, traced from the code and listed from the simulator's keychain: none of it synchronizable, none of it in a shared group.
- A5. Beside a stand-in for her app (a Release simulator build from 1.7's source under the released identifier, a made-up library, never signed, never leaving the simulator): both installed, the measuring build run, the stand-in's files compared before and after, byte for byte.
- A6. The mark stays on every screen, sheets included, takes no touches, takes no space from the page and never holds the keyboard.
- A7. `git diff --name-only 6408d89d6 <tip>` names none of the protected files (D-3).
- A8. No request leaves the app: no sign-in door acts, and the protection core's vault is the unreachable one.

A simulator does not show signing, provisioning, keychain groups as a device enforces them, iCloud Keychain or a real install. Those are read from the signed device build (ledger rows 10 and 11) before any go to install is asked of her.

**Unit B — the instrument.** 6.2 to 6.6. Evidence: each row of 6.6 run once on a simulator, its record exported and read by the orchestrator against 6.2; 6.3's three checks with their numbers; the recording's cost on the long note; the phone's hosted suites run once, every red named and traced to a measuring-only cause.

Then one review ladder over the whole diff (`notes/REVIEW_PROMPT.md` verbatim; the reviewer reads `notes/TEXTKIT2_NOTES.md` and `notes/CastleRules.md` in full first), the profile check, the signed device build installed nowhere, and its entitlements read from the built product.

## 8. The rules every builder and reviewer brief carries

1. **Work only in `~/dev/variorum-vm-297`,** on branch `vm-297-phone-editor-measuring-build`. Never build in, write to or change any other checkout. Never touch `~/dev/variorum-vm-271`.
2. **The protected files never change:** nothing under `App/Variorum/Shared/Protection/`, `Sources/VariorumCore/Protection/` or `Sources/VariorumCore/Sync/`; not `App/Variorum/Shared/AppBootstrap.swift`; not `App/Variorum/VariorumMobile.entitlements`. No schema, no operation, no rule of the editor. Run D-3's check before every commit. If the work seems to need one of them, stop and report.
3. **No server, no account:** the build and every run of it sign in to nothing. Never set a walk-project or test-road environment variable. Never run anything with `-allowProvisioningUpdates`.
4. **Her phone and her library are never touched:** no device command of any kind (`devicectl`, a device destination) and never `/Applications/Variorum.app` or the Variorum MCP tools.
5. **The Pro's rules.** No build, test, simulator boot or other heavy computing during a quiet stretch; reading, writing and git are fine. Every build needs a place and every simulator boot or `xcodebuild test` a turn, both asked of the orchestrator, who asks the stage coordinator: never start one unasked. Builds: `nice -n 10`, `-jobs 4`, Debug only, a build folder inside this worktree, one at a time. On an iOS 27 simulator: `intelligencetasksd` disabled inside the device by its id, five minutes to settle after boot, nothing timed with the load in double figures. A zero-executed launch means one fresh boot and one retry, never a verdict.
6. **The twelve-words card is never captured, printed, logged or saved,** on any simulator, made-up library or not. No screenshot, no tree snapshot and no recording until the card is gone.
7. **Nothing that raises a system prompt.** If any prompt appears on the screen, nobody answers it; stop and report.
8. **Stop a build or a run only by the process id your own command started;** never `pkill` or `killall` by pattern.
9. **Checkpoints** (`notes/SessionResiliencyProtocol.md`): commit per piece and push after every commit; a LIVE STATUS line per piece in section 9 from the first commit; unverified claims marked PENDING; foreground waits only, polling a log for its result line; if a message moves a running build or test to the background, poll its output in the foreground until its result line prints. Commit by pathspec (`git commit <files> -m …`), never `git add -A`.
10. **No commit trailer** of any kind. Every commit, comment and record line is public: it names no private folder, no session and no planning material. Comments follow CLAUDE.md's comment rule: what is true now and why, no dates, no history.
11. **Every time written comes from `date`** or a commit's or a run's own stamp, in the same call that writes it.
12. **Say what was run and what it showed.** "Built", "ran on a simulator", "read from the code" and "not checked" are four different things; a claim names which.

## 9. Batch records

(Each builder writes its LIVE STATUS and evidence here.)

### Unit A, turn 1 (the writing turn)

Reading, writing and git only: the machine is in a quiet stretch, so nothing in this turn was built or run. Every line of Swift committed here is uncompiled until the first build says otherwise.

**LIVE STATUS** (one line per piece; opened 2026-12-24 15:41)

- Piece 1, the icon (`MeasuringIcon`): NOT STARTED.
- Piece 2, the entitlements and the identity (D-3's lines): NOT STARTED.
- Piece 3, the mark: NOT STARTED.
- Piece 4, the start and the app entry (D-1, Road A): NOT STARTED.
- Piece 5, the five traces (T1 to T5): the reading is done; the writing is NOT STARTED.

## 5. Ledger

| # | Item | Status |
|---|---|---|
| 1 | Ticket, worktree, in-flight row | done 2026-12-24 |
| 2 | Preflight reading | in progress |
| 3 | The stage coordinator's acknowledgement of the entitlements lines and of the start (D-1, Road A) | done 2026-12-24 (before 15:29:34): acknowledged exactly as section 4, D-3 lists them; any other line or value goes to it again first |
| 4 | The start (D-1, Road A) built and shown on a simulator | not started |
| 5 | Identity, name, icon, on-screen mark; shown beside a stand-in | not started |
| 6 | The recording | not started |
| 7 | The three probes | not started |
| 8 | Each row run once on a simulator, its record exported and read | not started |
| 9 | Cold review | not started |
| 10 | The profile check against her phone (D-2) | found a wildcard profile; the device still to confirm |
| 11 | The signed device build, installed nowhere, its entitlements read | not started |

## LIVE STATUS

- 2026-12-24 15:27 — record opened. No code. The machine is in a quiet stretch (no builds, tests or simulator boots) until the stage coordinator lifts it.
- 2026-12-24, before 15:29:34 (corrected: this line first said 15:31, a time written from estimate and not from the clock) — the stage coordinator acknowledged the entitlements lines and the start as D-1 (Road A) and D-3 have them. Still no code; the quiet stretch holds.
- 2026-12-24 15:33 — preflight complete (section 3); the specification, the units and the brief rules written (sections 6 to 8). Next: the builder for unit A, writing only until the quiet stretch lifts.
